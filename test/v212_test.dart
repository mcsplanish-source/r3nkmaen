import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/closing.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sport_repo.dart';
import 'package:eigene_app/logic/lessons.dart';
import 'package:eigene_app/logic/sport_filter.dart';
import 'package:flutter_test/flutter_test.dart';

import 'migration_test.dart' show dropLogTriggers;

Ride ride(String id, String date, {String? frame, String? remark, int? no, bool deleted = false}) => Ride(
      id: id, updatedAt: 0, updatedBy: 'x', deleted: deleted, createdAt: 0, date: date, horseId: 'h',
      frame: frame, remark: remark, lessonNo: no);

SportRun run(String date, {String? kind, double? km}) => SportRun(
    id: '$date${kind ?? ''}$km', updatedAt: 0, updatedBy: 'x', deleted: false, createdAt: 0, state: 'erledigt', date: date, kind: kind, km: km);

SportSet set(String date, String ex, int setNo, {double? kg, int? reps, int ord = 1}) => SportSet(
    id: '$date$ex$setNo', updatedAt: 0, updatedBy: 'x', deleted: false, createdAt: 0, state: 'erledigt', date: date, exercise: ex,
    setNo: setNo, kg: kg, reps: reps, ord: ord);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('Reit- und Longenstunden', () {
    test('Art aus dem Rahmen', () {
      expect(lessonKindOf('Reitstunde'), lessonRiding);
      expect(lessonKindOf('Longenstunde'), lessonLunge);
      expect(lessonKindOf('Eigenes Training'), isNull);
      expect(lessonKindOf(null), isNull);
    });

    test('Nummern in der Bemerkung', () {
      expect(lessonNosIn('Reitstunde 57', lessonRiding), [57]);
      expect(lessonNosIn('toll, reitstunde nr. 17 bei der Trainerin', lessonRiding), [17]);
      expect(lessonNosIn('Reitstunde: 5', lessonRiding), [5]);
      expect(lessonNosIn('Longenstunde 12', lessonRiding), isEmpty);
      expect(lessonNosIn('Longenstunde 12', lessonLunge), [12]);
      expect(lessonNosIn('Reitstunde mit 3 Pferden', lessonRiding), isEmpty);
      expect(lessonNosIn(null, lessonRiding), isEmpty);
    });

    test('Nächste Nummer getrennt nach Reit- und Longenstunde', () {
      final rides = [
        ride('a', '2026-11-01', frame: 'Reitstunde', no: 56),
        ride('b', '2026-11-08', frame: 'Reitstunde', remark: 'Reitstunde 57'),
        ride('c', '2026-11-09', frame: 'Longenstunde', no: 14),
        ride('d', '2026-11-10', frame: 'Reitstunde', no: 400, deleted: true),
      ];
      expect(nextLessonNo(rides, lessonRiding), 58);
      expect(nextLessonNo(rides, lessonLunge), 15);
      expect(nextLessonNo(const [], lessonLunge), 1);
    });

    test('Übernahme: eindeutige Fälle ja, unklare werden gelistet', () {
      final plan = planLessonTakeover([
        ride('ok', '2026-01-01', frame: 'Reitstunde', remark: 'Reitstunde 200, prima'),
        ride('lo', '2026-01-02', frame: 'Longenstunde', remark: 'Longenstunde 3'),
        ride('frame', '2026-01-03', frame: 'Eigenes Training', remark: 'wie Reitstunde 150'),
        ride('both', '2026-01-04', frame: 'Reitstunde', remark: 'Reitstunde 7 und Longenstunde 8'),
        ride('multi', '2026-01-05', frame: 'Reitstunde', remark: 'Reitstunde 9, eigentlich Reitstunde 10'),
        ride('dup1', '2026-01-06', frame: 'Reitstunde', remark: 'Reitstunde 50'),
        ride('dup2', '2026-01-07', frame: 'Reitstunde', remark: 'Reitstunde 50'),
        ride('has', '2026-01-08', frame: 'Reitstunde', remark: 'Reitstunde 60', no: 60),
        ride('clash', '2026-01-09', frame: 'Reitstunde', remark: 'Reitstunde 60'),
        ride('none', '2026-01-10', frame: 'Reitstunde', remark: 'ohne Nummer'),
      ]);
      expect(plan.assign, {'ok': 200, 'lo': 3});
      expect({for (final d in plan.doubts) d.ride.id}, {'frame', 'both', 'multi', 'dup1', 'dup2', 'clash'});
    });

    test('Übernahme schreibt nur die Nummer, auch vor dem Abschlusstag', () async {
      final db = AppDatabase.memory();
      final repo = await Repo.open(db);
      final h = await repo.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
      final id = await repo.saveRide(
          data: RidesCompanion(
              date: const Value('2025-03-01'), horseId: Value(h), frame: const Value('Reitstunde'),
              remark: const Value('Reitstunde 57 – Galopp'), minutes: const Value(45)));
      await repo.setClosingDate('2025-12-31');
      final plan = planLessonTakeover(await repo.watchRides().first);
      expect(await repo.applyLessonNos(plan.assign), 1);
      final r = (await repo.watchRides().first).single;
      expect(r.id, id);
      expect(r.lessonNo, 57);
      expect(r.remark, 'Reitstunde 57 – Galopp');
      expect(r.minutes, 45);
      expect(r.date, '2025-03-01');
      // Die Sperre gilt danach wieder.
      expect(await repo.isClosed('2025-03-01'), isTrue);
      expect(planLessonTakeover(await repo.watchRides().first).isEmpty, isTrue);
      await db.close();
    });
  });

  test('Pferd umbenennen: Einheiten über Kennung, Text-Felder werden mitgezogen, Rest bleibt', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    final h = await repo.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
    await repo.saveRide(data: RidesCompanion(date: const Value('2026-01-01'), horseId: Value(h), remark: const Value('Testpferd war brav')));
    await repo.saveTask(title: 'Hufe', area: 'Reiten', priority: 'hoch', status: 'offen', horse: 'Testpferd');
    await repo.saveEntry(type: 'grundsatz', title: 'Galopp', data: jsonEncode({'pferd': 'Testpferd', 'beschreibung': 'Testpferd mag es ruhig'}));
    await repo.saveEntry(type: 'grundsatz', title: 'Anderes', data: jsonEncode({'pferd': 'Max'}));
    await repo.saveHorse(id: h, data: const HorsesCompanion(name: Value('Testpferd II')));
    final r = (await repo.watchRides().first).single;
    expect(r.horseId, h);
    expect(r.remark, 'Testpferd war brav'); // Freitext bleibt unverändert
    expect((await repo.watchTasks().first).single.horse, 'Testpferd II');
    final es = await repo.watchEntries('grundsatz').first;
    final g = jsonDecode(es.firstWhere((e) => e.title == 'Galopp').data) as Map;
    expect(g['pferd'], 'Testpferd II');
    expect(g['beschreibung'], 'Testpferd mag es ruhig');
    expect((jsonDecode(es.firstWhere((e) => e.title == 'Anderes').data) as Map)['pferd'], 'Max');
    await db.close();
  });

  test('Datenbank der Version 9 wird auf 10 gehoben (Stundennummer), Einheiten bleiben', () async {
    final dir = Directory.systemTemp.createTempSync('eigene_app_mig10');
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase.file(file);
    var repo = await Repo.open(db);
    final h = await repo.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
    await repo.saveRide(data: RidesCompanion(date: const Value('2026-01-01'), horseId: Value(h), frame: const Value('Reitstunde'), remark: const Value('Reitstunde 57')));
    await dropLogTriggers(db);
    await db.customStatement('ALTER TABLE rides DROP COLUMN lesson_no');
    await db.customStatement('PRAGMA user_version = 9');
    await db.close();
    db = AppDatabase.file(file);
    repo = await Repo.open(db);
    final r = (await repo.watchRides().first).single;
    expect(r.remark, 'Reitstunde 57');
    expect(r.frame, 'Reitstunde');
    expect(r.lessonNo, isNull);
    await db.close();
  });

  group('Sportfilter', () {
    test('Laufen: Einheit, km von/bis, Jahr und Monat', () {
      final runs = [
        run('2026-03-02', kind: 'Dauerlauf', km: 10),
        run('2026-03-09', kind: 'Intervalllauf', km: 8),
        run('2026-04-01', kind: 'Dauerlauf', km: 5.5),
        run('2025-03-01', kind: 'Dauerlauf', km: 12),
        run('2026-03-20', kind: 'Dauerlauf'),
      ];
      List<String> hits(SportFilter f) => [for (final r in runs.where(f.run)) r.date];
      expect(hits(const SportFilter(kind: 'dauerlauf')).length, 4);
      expect(hits(const SportFilter(kmFrom: 8, kmTo: 10)), ['2026-03-02', '2026-03-09']);
      expect(hits(const SportFilter(year: 2026, month: 3, kind: 'Dauerlauf')), ['2026-03-02', '2026-03-20']);
      expect(hits(const SportFilter(month: 3, kmFrom: 9)), ['2026-03-02', '2025-03-01']);
    });

    test('Krafttraining: Übung zeigt Tage und die Sätze dieser Übung', () {
      final sets = [
        set('2026-05-01', 'Bankdrücken', 1, kg: 60, reps: 10),
        set('2026-05-01', 'Bankdrücken', 2, kg: 62.5, reps: 8),
        set('2026-05-01', 'Kniebeuge', 1, kg: 80, reps: 8, ord: 2),
        set('2026-05-03', 'Kniebeuge', 1, kg: 80, reps: 8),
        set('2026-06-01', 'Schrägbankdrücken', 1, kg: 40, reps: 10),
      ];
      final d = strengthDays(sets, const SportFilter(exercise: 'bankdrücken'));
      expect([for (final x in d) x.date], ['2026-06-01', '2026-05-01']);
      expect(d.last.matching.length, 2);
      expect(d.last.all.length, 3);
      final m = strengthDays(sets, const SportFilter(year: 2026, month: 5));
      expect([for (final x in m) x.date], ['2026-05-03', '2026-05-01']);
    });
  });

  test('Sportfilter mit Daten aus der Datenbank', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await repo.saveRun(data: const SportRunsCompanion(date: Value('2026-03-02'), kind: Value('Dauerlauf'), km: Value(10)));
    final runs = await repo.watchRuns().first;
    expect(runs.where(const SportFilter(year: 2026, month: 3).run).length, 1);
    await db.close();
  });
}
