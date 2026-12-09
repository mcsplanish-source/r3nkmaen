import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/finance_repo.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sport_repo.dart';
import 'package:eigene_app/data/work_repo.dart';
import 'package:flutter_test/flutter_test.dart';


/// Simuliert eine alte Datenbank: die Protokoll-Trigger kennen die entfernten Spalten nicht.
Future<void> dropLogTriggers(AppDatabase db) async {
  final rows = await db.customSelect("SELECT name FROM sqlite_master WHERE type = 'trigger'").get();
  for (final r in rows) {
    await db.customStatement('DROP TRIGGER ${r.read<String>('name')}');
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('Datenbank der Version 3 wird auf 4 gehoben, Daten bleiben', () async {
    final dir = Directory.systemTemp.createTempSync('eigene_app_mig');
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase.file(file);
    var repo = await Repo.open(db);
    await repo.saveTask(title: 'Bleibt', area: 'Reiten', priority: 'hoch', status: 'offen');
    await dropLogTriggers(db);
    for (final c in ['to_account', 'at', 'description', 'one_off']) {
      await db.customStatement('ALTER TABLE bookings DROP COLUMN $c');
    }
    await dropLogTriggers(db);
    for (final c in ['repeat', 'due_day', 'start_month']) {
      await db.customStatement('ALTER TABLE tasks DROP COLUMN $c');
    }
    for (final t in ['vehicles', 'car_items', 'med_bills', 'work_days', 'sport_runs', 'sport_sets', 'sport_other']) {
      await db.customStatement('DROP TABLE $t');
    }
    await db.customStatement('PRAGMA user_version = 3');
    await db.close();
    db = AppDatabase.file(file);
    repo = await Repo.open(db);
    expect(await db.select(db.bookings).get(), isEmpty);
    await repo.saveBooking(data: BookingsCompanion(date: const Value('2026-01-01'), year: const Value(2026), amount: const Value(1), oneOff: const Value(true)));
    expect((await db.select(db.bookings).get()).single.oneOff, isTrue);
    expect((await repo.watchTasks().first).single.title, 'Bleibt');
    await db.close();
  });

  test('Datenbank der Version 4 wird auf 5 gehoben (Aufgaben-Turnus, Haushalt-Tabellen)', () async {
    final dir = Directory.systemTemp.createTempSync('eigene_app_mig5');
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase.file(file);
    var repo = await Repo.open(db);
    await repo.saveTask(title: 'Bleibt', area: 'Reiten', priority: 'hoch', status: 'offen');
    await dropLogTriggers(db);
    for (final c in ['repeat', 'due_day', 'start_month']) {
      await db.customStatement('ALTER TABLE tasks DROP COLUMN $c');
    }
    for (final t in ['vehicles', 'car_items', 'med_bills', 'work_days', 'sport_runs', 'sport_sets', 'sport_other']) {
      await db.customStatement('DROP TABLE $t');
    }
    await db.customStatement('PRAGMA user_version = 4');
    await db.close();
    db = AppDatabase.file(file);
    repo = await Repo.open(db);
    final t = (await repo.watchTasks().first).single;
    expect(t.title, 'Bleibt');
    expect(t.repeat, isNull);
    expect(await db.select(db.vehicles).get(), isEmpty);
    expect(await db.select(db.carItems).get(), isEmpty);
    expect(await db.select(db.medBills).get(), isEmpty);
    await db.close();
  });

  test('Datenbank der Version 5 wird auf 6 gehoben (Arbeitstage)', () async {
    final dir = Directory.systemTemp.createTempSync('eigene_app_mig6');
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase.file(file);
    var repo = await Repo.open(db);
    await repo.saveTask(title: 'Bleibt', area: 'Reiten', priority: 'hoch', status: 'offen');
    await db.customStatement('DROP TABLE work_days');
    for (final t in ['sport_runs', 'sport_sets', 'sport_other']) {
      await db.customStatement('DROP TABLE $t');
    }
    await db.customStatement('PRAGMA user_version = 5');
    await db.close();
    db = AppDatabase.file(file);
    repo = await Repo.open(db);
    expect((await repo.watchTasks().first).single.title, 'Bleibt');
    await repo.saveWorkDay('2026-12-01', change: 'Urlaub');
    expect((await db.select(db.workDays).get()).single.change, 'Urlaub');
    await db.close();
  });

  test('Datenbank der Version 6 wird auf 7 gehoben (Sport)', () async {
    final dir = Directory.systemTemp.createTempSync('eigene_app_mig7');
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase.file(file);
    var repo = await Repo.open(db);
    await repo.saveWorkDay('2026-12-01', change: 'Urlaub');
    for (final t in ['sport_runs', 'sport_sets', 'sport_other']) {
      await db.customStatement('DROP TABLE $t');
    }
    await db.customStatement('PRAGMA user_version = 6');
    await db.close();
    db = AppDatabase.file(file);
    repo = await Repo.open(db);
    expect((await db.select(db.workDays).get()).single.change, 'Urlaub');
    await repo.saveRun(data: const SportRunsCompanion(date: Value('2026-12-02'), km: Value(5)));
    expect((await db.select(db.sportRuns).get()).single.km, 5);
    await db.close();
  });

  test('Datenbank der Version 7 wird auf 8 gehoben (Änderungsprotokoll)', () async {
    final dir = Directory.systemTemp.createTempSync('eigene_app_mig8');
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase.file(file);
    var repo = await Repo.open(db);
    await repo.saveTask(title: 'Bleibt', area: 'Reiten', priority: 'hoch', status: 'offen');
    await dropLogTriggers(db);
    await db.customStatement('DROP TABLE change_log');
    await db.customStatement('PRAGMA user_version = 7');
    await db.close();
    db = AppDatabase.file(file);
    repo = await Repo.open(db);
    expect((await repo.watchTasks().first).single.title, 'Bleibt');
    expect(await db.select(db.changeLog).get(), isEmpty);
    await repo.saveTask(title: 'Neu', area: 'Reiten', priority: 'hoch', status: 'offen');
    expect((await db.select(db.changeLog).get()).single.tbl, 'tasks');
    await db.close();
  });

  test('Datenbank der Version 8 wird auf 9 gehoben (Zuchtname)', () async {
    final dir = Directory.systemTemp.createTempSync('eigene_app_mig9');
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase.file(file);
    var repo = await Repo.open(db);
    await repo.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
    await dropLogTriggers(db);
    await db.customStatement('ALTER TABLE horses DROP COLUMN breeding_name');
    await db.customStatement('PRAGMA user_version = 8');
    await db.close();
    db = AppDatabase.file(file);
    repo = await Repo.open(db);
    final h = (await repo.watchHorses().first).single;
    expect(h.name, 'Testpferd');
    expect(h.breedingName, isNull);
    await db.close();
  });
}
