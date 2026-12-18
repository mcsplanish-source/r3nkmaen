// 2.56.0: Sortierung der Sportlisten Laufen, Kraft, Anderer Sport, auch nach Filter. Alle Daten sind erfunden.
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/logic/sport_filter.dart';
import 'package:eigene_app/logic/sport_sortierung.dart';
import 'package:flutter_test/flutter_test.dart';

SportRun lauf(String id, String date, {double? km, int? sec, int? hr, int? hrMax, int? eff, String kind = 'Dauerlauf'}) => SportRun(
    id: id, updatedAt: 0, updatedBy: 'x', deleted: false, createdAt: 0, date: date, kind: kind, km: km, seconds: sec,
    pulseAvg: hr, pulseMax: hrMax, effort: eff, state: 'erledigt');

SportOtherData anders(String id, String date, String sport, {double? km, int? sec, int? hr, double? cost}) => SportOtherData(
    id: id, updatedAt: 0, updatedBy: 'x', deleted: false, createdAt: 0, date: date, sport: sport, km: km, seconds: sec,
    pulseAvg: hr, cost: cost, state: 'erledigt');

SportSet satz(String id, String date, String ex, double? kg, int? reps, {int? sec, int? hr, int ord = 1}) => SportSet(
    id: id, updatedAt: 0, updatedBy: 'x', deleted: false, createdAt: 0, date: date, exercise: ex, kg: kg, reps: reps, ord: ord,
    setNo: 1, seconds: sec, pulseAvg: hr, state: 'erledigt');

