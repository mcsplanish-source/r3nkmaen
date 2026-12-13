import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sport_repo.dart';
import 'package:eigene_app/features/kalender/ebenen.dart';
import 'package:eigene_app/features/kalender/tages_daten.dart';
import 'package:eigene_app/features/sport/sport_overview.dart';
import 'package:eigene_app/logic/plan_anzeige.dart';
import 'package:flutter_test/flutter_test.dart';

// Alle Daten in diesen Tests sind erfunden.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<(AppDatabase, Repo)> db() async {
    final d = AppDatabase.memory();
    final repo = await Repo.open(d);
    await repo.saveRun(data: const SportRunsCompanion(date: Value('2026-12-14'), km: Value(10), kind: Value('Dauerlauf'), state: Value('geplant')));
    await repo.saveRun(data: const SportRunsCompanion(date: Value('2026-12-12'), km: Value(5), seconds: Value(1500)));
    await repo.saveOtherSport(data: const SportOtherCompanion(date: Value('2026-12-15'), sport: Value('Schwimmen'), state: Value('geplant')));
    await repo.saveSet(data: const SportSetsCompanion(date: Value('2026-12-16'), exercise: Value('Kniebeuge'), state: Value('geplant')));
    await repo.saveSet(data: const SportSetsCompanion(date: Value('2026-12-16'), exercise: Value('Bankdrücken'), state: Value('geplant')));
    return (d, repo);
  }

  test('planEintraege: nur geplante, Krafttag einmal, nach Datum', () async {
    final (d, repo) = await db();
    final plan = planEintraege(
        await repo.watchRunsAll().first, await repo.watchSetsAll().first, await repo.watchOtherSportAll().first);
    expect([for (final p in plan) '${p.date} ${p.text}'],
        ['2026-12-14 Dauerlauf 10.0 km', '2026-12-15 Schwimmen', '2026-12-16 Krafttraining']);
    await d.close();
  });

  test('Kalender: geplante Einheiten nur auf Wunsch, dezent mit „Geplant:“', () async {
    final (d, repo) = await db();
    final plan = planEintraege(
        await repo.watchRunsAll().first, await repo.watchSetsAll().first, await repo.watchOtherSportAll().first);
    final sport = SportData(const [], const [], const [], const [], plan);
    TagesDaten daten(bool an) => TagesDaten(
        sport: sport, tasks: const [], vehicles: const [], horseDays: const [], horses: const {}, termine: const {}, cats: const {}, planSichtbar: an);
    expect(daten(false).dots('2026-12-14', Ebenen.alle), isEmpty);
    expect(daten(false).chips('2026-12-14', Ebenen.alle), isEmpty);
    expect(daten(true).dots('2026-12-14', Ebenen.alle), hasLength(1));
    expect(daten(true).chips('2026-12-14', Ebenen.alle).single.text, startsWith('Geplant: Dauerlauf'));
    expect(daten(true).chips('2026-12-13', Ebenen.alle), isEmpty);
    await d.close();
  });

  test('Hinweis: nur vergangene, nicht nachgetragene Einheiten, eine Zeile', () {
    expect(planOffenHinweis(['2026-12-14', '2026-12-20'], '2026-12-13'), isNull);
    final o = planOffenHinweis(['2026-12-02', '2026-12-10', '2026-12-20'], '2026-12-13')!;
    expect(o.anzahl, 2);
    expect(o.aeltester, '2026-12-02');
  });

  test('Anzeige: Standard überall aus', () {
    expect(PlanAnzeige.parse(null, null).start, isFalse);
    expect(PlanAnzeige.parse('1', '0').start, isTrue);
    expect(PlanAnzeige.parse('1', '0').hinweise, isFalse);
  });
}
