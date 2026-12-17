// 2.53.0: Sportjahr (Kästchen je Tag, Serie, Pause). Alle Daten sind erfunden.
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/logic/sportjahr.dart';
import 'package:flutter_test/flutter_test.dart';

SportRun _run(String date, {int? sek, double? km}) => SportRun(
    id: 'r$date', updatedAt: 0, updatedBy: 'x', deleted: false, createdAt: 0, date: date, km: km, seconds: sek, state: 'erledigt');
Ride _ride(String date, {int? min}) =>
    Ride(id: 'h$date', updatedAt: 0, updatedBy: 'x', deleted: false, createdAt: 0, date: date, horseId: 'p', minutes: min);
SportOtherData _other(String date, {int? sek}) => SportOtherData(
    id: 'o$date', updatedAt: 0, updatedBy: 'x', deleted: false, createdAt: 0, date: date, sport: 'Radfahren', seconds: sek, state: 'erledigt');
SportSet _set(String date, int n, {int? sek}) => SportSet(
    id: 's$date$n', updatedAt: 0, updatedBy: 'x', deleted: false, createdAt: 0, date: date, exercise: 'Kniebeuge', seconds: sek, state: 'erledigt');

void main() {
  final runs = [_run('2025-01-01', sek: 1500, km: 5), _run('2025-01-02', sek: 3600), _run('2025-01-03', sek: 5400), _run('2024-12-31', sek: 600)];
  final rides = [_ride('2025-01-03', min: 45), _ride('2025-03-01', min: 60)];
  final others = [_other('2025-01-10')];
  final sets = [_set('2025-01-20', 1), _set('2025-01-20', 2)];
  SportJahr sj(SjArt a, {DateTime? heute}) =>
      berechneSportJahr(2025, a, runs: runs, sets: sets, others: others, rides: rides, heute: heute ?? DateTime(2026, 5, 1));

  test('Stufen nach Dauer', () {
    expect(sjStufe(false, 0), 0);
    expect(sjStufe(true, 0), 1);
    expect(sjStufe(true, 29), 1);
    expect(sjStufe(true, 30), 2);
    expect(sjStufe(true, 60), 3);
    expect(sjStufe(true, 90), 4);
  });

  test('Alles: Tage, Einheiten, Stufen, Vorjahr bleibt draußen', () {
    final j = sj(SjArt.alles);
    expect(j.tage, hasLength(365));
    expect(j.aktiveTage, 6); // 1.1., 2.1., 3.1., 10.1., 20.1., 1.3.
    expect(j.einheiten, 7); // am 3.1. Lauf und Reiten; Kraft zählt je Tag einmal
    expect(j.tag(DateTime(2025, 1, 1))!.stufe, 1); // 25 Min.
    expect(j.tag(DateTime(2025, 1, 2))!.stufe, 3);
    expect(j.tag(DateTime(2025, 1, 3))!.minuten, 135);
    expect(j.tag(DateTime(2025, 1, 3))!.stufe, 4);
    expect(j.tag(DateTime(2025, 1, 10))!.stufe, 1, reason: 'ohne Dauer');
    expect(j.tag(DateTime(2025, 1, 20))!.eintraege.single.text, 'Kraft, 2 Sätze');
    expect(j.tag(DateTime(2025, 1, 20))!.eintraege.single.table, 'sport_sets');
    expect(j.laengsteSerie!.tage, 3);
    expect(j.laengsteSerie!.von, DateTime(2025, 1, 1));
    expect(j.laengsteSerie!.bis, DateTime(2025, 1, 3));
    // Pause vom 2.3. bis 31.12.
    expect(j.laengstePause!.tage, 305);
    expect(j.laengstePause!.von, DateTime(2025, 3, 2));
    expect(j.laengstePause!.bis, DateTime(2025, 12, 31));
    expect(j.gezaehlteTage, 365);
  });

  test('Nur eine Art', () {
    expect(sj(SjArt.laufen).aktiveTage, 3);
    expect(sj(SjArt.reiten).aktiveTage, 2);
    expect(sj(SjArt.reiten).laengsteSerie!.tage, 1);
    expect(sj(SjArt.anderer).aktiveTage, 1);
    expect(sj(SjArt.kraft).aktiveTage, 1);
    expect(sj(SjArt.kraft).einheiten, 1);
  });

  test('Laufendes Jahr: Pause und Serie nur bis heute', () {
    final j = sj(SjArt.alles, heute: DateTime(2025, 3, 1, 18));
    expect(j.gezaehlteTage, 60);
    expect(j.laengstePause!.tage, 39); // 21.1. bis 28.2.
    expect(j.aktuelleSerie, 1);
    final vorher = sj(SjArt.alles, heute: DateTime(2024, 6, 1));
    expect(vorher.gezaehlteTage, 0);
    expect(vorher.laengstePause, isNull);
  });

  test('Schaltjahr und Sommerzeit: jeder Tag genau einmal', () {
    final j = berechneSportJahr(2024, SjArt.alles, runs: [_run('2024-03-31'), _run('2024-10-27'), _run('2024-12-31')], sets: const [], others: const [], rides: const []);
    expect(j.tage, hasLength(366));
    expect(j.tage.last.datum, DateTime(2024, 12, 31));
    expect(j.tag(DateTime(2024, 3, 31))!.aktiv, isTrue);
    expect(j.tag(DateTime(2024, 4, 1))!.aktiv, isFalse);
    expect(j.tag(DateTime(2024, 10, 27))!.aktiv, isTrue);
    expect(j.tag(DateTime(2024, 12, 31))!.aktiv, isTrue);
    for (var i = 0; i < j.tage.length; i++) {
      expect(j.tage[i].datum.hour, 0);
    }
  });

  test('Jahre zur Auswahl', () {
    expect(sportJahrJahre(SjArt.alles, runs: runs, sets: sets, others: others, rides: rides, heute: DateTime(2026, 1, 1)), [2024, 2025, 2026]);
    expect(sportJahrJahre(SjArt.reiten, runs: runs, sets: sets, others: others, rides: rides, heute: DateTime(2026, 1, 1)), [2025, 2026]);
  });

  test('Dauer als Text', () {
    expect(sjDauer(null), 'ohne Dauer');
    expect(sjDauer(45), '45 Min.');
    expect(sjDauer(60), '1 Std.');
    expect(sjDauer(135), '2 Std. 15 Min.');
  });
}
