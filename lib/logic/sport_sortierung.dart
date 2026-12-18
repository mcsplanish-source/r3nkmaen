/// Reihenfolge der Sportlisten Laufen, Kraft und Anderer Sport (ab 2.56).
///
/// Sortiert wird immer die bereits gefilterte Liste, Filter und Sortierung lassen
/// sich also frei kombinieren. Einträge ohne den Wert, nach dem sortiert wird
/// (zum Beispiel ohne Puls), stehen am Ende. Bei Gleichstand und am Ende gilt:
/// neuestes Datum zuerst. Die Wahl wird je Bereich als Einstellung gemerkt.
library;

import '../data/db.dart';
import 'sport_filter.dart' show StrengthDay;

/// Einstellungsschlüssel der gemerkten Sortierungen.
const laufSortierungKey = 'sport.sortierung.laufen';
const kraftSortierungKey = 'sport.sortierung.kraft';
const andereSortierungKey = 'sport.sortierung.anderer';

/// Gemeinsame Angaben einer Sortierung für das Auswahlmenü.
abstract interface class SportSortierungWahl {
  String get key;
  String get label;
}

enum LaufSortierung implements SportSortierungWahl {
  datumNeu('datum-neu', 'Datum, neueste zuerst'),
  datumAlt('datum-alt', 'Datum, älteste zuerst'),
  zeitSchnell('zeit-schnell', 'Zeit, schnellste zuerst'),
  zeitLangsam('zeit-langsam', 'Zeit, langsamste zuerst'),
  paceSchnell('pace-schnell', 'Pace, schnellste zuerst'),
  paceLangsam('pace-langsam', 'Pace, langsamste zuerst'),
  hfNiedrig('hf-niedrig', 'Ø HF, niedrigste zuerst'),
  hfHoch('hf-hoch', 'Ø HF, höchste zuerst'),
  hfMaxNiedrig('hfmax-niedrig', 'HF max., niedrigste zuerst'),
  hfMaxHoch('hfmax-hoch', 'HF max., höchste zuerst'),
  streckeLang('strecke-lang', 'Strecke, längste zuerst'),
  streckeKurz('strecke-kurz', 'Strecke, kürzeste zuerst'),
  anstrengungHoch('anstrengung-hoch', 'Anstrengung, höchste zuerst'),
  anstrengungNiedrig('anstrengung-niedrig', 'Anstrengung, niedrigste zuerst');

  const LaufSortierung(this.key, this.label);
  @override
  final String key;
  @override
  final String label;

  static LaufSortierung vonKey(String? key) =>
      values.where((s) => s.key == key).firstOrNull ?? LaufSortierung.datumNeu;
}

enum AndereSortierung implements SportSortierungWahl {
  datumNeu('datum-neu', 'Datum, neueste zuerst'),
  datumAlt('datum-alt', 'Datum, älteste zuerst'),
  sportart('sportart', 'Sportart A–Z'),
  dauerLang('dauer-lang', 'Dauer, längste zuerst'),
  dauerKurz('dauer-kurz', 'Dauer, kürzeste zuerst'),
  streckeLang('strecke-lang', 'Strecke, längste zuerst'),
  streckeKurz('strecke-kurz', 'Strecke, kürzeste zuerst'),
  tempoSchnell('tempo-schnell', 'Tempo, schnellstes zuerst'),
  tempoLangsam('tempo-langsam', 'Tempo, langsamstes zuerst'),
  hfNiedrig('hf-niedrig', 'Ø HF, niedrigste zuerst'),
  hfHoch('hf-hoch', 'Ø HF, höchste zuerst'),
  hfMaxHoch('hfmax-hoch', 'HF max., höchste zuerst'),
  anstrengungHoch('anstrengung-hoch', 'Anstrengung, höchste zuerst'),
  kostenHoch('kosten-hoch', 'Kosten, höchste zuerst');

  const AndereSortierung(this.key, this.label);
  @override
  final String key;
  @override
  final String label;

  static AndereSortierung vonKey(String? key) =>
      values.where((s) => s.key == key).firstOrNull ?? AndereSortierung.datumNeu;
}

