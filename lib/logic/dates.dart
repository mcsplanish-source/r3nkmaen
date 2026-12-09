/// Kalendertag-Rechnung unabhängig von der Sommerzeit.
///
/// `DateTime(...)` ist Ortszeit: Zwischen zwei Mitternächten über die
/// Sommerzeit-Umstellung liegen 23 oder 25 Stunden. `difference().inDays`
/// zählt dann einen Tag zu wenig, `add(Duration(days: n))` kann auf 23:00 Uhr
/// des Vortags landen. Darum hier immer über UTC-Kalendertage rechnen.
library;

/// Anzahl Kalendertage von [a] bis [b] (Uhrzeit wird ignoriert).
int daysBetween(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// Kalendertag [n] Tage nach [d] (Mitternacht Ortszeit).
DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

/// ISO-Kalenderwoche.
int isoWeekOf(DateTime d) {
  final thursday = addDays(d, 4 - d.weekday);
  return daysBetween(DateTime(thursday.year, 1, 1), thursday) ~/ 7 + 1;
}
