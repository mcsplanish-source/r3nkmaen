import '../data/db.dart';
import 'dates.dart';
import 'finance.dart';
import 'sport.dart' show paceText;
import 'work.dart';

/// Rückblick (ab 2.50): eine Woche, ein Monat oder (ab 2.57) ein Jahr auf einen Blick – Überschuss, Sport, Ritte,
/// Arbeitsstunden. Reine Rechnung ohne Oberfläche, damit sie sich testen lässt.

const _monate = [
  'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August',
  'September', 'Oktober', 'November', 'Dezember'
];

String _iso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Art des Rückblicks.
enum RbArt { woche, monat, jahr }

/// Eine Kalenderwoche (Montag bis Sonntag), ein Kalendermonat oder ein Kalenderjahr (ab 2.57).
class RbZeitraum {
  RbZeitraum._(this.von, this.bis, this.art);

  /// Die Woche, in der [d] liegt.
  factory RbZeitraum.woche(DateTime d) {
    final mo = addDays(DateTime(d.year, d.month, d.day), 1 - d.weekday);
    return RbZeitraum._(mo, addDays(mo, 6), RbArt.woche);
  }

  /// Der Monat, in dem [d] liegt.
  factory RbZeitraum.monat(DateTime d) => RbZeitraum._(DateTime(d.year, d.month, 1), DateTime(d.year, d.month + 1, 0), RbArt.monat);

  /// Das Jahr, in dem [d] liegt.
  factory RbZeitraum.jahr(DateTime d) => RbZeitraum._(DateTime(d.year, 1, 1), DateTime(d.year, 12, 31), RbArt.jahr);

  /// Zeitraum der Art [art], in dem [d] liegt.
  factory RbZeitraum.von(RbArt art, DateTime d) => switch (art) {
        RbArt.woche => RbZeitraum.woche(d),
        RbArt.monat => RbZeitraum.monat(d),
        RbArt.jahr => RbZeitraum.jahr(d),
      };

  final DateTime von, bis;
  final RbArt art;
  bool get monat => art == RbArt.monat;
  bool get jahr => art == RbArt.jahr;
  bool get woche => art == RbArt.woche;

  String get vonIso => _iso(von);
  String get bisIso => _iso(bis);

  /// Zeitraum davor bzw. danach (gleiche Art).
  RbZeitraum get vorher => switch (art) {
        RbArt.woche => RbZeitraum.woche(addDays(von, -7)),
        RbArt.monat => RbZeitraum.monat(DateTime(von.year, von.month - 1, 1)),
        RbArt.jahr => RbZeitraum.jahr(DateTime(von.year - 1, 1, 1)),
      };
  RbZeitraum get danach => switch (art) {
        RbArt.woche => RbZeitraum.woche(addDays(von, 7)),
        RbArt.monat => RbZeitraum.monat(DateTime(von.year, von.month + 1, 1)),
        RbArt.jahr => RbZeitraum.jahr(DateTime(von.year + 1, 1, 1)),
      };

  /// Liegt [d] in diesem Zeitraum?
  bool enthaelt(DateTime d) {
    final x = _iso(d);
    return x.compareTo(vonIso) >= 0 && x.compareTo(bisIso) <= 0;
  }

  /// „KW 51 · 14.–20.12.2026“, „Dezember 2026“ bzw. „Jahr 2026“.
  String get label {
    if (monat) return '${_monate[von.month - 1]} ${von.year}';
    if (jahr) return 'Jahr ${von.year}';
    String t(DateTime d) => '${d.day}.${d.month}.';
    return 'KW ${isoWeekOf(von)} · ${t(von)}–${t(bis)}${bis.year}';
  }

  /// „Woche“ / „Monat“ / „Jahr“ für Sätze wie „diese Woche“.
  String get artWort => switch (art) { RbArt.woche => 'Woche', RbArt.monat => 'Monat', RbArt.jahr => 'Jahr' };

  /// „Vorwoche“ / „Vormonat“ / „Vorjahr“.
  String get vorWort => switch (art) { RbArt.woche => 'Vorwoche', RbArt.monat => 'Vormonat', RbArt.jahr => 'Vorjahr' };

  /// „Diese Woche“ / „Dieser Monat“ / „Dieses Jahr“.
  String get diesWort => switch (art) { RbArt.woche => 'Diese Woche', RbArt.monat => 'Dieser Monat', RbArt.jahr => 'Dieses Jahr' };

  @override
  bool operator ==(Object other) => other is RbZeitraum && other.vonIso == vonIso && other.art == art;

  @override
  int get hashCode => Object.hash(vonIso, art);
}

/// Zahlen eines Zeitraums.
class Rueckblick {
  Rueckblick(this.zeitraum, this.bisIso);
  final RbZeitraum zeitraum;

  /// Gezählt wird bis zu diesem Tag (heute, wenn der Zeitraum noch läuft).
  final String bisIso;

  // Finanzen
  double einnahmen = 0, ausgaben = 0, ueberschuss = 0;
  int buchungen = 0;
  String? groessteAusgabeKat;
  double groessteAusgabe = 0;

