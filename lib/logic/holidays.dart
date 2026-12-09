/// Eine Feiertagsregel: festes Datum oder Abstand zu Ostern, mit Gültigkeit von/bis Jahr.
class HolidayRule {
  const HolidayRule({
    required this.id,
    required this.name,
    this.easter = false,
    this.month = 1,
    this.day = 1,
    this.offset = 0,
    this.sollfrei = true,
    this.show = true,
    this.fromYear,
    this.toYear,
  });
  final String id, name;

  /// true: [offset] Tage zu Ostersonntag, sonst festes Datum [month]/[day].
  final bool easter;
  final int month, day, offset;

  /// Arbeit: Soll entfällt an diesem Tag.
  final bool sollfrei;

  /// In den Kalendern (Start, Reiten, Gesamtkalender) als Feiertag zeigen.
  final bool show;
  final int? fromYear, toYear;

  bool activeIn(int year) => (fromYear == null || year >= fromYear!) && (toYear == null || year <= toYear!);

  DateTime? dateIn(int year) {
    if (!activeIn(year)) return null;
    if (easter) {
      final e = Holidays.easterSunday(year);
      return DateTime(e.year, e.month, e.day + offset);
    }
    final d = DateTime(year, month, day);
    return d.month == month ? d : null; // 29.02. in Nicht-Schaltjahren entfällt
  }

  HolidayRule copyWith({String? name, bool? easter, int? month, int? day, int? offset, bool? sollfrei, bool? show, int? fromYear, int? toYear, bool clearFrom = false, bool clearTo = false, String? id}) =>
      HolidayRule(
        id: id ?? this.id,
        name: name ?? this.name,
        easter: easter ?? this.easter,
        month: month ?? this.month,
        day: day ?? this.day,
        offset: offset ?? this.offset,
        sollfrei: sollfrei ?? this.sollfrei,
        show: show ?? this.show,
        fromYear: clearFrom ? null : (fromYear ?? this.fromYear),
        toYear: clearTo ? null : (toYear ?? this.toYear),
      );
}

/// Vorbelegung: bundesweite gesetzliche Feiertage plus 24.12. und 31.12. (nur Soll-frei).
/// Landesfeiertage (z. B. Fronleichnam, Allerheiligen) ergänzt man unter Arbeit → Dienste & Einstellungen → Feiertage.
const defaultHolidayRules = <HolidayRule>[
  HolidayRule(id: 'ft-neujahr', name: 'Neujahr', month: 1, day: 1),
  HolidayRule(id: 'ft-karfreitag', name: 'Karfreitag', easter: true, offset: -2),
  HolidayRule(id: 'ft-ostermontag', name: 'Ostermontag', easter: true, offset: 1),
  HolidayRule(id: 'ft-maifeiertag', name: 'Tag der Arbeit', month: 5, day: 1),
  HolidayRule(id: 'ft-himmelfahrt', name: 'Christi Himmelfahrt', easter: true, offset: 39),
  HolidayRule(id: 'ft-pfingstmontag', name: 'Pfingstmontag', easter: true, offset: 50),
  HolidayRule(id: 'ft-einheit', name: 'Tag der Deutschen Einheit', month: 10, day: 3),
  HolidayRule(id: 'ft-weihnacht1', name: '1. Weihnachtstag', month: 12, day: 25),
  HolidayRule(id: 'ft-weihnacht2', name: '2. Weihnachtstag', month: 12, day: 26),
  HolidayRule(id: 'ft-heiligabend', name: 'Heiligabend (Soll-frei)', month: 12, day: 24, show: false),
  HolidayRule(id: 'ft-silvester', name: 'Silvester (Soll-frei)', month: 12, day: 31, show: false),
];

/// Feiertage eines Regelsatzes, je Jahr berechnet und zwischengespeichert.
class HolidayCalendar {
  HolidayCalendar(this.rules);
  HolidayCalendar.standard() : rules = defaultHolidayRules;
  final List<HolidayRule> rules;
  final _all = <int, Map<DateTime, HolidayRule>>{};
  final _shown = <int, Map<DateTime, String>>{};

  /// Alle Tage mit Regel (auch nur Soll-frei). Bei zwei Regeln am selben Tag gewinnt die mit Soll-frei.
  Map<DateTime, HolidayRule> all(int year) => _all.putIfAbsent(year, () {
        final m = <DateTime, HolidayRule>{};
        for (final r in rules) {
          final d = r.dateIn(year);
          if (d == null) continue;
          final old = m[d];
          if (old == null || (r.sollfrei && !old.sollfrei) || (r.show && !old.show && r.sollfrei == old.sollfrei)) m[d] = r;
        }
        return m;
      });

  /// Feiertage zum Anzeigen in Kalendern.
  Map<DateTime, String> forYear(int year) => _shown.putIfAbsent(year, () => {
        for (final e in all(year).entries)
          if (e.value.show) e.key: e.value.name,
      });

  String? shownName(DateTime d) => forYear(d.year)[DateTime(d.year, d.month, d.day)];
  HolidayRule? ruleOn(DateTime d) => all(d.year)[DateTime(d.year, d.month, d.day)];
}

/// Feiertage; die Regeln sind einstellbar (Arbeit → Dienste & Einstellungen → Feiertage).
class Holidays {
  Holidays._();

  static DateTime easterSunday(int year) {
    final a = year % 19;
    final b = year ~/ 100;
    final c = year % 100;
    final d = b ~/ 4;
    final e = b % 4;
    final f = (b + 8) ~/ 25;
    final g = (b - f + 1) ~/ 3;
    final h = (19 * a + b - d - g + 15) % 30;
    final i = c ~/ 4;
    final k = c % 4;
    final l = (32 + 2 * e + 2 * i - h - k) % 7;
    final m = (a + 11 * h + 22 * l) ~/ 451;
    final month = (h + l - 7 * m + 114) ~/ 31;
    final day = ((h + l - 7 * m + 114) % 31) + 1;
    return DateTime(year, month, day);
  }

  /// Aktueller Regelsatz (Vorbelegung, bis die App die eigenen Regeln geladen hat).
  static HolidayCalendar calendar = HolidayCalendar.standard();

  static void configure(List<HolidayRule> rules) => calendar = HolidayCalendar(rules);

  /// Alle Feiertage eines Jahres zum Anzeigen, Schlüssel = Datum ohne Uhrzeit.
  static Map<DateTime, String> forYear(int year) => calendar.forYear(year);

  /// Name des Feiertags oder null.
  static String? nameOf(DateTime date) => calendar.shownName(date);
}
