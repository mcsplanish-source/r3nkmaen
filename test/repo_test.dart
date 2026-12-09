import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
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

  test('Erster Start legt Auswahllisten und Einstellungen an', () async {
    expect(await repo.choiceLabels('personen'),
        ['Ich', 'Andere']);
    expect(await repo.defaultPerson(), 'Ich');
    expect(await repo.setting('name'), '');
    expect((await repo.choiceLabels('art')).first, 'Dressur');
  });

  test('Änderungen bekommen wachsende Zeitstempel und Gerät', () async {
    await repo.saveTask(title: 'A', area: 'Reiten', priority: 'hoch', status: 'offen');
    await repo.saveTask(title: 'B', area: 'Arbeit', priority: 'mittel', status: 'offen');
    final tasks = await repo.watchTasks().first;
    expect(tasks.length, 2);
    final a = tasks.firstWhere((t) => t.title == 'A');
    final b = tasks.firstWhere((t) => t.title == 'B');
    expect(b.updatedAt, greaterThan(a.updatedAt));
    expect(a.updatedBy, repo.deviceId);
    expect(a.id.length, 36); // UUID
  });

  test('Löschen markiert nur, die Zeile bleibt für den Abgleich', () async {
    await repo.saveTask(title: 'X', area: 'Allgemein', priority: 'mittel', status: 'offen');
    final t = (await repo.watchTasks().first).single;
    await repo.deleteTask(t.id);
    expect(await repo.watchTasks().first, isEmpty);
    final raw = await db.select(db.tasks).get();
    expect(raw.single.deleted, isTrue);
    expect(raw.single.updatedAt, greaterThan(t.updatedAt));
  });

  test('Erledigen setzt Datum, Wiederöffnen löscht es', () async {
    await repo.saveTask(title: 'Y', area: 'Haushalt', priority: 'niedrig', status: 'offen');
    var t = (await repo.watchTasks().first).single;
    await repo.setTaskDone(t, true);
    t = (await repo.watchTasks().first).single;
    expect(t.status, 'erledigt');
    expect(t.doneOn, isNotNull);
    await repo.setTaskDone(t, false);
    t = (await repo.watchTasks().first).single;
    expect(t.doneOn, isNull);
  });

  test('Auswahlliste: hinzufügen, doppelt ignorieren, ausblenden, umbenennen', () async {
    await repo.addChoice('trainer', 'Müller');
    await repo.addChoice('trainer', 'müller'); // doppelt
    await repo.addChoice('trainer', 'Schmidt');
    var items = await repo.watchChoices('trainer').first;
    expect(items.map((e) => e.label), ['Müller', 'Schmidt']);
    await repo.updateChoice(items[0].id, hidden: true);
    expect(await repo.choiceLabels('trainer'), ['Schmidt']);
    await repo.updateChoice(items[1].id, label: 'Schmidt-Meier');
    items = await repo.watchChoices('trainer').first;
    expect(items.map((e) => e.label), contains('Schmidt-Meier'));
  });

  test('Einstellung speichern behält Anlagezeitpunkt', () async {
    await repo.setSetting('name', 'Test');
    final first = await (db.select(db.appSettings)..where((t) => t.id.equals('name'))).getSingle();
    await repo.setSetting('name', 'Test2');
    final second = await (db.select(db.appSettings)..where((t) => t.id.equals('name'))).getSingle();
    expect(second.value, 'Test2');
    expect(second.createdAt, first.createdAt);
    expect(second.updatedAt, greaterThan(first.updatedAt));
  });

  test('Zeitstempel überleben einen Neustart (gleiche Datenbank)', () async {
    final dir = await Directory.systemTemp.createTemp('eigene_app_test');
    final file = File('${dir.path}/db.sqlite');
    final d1 = AppDatabase.file(file);
    final r1 = await Repo.open(d1);
    await r1.setSetting('x', '1');
    final stamp1 = r1.clock.last;
    final device = r1.deviceId;
    await d1.close();
    final d2 = AppDatabase.file(file);
    final r2 = await Repo.open(d2);
    expect(r2.deviceId, device);
    expect(r2.clock.next(), greaterThan(stamp1));
    await d2.close();
    await dir.delete(recursive: true);
  });

  test('Sicherung erstellen, prüfen und wiederherstellen', () async {
    final dir = await Directory.systemTemp.createTemp('eigene_app_bak');
    final file = File('${dir.path}/db.sqlite');
    var d = AppDatabase.file(file);
    var r = await Repo.open(d);
    await r.saveTask(title: 'Vorher', area: 'Allgemein', priority: 'mittel', status: 'offen');
    final backup = BackupService(d, file);
    final b = await backup.create('test');
    expect(BackupService.isValidBackup(b.path), isTrue);
    expect(BackupService.isValidBackup(file.path), isTrue);
    final junk = File('${dir.path}/kaputt.sqlite')..writeAsStringSync('keine datenbank');
    expect(BackupService.isValidBackup(junk.path), isFalse);

    await r.saveTask(title: 'Nachher', area: 'Allgemein', priority: 'mittel', status: 'offen');
    expect(await backup.stageRestore(b.path), isTrue);
    await d.close();
    expect(await BackupService.applyPendingRestore(file), isTrue);
    d = AppDatabase.file(file);
    r = await Repo.open(d);
    final titles = (await r.watchTasks().first).map((t) => t.title).toList();
    expect(titles, ['Vorher']);
    // der Stand vor der Wiederherstellung wurde gesichert
    final all = await BackupService(d, file).list();
    expect(all.any((f) => f.path.contains('vor-wiederherstellung')), isTrue);
    await d.close();
    await dir.delete(recursive: true);
  });
}
