/// Rhythmus einer wiederkehrenden Buchung.
enum RecEvery { monthly, quarterly, yearly, weeks }

const recEveryLabels = {
  RecEvery.monthly: 'monatlich',
  RecEvery.quarterly: 'vierteljährlich',
  RecEvery.yearly: 'jährlich',
  RecEvery.weeks: 'alle X Wochen',
};

/// Die Termine einer Vorlage zwischen [from] und [to] (beide einschließlich).
/// Monatliche Rhythmen behalten den Tag des Starts; gibt es ihn im Monat nicht
/// (z. B. der 31.), gilt der letzte Tag des Monats.
List<DateTime> recOccurrences({
  required DateTime start,
  DateTime? end,
  required RecEvery every,
  int weeks = 1,
  required DateTime from,
  required DateTime to,
}) {
  final out = <DateTime>[];
  final last = end != null && end.isBefore(to) ? end : to;
  DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
  final s = day(start);
  if (every == RecEvery.weeks) {
    final step = (weeks < 1 ? 1 : weeks) * 7;
    for (var d = s; !d.isAfter(last); d = DateTime(d.year, d.month, d.day + step)) {
      if (!d.isBefore(from)) out.add(d);
    }
    return out;
  }
  final stepMonths = switch (every) {
    RecEvery.monthly => 1,
    RecEvery.quarterly => 3,
    _ => 12,
  };
  for (var k = 0;; k++) {
    final m0 = s.month - 1 + k * stepMonths;
    final y = s.year + m0 ~/ 12;
    final m = m0 % 12 + 1;
    final dim = DateTime(y, m + 1, 0).day;
    final d = DateTime(y, m, s.day > dim ? dim : s.day);
    if (d.isAfter(last)) break;
    if (!d.isBefore(from)) out.add(d);
    if (k > 2000) break;
  }
  return out;
}
