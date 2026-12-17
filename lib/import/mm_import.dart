
import 'package:drift/drift.dart';

import '../data/db.dart';
import '../data/finance_repo.dart';
import '../data/repo.dart';
import '../logic/finance.dart';
import 'xlsx_reader.dart';

class MoneyCompare {
  MoneyCompare(this.label, this.excelCount, this.excelSum, this.appCount, this.appSum);
  final String label;
  final int excelCount;
  final double excelSum;
  final int appCount;
  final double appSum;
  bool get same => excelCount == appCount && (excelSum - appSum).abs() < 0.005;
}

class MmReport {
  String from = '', to = '';
  int rowsInFile = 0, added = 0, kept = 0, removed = 0, planned = 0;
  int rideMatched = 0, rideUnmatched = 0, horseAssigned = 0;
  final problems = <String>[];
  final compare = <MoneyCompare>[];
  bool get allSame => compare.every((c) => c.same);
}

class _Row {
  _Row(this.dt, this.account, this.category, this.sub, this.note, this.amount, this.kind, this.toAccount,
      this.description);
  final DateTime dt;
  final String account;
  final String? category, sub, note, toAccount, description;
  final double amount;
  final String kind;

  String get date => isoOf(dt);
  String get at => dt.toIso8601String().substring(11, 23);
  String get key => bookingKey(date, at, account, category, sub, note, amount, kind, toAccount);
}

String bookingKey(String? date, String? at, String? account, String? category, String? sub,
        String? note, double amount, String kind, String? toAccount) =>
    '$date|$at|$account|${category ?? ''}|${sub ?? ''}|${note ?? ''}|${(amount * 100).round()}|$kind|${toAccount ?? ''}';

/// Liest den Excel-Export von Money Manager. Der Export hat keine Buchungs-ID:
/// Die Buchungen im Zeitraum der Datei werden mit den bisher importierten
/// verglichen. Unveränderte bleiben (samt Pferd-Zuordnung und Kennzeichen
/// „einmalig“), fehlende werden als gelöscht markiert, neue kommen dazu.
class MoneyManagerImporter {
  static MmReport? lastReport;

