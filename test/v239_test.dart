import 'package:drift/drift.dart' show OrderingTerm, driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/import/sport_import.dart';
import 'package:eigene_app/logic/phone_sync.dart';
import 'package:eigene_app/logic/uebersicht.dart';
import 'package:eigene_app/platform/phone_bridge.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/xlsx_fixture.dart';

// Alle Daten in diesen Tests sind erfunden.

class _Bridge extends PhoneBridge {
  _Bridge();
  Map<String, Object?>? overview;
  @override
  bool get available => true;
  @override
  Future<void> sync({
    List<dynamic>? reminders,
    Map<String, List<String>>? widget,
    Map<String, Object?>? overview,
    Map<String, String>? format,
    bool privat = false,
  }) async {
    this.overview = overview;
  }
}

/// Alte Laufliste wie das Blatt „Laufen“: Kopf in Zeile 6, Werte ab Spalte B.
XlsxFixture _laufliste({int ab = 7}) {
  final x = XlsxFixture();
  x.set('Laufen', 3, 2, 'Laufen');
  x.row('Laufen', 6, [
    'Datum',
    'Strecke / Km',
    'Zeit hh/mm/ss',
    'Bemerkung',
    'Wetter',
    'Ø HF / bpm',
    'HF max',
    'Schuhe',
    'Uhr',
  ], fromCol: 2);
  var r = ab;
  void lauf(DateTime d, num km, Object zeit, String? bem, {Object? hf, Object? hfMax, String? uhr, String? wetter}) =>
      x.row('Laufen', r++, [d, km, zeit, bem, wetter, hf, hfMax, 'Testschuh 1 ', uhr], fromCol: 2);
  lauf(DateTime(2017, 3, 1), 5.4, const XTime(0, 30, 10), 'Intervall 10x 30/20/10', hf: 150, hfMax: 170, wetter: 'Regen');
  lauf(DateTime(2017, 3, 4), 6.1, const XTime(0, 36), 'Regenertaionslauf');
  lauf(DateTime(2017, 3, 8), 5.0, const XTime(0, 26), 'mittel/schnell');
  lauf(DateTime(2017, 3, 9), 5.0, const XTime(0, 26), 'Zügig');
  lauf(DateTime(2017, 3, 12), 8.0, const XTime(0, 52), 'langsam');
  lauf(DateTime(2017, 3, 14), 6.0, const XTime(0, 36), 'mittel/langsam');
  lauf(DateTime(2024, 9, 2), 7.0, const XTime(0, 50), 'Zone 2, Pulsmessung 1x ungenau', hf: 125, hfMax: 210, uhr: 'Suunto 7');
  lauf(DateTime(2024, 9, 5), 10.0, const XTime(1, 9), 'Zone 2, Km 6-9 Zone 3-4', hf: '-', hfMax: 'def.');
  lauf(DateTime(2024, 9, 8), 6.5, const XTime(0, 36), 'Progressiver Dauerlauf');
  lauf(DateTime(2024, 9, 11), 10.2, const XTime(0, 58, 30), null);
  // Zeit versehentlich über 24 Stunden (Excel zeigt „02.01.1900 00:58“): zählt als 58 Minuten.
  x.row('Laufen', r++, [
    DateTime(2025, 12, 14),
    7.7,
    2 + 58 / 1440,
    'Testlauf: 5 km',
    null,
    147,
    168,
    'Testschuh 1 ',
    'Suunti Race',
  ], fromCol: 2);
  // Zwei echte Läufe am selben Tag.
  lauf(DateTime(2025, 4, 14), 4.04, const XTime(0, 24, 16), null);
  lauf(DateTime(2025, 4, 14), 4.13, const XTime(0, 23, 53), null);
  return x;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('Lauftyp aus der Bemerkung', () {
    expect(laufArtAusBemerkung(null), 'Dauerlauf');
    expect(laufArtAusBemerkung(''), 'Dauerlauf');
    expect(laufArtAusBemerkung('Intervallauf, 6×400 m Zone 5, 90s Trabpause'), 'Intervalllauf');
    expect(laufArtAusBemerkung('Regenerationslauf, ab 5 Km Knieprobleme'), 'Regenerationslauf');
    expect(laufArtAusBemerkung('Testlauf: 5,02km / 26:14 Min'), 'Wettkampf Testlauf');
    expect(laufArtAusBemerkung('Zone 2 '), 'lockerer Dauerlauf');
    expect(laufArtAusBemerkung('Zone 1-2 Lauf'), 'lockerer Dauerlauf');
    expect(laufArtAusBemerkung('Zone 2 mit Unterbrechung'), 'lockerer Dauerlauf');
    expect(laufArtAusBemerkung('Zone 2-3 '), 'Dauerlauf');
    expect(laufArtAusBemerkung('Zone 2, letzte 2 km Zone 3'), 'Dauerlauf');
    expect(laufArtAusBemerkung('gemütlich'), 'lockerer Dauerlauf');
    expect(laufArtAusBemerkung('Langsam / HF-Bereich 130-150'), 'lockerer Dauerlauf');
    expect(laufArtAusBemerkung('mittel/langsam'), 'Dauerlauf');
    expect(laufArtAusBemerkung('Mittel / 3 Tempoläufe'), 'Tempolauf');
    expect(laufArtAusBemerkung('mittel/zügig'), 'Tempolauf');
    expect(laufArtAusBemerkung('schnell'), 'Tempolauf');
    expect(laufArtAusBemerkung('Progressiver Dauerlauf'), 'Dauerlauf');
    expect(laufArtAusBemerkung('ABGEBROCHEN WEGEN UNWETTER'), 'Dauerlauf');
  });

  test('Alte Laufliste: Felder, Lauftypen, Zeitfehler, kein Doppeltes', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    final bytes = _laufliste().bytes();
    final rep = await SportImporter.run(repo, bytes);
    expect(rep.runs, 13);
    expect(rep.runKinds, {
      'Intervalllauf': 1,
      'Regenerationslauf': 1,
      'Tempolauf': 2,
      'lockerer Dauerlauf': 2,
      'Dauerlauf': 6,
      'Wettkampf Testlauf': 1,
    });
    final runs = await (db.select(db.sportRuns)..orderBy([(t) => OrderingTerm.asc(t.date)])).get();
    expect(runs.length, 13);
    final erst = runs.first;
    expect(erst.date, '2017-03-01');
    expect(erst.km, 5.4);
    expect(erst.seconds, 30 * 60 + 10);
    expect(erst.kind, 'Intervalllauf');
    expect(erst.note, 'Intervall 10x 30/20/10');
    expect(erst.weather, 'Regen');
    expect(erst.pulseAvg, 150);
    expect(erst.pulseMax, 170);
    expect(erst.shoes, 'Testschuh 1');
    expect(erst.state, 'erledigt');
    expect(erst.id, startsWith('lauf-2017-03-01-'));
    expect(erst.origin, 'Laufliste / Laufen / Zeile 7');

    final zone = runs.firstWhere((r) => r.date == '2024-09-02');
    expect(zone.kind, 'lockerer Dauerlauf');
    expect(zone.pulseMax, 210);
    expect(zone.note, contains('Pulsmessung 1x ungenau'));
    final strich = runs.firstWhere((r) => r.date == '2024-09-05');
    expect(strich.pulseAvg, isNull);
    expect(strich.pulseMax, isNull);
    expect(runs.firstWhere((r) => r.date == '2024-09-11').kind, 'Dauerlauf');

    final test = runs.firstWhere((r) => r.date == '2025-12-14');
    expect(test.seconds, 58 * 60);
    expect(test.watch, 'Suunto Race');
    expect(test.kind, 'Wettkampf Testlauf');
    expect(runs.where((r) => r.date == '2025-04-14').length, 2);

    // Zweites Einlesen: nichts doppelt, auch wenn eine Zeile gestrichen wurde (Zeilennummern verschieben sich).
    final again = await SportImporter.run(repo, bytes);
    expect(again.runs, 0);
    expect(again.skipped, 13);
    final verschoben = await SportImporter.run(repo, _laufliste(ab: 9).bytes());
    expect(verschoben.runs, 0);
    final geaendert = _laufliste()..row('Laufen', 7, [DateTime(2017, 2, 27), 3.0, const XTime(0, 20), 'locker'], fromCol: 2);
    final dritte = await SportImporter.run(repo, geaendert.bytes());
    expect(dritte.runs, 1); // nur der geänderte erste Lauf ist neu
    await db.close();
  });

  test('Laufliste und Haushalt-Läufe stoßen nicht zusammen', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    final x = _laufliste();
    x.row('Lauftraining', 1, ['Nr', 'Datum', 'Einheit', 'km']);
    x.row('Lauftraining', 7, [1, DateTime(2026, 1, 3), 'Dauerlauf', 6.0]);
    final rep = await SportImporter.run(repo, x.bytes());
    expect(rep.runs, 14);
    expect((await db.select(db.sportRuns).get()).length, 14);
    await db.close();
  });

  test('Wochenzeile: Wochentag, Datum, „Frei“ fällt weg', () {
    expect(wochenZeile('2026-12-16', ['Frei']), isNull);
    expect(wochenZeile('2026-12-16', ['Frei', '18:00 Zahnarzt']), 'Mi 16.12.: 18:00 Zahnarzt');
    expect(wochenZeile('2026-12-17', ['Dienst: F', 'Aufgabe: Steuer']), 'Do 17.12.: Dienst: F · Aufgabe: Steuer');
  });

  test('Nutzlast: Morgen und 7 Tage, je Tag für das Handy, Woche ohne Morgen wenn beides an', () {
    final tage = <String, List<String>>{
      for (var i = 0; i < 9; i++) '2026-12-${(15 + i).toString().padLeft(2, '0')}': i == 3 ? ['Frei'] : ['Frei', 'T$i'],
    };
    Map<String, Object?> p(UebersichtTeile t) =>
        uebersichtPayload(teile: t, heute: tage['2026-12-15']!, finanzen: const [], hinweise: const [], tage: tage);
    final nurWoche = p(const UebersichtTeile(heute: false, woche: true, hinweise: false));
    final teile = nurWoche['teile'] as List;
    expect(teile.length, 1);
    final w = teile.single as Map;
    expect(w['titel'], 'Nächste 7 Tage');
    expect(w['tag'], 'woche');
    // 16. bis 22.12., der 18. ist nur „Frei“.
    expect(w['zeilen'], ['Mi 16.12.: T1', 'Do 17.12.: T2', 'Sa 19.12.: T4', 'So 20.12.: T5', 'Mo 21.12.: T6', 'Di 22.12.: T7']);
    expect(nurWoche['wocheAb'], 1);
    final proTag = nurWoche['tage'] as Map;
    expect(proTag.keys.length, 9);
    expect((proTag['2026-12-18'] as Map)['kurz'], isNull);
    expect((proTag['2026-12-23'] as Map)['kurz'], 'Mi 23.12.: T8');

    final beides = p(const UebersichtTeile(heute: true, morgen: true, woche: true, hinweise: false));
    final b = [for (final t in beides['teile'] as List) t as Map];
    expect(b.map((t) => t['titel']), ['Heute', 'Morgen', 'Nächste 7 Tage']);
    expect(b[1]['zeilen'], ['Frei', 'T1']);
    expect((b[2]['zeilen'] as List).first, 'Do 17.12.: T2');
    expect(beides['wocheAb'], 2);

    final ohne = p(const UebersichtTeile(heute: false, hinweise: false, finanzen: true));
    expect(ohne.containsKey('tage'), isFalse);
  });

  test('PhoneSync: Morgen und 7 Tage erst auf Wunsch, mit Dienst, Terminen und Aufgaben', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await repo.saveTask(title: 'Steuer', area: 'Haushalt', priority: 'normal', status: 'offen', dueOn: '2026-06-12');
    final bridge = _Bridge();
    final sync = PhoneSync(repo, bridge: bridge);
    await repo.setLocalValue(kUebersicht, '1');
    final jetzt = DateTime(2026, 6, 10, 9);
    await sync.run(now: jetzt);
    List<String> titel() => [for (final t in bridge.overview!['teile'] as List) (t as Map)['titel'] as String];
    expect(titel(), isNot(contains('Morgen')));
    expect(titel(), isNot(contains('Nächste 7 Tage')));

    await repo.setLocalValue(kUebersichtMorgen, '1');
    await repo.setLocalValue(kUebersichtWoche, '1');
    await sync.run(now: jetzt);
    expect(titel().take(3), ['Heute', 'Morgen', 'Nächste 7 Tage']);
    final tage = bridge.overview!['tage'] as Map;
    expect(tage.keys, contains('2026-06-18'));
    final woche = (bridge.overview!['teile'] as List)[2] as Map;
    expect((woche['zeilen'] as List).join('\n'), contains('Fr 12.06.: '));
    expect((woche['zeilen'] as List).join('\n'), contains('Aufgabe: Steuer'));

    await repo.setLocalValue(kUebersichtWoche, '0');
    await sync.run(now: jetzt);
    expect(titel(), contains('Morgen'));
    expect(titel(), isNot(contains('Nächste 7 Tage')));
    await db.close();
  });
}
