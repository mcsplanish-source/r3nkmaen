/// Turnus wiederkehrender Aufgaben: Anzahl Monate je Turnus.
const repeatMonths = <String, int>{
  'monatlich': 1,
  'alle 2 Monate': 2,
  'vierteljährlich': 3,
  'halbjährlich': 6,
  'jährlich': 12,
};

/// Nächste Frist nach [from] (z. B. der bisherigen Frist), am Tag [day] des Monats
/// (kürzere Monate: letzter Tag). Liegt das Ergebnis nicht nach [after], wird weitergerückt.
DateTime nextDue(DateTime from, String repeat, {int? day, DateTime? after}) {
  final step = repeatMonths[repeat] ?? 1;
  var y = from.year, m = from.month;
  DateTime make() {
    final last = DateTime(y, m + 1, 0).day;
    final d = day ?? from.day;
    return DateTime(y, m, d > last ? last : d);
  }

  do {
    m += step;
    while (m > 12) {
      m -= 12;
      y++;
    }
  } while (after != null && !make().isAfter(after));
  return make();
}
