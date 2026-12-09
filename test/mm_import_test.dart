import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/finance_repo.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/import/mm_import.dart';
import 'package:eigene_app/logic/finance.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/xlsx_fixture.dart';

/// Money-Manager-Export mit erfundenen Buchungen (Stichtag 04.12.2026).
Uint8List mmFixture() {
  final x = XlsxFixture();
  const s = 'Sheet1';
  x.row(s, 1, ['Datum', 'Konto', 'Kategorie', 'Unterkategorie', 'Notiz', 'EUR', 'Einkommen/Ausgaben', 'Beschreibung', 'Betrag', 'Währung']);
  x.row(s, 2, [DateTime(2025, 3, 1, 8), 'Girokonto', 'Gehalt', null, 'Lohn März', 2500, 'Einkommen']);
  x.row(s, 3, [DateTime(2025, 3, 2, 10, 15), 'Girokonto', '🐎 Reiten', 'Unterricht', 'Reitstunde Testpferd', 45, 'Ausgabe']);
  x.row(s, 4, [DateTime(2025, 3, 5, 12), 'Girokonto', 'Lebensmittel', null, 'Einkauf', 80.5, 'Ausgabe']);
  x.row(s, 5, [DateTime(2025, 3, 10, 9), 'Girokonto', 'Tagesgeld', null, 'Sparen', 300, 'Ausgehender Transfer']);
  x.row(s, 6, [DateTime(2026, 1, 15, 8), 'Tagesgeld', 'Zinsen', null, null, 12.34, 'Einkommen']);
  // zwei gleiche Buchungen (gleiche Minute, gleicher Betrag) bleiben beide erhalten
  x.row(s, 7, [DateTime(2026, 2, 1, 11), 'Girokonto', '🐎 Reiten', 'Hufschmied', 'Testpferd Hufe', 120, 'Ausgabe']);
  x.row(s, 8, [DateTime(2026, 2, 1, 11), 'Girokonto', '🐎 Reiten', 'Hufschmied', 'Testpferd Hufe', 120, 'Ausgabe']);
  x.row(s, 9, [DateTime(2026, 12, 20, 7), 'Girokonto', 'Versicherung', null, 'geplant', 99, 'Ausgabe']); // nach dem Stichtag
  x.row(s, 10, [DateTime(2026, 3, 3, 7), 'Girokonto', 'X', null, null, 5, 'Unbekannt']); // Art unbekannt
  x.row(s, 11, [null, 'Girokonto', 'X', null, null, 5, 'Ausgabe']); // ohne Datum
  return x.bytes();
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final today = DateTime(2026, 12, 4);

  test('Money-Manager-Export: Import, Vergleich, Summen, zweiter Import', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    final bytes = mmFixture();
    final r = await MoneyManagerImporter.run(repo, bytes, today: today);
    expect(r.rowsInFile, 10);
    expect(r.added, 8);
    expect(r.allSame, isTrue);
    expect(r.planned, 1);
    expect(r.problems, hasLength(2));
    expect(r.from, '2025-03-01');
    expect(r.to, '2026-12-20');
    final all = await repo.watchAllBookings().first;
    final s = summarize(all, const FinFilter(), today);
    expect(s.expenseCount, 4);
    expect(s.incomeCount, 2);
    expect(s.transferCount, 1);
    expect(s.expenses, closeTo(45 + 80.5 + 120 + 120, 0.001));
    expect(s.income, closeTo(2512.34, 0.001));
    expect(s.transfers, closeTo(300, 0.001));
    expect(s.monthCount, 3);
    final y25 = summarize(all, const FinFilter(year: 2025), today);
    expect(y25.expenses, closeTo(125.5, 0.001));
    expect(y25.income, closeTo(2500, 0.001));
    final bal = balances(all, const {}, today);
    expect(bal['Girokonto'], closeTo(2500 - 45 - 80.5 - 300 - 120 - 120, 0.001));
    expect(bal['Tagesgeld'], closeTo(312.34, 0.001));
    expect(await repo.choiceLabels('konto'), containsAll(['Girokonto', 'Tagesgeld']));
    expect(await repo.choiceLabels('finKategorie'), contains('🐎 Reiten'));

    // Zeitraum ersetzen: nichts ändert sich bei gleicher Datei, Zuordnungen bleiben
    final reit = all.firstWhere((b) => (b.category ?? '').contains('Reiten') && (b.note ?? '').contains('Testpferd'));
    final hid = await repo.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
    await repo.saveBooking(id: reit.id, data: BookingsCompanion(horseId: Value(hid), oneOff: const Value(true)));
    final again = await MoneyManagerImporter.run(repo, bytes, today: today);
    expect(again.added, 0);
    expect(again.removed, 0);
    expect(again.kept, 8);
    final after = (await repo.watchAllBookings().first).firstWhere((b) => b.id == reit.id);
    expect(after.horseId, hid);
    expect(after.oneOff, isTrue);

    // Eine Buchung fehlt im Programm: wird wieder ergänzt
    await repo.softDelete(db.bookings, all[5].id);
    final fix = await MoneyManagerImporter.run(repo, bytes, today: today);
    expect(fix.added, 1);
    expect(fix.kept, 7);
    expect((await repo.watchAllBookings().first).length, 8);

    // Pferd-Zuordnung per Stichwort
    await repo.saveHorseRule(keyword: 'Testpferd', horseId: hid);
    final n = await repo.applyHorseRules();
    expect(n, greaterThan(0));
    await db.close();
  });

  test('Kein Money-Manager-Export: verständlicher Fehler', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    final x = XlsxFixture()..row('Sheet1', 1, ['Name', 'Wert']);
    await expectLater(MoneyManagerImporter.run(repo, x.bytes(), today: today), throwsFormatException);
    await db.close();
  });

  // Optional: eigene Datei prüfen (MM_XLSX=/pfad/export.xlsx flutter test test/mm_import_test.dart).
  // Prüft nur Eigenschaften, die für jede Datei gelten; keine Zahlen aus echten Daten im Repository.
  final path = Platform.environment['MM_XLSX'];
  test('Eigener Money-Manager-Export (optional): Import vollständig und wiederholbar', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    final bytes = File(path!).readAsBytesSync();
    final r = await MoneyManagerImporter.run(repo, bytes, today: today);
    expect(r.allSame, isTrue);
    expect(r.added, inInclusiveRange(1, r.rowsInFile));
    final again = await MoneyManagerImporter.run(repo, bytes, today: today);
    expect(again.added, 0);
    expect(again.removed, 0);
    expect(again.kept, r.added);
    await db.close();
  }, skip: path == null ? 'MM_XLSX nicht gesetzt' : false, timeout: const Timeout(Duration(minutes: 3)));

  test('Planned, einmalige Posten und Transfers in der Rechnung', () {
    Booking b(String date, String kind, double amt, {bool oneOff = false, String source = 'mm', String? acc, String? to}) =>
        Booking(
            id: date + kind + amt.toString(), updatedAt: 1, updatedBy: 'd', deleted: false, createdAt: 1,
            date: date, year: int.parse(date.substring(0, 4)), account: acc ?? 'A', category: 'K', amount: amt,
            kind: kind, source: source, oneOff: oneOff, toAccount: to);
    final list = [
      b('2026-01-10', kindIncome, 1000),
      b('2026-01-11', kindExpense, 300),
      b('2026-02-11', kindExpense, 200, oneOff: true),
      b('2026-02-12', kindTransfer, 500, acc: 'A', to: 'B'),
      b('2026-12-31', kindExpense, 999), // geplant
      b('2026-03-01', kindExpense, 77, source: sourceRideBookAfter2024), // zählt nie
    ];
    final s = summarize(list, const FinFilter(), DateTime(2026, 12, 4));
    expect(s.income, 1000);
    expect(s.expenses, 500);
    expect(s.transfers, 500);
    expect(s.monthCount, 2);
    expect(s.savingsRate, closeTo(0.5, 1e-9));
    final no = summarize(list, const FinFilter(includeOneOff: false), DateTime(2026, 12, 4));
    expect(no.expenses, 300);
    final bal = balances(list, {'A': 100}, DateTime(2026, 12, 4));
    expect(bal['A'], 100 + 1000 - 300 - 200 - 500);
    expect(bal['B'], 500);
  });
}
