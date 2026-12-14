import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/kalender_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/logic/erinnerung.dart';
import 'package:eigene_app/logic/erinnerung_wahl.dart';
import 'package:eigene_app/logic/kalender/recurrence.dart';
import 'package:eigene_app/logic/kalender/termin.dart';
import 'package:flutter_test/flutter_test.dart';

import 'migration_test.dart' show dropLogTriggers;

// Alle Daten in diesen Tests sind erfunden.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final jetzt = DateTime(2026, 6, 1, 12, 0);

  Termin t(String s, String e, {bool allDay = false, String title = 'Test', String? reminder, Recurrence? rule}) => Termin(
      id: title, title: title, start: DateTime.parse(s), end: DateTime.parse(e), allDay: allDay, reminder: reminder, recurrence: rule);

  Task task(String title, String? due, {String? reminder, String status = 'offen'}) => Task(
        id: title,
        createdAt: 0,
        updatedAt: 0,
        updatedBy: '',
        deleted: false,
        title: title,
        area: 'Allgemein',
        priority: 'mittel',
        status: status,
        dueOn: due,
        reminder: reminder,
      );

  group('ErinnerungWahl', () {
    test('speichern und lesen', () {
      expect(ErinnerungWahl.parse(null), ErinnerungWahl.standard);
      expect(ErinnerungWahl.parse(''), ErinnerungWahl.standard);
      expect(ErinnerungWahl.parse('aus'), ErinnerungWahl.aus);
      expect(ErinnerungWahl.parse('v:45'), const ErinnerungVorher(45));
      expect(const ErinnerungVorher(45).encoded, 'v:45');
      expect(ErinnerungWahl.parse('t:2:1080'), const ErinnerungTage(2, 1080));
      expect(const ErinnerungTage(2, 1080).encoded, 't:2:1080');
      expect(ErinnerungWahl.standard.encoded, isNull);
      expect(ErinnerungWahl.aus.encoded, 'aus');
    });

    test('Kaputtes gilt als Standard', () {
      for (final s in ['x', 'v:', 'v:abc', 'v:-5', 't:1', 't:1:99999', 't:-1:60', 'aus:1', 'v:1:2']) {
        expect(ErinnerungWahl.parse(s), ErinnerungWahl.standard, reason: s);
      }
    });

    test('Zeitpunkt und Kurztext', () {
      final start = DateTime(2026, 6, 3, 14, 30);
      expect(const ErinnerungVorher(0).zeit(start, ganztaegig: false), start);
      expect(const ErinnerungVorher(90).zeit(start, ganztaegig: false), DateTime(2026, 6, 3, 13, 0));
      expect(const ErinnerungTage(1, 18 * 60).zeit(start, ganztaegig: false), DateTime(2026, 6, 2, 18, 0));
      expect(const ErinnerungTage(0, 7 * 60 + 5).zeit(start, ganztaegig: false), DateTime(2026, 6, 3, 7, 5));
      // Monatsgrenze
      expect(const ErinnerungTage(3, 8 * 60).zeit(DateTime(2026, 6, 2, 9, 0), ganztaegig: false), DateTime(2026, 5, 30, 8, 0));
      expect(ErinnerungWahl.standard.zeit(start, ganztaegig: false), isNull);
      expect(ErinnerungWahl.aus.zeit(start, ganztaegig: false), isNull);
      expect(const ErinnerungVorher(1440).kurz, 'Vorlauf 1 Tag');
      expect(const ErinnerungTage(0, 480).kurz, 'Am Tag um 08:00');
      expect(const ErinnerungTage(2, 1080).kurz, '2 Tage vorher um 18:00');
    });
  });

  group('Planung mit eigener Erinnerung', () {
    List<Erinnerung> plan({List<Termin> termine = const [], List<Task> tasks = const []}) =>
        planErinnerungen(now: jetzt, termine: termine, tasks: tasks, vehicles: const []);

    test('ohne eigene Wahl bleibt alles wie bisher', () {
      final r = plan(termine: [
        t('2026-06-02T10:00', '2026-06-02T11:00', title: 'A'),
        t('2026-06-03T00:00', '2026-06-03T00:00', allDay: true, title: 'B'),
      ], tasks: [task('C', '2026-06-04')]);
      expect(r.firstWhere((e) => e.title == 'A').at, DateTime(2026, 6, 2, 9, 30));
      expect(r.firstWhere((e) => e.title == 'A').text, 'Heute um 10:00 Uhr');
      expect(r.firstWhere((e) => e.title == 'B').at, DateTime(2026, 6, 3, 8, 0));
      final c = r.firstWhere((e) => e.text == 'C');
      expect(c.at, DateTime(2026, 6, 4, 8, 0));
      expect(c.title, 'Aufgabe fällig');
    });

    test('Termin: Minuten vor dem Beginn, keine, Tage vorher', () {
      final r = plan(termine: [
        t('2026-06-02T10:00', '2026-06-02T11:00', title: 'Früh', reminder: 'v:120'),
        t('2026-06-02T10:00', '2026-06-02T11:00', title: 'Still', reminder: 'aus'),
        t('2026-06-03T10:00', '2026-06-03T11:00', title: 'Abend davor', reminder: 't:1:1140'),
        t('2026-06-03T00:00', '2026-06-03T00:00', allDay: true, title: 'Ganztag', reminder: 't:1:420'),
        t('2026-06-02T15:00', '2026-06-02T16:00', title: 'Zum Beginn', reminder: 'v:0'),
      ]);
      expect(r.firstWhere((e) => e.title == 'Früh').at, DateTime(2026, 6, 2, 8, 0));
      expect(r.any((e) => e.title == 'Still'), isFalse);
      final a = r.firstWhere((e) => e.title == 'Abend davor');
      expect(a.at, DateTime(2026, 6, 2, 19, 0));
      expect(a.text, 'Morgen um 10:00 Uhr');
      final g = r.firstWhere((e) => e.title == 'Ganztag');
      expect(g.at, DateTime(2026, 6, 2, 7, 0));
      expect(g.text, 'Morgen, ganztägig');
      expect(r.firstWhere((e) => e.title == 'Zum Beginn').at, DateTime(2026, 6, 2, 15, 0));
    });

    test('Termine nach dem Zeitraum werden erinnert, wenn ihre Erinnerung hineinfällt', () {
      // Zeitraum: 21 Tage ab 1.6. = bis 22.6.; Termin am 24.6. mit 3 Tagen vorher = 21.6.
      final r = plan(termine: [
        t('2026-06-24T10:00', '2026-06-24T11:00', title: 'Weit', reminder: 't:3:480'),
        t('2026-06-24T10:00', '2026-06-24T11:00', title: 'Zu weit'),
      ]);
      expect(r.map((e) => e.title), contains('Weit'));
      expect(r.map((e) => e.title), isNot(contains('Zu weit')));
    });

    test('Eine bereits vergangene eigene Erinnerung entfällt', () {
      // Termin heute 12:30, „1 Tag vorher“ wäre gestern.
      final r = plan(termine: [t('2026-06-01T12:30', '2026-06-01T13:00', title: 'Heute', reminder: 't:1:480')]);
      expect(r, isEmpty);
    });

    test('Serie: jede Ausprägung bekommt dieselbe Erinnerung', () {
      final r = plan(termine: [
        t('2026-06-02T10:00', '2026-06-02T11:00',
            title: 'Serie', reminder: 'v:60', rule: const Recurrence(freq: RecurrenceFreq.daily, interval: 1)),
      ]);
      final s = r.where((e) => e.title == 'Serie').toList();
      expect(s.length, greaterThan(5));
      expect(s.every((e) => e.at.hour == 9 && e.at.minute == 0), isTrue);
    });

    test('Aufgabe: eigene Zeit, keine, Tage vorher', () {
      final r = plan(tasks: [
        task('Am Tag', '2026-06-05', reminder: 't:0:1020'),
        task('Zwei vorher', '2026-06-05', reminder: 't:2:600'),
        task('Still', '2026-06-05', reminder: 'aus'),
        task('Ohne Frist', null, reminder: 't:0:600'),
        task('Erledigt', '2026-06-05', reminder: 't:0:600', status: 'erledigt'),
        task('Weit weg', '2026-06-26', reminder: 't:2:600'),
        task('Weit weg 2', '2026-06-26', reminder: 't:7:600'),
      ]);
      final am = r.firstWhere((e) => e.text == 'Am Tag');
      expect(am.at, DateTime(2026, 6, 5, 17, 0));
      expect(am.title, 'Aufgabe fällig');
      final zwei = r.firstWhere((e) => e.text == 'Zwei vorher');
      expect(zwei.at, DateTime(2026, 6, 3, 10, 0));
      expect(zwei.title, 'Aufgabe fällig am Fr, 05.06.');
      expect(r.any((e) => e.text == 'Still' || e.text == 'Ohne Frist' || e.text == 'Erledigt' || e.text == 'Weit weg'), isFalse);
      expect(r.firstWhere((e) => e.text == 'Weit weg 2').at, DateTime(2026, 6, 19, 10, 0));
      expect(r.firstWhere((e) => e.text == 'Weit weg 2').title, 'Aufgabe fällig am Fr, 26.06.');
    });

    test('Ruhezeit gilt auch für eigene Erinnerungen', () {
      final r = planErinnerungen(
        now: jetzt,
        termine: const [],
        tasks: [task('Nachts', '2026-06-05', reminder: 't:1:1380')],
        vehicles: const [],
        ruhe: const Ruhezeit(vonMin: 22 * 60, bisMin: 7 * 60),
      );
      // 4.6. um 23:00 liegt in der Ruhezeit und kommt erst an deren Ende am 5.6.
      expect(r.single.at, DateTime(2026, 6, 5, 7, 0));
    });
  });

  group('Speichern', () {
    test('Aufgabe: Erinnerung bleibt beim Speichern und beim Erledigen', () async {
      final db = AppDatabase.memory();
      final repo = await Repo.open(db);
      await repo.saveTask(
          title: 'Mit', area: 'Allgemein', priority: 'mittel', status: 'offen', dueOn: '2026-06-05', reminder: 't:1:600');
      await repo.saveTask(title: 'Ohne', area: 'Allgemein', priority: 'mittel', status: 'offen');
      var tasks = await repo.watchTasks().first;
      final mit = tasks.firstWhere((x) => x.title == 'Mit');
      expect(mit.reminder, 't:1:600');
      expect(tasks.firstWhere((x) => x.title == 'Ohne').reminder, isNull);
      await repo.setTaskDone(mit, true);
      tasks = await repo.watchTasks().first;
      expect(tasks.firstWhere((x) => x.title == 'Mit').reminder, 't:1:600');
      await repo.saveTask(
          id: mit.id, title: 'Mit', area: 'Allgemein', priority: 'mittel', status: 'offen', dueOn: '2026-06-05', reminder: 'aus');
      expect((await repo.watchTasks().first).firstWhere((x) => x.title == 'Mit').reminder, 'aus');
      // Zurück auf Standard
      await repo.saveTask(
          id: mit.id, title: 'Mit', area: 'Allgemein', priority: 'mittel', status: 'offen', dueOn: '2026-06-05', reminder: null);
      expect((await repo.watchTasks().first).firstWhere((x) => x.title == 'Mit').reminder, isNull);
      await db.close();
    });

    test('Termin: Erinnerung bleibt, auch bei Serienänderung und erneutem Import', () async {
      final db = AppDatabase.memory();
      final repo = await Repo.open(db);
      final id = await repo.saveTermin(t('2026-06-02T10:00', '2026-06-02T11:00', title: 'X', reminder: 'v:15').copyWith(id: ''));
      expect((await repo.termin(id))!.reminder, 'v:15');
      final geaendert = (await repo.termin(id))!.copyWith(title: 'Y');
      await repo.saveTermin(geaendert);
      expect((await repo.termin(id))!.reminder, 'v:15');
      await repo.saveTermin((await repo.termin(id))!.copyWith(reminder: () => null));
      expect((await repo.termin(id))!.reminder, isNull);

      // Import: bekannter Termin wird aktualisiert, eigene Erinnerung bleibt
      await repo.importTermine([t('2026-06-09T10:00', '2026-06-09T11:00', title: 'Aus Datei').copyWith(id: 'ics:1')]);
      await repo.saveTermin((await repo.termin('ics:1'))!.copyWith(reminder: () => 't:1:1080'));
      await repo.importTermine([t('2026-06-09T11:00', '2026-06-09T12:00', title: 'Aus Datei').copyWith(id: 'ics:1')]);
      final r = (await repo.termin('ics:1'))!;
      expect(r.start, DateTime(2026, 6, 9, 11, 0));
      expect(r.reminder, 't:1:1080');
      await db.close();
    });
  });

  test('Datenbank der Version 13 wird auf 14 gehoben (Erinnerung je Termin und Aufgabe)', () async {
    final dir = Directory.systemTemp.createTempSync('eigene_app_mig14');
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase.file(file);
    var repo = await Repo.open(db);
    await repo.saveTask(title: 'Bleibt', area: 'Reiten', priority: 'hoch', status: 'offen');
    await repo.saveTermin(t('2026-06-02T10:00', '2026-06-02T11:00', title: 'Auch').copyWith(id: ''));
    await dropLogTriggers(db);
    await db.customStatement('ALTER TABLE tasks DROP COLUMN reminder');
    await db.customStatement('ALTER TABLE appointments DROP COLUMN reminder');
    await db.customStatement('PRAGMA user_version = 13');
    await db.close();
    db = AppDatabase.file(file);
    repo = await Repo.open(db);
    final tk = (await repo.watchTasks().first).single;
    expect(tk.title, 'Bleibt');
    expect(tk.reminder, isNull);
    final tm = (await repo.termine()).single;
    expect(tm.title, 'Auch');
    expect(tm.reminder, isNull);
    await repo.saveTask(id: tk.id, title: 'Bleibt', area: 'Reiten', priority: 'hoch', status: 'offen', reminder: 'aus');
    expect((await repo.watchTasks().first).single.reminder, 'aus');
    await db.close();
  });
}
