import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/sport_repo.dart';
import 'package:eigene_app/data/vorlagen_repo.dart';
import 'package:eigene_app/export/data_export.dart';
import 'package:eigene_app/logic/leistung.dart';
import 'package:eigene_app/logic/sport.dart';
import 'package:flutter_test/flutter_test.dart';

// Alle Daten in diesen Tests sind erfunden.

SportMetric m(String kind, String date, double? v, {String source = 'Eigene', String? extra, String id = ''}) => SportMetric(
    id: id.isEmpty ? '$kind$date$source${v ?? 0}' : id,
    updatedAt: int.parse(date.replaceAll('-', '')),
    updatedBy: 'x',
    deleted: false,
    createdAt: 1,
    date: date,
    kind: kind,
    value: v,
    source: source,
    extra: extra);

SportRun run(String d, double km, int sec, {String state = 'erledigt', int? pmax}) => SportRun(
    id: '$d$km$state', updatedAt: 1, updatedBy: 'x', deleted: false, createdAt: 1, date: d, km: km, seconds: sec, pulseMax: pmax, state: state);

String zt(List<Zone> z) => z.map((e) => e.text).join(' | ');

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('Formeln', () {
    test('Tanaka und Karvonen mit Rechenbeispiel', () {
      expect(tanaka(40), closeTo(180, 1e-9));
      // Reserve 190 − 50 = 140: Zonen ab 50, 60, 70, 80, 90 % der Reserve
      expect(zt(karvonen(190, 50)), '120–133 | 134–147 | 148–161 | 162–175 | 176–190');
    });

    test('LTHR-Zonen nach Friel, auf fünf Zonen zusammengefasst', () {
      expect(zt(lthrZonen(160, hfmax: 190)), 'bis 135 | 136–143 | 144–151 | 152–159 | 160–190');
      expect(lthrZonen(160).last.text, 'ab 160');
    });

    test('Laborzonen aus LT1 und LT2', () {
      expect(zt(laborZonen(140, 165, hfmax: 190)), 'bis 125 | 126–139 | 140–152 | 153–164 | 165–190');
    });

    test('VDOT (Daniels), Riegel, VO2max aus Puls, BMI', () {
      expect(vdot(5000, 1200), closeTo(49.8, 0.1)); // 5 km in 20:00
      expect(vdot(10000, 2500), closeTo(vdot(5000, 1200), 2.5));
      expect(riegel(1200, 5000, 10000), closeTo(2502.3, 1));
      expect(vo2AusPuls(190, 50), closeTo(58.14, 0.01));
      expect(bmi(81, 180), closeTo(25.0, 0.01));
      expect(bmi(null, 180), isNull);
    });

    test('Alter wächst am Geburtstag', () {
      const p = Profil(geburt: '1985-06-15');
      expect(p.alterAm('2026-06-14'), 40);
      expect(p.alterAm('2026-06-15'), 41);
      expect(const Profil().alterAm('2026-06-15'), isNull);
    });
  });

  group('Gültiger Wert', () {
    test('Labor schlägt Test schlägt Uhr, innerhalb der Quelle gilt der neueste', () {
      final w = [
        m(kHfmax, '2026-01-01', 188, source: 'Labor'),
        m(kHfmax, '2026-06-01', 192, source: 'Test'),
        m(kHfmax, '2026-09-01', 195, source: 'Uhr'),
      ];
      expect(gueltig(w, kHfmax, '2026-12-01')!.wert, 188);
      expect(gueltig([...w, m(kHfmax, '2026-03-01', 190, source: 'Labor')], kHfmax, '2026-12-01')!.wert, 190);
      // Rückblick: vor dem Labortermin gilt der Test noch nicht, weil es ihn noch nicht gab
      expect(gueltig(w, kHfmax, '2025-12-31'), isNull);
      expect(gueltig(w, kHfmax, '2026-07-01')!.quelle, 'Labor');
    });

    test('Gewicht und Ruhepuls: der neueste Wert gewinnt, egal welche Quelle', () {
      final w = [m(kRuhepuls, '2026-01-01', 48, source: 'Labor'), m(kRuhepuls, '2026-05-01', 52, source: 'Uhr')];
      expect(gueltig(w, kRuhepuls, '2026-12-01', neuesteGewinnt: true)!.wert, 52);
    });

    test('Gelöschte Werte zählen nicht', () {
      final x = m(kGewicht, '2026-01-01', 80);
      final del = SportMetric(
          id: 'd', updatedAt: 9, updatedBy: 'x', deleted: true, createdAt: 1, date: '2026-02-01', kind: kGewicht, value: 70, source: 'Eigene');
      expect(gueltig([x, del], kGewicht, '2026-12-01', neuesteGewinnt: true)!.wert, 80);
    });
  });

  group('Stand', () {
    const profil = Profil(geburt: '1985-06-15', geschlecht: 'm', groesse: 180);

    test('Ohne Messwerte: Tanaka nach Alter, Zonen erst mit Ruhepuls', () {
      var s = leistungsstand(tag: '2026-12-13', profil: profil, werte: const [], laeufe: const []);
      expect(s.alter, 41);
      expect(s.hfmax, closeTo(208 - 0.7 * 41, 1e-9));
      expect(s.hfmaxBasis, 'Tanaka');
      expect(s.zonen, isEmpty);
      s = leistungsstand(tag: '2026-12-13', profil: profil, werte: [m(kRuhepuls, '2026-12-01', 50)], laeufe: const []);
      expect(s.zonen.keys, ['berechnet']);
      expect(s.zonenGewaehlt, 'berechnet');
    });

    test('Vier Spalten, automatische Reihenfolge und Handwahl', () {
      final w = [
        m(kRuhepuls, '2026-12-01', 50),
        m(kHfmax, '2026-11-01', 190, source: 'Test'),
        m(kLthr, '2026-11-02', 160, source: 'Test'),
        m(kLt1, '2026-10-01', 140, source: 'Labor'),
        m(kLt2, '2026-10-01', 165, source: 'Labor'),
        m(kZonen, '2026-12-05', null, source: 'Frei', extra: zonenJson(karvonen(190, 52))),
      ];
      var s = leistungsstand(tag: '2026-12-13', profil: profil, werte: w, laeufe: const []);
      expect(s.zonen.keys.toSet(), {'berechnet', 'test', 'labor', 'frei'});
      expect(s.zonenGewaehlt, 'labor');
      expect(zt(s.zonen['labor']!.zonen), 'bis 125 | 126–139 | 140–152 | 153–164 | 165–190');
      expect(zt(s.zonen['test']!.zonen), 'bis 135 | 136–143 | 144–151 | 152–159 | 160–190');
      expect(zt(s.zonen['berechnet']!.zonen), '120–133 | 134–147 | 148–161 | 162–175 | 176–190');
      s = leistungsstand(tag: '2026-12-13', profil: profil, werte: w, laeufe: const [], zonenWahl: 'frei');
      expect(s.zonenGewaehlt, 'frei');
      expect(s.zonenManuell, isTrue);
      // Gewählte Spalte gibt es nicht: automatisch
      s = leistungsstand(tag: '2026-12-13', profil: profil, werte: w.sublist(0, 3), laeufe: const [], zonenWahl: 'labor');
      expect(s.zonenGewaehlt, 'test');
    });

    test('Rückblick: später eingetragene Werte fehlen noch', () {
      final w = [m(kGewicht, '2026-01-10', 82), m(kGewicht, '2026-11-10', 78.5), m(kRuhepuls, '2026-11-10', 50)];
      final alt = leistungsstand(tag: '2026-06-01', profil: profil, werte: w, laeufe: const []);
      final neu = leistungsstand(tag: '2026-12-13', profil: profil, werte: w, laeufe: const []);
      expect(alt.gewicht!.wert, 82);
      expect(alt.zonen, isEmpty);
      expect(neu.gewicht!.wert, 78.5);
      expect(alt.alter, 40);
      final a = alt.kennzahlen(), b = neu.kennzahlen();
      final gi = a.indexWhere((k) => k.label == 'Gewicht');
      expect(b[gi].diffZu(a[gi]), '−3,5 kg'.replaceAll(' kg', ' kg'));
      expect(b[0].diffZu(a[0]), '+1 Jahre');
    });

    test('Bestzeiten: Training zählt nur erledigte Läufe der passenden Länge', () {
      final laeufe = [
        run('2026-03-01', 5.05, 1500), // 5 km, anteilig 1485,1 s
        run('2026-03-08', 5.0, 1400, state: 'geplant'), // zählt nie
        run('2026-03-15', 5.2, 1300), // über 3 % länger: nicht für 5 km
        run('2026-04-01', 10.0, 3200),
        run('2026-04-08', 4.9, 1200), // zu kurz
      ];
      final s = leistungsstand(
          tag: '2026-12-13',
          profil: profil,
          werte: [m('bestzeit_5', '2026-05-01', 1450, source: 'Wettkampf'), m('bestzeit_5', '2026-06-01', 1500, source: 'Wettkampf')],
          laeufe: laeufe);
      expect(s.bestzeitTraining['bestzeit_5']!.sekunden, closeTo(1500 * 5 / 5.05, 0.01));
      expect(s.bestzeitTraining['bestzeit_10']!.sekunden, 3200);
      expect(s.bestzeitWettkampf['bestzeit_5']!.sekunden, 1450);
      expect(s.bestzeiten['bestzeit_5']!.training, isFalse); // 1450 schlägt 1485
      expect(s.bestzeiten['bestzeit_10']!.training, isTrue);
      expect(s.bestzeitTraining.containsKey('bestzeit_21'), isFalse);
      // VO2max-Schätzung aus der Wettkampfzeit
      expect(s.vo2Bestzeit, closeTo(vdot(5000, 1450), 1e-9));
      expect(s.vo2max!.$2, 'geschätzt aus Bestzeit');
    });

    test('VO2max: Labor vor Schätzung, Höchstpuls aus Läufen nur als Hinweis', () {
      final s = leistungsstand(
          tag: '2026-12-13',
          profil: profil,
          werte: [m(kVo2max, '2026-02-01', 55.2, source: 'Labor'), m(kRuhepuls, '2026-12-01', 50)],
          laeufe: [run('2026-10-01', 8, 2400, pmax: 187), run('2024-10-01', 8, 2400, pmax: 199), run('2026-10-02', 8, 2400, state: 'geplant', pmax: 205)]);
      expect(s.vo2max, (55.2, 'Labor'));
      expect(s.vo2Puls, isNotNull);
      expect(s.hfmaxVorschlag, 187);
      expect(s.hfmaxBasis, 'Tanaka'); // der Hinweis wird nicht von selbst übernommen
    });
  });

  group('Datenbank', () {
    test('Geplante Einheiten zählen nicht, bleiben aber in den Listen und lassen sich löschen', () async {
      final db = AppDatabase.memory();
      final repo = await Repo.open(db);
      final erledigt = await repo.saveRun(data: const SportRunsCompanion(date: Value('2026-12-01'), km: Value(10), seconds: Value(3000)));
      final plan = await repo.saveRun(data: const SportRunsCompanion(date: Value('2026-12-20'), km: Value(15), seconds: Value(4800), state: Value('geplant')));
      await repo.saveOtherSport(data: const SportOtherCompanion(date: Value('2026-12-21'), sport: Value('Radfahren'), state: Value('geplant')));
      await repo.saveSet(data: const SportSetsCompanion(date: Value('2026-12-22'), exercise: Value('Kniebeuge'), kg: Value(100), reps: Value(5), state: Value('geplant')));
      await repo.saveSet(data: const SportSetsCompanion(date: Value('2026-12-02'), exercise: Value('Kniebeuge'), kg: Value(80), reps: Value(5)));

      expect((await repo.watchRuns().first).map((r) => r.id), [erledigt]);
      expect(await repo.watchRunsAll().first, hasLength(2));
      expect(await repo.watchOtherSport().first, isEmpty);
      expect(await repo.watchOtherSportAll().first, hasLength(1));
      expect((await repo.watchSets().first).single.kg, 80);
      expect(await repo.watchSetsAll().first, hasLength(2));
      // Vorbelegung der Gewichte nimmt keine Planwerte
      expect(await repo.lastKgOf('Kniebeuge', null), 80);

      final y = computeSport(2026,
          runs: await repo.watchRuns().first, sets: await repo.watchSets().first, others: await repo.watchOtherSport().first, rides: const []);
      expect(y.runs, 1);
      expect(y.runKm, 10);
      expect(y.sets, 1);

      // Nachtragen: Zustand ändern und Ist-Werte anpassen, dann zählt der Lauf
      await repo.saveRun(id: plan, data: const SportRunsCompanion(state: Value('erledigt'), km: Value(14.2), seconds: Value(4500)));
      final jetzt = await repo.watchRuns().first;
      expect(jetzt, hasLength(2));
      expect(jetzt.firstWhere((r) => r.id == plan).km, 14.2);

      // Kraft: ganzer Tag
      await repo.setSetsState('2026-12-22', 'erledigt');
      expect(await repo.watchSets().first, hasLength(2));
      await repo.setSetsState('2026-12-22', 'ausgefallen');
      expect(await repo.watchSets().first, hasLength(1));

      // Löschen geplanter Einheiten
      final geplant = await repo.saveRun(data: const SportRunsCompanion(date: Value('2026-12-25'), state: Value('geplant')));
      await repo.softDelete(db.sportRuns, geplant);
      expect((await repo.watchRunsAll().first).any((r) => r.id == geplant), isFalse);
      await db.close();
    });

    test('Vorlage legt geplante Sätze an', () async {
      final db = AppDatabase.memory();
      final repo = await Repo.open(db);
      await repo.saveSet(data: const SportSetsCompanion(date: Value('2026-12-01'), ord: Value(1), setNo: Value(1), exercise: Value('Bankdrücken'), kg: Value(60), reps: Value(8)));
      final day = await repo.watchSets().first;
      await repo.saveKraftTemplate('Brust', day);
      final t = (await repo.watchTemplates(vorlageKraft).first).single;
      expect(await repo.applyKraftTemplate('2026-12-15', t.data, state: 'geplant'), 1);
      final plan = (await repo.watchSetsAll().first).firstWhere((s) => s.date == '2026-12-15');
      expect(plan.state, 'geplant');
      expect(plan.kg, 60);
      expect(await repo.watchSets().first, hasLength(1));
      await db.close();
    });

    test('Leistungswerte speichern, ändern, löschen, sortiert neueste zuerst', () async {
      final db = AppDatabase.memory();
      final repo = await Repo.open(db);
      await repo.saveMetric(data: const SportMetricsCompanion(date: Value('2026-01-01'), kind: Value(kGewicht), value: Value(80)));
      final id = await repo.saveMetric(data: const SportMetricsCompanion(date: Value('2026-06-01'), kind: Value(kGewicht), value: Value(78)));
      await repo.saveMetric(id: id, data: const SportMetricsCompanion(value: Value(77.5), note: Value('nach Urlaub')));
      var l = await repo.watchMetrics().first;
      expect(l.map((x) => x.value), [77.5, 80]);
      expect(vorgaenger(l, l.first)!.value, 80);
      expect(vorgaenger(l, l.last), isNull);
      expect(messText(l.first), '77,5 kg');
      await repo.softDelete(db.sportMetrics, id);
      l = await repo.watchMetrics().first;
      expect(l, hasLength(1));
      await db.close();
    });

    test('Excel-Export: Leistungswerte und geplante Einheiten getrennt, Läufe ohne Plan', () async {
      final db = AppDatabase.memory();
      final repo = await Repo.open(db);
      await repo.saveRun(data: const SportRunsCompanion(date: Value('2026-12-01'), km: Value(5), seconds: Value(1500)));
      await repo.saveRun(data: const SportRunsCompanion(date: Value('2026-12-20'), km: Value(8), state: Value('geplant')));
      await repo.saveMetric(data: const SportMetricsCompanion(date: Value('2026-12-01'), kind: Value(kRuhepuls), value: Value(50)));
      final sheets = {for (final s in await buildDataSheets(repo)) s.name: s};
      expect(sheets['Läufe']!.rows, hasLength(1));
      expect(sheets['Geplante Einheiten']!.rows, hasLength(1));
      expect(sheets['Geplante Einheiten']!.rows.single[2], 'geplant');
      expect(sheets['Leistungswerte']!.rows, hasLength(1));
      await db.close();
    });

    test('Datenbank der Version 11 wird auf 12 gehoben: alte Einheiten zählen weiter', () async {
      final dir = Directory.systemTemp.createTempSync('r3nk_mig12');
      final file = File('${dir.path}/db.sqlite');
      var db = AppDatabase.file(file);
      var repo = await Repo.open(db);
      await repo.saveRun(data: const SportRunsCompanion(date: Value('2026-12-01'), km: Value(5), seconds: Value(1500)));
      await repo.saveOtherSport(data: const SportOtherCompanion(date: Value('2026-12-02'), sport: Value('Schwimmen')));
      await repo.saveSet(data: const SportSetsCompanion(date: Value('2026-12-03'), exercise: Value('Rudern')));
      final trig = await db.customSelect("SELECT name FROM sqlite_master WHERE type = 'trigger'").get();
      for (final r in trig) {
        await db.customStatement('DROP TRIGGER ${r.read<String>('name')}');
      }
      for (final t in ['sport_runs', 'sport_sets', 'sport_other']) {
        await db.customStatement('ALTER TABLE $t DROP COLUMN state');
      }
      await db.customStatement('DROP TABLE sport_metrics');
      await db.customStatement('PRAGMA user_version = 11');
      await db.close();
      db = AppDatabase.file(file);
      repo = await Repo.open(db);
      expect((await repo.watchRuns().first).single.state, 'erledigt');
      expect(await repo.watchOtherSport().first, hasLength(1));
      expect(await repo.watchSets().first, hasLength(1));
      await repo.saveMetric(data: const SportMetricsCompanion(date: Value('2026-12-04'), kind: Value(kGewicht), value: Value(80)));
      expect(await repo.watchMetrics().first, hasLength(1));
      await db.close();
    });
  });
}