/// Kraft sortiert Trainingstage. Gewicht, Wiederholungen, Volumen und Sätze zählen
/// bei gesetzter Übung nur die Sätze dieser Übung, sonst alle Sätze des Tages.
enum KraftSortierung implements SportSortierungWahl {
  datumNeu('datum-neu', 'Datum, neueste zuerst'),
  datumAlt('datum-alt', 'Datum, älteste zuerst'),
  gewichtHoch('gewicht-hoch', 'Gewicht, schwerstes zuerst'),
  gewichtNiedrig('gewicht-niedrig', 'Gewicht, leichtestes zuerst'),
  wdhHoch('wdh-hoch', 'Wiederholungen, meiste zuerst'),
  wdhNiedrig('wdh-niedrig', 'Wiederholungen, wenigste zuerst'),
  volumenHoch('volumen-hoch', 'Volumen, höchstes zuerst'),
  volumenNiedrig('volumen-niedrig', 'Volumen, niedrigstes zuerst'),
  saetzeHoch('saetze-hoch', 'Sätze, meiste zuerst'),
  dauerLang('dauer-lang', 'Dauer, längste zuerst'),
  dauerKurz('dauer-kurz', 'Dauer, kürzeste zuerst'),
  hfNiedrig('hf-niedrig', 'Ø HF, niedrigste zuerst'),
  hfHoch('hf-hoch', 'Ø HF, höchste zuerst'),
  anstrengungHoch('anstrengung-hoch', 'Anstrengung, höchste zuerst');

  const KraftSortierung(this.key, this.label);
  @override
  final String key;
  @override
  final String label;

  static KraftSortierung vonKey(String? key) =>
      values.where((s) => s.key == key).firstOrNull ?? KraftSortierung.datumNeu;
}

/// Pace in Sekunden je km, nur mit Strecke und Zeit.
double? paceVon(double? km, int? seconds) =>
    (km ?? 0) > 0 && (seconds ?? 0) > 0 ? seconds! / km! : null;

/// Sortiert nach [wert]; fehlende Werte ans Ende, Gleichstand nach Datum (neueste zuerst),
/// danach nach [id], damit die Reihenfolge stabil bleibt.
List<T> _nachWert<T>(
  Iterable<T> eintraege,
  num? Function(T) wert, {
  required bool absteigend,
  required String Function(T) datum,
  required String Function(T) id,
}) {
  int vergleiche(T a, T b) {
    final x = wert(a), y = wert(b);
    var c = 0;
    if (x == null && y != null) {
      c = 1;
    } else if (x != null && y == null) {
      c = -1;
    } else if (x != null && y != null) {
      c = absteigend ? y.compareTo(x) : x.compareTo(y);
    }
    if (c != 0) return c;
    c = datum(b).compareTo(datum(a));
    return c != 0 ? c : id(a).compareTo(id(b));
  }

  return eintraege.toList()..sort(vergleiche);
}

List<T> _nachDatum<T>(Iterable<T> e, {required bool neu, required String Function(T) datum, required String Function(T) id}) =>
    e.toList()
      ..sort((a, b) {
        final c = neu ? datum(b).compareTo(datum(a)) : datum(a).compareTo(datum(b));
        return c != 0 ? c : id(a).compareTo(id(b));
      });

List<SportRun> sortiereLaeufe(Iterable<SportRun> laeufe, LaufSortierung nach) {
  String d(SportRun r) => r.date;
  String i(SportRun r) => r.id;
  List<SportRun> w(num? Function(SportRun) f, bool ab) => _nachWert(laeufe, f, absteigend: ab, datum: d, id: i);
  return switch (nach) {
    LaufSortierung.datumNeu => _nachDatum(laeufe, neu: true, datum: d, id: i),
    LaufSortierung.datumAlt => _nachDatum(laeufe, neu: false, datum: d, id: i),
    LaufSortierung.zeitSchnell => w((r) => r.seconds, false),
    LaufSortierung.zeitLangsam => w((r) => r.seconds, true),
    LaufSortierung.paceSchnell => w((r) => paceVon(r.km, r.seconds), false),
    LaufSortierung.paceLangsam => w((r) => paceVon(r.km, r.seconds), true),
    LaufSortierung.hfNiedrig => w((r) => r.pulseAvg, false),
    LaufSortierung.hfHoch => w((r) => r.pulseAvg, true),
    LaufSortierung.hfMaxNiedrig => w((r) => r.pulseMax, false),
    LaufSortierung.hfMaxHoch => w((r) => r.pulseMax, true),
    LaufSortierung.streckeLang => w((r) => r.km, true),
    LaufSortierung.streckeKurz => w((r) => r.km, false),
    LaufSortierung.anstrengungHoch => w((r) => r.effort, true),
    LaufSortierung.anstrengungNiedrig => w((r) => r.effort, false),
  };
}

