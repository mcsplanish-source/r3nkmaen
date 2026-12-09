import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sport_repo.dart';
import 'package:eigene_app/data/vorlagen_repo.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  zuchtnameTest();

  test('Krafttag aus Vorlage: gleiche Sätze, zuletzt benutzte Gewichte, Reihenfolge zählt weiter', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    Future<void> add(String date, int ord, String ex, int setNo, double kg, int reps) => repo.saveSet(
        data: SportSetsCompanion(
            date: Value(date), ord: Value(ord), exercise: Value(ex), setNo: Value(setNo), kg: Value(kg), reps: Value(reps)));
    await add('2026-01-05', 1, 'Bankdrücken', 1, 60, 8);
    await add('2026-01-05', 1, 'Bankdrücken', 2, 60, 8);
    await add('2026-01-05', 2, 'Rudern', 1, 50, 10);
    final day = (await repo.watchSets().first).where((s) => s.date == '2026-01-05').toList();
    await repo.saveKraftTemplate('Oberkörper', day);
    // Gewicht steigt an einem späteren Tag
    await add('2026-01-12', 1, 'Bankdrücken', 1, 65, 6);

    final tpl = (await repo.watchTemplates(vorlageKraft).first).single;
    expect(tpl.title, 'Oberkörper');
    final n = await repo.applyKraftTemplate('2026-01-19', tpl.data);
    expect(n, 3);
    final neu = (await repo.watchSets().first).where((s) => s.date == '2026-01-19').toList()
      ..sort((a, b) => ((a.ord ?? 0) * 10 + (a.setNo ?? 0)).compareTo((b.ord ?? 0) * 10 + (b.setNo ?? 0)));
    expect(neu.map((s) => s.exercise), ['Bankdrücken', 'Bankdrücken', 'Rudern']);
    expect(neu.map((s) => s.kg), [65, 65, 50]);
    expect(neu.map((s) => s.reps), [8, 8, 10]);
    expect(neu.map((s) => s.ord), [1, 1, 2]);

    // Am selben Tag nochmal: Reihenfolge zählt hinter den vorhandenen weiter
    await repo.applyKraftTemplate('2026-01-19', tpl.data);
    final zwei = (await repo.watchSets().first).where((s) => s.date == '2026-01-19').map((s) => s.ord).toSet();
    expect(zwei, {1, 2, 3, 4});

    await repo.deleteTemplate(tpl.id);
    expect(await repo.watchTemplates(vorlageKraft).first, isEmpty);
    await db.close();
  });
}

void zuchtnameTest() {
  test('Pferd: Zuchtname wird gespeichert, Name bleibt für Zuordnungen', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    final id = await repo.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
    await repo.saveHorse(id: id, data: const HorsesCompanion(name: Value('Testpferd'), breedingName: Value('Testpferd vom Testhof')));
    final h = (await repo.watchHorses().first).single;
    expect(h.name, 'Testpferd');
    expect(h.breedingName, 'Testpferd vom Testhof');
    await db.close();
  });
}
