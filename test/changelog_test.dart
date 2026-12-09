import 'package:drift/drift.dart';
import 'package:eigene_app/data/changelog.dart';
import 'package:eigene_app/data/checks.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/sport_repo.dart';
import 'package:eigene_app/ui/theme.dart';
import 'package:flutter/widgets.dart' show Brightness;
import 'package:flutter_test/flutter_test.dart';
import 'package:eigene_app/data/plausi_repo.dart';

void main() {
  late AppDatabase db;
  late Repo repo;
  setUp(() async {
    db = AppDatabase.memory();
    repo = await Repo.open(db);
  });
  tearDown(() => db.close());

  test('Anlegen, Ändern, Löschen werden protokolliert; Zurücksetzen stellt her', () async {
    final log = ChangeLogService(repo);
    final id = await repo.saveRun(
        data: SportRunsCompanion(date: const Value('2026-05-01'), km: const Value(10), seconds: const Value(3600)));
    var rows = await db.select(db.changeLog).get();
    expect(rows.length, 1);
    expect(rows.first.action, 'neu');
    expect(rows.first.tbl, 'sport_runs');

    await repo.saveRun(id: id, data: const SportRunsCompanion(km: Value(12)));
    rows = await (db.select(db.changeLog)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    expect(rows.length, 2);
    expect(rows[1].action, 'geaendert');
    final d = ChangeLogService.diff(rows[1]);
    expect(d.single.field, 'km');
    expect(d.single.before, '10.0');
    expect(d.single.after, '12.0');
    expect(ChangeLogService.subject(rows[1]), contains('01.05.2026'));

    await log.restore(rows[1]);
    final run = await (db.select(db.sportRuns)..where((t) => t.id.equals(id))).getSingle();
    expect(run.km, 10);
    expect(run.deleted, false);

    await repo.softDelete(db.sportRuns, id);
    rows = await (db.select(db.changeLog)..orderBy([(t) => OrderingTerm.desc(t.id)])).get();
    expect(rows.first.action, 'geloescht');
    await log.restore(rows.first);
    final back = await (db.select(db.sportRuns)..where((t) => t.id.equals(id))).getSingle();
    expect(back.deleted, false);

    // „Angelegt“ zurücksetzen = Eintrag entfernen
    final first = await (db.select(db.changeLog)..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
    await log.restore(first.first);
    final gone = await (db.select(db.sportRuns)..where((t) => t.id.equals(id))).getSingle();
    expect(gone.deleted, true);
  });

  test('Einträge älter als 180 Tage werden entfernt', () async {
    await repo.saveRun(data: SportRunsCompanion(date: const Value('2026-05-01')));
    final log = ChangeLogService(repo);
    expect(await log.prune(), 0);
    expect(await log.prune(now: DateTime.now().add(const Duration(days: 181))), 1);
    expect(await db.select(db.changeLog).get(), isEmpty);
  });

  test('Datenprüfung findet Auffälligkeiten', () async {
    await repo.saveRun(data: SportRunsCompanion(date: const Value('2026-05-01'), km: const Value(10), seconds: const Value(100)));
    await repo.saveRun(data: SportRunsCompanion(date: const Value('2026-05-02'), km: const Value(5)));
    await repo.saveRide(
        data: RidesCompanion(date: const Value('2026-05-01'), horseId: const Value('gibt-es-nicht'), minutes: const Value(600)));
    final f = await DataChecks(db).run(now: DateTime(2026, 6, 1));
    final names = f.map((e) => e.check).toSet();
    expect(names, containsAll(['Lauf: Tempo unplausibel', 'Lauf: Zeit oder Strecke fehlt', 'Ritt ohne Pferd', 'Reitdauer unplausibel']));
    expect(f.first.level, 2);
  });

  test('Kein Plausifehler: Befund verschwindet und kommt zurück', () async {
    await repo.saveRun(data: SportRunsCompanion(date: const Value('2026-05-01'), km: const Value(10), seconds: const Value(100)));
    final f = (await DataChecks(db).run(now: DateTime(2026, 6, 1))).firstWhere((e) => e.check == 'Lauf: Tempo unplausibel');
    expect(f.table, 'sport_runs');
    await repo.dismissFinding(f.key, f.text);
    final rows = await repo.watchDismissed().first;
    expect(rows, hasLength(1));
    final after = await DataChecks(db).run(now: DateTime(2026, 6, 1), dismissed: PlausiRepo.keysOf(rows));
    expect(after.where((e) => e.check == 'Lauf: Tempo unplausibel'), isEmpty);
    await repo.restoreFinding(rows.first.id);
    expect(await repo.watchDismissed().first, isEmpty);
  });

  test('Datenprüfung ohne Daten: nichts auffällig', () async {
    expect(await DataChecks(db).run(), isEmpty);
  });

  test('Farbschema: System folgt Helligkeit, Standard bleibt Vorgabe', () {
    final c = ThemeController(systemBrightness: Brightness.dark);
    expect(c.palette.id, 'standard');
    c.setMode('system');
    expect(c.palette.dark, true);
    c.setSystemBrightness(Brightness.light);
    expect(c.palette.id, 'standard');
    c.setMode('schwarz');
    expect(AppColors.cream, Palette.schwarz.cream);
    c.setMode('standard');
  });

  test('Eigene Werte (Farbschema) werden nur lokal gespeichert', () async {
    await repo.setLocalValue('theme', 'dunkel');
    expect(await repo.localValue('theme'), 'dunkel');
  });
}
