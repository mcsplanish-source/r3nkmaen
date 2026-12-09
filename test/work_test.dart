import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/work_repo.dart';
import 'package:eigene_app/import/work_import.dart';
import 'package:eigene_app/logic/dates.dart';
import 'package:eigene_app/logic/work.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/haushalt_fixture.dart';
import 'support/xlsx_fixture.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  WorkConfig cfg({Map<int, YearConfig> years = const {}, int tagessoll = 480}) => WorkConfig(
      dienste: defaultDienste, zyklus: defaultZyklus, tagessoll: tagessoll, years: years);

  test('Zeitformat', () {
    expect(hhmm(9965), '166:05');
    expect(hhmm(-210), '-3:30');
    expect(hhmm(555, sign: true), '+9:15');
    expect(parseHhmm('8:45'), 525);
    expect(parseHhmm('8,5'), 510);
    expect(parseHhmm('-3:30'), -210);
    expect(parseHhmm('abc'), isNull);
  });

  test('Schichtrhythmus: Zyklustag am 1.1. und 29.02.-Regel', () {
    final c = cfg();
    // Voreinstellung: 2026 beginnt mit Tag 1; der Zyklus zählt je Jahr 366 Tage.
    expect(c.startDay(2026), 1);
    expect(c.startDay(2027), 7);
    expect(c.cycleDay(DateTime(2026, 1, 1)), 1);
    expect(c.plan(DateTime(2026, 1, 21)).label, 'Frühdienst 1');
    expect(c.plan(DateTime(2027, 1, 1)).label, 'Frei 1');
    // Schaltjahr 2028: 1.1. = (7 + 366) -> 3; Zyklus läuft durch den 29.02.
    expect(c.startDay(2028), 3);
    // Eigener Anker: 2030 beginnt mit Tag 4
    final own = WorkConfig(dienste: defaultDienste, zyklus: defaultZyklus, refYear: 2030, refDay: 4);
    expect(own.startDay(2030), 4);
    expect(own.startDay(2031), 10);
    final a = c.cycleDay(DateTime(2028, 2, 28));
    expect(c.cycleDay(DateTime(2028, 2, 29)), a % 10 + 1);
    // 2027 (kein Schaltjahr): der 01.03. überspringt den 29.02.
    final b = c.cycleDay(DateTime(2027, 2, 28));
    expect(c.cycleDay(DateTime(2027, 3, 1)), (b + 1) % 10 + 1);
  });

  // Läuft mit TZ=Europe/Berlin (siehe CI): Über die Sommerzeit-Umstellung hat
  // ein Tag nur 23 Stunden; der Rhythmus darf dadurch nicht hängen bleiben.
  test('Schichtrhythmus: Sommerzeit verschiebt den Rhythmus nicht', () {
    final c = cfg();
    // 2027: Umstellung am So 28.03. -> Spätdienst 2, Nachtdienst 1, dann Nachtdienst 2
    expect(c.plan(DateTime(2027, 3, 28)).label, 'Spätdienst 2');
    expect(c.plan(DateTime(2027, 3, 29)).label, 'Nachtdienst 1');
    expect(c.plan(DateTime(2027, 3, 30)).label, 'Nachtdienst 2');
    // Jeder Folgetag ist genau ein Rhythmustag weiter (2026–2040, alle Umstellungen)
    for (var d = DateTime(2026, 1, 1); d.year < 2041; d = DateTime(d.year, d.month, d.day + 1)) {
      final n = DateTime(d.year, d.month, d.day + 1);
      final skip = n.month == 3 && n.day == 1 && DateTime(n.year, 3, 0).day == 28 ? 1 : 0;
      expect(c.cycleDay(n), (c.cycleDay(d) + skip) % 10 + 1, reason: '$n');
    }
    // Neuer Rhythmus ab Stichtag (mit und ohne Schalttag-Ausgleich) ebenso
    for (final leap in [false, true]) {
      final r = WorkConfig(dienste: defaultDienste, zyklus: defaultZyklus, rhythms: [
        RhythmChange(id: 'r', from: DateTime(2026, 1, 1), startDay: 1, tage: defaultZyklus, leapAdjust: leap)
      ]);
      for (var d = DateTime(2026, 1, 1); d.year < 2041; d = DateTime(d.year, d.month, d.day + 1)) {
        final n = DateTime(d.year, d.month, d.day + 1);
        final skip = leap && n.month == 3 && n.day == 1 && DateTime(n.year, 3, 0).day == 28 ? 1 : 0;
        expect(r.cycleInfo(n).day, (r.cycleInfo(d).day + skip) % 10 + 1, reason: '$n leap=$leap');
      }
    }
  });

  test('Kalendertage über die Sommerzeit', () {
    expect(daysBetween(DateTime(2026, 1, 1), DateTime(2026, 3, 31)), 89);
    expect(daysBetween(DateTime(2026, 1, 1), DateTime(2026, 12, 31)), 364);
    expect(addDays(DateTime(2026, 10, 25), 1), DateTime(2026, 10, 26));
    expect(addDays(DateTime(2026, 3, 30), -1), DateTime(2026, 3, 29));
    expect(isoWeekOf(DateTime(2026, 7, 1)), 27);
    expect(isoWeekOf(DateTime(2027, 1, 1)), 53);
    expect(isoWeekOf(DateTime(2026, 3, 31)), 14);
  });

  test('Tagesrechnung: Soll, Feiertag, Änderung, abweichende Stunden', () {
    final c = cfg();
    // Neujahr 2026 (Do): Soll-frei
    final ny = calcDay(c, DateTime(2026, 1, 1), null);
    expect(ny.soll, 0);
    expect(ny.holiday, 'Neujahr');
    // Mi 21.01.: Frühdienst 1, 7:20, Soll 8:00
    final d = calcDay(c, DateTime(2026, 1, 21), null);
    expect(d.soll, 480);
    expect(d.ist, 440);
    expect(d.dienst, 'Frühdienst');
    // Urlaub am Spätdienst-Tag: Gutschrift des Plan-Dienstes (9:00)
    final u = calcDay(c, DateTime(2026, 1, 23), const DayEntry('2026-01-23', change: 'Urlaub'));
    expect(u.bucket, 'Urlaub');
    expect(u.ist, 540);
    expect(u.bucketMin, 540);
    // Lehrgang = Soll, abweichend 12:50 ersetzt alles
    final l = calcDay(c, DateTime(2026, 1, 8), const DayEntry('2026-01-08', change: 'Lehrgang'));
    expect(l.ist, 480);
    final h = calcDay(c, DateTime(2026, 1, 8), const DayEntry('2026-01-08', change: 'Lehrgang', hours: 770));
    expect(h.ist, 770);
    // Urlaub geplant zählt nur ohne Änderung
    final p = calcDay(c, DateTime(2026, 1, 23), const DayEntry('2026-01-23', planned: 'Urlaub'));
    expect(p.plannedBucket, 'Urlaub');
    expect(p.plannedMin, 540);
    expect(p.bucket, isNull);
    expect(calcDay(c, DateTime(2026, 12, 24), null).soll, 0);
  });

  test('Urlaubskonto: Abbuchungsreihenfolge, Verfall, Jahreswechsel', () {
    final c = cfg(years: {
      2026: const YearConfig(
          startMin: 600, restVJ: 480, zusVJ: 240, jahr: 4800, zusAkt: 480, stichMonat: 10, grenze1: 4800, grenze2: 480),
    });
    // 3 Urlaubstage im Januar (Mi–Fr 21.–23.01.: Frühdienst 1, Frühdienst 2, Spätdienst 1): 420 + 420 + 540
    final entries = {
      for (final d in ['2026-01-21', '2026-01-22', '2026-01-23']) d: DayEntry(d, change: 'Urlaub'),
    };
    final y = WorkCalc(c, entries).year(2026);
    expect(y.months[0].urlaub, 1380);
    final jan = y.urlaubIst[0];
    expect(jan.fRest, 480); // zuerst Resturlaub Vorjahr
    expect(jan.fZusVJ, 240); // dann Zusatzurlaub Vorjahr
    expect(jan.fJahr, 660);
    expect(jan.standJahr, 4800 - 660);
    expect(y.urlaubIst.last.total, 480 + 240 + 4800 + 480 - 1380);
    // Verfall im Oktober: Rest VJ ist aufgebraucht, nichts verfällt
    expect(y.urlaubIst[9].verfallRest, 0);
    // Konto: Anfang 600 + Saldo
    expect(y.months[0].carry, 600);
    // Folgejahr leitet Anfangswerte ab
    final c2 = cfg(years: {2026: c.years[2026]!, 2027: const YearConfig(jahr: 4800, zusAkt: 480, grenze1: 4800)});
    final y27 = WorkCalc(c2, entries).year(2027);
    expect(y27.values.startMin, y.kontoEnd);
    expect(y27.values.restVJ, y.urlaubIst.last.standRest + y.urlaubIst.last.standJahr);
    expect(y27.values.zusVJ, y.urlaubIst.last.standZusVJ + y.urlaubIst.last.standZus);
  });

  test('Urlaub verfällt zum Stichtag über der Grenze', () {
    final c = cfg(years: {
      2026: const YearConfig(restVJ: 2400, jahr: 4800, grenze1: 4800, stichMonat: 10),
    });
    final y = WorkCalc(c, {}).year(2026);
    expect(y.urlaubIst[9].verfallRest, 2400);
    expect(y.urlaubIst[8].standRest, 2400);
    expect(y.urlaubIst[9].standRest, 0);
  });

  test('Zusatzurlaub aus Nachtstunden', () {
    final c = cfg(years: {2026: const YearConfig(zusAuto: true)});
    final y = WorkCalc(c, {}).year(2026);
    // Zyklus mit 2 Nachtdiensten je 10 Tage: ca. 16 Nachtstunden je 10 Tage -> reicht nicht (40 h je 35 Tage = 11,4 h je 10 Tage)
    expect(y.zusAutoMonthNight.length, 12);
    expect(y.zusAutoValue, greaterThan(0));
    expect(y.values.zusAkt, y.zusAutoValue);
  });

  test('Übernahme Arbeit (erfundene Daten): Einstellungen, Dienste, Kalender, Konten', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    final bytes = arbeitSportFixture();
    final r = await WorkImporter.run(repo, bytes);
    expect(r.year, 2026);
    expect(r.days, 10);
    expect(r.transfers, 1);
    expect(r.free, 2); // Betriebsausflug und Sommerferien; Neujahr ist ohnehin Feiertag
    expect(r.dienste, 2); // Bereitschaft und Sonderdienst
    expect(r.problems.single, contains('Sonderdienst'));
    final again = await WorkImporter.run(repo, bytes);
    expect(again.days, 0);
    expect(again.transfers + again.free + again.dienste, 0);

    final c = buildWorkConfig(await (db.select(db.entries)).get());
    expect(c.tagessoll, 480);
    expect((c.refYear, c.refDay), (2026, 5));
    expect([for (final z in c.zyklus) z.label], [for (final z in defaultZyklus) z.label]);
    expect(c.dienst('Bereitschaft')!.minutes, 240);
    expect(c.dienst('Sonderdienst')!.minutes, 0);
    expect(c.dienst('Urlaub')!.kind, 'plan');
    final yc = c.years[2026]!;
    expect((yc.startMin, yc.restVJ, yc.zusVJ, yc.jahr, yc.zusAkt), (600, 480, 240, 4800, 480));
    expect((yc.stichMonat, yc.grenze1, yc.grenze2), (10, 4800, 480));

    final entries = dayEntriesOf(await db.select(db.workDays).get());
    expect(entries.keys, hasLength(10));
    expect(entries['2026-01-12']!.hours, 770);
    expect(entries['2026-01-20']!.planned, 'Urlaub');
    expect(entries['2026-01-21']!.note, 'nur eine Bemerkung');
    final y = WorkCalc(c, entries).year(2026);
    // wie „Urlaubskonto: Abbuchungsreihenfolge“: 3 Urlaubstage im Januar
    expect(y.months[0].urlaub, 1380);
    expect(y.urlaubIst[0].fRest, 480);
    expect(y.urlaubIst[0].fZusVJ, 240);
    expect(y.urlaubIst[0].fJahr, 660);
    expect(y.months[0].carry, 600);
    expect(calcDay(c, DateTime(2026, 1, 12), entries['2026-01-12']).ist, 770);
    expect(calcDay(c, DateTime(2026, 1, 20), entries['2026-01-20']).plannedBucket, 'Urlaub');
    // Zuführung ins Langzeitkonto im März
    expect(y.months[2].zuf, 600);
    expect(y.accounts['Langzeitkonto']!.standIst, 600);
    // eigener freier Tag ist Soll-frei, Ferien tragen ihren Namen
    expect(calcDay(c, DateTime(2026, 6, 12), null).soll, 0);
    expect(c.ferienName(DateTime(2026, 7, 15)), 'Sommerferien');
    // Monatssummen passen zu den Tagen
    for (var m = 0; m < 12; m++) {
      expect(y.months[m].konto, y.months[m].carry + y.months[m].ist - y.months[m].soll - y.months[m].zuf,
          reason: 'Konto Monat ${m + 1}');
    }
    expect(y.sollTotal, y.months.fold<int>(0, (a, m) => a + m.soll));
    expect(y.istTotal, y.months.fold<int>(0, (a, m) => a + m.ist));
    await db.close();
  });

  test('Übernahme ohne Blatt „Dienste“ behält Rhythmus-Anker und Tarifregeln', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await repo.seedWork();
    await repo.putEntry('wk-einst', einstType, 'Einstellungen', {'tagessoll': 480, 'refYear': 2028, 'refDay': 5, 'kontoCap': 7200});
    final x = XlsxFixture()
      ..set('Einstellungen', 5, 3, 2026)
      ..set('Einstellungen', 6, 3, const XTime(7, 30))
      ..set('Kalender', 6, 2, DateTime(2026, 2, 2))
      ..set('Kalender', 6, 7, 'Urlaub');
    final r = await WorkImporter.run(repo, x.bytes());
    expect(r.days, 1);
    final c = buildWorkConfig(await (db.select(db.entries)).get());
    expect(c.tagessoll, 450);
    expect((c.refYear, c.refDay), (2028, 5));
    expect(c.rules.kontoCap, 7200);
    await db.close();
  });

  // Optional: eigene Mappe prüfen (HAUSHALT_XLSX=/pfad/mappe.xlsx). Nur allgemeine Eigenschaften.
  final path = Platform.environment['HAUSHALT_XLSX'];
  test('Eigene Mappe (optional): Arbeit-Übernahme wiederholbar', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    final r = await WorkImporter.run(repo, File(path!).readAsBytesSync());
    expect(r.year, isNotNull);
    final again = await WorkImporter.run(repo, File(path).readAsBytesSync());
    expect(again.days, 0);
    final calc = WorkCalc(buildWorkConfig(await (db.select(db.entries)).get()), dayEntriesOf(await db.select(db.workDays).get()));
    final y = calc.year(r.year!);
    expect(y.months, hasLength(12));
    await db.close();
  }, skip: path == null ? 'HAUSHALT_XLSX nicht gesetzt' : false);

  group('Neuer Rhythmus ab Stichtag', () {
    List<ZyklusTag> tage(int n) => [
          for (var i = 1; i <= n; i++) ZyklusTag(i, 'Tag $i', i == 3 ? 'Spätdienst' : 'Frühdienst', i == 3 ? 620 : 440),
        ];
    WorkConfig withRhythm(int n, {int start = 1, DateTime? from}) => WorkConfig(
        dienste: defaultDienste,
        zyklus: defaultZyklus,
        rhythms: [RhythmChange(id: 'r1', from: from ?? DateTime(2027, 3, 1), startDay: start, tage: tage(n))]);

    test('Schalttag-Ausgleich reproduziert den alten 10-Tage-Rhythmus; ohne läuft er mit echten Tagen', () {
      final old = cfg();
      final from = DateTime(2027, 1, 1);
      final adj = WorkConfig(dienste: defaultDienste, zyklus: defaultZyklus, rhythms: [
        RhythmChange(id: 'r', from: from, startDay: old.cycleDay(from), tage: defaultZyklus, leapAdjust: true)
      ]);
      for (var d = from; d.isBefore(DateTime(2033, 1, 1)); d = DateTime(d.year, d.month, d.day + 1)) {
        expect(adj.cycleInfo(d).day, old.cycleDay(d), reason: '$d');
      }
      final plain = WorkConfig(dienste: defaultDienste, zyklus: defaultZyklus, rhythms: [
        RhythmChange(id: 'r', from: from, startDay: 1, tage: defaultZyklus)
      ]);
      // 29.02.2028 zählt als normaler Tag: 1.3. ist der Tag danach
      final feb29 = plain.cycleInfo(DateTime(2028, 2, 29)).day;
      expect(plain.cycleInfo(DateTime(2028, 3, 1)).day, feb29 % 10 + 1);
      final f29 = adj.cycleInfo(DateTime(2029, 2, 28)).day;
      expect(adj.cycleInfo(DateTime(2029, 3, 1)).day, (f29 + 1) % 10 + 1); // 29.02. übersprungen
    });

    test('Vor dem Stichtag gilt der alte Rhythmus unverändert', () {
      final old = cfg(), c = withRhythm(21);
      for (var d = DateTime(2026, 1, 1); d.isBefore(DateTime(2027, 3, 1)); d = d.add(const Duration(days: 1))) {
        expect(c.plan(d).label, old.plan(d).label, reason: '$d');
        expect(c.cycleInfo(d).length, 10);
      }
    });

    test('Ab dem Stichtag zählt der neue Rhythmus, Länge 21 und kurz (5 Tage)', () {
      final c = withRhythm(21);
      expect(c.cycleInfo(DateTime(2027, 3, 1)).day, 1);
      expect(c.cycleInfo(DateTime(2027, 3, 3)).tag.dienst, 'Spätdienst');
      expect(c.cycleInfo(DateTime(2027, 3, 21)).day, 21);
      expect(c.cycleInfo(DateTime(2027, 3, 22)).day, 1);
      expect(c.cycleInfo(DateTime(2027, 3, 22)).length, 21);
      final k = withRhythm(5);
      expect(k.cycleInfo(DateTime(2027, 3, 5)).day, 5);
      expect(k.cycleInfo(DateTime(2027, 3, 6)).day, 1);
      expect(k.cycleInfo(DateTime(2028, 2, 29)).day, ((DateTime.utc(2028, 2, 29).difference(DateTime.utc(2027, 3, 1)).inDays) % 5) + 1);
    });

    test('Starttag am Stichtag und mehrere Wechsel nacheinander', () {
      final c = withRhythm(21, start: 10);
      expect(c.cycleInfo(DateTime(2027, 3, 1)).day, 10);
      expect(c.cycleInfo(DateTime(2027, 3, 12)).day, 21);
      expect(c.cycleInfo(DateTime(2027, 3, 13)).day, 1);
      final two = WorkConfig(dienste: defaultDienste, zyklus: defaultZyklus, rhythms: [
        RhythmChange(id: 'a', from: DateTime(2027, 3, 1), startDay: 1, tage: tage(21)),
        RhythmChange(id: 'b', from: DateTime(2027, 6, 1), startDay: 2, tage: tage(5)),
      ]);
      expect(two.cycleInfo(DateTime(2027, 5, 31)).length, 21);
      expect(two.cycleInfo(DateTime(2027, 6, 1)).length, 5);
      expect(two.cycleInfo(DateTime(2027, 6, 1)).day, 2);
    });

    test('Tagesrechnung nutzt den neuen Rhythmus', () {
      final c = withRhythm(21);
      final d = calcDay(c, DateTime(2027, 3, 3), null);
      expect(d.dienst, 'Spätdienst');
      expect(d.ist, 620);
    });

    test('Speichern und Laden aus der Datenbank, Löschen stellt den alten Rhythmus her', () async {
      final db = AppDatabase.memory();
      final repo = await Repo.open(db);
      await repo.putEntry('wk-rhy-1', rhythmusType, 'ab 2027-03-01', {
        'from': '2027-03-01',
        'start': 1,
        'tage': [
          for (var i = 1; i <= 21; i++) {'label': 'Tag $i', 'dienst': i == 2 ? 'Nachtdienst' : 'Frei', 'min': i == 2 ? 500 : 0},
        ],
      });
      var entries = await repo.watchWorkEntries().first;
      var c = buildWorkConfig(entries);
      expect(c.rhythms.single.length, 21);
      expect(c.plan(DateTime(2027, 3, 2)).dienst, 'Nachtdienst');
      await repo.softDelete(db.entries, 'wk-rhy-1');
      entries = await repo.watchWorkEntries().first;
      c = buildWorkConfig(entries);
      expect(c.rhythms, isEmpty);
      expect(c.plan(DateTime(2027, 3, 2)).label, cfg().plan(DateTime(2027, 3, 2)).label);
      await db.close();
    });
  });
}
