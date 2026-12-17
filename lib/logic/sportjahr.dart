import '../data/db.dart';
import 'dates.dart';

/// Sportjahr (ab 2.53.0): ein Kästchen je Tag, Farbe nach Dauer, dazu aktive Tage,
/// längste Serie und längste Pause. Rechnet nur, speichert nichts.

/// Welche Einheiten zählen.
enum SjArt {
  alles('Alles'),
  laufen('Laufen'),
  kraft('Kraft'),
  reiten('Reiten'),
  anderer('Anderer Sport');

  const SjArt(this.label);
  final String label;
}

/// Eine Einheit an einem Tag; [table]/[id] passen zu openEntry.
class SjEintrag {
  const SjEintrag(this.table, this.id, this.art, this.text, this.minuten);
  final String table;
  final String id;
  final SjArt art;
  final String text;

  /// Dauer in Minuten, null wenn nicht eingetragen.
  final int? minuten;
}

/// Ein Tag mit seinen Einheiten.
class SjTag {
  SjTag(this.datum);
  final DateTime datum;
  final eintraege = <SjEintrag>[];

  int get minuten => eintraege.fold(0, (s, e) => s + (e.minuten ?? 0));
  bool get aktiv => eintraege.isNotEmpty;

  /// Farbstufe 0 (kein Sport) bis 4: unter 30 Minuten oder ohne Dauer 1, ab 30 Min. 2, ab 60 Min. 3, ab 90 Min. 4.
  int get stufe => sjStufe(aktiv, minuten);
}

int sjStufe(bool aktiv, int minuten) {
  if (!aktiv) return 0;
  if (minuten >= 90) return 4;
  if (minuten >= 60) return 3;
  if (minuten >= 30) return 2;
  return 1;
}

/// Zeitraum von bis (beide Tage eingeschlossen) und Länge in Tagen.
class SjStrecke {
  const SjStrecke(this.von, this.bis, this.tage);
  final DateTime von;
  final DateTime bis;
  final int tage;
}

class SportJahr {
  SportJahr(this.jahr, this.art, this.tage, this.bisTag);
  final int jahr;
  final SjArt art;

  /// Alle Tage des Jahres (1. Januar bis 31. Dezember) in Reihenfolge.
  final List<SjTag> tage;

  /// Letzter Tag, der für Pausen und Serien zählt (heute im laufenden Jahr, sonst 31.12.).
  /// null, wenn das Jahr noch nicht begonnen hat.
  final DateTime? bisTag;

  SjTag? tag(DateTime d) => d.year == jahr ? tage[daysBetween(DateTime(jahr), d)] : null;

  int get aktiveTage => tage.where((t) => t.aktiv).length;
  int get einheiten => tage.fold(0, (s, t) => s + t.eintraege.length);
  int get minuten => tage.fold(0, (s, t) => s + t.minuten);

  /// Anzahl Tage, die bisher gezählt werden (bis heute bzw. ganzes Jahr).
  int get gezaehlteTage => bisTag == null ? 0 : daysBetween(DateTime(jahr), bisTag!) + 1;

  Iterable<SjTag> get _bisher => tage.take(gezaehlteTage);

  /// Längste Folge von Tagen mit Sport.
  SjStrecke? get laengsteSerie => _laengste(true);

  /// Längste Folge von Tagen ohne Sport (bis heute).
  SjStrecke? get laengstePause => _laengste(false);

  /// Serie, die heute (bzw. am letzten gezählten Tag) noch läuft; 0, wenn der Tag ohne Sport ist.
  int get aktuelleSerie {
    var n = 0;
    for (final t in _bisher.toList().reversed) {
      if (!t.aktiv) break;
      n++;
    }
    return n;
  }

  SjStrecke? _laengste(bool aktiv) {
    SjStrecke? best;
    DateTime? start;
    var len = 0;
    DateTime? letzter;
    for (final t in _bisher) {
      letzter = t.datum;
      if (t.aktiv == aktiv) {
        start ??= t.datum;
        len++;
      } else {
        if (len > 0 && (best == null || len > best.tage)) best = SjStrecke(start!, addDays(t.datum, -1), len);
        start = null;
        len = 0;
      }
    }
    if (len > 0 && (best == null || len > best.tage)) best = SjStrecke(start!, letzter!, len);
    return best;
  }
}

