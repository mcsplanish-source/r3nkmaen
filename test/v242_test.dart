import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:eigene_app/data/auswahl_pflege.dart';
import 'package:eigene_app/data/closing.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/finance_repo.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:flutter_test/flutter_test.dart';

// 2.42.0: Umbenennen in Auswahllisten zieht überall mit. Alle Daten sind erfunden.

BookingsCompanion bk(String date, String cat, String? sub, {String acc = 'Giro', double amt = 10}) => BookingsCompanion(
    date: Value(date), year: Value(int.parse(date.substring(0, 4))), account: Value(acc),
    category: Value(cat), subcategory: Value(sub), amount: Value(amt), kind: const Value('Ausgabe'));

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late Repo repo;

  setUp(() async {
    db = AppDatabase.memory();
    repo = await Repo.open(db);
  });
  tearDown(() => db.close());

  Future<List<Booking>> bookings() => repo.watchAllBookings().first;
  Future<Choice> choice(String list, String label) async =>
      (await repo.watchChoices(list).first).firstWhere((c) => c.label == label);
  Future<Map> data(String type) async =>
      jsonDecode((await (db.select(db.entries)..where((t) => t.type.equals(type) & t.deleted.equals(false))).get()).single.data) as Map;

  test('Unterkategorie umbenennen: Buchungen, Vorlagen und Fixkosten der Kategorie ziehen mit', () async {
    await repo.addChoice('finKategorie', 'Pferd');
    await repo.addChoice('finUnter:Pferd', 'Heu');
    await repo.saveBooking(data: bk('2024-03-01', 'Pferd', 'Heu'));
    await repo.saveBooking(data: bk('2026-01-01', 'Pferd', 'Heu'));
    await repo.saveBooking(data: bk('2026-01-02', 'Haus', 'Heu')); // andere Kategorie bleibt
    await repo.addFixCost('Pferd', 'Heu');
    await repo.saveEntry(type: recurringType, title: 'Heu-Abo', data: jsonEncode({'category': 'Pferd', 'sub': 'Heu', 'amount': 5}));
    expect((await repo.usedValues('finUnter:Pferd'))['Heu'], 4);

    await repo.updateChoice((await choice('finUnter:Pferd', 'Heu')).id, label: 'Raufutter');

    final b = await bookings();
    expect(b.where((x) => x.subcategory == 'Raufutter'), hasLength(2));
    expect(b.singleWhere((x) => x.category == 'Haus').subcategory, 'Heu');
    expect((await data(recurringType))['sub'], 'Raufutter');
    expect((await data(fixType))['sub'], 'Raufutter');
    expect(await repo.choiceLabels('finUnter:Pferd'), ['Raufutter']);
    expect(b.length, 3, reason: 'nichts gelöscht');
  });

  test('Kategorie umbenennen: Buchungen, Budget, Fixkosten, Vorlage und Unterkategorien ziehen mit', () async {
    await repo.addChoice('finKategorie', 'Pferd');
    await repo.addChoice('finUnter:Pferd', 'Heu');
    await repo.saveBooking(data: bk('2025-05-01', 'Pferd', 'Heu'));
    await repo.setBudget('Pferd', 300);
    await repo.addFixCost('Pferd', 'Heu');
    await repo.saveEntry(type: recurringType, title: 'Abo', data: jsonEncode({'category': 'Pferd', 'sub': 'Heu', 'amount': 5}));

    await repo.updateChoice((await choice('finKategorie', 'Pferd')).id, label: 'Pferde');

    expect((await bookings()).single.category, 'Pferde');
    expect(FinanzenRepo.budgetMap(await repo.watchBudgets().first), {'Pferde': 300});
    expect(FinanzenRepo.fixList(await repo.watchFixCosts().first), [('Pferde', 'Heu')]);
    expect((await data(recurringType))['category'], 'Pferde');
    expect(await repo.choiceLabels('finUnter:Pferde'), ['Heu']);
    expect(await repo.choiceLabels('finUnter:Pferd'), isEmpty);
    expect(await repo.choiceLabels('finKategorie'), ['Pferde']);
  });

  test('Zusammenführen zweier Kategorien: Budget des Ziels gilt, Unterkategorien vereint', () async {
    for (final c in ['A', 'B']) {
      await repo.addChoice('finKategorie', c);
      await repo.addChoice('finUnter:$c', 'X');
      await repo.saveBooking(data: bk('2026-02-01', c, 'X'));
    }
    await repo.addChoice('finUnter:A', 'Y');
    await repo.setBudget('A', 10);
    await repo.setBudget('B', 20);

    await repo.updateChoice((await choice('finKategorie', 'A')).id, label: 'B');

    expect((await bookings()).map((b) => b.category).toSet(), {'B'});
    expect(await repo.choiceLabels('finKategorie'), ['B']);
    expect(FinanzenRepo.budgetMap(await repo.watchBudgets().first), {'B': 20});
    expect((await repo.choiceLabels('finUnter:B')).toSet(), {'X', 'Y'});
  });

  test('Abschlusstag: ohne Bestätigung ändert sich nichts, mit Bestätigung alles', () async {
    await repo.addChoice('finKategorie', 'Alt');
    await repo.saveBooking(data: bk('2025-06-01', 'Alt', null));
    await repo.saveBooking(data: bk('2026-06-01', 'Alt', null));
    await repo.setClosingDate('2025-12-31');
    expect(await repo.lockedUses('finKategorie', 'Alt'), 1);

    final id = (await choice('finKategorie', 'Alt')).id;
    await expectLater(repo.updateChoice(id, label: 'Neu'), throwsA(isA<StateError>()));
    expect((await bookings()).map((b) => b.category).toSet(), {'Alt'}, reason: 'alles oder nichts');
    expect(await repo.choiceLabels('finKategorie'), ['Alt']);

    await repo.updateChoice(id, label: 'Neu', includeClosed: true);
    expect((await bookings()).map((b) => b.category).toSet(), {'Neu'});
    // Die Sperre gilt danach wieder
    await expectLater(repo.saveBooking(data: bk('2025-07-01', 'Neu', null)), throwsA(predicate(isClosingError)));
  });

  test('Löschen: ohne Ziel bleiben alte Einträge, mit Ziel werden sie umgehängt', () async {
    final h = await repo.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
    await repo.addChoice('trainer', 'Müller');
    await repo.addChoice('trainer', 'Schmidt');
    await repo.addChoice('trainer', 'Meier');
    await repo.saveRide(data: RidesCompanion(date: const Value('2026-01-01'), horseId: Value(h), trainer: const Value('Müller')));
    await repo.saveRide(data: RidesCompanion(date: const Value('2026-01-02'), horseId: Value(h), trainer: const Value('Schmidt')));

    await repo.deleteChoiceTo((await choice('trainer', 'Müller')).id);
    expect(await repo.choiceLabels('trainer'), ['Schmidt', 'Meier']);
    final used = await repo.usedValues('trainer');
    expect(used, {'Müller': 1, 'Schmidt': 1}, reason: 'Müller steht noch in der alten Reiteinheit');

    await repo.deleteChoiceTo((await choice('trainer', 'Schmidt')).id, moveTo: 'Meier');
    expect(await repo.usedValues('trainer'), {'Müller': 1, 'Meier': 1});
    expect(await repo.choiceLabels('trainer'), ['Meier']);

    // Alter Begriff ohne Listeneintrag lässt sich trotzdem umbenennen
    await repo.renameInRecords('trainer', 'Müller', 'Meier');
    expect(await repo.usedValues('trainer'), {'Meier': 2});
  });

  test('Unterkategorie in andere Kategorie verschieben', () async {
    await repo.addChoice('finUnter:Auto', 'Parken');
    await repo.saveBooking(data: bk('2026-03-01', 'Auto', 'Parken'));
    await repo.saveBooking(data: bk('2026-03-02', 'Auto', 'Sprit'));
    await repo.addFixCost('Auto', 'Parken');
    await repo.saveEntry(type: recurringType, title: 'P', data: jsonEncode({'category': 'Auto', 'sub': 'Parken'}));

    await repo.moveSubcategory('Auto', 'Parken', 'Wohnen');

    final b = await bookings();
    expect(b.singleWhere((x) => x.subcategory == 'Parken').category, 'Wohnen');
    expect(b.singleWhere((x) => x.subcategory == 'Sprit').category, 'Auto');
    expect((await data(recurringType))['category'], 'Wohnen');
    expect(FinanzenRepo.fixList(await repo.watchFixCosts().first), [('Wohnen', 'Parken')]);
    expect(await repo.choiceLabels('finUnter:Auto'), isEmpty);
    expect(await repo.choiceLabels('finUnter:Wohnen'), ['Parken']);
  });

  test('Konto in Auswahllisten umbenennen nimmt Startsaldo und Vorlagen mit', () async {
    await repo.ensureAccountChoice('Giro');
    await repo.setStartBalance('Giro', 100);
    await repo.saveBooking(data: bk('2026-01-01', 'X', null, acc: 'Giro'));
    await repo.saveEntry(type: recurringType, title: 'Miete', data: jsonEncode({'account': 'Giro', 'toAccount': 'Spar'}));

    await repo.updateChoice((await choice('konto', 'Giro')).id, label: 'Hauskonto');

    expect((await bookings()).single.account, 'Hauskonto');
    expect(await repo.setting('startsaldo:Hauskonto'), '100.0');
    expect((await data(recurringType))['account'], 'Hauskonto');
    expect((await data(recurringType))['toAccount'], 'Spar');
  });

  test('Konto mit gesperrten Buchungen: Umbenennen nach Bestätigung', () async {
    await repo.saveBooking(data: bk('2025-06-01', 'X', null, acc: 'Alt'));
    await repo.setClosingDate('2025-12-31');
    await expectLater(repo.renameAccount('Alt', 'Neu'), throwsA(isA<StateError>()));
    await repo.renameAccount('Alt', 'Neu', includeClosed: true);
    expect((await bookings()).single.account, 'Neu');
  });

  test('Wissen: Begriff in JSON-Feldern (Bücher, Links, Stallungen) zieht mit', () async {
    await repo.saveEntry(type: 'buch', title: 'B1', data: jsonEncode({'stand': 'gelesen', 'autor': 'X'}));
    await repo.saveEntry(type: 'stall', title: 'S1', data: jsonEncode({'ausrichtung': 'Sport'}));
    await repo.saveEntry(type: 'link', title: 'L1', data: jsonEncode({'ausrichtung': 'Sport'}));
    await repo.updateChoice((await choice('buchStand', 'gelesen')).id, label: 'fertig');
    await repo.updateChoice((await choice('ausrichtung', 'Sport')).id, label: 'Turniersport');
    expect((await data('buch'))['stand'], 'fertig');
    expect((await data('buch'))['autor'], 'X');
    expect((await data('stall'))['ausrichtung'], 'Turniersport');
    expect((await data('link'))['ausrichtung'], 'Turniersport');
  });

  test('Personen umbenennen: Reiter und Pferdekalender ziehen mit', () async {
    final h = await repo.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
    await repo.saveRide(data: RidesCompanion(date: const Value('2026-01-01'), horseId: Value(h), rider: const Value('Andere')));
    await repo.updateChoice((await choice('personen', 'Andere')).id, label: 'Lisa');
    final r = await (db.select(db.rides)).get();
    expect(r.single.rider, 'Lisa');
  });

  test('Unveränderte Regelbuchung gilt nach Umbenennen weiter als unverändert', () async {
    await repo.addChoice('finKategorie', 'Miete');
    await repo.saveRecurring(name: 'Miete', now: DateTime(2026, 12, 1), data: {
      'category': 'Miete', 'amount': 500.0, 'every': 'monthly', 'start': '2026-12-20', 'account': 'Giro', 'kind': 'Ausgabe',
    });
    final before = (await bookings()).single;
    expect(FinanzenRepo.recEdited(before), isFalse);
    await repo.updateChoice((await choice('finKategorie', 'Miete')).id, label: 'Wohnen');
    final after = (await bookings()).single;
    expect(after.category, 'Wohnen');
    expect(FinanzenRepo.recEdited(after), isFalse);
  });

  test('Ausgaben-Kategorie (alte Liste) ändert keine Finanzbuchungen mehr', () async {
    await repo.saveBooking(data: bk('2026-01-01', 'Sonstiges', null));
    await repo.updateChoice((await choice('ausgabeKategorie', 'Sonstiges')).id, label: 'Anderes');
    expect((await bookings()).single.category, 'Sonstiges');
  });
}