  static Future<MmReport> run(Repo repo, Uint8List bytes, {DateTime? today}) async {
    final book = XlsxBook.open(bytes);
    final sheet = book.sheet(book.sheetNames.first);
    if (sheet == null ||
        sheet.text(1, 1) != 'Datum' ||
        sheet.text(1, 2) != 'Konto' ||
        sheet.text(1, 3) != 'Kategorie') {
      throw const FormatException('Das ist kein Excel-Export von Money Manager (Spalten Datum, Konto, Kategorie fehlen).');
    }
    final report = MmReport();
    final rows = <_Row>[];
    for (var r = 2; r <= sheet.maxRow; r++) {
      if (!sheet.rowHasData(r, toCol: 7)) continue;
      report.rowsInFile++;
      final dt = sheet.dateTime(r, 1);
      final amount = sheet.number(r, 6) ?? sheet.number(r, 10);
      final art = sheet.text(r, 7);
      final account = sheet.text(r, 2);
      if (dt == null || amount == null || account == null) {
        report.problems.add('Zeile $r: Datum, Betrag oder Konto fehlt, nicht übernommen.');
        continue;
      }
      String kind;
      switch (art) {
        case 'Ausgabe':
          kind = kindExpense;
        case 'Einkommen':
          kind = kindIncome;
        case 'Ausgehender Transfer':
          kind = kindTransfer;
        default:
          report.problems.add('Zeile $r: Buchungsart „$art“ ist unbekannt, nicht übernommen.');
          continue;
      }
      final cat = sheet.text(r, 3);
      final isTransfer = kind == kindTransfer;
      if (isTransfer && (cat == null || cat == account)) {
        report.problems.add('Zeile $r: Transfer ohne gültiges Zielkonto.');
      }
      rows.add(_Row(
        dt, account, isTransfer ? null : cat, isTransfer ? null : sheet.text(r, 4), sheet.text(r, 5),
        amount, kind, isTransfer ? cat : null, sheet.text(r, 9),
      ));
    }
    book.release(book.sheetNames.first);
    if (rows.isEmpty) throw const FormatException('Die Datei enthält keine Buchungen.');

    final dates = rows.map((e) => e.date).toList()..sort();
    report.from = dates.first;
    report.to = dates.last;
    final todayIso = isoOf(today ?? DateTime.now());
    report.planned = rows.where((e) => e.date.compareTo(todayIso) > 0).length;

    final db = repo.db;
    await db.transaction(() async {
      // bisherige MM-Buchungen im Zeitraum
      final old = await (db.select(db.bookings)
            ..where((t) =>
                t.deleted.equals(false) &
                t.source.equals(sourceMm) &
                t.date.isBetweenValues(report.from, report.to)))
          .get();
      final pool = <String, List<Booking>>{};
      for (final b in old) {
        pool
            .putIfAbsent(
                bookingKey(b.date, b.at, b.account, b.category, b.subcategory, b.note, b.amount, b.kind, b.toAccount),
                () => [])
            .add(b);
      }
      final fresh = <_Row>[];
      for (final r in rows) {
        final list = pool[r.key];
        if (list != null && list.isNotEmpty) {
          list.removeLast();
          report.kept++;
        } else {
          fresh.add(r);
        }
      }
      final removed = pool.values.expand((x) => x).toList();
      final freshIds = [for (final _ in fresh) repo.newId()];
      for (final b in removed) {
        final s = repo.stampFast();
        await db.customUpdate(
          'UPDATE bookings SET deleted = 1, updated_at = ?, updated_by = ? WHERE id = ?',
          variables: [Variable(s), Variable(repo.deviceId), Variable(b.id)],
          updates: {db.bookings},
          updateKind: UpdateKind.update,
        );
        report.removed++;
      }
      await db.batch((batch) {
        batch.insertAll(db.bookings, [
          for (var i = 0; i < fresh.length; i++)
            () {
              final r = fresh[i];
              final s = repo.stampFast();
              return BookingsCompanion.insert(
                id: freshIds[i],
                updatedAt: s,
                updatedBy: repo.deviceId,
                createdAt: s,
                date: Value(r.date),
                year: r.dt.year,
                at: Value(r.at),
                account: Value(r.account),
                category: Value(r.category),
                subcategory: Value(r.sub == null || r.sub!.isEmpty ? null : r.sub),
                note: Value(r.note),
                description: Value(r.description),
                amount: r.amount,
                kind: Value(r.kind),
                toAccount: Value(r.toAccount),
                source: const Value(sourceMm),
              );
            }(),
        ]);
      });
      report.added = fresh.length;

      // Beleg-Fotos wandern mit: Ersetzt der Import eine Buchung, die in der App geändert wurde,
      // bekommt die neue Fassung (gleicher Tag, gleicher Betrag, gleiche Art) ihre Belege.
      final used = <int>{};
      for (final b in removed) {
        final belege = await repo.receipts(b.id);
        if (belege.isEmpty) continue;
        final i = [
          for (var k = 0; k < fresh.length; k++)
            if (!used.contains(k) && fresh[k].date == b.date && (fresh[k].amount - b.amount).abs() < 0.005 && fresh[k].kind == b.kind) k
        ].firstOrNull;
        if (i == null) {
          report.problems.add('Buchung vom ${b.date} (${b.amount.toStringAsFixed(2)} €) mit Beleg-Fotos fehlt im Export; '
              'die Belege sind nicht mehr zugeordnet.');
          continue;
        }
        used.add(i);
        await repo.setReceipts(freshIds[i], belege);
        await repo.removeReceipts(b.id);
      }

      // Auswahllisten für Eingabe und Filter
      final accounts = <String>{...rows.map((e) => e.account), ...rows.map((e) => e.toAccount).whereType<String>()};
      for (final a in accounts) {
        await repo.addChoice('konto', a);
      }
      final subs = <String, Set<String>>{};
      for (final r in rows) {
        if (r.category == null) continue;
        subs.putIfAbsent(r.category!, () => {});
        if (r.sub != null && r.sub!.isNotEmpty) subs[r.category!]!.add(r.sub!);
      }
      for (final e in subs.entries) {
        await repo.addChoice('finKategorie', e.key);
        for (final s in e.value) {
          await repo.addChoice('finUnter:${e.key}', s);
        }
      }
      await repo.persistClock();
      await _reconcileRideBook(repo, report);
    });
    report.horseAssigned = await repo.applyHorseRules();
    await repo.applyOneOffRules();
    await _compare(repo, rows, report);
    lastReport = report;
    return report;
  }