List<SportOtherData> sortiereAndere(Iterable<SportOtherData> eintraege, AndereSortierung nach) {
  String d(SportOtherData r) => r.date;
  String i(SportOtherData r) => r.id;
  List<SportOtherData> w(num? Function(SportOtherData) f, bool ab) => _nachWert(eintraege, f, absteigend: ab, datum: d, id: i);
  return switch (nach) {
    AndereSortierung.datumNeu => _nachDatum(eintraege, neu: true, datum: d, id: i),
    AndereSortierung.datumAlt => _nachDatum(eintraege, neu: false, datum: d, id: i),
    AndereSortierung.sportart => eintraege.toList()
      ..sort((a, b) {
        final c = a.sport.trim().toLowerCase().compareTo(b.sport.trim().toLowerCase());
        if (c != 0) return c;
        final e = b.date.compareTo(a.date);
        return e != 0 ? e : a.id.compareTo(b.id);
      }),
    AndereSortierung.dauerLang => w((r) => r.seconds, true),
    AndereSortierung.dauerKurz => w((r) => r.seconds, false),
    AndereSortierung.streckeLang => w((r) => r.km, true),
    AndereSortierung.streckeKurz => w((r) => r.km, false),
    // Schnell = wenig Sekunden je km.
    AndereSortierung.tempoSchnell => w((r) => paceVon(r.km, r.seconds), false),
    AndereSortierung.tempoLangsam => w((r) => paceVon(r.km, r.seconds), true),
    AndereSortierung.hfNiedrig => w((r) => r.pulseAvg, false),
    AndereSortierung.hfHoch => w((r) => r.pulseAvg, true),
    AndereSortierung.hfMaxHoch => w((r) => r.pulseMax, true),
    AndereSortierung.anstrengungHoch => w((r) => r.effort, true),
    AndereSortierung.kostenHoch => w((r) => r.cost, true),
  };
}

/// Kennzahlen eines Trainingstags für Sortierung und Anzeige.
class KraftTagWerte {
  KraftTagWerte(StrengthDay t)
      : maxKg = _max(t.matching.map((s) => s.kg)),
        maxWdh = _max(t.matching.map((s) => s.reps))?.toInt(),
        volumen = t.matching.fold<double>(0, (a, s) => a + (s.kg ?? 0) * (s.reps ?? 0)),
        saetze = t.matching.length,
        sekunden = _erster(t.all.map((s) => s.seconds)),
        hf = _erster(t.all.map((s) => s.pulseAvg)),
        anstrengung = _erster(t.all.map((s) => s.effort));

  final double? maxKg;
  final int? maxWdh;
  final double volumen;
  final int saetze;
  final int? sekunden;
  final int? hf;
  final int? anstrengung;

  static double? _max(Iterable<num?> v) {
    double? m;
    for (final x in v) {
      if (x != null && (m == null || x > m)) m = x.toDouble();
    }
    return m;
  }

  static int? _erster(Iterable<int?> v) => v.whereType<int>().firstOrNull;
}

List<StrengthDay> sortiereKrafttage(Iterable<StrengthDay> tage, KraftSortierung nach) {
  final werte = {for (final t in tage) t.date: KraftTagWerte(t)};
  String d(StrengthDay t) => t.date;
  List<StrengthDay> w(num? Function(KraftTagWerte) f, bool ab) =>
      _nachWert(tage, (t) => f(werte[t.date]!), absteigend: ab, datum: d, id: d);
  // Volumen 0 (nur Sätze ohne Gewicht) zählt als fehlend und steht hinten.
  num? vol(KraftTagWerte k) => k.volumen > 0 ? k.volumen : null;
  return switch (nach) {
    KraftSortierung.datumNeu => _nachDatum(tage, neu: true, datum: d, id: d),
    KraftSortierung.datumAlt => _nachDatum(tage, neu: false, datum: d, id: d),
    KraftSortierung.gewichtHoch => w((k) => k.maxKg, true),
    KraftSortierung.gewichtNiedrig => w((k) => k.maxKg, false),
    KraftSortierung.wdhHoch => w((k) => k.maxWdh, true),
    KraftSortierung.wdhNiedrig => w((k) => k.maxWdh, false),
    KraftSortierung.volumenHoch => w(vol, true),
    KraftSortierung.volumenNiedrig => w(vol, false),
    KraftSortierung.saetzeHoch => w((k) => k.saetze, true),
    KraftSortierung.dauerLang => w((k) => k.sekunden, true),
    KraftSortierung.dauerKurz => w((k) => k.sekunden, false),
    KraftSortierung.hfNiedrig => w((k) => k.hf, false),
    KraftSortierung.hfHoch => w((k) => k.hf, true),
    KraftSortierung.anstrengungHoch => w((k) => k.anstrengung, true),
  };
}
