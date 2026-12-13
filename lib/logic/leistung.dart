import 'dart:convert';
import 'dart:math' as math;

import '../data/db.dart';
import 'sport.dart' show durText;

/// Leistungswerte im Sport (Etappe 2.26): Pulszonen, Maximalpuls, VO2max, Bestzeiten.
/// Alles hier ist reine Rechnung ohne Oberfläche, damit sie sich mit Beispielen prüfen lässt.

// ------------------------------------------------------------------ Arten und Quellen

const kGewicht = 'gewicht';
const kRuhepuls = 'ruhepuls';
const kHfmax = 'hfmax';
const kLthr = 'lthr';
const kLt1 = 'lt1';
const kLt2 = 'lt2';
const kVo2max = 'vo2max';
const kZonen = 'zonen';

/// Strecken der Bestzeiten: Schlüssel = Art, Wert = Meter.
const bestzeitStrecken = <String, double>{
  'bestzeit_5': 5000,
  'bestzeit_10': 10000,
  'bestzeit_21': 21097.5,
  'bestzeit_42': 42195,
};

const bestzeitNamen = <String, String>{
  'bestzeit_5': '5 km',
  'bestzeit_10': '10 km',
  'bestzeit_21': 'Halbmarathon',
  'bestzeit_42': 'Marathon',
};

/// Anzeigename, Einheit und erlaubte Quellen je Art.
class ArtInfo {
  const ArtInfo(this.label, this.einheit, this.quellen);
  final String label;
  final String einheit;
  final List<String> quellen;
}

const arten = <String, ArtInfo>{
  kGewicht: ArtInfo('Gewicht', 'kg', ['Eigene']),
  kRuhepuls: ArtInfo('Ruhepuls', '/min', ['Eigene', 'Uhr', 'Labor']),
  kHfmax: ArtInfo('Maximalpuls (HFmax)', '/min', ['Labor', 'Test', 'Uhr', 'Eigene']),
  kLthr: ArtInfo('Schwellenpuls (LTHR)', '/min', ['Test', 'Labor', 'Uhr', 'Eigene']),
  kLt1: ArtInfo('Puls an der aeroben Schwelle (LT1)', '/min', ['Labor']),
  kLt2: ArtInfo('Puls an der anaeroben Schwelle (LT2)', '/min', ['Labor']),
  kVo2max: ArtInfo('VO2max', 'ml/kg/min', ['Labor', 'Uhr', 'Test', 'Eigene']),
  'bestzeit_5': ArtInfo('Bestzeit 5 km', 's', ['Wettkampf', 'Training']),
  'bestzeit_10': ArtInfo('Bestzeit 10 km', 's', ['Wettkampf', 'Training']),
  'bestzeit_21': ArtInfo('Bestzeit Halbmarathon', 's', ['Wettkampf', 'Training']),
  'bestzeit_42': ArtInfo('Bestzeit Marathon', 's', ['Wettkampf', 'Training']),
};

/// Rangfolge der Quellen, wenn mehrere Werte gelten könnten (kleiner = zuerst).
int quellRang(String q) => switch (q) {
      'Labor' => 0,
      'Test' => 1,
      'Uhr' => 2,
      'Eigene' => 3,
      _ => 4,
    };

const zonenNamen = ['Regeneration', 'Grundlage', 'Tempo', 'Schwelle', 'Maximal'];

// ------------------------------------------------------------------ Profil

class Profil {
  const Profil({this.geburt, this.geschlecht, this.groesse, this.trainingAuto = true});
  final String? geburt; // JJJJ-MM-TT
  final String? geschlecht; // 'm' oder 'w'
  final double? groesse; // cm
  /// Trainingsläufe automatisch als Trainings-Bestzeit auswerten (Ein- und Auslaufen verfälschen sie).
  final bool trainingAuto;

  static const keyGeburt = 'sport_geburt';
  static const keyGeschlecht = 'sport_geschlecht';
  static const keyGroesse = 'sport_groesse';
  static const keyZonenQuelle = 'sport_zonen_quelle';
  static const keyTrainingAuto = 'sport_bz_auto';

  factory Profil.fromSettings(Map<String, String> s) => Profil(
        geburt: (s[keyGeburt] ?? '').isEmpty ? null : s[keyGeburt],
        geschlecht: (s[keyGeschlecht] ?? '').isEmpty ? null : s[keyGeschlecht],
        groesse: double.tryParse((s[keyGroesse] ?? '').replaceAll(',', '.')),
        trainingAuto: s[keyTrainingAuto] != '0',
      );

