import 'dart:io';

import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/protection.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/security.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() => Security.iterations = 500);

  Directory tmp() => Directory.systemTemp.createTempSync('schutz');

  test('Passwort einrichten verschlüsselt die Datenbank, Entsperren mit Passwort und Schlüssel', () async {
    final dir = tmp();
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase.file(file);
    var repo = await Repo.open(db);
    await repo.saveTask(title: 'Geheim', area: 'Reiten', priority: 'hoch', status: 'offen');
    expect(Security.canOpen(file.path, null), isTrue);

    final prot = await Protection.load(dir);
    expect(prot.enabled, isFalse);
    final recovery = await prot.enable(db, 'passwort123');
    expect(prot.enabled, isTrue);
    await db.close();

    // Datei ist nun verschlüsselt
    expect(Security.canOpen(file.path, null), isFalse);
    expect(String.fromCharCodes(file.readAsBytesSync().take(15)), isNot('SQLite format 3'));

    // Neustart: gesperrt, falsches Passwort, richtiges Passwort
    final p2 = await Protection.load(dir);
    expect(p2.enabled, isTrue);
    expect(p2.unlocked, isFalse);
    expect(await p2.unlockWithPassword('falsch'), isFalse);
    expect(await p2.unlockWithPassword('passwort123'), isTrue);
    db = AppDatabase.file(file, key: p2.masterKey);
    repo = await Repo.open(db);
    expect((await repo.watchTasks().first).single.title, 'Geheim');
    await db.close();

    // Wiederherstellungsschlüssel (Schreibweise egal) + neues Passwort
    final p3 = await Protection.load(dir);
    expect(p3.unlockWithRecovery('abc', dbFile: file), isFalse);
    expect(p3.unlockWithRecovery(recovery.toLowerCase().replaceAll('-', ' '), dbFile: file), isTrue);
    await p3.setNewPassword('neuesPasswort');
    final p4 = await Protection.load(dir);
    expect(await p4.unlockWithPassword('passwort123'), isFalse);
    expect(await p4.unlockWithPassword('neuesPasswort'), isTrue);
    expect(Security.sameBytes(p4.masterKey!, p3.masterKey!), isTrue);
  });

  test('Passwort ändern und Schutz wieder aufheben', () async {
    final dir = tmp();
    final file = File('${dir.path}/db.sqlite');
    final db = AppDatabase.file(file);
    final repo = await Repo.open(db);
    await repo.saveTask(title: 'Bleibt', area: 'Reiten', priority: 'hoch', status: 'offen');
    final prot = await Protection.load(dir);
    await prot.enable(db, 'eins');
    expect(await prot.changePassword('falsch', 'zwei'), isFalse);
    expect(await prot.changePassword('eins', 'zwei'), isTrue);
    expect(await prot.disable(db, 'eins'), isFalse);
    expect(await prot.disable(db, 'zwei'), isTrue);
    expect(prot.enabled, isFalse);
    expect(Protection.fileIn(dir).existsSync(), isFalse);
    await db.close();
    expect(Security.canOpen(file.path, null), isTrue);
    final again = AppDatabase.file(file);
    expect((await (await Repo.open(again)).watchTasks().first).single.title, 'Bleibt');
    await again.close();
  });

  test('Abbruch beim Einrichten: offene Datenbank wird beim Start verschlüsselt', () async {
    final dir = tmp();
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase.file(file);
    await Repo.open(db);
    await db.close();
    final key = Security.randomBytes(32);
    final db2 = AppDatabase.file(file, key: key);
    await Repo.open(db2);
    await db2.close();
    expect(Security.canOpen(file.path, key), isTrue);
    expect(Security.canOpen(file.path, null), isFalse);
  });

  test('Sicherungen sind verschlüsselt; fremde Sicherung braucht den Wiederherstellungsschlüssel', () async {
    final dirA = tmp(), dirB = tmp();
    final fileA = File('${dirA.path}/db.sqlite'), fileB = File('${dirB.path}/db.sqlite');
    // Gerät A (geschützt)
    final dbA = AppDatabase.file(fileA);
    final repoA = await Repo.open(dbA);
    await repoA.saveTask(title: 'Von A', area: 'Reiten', priority: 'hoch', status: 'offen');
    final protA = await Protection.load(dirA);
    final recovery = await protA.enable(dbA, 'pw');
    final backupA = BackupService(dbA, fileA, keyProvider: () => protA.masterKey);
    final b = await backupA.create('manuell');
    expect(Security.canOpen(b.path, null), isFalse);
    expect(Security.canOpen(b.path, protA.masterKey), isTrue);
    expect(backupA.needsRecoveryKey(b.path), isFalse);
    await dbA.close();

    // Gerät B (ungeschützt) bekommt die Sicherung
    final dbB = AppDatabase.file(fileB);
    await Repo.open(dbB);
    final backupB = BackupService(dbB, fileB);
    expect(backupB.needsRecoveryKey(b.path), isTrue);
    expect(await backupB.stageRestore(b.path), isFalse);
    expect(await backupB.stageRestore(b.path, backupKey: Security.parseRecovery('0' * 64)), isFalse);
    expect(await backupB.stageRestore(b.path, backupKey: Security.parseRecovery(recovery)), isTrue);
    await dbB.close();
    expect(await BackupService.applyPendingRestore(fileB), isTrue);
    final dbB2 = AppDatabase.file(fileB);
    expect((await (await Repo.open(dbB2)).watchTasks().first).single.title, 'Von A');
    await dbB2.close();
    expect(Security.canOpen(fileB.path, null), isTrue); // B ist ungeschützt, Datei passt dazu
  });

  test('Sperre nach Zeit im Hintergrund', () async {
    final dir = tmp();
    final file = File('${dir.path}/db.sqlite');
    final db = AppDatabase.file(file);
    await Repo.open(db);
    final prot = await Protection.load(dir, phone: true);
    expect(prot.lockMinutes, 2);
    await prot.enable(db, 'pw');
    final t0 = DateTime(2026, 1, 1, 12);
    prot.lifecycle(AppLifecycleState.paused, now: t0);
    prot.lifecycle(AppLifecycleState.resumed, now: t0.add(const Duration(seconds: 90)));
    expect(prot.locked, isFalse);
    prot.lifecycle(AppLifecycleState.paused, now: t0);
    prot.lifecycle(AppLifecycleState.resumed, now: t0.add(const Duration(minutes: 3)));
    expect(prot.locked, isTrue);
    expect(await prot.unlockWithPassword('pw'), isTrue);
    expect(prot.locked, isFalse);
    await prot.setLockMinutes(0);
    prot.lifecycle(AppLifecycleState.hidden, now: t0);
    prot.lifecycle(AppLifecycleState.resumed, now: t0.add(const Duration(seconds: 1)));
    expect(prot.locked, isTrue);
    await db.close();
  });

  test('Wiederherstellungsschlüssel: Format und Lesen', () {
    final k = Security.randomBytes(32);
    final t = Security.recoveryText(k);
    expect(t.length, 71);
    expect(Security.sameBytes(Security.parseRecovery(t)!, k), isTrue);
    expect(Security.parseRecovery('zu kurz'), isNull);
  });
}
