import 'package:drift/drift.dart';

import '../data/db.dart';
import '../data/repo.dart';
import '../logic/recurrence.dart';
import 'xlsx_reader.dart';

class HaushaltReport {
  int vehicles = 0, carItems = 0, bills = 0, tasks = 0, skipped = 0;
  final problems = <String>[];
}

/// Übernahme aus „Haushalt 2026 NEU.xlsx“: Blätter PKW, Arzt & Vers., Aufgaben.
/// Jede Zeile bekommt eine feste Kennung aus Blatt und Zeile. Wiederholtes Einlesen
/// legt nur an, was noch fehlt; bereits übernommene (auch geänderte oder gelöschte)
/// Zeilen bleiben unberührt.
class HaushaltImporter {
  static const _months = ['januar', 'februar', 'märz', 'april', 'mai', 'juni', 'juli', 'august', 'september', 'oktober', 'november', 'dezember'];

  static Future<HaushaltReport> run(Repo repo, Uint8List bytes, {DateTime? today}) async {
    final book = XlsxBook.open(bytes);
    final pkw = book.sheet('PKW');
    final arzt = book.sheet('Arzt & Vers.');
    final aufg = book.sheet('Aufgaben');
    if (pkw == null && arzt == null && aufg == null) {
      throw const FormatException('Keines der Blätter „PKW“, „Arzt & Vers.“ oder „Aufgaben“ gefunden. '
          'Bitte „Haushalt 2026 NEU.xlsx“ wählen.');
    }
    final r = HaushaltReport();
    final db = repo.db;
    final now = today ?? DateTime.now();
    final t0 = DateTime(now.year, now.month, now.day);
    final stampNow = await repo.stamp();

    Future<bool> absent(TableInfo<Table, dynamic> t, String id) async {
      final rows = await db.customSelect('SELECT 1 FROM ${t.actualTableName} WHERE id = ?',
          variables: [Variable(id)]).get();
      return rows.isEmpty;
    }

    // Datum aus Zelle: echtes Datum oder Text TT.MM.JJJJ; ungültig -> null und Hinweis
    String? dateOf(XSheet sh, int row, int col, String where) {
      final d = sh.date(row, col);
      if (d != null) return d;
      final t = sh.text(row, col);
      if (t == null) return null;
      final m = RegExp(r'^(\d{1,2})\.(\d{1,2})\.(\d{4})$').firstMatch(t.trim());
      if (m != null) {
        final dd = int.parse(m[1]!), mm = int.parse(m[2]!), yy = int.parse(m[3]!);
        final dt = DateTime(yy, mm, dd);
        if (dt.month == mm && dt.day == dd) {
          return '${yy.toString().padLeft(4, '0')}-${mm.toString().padLeft(2, '0')}-${dd.toString().padLeft(2, '0')}';
        }
      }
      r.problems.add('$where: Datum „$t“ ist ungültig und wurde leer gelassen.');
      return null;
    }

    // ------------------------------------------------------------ PKW
    if (pkw != null) {
      final vid = <String, String>{};
      for (final (idx, col) in [(1, 5), (2, 6)]) {
        final name = pkw.text(7, col);
        if (name == null) continue;
        final id = 'xl-fahrzeug-$idx';
        vid['PKW $idx'] = id;
        if (!await absent(db.vehicles, id)) {
          r.skipped++;
          continue;
        }
        await db.into(db.vehicles).insert(VehiclesCompanion.insert(
              id: id,
              updatedAt: stampNow,
              updatedBy: repo.deviceId,
              createdAt: stampNow,
              origin: Value('Haushalt 2026 NEU / PKW / Spalte ${String.fromCharCode(64 + col)}'),
              name: name,
              firstReg: Value(pkw.text(9, col)),
              boughtOn: Value(dateOf(pkw, 10, col, 'PKW Kaufdatum')),
              priceNoInterest: Value(pkw.number(11, col)),
              priceWithInterest: Value(pkw.number(12, col)),
              kmAtPurchase: Value(pkw.integer(13, col)),
              kmNow: Value(pkw.integer(20, col)),
              tuvDue: Value(dateOf(pkw, 26, col, 'PKW TÜV')),
              sellDate: Value(dateOf(pkw, 29, col, 'PKW Verkaufsdatum')),
              sellPrice: Value(pkw.number(30, col)),
              sellKm: Value(pkw.integer(31, col)),
              notes: Value(pkw.text(35, col)),
            ));
        r.vehicles++;
      }
      const sections = <(String, int, int)>[
        ('rate', 60, 179),
        ('werkstatt', 184, 333),
        ('sonstige', 338, 437),
        ('versicherung', 442, 541),
        ('kraftstoff', 546, 745),
        ('km', 750, 1049),
      ];
      for (final (kind, a, b) in sections) {
        for (var row = a; row <= b && row <= pkw.maxRow; row++) {
          final fz = pkw.text(row, 2);
          if (fz == null || !vid.containsKey(fz)) continue;
          final valueCell = pkw.at(row, 6);
          if (pkw.at(row, 3) == null && valueCell == null) continue;
          final id = 'xl-pkw-$row';
          if (!await absent(db.carItems, id)) {
            r.skipped++;
            continue;
          }
          final raw = pkw.text(row, 3);
          final date = dateOf(pkw, row, 3, 'PKW Zeile $row');
          var comment = pkw.text(row, 5);
          if (date == null && raw != null) comment = '${comment == null ? '' : '$comment '}(Datum im Excel: $raw)';
          await db.into(db.carItems).insert(CarItemsCompanion.insert(
                id: id,
                updatedAt: stampNow,
                updatedBy: repo.deviceId,
                createdAt: stampNow,
                origin: Value('Haushalt 2026 NEU / PKW / Zeile $row'),
                vehicleId: vid[fz]!,
                kind: kind,
                date: Value(date),
                category: Value(pkw.text(row, 4)),
                comment: Value(comment),
                amount: Value(kind == 'km' ? 0 : (pkw.number(row, 6) ?? 0)),
                liters: Value(kind == 'kraftstoff' ? pkw.number(row, 7) : null),
                km: Value(kind == 'km' ? pkw.integer(row, 6) : null),
              ));
          r.carItems++;
        }
      }
    }

    // ------------------------------------------------------------ Arzt & Versicherung
    if (arzt != null) {
      for (var row = 29; row <= arzt.maxRow; row++) {
        final title = arzt.text(row, 3);
        final amount = arzt.number(row, 5);
        if (title == null || amount == null) continue;
        final id = 'xl-arzt-$row';
        if (!await absent(db.medBills, id)) {
          r.skipped++;
          continue;
        }
        final w = 'Arzt Zeile $row';
        await db.into(db.medBills).insert(MedBillsCompanion.insert(
              id: id,
              updatedAt: stampNow,
              updatedBy: repo.deviceId,
              createdAt: stampNow,
              origin: Value('Haushalt 2026 NEU / Arzt & Vers. / Zeile $row'),
              title: title,
              amount: Value(amount),
              billDate: Value(dateOf(arzt, row, 6, w)),
              paidOn: Value(dateOf(arzt, row, 7, w)),
              aidApplied: Value(dateOf(arzt, row, 8, w)),
              aidAmount: Value(arzt.number(row, 9)),
              aidReceived: Value(dateOf(arzt, row, 10, w)),
              insApplied: Value(dateOf(arzt, row, 11, w)),
              insAmount: Value(arzt.number(row, 12)),
              insReceived: Value(dateOf(arzt, row, 13, w)),
              closed: Value(arzt.text(row, 17) == 'Ja'),
            ));
        r.bills++;
      }
    }

    // ------------------------------------------------------------ Aufgaben
    if (aufg != null) {
      for (var row = 12; row <= aufg.maxRow; row++) {
        final title = aufg.text(row, 3);
        if (title == null) continue;
        final id = 'xl-aufgabe-$row';
        if (!await absent(db.tasks, id)) {
          r.skipped++;
          continue;
        }
        final repeat = aufg.text(row, 5);
        final known = repeat != null && repeatMonths.containsKey(repeat);
        if (repeat != null && !known) r.problems.add('Aufgabe „$title“: Turnus „$repeat“ unbekannt, ohne Turnus übernommen.');
        final day = aufg.integer(row, 7);
        var due = aufg.date(row, 9);
        final done = aufg.text(row, 8) == 'Erledigt';
        String? doneOn;
        if (done) {
          doneOn = '${t0.year.toString().padLeft(4, '0')}-${t0.month.toString().padLeft(2, '0')}-${t0.day.toString().padLeft(2, '0')}';
          if (known && due != null) {
            final n = nextDue(DateTime.parse(due), repeat, day: day, after: t0);
            due = '${n.year.toString().padLeft(4, '0')}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
          }
        }
        final sm = _months.indexOf((aufg.text(row, 6) ?? '').toLowerCase());
        await db.into(db.tasks).insert(TasksCompanion.insert(
              id: id,
              updatedAt: stampNow,
              updatedBy: repo.deviceId,
              createdAt: stampNow,
              origin: Value('Haushalt 2026 NEU / Aufgaben / Zeile $row'),
              title: title,
              area: Value(aufg.text(row, 4) ?? 'Allgemein'),
              dueOn: Value(due),
              doneOn: Value(doneOn),
              repeat: Value(known ? repeat : null),
              dueDay: Value(day),
              startMonth: Value(sm < 0 ? null : sm + 1),
            ));
        r.tasks++;
      }
    }
    return r;
  }
}