  /// Alter in vollen Jahren am [tag] (JJJJ-MM-TT).
  int? alterAm(String tag) {
    final g = DateTime.tryParse(geburt ?? '');
    final t = DateTime.tryParse(tag);
    if (g == null || t == null) return null;
    var a = t.year - g.year;
    if (t.month < g.month || (t.month == g.month && t.day < g.day)) a--;
    return a < 0 ? null : a;
  }
}

// ------------------------------------------------------------------ Formeln

/// Maximalpuls nach Tanaka (2001): genauer als „220 minus Alter“.
double tanaka(int alter) => 208 - 0.7 * alter;

/// Eine Pulszone in Schlägen je Minute. Null = nach unten oder oben offen.
class Zone {
  const Zone(this.lo, this.hi);
  final int? lo;
  final int? hi;

  String get text {
    if (lo == null && hi == null) return '–';
    if (lo == null) return 'bis $hi';
    if (hi == null) return 'ab $lo';
    return '$lo–$hi';
  }
}

/// Fünf Zonen aus den Startwerten der Zonen 1 bis 5. Die Obergrenze einer Zone liegt einen Schlag
/// unter dem Start der nächsten, die der fünften ist [ende] (oder offen).
List<Zone> zonenAusStarts(List<double?> starts, {double? ende}) {
  assert(starts.length == 5);
  final out = <Zone>[];
  for (var i = 0; i < 5; i++) {
    final lo = starts[i]?.round();
    final int? hi = i < 4 ? (starts[i + 1] == null ? null : starts[i + 1]!.round() - 1) : ende?.round();
    out.add(Zone(lo, hi));
  }
  return out;
}

/// Karvonen (Herzfrequenzreserve): Ziel = Ruhe + p · (Max − Ruhe), Zonen ab 50, 60, 70, 80, 90 %.
List<Zone> karvonen(double hfmax, double ruhe) => zonenAusStarts(
      [for (final p in [0.5, 0.6, 0.7, 0.8, 0.9]) ruhe + p * (hfmax - ruhe)],
      ende: hfmax,
    );

/// Laufzonen nach Friel aus dem Laktatschwellenpuls (LTHR), auf fünf Zonen zusammengefasst:
/// Z1 unter 85 %, Z2 85–89, Z3 90–94, Z4 95–99, Z5 ab 100 % des LTHR (Z5a bis Z5c in einer).
List<Zone> lthrZonen(double lthr, {double? hfmax}) =>
    zonenAusStarts([null, 0.85 * lthr, 0.90 * lthr, 0.95 * lthr, lthr], ende: hfmax);

/// Aus Labor-Schwellen abgeleitet: Z1 bis 90 % LT1, Z2 bis LT1, Z3 bis zur Mitte von LT1 und LT2,
/// Z4 bis LT2, Z5 ab LT2. Das ist eine Festlegung der App, der Laborbefund hat Vorrang.
List<Zone> laborZonen(double lt1, double lt2, {double? hfmax}) =>
    zonenAusStarts([null, 0.9 * lt1, lt1, (lt1 + lt2) / 2, lt2], ende: hfmax);

/// Geschwindigkeit in m/min und Zeit in Minuten → VDOT (Daniels/Gilbert), ein Maß für die Laufleistung.
double vdot(double meter, double sekunden) {
  final t = sekunden / 60;
  final v = meter / t;
  final vo2 = -4.60 + 0.182258 * v + 0.000104 * v * v;
  final anteil = 0.8 + 0.1894393 * math.exp(-0.012778 * t) + 0.2989558 * math.exp(-0.1932605 * t);
  return vo2 / anteil;
}

/// VO2max grob aus dem Verhältnis von Maximal- zu Ruhepuls (Uth u. a.).
double vo2AusPuls(double hfmax, double ruhe) => 15.3 * hfmax / ruhe;

/// Zeit auf einer anderen Strecke nach Riegel: T2 = T1 · (D2 / D1)^1,06.
double riegel(double sekunden, double von, double nach) => sekunden * math.pow(nach / von, 1.06);

/// Body-Mass-Index.
double? bmi(double? kg, double? cm) => kg == null || cm == null || cm <= 0 ? null : kg / math.pow(cm / 100, 2);

// ------------------------------------------------------------------ Gültige Werte

