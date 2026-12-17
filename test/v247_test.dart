import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/closing.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/finance_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/logic/search.dart';
import 'package:flutter_test/flutter_test.dart';

// 2.47.0: Suche (Körperwerte, Regelbuchungen, Fixkosten, Budgets), Termin auslassen, Sammeländerung von Buchungen.
// Alle Daten sind erfunden.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('Suche: neue Bereiche gehören zu Sport und Finanzen und werden gefunden', () {
    const docs = [
      SearchDoc('Körperwerte', 'Ruhepuls', '03.05.2026 · 52 bpm', 'sport_metrics', 'm1', 'Ruhepuls Eigene Morgens', date: '2026-05-03'),
      SearchDoc('Regelbuchungen', 'Miete', 'monatlich · 800,00 €', 'fin_regel', 'r1', 'Miete Wohnen', amount: 800),
      SearchDoc('Fixkosten', '🏠 Wohnen · Strom', 'Fixkostenliste', 'fin_regel', 'f1', 'Wohnen Strom'),
      SearchDoc('Budgets', '🍎 Essen', 'Monatsbudget 400,00 €', 'fin_regel', 'b1', 'Essen', amount: 400),
    ];
    List<SearchHit> run(String q) =>
        searchAll(q, bookings: const [], horses: const [], tasks: const [], sets: const [], rides: const [], extra: docs);
    expect(run('ruhepuls').single.area, 'Sport');
    expect(run('03.05.2026').single.group, 'Körperwerte');
    expect(run('miete').single.area, 'Finanzen');
    expect(run('800,00').single.group, 'Regelbuchungen');
    expect(run('strom').single.group, 'Fixkosten');
    expect(run('essen').single.area, 'Finanzen');
  });

  Map<String, Object?> tpl({List<String> skip = const []}) => {
        'kind': 'Ausgabe', 'amount': 800.0, 'account': 'Giro', 'category': 'Wohnen', 'note': '',
        'every': 'monthly', 'weeks': 1, 'start': '2026-09-20', 'end': null, 'skip': skip,
      };
  final dec10 = DateTime(2026, 12, 10);

  test('Termin auslassen: kein Termin in dem Monat, Serie läuft weiter, Zurücknehmen bringt ihn wieder', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await repo.saveRecurring(name: 'Miete', data: tpl(), now: dec10);
    expect((await repo.watchAllBookings().first).map((b) => b.date), ['2026-12-20']);
    final t = (await repo.watchRecurring().first).single;
    // Auslassen entfernt die unveränderte Buchung des Termins
    await repo.saveRecurring(id: t.id, name: 'Miete', data: tpl(skip: ['2026-12-20']), now: dec10);
    expect(await repo.watchAllBookings().first, isEmpty);
    expect(await repo.generateRecurring(now: dec10), 0);
    // Januar kommt normal
    expect(await repo.generateRecurring(now: DateTime(2027, 1, 2)), 1);
    expect((await repo.watchAllBookings().first).single.date, '2027-01-20');
    // Zurücknehmen: der Dezember-Termin ist wieder da
    await repo.saveRecurring(id: t.id, name: 'Miete', data: tpl(), now: dec10);
    expect((await repo.watchAllBookings().first).map((b) => b.date), ['2026-12-20']);
    expect(await repo.generateRecurring(now: DateTime(2027, 1, 2)), 1);
    await db.close();
  });

  test('Ausgelassener Termin eines künftigen Monats wird gar nicht erst angelegt', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await repo.saveRecurring(name: 'Miete', data: tpl(skip: ['2027-01-20']), now: dec10);
    expect(await repo.generateRecurring(now: DateTime(2027, 1, 2)), 0);
    expect((await repo.watchAllBookings().first).map((b) => b.date), ['2026-12-20']);
    expect(await repo.generateRecurring(now: DateTime(2027, 2, 2)), 1);
    await db.close();
  });

  test('Sammeländerung: Umkategorisieren und Löschen achten auf Abschlusstag und Transfers', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    Future<String> add(String date, String kind, {String? cat}) => repo.saveBooking(
        data: BookingsCompanion(
            date: Value(date), year: Value(int.parse(date.substring(0, 4))), account: const Value('Giro'),
            category: Value(cat), subcategory: const Value('alt'), amount: const Value(10), kind: Value(kind),
            toAccount: Value(kind == 'Transfer' ? 'Tagesgeld' : null)));
    final alt = await add('2026-01-05', 'Ausgabe', cat: 'Auto');
    final neu1 = await add('2026-11-05', 'Ausgabe', cat: 'Auto');
    final neu2 = await add('2026-11-06', 'Ausgabe', cat: 'Auto');
    final tr = await add('2026-11-07', 'Transfer');
    await repo.setClosingDate('2026-06-30');
    final r = await repo.bulkRecategorize([alt, neu1, neu2, tr], category: 'Reise', sub: 'Hotel');
    expect((r.done, r.closed, r.skipped), (2, 1, 1));
    final rows = {for (final b in await repo.watchAllBookings().first) b.id: b};
    expect(rows[neu1]!.category, 'Reise');
    expect(rows[neu1]!.subcategory, 'Hotel');
    expect(rows[alt]!.category, 'Auto');
    expect(rows[tr]!.category, isNull);
    final d = await repo.bulkDeleteBookings([alt, neu1, tr]);
    expect((d.done, d.closed), (2, 1));
    expect((await repo.watchAllBookings().first).map((b) => b.id).toSet(), {alt, neu2});
    await db.close();
  });
}
