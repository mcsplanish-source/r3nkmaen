import '../data/db.dart';
import 'finance.dart';
import 'finance_report.dart';
import 'sport.dart';

/// Vergleiche (ab 2.46.0): zwei Jahre oder zwei Monate nebeneinander, für Finanzen und Sport.
/// Reine Rechnung ohne Oberfläche, damit sie sich testen lässt.

/// Ein Jahr oder ein einzelner Monat eines Jahres.
class Zeitraum {
  const Zeitraum(this.year, [this.month]);
  final int year;
  final int? month; // 1 bis 12, null = ganzes Jahr

  static const _namen = [
    'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August',
    'September', 'Oktober', 'November', 'Dezember'
  ];

  String get label => month == null ? '$year' : '${_namen[month! - 1]} $year';

  @override
  bool operator ==(Object other) => other is Zeitraum && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);
}

/// Wie eine Zahl angezeigt wird.
enum VglArt { euro, anzahl, kilometer, stunden, prozent, tempo, kilogramm }

/// Eine Zeile des Vergleichs: Wert im ersten Zeitraum (A), im zweiten (B).
/// [mehrIstGut] steuert die Farbe der Veränderung: true = mehr ist gut, false = mehr ist schlecht,
/// null = neutral (keine Wertung).
class VglZeile {
  const VglZeile(this.label, this.art, this.a, this.b, {this.mehrIstGut});
  final String label;
  final VglArt art;
  final double? a;
  final double? b;
  final bool? mehrIstGut;

  /// A minus B; fehlt ein Wert, gibt es keine Veränderung.
  double? get diff => (a == null || b == null) ? null : a! - b!;

  /// Veränderung in Prozent von B (als Bruch, 0,1 = +10 %); nur wenn B nicht 0 ist.
  double? get prozent {
    final d = diff;
    if (d == null || b == null || b!.abs() < 1e-9) return null;
    return d / b!.abs();
  }

  /// 1 = besser, -1 = schlechter, 0 = gleich oder ohne Wertung.
  int get urteil {
    final d = diff;
    if (d == null || mehrIstGut == null || d.abs() < 1e-9) return 0;
    return (d > 0) == mehrIstGut! ? 1 : -1;
  }
}

// ============================================================================ Finanzen

/// Zahlen eines Zeitraums nach denselben Regeln wie Übersicht und Jahresbericht
/// (Transfers heben sich auf, geplante Buchungen nach Einstellung, Konto optional).
FinSummary finZeitraum(Iterable<Booking> all, Zeitraum z, DateTime today, {bool einmalige = true, String? konto}) =>
    summarize(all, FinFilter(year: z.year, month: z.month, account: konto, includeOneOff: einmalige), today);

List<VglZeile> finanzZeilen(FinSummary a, FinSummary b) {
  final leer = a.bookingCount == 0 && b.bookingCount == 0;
  if (leer) return const [];
  double? ifAny(FinSummary s, double v) => s.bookingCount == 0 ? null : v;
  return [
    VglZeile('Einnahmen', VglArt.euro, ifAny(a, a.income), ifAny(b, b.income), mehrIstGut: true),
    VglZeile('Ausgaben', VglArt.euro, ifAny(a, a.expenses), ifAny(b, b.expenses), mehrIstGut: false),
    VglZeile('Überschuss', VglArt.euro, ifAny(a, a.surplus), ifAny(b, b.surplus), mehrIstGut: true),
    VglZeile('Sparquote', VglArt.prozent, a.savingsRate, b.savingsRate, mehrIstGut: true),
    VglZeile('Buchungen', VglArt.anzahl, ifAny(a, a.bookingCount.toDouble()), ifAny(b, b.bookingCount.toDouble())),
  ];
}

