import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sport_repo.dart';
import 'package:eigene_app/import/sport_import.dart';
import 'package:eigene_app/logic/sport.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/haushalt_fixture.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('Auswertung: Läufe, Kraft, Reiten, Sporttage', () {
    SportRun run(String d, double km, int sec, int hr) => SportRun(
        id: d, updatedAt: 1, updatedBy: 'x', deleted: false, createdAt: 1, state: 'erledigt', date: d, km: km, seconds: sec, pulseAvg: hr, kind: 'Dauerlauf', shoes: 'A');
    SportSet set(String d, double kg, int reps) => SportSet(
        id: '$d$kg', updatedAt: 1, updatedBy: 'x', deleted: false, createdAt: 1, state: 'erledigt', date: d, exercise: 'Kreuzheben', kg: kg, reps: reps);
    final y = computeSport(2026,
        runs: [run('2026-01-02', 10, 3600, 140), run('2026-01-05', 5, 1500, 150)],
        sets: [set('2026-01-02', 50, 10), set('2026-01-02', 60, 5)],
        others: [],
        rides: [],
        dienstsportDays: {'2026-01-03', '2025-01-01'});
    expect(y.runs, 2);
    expect(y.runKm, 15);
    expect(y.avgPace, closeTo(340, 0.01));
    expect(y.fastestPace, 300);
    expect(y.avgHr, 145);
    expect(y.kraftDays, 1);
    expect(y.volume, 800);
    expect(y.sportDays, 2);
    expect(y.units, 3);
    expect(y.dienstsport, 1);
    expect(y.exercises['Kreuzheben']!.maxKg, 60);
    expect(paceText(442.5), '7:23 min/km');
  });

  test('Übernahme Sport (erfundene Daten) und Auswertung', () async {
    final dir = Directory.systemTemp.createTempSync('eigene_app_sport');
    final db = AppDatabase.file(File('${dir.path}/db.sqlite'));
    final repo = await Repo.open(db);
    final bytes = arbeitSportFixture();
    final rep = await SportImporter.run(repo, bytes);
    expect(rep.runs, 4);
    expect(rep.sets, 4);
    expect(rep.others, 1);
    expect(rep.problems, hasLength(4));
    expect(rep.problems.any((p) => p.contains('als Text')), isTrue);
    expect(rep.problems.any((p) => p.contains('keine Übung')), isTrue);
    expect(rep.problems.any((p) => p.contains('keine Sportart')), isTrue);
    expect(rep.problems.any((p) => p.contains('„Reiten“ enthält 1')), isTrue);
    final again = await SportImporter.run(repo, bytes);
    expect(again.runs + again.sets + again.others, 0);
    expect(again.skipped, 4 + 4 + 1);
    final y = computeSport(2026,
        runs: await repo.watchRuns().first,
        sets: await repo.watchSets().first,
        others: await repo.watchOtherSport().first,
        rides: []);
    expect(y.runs, 3);
    expect(y.runKm, closeTo(27.5, 0.001));
    expect(y.runSec, 3600 + 1650 + 4500);
    expect(y.longestRun, 12.5);
    expect(paceText(y.fastestPace!), '5:30 min/km');
    expect(y.avgPace, closeTo(9750 / 27.5, 0.001));
    expect(y.avgHr, 142);
    expect(y.kraftDays, 3);
    expect(y.sets, 4);
    expect(y.reps, 32); // Text-Zahlen zählen im Programm mit
    expect(y.volume, closeTo(480 + 420 + 500 + 440, 0.001));
    expect(y.others, 1);
    expect(y.units, 7);
    expect(y.sportDays, 5);
    final jan = y.months[0];
    expect(jan.runs, 2);
    expect(jan.runKm, closeTo(15, 0.001));
    expect(jan.avgHr, 145);
    expect(jan.sets, 3);
    expect(jan.kraftDays, 2);
    expect(jan.volume, closeTo(1400, 0.001));
    expect(y.months[1].sportDays, 1); // Lauf und Kraft am selben Tag
    final ex = y.exercises;
    expect(ex['Kreuzheben']!.sets, 2);
    expect(ex['Kreuzheben']!.maxKg, 70);
    expect(ex['Kniebeuge']!.maxKg, 55);
    expect(y.shoes.keys, containsAll(['Schuh A', 'Schuh B']));
    expect(y.shoes['Schuh A']!.km, closeTo(15, 0.001));
    await db.close();
  });

  // Optional: eigene Mappe prüfen (HAUSHALT_XLSX=/pfad/mappe.xlsx). Nur allgemeine Eigenschaften.
  final path = Platform.environment['HAUSHALT_XLSX'];
  test('Eigene Mappe (optional): Sport-Übernahme wiederholbar', () async {
    final dir = Directory.systemTemp.createTempSync('eigene_app_sport');
    final db = AppDatabase.file(File('${dir.path}/db.sqlite'));
    final repo = await Repo.open(db);
    final bytes = await File(path!).readAsBytes();
    final rep = await SportImporter.run(repo, bytes);
    final again = await SportImporter.run(repo, bytes);
    expect(again.runs + again.sets + again.others, 0);
    expect(again.skipped, rep.runs + rep.sets + rep.others);
    await db.close();
  }, skip: path == null ? 'HAUSHALT_XLSX nicht gesetzt' : false);
}