class Gueltig {
  const Gueltig(this.wert, this.quelle, this.datum, this.id);
  final double wert;
  final String quelle;
  final String datum;
  final String id;
}

bool _zaehlt(SportMetric m, String kind, String tag) => !m.deleted && m.kind == kind && m.date.compareTo(tag) <= 0 && m.value != null;

int _juenger(SportMetric a, SportMetric b) {
  final c = a.date.compareTo(b.date);
  return c != 0 ? c : a.updatedAt.compareTo(b.updatedAt);
}

/// Der am [tag] gültige Wert einer Art. Mit [neuesteGewinnt] zählt nur das Datum (Gewicht, Ruhepuls),
/// sonst gilt die Rangfolge Labor vor Test vor Uhr vor Eigene und innerhalb einer Quelle der neueste Wert.
Gueltig? gueltig(Iterable<SportMetric> alle, String kind, String tag, {bool neuesteGewinnt = false, bool Function(SportMetric)? nur}) {
  SportMetric? best;
  for (final m in alle) {
    if (!_zaehlt(m, kind, tag)) continue;
    if (nur != null && !nur(m)) continue;
    if (best == null) {
      best = m;
      continue;
    }
    if (neuesteGewinnt) {
      if (_juenger(m, best) > 0) best = m;
    } else {
      final r = quellRang(m.source).compareTo(quellRang(best.source));
      if (r < 0 || (r == 0 && _juenger(m, best) > 0)) best = m;
    }
  }
  return best == null ? null : Gueltig(best.value!, best.source, best.date, best.id);
}

// ------------------------------------------------------------------ Zonensätze

/// Eine Spalte der Zonenkarte.
class Zonensatz {
  const Zonensatz(this.schluessel, this.titel, this.zonen, this.basis, {this.datum});
  final String schluessel; // berechnet, test, labor, frei
  final String titel;
  final List<Zone> zonen;
  final String basis; // „Karvonen mit HFmax 190 und Ruhepuls 50“
  final String? datum;
}

const zonenQuellen = ['berechnet', 'test', 'labor', 'frei'];
const zonenTitel = {'berechnet': 'Berechnet', 'test': 'Test', 'labor': 'Labor', 'frei': 'Frei'};

String zonenJson(List<Zone> z) => jsonEncode([
      for (final x in z) [x.lo, x.hi]
    ]);

List<Zone>? zonenAusJson(String? s) {
  if (s == null || s.isEmpty) return null;
  try {
    final l = jsonDecode(s) as List;
    if (l.length != 5) return null;
    return [
      for (final e in l)
        Zone((e as List)[0] == null ? null : (e[0] as num).round(), e[1] == null ? null : (e[1] as num).round())
    ];
  } catch (_) {
    return null;
  }
}

String _f(double v, [int d = 0]) => v.toStringAsFixed(d).replaceAll('.', ',');

SportMetric? _neuesteZonen(Iterable<SportMetric> alle, String quelle, String tag) {
  SportMetric? best;
  for (final m in alle) {
    if (m.deleted || m.kind != kZonen || m.source != quelle || m.date.compareTo(tag) > 0) continue;
    if (zonenAusJson(m.extra) == null) continue;
    if (best == null || _juenger(m, best) > 0) best = m;
  }
  return best;
}

// ------------------------------------------------------------------ Stand zu einem Tag

class Bestzeit {
  const Bestzeit(this.sekunden, this.datum, this.training);
  final double sekunden;
  final String datum;
  final bool training; // aus einem Trainingslauf, nicht aus einem eingetragenen Wettkampf
}

/// Schnellster Trainingslauf je Strecke: ab Streckenlänge bis 3 % darüber, Zeit anteilig auf die Strecke gerechnet.
Bestzeit? trainingsBestzeit(Iterable<SportRun> laeufe, double meter, String tag) {
  Bestzeit? best;
  final km = meter / 1000;
  for (final r in laeufe) {
    if (r.deleted || r.state != 'erledigt' || r.date.compareTo(tag) > 0) continue;
    final k = r.km, s = r.seconds;
    if (k == null || s == null || s <= 0) continue;
    if (k < km || k > km * 1.03) continue;
    final t = s * km / k;
    if (best == null || t < best.sekunden) best = Bestzeit(t, r.date, true);
  }
  return best;
}