/// Ausgaben (oder Einnahmen) je Kategorie in beiden Zeiträumen, größte zuerst (nach dem größeren der beiden Werte).
List<VglZeile> kategorienVergleich(FinSummary a, FinSummary b, {bool einnahmen = false}) {
  final ma = einnahmen ? a.incomeByCat : a.expensesByCat;
  final mb = einnahmen ? b.incomeByCat : b.expensesByCat;
  final namen = {...ma.keys, ...mb.keys};
  final rows = [
    for (final n in namen)
      VglZeile(n, VglArt.euro, ma[n]?.sum ?? 0, mb[n]?.sum ?? 0, mehrIstGut: einnahmen),
  ];
  double groesse(VglZeile r) => (r.a ?? 0) > (r.b ?? 0) ? r.a! : (r.b ?? 0);
  rows.sort((x, y) => groesse(y).compareTo(groesse(x)));
  return rows;
}

/// Einnahmen, Ausgaben oder Überschuss je Monat eines Jahres (12 Werte).
List<double> finMonate(Iterable<Booking> all, int year, String was, DateTime today, {bool einmalige = true, String? konto}) {
  final mm = monthMatrix(all, FinFilter(year: year, account: konto, includeOneOff: einmalige), today);
  final inc = mm.income[year] ?? List.filled(12, 0.0);
  final exp = mm.expenses[year] ?? List.filled(12, 0.0);
  return switch (was) {
    'Einnahmen' => inc,
    'Überschuss' => [for (var i = 0; i < 12; i++) inc[i] - exp[i]],
    _ => exp,
  };
}

// ============================================================================ Sport

/// Sport-Zahlen eines Zeitraums, gleich für ein Jahr und für einen Monat.
class SportSumme {
  SportSumme({
    required this.einheiten,
    required this.sporttage,
    required this.laeufe,
    required this.laufKm,
    required this.laufSek,
    required this.krafttage,
    required this.saetze,
    required this.wiederholungen,
    required this.volumen,
    required this.reiten,
    required this.reitMin,
    required this.anderer,
    required this.anderSek,
    required this.sekunden,
  });

  factory SportSumme.vonJahr(SportYear y) => SportSumme(
        einheiten: y.units, sporttage: y.sportDays, laeufe: y.runs, laufKm: y.runKm, laufSek: y.runSec,
        krafttage: y.kraftDays, saetze: y.sets, wiederholungen: y.reps, volumen: y.volume,
        reiten: y.rides, reitMin: y.rideMin, anderer: y.others,
        anderSek: y.months.fold(0, (s, m) => s + m.otherSec), sekunden: y.seconds,
      );

  factory SportSumme.vonMonat(SportMonth m) => SportSumme(
        einheiten: m.units, sporttage: m.sportDays, laeufe: m.runs, laufKm: m.runKm, laufSek: m.runSec,
        krafttage: m.kraftDays, saetze: m.sets, wiederholungen: m.reps, volumen: m.volume,
        reiten: m.rides, reitMin: m.rideMin, anderer: m.others, anderSek: m.otherSec, sekunden: m.seconds,
      );

  final int einheiten, sporttage, laeufe, krafttage, saetze, wiederholungen, reiten, reitMin, anderer, anderSek, sekunden, laufSek;
  final double laufKm, volumen;

  /// Durchschnittliche Pace in Sekunden je km, ohne Läufe: null.
  double? get pace => laufKm > 0 ? laufSek / laufKm : null;
  bool get leer => einheiten == 0 && saetze == 0;
}

/// Rechnet einen Zeitraum aus. Reiten zählt wie in der Sport-Übersicht als Einheit.
SportSumme sportZeitraum(
  Zeitraum z, {
  required List<SportRun> runs,
  required List<SportSet> sets,
  required List<SportOtherData> others,
  required List<Ride> rides,
}) {
  final y = computeSport(z.year, runs: runs, sets: sets, others: others, rides: rides);
  return z.month == null ? SportSumme.vonJahr(y) : SportSumme.vonMonat(y.months[z.month! - 1]);
}

