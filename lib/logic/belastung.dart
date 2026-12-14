import 'dart:math' as math;

import '../data/db.dart';
import 'leistung.dart';

/// Trainingsbelastung (Etappe 2.27): Belastungszahl je Einheit, Wochenbelastung,
/// Akut:Chronisch-Verhältnis, Fitness/Ermüdung/Form und Zonenverteilung. Reine Rechnung.

/// Eine Einheit für die Belastungsrechnung (aus Lauf oder anderem Sport).
class Einheit {
  const Einheit({required this.datum, required this.bereich, this.sekunden, this.puls, this.anstrengung, this.geplant = false});
  final String datum; // JJJJ-MM-TT
  final String bereich; // Laufen, Anderer Sport, Kraft
  final int? sekunden;
  final int? puls; // Durchschnittspuls
  final int? anstrengung; // 1 bis 10
  final bool geplant;
}

List<Einheit> einheitenAus({
  required Iterable<SportRun> laeufe,
  required Iterable<SportOtherData> andere,
  Iterable<SportSet> saetze = const [],
}) {
  final out = <Einheit>[
    for (final r in laeufe)
      if (!r.deleted && r.state != 'ausgefallen')
        Einheit(datum: r.date, bereich: 'Laufen', sekunden: r.seconds, puls: r.pulseAvg, anstrengung: r.effort, geplant: r.state == 'geplant'),
    for (final o in andere)
      if (!o.deleted && o.state != 'ausgefallen')
        Einheit(datum: o.date, bereich: 'Anderer Sport', sekunden: o.seconds, puls: o.pulseAvg, anstrengung: o.effort, geplant: o.state == 'geplant'),
  ];
  // Krafttraining: ein Trainingstag je Datum und Zustand; Dauer, Puls und Anstrengung stehen auf den Sätzen des Tages
  final tage = <String, List<SportSet>>{};
  for (final s in saetze) {
    if (s.deleted || s.state == 'ausgefallen') continue;
    tage.putIfAbsent('${s.date}|${s.state}', () => []).add(s);
  }
  for (final e in tage.entries) {
    final l = e.value;
    int? erster(int? Function(SportSet) f) {
      for (final s in l) {
        final v = f(s);
        if (v != null) return v;
      }
      return null;
    }

    out.add(Einheit(
        datum: l.first.date,
        bereich: 'Kraft',
        sekunden: erster((s) => s.seconds),
        puls: erster((s) => s.pulseAvg),
        anstrengung: erster((s) => s.effort),
        geplant: l.first.state == 'geplant'));
  }
  return out;
}

/// Faktor, der die Anstrengungsmethode (Minuten × Anstrengung) auf die Skala der Pulsmethode bringt. Eine Näherung.
const anstrengungsFaktor = 0.3;

/// TRIMP nach Banister: Dauer (min) × x × a · e^(b·x), x = Anteil der Herzfrequenzreserve (0 bis 1).
/// Männer a = 0,64, b = 1,92; Frauen a = 0,86, b = 1,67.
double trimp({required double minuten, required double puls, required double ruhe, required double maximal, String? geschlecht}) {
  if (maximal <= ruhe || minuten <= 0) return 0;
  final x = ((puls - ruhe) / (maximal - ruhe)).clamp(0.0, 1.0);
  final frau = geschlecht == 'w';
  final a = frau ? 0.86 : 0.64, b = frau ? 1.67 : 1.92;
  return minuten * x * a * math.exp(b * x);
}

/// Belastung einer Einheit: Pulsmethode, wenn Puls, Ruhepuls und Maximalpuls vorliegen, sonst Anstrengungsmethode,
/// sonst null (die Einheit zählt nur in der Anzahl). [stand] liefert die Pulswerte, die an dem Tag galten.
double? belastungEinheit(Einheit e, Leistungsstand stand, {String? geschlecht}) {
  final s = e.sekunden;
  if (s == null || s <= 0) return null;
  final min = s / 60;
  final ruhe = stand.ruhepuls?.wert, hfmax = stand.hfmax;
  if (e.puls != null && ruhe != null && hfmax != null && hfmax > ruhe) {
    return trimp(minuten: min, puls: e.puls!.toDouble(), ruhe: ruhe, maximal: hfmax, geschlecht: geschlecht);
  }
  if (e.anstrengung != null && e.anstrengung! > 0) return min * e.anstrengung! * anstrengungsFaktor;
  return null;
}

