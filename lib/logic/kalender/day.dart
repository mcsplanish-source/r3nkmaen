/// Übernommen aus Kal3nder (lib/domain/day.dart), unverändert.
/// Ein Kalendertag ohne Uhrzeit und ohne Zeitzone.
///
/// Intern als UTC-Mitternacht gespeichert, damit Sommer-/Winterzeit
/// beim Rechnen mit Tagen keine Rolle spielt.
class Day implements Comparable<Day> {
  Day(int year, int month, int day) : _utc = DateTime.utc(year, month, day);

  Day._(this._utc);

  factory Day.fromDateTime(DateTime dt) => Day(dt.year, dt.month, dt.day);

  factory Day.today() => Day.fromDateTime(DateTime.now());

  /// Liest `JJJJ-MM-TT`.
  factory Day.parse(String iso) {
    final parts = iso.split('-');
    if (parts.length != 3) {
      throw FormatException('Ungültiges Datum: $iso');
    }
    return Day(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
  }

  final DateTime _utc;

  int get year => _utc.year;
  int get month => _utc.month;
  int get day => _utc.day;

  /// 1 = Montag … 7 = Sonntag.
  int get weekday => _utc.weekday;

  /// 0 für den 1. Januar.
  int get dayOfYear => _utc.difference(DateTime.utc(year)).inDays;

  /// Tage seit dem 01.01.1970.
  int get epochDay => _utc.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

  bool get isLeapYear => isLeap(year);

  Day addDays(int days) => Day._(_utc.add(Duration(days: days)));

  /// Erster Tag des Monats, [months] Monate weiter (auch negativ).
  Day addMonths(int months) => Day(year, month + months, 1);

  Day get firstOfMonth => Day(year, month, 1);

  int daysUntil(Day other) => other.epochDay - epochDay;

  /// Lokale Uhrzeit an diesem Tag, z. B. Schichtbeginn.
  DateTime atMinute(int minuteOfDay) =>
      DateTime(year, month, day, 0, minuteOfDay);

  bool isBefore(Day other) => compareTo(other) < 0;
  bool isAfter(Day other) => compareTo(other) > 0;

  String toIso() =>
      '${year.toString().padLeft(4, '0')}-${_two(month)}-${_two(day)}';

  /// Deutsches Kurzformat `TT.MM.JJJJ`.
  String toGerman() => '${_two(day)}.${_two(month)}.$year';

  static String _two(int v) => v.toString().padLeft(2, '0');

  static bool isLeap(int year) =>
      (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;

  static int daysInMonth(int year, int month) =>
      DateTime.utc(year, month + 1, 0).day;

  @override
  int compareTo(Day other) => _utc.compareTo(other._utc);

  @override
  bool operator ==(Object other) => other is Day && other._utc == _utc;

  @override
  int get hashCode => _utc.hashCode;

  @override
  String toString() => toIso();
}

/// Kalenderwoche nach ISO 8601 (Woche beginnt Montag, KW 1 enthält den
/// ersten Donnerstag des Jahres).
({int year, int week}) isoWeek(Day d) {
  final thursday = d.addDays(4 - d.weekday);
  final week = thursday.dayOfYear ~/ 7 + 1;
  return (year: thursday.year, week: week);
}

/// Alle Tage, die in der Monatsansicht angezeigt werden: volle Wochen von
/// Montag bis Sonntag, die den Monat abdecken.
List<Day> monthGridDays(int year, int month) {
  final first = Day(year, month, 1);
  final start = first.addDays(-(first.weekday - 1));
  final last = Day(year, month, Day.daysInMonth(year, month));
  final end = last.addDays(7 - last.weekday);
  final count = start.daysUntil(end) + 1;
  return [for (var i = 0; i < count; i++) start.addDays(i)];
}
