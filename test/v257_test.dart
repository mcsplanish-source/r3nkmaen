// 2.57.0: Jahresrückblick, Rückblick als PDF, Bestleistungen im Sport. Alle Daten sind erfunden.
import 'dart:io';

import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/export/pdf_out.dart';
import 'package:eigene_app/export/rueckblick_doc.dart';
import 'package:eigene_app/features/finanzen/fin_widgets.dart' show fmtEur;
import 'package:eigene_app/logic/bestleistung.dart';
import 'package:eigene_app/logic/finance.dart';
import 'package:eigene_app/logic/rueckblick.dart';
import 'package:eigene_app/logic/sparziel.dart';
import 'package:flutter_test/flutter_test.dart';

import 'v252_test.dart' show buchung, ritt;

var _n = 0;
String _id() => 'x${_n++}';

SportRun lauf(String date, double? km, int? sec, {String state = 'erledigt', String? id}) => SportRun(
    id: id ?? _id(), updatedAt: 0, updatedBy: 'x', deleted: false, createdAt: 0, date: date, km: km, seconds: sec, state: state);

SportSet satz(String date, String ex, double? kg, int? reps, {String state = 'erledigt', String? id, String? variant}) => SportSet(
    id: id ?? _id(), updatedAt: 0, updatedBy: 'x', deleted: false, createdAt: 0, date: date, exercise: ex, kg: kg, reps: reps,
    variant: variant, state: state);

SportOtherData anders(String date, String sport, {double? km, int? sec, String? id}) => SportOtherData(
    id: id ?? _id(), updatedAt: 0, updatedBy: 'x', deleted: false, createdAt: 0, date: date, sport: sport, km: km, seconds: sec,
    state: 'erledigt');

SportMetric bestzeit(String date, String kind, double sec, String quelle) => SportMetric(
    id: _id(), updatedAt: 0, updatedBy: 'x', deleted: false, createdAt: 0, date: date, kind: kind, value: sec, source: quelle);

