import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/kalender_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/security.dart';
import 'package:eigene_app/data/sync.dart';
import 'package:eigene_app/data/work_repo.dart';
import 'package:eigene_app/features/kalender/termin_edit.dart' show parseTime;
import 'package:eigene_app/logic/kalender/day.dart';
import 'package:eigene_app/logic/kalender/recurrence.dart';
import 'package:eigene_app/logic/kalender/series.dart';
import 'package:eigene_app/logic/kalender/termin.dart';
import 'package:flutter_test/flutter_test.dart';

// Alle Daten in diesen Tests sind erfunden.

Termin serie(Recurrence r, {String id = 's', DateTime? start, DateTime? end}) => Termin(
      id: id,
      title: 'Serie',
      start: start ?? DateTime(2027, 1, 4, 18), // Montag
      end: end ?? DateTime(2027, 1, 4, 19),
      recurrence: r,
    );

List<String> starts(List<Termin> all, Day from, Day to) =>
    [for (final a in termineBetween(all, from, to)) a.start.toIso8601String().substring(0, 16)];

/// Tabellen mit Zeilenzahl, ohne Protokoll und Metadaten.
Future<Map<String, int>> rowCounts(AppDatabase db, Iterable<String> tables) async => {
      for (final t in tables) t: (await db.customSelect('SELECT COUNT(*) AS n FROM $t').getSingle()).read<int>('n'),
    };