  /// Reittagebuch-Ausgaben ab 2024: Das Pferd wandert auf die passende MM-Buchung
  /// (gleiches Datum und gleicher Betrag), die Reittagebuch-Zeile entfällt.
  static Future<void> _reconcileRideBook(Repo repo, MmReport report) async {
    final db = repo.db;
    final ride = await (db.select(db.bookings)
          ..where((t) => t.deleted.equals(false) & t.source.equals(sourceRideBookAfter2024)))
        .get();
    for (final r in ride) {
      if (r.date == null) continue;
      final cands = await (db.select(db.bookings)
            ..where((t) =>
                t.deleted.equals(false) &
                t.source.equals(sourceMm) &
                t.date.equals(r.date!) &
                t.kind.equals(kindExpense)))
          .get();
      final hit = cands.where((c) => (c.amount - r.amount).abs() < 0.005 && c.horseId == null).firstOrNull;
      if (hit == null) {
        report.rideUnmatched++;
        if (report.problems.length < 40) {
          report.problems.add(
              'Reittagebuch-Ausgabe vom ${r.date} (${r.amount.toStringAsFixed(2)} €) hat keine passende MM-Buchung, bleibt als Pferdekosten.');
        }
        continue;
      }
      final s = repo.stampFast();
      await (db.update(db.bookings)..where((t) => t.id.equals(hit.id))).write(BookingsCompanion(
          horseId: Value(r.horseId), updatedAt: Value(s), updatedBy: Value(repo.deviceId)));
      final s2 = repo.stampFast();
      await (db.update(db.bookings)..where((t) => t.id.equals(r.id))).write(
          BookingsCompanion(deleted: const Value(true), updatedAt: Value(s2), updatedBy: Value(repo.deviceId)));
      report.rideMatched++;
    }
    await repo.persistClock();
  }

  static Future<void> _compare(Repo repo, List<_Row> rows, MmReport report) async {
    final db = repo.db;
    final app = await (db.select(db.bookings)
          ..where((t) =>
              t.deleted.equals(false) &
              t.source.equals(sourceMm) &
              t.date.isBetweenValues(report.from, report.to)))
        .get();
    final keys = <String>{};
    final ex = <String, (int, double)>{}, ap = <String, (int, double)>{};
    for (final r in rows) {
      final k = '${r.dt.year} ${r.kind}';
      keys.add(k);
      final v = ex[k] ?? (0, 0.0);
      ex[k] = (v.$1 + 1, v.$2 + r.amount);
    }
    for (final b in app) {
      final k = '${b.year} ${b.kind}';
      keys.add(k);
      final v = ap[k] ?? (0, 0.0);
      ap[k] = (v.$1 + 1, v.$2 + b.amount);
    }
    for (final k in (keys.toList()..sort())) {
      final e = ex[k] ?? (0, 0.0), a = ap[k] ?? (0, 0.0);
      report.compare.add(MoneyCompare(k, e.$1, e.$2, a.$1, a.$2));
    }
  }
}