  // Sport (ohne Reiten)
  int laeufe = 0, laufSek = 0, krafttage = 0, andere = 0, sportSek = 0;
  double laufKm = 0;
  final sporttage = <String>{};
  int get sportEinheiten => laeufe + krafttage + andere;

  // Reiten
  int ritte = 0, reitMin = 0;
  final pferde = <String, int>{}; // Name → Zahl der Ritte

  // Arbeit
  bool arbeitDa = false;
  int istMin = 0, sollMin = 0, arbeitstage = 0;
  int get saldoMin => istMin - sollMin;

  /// Gab es überhaupt etwas?
  bool get leer => buchungen == 0 && sportEinheiten == 0 && ritte == 0 && istMin == 0;

  /// Läuft der Zeitraum noch (heute liegt darin)?
  bool get laeuft => bisIso.compareTo(zeitraum.bisIso) < 0;
}

/// Rechnet den Rückblick für [z] aus. Gezählt wird nur bis [today] (geplante Buchungen,
/// künftige Läufe und Dienste zählen noch nicht). [pferdeNamen]: Pferdekennung → Name.
Rueckblick rueckblick(
  RbZeitraum z,
  DateTime today, {
  required Iterable<Booking> bookings,
  required Iterable<SportRun> runs,
  required Iterable<SportSet> sets,
  required Iterable<SportOtherData> others,
  required Iterable<Ride> rides,
  Map<String, String> pferdeNamen = const {},
  WorkConfig? work,
  Map<String, DayEntry> workDays = const {},
}) {
  final heute = _iso(today);
  final bis = heute.compareTo(z.bisIso) < 0 ? heute : z.bisIso;
  final r = Rueckblick(z, bis);
  bool drin(String? d) => d != null && d.length >= 10 && d.compareTo(z.vonIso) >= 0 && d.substring(0, 10).compareTo(bis) <= 0;

  // Finanzen: gleiche Regeln wie die Übersicht (Transfers heben sich auf, Reittagebuch ab 2024 zählt nicht).
  final s = summarize([for (final b in bookings) if (drin(b.date)) b], const FinFilter(), today);
  r.einnahmen = s.income;
  r.ausgaben = s.expenses;
  r.ueberschuss = s.surplus;
  r.buchungen = s.bookingCount;
  for (final e in s.expensesByCat.entries) {
    if (e.value.sum > r.groessteAusgabe) {
      r.groessteAusgabe = e.value.sum;
      r.groessteAusgabeKat = e.key;
    }
  }

  // Sport
  for (final x in runs) {
    if (x.deleted || x.state != 'erledigt' || !drin(x.date)) continue;
    r.laeufe++;
    r.laufKm += x.km ?? 0;
    r.laufSek += x.seconds ?? 0;
    r.sportSek += x.seconds ?? 0;
    r.sporttage.add(x.date);
  }
  final kraft = <String>{};
  for (final x in sets) {
    if (x.deleted || x.state != 'erledigt' || !drin(x.date)) continue;
    kraft.add(x.date);
    r.sporttage.add(x.date);
  }
  r.krafttage = kraft.length;
  for (final x in others) {
    if (x.deleted || x.state != 'erledigt' || !drin(x.date)) continue;
    r.andere++;
    r.sportSek += x.seconds ?? 0;
    r.sporttage.add(x.date);
  }

  // Reiten
  for (final x in rides) {
    if (x.deleted || !drin(x.date)) continue;
    r.ritte++;
    r.reitMin += x.minutes ?? 0;
    final n = pferdeNamen[x.horseId] ?? '?';
    r.pferde[n] = (r.pferde[n] ?? 0) + 1;
  }

  // Arbeit: Ist und Soll je Tag nach Dienstplan und Eingaben, bis heute.
  if (work != null && work.zyklus.isNotEmpty) {
    r.arbeitDa = true;
    for (var d = z.von; _iso(d).compareTo(bis) <= 0; d = addDays(d, 1)) {
      try {
        final c = calcDay(work, d, workDays[_iso(d)]);
        r.istMin += c.ist;
        r.sollMin += c.soll;
        if (c.isWorkDay) r.arbeitstage++;
      } catch (_) {
        // Ohne vollständige Einrichtung zählt der Tag nicht.
      }
    }
  }
  return r;
}

/// Ein kurzer Satz zum Zeitraum, z. B. „Diese Woche bisher: 3 × Sport, 2 Ritte, Überschuss +120,00 €.“
String rueckblickSatz(Rueckblick r, String Function(num) euro, {bool aktuell = false}) {
  if (r.leer) return 'In diesem Zeitraum ist noch nichts eingetragen.';
  final teile = <String>[
    if (r.sportEinheiten > 0) '${r.sportEinheiten} × Sport',
    if (r.ritte > 0) '${r.ritte} ${r.ritte == 1 ? 'Ritt' : 'Ritte'}',
    if (r.arbeitDa && r.istMin > 0) '${hhmm(r.istMin)} Std. gearbeitet',
    if (r.buchungen > 0) 'Überschuss ${euro(r.ueberschuss)}',
  ];
  final kopf = aktuell ? '${r.zeitraum.diesWort} bisher' : r.zeitraum.label;
  return '$kopf: ${teile.join(', ')}.';
}