/// Macht aus einer frischen Datei eine Datenbank im Stand von Schema 10 (vor 2.17.0).
Future<void> downgradeTo10(AppDatabase db) async {
  await db.customStatement('DROP TABLE appointments');
  await db.customStatement('DROP TABLE cal_categories');
  await db.customStatement('PRAGMA user_version = 10');
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('Serienregeln (aus Kal3nder)', () {
    test('täglich, alle 3 Tage, mit Enddatum', () {
      final s = [serie(Recurrence(freq: RecurrenceFreq.daily, interval: 3, until: Day(2027, 1, 13)))];
      expect(starts(s, Day(2027, 1, 1), Day(2027, 2, 1)),
          ['2027-01-04T18:00', '2027-01-07T18:00', '2027-01-10T18:00', '2027-01-13T18:00']);
    });

    test('wöchentlich an zwei Tagen und 14-tägig', () {
      final w = [serie(const Recurrence(freq: RecurrenceFreq.weekly, weekdays: {1, 4}))];
      expect(starts(w, Day(2027, 1, 1), Day(2027, 1, 15)),
          ['2027-01-04T18:00', '2027-01-07T18:00', '2027-01-11T18:00', '2027-01-14T18:00']);
      final w2 = [serie(const Recurrence(freq: RecurrenceFreq.weekly, interval: 2))];
      expect(starts(w2, Day(2027, 1, 1), Day(2027, 2, 10)), ['2027-01-04T18:00', '2027-01-18T18:00', '2027-02-01T18:00']);
    });

    test('monatlich am 31. und jährlich am 29.02.', () {
      final m = [serie(const Recurrence(freq: RecurrenceFreq.monthly), start: DateTime(2027, 1, 31, 9), end: DateTime(2027, 1, 31, 10))];
      expect(starts(m, Day(2027, 1, 1), Day(2027, 6, 30)), ['2027-01-31T09:00', '2027-03-31T09:00', '2027-05-31T09:00']);
      final y = [serie(const Recurrence(freq: RecurrenceFreq.yearly), start: DateTime(2028, 2, 29, 9), end: DateTime(2028, 2, 29, 10))];
      expect(starts(y, Day(2028, 1, 1), Day(2033, 1, 1)), ['2028-02-29T09:00', '2032-02-29T09:00']);
    });

    test('Ausnahmen, Termin über Mitternacht und mehrtägig ganztägig', () {
      final a = serie(const Recurrence(freq: RecurrenceFreq.weekly), start: DateTime(2027, 1, 4, 22), end: DateTime(2027, 1, 5, 6))
          .copyWith(exdates: {Day(2027, 1, 11)});
      expect(starts([a], Day(2027, 1, 1), Day(2027, 1, 20)), ['2027-01-04T22:00', '2027-01-18T22:00']);
      final byDay = termineByDay([a], Day(2027, 1, 1), Day(2027, 1, 20));
      expect(byDay['2027-01-19']!.single.firstDay, Day(2027, 1, 18)); // ragt in den Folgetag
      expect(byDay.containsKey('2027-01-12'), isFalse);
      expect(terminZeit(byDay['2027-01-19']!.single, on: Day(2027, 1, 19)), 'bis 06:00');

      final reise = Termin(id: 'r', title: 'Reise', start: DateTime(2027, 3, 30), end: DateTime(2027, 4, 2), allDay: true);
      final d = termineByDay([reise], Day(2027, 4, 1), Day(2027, 4, 30));
      expect(d.keys, ['2027-04-01', '2027-04-02']); // beginnt vor dem Zeitraum, erscheint trotzdem
      expect(terminZeit(reise), 'ganztägig bis 02.04.');
      // Ende genau um Mitternacht gehört nicht zum Folgetag
      final abend = Termin(id: 'm', title: 'Abend', start: DateTime(2027, 5, 1, 20), end: DateTime(2027, 5, 2));
      expect(abend.lastDay, Day(2027, 5, 1));
    });

    test('Beschreibung der Regel', () {
      expect(recurrenceLabel(const Recurrence(freq: RecurrenceFreq.weekly, interval: 2, weekdays: {4, 1}), Day(2027, 1, 4)),
          'alle 2 Wochen Mo, Do');
      expect(recurrenceLabel(Recurrence(freq: RecurrenceFreq.monthly, until: Day(2027, 12, 31)), Day(2027, 1, 15)),
          'monatlich am 15. bis 31.12.2027');
    });

    test('Bearbeiten: nur dieser, dieser und folgende, alle', () {
      final master = serie(const Recurrence(freq: RecurrenceFreq.weekly));
      var n = 0;
      String newId() => 'neu${n++}';
      final occ = Day(2027, 1, 18);
      final moved = master.instanceOn(occ).copyWith(title: 'Anders', start: DateTime(2027, 1, 18, 20), end: DateTime(2027, 1, 18, 21));

      final only = editInSeries(master, moved, occ, SeriesScope.only, newId);
      expect(only.save[0].exdates, {occ});
      expect(only.save[1].recurrence, isNull);
      expect(starts(only.save, Day(2027, 1, 1), Day(2027, 1, 31)),
          ['2027-01-04T18:00', '2027-01-11T18:00', '2027-01-18T20:00', '2027-01-25T18:00']);

      final following = editInSeries(master, moved, occ, SeriesScope.following, newId);
      expect(following.save[0].recurrence!.until, Day(2027, 1, 17));
      expect(starts(following.save, Day(2027, 1, 1), Day(2027, 1, 31)),
          ['2027-01-04T18:00', '2027-01-11T18:00', '2027-01-18T20:00', '2027-01-25T20:00']);

      final all = editInSeries(master, moved, occ, SeriesScope.all, newId);
      expect(all.save.single.id, 's');
      expect(starts(all.save, Day(2027, 1, 1), Day(2027, 1, 12)), ['2027-01-04T20:00', '2027-01-11T20:00']);

      expect(deleteInSeries(master, occ, SeriesScope.only).save.single.exdates, {occ});
      expect(deleteInSeries(master, occ, SeriesScope.following).save.single.recurrence!.until, Day(2027, 1, 17));
      expect(deleteInSeries(master, occ, SeriesScope.all).delete.single.id, 's');
    });
  });

  test('Uhrzeit per Tastatur: verschiedene Schreibweisen', () {
    String? f(String x) {
      final t = parseTime(x);
      return t == null ? null : '${t.hour}:${t.minute.toString().padLeft(2, '0')}';
    }

    expect(f('9'), '9:00');
    expect(f('930'), '9:30');
    expect(f('0930'), '9:30');
    expect(f('9:30'), '9:30');
    expect(f('09.30'), '9:30');
    expect(f(' 18:05 '), '18:05');
    expect(f('23:59'), '23:59');
    expect(f('24:00'), isNull);
    expect(f('12:60'), isNull);
    expect(f('1:2:3'), isNull);
    expect(f(''), isNull);
    expect(f('abc'), isNull);
    expect(f('12345'), isNull);
  });

  group('Termine in der Datenbank', () {
    late AppDatabase db;
    late Repo repo;
    setUp(() async {
      db = AppDatabase.memory();
      repo = await Repo.open(db);
    });
    tearDown(() => db.close());

    test('Vorgabe-Kategorien: einmal angelegt, nicht ins Protokoll, Löschen bleibt gelöscht', () async {
      final cats = await repo.calCategories();
      expect(cats.map((c) => c.name), ['Privat', 'Arzt / Gesundheit', 'Familie', 'Lehrgang / Fortbildung', 'Urlaub', 'Sonstiges']);
      expect(cats.every((c) => c.updatedAt == 1), isTrue);
      final log = await db.customSelect("SELECT COUNT(*) AS n FROM change_log WHERE tbl = 'cal_categories'").getSingle();
      expect(log.read<int>('n'), 0);
      await repo.deleteCalCategory('kat-sonstiges');
      await repo.seedCalCategories();
      expect((await repo.calCategories()).length, 5);
      final neu = await repo.saveCalCategory(name: 'Sport', color: categoryPalette[5]);
      final all = await repo.calCategories();
      expect(all.last.id, neu);
      expect(all.last.sortOrder, 6);
    });

    test('Termin speichern, lesen, ändern, löschen', () async {
      final id = await repo.saveTermin(Termin(
        id: '',
        title: ' Zahnarzt ',
        start: DateTime(2027, 2, 3, 9, 30),
        end: DateTime(2027, 2, 3, 10, 15),
        categoryId: 'kat-gesundheit',
        location: 'Musterstraße 1',
      ));
      var t = (await repo.termin(id))!;
      expect(t.title, 'Zahnarzt');
      expect(t.start, DateTime(2027, 2, 3, 9, 30));
      expect(t.end, DateTime(2027, 2, 3, 10, 15));
      expect(t.note, '');
      final row = await (db.select(db.appointments)..where((x) => x.id.equals(id))).getSingle();
      expect(row.startAt, '2027-02-03T09:30');
      expect(row.note, isNull);

      await repo.saveTermin(t.copyWith(title: 'Zahnarzt Kontrolle'));
      t = (await repo.termin(id))!;
      expect(t.title, 'Zahnarzt Kontrolle');
      final changed = await (db.select(db.appointments)..where((x) => x.id.equals(id))).getSingle();
      expect(changed.createdAt, row.createdAt);
      expect(changed.updatedAt, greaterThan(row.updatedAt));

      await repo.deleteCalCategory('kat-gesundheit');
      expect((await repo.termin(id))!.categoryId, 'kat-gesundheit'); // Termin bleibt

      await repo.deleteTermin(id);
      expect(await repo.termin(id), isNull);
      expect(await repo.termine(), isEmpty);
      final log = await db.customSelect("SELECT action FROM change_log WHERE tbl = 'appointments' ORDER BY id").get();
      expect(log.map((r) => r.read<String>('action')), ['neu', 'geaendert', 'geloescht']);
    });

    test('Serie speichern und einen Termin daraus ändern', () async {
      final id = await repo.saveTermin(serie(const Recurrence(freq: RecurrenceFreq.weekly, weekdays: {1, 3}), id: ''));
      final master = (await repo.termin(id))!;
      expect(master.recurrence!.weekdays, {1, 3});
      final inst = termineBetween([master], Day(2027, 1, 13), Day(2027, 1, 13)).single;
      await repo.applySeriesChange(
          editInSeries(master, inst.copyWith(title: 'Verlegt', start: DateTime(2027, 1, 13, 7), end: DateTime(2027, 1, 13, 8)),
              inst.firstDay, SeriesScope.only, repo.newId));
      final all = await repo.termine();
      expect(all.length, 2);
      expect(starts(all, Day(2027, 1, 11), Day(2027, 1, 18)), ['2027-01-11T18:00', '2027-01-13T07:00', '2027-01-18T18:00']);
      expect((await repo.termin(id))!.exdates, {Day(2027, 1, 13)});

      await repo.applySeriesChange(deleteInSeries((await repo.termin(id))!, Day(2027, 1, 18), SeriesScope.following));
      expect(starts(await repo.termine(), Day(2027, 1, 1), Day(2027, 3, 1)),
          ['2027-01-04T18:00', '2027-01-06T18:00', '2027-01-11T18:00', '2027-01-13T07:00']);
    });

    test('Abgleich überträgt Termine und Kategorien ohne Doppelte', () async {
      final db2 = AppDatabase.memory();
      final repo2 = await Repo.open(db2);
      addTearDown(db2.close);
      await repo.saveTermin(Termin(id: '', title: 'Lehrgang', start: DateTime(2027, 4, 12), end: DateTime(2027, 4, 14), allDay: true));
      await repo.saveCalCategory(id: 'kat-privat', name: 'Privat', color: categoryPalette[2]);
      final sa = SyncService(repo), sb = SyncService(repo2);
      final f = await sa.createFile();
      final r = await sb.apply(sb.decode(await sa.encode(f)));
      expect(r.byTable['appointments']!.added, 1);
      expect(r.byTable['cal_categories']!.changed, 1); // nur die geänderte Kategorie
      expect(r.byTable['cal_categories']!.conflicts, 0);
      expect((await repo2.termine()).single.title, 'Lehrgang');
      expect((await repo2.calCategories()).length, 6);
      expect((await repo2.calCategories()).first.color, categoryPalette[2]);
      expect(SyncService.tableLabels['appointments'], 'Termine');
    });

    test('Abgleich-Datei einer neueren Version wird abgelehnt', () async {
      final s = SyncService(repo);
      final f = await s.createFile();
      final newer = SyncFile.fromJson({...f.toJson(), 'schema': AppDatabase.currentSchema + 1});
      final bytes = await s.encode(newer);
      expect(() => s.decode(bytes), throwsA(isA<SyncException>()));
    });
  });

  group('Datenbank-Update 10 → 11', () {
    test('sichert vorher, verliert nichts und legt die neuen Tabellen an', () async {
      final dir = Directory.systemTemp.createTempSync('r3nk_v217');
      final file = File('${dir.path}/db.sqlite');
      var db = AppDatabase.file(file);
      var repo = await Repo.open(db);
      await repo.saveTask(title: 'Bleibt', area: 'Allgemein', priority: 'hoch', status: 'offen');
      await repo.saveWorkDay('2027-01-05', change: 'Urlaub');
      await repo.setSetting('test', 'x');
      await downgradeTo10(db);
      final tables = SyncService.tableLabels.keys.where((t) => t != 'appointments' && t != 'cal_categories' && t != 'sport_metrics').toList();
      final before = await rowCounts(db, tables);
      await db.close();

      expect(BackupService.schemaOf(file), 10);
      final backup = await BackupService.beforeSchemaUpgrade(file, target: AppDatabase.currentSchema);
      expect(backup, isNotNull);
      expect(backup!.path, contains('vor-update-schema-10'));
      expect(BackupService.isValidBackup(backup.path), isTrue);
      expect(BackupService.schemaOf(backup), 10);

      db = AppDatabase.file(file);
      repo = await Repo.open(db);
      expect(await rowCounts(db, tables), before);
      expect((await repo.watchTasks().first).single.title, 'Bleibt');
      expect((await db.select(db.workDays).get()).single.change, 'Urlaub');
      expect((await repo.calCategories()).length, 6);
      await repo.saveTermin(Termin(id: '', title: 'Neu', start: DateTime(2027, 1, 8, 10), end: DateTime(2027, 1, 8, 11)));
      expect((await repo.termine()).single.title, 'Neu');
      await db.close();
      expect(BackupService.schemaOf(file), AppDatabase.currentSchema);

      // Nach dem Update: keine weitere Sicherung
      expect(await BackupService.beforeSchemaUpgrade(file, target: AppDatabase.currentSchema), isNull);
      // Neue Datei: nichts zu sichern
      expect(await BackupService.beforeSchemaUpgrade(File('${dir.path}/fehlt.sqlite'), target: 11), isNull);
    });

    test('verschlüsselte Datenbank: Sicherung bleibt verschlüsselt', () async {
      final dir = Directory.systemTemp.createTempSync('r3nk_v217k');
      final file = File('${dir.path}/db.sqlite');
      final key = Security.randomBytes(32);
      var db = AppDatabase.file(file, key: key);
      var repo = await Repo.open(db);
      await repo.saveTask(title: 'Geheim', area: 'Allgemein', priority: 'mittel', status: 'offen');
      await downgradeTo10(db);
      await db.close();
      final backup = await BackupService.beforeSchemaUpgrade(file, key: key, target: AppDatabase.currentSchema);
      expect(BackupService.isValidBackup(backup!.path, key: key), isTrue);
      expect(BackupService.isValidBackup(backup.path), isFalse);
      db = AppDatabase.file(file, key: key);
      repo = await Repo.open(db);
      expect((await repo.watchTasks().first).single.title, 'Geheim');
      await db.close();
    });

    test('ohne Sicherung kein Update', () async {
      final dir = Directory.systemTemp.createTempSync('r3nk_v217f');
      final file = File('${dir.path}/db.sqlite');
      final db = AppDatabase.file(file);
      await Repo.open(db);
      await downgradeTo10(db);
      await db.close();
      File('${dir.path}/sicherungen').writeAsStringSync('kein Ordner'); // Sicherung kann nicht angelegt werden
      await expectLater(BackupService.beforeSchemaUpgrade(file, target: AppDatabase.currentSchema), throwsStateError);
      expect(BackupService.schemaOf(file), 10);
    });
  });
}