void main() {
  // ============================================================================ Jahresrückblick
  group('Jahr im Rückblick', () {
    test('Grenzen, Beschriftung, davor, danach, Wörter', () {
      final j = RbZeitraum.jahr(DateTime(2026, 12, 18));
      expect(j.vonIso, '2026-01-01');
      expect(j.bisIso, '2026-12-31');
      expect(j.label, 'Jahr 2026');
      expect(j.vorher.label, 'Jahr 2025');
      expect(j.danach.vonIso, '2027-01-01');
      expect(j.jahr && !j.monat && !j.woche, isTrue);
      expect((j.vorWort, j.diesWort, j.artWort), ('Vorjahr', 'Dieses Jahr', 'Jahr'));
      expect(RbZeitraum.von(RbArt.monat, DateTime(2026, 3, 9)).label, 'März 2026');
      expect(RbZeitraum.von(RbArt.woche, DateTime(2026, 3, 9)).vonIso, '2026-03-09');
      expect(RbZeitraum.jahr(DateTime(2026, 5, 1)), RbZeitraum.jahr(DateTime(2026, 11, 30)));
      expect(RbZeitraum.jahr(DateTime(2026, 1, 1)) == RbZeitraum.monat(DateTime(2026, 1, 1)), isFalse);
      // Woche und Monat unverändert
      expect(RbZeitraum.woche(DateTime(2026, 12, 17)).vorWort, 'Vorwoche');
      expect(RbZeitraum.monat(DateTime(2026, 12, 17)).vorWort, 'Vormonat');
    });

    test('Zahlen eines Jahres, nur bis heute; Satz und Kacheln mit Vorjahr', () {
      final today = DateTime(2026, 6, 30);
      final z = RbZeitraum.jahr(today);
      final bookings = [
        buchung('2026-01-15', 3000, kind: kindIncome, cat: 'Gehalt'),
        buchung('2026-03-02', 400, cat: 'Reiten'),
        buchung('2026-06-01', 100),
        buchung('2026-08-01', 999), // nach heute: zählt nicht
        buchung('2025-05-05', 50), // Vorjahr
      ];
      final runs = [lauf('2026-02-01', 10, 3000), lauf('2026-05-01', 5, 1500), lauf('2025-04-01', 8, 2400), lauf('2026-07-01', 10, 3000)];
      final sets = [satz('2026-02-03', 'Kniebeuge', 80, 5), satz('2026-02-03', 'Kniebeuge', 85, 5)];
      final rides = [ritt('2026-01-03', 'p1', 60), ritt('2026-04-03', 'p2', 30)];
      Rueckblick rb(RbZeitraum x) => rueckblick(x, today,
          bookings: bookings, runs: runs, sets: sets, others: const [], rides: rides, pferdeNamen: const {'p1': 'Fuchs', 'p2': 'Schimmel'});
      final r = rb(z), v = rb(z.vorher);
      expect(r.einnahmen, 3000);
      expect(r.ausgaben, 500);
      expect(r.laeufe, 2);
      expect(r.laufKm, 15);
      expect(r.krafttage, 1);
      expect(r.sporttage, hasLength(3));
      expect(r.ritte, 2);
      expect(r.laeuft, isTrue);
      expect(rueckblickSatz(r, (x) => '${x.round()} €', aktuell: true), 'Dieses Jahr bisher: 3 × Sport, 2 Ritte, Überschuss 2500 €.');
      expect(rueckblickSatz(rb(z.vorher), (x) => '${x.round()} €'), 'Jahr 2025: 1 × Sport, Überschuss -50 €.');
      final k = rbKachelDaten(r, v, fmtEur);
      expect([for (final x in k) x.key], ['rb-finanzen', 'rb-sport', 'rb-reiten', 'rb-arbeit']);
      expect(k[0].wert, '+2.500,00 €');
      expect(k[0].gutSchlecht, isTrue);
      expect(k[0].vergleich, 'Vorjahr: −50,00 €');
      expect(k[1].zeilen, contains('3 Sporttage'));
      expect(k[1].zeilen, contains('2 Läufe · 15,0 km'));
      expect(k[1].vergleich, 'Vorjahr: 1 Einheit');
      expect(k[2].zeilen, containsAll(['Fuchs: 1 ×', 'Schimmel: 1 ×']));
      expect(k[3].wert, '–');
      // Bei Woche und Monat keine Sporttage-Zeile (wie bisher)
      final m = rueckblick(RbZeitraum.monat(DateTime(2026, 2, 1)), today, bookings: const [], runs: runs, sets: sets, others: const [], rides: const []);
      expect(rbKachelDaten(m, m, fmtEur)[1].zeilen.any((z) => z.contains('Sporttag')), isFalse);
    });
  });

  // ============================================================================ Bestleistungen
  group('Bestleistungen', () {
    test('Laufen je Strecke: 3 %-Spanne, anteilig, eingetragene Bestzeiten, Plätze, Gleichstand', () {
      final runs = [
        lauf('2026-03-01', 10.2, 3060, id: 'a'), // 10 km anteilig 3000 s
        lauf('2026-04-01', 10.0, 2950, id: 'b'), // 10 km 2950 s (bester)
        lauf('2026-05-01', 10.4, 2900, id: 'c'), // 4 % zu lang: zählt nicht für 10 km
        lauf('2026-05-02', 9.9, 2500, id: 'd'), // zu kurz
        lauf('2026-06-01', 10.0, 2950, id: 'e'), // Gleichstand mit b, später: Platz 2
        lauf('2026-06-02', 10.0, 2800, state: 'geplant', id: 'f'), // geplant zählt nie
        lauf('2026-06-03', 5.0, 1400, id: 'g'),
      ];
      final b = bestleistungen(runs: runs, sets: const [], others: const [], metriken: [
        bestzeit('2025-09-01', 'bestzeit_5', 1350, 'Wettkampf'),
        bestzeit('2025-09-02', 'vo2max', 50, 'Labor'), // keine Bestzeit
      ]);
      final zehn = b.laufStrecken.firstWhere((r) => r.titel == '10 km');
      expect([for (final p in zehn.plaetze) p.rowId], ['b', 'e', 'a']);
      expect(zehn.beste.wert, '0:49:10');
      expect(zehn.beste.table, 'sport_runs');
      expect(zehn.plaetze[2].zahl, closeTo(3000, 1e-9));
      expect(zehn.plaetze[2].detail, contains('anteilig'));
      final fuenf = b.laufStrecken.firstWhere((r) => r.titel == '5 km');
      expect(fuenf.beste.wert, '0:22:30');
      expect(fuenf.beste.quelle, 'Wettkampf');
      expect(fuenf.beste.table, isNull);
      expect(fuenf.plaetze[1].rowId, 'g');
      expect([for (final r in b.laufStrecken) r.titel], ['5 km', '10 km'], reason: 'nur Strecken mit Wert, in fester Reihenfolge');
    });

    test('Laufen Rekorde: längster Lauf, Dauer, Tempo ab 3 km, Kilometer je Woche/Monat/Jahr', () {
      final runs = [
        lauf('2026-03-02', 12, 3600, id: 'a'), // Mo KW 10
        lauf('2026-03-04', 8, 2560, id: 'b'), // gleiche Woche: 20 km
        lauf('2026-03-20', 21.1, 7000, id: 'c'),
        lauf('2026-04-01', 2, 400, id: 'd'), // sehr schnell, aber unter 3 km
        lauf('2025-07-01', 30, 10800, id: 'e'),
      ];
      final b = bestleistungen(runs: runs, sets: const [], others: const []);
      Rekord r(String t) => b.laufRekorde.firstWhere((x) => x.titel.startsWith(t));
      expect(r('Längster Lauf').beste.rowId, 'e');
      expect(r('Längster Lauf').beste.wert, '30 km');
      expect(r('Längste Laufzeit').beste.wert, '3:00:00');
      expect(r('Schnellstes Tempo').beste.rowId, 'a'); // 5:00 /km; d (3:20) ist zu kurz
      expect(r('Schnellstes Tempo').beste.wert, '5:00 min/km');
      expect(r('Meiste Kilometer in einer Woche').beste.wert, '30 km'); // 2025 KW 27 (30 km) vor 2026 KW 10 (20 km)
      expect(r('Meiste Kilometer in einer Woche').plaetze[1].wert, '21,1 km');
      expect(r('Meiste Kilometer in einer Woche').plaetze[2].detail, 'KW 10/2026 · 2 Läufe');
      expect(r('Meiste Kilometer in einer Woche').plaetze[2].datum, '2026-03-04');
      expect(r('Meiste Kilometer in einem Monat').beste.wert, '41,1 km');
      expect(r('Meiste Kilometer in einem Monat').beste.detail, 'März 2026 · 3 Läufe');
      expect(r('Meiste Kilometer in einem Jahr').beste.wert, '43,1 km');
      // Nur ein Jahr
      final j = bestleistungen(runs: runs, sets: const [], others: const [], von: '2025-01-01', bis: '2025-12-31');
      expect(j.laufRekorde.firstWhere((x) => x.titel == 'Längster Lauf').plaetze, hasLength(1));
    });

    test('Kraft je Übung: Gewicht, Wiederholungen, Epley, Tageslast; Groß-/Kleinschreibung', () {
      final sets = [
        satz('2026-01-05', 'Kniebeuge', 100, 5, id: 'a'),
        satz('2026-01-05', 'Kniebeuge', 100, 3, id: 'b'),
        satz('2026-02-05', 'kniebeuge ', 105, 1, id: 'c'),
        satz('2026-02-05', 'Kniebeuge', 60, 15, id: 'd', variant: 'Box'),
        satz('2026-03-01', 'Liegestütz', null, 30, id: 'e'),
        satz('2026-03-02', 'Kniebeuge', 120, 5, state: 'geplant'),
      ];
      final b = bestleistungen(runs: const [], sets: sets, others: const []);
      expect(b.kraft.keys, ['Kniebeuge', 'Liegestütz']);
      Rekord r(String t) => b.kraft['Kniebeuge']!.firstWhere((x) => x.titel.startsWith(t));
      expect(r('Schwerstes Gewicht').beste.rowId, 'c');
      expect(r('Schwerstes Gewicht').beste.wert, '105 kg');
      expect(r('Schwerstes Gewicht').plaetze.map((p) => p.rowId), ['c', 'a', 'b'], reason: 'gleiches Gewicht: mehr Wdh. zuerst');
      expect(r('Meiste Wiederholungen').beste.rowId, 'd');
      expect(r('Meiste Wiederholungen').beste.detail, 'mit 60 kg · Box');
      expect(r('Geschätztes Maximum').beste.rowId, 'a'); // 100 × (1 + 5/30) = 116,7 > 105
      expect(r('Geschätztes Maximum').beste.wert, '116,7 kg');
      expect(r('Geschätztes Maximum').plaetze.map((p) => p.rowId), isNot(contains('d')), reason: '15 Wdh. zu viele für die Schätzung');
      expect(r('Größte Last an einem Tag').beste.datum, '2026-02-05'); // 105 + 900 = 1005 > 800
      expect(r('Größte Last an einem Tag').beste.wert, '1005 kg');
      expect(r('Größte Last an einem Tag').beste.table, 'sport_sets');
      expect(b.kraft['Liegestütz']!.map((x) => x.titel), ['Meiste Wiederholungen in einem Satz']);
      expect(epley(100, 1), 100);
    });

    test('Anderer Sport je Sportart: Strecke, Dauer, Schnitt', () {
      final b = bestleistungen(runs: const [], sets: const [], others: [
        anders('2026-05-01', 'Radfahren', km: 60, sec: 7200, id: 'a'), // 30 km/h
        anders('2026-05-08', 'Radfahren', km: 40, sec: 4320, id: 'b'), // 33,3 km/h
        anders('2026-05-09', 'Schwimmen', sec: 2700, id: 'c'),
      ]);
      expect(b.anderer.keys, ['Radfahren', 'Schwimmen']);
      final rad = b.anderer['Radfahren']!;
      expect(rad.firstWhere((x) => x.titel == 'Längste Strecke').beste.rowId, 'a');
      expect(rad.firstWhere((x) => x.titel == 'Schnellster Schnitt').beste.wert, '33,3 km/h');
      expect(b.anderer['Schwimmen']!.map((x) => x.titel), ['Längste Dauer']);
      expect(bestleistungen(runs: const [], sets: const [], others: const []).leer, isTrue);
    });

    test('Neue Bestleistungen im Zeitraum: nur Verbesserungen, erste Werte nicht', () {
      final runs = [lauf('2025-05-01', 10, 3100, id: 'alt'), lauf('2026-05-01', 10, 3000, id: 'neu')];
      final sets = [satz('2026-02-01', 'Bankdrücken', 60, 5)]; // erstmals 2026: kein „neuer Rekord“
      final n = neueBestleistungen(runs: runs, sets: sets, others: const [], von: '2026-01-01', bis: '2026-12-31');
      expect(n.map((x) => x.rekord.titel).toSet(), {'10 km', 'Schnellstes Tempo (ab 3 km)'});
      final zehn = n.firstWhere((x) => x.rekord.titel == '10 km');
      expect(zehn.rekord.beste.rowId, 'neu');
      expect(zehn.vorher.rowId, 'alt');
      expect(n.where((x) => x.rekord.bereich == 'kraft'), isEmpty);
      // Längste Laufzeit wurde nicht verbessert (3100 > 3000)
      expect(n.where((x) => x.rekord.titel == 'Längste Laufzeit'), isEmpty);
      // Vorjahr: nichts davor, also nichts Neues
      expect(neueBestleistungen(runs: runs, sets: sets, others: const [], von: '2025-01-01', bis: '2025-12-31'), isEmpty);
      expect(bestleistungZeile(zehn), ['Laufen', '10 km', '0:50:00', '1.5.2026', '0:51:40 (1.5.2025)']);
    });
  });

  // ============================================================================ PDF
  group('Rückblick als PDF', () {
    final regular = File('assets/fonts/Roboto-Regular.ttf').readAsBytesSync();
    final bold = File('assets/fonts/Roboto-Bold.ttf').readAsBytesSync();

    Rueckblick rb(RbZeitraum z, DateTime today) => rueckblick(z, today,
        bookings: [buchung('2026-03-02', 2000, kind: kindIncome, cat: 'Gehalt'), buchung('2026-03-05', 120, cat: 'Reiten')],
        runs: [lauf('2026-03-03', 10, 3000)],
        sets: const [],
        others: const [],
        rides: [for (var i = 1; i <= 5; i++) ritt('2026-03-0$i', 'p$i', 45)],
        pferdeNamen: {for (var i = 1; i <= 5; i++) 'p$i': 'Pferd $i'});

    test('Jahr: Titel, Datei, Überblick, Monate, Pferde, Bestleistungen, Sparziele; PDF entsteht', () async {
      final today = DateTime(2026, 12, 18);
      final z = RbZeitraum.jahr(today);
      final ziel = Sparziel(id: 's', name: 'Sattel', betrag: 1000, ziel: '2027-06-01', start: '2026-01-01');
      final st = sparStand(ziel, const [], const {}, today);
      final neu = neueBestleistungen(
          runs: [lauf('2025-01-01', 10, 3100), lauf('2026-03-03', 10, 3000)], sets: const [], others: const [], von: z.vonIso, bis: '2026-12-18');
      final doc = rueckblickDoc(
        r: rb(z, today),
        vorher: rb(z.vorher, today),
        euro: fmtEur,
        erstellt: today,
        monate: [for (var m = 1; m <= 12; m++) rb(RbZeitraum.monat(DateTime(2026, m, 1)), today)],
        neueBestleistungen: neu,
        sparziele: [(ziel, st)],
      );
      expect(doc.title, 'Jahresrückblick 2026');
      expect(doc.fileBase, 'Rueckblick-2026');
      expect(doc.subtitle, '01.01.2026 bis 31.12.2026 · gezählt bis 18.12.2026 · erstellt am 18.12.2026');
      expect([for (final b in doc.blocks) b.heading], [null, 'Überblick', 'Monate', 'Ritte je Pferd', 'Neue Bestleistungen', 'Sparziele']);
      expect(doc.blocks.first.lines.single, startsWith('Dieses Jahr bisher: 1 × Sport, 5 Ritte'));
      final ueberblick = doc.blocks[1].table!;
      expect(ueberblick.columns.last, 'Vorjahr');
      expect(ueberblick.rows[0].sublist(0, 2), ['Überschuss', '+1.880,00 €']);
      expect(ueberblick.fills![0][1], 0xFFDFF0D8);
      final monate = doc.blocks[2].table!;
      expect(monate.rows, hasLength(13));
      expect(monate.rows[2].sublist(0, 4), ['März', '2.000,00 €', '120,00 €', '+1.880,00 €']);
      expect(monate.rows.last.first, 'Jahr');
      expect(doc.blocks[3].table!.rows, hasLength(5));
      expect(doc.blocks[5].table!.rows.single.first, 'Sattel');
      final pdf = await buildPdf(doc, regular, bold);
      expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
      expect(pdf.length, greaterThan(3000));
    });

    test('Woche und Monat: Titel und Dateiname, keine Monatstabelle', () {
      final today = DateTime(2026, 12, 18);
      final w = RbZeitraum.woche(DateTime(2026, 3, 4));
      final dw = rueckblickDoc(r: rb(w, today), vorher: rb(w.vorher, today), euro: fmtEur, erstellt: today);
      expect(dw.title, 'Wochenrückblick KW 10 · 2.3.–8.3.2026');
      expect(dw.fileBase, 'Rueckblick-2026-KW10');
      expect(dw.subtitle, isNot(contains('gezählt bis')));
      expect(dw.blocks.map((b) => b.heading), isNot(contains('Monate')));
      expect(dw.blocks[1].table!.columns.last, 'Vorwoche');
      final m = RbZeitraum.monat(DateTime(2026, 3, 4));
      final dm = rueckblickDoc(r: rb(m, today), vorher: rb(m.vorher, today), euro: fmtEur, erstellt: today);
      expect(dm.title, 'Monatsrückblick März 2026');
      expect(dm.fileBase, 'Rueckblick-2026-03');
      expect(dm.blocks[1].table!.columns.last, 'Vormonat');
      final kw1 = RbZeitraum.woche(DateTime(2026, 1, 1));
      expect(rueckblickDoc(r: rb(kw1, today), vorher: rb(kw1.vorher, today), euro: fmtEur, erstellt: today).fileBase, 'Rueckblick-2026-KW01');
    });
  });
}
