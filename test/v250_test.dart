import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/finance_repo.dart';
import 'package:eigene_app/data/haushalt_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/rueckgaengig.dart';
import 'package:eigene_app/logic/kategorie_vorschlag.dart';
import 'package:flutter_test/flutter_test.dart';

// 2.50.0: Rückgängig (über das Änderungsprotokoll) und „Zuletzt und häufig“ im Buchungsformular.
// Alle Daten sind erfunden.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<String> buchung(Repo repo, String note, {String date = '2026-12-01', String cat = 'Wohnen', String? sub}) =>
      repo.saveBooking(
          data: BookingsCompanion(
              date: Value(date), year: Value(int.parse(date.substring(0, 4))), account: const Value('Giro'),
              category: Value(cat), subcategory: Value(sub), note: Value(note), amount: const Value(10), kind: const Value('Ausgabe')));

  Future<List<Booking>> alle(Repo repo) => repo.watchAllBookings().first;

  test('Rückgängig nach Löschen: Buchung ist wieder da, unverändert', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    final id = await buchung(repo, 'Miete', sub: 'Kalt');
    final m = await repo.rueckMarke();
    await repo.softDelete(db.bookings, id);
    expect(await alle(repo), isEmpty);
    expect(await repo.aenderungenSeit(m), 1);
    expect(await repo.rueckgaengigSeit(m), 1);
    final b = (await alle(repo)).single;
    expect(b.note, 'Miete');
    expect(b.subcategory, 'Kalt');
    // Ein zweites Rückgängig mit derselben Marke nimmt die Wiederherstellung nicht zurück.
    expect(await repo.aenderungenSeit(m), greaterThan(0));
    await db.close();
  });

  test('Rückgängig nach Mehrfachänderung: alte Kategorien kommen zurück', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    final a = await buchung(repo, 'A', cat: 'Wohnen', sub: 'Strom');
    final b = await buchung(repo, 'B', cat: 'Essen');
    final m = await repo.rueckMarke();
    final r = await repo.bulkRecategorize([a, b], category: 'Haushalt', sub: 'Sonstiges');
    expect(r.done, 2);
    expect((await alle(repo)).every((x) => x.category == 'Haushalt'), isTrue);
    await repo.rueckgaengigSeit(m);
    final nach = {for (final x in await alle(repo)) x.note: x};
    expect(nach['A']!.category, 'Wohnen');
    expect(nach['A']!.subcategory, 'Strom');
    expect(nach['B']!.category, 'Essen');
    expect(nach['B']!.subcategory, isNull);
    await db.close();
  });

  test('Rückgängig nach Kopie: die Kopie verschwindet, das Original bleibt', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await buchung(repo, 'Original');
    final m = await repo.rueckMarke();
    await buchung(repo, 'Kopie', date: '2026-12-17');
    expect(await alle(repo), hasLength(2));
    await repo.rueckgaengigSeit(m);
    expect((await alle(repo)).single.note, 'Original');
    await db.close();
  });

  test('Rückgängig nach Fahrzeug löschen: auch die mitgelöschten Kosten kommen zurück', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    final v = await repo.saveVehicle(data: const VehiclesCompanion(name: Value('Testauto')));
    for (final d in ['2026-01-05', '2026-02-05']) {
      await repo.saveCarItem(
          data: CarItemsCompanion(vehicleId: Value(v), kind: const Value('kraftstoff'), date: Value(d), amount: const Value(50)));
    }
    final m = await repo.rueckMarke();
    await repo.deleteVehicle(v);
    expect(await repo.aenderungenSeit(m), 3);
    await repo.rueckgaengigSeit(m);
    final fz = await (db.select(db.vehicles)..where((t) => t.deleted.equals(false))).get();
    final items = await (db.select(db.carItems)..where((t) => t.deleted.equals(false))).get();
    expect(fz.single.name, 'Testauto');
    expect(items, hasLength(2));
    await db.close();
  });

  test('Nichts geändert: keine Rückgängig-Leiste nötig', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    final m = await repo.rueckMarke();
    expect(await repo.aenderungenSeit(m), 0);
    expect(await repo.rueckgaengigSeit(m), 0);
    await db.close();
  });

  Booking bk(String date, String cat, {String? sub, String kind = 'Ausgabe', String at = '12:00:00'}) => Booking(
        id: '$date$cat$sub$at', updatedAt: 0, updatedBy: 'x', deleted: false, createdAt: 0,
        date: date, year: int.parse(date.substring(0, 4)), at: at, account: 'Giro', category: cat, subcategory: sub,
        amount: 10, kind: kind, oneOff: false, source: 'app');

  group('Zuletzt und häufig', () {
    final heute = DateTime(2026, 12, 17);

    test('erst die drei jüngsten, dann die häufigsten, ohne Doppelte, höchstens sechs', () {
      final l = [
        for (var i = 1; i <= 9; i++) bk('2026-0${(i % 9) + 1}-10', 'Essen', sub: 'Supermarkt'),
        for (var i = 1; i <= 5; i++) bk('2026-03-1$i', 'Auto', sub: 'Tanken'),
        for (var i = 1; i <= 3; i++) bk('2026-04-1$i', 'Freizeit'),
        bk('2026-05-01', 'Kleidung'),
        bk('2026-05-02', 'Geschenke'),
        bk('2026-12-16', 'Reiten', sub: 'Stall'),
        bk('2026-12-15', 'Arzt'),
        bk('2026-12-14', 'Reiten', sub: 'Stall'),
        bk('2026-12-13', 'Essen', sub: 'Supermarkt'),
        bk('2027-01-01', 'Zukunft'), // vorausgeplant: zählt nicht
        bk('2026-12-12', 'Gehalt', kind: 'Einkommen'),
      ];
      final v = kategorieVorschlaege(l, kind: 'Ausgabe', heute: heute);
      final texte = v.map((x) => x.text).toList();
      expect(texte.sublist(0, 5), ['Reiten › Stall', 'Arzt', 'Essen › Supermarkt', 'Auto › Tanken', 'Freizeit']);
      expect(['Kleidung', 'Geschenke'], contains(texte[5]));
      expect(v.length, 6);
      expect(v.firstWhere((x) => x.kategorie == 'Essen').anzahl, 10);
    });

    test('nur passende Art, ausgeblendete Kategorien fallen weg, Transfer ohne Vorschläge', () {
      final l = [bk('2026-12-10', 'Gehalt', kind: 'Einkommen'), bk('2026-12-11', 'Alt'), bk('2026-12-09', 'Essen')];
      expect(kategorieVorschlaege(l, kind: 'Einkommen', heute: heute).single.kategorie, 'Gehalt');
      expect(kategorieVorschlaege(l, kind: 'Ausgabe', heute: heute, sichtbar: {'Essen'}).single.kategorie, 'Essen');
      expect(kategorieVorschlaege(l, kind: 'Transfer', heute: heute), isEmpty);
    });
  });
}