/// Höchster gemessener Puls aus den Läufen der letzten 12 Monate vor dem [tag].
int? maxPulsAusLaeufen(Iterable<SportRun> laeufe, String tag) {
  final t = DateTime.tryParse(tag);
  if (t == null) return null;
  final von = DateTime(t.year - 1, t.month, t.day);
  final vs = '${von.year.toString().padLeft(4, '0')}-${von.month.toString().padLeft(2, '0')}-${von.day.toString().padLeft(2, '0')}';
  int? m;
  for (final r in laeufe) {
    if (r.deleted || r.state != 'erledigt' || r.date.compareTo(tag) > 0 || r.date.compareTo(vs) < 0) continue;
    final p = r.pulseMax;
    if (p != null && (m == null || p > m)) m = p;
  }
  return m;
}

class Kennzahl {
  const Kennzahl(this.label, this.text, {this.zahl, this.fmt});
  final String label;
  final String text;
  final double? zahl;
  final String Function(double)? fmt;

  /// Veränderung gegenüber [alt] als Text mit Vorzeichen, oder null, wenn nicht vergleichbar.
  String? diffZu(Kennzahl alt) {
    if (zahl == null || alt.zahl == null) return null;
    final d = zahl! - alt.zahl!;
    if (d.abs() < 0.0001) return '±0';
    final s = fmt != null ? fmt!(d.abs()) : _f(d.abs(), d.abs() < 10 && d != d.roundToDouble() ? 1 : 0);
    return '${d > 0 ? '+' : '−'}$s';
  }
}

class Leistungsstand {
  Leistungsstand._(this.tag);
  final String tag;
  int? alter;
  String? geschlecht;
  double? groesse;
  Gueltig? gewicht, ruhepuls, hfmaxGemessen, lthr, lt1, lt2, vo2Gemessen;
  double? hfmax;
  String hfmaxBasis = '';
  int? hfmaxVorschlag; // höchster Lauf-Puls der letzten 12 Monate, nur als Hinweis
  final zonen = <String, Zonensatz>{};
  String? zonenGewaehlt; // Schlüssel der gültigen Spalte
  bool zonenManuell = false;
  double? vo2Bestzeit, vo2Puls;
  String vo2BestzeitBasis = '';
  final bestzeiten = <String, Bestzeit>{}; // Wettkampf, sonst Training
  final bestzeitTraining = <String, Bestzeit>{};
  final bestzeitWettkampf = <String, Bestzeit>{};

  double? get bmiWert => bmi(gewicht?.wert, groesse);

  Zonensatz? get gueltigeZonen => zonenGewaehlt == null ? null : zonen[zonenGewaehlt];

  /// Gültiger VO2max: Messwert (Labor vor Test vor Uhr vor Eigene), sonst Schätzung aus der Bestzeit, sonst aus dem Puls.
  (double, String)? get vo2max {
    if (vo2Gemessen != null) return (vo2Gemessen!.wert, vo2Gemessen!.quelle);
    if (vo2Bestzeit != null) return (vo2Bestzeit!, 'geschätzt aus Bestzeit');
    if (vo2Puls != null) return (vo2Puls!, 'geschätzt aus Puls');
    return null;
  }

  /// Zahlen und Texte zum Vergleich zweier Stände.
  List<Kennzahl> kennzahlen() {
    String z(double? v, [int d = 0]) => v == null ? '–' : _f(v, d);
    Kennzahl k(String l, double? v, [int d = 0, String unit = '']) =>
        Kennzahl(l, v == null ? '–' : '${_f(v, d)}$unit', zahl: v, fmt: (x) => '${_f(x, d)}$unit');
    final out = <Kennzahl>[
      k('Alter', alter?.toDouble(), 0, ' Jahre'),
      k('Gewicht', gewicht?.wert, 1, ' kg'),
      k('Ruhepuls', ruhepuls?.wert, 0),
      Kennzahl('Maximalpuls', hfmax == null ? '–' : '${z(hfmax)} ($hfmaxBasis)', zahl: hfmax, fmt: (x) => _f(x)),
      k('Schwellenpuls (LTHR)', lthr?.wert, 0),
      k('LT1', lt1?.wert, 0),
      k('LT2', lt2?.wert, 0),
    ];
    final v = vo2max;
    out.add(Kennzahl('VO2max', v == null ? '–' : '${_f(v.$1, 1)} (${v.$2})', zahl: v?.$1, fmt: (x) => _f(x, 1)));
    final g = gueltigeZonen;
    for (var i = 0; i < 5; i++) {
      out.add(Kennzahl('Zone ${i + 1} ${zonenNamen[i]}', g == null ? '–' : g.zonen[i].text));
    }
    for (final e in bestzeitNamen.entries) {
      final b = bestzeiten[e.key];
      out.add(Kennzahl('Bestzeit ${e.value}', b == null ? '–' : durText(b.sekunden.round()) + (b.training ? ' (Training)' : ''),
          zahl: b?.sekunden, fmt: (x) => durText(x.round())));
    }
    return out;
  }
}

