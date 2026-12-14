import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sport_repo.dart';
import 'package:eigene_app/logic/belastung.dart';
import 'package:eigene_app/logic/leistung.dart';
import 'package:flutter_test/flutter_test.dart';

// Alle Daten in diesen Tests sind erfunden.

SportMetric m(String kind, String date, double v, {String source = 'Eigene'}) => SportMetric(
    id: '$kind$date$source', updatedAt: 1, updatedBy: 'x', deleted: false, createdAt: 1, date: date, kind: kind, value: v, source: source);

String iso(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final heute = DateTime(2026, 12, 13); // ein Sonntag
  const profil = Profil(geburt: '1985-06-15', geschlecht: 'm');
  Leistungsstand Function(String) standMit(List<SportMetric> w) =>
      (tag) => leistungsstand(tag: tag, profil: profil, werte: w, laeufe: const []);

  group('Belastung je Einheit', () {
    test('TRIMP nach Banister mit Rechenbeispiel, Männer und Frauen', () {
      // 60 min, Ø 150, Ruhe 50, Max 190: x = 100/140
      expect(trimp(minuten: 60, puls: 150, ruhe: 50, maximal: 190), closeTo(108.1, 0.2));
      expect(trimp(minuten: 60, puls: 150, ruhe: 50, maximal: 190, geschlecht: 'w'), closeTo(121.5, 0.3));
      expect(trimp(minuten: 60, puls: 40, ruhe: 50, maximal: 190), 0); // unter Ruhepuls: x = 0
      expect(trimp(minuten: 0, puls: 150, ruhe: 50, maximal: 190), 0);
      expect(trimp(minuten: 60, puls: 150, ruhe: 190, maximal: 190), 0);
    });

    test('Pulsmethode mit den Werten des Tages, sonst Anstrengung, sonst keine Zahl', () {
      final w = [m(kRuhepuls, '2026-01-01', 50), m(kHfmax, '2026-01-01', 190, source: 'Test')];
      final st = standMit(w)('2026-12-01');
      const mitPuls = Einheit(datum: '2026-12-01', bereich: 'Laufen', sekunden: 3600, puls: 150);
      expect(belastungEinheit(mitPuls, st)!, closeTo(108.1, 0.2));
      const mitEffort = Einheit(datum: '2026-12-01', bereich: 'Anderer Sport', sekunden: 3600, anstrengung: 6);
      expect(belastungEinheit(mitEffort, st), closeTo(108, 1e-9)); // 60 · 6 · 0,3
      const nichts = Einheit(datum: '2026-12-01', bereich: 'Laufen', sekunden: 3600);
      expect(belastungEinheit(nichts, st), isNull);
      // Ohne Ruhepuls fällt es auf die Anstrengung zurück
      final ohneRuhe = standMit(const [])('2026-12-01');
      const beides = Einheit(datum: '2026-12-01', bereich: 'Laufen', sekunden: 1800, puls: 150, anstrengung: 4);
      expect(belastungEinheit(beides, ohneRuhe), closeTo(36, 1e-9));
    });

    test('Ältere Einheiten behalten den Puls von damals', () {
      final w = [m(kRuhepuls, '2026-01-01', 50), m(kHfmax, '2026-01-01', 190, source: 'Test'), m(kHfmax, '2026-11-01', 200, source: 'Test')];
      const e = Einheit(datum: '2026-06-01', bereich: 'Laufen', sekunden: 3600, puls: 150);
      final alt = belastungEinheit(e, standMit(w)('2026-06-01'))!;
      final neu = belastungEinheit(const Einheit(datum: '2026-12-01', bereich: 'Laufen', sekunden: 3600, puls: 150), standMit(w)('2026-12-01'))!;
      expect(alt, closeTo(108.1, 0.2));
      expect(neu, lessThan(alt)); // höherer Maximalpuls: gleiche Arbeit, kleinerer Anteil
    });
  });

  group('Wochen, Akut:Chronisch, Form', () {
    List<Einheit> taeglich(int tage, {int sek = 3600, int effort = 5}) => [
          for (var i = 0; i < tage; i++)
            Einheit(datum: iso(heute.subtract(Duration(days: i))), bereich: 'Laufen', sekunden: sek, anstrengung: effort)
        ];

    test('Sommerzeit: die letzten 7 Tage bleiben 7 Kalendertage', () {
      // Läuft mit TZ=Europe/Berlin (siehe CI): Der 28.03.2027 hat nur 23 Stunden.
      final nachUmstellung = DateTime(2027, 3, 29, 0, 30);
      final tage = [
        for (var d = 23; d <= 29; d++) Einheit(datum: '2027-03-${d.toString().padLeft(2, '0')}', bereich: 'Laufen', sekunden: 3600, anstrengung: 5)
      ];
      final b = rechneBelastung(einheiten: tage, heute: nachUmstellung, standAm: standMit(const []));
      expect(b.akut, closeTo(630, 1e-6)); // 7 · 90, der 28.03. fehlt nicht
    });

    test('Wochenstart ist der Montag', () {
      expect(wochenStart(heute), '2026-12-07');
      expect(wochenStart(DateTime(2026, 12, 7)), '2026-12-07');
    });

    test('Gleichmäßiges Training: Verhältnis 1,0, grün', () {
      final b = rechneBelastung(einheiten: taeglich(28), heute: heute, standAm: standMit(const []));
      expect(b.akut, closeTo(630, 1e-6)); // 7 · 90
      expect(b.chronischWoche, closeTo(630, 1e-6)); // 28 · 90 ÷ 4
      expect(b.verhaeltnis, closeTo(1.0, 1e-9));
      expect(ampelAkutChronisch(b.verhaeltnis!), 0);
    });

    test('Plötzlicher Anstieg: Verhältnis 4, rot; Rückstand: grau', () {
      final steil = rechneBelastung(einheiten: taeglich(7), heute: heute, standAm: standMit(const []));
      expect(steil.verhaeltnis, closeTo(4.0, 1e-9));
      expect(ampelAkutChronisch(steil.verhaeltnis!), 3);
      expect(ampelAkutChronisch(0.5), 4);
      expect(ampelAkutChronisch(1.4), 1);
      expect(ampelAkutChronisch(1.3), 0);
      final keine = rechneBelastung(einheiten: const [], heute: heute, standAm: standMit(const []));
      expect(keine.verhaeltnis, isNull);
    });

    test('Geplante und ausgefallene Einheiten zählen nicht, geplante erscheinen als Plan der Woche', () {
      final alle = [
        ...taeglich(3),
        const Einheit(datum: '2026-12-14', bereich: 'Laufen', sekunden: 3600, anstrengung: 10, geplant: true),
        const Einheit(datum: '2026-12-08', bereich: 'Laufen', sekunden: 3600, anstrengung: 10, geplant: true),
      ];
      final b = rechneBelastung(einheiten: alle, heute: heute, standAm: standMit(const []));
      expect(b.akut, closeTo(270, 1e-9)); // nur die drei erledigten
      expect(b.wochenPlan['2026-12-07'], closeTo(180, 1e-9)); // der Dienstag dieser Woche
      expect(b.wochenPlan['2026-12-14'], closeTo(180, 1e-9)); // Montag der nächsten
      expect(b.wochen['2026-12-07']!['Laufen'], closeTo(270, 1e-9)); // 11., 12., 13.
    });

    test('Einheiten ohne Puls und Anstrengung werden gezählt, aber nicht bewertet', () {
      final b = rechneBelastung(einheiten: [
        const Einheit(datum: '2026-12-12', bereich: 'Laufen', sekunden: 3000),
        const Einheit(datum: '2026-12-12', bereich: 'Laufen', anstrengung: 5),
      ], heute: heute, standAm: standMit(const []));
      expect(b.ohneWert, 2);
      expect(b.akut, 0);
    });

    test('Fitness, Ermüdung und Form bei gleichbleibender Belastung', () {
      final b = rechneBelastung(einheiten: taeglich(200), heute: heute, standAm: standMit(const []));
      expect(b.fitness, closeTo(90, 2));
      expect(b.ermuedung, closeTo(90, 0.1));
      expect(b.form, lessThan(0));
      // Pause: die Ermüdung fällt schneller als die Fitness, die Form wird positiv
      final pause = rechneBelastung(
          einheiten: [for (var i = 14; i < 200; i++) Einheit(datum: iso(heute.subtract(Duration(days: i))), bereich: 'Laufen', sekunden: 3600, anstrengung: 5)],
          heute: heute,
          standAm: standMit(const []));
      expect(pause.form, greaterThan(0));
    });

    test('Zeit je Zone nach Durchschnittspuls', () {
      final w = [m(kRuhepuls, '2026-01-01', 50), m(kHfmax, '2026-01-01', 190, source: 'Test')];
      final b = rechneBelastung(einheiten: const [
        Einheit(datum: '2026-12-10', bereich: 'Laufen', sekunden: 3600, puls: 150), // Zone 3 (148–161)
        Einheit(datum: '2026-12-11', bereich: 'Laufen', sekunden: 1800, puls: 125), // Zone 1
        Einheit(datum: '2026-12-12', bereich: 'Laufen', sekunden: 1200, puls: 180), // Zone 5
      ], heute: heute, standAm: standMit(w));
      expect(b.zonenMinuten[2], closeTo(60, 1e-9));
      expect(b.zonenMinuten[0], closeTo(30, 1e-9));
      expect(b.zonenMinuten[4], closeTo(20, 1e-9));
    });
  });

  group('Datenbank', () {
    test('Krafttag: Dauer und Anstrengung gelten für den ganzen Tag und zählen als Einheit', () async {
      final db = AppDatabase.memory();
      final repo = await Repo.open(db);
      await repo.saveSet(data: const SportSetsCompanion(date: Value('2026-12-10'), exercise: Value('Kniebeuge'), kg: Value(80), reps: Value(5)));
      await repo.saveSet(data: const SportSetsCompanion(date: Value('2026-12-10'), exercise: Value('Bankdrücken'), kg: Value(60), reps: Value(8)));
      await repo.setDayInfo('2026-12-10', seconds: 3600, effort: 7);
      final saetze = await repo.watchSetsAll().first;
      expect(saetze.every((x) => x.seconds == 3600 && x.effort == 7), isTrue);
      final es = einheitenAus(laeufe: const [], andere: const [], saetze: saetze);
      expect(es, hasLength(1));
      expect(es.single.bereich, 'Kraft');
      expect(es.single.sekunden, 3600);
      expect(es.single.anstrengung, 7);
      await db.close();
    });

    test('Anstrengung wird gespeichert und fließt in die Einheiten ein', () async {
      final db = AppDatabase.memory();
      final repo = await Repo.open(db);
      await repo.saveRun(data: const SportRunsCompanion(date: Value('2026-12-12'), seconds: Value(3600), effort: Value(6)));
      await repo.saveOtherSport(data: const SportOtherCompanion(date: Value('2026-12-11'), sport: Value('Radfahren'), seconds: Value(5400), effort: Value(4), state: Value('geplant')));
      final es = einheitenAus(laeufe: await repo.watchRunsAll().first, andere: await repo.watchOtherSportAll().first);
      expect(es, hasLength(2));
      expect(es.firstWhere((e) => e.bereich == 'Laufen').anstrengung, 6);
      expect(es.firstWhere((e) => e.bereich == 'Anderer Sport').geplant, isTrue);
      await db.close();
    });

    test('Datenbank der Version 12 wird auf 13 gehoben: Läufe bleiben, Anstrengung ist leer', () async {
      final dir = Directory.systemTemp.createTempSync('r3nk_mig13');
      final file = File('${dir.path}/db.sqlite');
      var db = AppDatabase.file(file);
      var repo = await Repo.open(db);
      await repo.saveRun(data: const SportRunsCompanion(date: Value('2026-12-01'), km: Value(5), seconds: Value(1500)));
      await repo.saveOtherSport(data: const SportOtherCompanion(date: Value('2026-12-02'), sport: Value('Schwimmen')));
      final trig = await db.customSelect("SELECT name FROM sqlite_master WHERE type = 'trigger'").get();
      for (final r in trig) {
        await db.customStatement('DROP TRIGGER ${r.read<String>('name')}');
      }
      for (final t in ['sport_runs', 'sport_other']) {
        await db.customStatement('ALTER TABLE $t DROP COLUMN effort');
      }
      for (final c in ['seconds', 'pulse_avg', 'effort']) {
        await db.customStatement('ALTER TABLE sport_sets DROP COLUMN $c');
      }
      await db.customStatement('PRAGMA user_version = 12');
      await db.close();
      db = AppDatabase.file(file);
      repo = await Repo.open(db);
      final r = (await repo.watchRuns().first).single;
      expect(r.effort, isNull);
      expect(r.km, 5);
      await repo.saveRun(id: r.id, data: const SportRunsCompanion(effort: Value(7)));
      expect((await repo.watchRuns().first).single.effort, 7);
      expect(await repo.watchOtherSport().first, hasLength(1));
      await db.close();
    });
  });
}
