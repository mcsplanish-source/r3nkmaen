import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/finance_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/import/settings_import.dart';
import 'package:eigene_app/import/xlsx_reader.dart';
import 'package:eigene_app/logic/finance.dart';
import 'package:eigene_app/logic/finance_check.dart';
import 'package:eigene_app/logic/finance_report.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/xlsx_fixture.dart';

Booking b(String date, double amt, String kind, {String cat = 'X', String sub = '', String? note, String acc = 'A', String? to}) =>
    Booking(
      id: '$date$amt$kind$note', updatedAt: 0, updatedBy: '', deleted: false, createdAt: 0, origin: '',
      date: date, year: int.parse(date.substring(0, 4)), account: acc, toAccount: to, category: cat,
      subcategory: sub, note: note, amount: amt, kind: kind, source: 'app', oneOff: false, at: null, description: null,
      horseId: null, // ignore: avoid_redundant_argument_values
    );

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final today = DateTime(2026, 12, 4);

  test('Einmalige Posten: Muster mit * und Betrag', () {
    expect(matchesOneOff('Bonus Sommer', 100, 'Bonus*', null), isTrue);
    expect(matchesOneOff('bonus', 100, 'Bonus*', null), isTrue);
    expect(matchesOneOff('Fahrrad', 900, 'Fahrrad', 900), isTrue);
    expect(matchesOneOff('Fahrrad', 50, 'Fahrrad', 900), isFalse);
    expect(matchesOneOff(null, 1, 'x', null), isFalse);
  });

  test('Rechenregeln: geplante Buchungen und ausgenommene Konten', () {
    addTearDown(() => FinRules.apply(const {}));
    final all = [
      b('2026-12-01', 100, kindExpense, acc: 'A'),
      b('2026-12-20', 50, kindExpense, acc: 'A', note: 'später'),
      b('2026-12-02', 30, kindExpense, acc: 'B'),
    ];
    FinRules.apply(const {});
    expect(summarize(all, const FinFilter(), today).expenses, 130);
    FinRules.apply({FinRules.kPlanned: '1'});
    expect(summarize(all, const FinFilter(), today).expenses, 180);
    expect(balances(all, const {}, today)['A'], -150);
    FinRules.apply({FinRules.kExcluded('B'): '1'});
    expect(summarize(all, const FinFilter(), today).expenses, 100);
    expect(FinRules.excludedAccounts, {'B'});
    FinRules.apply({FinRules.kBudget: '0'});
    expect(FinRules.budgetOn, isFalse);
  });

  test('Tendenz, Budget-Ampel, Hochrechnung', () {
    expect(trend(10, 5), '▲');
    expect(trend(5, 10), '▼');
    expect(trend(5, 5.4), '=');
    final all = [
      b('2026-01-10', 90, kindExpense, cat: 'Reiten'),
      b('2026-02-10', 10, kindExpense, cat: 'Reiten'),
      b('2026-01-05', 1000, kindIncome, cat: 'Gehalt'),
      b('2026-02-05', 1000, kindIncome, cat: 'Gehalt'),
    ];
    final rows = budgetRows(all, {'Reiten': 50}, const FinFilter(year: 2026), today);
    expect(rows.single.soll, 100);
    expect(rows.single.ist, 100);
    expect(rows.single.level, 1); // genau 100 % = knapp
    final y = yearFigures(all, 2026, true, today);
    expect(y.projectedExpenses, closeTo(600, 0.001));
    expect(y.projectedSurplus, closeTo(12000 - 600, 0.001));
    expect(BudgetRow('a', 10, 1, 11).level, 2);
    expect(BudgetRow('a', 10, 1, 5).level, 0);
  });

  test('Datenprüfung findet typische Fehler', () {
    final all = [
      b('2026-01-10', 10, kindExpense, note: 'a'),
      b('2026-01-10', 10, kindExpense, note: 'a'), // doppelt
      b('2026-01-11', 0, kindExpense),
      b('2026-01-12', 5, kindTransfer), // ohne Ziel
      b('2027-01-12', 5, kindExpense), // geplant
      b('2026-01-13', 5, kindExpense, acc: 'Unbekannt'),
    ];
    final c = {for (final x in runChecks(all, {'A'}, today)) x.title: x.count};
    expect(c['Transfer ohne Zielkonto'], 1);
    expect(c['Betrag 0 €'], 1);
    expect(c['Datum nicht erreicht (geplante Buchungen, zählen noch nicht)'], 1);
    expect(c['Konto fehlt oder ist unbekannt'], 1);
    expect(c['Mögliche Doppelte (gleiche Zeit, Konto, Kategorie, Notiz, Betrag)'], 1);
  });

  test('Budget, Fixkosten und Regeln speichern und anwenden', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await repo.setBudget('Reiten', 400);
    await repo.setBudget('Reiten', 500); // aktualisiert, kein Duplikat
    await repo.addFixCost('Miete', 'Wohnung');
    await repo.addFixCost('Miete', 'Wohnung');
    await repo.addOneOffRule('Bonus*', null, 'Bonus');
    await repo.saveBooking(
        data: BookingsCompanion(
            date: const Value('2026-01-02'), year: const Value(2026), account: const Value('A'),
            category: const Value('X'), note: const Value('Bonus Sommer'), amount: const Value(100),
            kind: const Value(kindIncome)));
    expect(FinanzenRepo.budgetMap(await repo.watchBudgets().first), {'Reiten': 500});
    expect(FinanzenRepo.fixList(await repo.watchFixCosts().first), [('Miete', 'Wohnung')]);
    expect(await repo.applyOneOffRules(), 1);
    expect(await repo.applyOneOffRules(), 0);
    expect((await repo.watchAllBookings().first).single.oneOff, isTrue);
    await repo.setBudget('Reiten', null);
    expect(await repo.watchBudgets().first, isEmpty);
    await db.close();
  });

  test('Konten: umbenennen zieht Buchungen mit, löschen nur ohne Buchungen, Budget ausschaltbar', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await repo.saveBooking(
        data: BookingsCompanion(
            date: const Value('2026-01-02'), year: const Value(2026), account: const Value('Alt'),
            category: const Value('X'), amount: const Value(10), kind: const Value(kindExpense)));
    await repo.setStartBalance('Alt', 5);
    await repo.renameAccount('Alt', 'Neu');
    expect((await repo.watchAllBookings().first).single.account, 'Neu');
    expect(repo.startBalancesOf(await repo.watchSettings().first)['Neu'], 5);
    expect(await repo.deleteAccount('Neu'), isFalse);
    await repo.addChoice('konto', 'Leer');
    expect(await repo.deleteAccount('Leer'), isTrue);
    await repo.setBudget('Reiten', 100, active: false);
    expect(FinanzenRepo.budgetMap(await repo.watchBudgets().first), isEmpty);
    expect(FinanzenRepo.budgetAll(await repo.watchBudgets().first)['Reiten'], (100.0, false));
    await db.close();
  });

  test('Fixkosten: ausblenden, Zeitraum, Monatsbudget', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await repo.addFixCost('Kredit', 'Auto');
    await repo.addFixCost('Reiten', 'Unterricht');
    final defs = FinanzenRepo.fixDefs(await repo.watchFixCosts().first);
    expect(defs.length, 2);
    final kredit = defs.firstWhere((d) => d.category == 'Kredit');
    await repo.updateFix(kredit, active: true, from: '2026-02-01', to: '2026-03-31');
    final all = [
      b('2026-01-10', 100, kindExpense, cat: 'Kredit', sub: 'Auto'),
      b('2026-02-10', 100, kindExpense, cat: 'Kredit', sub: 'Auto'),
      b('2026-04-10', 100, kindExpense, cat: 'Kredit', sub: 'Auto'),
    ];
    var entries = await repo.watchFixCosts().first;
    var rows = fixRows(all, FinanzenRepo.fixList(entries), const FinFilter(), today, limits: FinanzenRepo.fixLimits(entries));
    expect(rows.firstWhere((r) => r.category == 'Kredit').total, 100); // nur der Februar
    await repo.updateFix(FinanzenRepo.fixDefs(entries).firstWhere((d) => d.category == 'Kredit'), active: false);
    entries = await repo.watchFixCosts().first;
    expect(FinanzenRepo.fixList(entries), [('Reiten', 'Unterricht')]);
    // Monatsbudget: Soll = ein Monatsbudget
    final br = budgetRows(all, {'Kredit': 200}, FinFilter(year: 2026, month: 2), today, months: 1);
    expect(br.single.soll, 200);
    expect(br.single.ist, 100);
    await db.close();
  });

  /// Auswertung (v1.9) mit erfundenen Daten: Blatt „Daten“ und „Einstellungen“.
  Uint8List auswFixture() {
    final x = XlsxFixture();
    x.row('Daten', 1, ['Datum', 'Konto', 'Kategorie', 'Unterkategorie', 'Notiz', 'Betrag', 'Art']);
    x.row('Daten', 2, [DateTime(2025, 12, 10), 'Giro', 'Wohnen', 'Miete', 'Miete Dez', 750, 'Ausgabe']);
    x.row('Daten', 3, [DateTime(2026, 1, 5), 'Giro', 'Gehalt', null, 'Lohn', 3000, 'Einkommen']);
    x.row('Daten', 4, [DateTime(2026, 1, 10), 'Giro', 'Wohnen', 'Miete', 'Miete Jan', 800, 'Ausgabe']);
    x.row('Daten', 5, [DateTime(2026, 2, 10), 'Giro', 'Wohnen', 'Miete', 'Miete Feb', 800, 'Ausgabe']);
    x.row('Daten', 6, [DateTime(2026, 2, 12), 'Giro', 'Reiten', 'Unterricht', 'Stunde', 60, 'Ausgabe']);
    x.row('Daten', 7, [DateTime(2026, 3, 1), 'Giro', 'Sonstiges', null, 'Lotto Gewinn', 500, 'Einkommen']);
    x.row('Daten', 8, [DateTime(2026, 3, 2), 'Giro', 'Sonstiges', null, 'Spendengeld', 50, 'Ausgabe']); // v1.9 ohne Spendengeld
    x.row('Daten', 9, [DateTime(2026, 3, 5), 'Giro', 'Tagesgeld', null, 'Sparen', 200, 'Ausgehender Transfer']);
    // Einstellungen ab Zeile 6: Budget (A/B), Fixkosten (D/E), einmalige Posten (J/K/L)
    x.row('Einstellungen', 5, ['Kategorie', 'Budget', null, 'Fix Kategorie', 'Fix Unterkategorie']);
    x.row('Einstellungen', 6, ['Reiten', 100, null, 'Wohnen', 'Miete', null, null, null, null, 'Lotto*', null, 'Gewinn']);
    x.row('Einstellungen', 7, ['Wohnen', 900, null, 'Reiten', 'Unterricht', null, null, null, null, 'Fundsache', 25, 'gefunden']);
    x.row('Einstellungen', 8, ['Lebensmittel', 0]); // Budget 0 zählt nicht
    x.row('Einstellungen', 10, ['Hinweis: darunter nur Text', 5, null, 'Hinweis', 'x', null, null, null, null, 'Hinweis']);
    return x.bytes();
  }

  Future<List<Booking>> loadAusw(Repo repo, Uint8List bytes) async {
    final sh = XlsxBook.open(bytes).sheet('Daten')!;
    for (var r = 2; r <= sh.maxRow; r++) {
      final d = sh.date(r, 1);
      if (d == null) continue;
      final txt = [for (var c = 2; c <= 5; c++) sh.text(r, c) ?? ''].join(' ');
      if (txt.contains('pendengeld')) continue; // v1.9 schließt Spendengeld aus
      final art = sh.text(r, 7);
      await repo.saveBooking(
          data: BookingsCompanion(
              date: Value(d), year: Value(int.parse(d.substring(0, 4))), account: Value(sh.text(r, 2)),
              category: Value(sh.text(r, 3)), subcategory: Value(sh.text(r, 4)), note: Value(sh.text(r, 5)),
              amount: Value(sh.number(r, 6) ?? 0),
              kind: Value(art == 'Ausgehender Transfer' ? kindTransfer : art ?? kindExpense)));
    }
    return repo.watchAllBookings().first;
  }

  test('Auswertung v1.9: Einstellungen übernehmen, Jahreszahlen, Budget, Fixkosten', () async {
    final bytes = auswFixture();
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await loadAusw(repo, bytes);
    final rep = await FinanceSettingsImporter.run(repo, bytes);
    expect(rep.budgets, 2);
    expect(rep.fixed, 2);
    expect(rep.oneOffRules, 2);
    expect(rep.oneOffMarked, 1); // „Lotto Gewinn“
    final again = await FinanceSettingsImporter.run(repo, bytes);
    expect(again.oneOffMarked, 0);
    expect(FinanzenRepo.budgetMap(await repo.watchBudgets().first), {'Reiten': 100, 'Wohnen': 900});
    final all = await repo.watchAllBookings().first;
    final s = summarize(all, const FinFilter(), today);
    expect(s.income, closeTo(3500, 0.001));
    expect(s.expenses, closeTo(2410, 0.001));
    expect(s.transfers, closeTo(200, 0.001));
    expect(s.monthCount, 4);
    final y26 = yearFigures(all, 2026, true, today);
    expect(y26.s.income, closeTo(3500, 0.001));
    expect(y26.s.expenses, closeTo(1660, 0.001));
    expect(y26.s.monthCount, 3);
    expect(y26.avgExpenses, closeTo(1660 / 3, 0.001));
    expect(y26.projectedExpenses, closeTo(6640, 0.001));
    expect(y26.projectedSurplus, closeTo(14000 - 6640, 0.001));
    // ohne einmalige Posten fällt der März (nur Gewinn und Transfer) heraus
    final y26o = yearFigures(all, 2026, false, today);
    expect(y26o.s.income, closeTo(3000, 0.001));
    expect(y26o.s.monthCount, 2);
    expect(y26o.projectedSurplus, closeTo(18000 - 9960, 0.001));
    final budgets = FinanzenRepo.budgetMap(await repo.watchBudgets().first);
    final rows = budgetRows(all, budgets, const FinFilter(), today);
    expect(rows.map((r) => r.category), ['Wohnen', 'Reiten']);
    expect(rows[0].soll, closeTo(3600, 0.001));
    expect(rows[0].ist, closeTo(2350, 0.001));
    expect(rows[1].soll, closeTo(400, 0.001));
    expect(rows[1].ist, closeTo(60, 0.001));
    final fix = fixRows(all, FinanzenRepo.fixList(await repo.watchFixCosts().first), const FinFilter(), today);
    double fy(int y) => fix.fold<double>(0, (a, r) => a + (r.byYear[y] ?? 0));
    expect(fy(2025), closeTo(750, 0.001));
    expect(fy(2026), closeTo(1660, 0.001));
    expect(fix.fold<double>(0, (a, r) => a + r.total), closeTo(2410, 0.001));
    await db.close();
  });

  test('Auswertung ohne Blatt „Einstellungen“: verständlicher Fehler', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    final x = XlsxFixture()..row('Daten', 1, ['Datum']);
    await expectLater(FinanceSettingsImporter.run(repo, x.bytes()), throwsFormatException);
    await db.close();
  });

  // Optional: eigene Auswertung prüfen (FIN_AUSW=/pfad/auswertung.xlsx). Nur allgemeine Eigenschaften.
  final ausw = Platform.environment['FIN_AUSW'];
  test('Eigene Auswertung v1.9 (optional): Einstellungen lesbar, wiederholbar', () async {
    final bytes = File(ausw!).readAsBytesSync();
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    final all = await loadAusw(repo, bytes);
    expect(all, isNotEmpty);
    final rep = await FinanceSettingsImporter.run(repo, bytes);
    expect(rep.budgets + rep.fixed + rep.oneOffRules, greaterThan(0));
    final again = await FinanceSettingsImporter.run(repo, bytes);
    expect(again.oneOffMarked, 0);
    expect(FinanzenRepo.budgetMap(await repo.watchBudgets().first).length, rep.budgets);
    await db.close();
  }, skip: ausw == null ? 'FIN_AUSW nicht gesetzt' : false);
}
