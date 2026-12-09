import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/write_guard.dart';
import 'package:eigene_app/features/backup_actions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('Schreibschutz sperrt Änderungen und lässt sich aufheben', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await repo.setSetting('a', '1');
    await repo.setWriteProtect(true);
    expect(writeProtected.value, isTrue);
    await expectLater(repo.setSetting('a', '2'), throwsA(anything));
    expect((await repo.watchSettings().first)['a'], '1');
    await repo.setWriteProtect(false);
    await repo.setSetting('a', '3');
    expect((await repo.watchSettings().first)['a'], '3');
    expect(writeProtected.value, isFalse);
    await db.close();
  });

  test('Sicherungs-Erinnerung: Abstand, Später, aus', () async {
    SharedPreferences.setMockInitialValues({});
    final now = DateTime(2026, 12, 5);
    expect(await BackupPrefs.due(now), isFalse); // erster Start merkt nur den Beginn
    expect(await BackupPrefs.due(now.add(const Duration(days: 29))), isFalse);
    expect(await BackupPrefs.due(now.add(const Duration(days: 31))), isTrue);
    await BackupPrefs.postpone(now.add(const Duration(days: 31)));
    expect(await BackupPrefs.due(now.add(const Duration(days: 31))), isFalse);
    expect(await BackupPrefs.due(now.add(const Duration(days: 32))), isTrue);
    await BackupPrefs.setLast(now.add(const Duration(days: 32)));
    expect(await BackupPrefs.due(now.add(const Duration(days: 40))), isFalse);
    await BackupPrefs.setEvery(7);
    expect(await BackupPrefs.due(now.add(const Duration(days: 40))), isTrue);
    await BackupPrefs.setEvery(0);
    expect(await BackupPrefs.due(now.add(const Duration(days: 400))), isFalse);
  });
}