/// Stand aller Leistungswerte am [tag] (JJJJ-MM-TT). Berechnet wird immer aus den Messungen bis zu diesem Tag,
/// deshalb stimmt auch der Rückblick auf ein früheres Datum.
Leistungsstand leistungsstand({
  required String tag,
  required Profil profil,
  required Iterable<SportMetric> werte,
  required Iterable<SportRun> laeufe,
  String zonenWahl = 'auto',
}) {
  final s = Leistungsstand._(tag);
  s.alter = profil.alterAm(tag);
  s.geschlecht = profil.geschlecht;
  s.groesse = profil.groesse;
  s.gewicht = gueltig(werte, kGewicht, tag, neuesteGewinnt: true);
  s.ruhepuls = gueltig(werte, kRuhepuls, tag, neuesteGewinnt: true);
  s.hfmaxGemessen = gueltig(werte, kHfmax, tag);
  s.lthr = gueltig(werte, kLthr, tag);
  s.lt1 = gueltig(werte, kLt1, tag);
  s.lt2 = gueltig(werte, kLt2, tag);
  s.vo2Gemessen = gueltig(werte, kVo2max, tag);
  s.hfmaxVorschlag = maxPulsAusLaeufen(laeufe, tag);

  if (s.hfmaxGemessen != null) {
    s.hfmax = s.hfmaxGemessen!.wert;
    s.hfmaxBasis = s.hfmaxGemessen!.quelle;
  } else if (s.alter != null) {
    s.hfmax = tanaka(s.alter!);
    s.hfmaxBasis = 'Tanaka';
  }

  // Berechnet: Karvonen
  if (s.hfmax != null && s.ruhepuls != null && s.hfmax! > s.ruhepuls!.wert) {
    s.zonen['berechnet'] = Zonensatz(
      'berechnet',
      'Berechnet',
      karvonen(s.hfmax!, s.ruhepuls!.wert),
      'Karvonen, HFmax ${_f(s.hfmax!)} (${s.hfmaxBasis}), Ruhepuls ${_f(s.ruhepuls!.wert)}',
    );
  }

  // Test: LTHR nach Friel (nicht aus dem Labor)
  final lthrTest = gueltig(werte, kLthr, tag, nur: (m) => m.source != 'Labor');
  if (lthrTest != null) {
    s.zonen['test'] = Zonensatz('test', 'Test', lthrZonen(lthrTest.wert, hfmax: s.hfmax),
        'Friel, LTHR ${_f(lthrTest.wert)} (${lthrTest.quelle})',
        datum: lthrTest.datum);
  }

  // Labor: eingetragene Zonen, LT1/LT2 oder LTHR aus dem Labor, je nach neuestem Datum
  final lthrLabor = gueltig(werte, kLthr, tag, nur: (m) => m.source == 'Labor');
  final labZonen = _neuesteZonen(werte, 'Labor', tag);
  final l1 = gueltig(werte, kLt1, tag), l2 = gueltig(werte, kLt2, tag);
  final kand = <(String, Zonensatz)>[];
  if (labZonen != null) {
    kand.add((labZonen.date, Zonensatz('labor', 'Labor', zonenAusJson(labZonen.extra)!, 'Laborbefund, Zonen eingetragen', datum: labZonen.date)));
  }
  if (l1 != null && l2 != null && l2.wert > l1.wert) {
    final d = l1.datum.compareTo(l2.datum) >= 0 ? l1.datum : l2.datum;
    kand.add((d, Zonensatz('labor', 'Labor', laborZonen(l1.wert, l2.wert, hfmax: s.hfmax), 'Labor, aus LT1 ${_f(l1.wert)} und LT2 ${_f(l2.wert)} abgeleitet', datum: d)));
  }
  if (lthrLabor != null) {
    kand.add((lthrLabor.datum, Zonensatz('labor', 'Labor', lthrZonen(lthrLabor.wert, hfmax: s.hfmax), 'Labor, aus LTHR ${_f(lthrLabor.wert)} nach Friel', datum: lthrLabor.datum)));
  }
  if (kand.isNotEmpty) {
    var b = kand.first;
    for (final c in kand.skip(1)) {
      if (c.$1.compareTo(b.$1) > 0) b = c;
    }
    s.zonen['labor'] = b.$2;
  }

  // Frei: vom Nutzer eingetragen
  final fr = _neuesteZonen(werte, 'Frei', tag);
  if (fr != null) {
    s.zonen['frei'] = Zonensatz('frei', 'Frei', zonenAusJson(fr.extra)!, 'Frei eingetragen', datum: fr.date);
  }

  // Gültige Spalte: Handwahl, sonst Labor vor Test vor Frei vor Berechnet
  if (zonenWahl != 'auto' && s.zonen.containsKey(zonenWahl)) {
    s.zonenGewaehlt = zonenWahl;
    s.zonenManuell = true;
  } else {
    for (final q in const ['labor', 'test', 'frei', 'berechnet']) {
      if (s.zonen.containsKey(q)) {
        s.zonenGewaehlt = q;
        break;
      }
    }
  }

  // Bestzeiten: Wettkampf (eingetragen) und Training. Eine von Hand eingetragene Trainingszeit ersetzt die
  // automatische aus den Läufen (die enthält Ein- und Auslaufen); die automatische lässt sich ganz abschalten.
  for (final e in bestzeitStrecken.entries) {
    SportMetric? w, hand;
    for (final m in werte) {
      if (!_zaehlt(m, e.key, tag)) continue;
      if (m.source == 'Training') {
        if (hand == null || m.value! < hand.value!) hand = m;
      } else if (w == null || m.value! < w.value!) {
        w = m;
      }
    }
    final wk = w == null ? null : Bestzeit(w.value!, w.date, false);
    final tr = hand != null
        ? Bestzeit(hand.value!, hand.date, true)
        : (profil.trainingAuto ? trainingsBestzeit(laeufe, e.value, tag) : null);
    if (wk != null) s.bestzeitWettkampf[e.key] = wk;
    if (tr != null) s.bestzeitTraining[e.key] = tr;
    final beste = wk == null ? tr : (tr == null || wk.sekunden <= tr.sekunden ? wk : tr);
    if (beste != null) s.bestzeiten[e.key] = beste;
  }

  // VO2max-Schätzungen
  final vq = s.bestzeitWettkampf.isNotEmpty ? s.bestzeitWettkampf : s.bestzeitTraining;
  String? vk;
  double? vmax;
  for (final e in vq.entries) {
    final v = vdot(bestzeitStrecken[e.key]!, e.value.sekunden);
    if (vmax == null || v > vmax) {
      vmax = v;
      vk = e.key;
    }
  }
  if (vmax != null) {
    s.vo2Bestzeit = vmax;
    s.vo2BestzeitBasis = 'Daniels/VDOT aus ${bestzeitNamen[vk]}${s.bestzeitWettkampf.isEmpty ? ' (Training, eher zu niedrig)' : ''}';
  }
  if (s.hfmax != null && s.ruhepuls != null && s.ruhepuls!.wert > 0) {
    s.vo2Puls = vo2AusPuls(s.hfmax!, s.ruhepuls!.wert);
  }
  return s;
}

/// Die Messung derselben Art unmittelbar vor [m] (für „vorher → nachher“ im Verlauf).
SportMetric? vorgaenger(Iterable<SportMetric> alle, SportMetric m) {
  SportMetric? best;
  for (final x in alle) {
    if (x.deleted || x.id == m.id || x.kind != m.kind || x.value == null) continue;
    if (_juenger(x, m) >= 0) continue;
    if (m.kind == kZonen && x.source != m.source) continue;
    if (best == null || _juenger(x, best) > 0) best = x;
  }
  return best;
}

/// Darstellung eines Messwerts, Bestzeiten als Uhrzeit.
String messText(SportMetric m) {
  if (m.kind == kZonen) {
    final z = zonenAusJson(m.extra);
    return z == null ? 'Zonen' : [for (var i = 0; i < 5; i++) 'Z${i + 1} ${z[i].text}'].join(' · ');
  }
  final v = m.value;
  if (v == null) return '–';
  if (bestzeitStrecken.containsKey(m.kind)) return durText(v.round());
  final info = arten[m.kind];
  final d = (m.kind == kGewicht || m.kind == kVo2max) ? 1 : 0;
  return '${_f(v, d)}${info == null || info.einheit == 's' ? '' : ' ${info.einheit}'}';
}
