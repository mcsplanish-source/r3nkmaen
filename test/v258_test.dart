// 2.58.0: Sammel-Umbenennen von Kraft-Übungen und Sportarten. Alle Daten sind erfunden.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:eigene_app/data/auswahl_pflege.dart';
import 'package:eigene_app/data/closing.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/defaults.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sport_repo.dart';
import 'package:eigene_app/logic/bestleistung.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late Repo repo;
  setUp(() async {
    db = AppDatabase.memory();
    repo = await Repo.open(db);
  });
  tearDown(() => db.close());

  Future<void> satz(String d, String ex, double kg, {String state = 'erledigt'}) => repo.saveSet(
      data: SportSetsCompanion(date: Value(d), exercise: Value(ex), kg: Value(kg), reps: const Value(5), state: Value(state)));

  Future<List<SportSet>> sets() => repo.watchSetsAll().first;

  test('Listen sind abgeleitet und ohne eigene Einträge', () async {
    expect(defaultLists.map((d) => d.key), containsAll(['sportUebung', 'sportart']));
    expect(abgeleiteteListen, {'sportUebung', 'sportart'});
    expect(await repo.choiceLabels('sportUebung'), isEmpty);
  });

  test('Übungen: Zählung, Umbenennen, Zusammenführen; andere Übungen bleiben; Bestleistungen folgen', () async {
    await satz('2026-01-05', 'Kniebeuge', 100);
    await satz('2026-01-12', 'Kniebeuge', 105);
    await satz('2026-01-12', 'Kniebeugen', 90);
    await satz('2026-02-01', 'Kniebeuge', 110, state: 'geplant'); // zählt mit, ist ein Eintrag
    await satz('2026-02-02', 'Rudern', 60);
    expect(await repo.usedValues('sportUebung'), {'Kniebeuge': 3, 'Kniebeugen': 1, 'Rudern': 1});

    await repo.renameInRecords('sportUebung', 'Kniebeuge', 'Kniebeugen');
    final s = await sets();
    expect(s.where((x) => x.exercise == 'Kniebeugen'), hasLength(4));
    expect(s.where((x) => x.exercise == 'Rudern'), hasLength(1));
    expect(await repo.usedValues('sportUebung'), {'Kniebeugen': 4, 'Rudern': 1});
    // Änderungen tragen neuen Zeitstempel (Abgleich)
    expect(s.firstWhere((x) => x.exercise == 'Kniebeugen' && x.kg == 100).updatedAt, greaterThan(0));

    final b = bestleistungen(runs: const [], sets: s, others: const []);
    expect(b.kraft.keys, ['Kniebeugen', 'Rudern']);
    expect(b.kraft['Kniebeugen']!.first.beste.wert, '105 kg');
  });

  test('Sportarten umbenennen, nur Anderer Sport', () async {
    await repo.saveOtherSport(data: const SportOtherCompanion(date: Value('2026-03-01'), sport: Value('Radfaren')));
    await repo.saveOtherSport(data: const SportOtherCompanion(date: Value('2026-03-02'), sport: Value('Radfaren')));
    await satz('2026-03-01', 'Radfaren', 10); // Übung gleichen Namens bleibt unberührt
    expect(await repo.usedValues('sportart'), {'Radfaren': 2});
    await repo.renameInRecords('sportart', 'Radfaren', 'Radfahren');
    expect((await repo.watchOtherSportAll().first).map((x) => x.sport).toSet(), {'Radfahren'});
    expect((await sets()).single.exercise, 'Radfaren');
  });

  test('Abschlusstag: ohne Zustimmung Fehler und nichts geändert, mit Zustimmung umgeschrieben', () async {
    await satz('2025-12-01', 'Kniebeuge', 100);
    await repo.setClosingDate('2025-12-31');
    expect(await repo.lockedUses('sportUebung', 'Kniebeuge'), 1);
    await expectLater(repo.renameInRecords('sportUebung', 'Kniebeuge', 'Beuge'), throwsStateError);
    expect((await sets()).single.exercise, 'Kniebeuge');
    await repo.renameInRecords('sportUebung', 'Kniebeuge', 'Beuge', includeClosed: true);
    expect((await sets()).single.exercise, 'Beuge');
    expect((await sets()).single.date, '2025-12-01');
  });
}