List<VglZeile> sportZeilen(SportSumme a, SportSumme b) {
  if (a.leer && b.leer) return const [];
  double? n(SportSumme s, num v) => s.leer ? null : v.toDouble();
  return [
    VglZeile('Einheiten gesamt', VglArt.anzahl, n(a, a.einheiten), n(b, b.einheiten), mehrIstGut: true),
    VglZeile('Sporttage', VglArt.anzahl, n(a, a.sporttage), n(b, b.sporttage), mehrIstGut: true),
    VglZeile('Trainingsstunden (ohne Kraft)', VglArt.stunden, n(a, a.sekunden / 3600), n(b, b.sekunden / 3600), mehrIstGut: true),
    VglZeile('Läufe', VglArt.anzahl, n(a, a.laeufe), n(b, b.laeufe), mehrIstGut: true),
    VglZeile('Laufkilometer', VglArt.kilometer, n(a, a.laufKm), n(b, b.laufKm), mehrIstGut: true),
    VglZeile('Laufzeit', VglArt.stunden, n(a, a.laufSek / 3600), n(b, b.laufSek / 3600), mehrIstGut: true),
    VglZeile('Ø Pace', VglArt.tempo, a.pace, b.pace, mehrIstGut: false),
    VglZeile('Krafttage', VglArt.anzahl, n(a, a.krafttage), n(b, b.krafttage), mehrIstGut: true),
    VglZeile('Sätze', VglArt.anzahl, n(a, a.saetze), n(b, b.saetze), mehrIstGut: true),
    VglZeile('Wiederholungen', VglArt.anzahl, n(a, a.wiederholungen), n(b, b.wiederholungen), mehrIstGut: true),
    VglZeile('Volumen', VglArt.kilogramm, n(a, a.volumen), n(b, b.volumen), mehrIstGut: true),
    VglZeile('Reiten (Einheiten)', VglArt.anzahl, n(a, a.reiten), n(b, b.reiten), mehrIstGut: true),
    VglZeile('Reiten (Stunden)', VglArt.stunden, n(a, a.reitMin / 60), n(b, b.reitMin / 60), mehrIstGut: true),
    VglZeile('Anderer Sport', VglArt.anzahl, n(a, a.anderer), n(b, b.anderer), mehrIstGut: true),
    VglZeile('Anderer Sport (Stunden)', VglArt.stunden, n(a, a.anderSek / 3600), n(b, b.anderSek / 3600), mehrIstGut: true),
  ];
}

/// Auswahl für das Monatsdiagramm der Jahresvergleiche: Name und Wert je Monat.
const sportMasse = <String, double Function(SportMonth)>{
  'Einheiten': _einheiten,
  'Läufe': _laeufe,
  'Laufkilometer': _laufKm,
  'Krafttage': _krafttage,
  'Volumen (kg)': _volumen,
  'Reiten': _reiten,
  'Anderer Sport': _anderer,
  'Stunden': _stunden,
};
double _einheiten(SportMonth m) => m.units.toDouble();
double _laeufe(SportMonth m) => m.runs.toDouble();
double _laufKm(SportMonth m) => m.runKm;
double _krafttage(SportMonth m) => m.kraftDays.toDouble();
double _volumen(SportMonth m) => m.volume;
double _reiten(SportMonth m) => m.rides.toDouble();
double _anderer(SportMonth m) => m.others.toDouble();
double _stunden(SportMonth m) => m.seconds / 3600;

/// Wert je Monat (12 Werte) eines Jahres für das gewählte Maß.
List<double> sportMonate(
  int year,
  String mass, {
  required List<SportRun> runs,
  required List<SportSet> sets,
  required List<SportOtherData> others,
  required List<Ride> rides,
}) {
  final f = sportMasse[mass] ?? _einheiten;
  final y = computeSport(year, runs: runs, sets: sets, others: others, rides: rides);
  return [for (final m in y.months) f(m)];
}

/// Jahre, in denen es Sportdaten gibt, aufsteigend.
List<int> sportJahre(
  Iterable<SportRun> runs,
  Iterable<SportSet> sets,
  Iterable<SportOtherData> others,
  Iterable<Ride> rides,
) {
  final s = <int>{};
  void add(bool deleted, String date) {
    if (!deleted && date.length >= 4) {
      final y = int.tryParse(date.substring(0, 4));
      if (y != null) s.add(y);
    }
  }

  for (final r in runs) {
    add(r.deleted, r.date);
  }
  for (final r in sets) {
    add(r.deleted, r.date);
  }
  for (final r in others) {
    add(r.deleted, r.date);
  }
  for (final r in rides) {
    add(r.deleted, r.date);
  }
  return s.toList()..sort();
}
