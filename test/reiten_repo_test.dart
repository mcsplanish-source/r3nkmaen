import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/features/reiten/horses_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late Repo repo;
  setUp(() async {
    db = AppDatabase.memory();
    repo = await Repo.open(db);
  });
  tearDown(() => db.close());

  test('Pferd umbenennen zieht Aufgaben mit', () async {
    final id = await repo.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
    await repo.saveTask(title: 'Hufe', area: 'Reiten', priority: 'hoch', status: 'offen', horse: 'Testpferd');
    await repo.saveHorse(id: id, data: const HorsesCompanion(name: Value('Testpferd II')));
    final t = await repo.watchTasks().first;
    expect(t.single.horse, 'Testpferd II');
  });

  test('Pferdekalender: leerer Eintrag löscht, Tagesnotiz wird ersetzt', () async {
    final id = await repo.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
    await repo.saveHorseDay(date: '2026-12-01', horseId: id, activity: 'Reiten', who: 'Person B');
    await repo.saveHorseDay(date: '2026-12-01', horseId: id, activity: 'Longieren', who: 'Person B');
    var days = await repo.watchHorseDays('2026-12-01', '2026-12-01').first;
    expect(days.length, 1);
    expect(days.single.activity, 'Longieren');
    await repo.saveHorseDay(date: '2026-12-01', horseId: id);
    days = await repo.watchHorseDays('2026-12-01', '2026-12-01').first;
    expect(days, isEmpty);
    await repo.saveDayNote('2026-12-01', 'Schmied kommt');
    await repo.saveDayNote('2026-12-01', 'Schmied kommt um 9');
    final n = await repo.watchCalendarNotes('2026-12-01', '2026-12-01').first;
    expect(n.single.note, 'Schmied kommt um 9');
  });

  test('letzte Einheit eines Pferdes', () async {
    final id = await repo.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
    for (final d in ['2026-01-01', '2026-03-01', '2026-02-01']) {
      await repo.saveRide(data: RidesCompanion(date: Value(d), horseId: Value(id), nextFocus: Value('f$d')));
    }
    final last = await repo.lastRideOf(id);
    expect(last!.date, '2026-03-01');
    final before = await repo.lastRideOf(id, before: '2026-02-15');
    expect(before!.date, '2026-02-01');
  });

  test('Gesundheits-Ampel', () async {
    await initializeDateFormatting('de_DE');
    HorseHealthData h(String last, int weeks) => HorseHealthData(
        id: 'x', updatedAt: 1, updatedBy: 'd', deleted: false, createdAt: 1,
        horseId: 'h', kind: 'Impfung', lastOn: last, intervalWeeks: weeks);
    final now = DateTime(2026, 12, 4);
    expect(healthStatus(h('2026-12-01', 26), now).level, 0);
    expect(healthStatus(h('2026-10-20', 8), now).level, 2); // fällig 15.12.: in 11 Tagen
    expect(healthStatus(h('2026-01-01', 8), now).level, 3);
    expect(healthStatus(h('2026-10-30', 8), now).level, 1); // fällig 25.12.: in 21 Tagen
  });
}