class Tageswerte {
  Tageswerte(this.datum);
  final String datum;
  double ist = 0;
  double plan = 0;
  int anzahl = 0;
  int ohneWert = 0; // erledigte Einheiten ohne berechenbare Belastung
}

class BelastungsStand {
  final tage = <String, Tageswerte>{};
  final wochen = <String, Map<String, double>>{}; // Montag → Bereich → Belastung
  final wochenPlan = <String, double>{};
  double akut = 0; // Summe der letzten 7 Tage
  double chronischWoche = 0; // Mittel der letzten 28 Tage je Woche
  double? get verhaeltnis => chronischWoche > 0 ? akut / chronischWoche : null;
  double fitness = 0, ermuedung = 0;
  double get form => fitness - ermuedung;
  int ohneWert = 0;
  final zonenMinuten = List<double>.filled(5, 0);
}

String _iso(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Montag der Woche von [d] (JJJJ-MM-TT).
String wochenStart(DateTime d) => _iso(DateTime(d.year, d.month, d.day - (d.weekday - 1)));

/// Ampel für das Akut:Chronisch-Verhältnis: 0 grau (unter 0,8), 1 grün (0,8–1,3), 2 gelb (bis 1,5), 3 rot.
int ampelAkutChronisch(double v) => v < 0.8 ? 4 : (v <= 1.3 ? 0 : (v <= 1.5 ? 1 : 3));

/// Belastung bis einschließlich [heute]. [standAm] liefert den Leistungsstand eines Tages (für Puls und Zonen).
BelastungsStand rechneBelastung({
  required Iterable<Einheit> einheiten,
  required DateTime heute,
  required Leistungsstand Function(String tag) standAm,
  String? geschlecht,
  int wochenZurueck = 12,
}) {
  final out = BelastungsStand();
  final tagHeute = _iso(heute);
  final stands = <String, Leistungsstand>{};
  for (final e in einheiten) {
    final st = stands.putIfAbsent(e.datum, () => standAm(e.datum));
    final b = belastungEinheit(e, st, geschlecht: geschlecht);
    final t = out.tage.putIfAbsent(e.datum, () => Tageswerte(e.datum));
    final d = DateTime.tryParse(e.datum);
    if (d == null) continue;
    if (e.geplant) {
      if (b != null) {
        t.plan += b;
        final w = wochenStart(d);
        out.wochenPlan[w] = (out.wochenPlan[w] ?? 0) + b;
      }
      continue;
    }
    t.anzahl++;
    if (b == null) {
      t.ohneWert++;
      out.ohneWert++;
      continue;
    }
    t.ist += b;
    final w = wochenStart(d);
    final m = out.wochen.putIfAbsent(w, () => {});
    m[e.bereich] = (m[e.bereich] ?? 0) + b;
    // Zonenverteilung nach Durchschnittspuls, nur wenn Zonen gelten
    final z = st.gueltigeZonen?.zonen;
    if (z != null && e.puls != null && e.sekunden != null) {
      for (var i = 4; i >= 0; i--) {
        final lo = z[i].lo;
        if ((lo == null || e.puls! >= lo) || i == 0) {
          out.zonenMinuten[i] += e.sekunden! / 60;
          break;
        }
      }
    }
  }
  double summe(int von, int bis) {
    var s = 0.0;
    for (var i = von; i <= bis; i++) {
      final k = _iso(DateTime(heute.year, heute.month, heute.day - i)); // Kalendertage, nicht 24-Stunden-Schritte (Sommerzeit)
      s += out.tage[k]?.ist ?? 0;
    }
    return s;
  }

  out.akut = summe(0, 6);
  out.chronischWoche = summe(0, 27) / 4;
  // Fitness (42 Tage) und Ermüdung (7 Tage) als gleitende Mittel über alle Tage ab dem ersten Eintrag
  final alle = out.tage.keys.where((k) => k.compareTo(tagHeute) <= 0).toList()..sort();
  if (alle.isNotEmpty) {
    var d = DateTime.parse(alle.first);
    final ende = DateTime(heute.year, heute.month, heute.day);
    while (!d.isAfter(ende)) {
      final l = out.tage[_iso(d)]?.ist ?? 0;
      out.fitness += (l - out.fitness) / 42;
      out.ermuedung += (l - out.ermuedung) / 7;
      d = DateTime(d.year, d.month, d.day + 1);
    }
  }
  return out;
}
