import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/import/reittagebuch_import.dart';
import 'package:flutter_test/flutter_test.dart';

/// Optionaler Test mit einer eigenen Excel-Datei. Pfad über REITTAGEBUCH_XLSX, sonst übersprungen.
/// Prüft nur allgemeine Eigenschaften; keine Zahlen aus echten Daten im Repository.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final path = Platform.environment['REITTAGEBUCH_XLSX'];
  final skip = path == null || !File(path).existsSync() ? 'REITTAGEBUCH_XLSX nicht gesetzt' : null;

  test('Platzierung zerlegen', () {
    final p = ReittagebuchImporter.parsePlacing('Platz 2 von 3, Note 6,8');
    expect((p.place, p.field, p.grade), (2, 3, 6.8));
    expect(ReittagebuchImporter.parsePlacing(null).place, isNull);
    expect(ReittagebuchImporter.classOf('RA1/1'), 'RA');
    expect(ReittagebuchImporter.classOf('A6/1'), 'A');
  });

  test('Eigenes Reittagebuch (optional) einlesen, vergleichen, wiederholen', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    final bytes = File(path!).readAsBytesSync();
    final sw = Stopwatch()..start();
    final report = await ReittagebuchImporter.run(repo, bytes, 'test.xlsx');
    // ignore: avoid_print
    print('Dauer ${sw.elapsed}');
    for (final l in report.lines) {
      // ignore: avoid_print
      print('${l.label}: gefunden ${l.found}, neu ${l.added}, vorhanden ${l.existing}');
    }
    for (final p in report.problems.take(15)) {
      // ignore: avoid_print
      print('Problem: $p');
    }
    // ignore: avoid_print
    print('Probleme gesamt: ${report.problems.length}');
    for (final c in report.compareByYear) {
      // ignore: avoid_print
      print('Jahr ${c.label}: Excel ${c.excelCount}/${c.excelHours.toStringAsFixed(1)} h, App ${c.appCount}/${c.appHours.toStringAsFixed(1)} h');
    }
    expect(report.allSame, isTrue);
    final rides = await db.select(db.rides).get();
    expect(rides, isNotEmpty);
    expect(await db.select(db.horses).get(), isNotEmpty);
    // zweiter Lauf: keine Doppelungen
    final again = await ReittagebuchImporter.run(repo, bytes, 'test.xlsx');
    expect(again.lines.every((l) => l.added == 0), isTrue,
        reason: again.lines.where((l) => l.added > 0).map((l) => '${l.label}:${l.added}').join(', '));
    expect((await db.select(db.rides).get()).length, rides.length);
    await db.close();
  }, skip: skip, timeout: const Timeout(Duration(minutes: 5)));
}
