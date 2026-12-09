import 'package:drift/drift.dart';

import '../data/db.dart';
import '../data/repo.dart';
import '../data/work_repo.dart';
import '../logic/holidays.dart';
import '../logic/work.dart';
import 'xlsx_reader.dart';

class WorkReport {
  int days = 0, dienste = 0, transfers = 0, free = 0, skipped = 0;
  int? year;
  final problems = <String>[];
}

/// Übernahme aus „Haushalt 2026 NEU.xlsx“: Einstellungen, Dienste, Feiertage,
/// Urlaubskonto (Zuführungen) und die Eingaben im Kalender. Wiederholtes Einlesen
/// legt nur Fehlendes an; Vorhandenes (auch geändertes) bleibt unberührt.
class WorkImporter {
  static int? mins(XSheet sh, int row, int col) {
    final v = sh.at(row, col);
    if (v is double) return (v * 1440).round();
    if (v is DateTime) return v.hour * 60 + v.minute;
    return null;
  }

  static Future<WorkReport> run(Repo repo, Uint8List bytes) async {
    final book = XlsxBook.open(bytes);
    final es = book.sheet('Einstellungen');
    final dn = book.sheet('Dienste');
    final ka = book.sheet('Kalender');
    if (es == null || ka == null) {
      throw const FormatException('Die Blätter „Einstellungen“ und „Kalender“ fehlen. '
          'Bitte „Haushalt 2026 NEU.xlsx“ wählen.');
    }
    final r = WorkReport();
    await repo.seedWork();
    final year = es.integer(5, 3);
    if (year == null) throw const FormatException('Kalenderjahr auf „Einstellungen“ nicht gefunden.');
    r.year = year;

    // Einstellungen allgemein: Werte aus der Datei ergänzen die vorhandenen (Rhythmus-Anker, Tarifregeln bleiben,
    // wenn die Datei sie nicht enthält).
    final einst = <String, Object?>{...await repo.entryData('wk-einst'), 'tagessoll': mins(es, 6, 3) ?? 480};
    if (dn != null) {
      final ry = dn.integer(18, 11), rd = dn.integer(19, 11);
      if (ry != null) einst['refYear'] = ry;
      if (rd != null) einst['refDay'] = rd;
    }
    await repo.putEntry('wk-einst', einstType, 'Einstellungen', einst);

    // Jahr
    final startRaw = mins(es, 7, 3) ?? 0;
    final minus = (es.text(8, 3) ?? '').startsWith('Minus');
    final data = <String, Object?>{
      'startMin': minus ? -startRaw : startRaw,
      'restVJ': mins(es, 17, 3),
      'zusVJ': mins(es, 18, 3),
      'jahr': mins(es, 19, 3),
      'zusAkt': mins(es, 20, 3),
      'azv': mins(es, 21, 3),
      'lzk': mins(es, 22, 3),
      'mak': mins(es, 23, 3),
      'stichMonat': es.integer(24, 3),
      'grenze1': mins(es, 25, 3),
      'grenze2': mins(es, 26, 3),
      'zusAuto': false,
    };
    if (!await repo.ensureEntry('wk-jahr-$year', jahrType, '$year', data)) r.skipped++;

    // Zyklus und Dienstarten
    if (dn != null) {
      for (var row = 6; row <= 15; row++) {
        final n = dn.integer(row, 8);
        final label = dn.text(row, 9);
        final dienst = dn.text(row, 10);
        final m = mins(dn, row, 11);
        if (n == null || label == null || dienst == null) continue;
        await repo.putEntry('wk-zyklus-$n', zyklusType, label, {'n': n, 'dienst': dienst, 'min': m ?? 0});
      }
      for (var row = 6; row <= 29; row++) {
        final name = dn.text(row, 2);
        if (name == null) continue;
        final def = defaultDienste.where((d) => d.name == name).firstOrNull;
        final std = dn.at(row, 4);
        final kind = std is String ? (std == 'Plan' ? 'plan' : (std == 'Soll' ? 'soll' : 'min')) : 'min';
        final order = def == null ? 100 + row : defaultDienste.indexOf(def);
        final account = accountNames.contains(name) ? name : null;
        final code = dn.text(row, 3) ?? dn.text(row, 15) ?? def?.code ?? '';
        final d = {
          'code': code,
          'kind': kind,
          'min': std is String ? 0 : (mins(dn, row, 4) ?? def?.minutes ?? 0),
          'credit': mins(dn, row, 6) ?? def?.credit ?? 0,
          'account': account,
          'night': def?.night,
          'order': order,
        };
        if (await repo.ensureEntry('wk-dienst-$name', dienstType, name, d)) r.dienste++;
      }
    }
    // Dienstsport und andere in der Datei benutzte, aber nicht gelistete Dienste
    final known = {
      for (final e in await (repo.db.select(repo.db.entries)..where((t) => t.type.equals(dienstType))).get()) e.title
    };
    for (var row = 6; row <= ka.maxRow; row++) {
      final c = ka.text(row, 7);
      if (c != null && !known.contains(c)) {
        known.add(c);
        await repo.ensureEntry('wk-dienst-$c', dienstType, c,
            {'code': c.length > 4 ? c.substring(0, 4) : c, 'kind': 'min', 'min': 0, 'credit': 0, 'night': 0, 'order': 500 + row});
        r.dienste++;
        r.problems.add('Dienstart „$c“ stand nicht in der Dienstartenliste und wurde mit 0:00 angelegt.');
      }
    }

    // Zuführungen
    final ur = book.sheet('Urlaubskonto');
    if (ur != null) {
      for (var row = 10; row <= 29; row++) {
        final date = ur.date(row, 3);
        final konto = ur.text(row, 4);
        final m = mins(ur, row, 6);
        if (date == null || konto == null || m == null) continue;
        if (await repo.ensureEntry('xl-zuf-$row', zufType, ur.text(row, 2) ?? 'Zuführung',
            {'date': date, 'konto': konto, 'min': m})) {
          r.transfers++;
        } else {
          r.skipped++;
        }
      }
    }

    // Eigene freie Tage und Ferien
    final ft = book.sheet('Feiertage');
    if (ft != null) {
      for (var row = 6; row <= 30; row++) {
        final name = ft.text(row, 2);
        final d = ft.date(row, 3);
        if (name == null || d == null) continue;
        final dt = DateTime.parse(d);
        final std = Holidays.nameOf(dt) != null || (dt.month == 12 && (dt.day == 24 || dt.day == 31));
        if (std) continue;
        if (await repo.ensureEntry('xl-frei-$row', freeType, name, {'from': d, 'to': d, 'sollfrei': ft.text(row, 5) == 'Ja'})) {
          r.free++;
        }
      }
      for (var row = 34; row <= 41; row++) {
        final name = ft.text(row, 2);
        final a = ft.date(row, 3), b = ft.date(row, 4);
        if (name == null || a == null) continue;
        if (await repo.ensureEntry('xl-ferien-$row', ferienType, name, {'from': a, 'to': b ?? a})) r.free++;
      }
    }

    // Kalender-Eingaben
    final db = repo.db;
    final s = await repo.stamp();
    for (var row = 6; row <= ka.maxRow; row++) {
      final date = ka.date(row, 2);
      if (date == null) continue;
      final change = ka.text(row, 7);
      final planned = ka.text(row, 8);
      final hours = mins(ka, row, 12);
      final note = ka.text(row, 15);
      if (change == null && planned == null && hours == null && note == null) continue;
      final id = 'wd-$date';
      final ex = await db.customSelect('SELECT 1 FROM work_days WHERE id = ?', variables: [Variable(id)]).get();
      if (ex.isNotEmpty) {
        r.skipped++;
        continue;
      }
      await db.into(db.workDays).insert(WorkDaysCompanion.insert(
          id: id, updatedAt: s, updatedBy: repo.deviceId, createdAt: s, origin: Value('Haushalt 2026 NEU / Kalender / Zeile $row'),
          date: date, change: Value(change), planned: Value(planned), hours: Value(hours), note: Value(note)));
      r.days++;
    }
    return r;
  }
}