/// Inhalt einer Rückblick-Kachel ohne Oberfläche; Seite und PDF zeigen dieselben Texte.
class RbKachelDaten {
  const RbKachelDaten({required this.key, required this.titel, required this.wert, this.zeilen = const [], this.vergleich, this.gutSchlecht});
  final String key, titel, wert;
  final List<String> zeilen;
  final String? vergleich;

  /// true = gut (grün), false = schlecht (rot), null = neutral.
  final bool? gutSchlecht;
}

String _kmText(double km) => '${km.toStringAsFixed(km >= 100 ? 0 : 1).replaceAll('.', ',')} km';
String _stdText(int min) => '${hhmm(min)} Std.';

/// Die vier Kacheln (Überschuss, Sport, Ritte, Arbeitszeit) für [r], verglichen mit dem Zeitraum davor [v].
List<RbKachelDaten> rbKachelDaten(Rueckblick r, Rueckblick v, String Function(num v, {bool sign}) euro) {
  final vorWort = r.zeitraum.vorWort;
  return [
    RbKachelDaten(
      key: 'rb-finanzen',
      titel: 'Überschuss',
      wert: r.buchungen == 0 ? '–' : euro(r.ueberschuss, sign: true),
      gutSchlecht: r.buchungen == 0 ? null : r.ueberschuss >= 0,
      zeilen: [
        'Einnahmen ${euro(r.einnahmen)}',
        'Ausgaben ${euro(r.ausgaben)}',
        if (r.groessteAusgabeKat != null) 'Größter Posten: ${r.groessteAusgabeKat} (${euro(r.groessteAusgabe)})',
      ],
      vergleich: v.buchungen == 0 ? null : '$vorWort: ${euro(v.ueberschuss, sign: true)}',
    ),
    RbKachelDaten(
      key: 'rb-sport',
      titel: 'Sport',
      wert: '${r.sportEinheiten} ${r.sportEinheiten == 1 ? 'Einheit' : 'Einheiten'}',
      zeilen: [
        if (r.laeufe > 0) '${r.laeufe} ${r.laeufe == 1 ? 'Lauf' : 'Läufe'} · ${_kmText(r.laufKm)}',
        if (r.laufKm > 0 && r.laufSek > 0) 'Ø ${paceText(r.laufSek / r.laufKm)}',
        if (r.krafttage > 0) '${r.krafttage} ${r.krafttage == 1 ? 'Krafttag' : 'Krafttage'}',
        if (r.andere > 0) '${r.andere} × anderer Sport',
        if (r.sportSek > 0) '${_stdText(r.sportSek ~/ 60)} Training',
        if (r.zeitraum.jahr && r.sporttage.isNotEmpty) '${r.sporttage.length} ${r.sporttage.length == 1 ? 'Sporttag' : 'Sporttage'}',
        if (r.sportEinheiten == 0) 'Keine Einheit eingetragen',
      ],
      vergleich: '$vorWort: ${v.sportEinheiten} ${v.sportEinheiten == 1 ? 'Einheit' : 'Einheiten'}',
    ),
    RbKachelDaten(
      key: 'rb-reiten',
      titel: 'Ritte',
      wert: '${r.ritte}',
      zeilen: [
        if (r.reitMin > 0) '${_stdText(r.reitMin)} im Sattel',
        for (final e in (r.pferde.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).take(3)) '${e.key}: ${e.value} ×',
        if (r.pferde.length > 3) 'und ${r.pferde.length - 3} weitere',
        if (r.ritte == 0) 'Kein Ritt eingetragen',
      ],
      vergleich: '$vorWort: ${v.ritte}',
    ),
    RbKachelDaten(
      key: 'rb-arbeit',
      titel: 'Arbeitszeit',
      wert: r.arbeitDa ? hhmm(r.istMin) : '–',
      zeilen: r.arbeitDa
          ? [
              'Soll ${hhmm(r.sollMin)}',
              'Saldo ${hhmm(r.saldoMin, sign: true)}',
              '${r.arbeitstage} ${r.arbeitstage == 1 ? 'Arbeitstag' : 'Arbeitstage'}',
            ]
          : const ['Arbeit ist noch nicht eingerichtet'],
      gutSchlecht: r.arbeitDa ? r.saldoMin >= 0 : null,
      vergleich: v.arbeitDa ? '$vorWort: ${hhmm(v.istMin)}' : null,
    ),
  ];
}

/// Kurze Monatsnamen für die Jahrestabelle.
const rbMonateKurz = ['Jan.', 'Feb.', 'März', 'Apr.', 'Mai', 'Juni', 'Juli', 'Aug.', 'Sep.', 'Okt.', 'Nov.', 'Dez.'];