String _zahl(double v) => v.toStringAsFixed(v == v.roundToDouble() ? 0 : 1).replaceAll('.', ',');

String sjDauer(int? min) {
  if (min == null || min <= 0) return 'ohne Dauer';
  if (min < 60) return '$min Min.';
  final h = min ~/ 60, m = min % 60;
  return m == 0 ? '$h Std.' : '$h Std. $m Min.';
}

/// Baut das Sportjahr [jahr] für die Art [art]. [heute] bestimmt, bis wann Pausen zählen.
SportJahr berechneSportJahr(
  int jahr,
  SjArt art, {
  required List<SportRun> runs,
  required List<SportSet> sets,
  required List<SportOtherData> others,
  required List<Ride> rides,
  DateTime? heute,
}) {
  final h = heute ?? DateTime.now();
  final anzahl = daysBetween(DateTime(jahr), DateTime(jahr + 1));
  final tage = [for (var i = 0; i < anzahl; i++) SjTag(DateTime(jahr, 1, 1 + i))];
  SjTag? zu(String iso) {
    final d = DateTime.tryParse(iso);
    if (d == null || d.year != jahr) return null;
    return tage[daysBetween(DateTime(jahr), d)];
  }

  bool will(SjArt a) => art == SjArt.alles || art == a;

  if (will(SjArt.laufen)) {
    for (final r in runs) {
      final t = zu(r.date);
      if (t == null) continue;
      final min = r.seconds == null ? null : (r.seconds! / 60).round();
      final km = r.km == null ? '' : ' ${_zahl(r.km!)} km';
      t.eintraege.add(SjEintrag('sport_runs', r.id, SjArt.laufen, '${r.kind ?? 'Lauf'}$km', min));
    }
  }
  if (will(SjArt.kraft)) {
    final jeTag = <String, List<SportSet>>{};
    for (final s in sets) {
      jeTag.putIfAbsent(s.date, () => []).add(s);
    }
    for (final e in jeTag.entries) {
      final t = zu(e.key);
      if (t == null) continue;
      final sek = e.value.fold<int>(0, (s, x) => s + (x.seconds ?? 0));
      t.eintraege.add(SjEintrag('sport_sets', e.value.first.id, SjArt.kraft, 'Kraft, ${e.value.length} Sätze',
          sek > 0 ? (sek / 60).round() : null));
    }
  }
  if (will(SjArt.reiten)) {
    for (final r in rides) {
      final t = zu(r.date);
      if (t == null) continue;
      t.eintraege.add(SjEintrag('rides', r.id, SjArt.reiten, r.kind == null || r.kind!.isEmpty ? 'Reiten' : 'Reiten, ${r.kind}', r.minutes));
    }
  }
  if (will(SjArt.anderer)) {
    for (final o in others) {
      final t = zu(o.date);
      if (t == null) continue;
      t.eintraege.add(SjEintrag('sport_other', o.id, SjArt.anderer, o.sport, o.seconds == null ? null : (o.seconds! / 60).round()));
    }
  }

  final heuteTag = DateTime(h.year, h.month, h.day);
  DateTime? bis;
  if (jahr < heuteTag.year) {
    bis = DateTime(jahr, 12, 31);
  } else if (jahr == heuteTag.year) {
    bis = heuteTag;
  }
  return SportJahr(jahr, art, tage, bis);
}

/// Jahre mit Einheiten der Art [art] plus das laufende Jahr, aufsteigend.
List<int> sportJahrJahre(
  SjArt art, {
  required List<SportRun> runs,
  required List<SportSet> sets,
  required List<SportOtherData> others,
  required List<Ride> rides,
  DateTime? heute,
}) {
  final y = <int>{(heute ?? DateTime.now()).year};
  void add(String iso) {
    final d = DateTime.tryParse(iso);
    if (d != null) y.add(d.year);
  }

  bool will(SjArt a) => art == SjArt.alles || art == a;
  final daten = [
    if (will(SjArt.laufen)) ...runs.map((r) => r.date),
    if (will(SjArt.kraft)) ...sets.map((r) => r.date),
    if (will(SjArt.reiten)) ...rides.map((r) => r.date),
    if (will(SjArt.anderer)) ...others.map((r) => r.date),
  ];
  for (final d in daten) {
    add(d);
  }
  return y.toList()..sort();
}