void main() {
  final laeufe = [
    lauf('a', '2026-03-01', km: 10, sec: 3000, hr: 150, hrMax: 170, eff: 6), // 5:00
    lauf('b', '2026-04-01', km: 5, sec: 1800, hr: 140, hrMax: 160), // 6:00
    lauf('c', '2026-05-01', km: 21.1, sec: 6330, hr: 160, hrMax: 180, eff: 8, kind: 'Langlauf'), // 5:00
    lauf('d', '2026-06-01', km: 8), // ohne Zeit und Puls
  ];
  List<String> ids(List<SportRun> l) => [for (final r in l) r.id];

  test('Laufen: Zeit, Pace, Puls, Strecke, Datum; fehlende Werte hinten', () {
    expect(ids(sortiereLaeufe(laeufe, LaufSortierung.datumNeu)), ['d', 'c', 'b', 'a']);
    expect(ids(sortiereLaeufe(laeufe, LaufSortierung.datumAlt)), ['a', 'b', 'c', 'd']);
    expect(ids(sortiereLaeufe(laeufe, LaufSortierung.zeitSchnell)), ['b', 'a', 'c', 'd']);
    expect(ids(sortiereLaeufe(laeufe, LaufSortierung.zeitLangsam)), ['c', 'a', 'b', 'd']);
    // Gleiche Pace (a, c): neueres Datum zuerst
    expect(ids(sortiereLaeufe(laeufe, LaufSortierung.paceSchnell)), ['c', 'a', 'b', 'd']);
    expect(ids(sortiereLaeufe(laeufe, LaufSortierung.paceLangsam)), ['b', 'c', 'a', 'd']);
    expect(ids(sortiereLaeufe(laeufe, LaufSortierung.hfNiedrig)), ['b', 'a', 'c', 'd']);
    expect(ids(sortiereLaeufe(laeufe, LaufSortierung.hfHoch)), ['c', 'a', 'b', 'd']);
    expect(ids(sortiereLaeufe(laeufe, LaufSortierung.hfMaxHoch)), ['c', 'a', 'b', 'd']);
    expect(ids(sortiereLaeufe(laeufe, LaufSortierung.streckeLang)), ['c', 'a', 'd', 'b']);
    expect(ids(sortiereLaeufe(laeufe, LaufSortierung.streckeKurz)), ['b', 'd', 'a', 'c']);
    expect(ids(sortiereLaeufe(laeufe, LaufSortierung.anstrengungHoch)), ['c', 'a', 'd', 'b']);
  });

  test('Laufen: Sortierung nach Filter (Einheit, km)', () {
    const f = SportFilter(kind: 'Dauerlauf', kmFrom: 5, kmTo: 10);
    expect(ids(sortiereLaeufe(laeufe.where(f.run), LaufSortierung.paceSchnell)), ['a', 'b', 'd']);
    expect(ids(sortiereLaeufe(laeufe.where(f.run), LaufSortierung.hfNiedrig)), ['b', 'a', 'd']);
  });

  test('Unbekannter oder fehlender Schlüssel: Datum, neueste zuerst', () {
    expect(LaufSortierung.vonKey(null), LaufSortierung.datumNeu);
    expect(KraftSortierung.vonKey('quatsch'), KraftSortierung.datumNeu);
    expect(AndereSortierung.vonKey('tempo-schnell'), AndereSortierung.tempoSchnell);
    for (final l in [LaufSortierung.values, KraftSortierung.values, AndereSortierung.values]) {
      final keys = [for (final s in l) (s as SportSortierungWahl).key];
      expect(keys.toSet().length, keys.length);
    }
  });

  test('Anderer Sport: Sportart, Tempo, Dauer, Kosten', () {
    final e = [
      anders('r', '2026-05-01', 'Radfahren', km: 40, sec: 5400, hr: 130), // 26,7 km/h
      anders('s', '2026-05-02', 'Schwimmen', km: 2, sec: 3000, cost: 5),
      anders('w', '2026-05-03', 'wandern', km: 12, sec: 10800, hr: 110),
    ];
    List<String> i(List<SportOtherData> l) => [for (final r in l) r.id];
    expect(i(sortiereAndere(e, AndereSortierung.sportart)), ['r', 's', 'w']);
    expect(i(sortiereAndere(e, AndereSortierung.tempoSchnell)), ['r', 'w', 's']);
    expect(i(sortiereAndere(e, AndereSortierung.dauerLang)), ['w', 'r', 's']);
    expect(i(sortiereAndere(e, AndereSortierung.hfNiedrig)), ['w', 'r', 's']);
    expect(i(sortiereAndere(e, AndereSortierung.kostenHoch)), ['s', 'w', 'r']);
    const f = SportFilter(month: 5, year: 2026);
    expect(i(sortiereAndere(e.where(f.other), AndereSortierung.datumAlt)), ['r', 's', 'w']);
  });

  test('Kraft: Gewicht und Volumen zählen bei gesetzter Übung nur diese Übung', () {
    final sets = [
      satz('1', '2026-01-10', 'Kniebeuge', 100, 5, sec: 3600, hr: 120),
      satz('2', '2026-01-10', 'Bankdrücken', 60, 10, ord: 2),
      satz('3', '2026-01-20', 'Kniebeuge', 80, 12, sec: 2700),
      satz('4', '2026-01-20', 'Kreuzheben', 140, 3, ord: 2),
      satz('5', '2026-01-30', 'Bankdrücken', 70, 8),
    ];
    List<String> tage(KraftSortierung s, [SportFilter f = const SportFilter()]) =>
        [for (final t in sortiereKrafttage(strengthDays(sets, f), s)) t.date.substring(8)];
    expect(tage(KraftSortierung.datumNeu), ['30', '20', '10']);
    expect(tage(KraftSortierung.gewichtHoch), ['20', '10', '30']);
    expect(tage(KraftSortierung.gewichtHoch, const SportFilter(exercise: 'knie')), ['10', '20']);
    expect(tage(KraftSortierung.wdhHoch, const SportFilter(exercise: 'knie')), ['20', '10']);
    // Volumen: 10. = 500+600, 20. = 960+420, 30. = 560
    expect(tage(KraftSortierung.volumenHoch), ['20', '10', '30']);
    expect(tage(KraftSortierung.volumenNiedrig, const SportFilter(exercise: 'bank')), ['30', '10']);
    expect(tage(KraftSortierung.dauerKurz), ['20', '10', '30']);
    expect(tage(KraftSortierung.hfHoch), ['10', '30', '20']);
    expect(tage(KraftSortierung.saetzeHoch), ['20', '10', '30']);
  });

  test('Gemerkte Sortierung liegt in den Einstellungen', () async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    final repo = await Repo.open(db);
    await repo.setSetting(laufSortierungKey, LaufSortierung.paceSchnell.key);
    expect(LaufSortierung.vonKey(await repo.setting(laufSortierungKey)), LaufSortierung.paceSchnell);
  });
}
