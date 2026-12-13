import '../data/db.dart';

/// Filter für die Sportlisten (seit 2.12.0): Jahr, Monat und je Bereich weitere Felder.
class SportFilter {
  const SportFilter({this.year, this.month, this.kind, this.kmFrom, this.kmTo, this.exercise, this.state});

  final int? year;
  final int? month; // 1–12
  final String? kind; // Laufen: Einheit
  final double? kmFrom; // Laufen: Strecke von (einschließlich)
  final double? kmTo; // Laufen: Strecke bis (einschließlich)
  final String? exercise; // Krafttraining: Übung (Teil des Namens genügt)
  final String? state; // erledigt, geplant, ausgefallen (null = alle)

  bool get isEmpty =>
      year == null && month == null && kind == null && kmFrom == null && kmTo == null && state == null && (exercise ?? '').trim().isEmpty;

  SportFilter copyWith({
    int? Function()? year,
    int? Function()? month,
    String? Function()? kind,
    double? Function()? kmFrom,
    double? Function()? kmTo,
    String? Function()? exercise,
    String? Function()? state,
  }) =>
      SportFilter(
        year: year == null ? this.year : year(),
        month: month == null ? this.month : month(),
        kind: kind == null ? this.kind : kind(),
        kmFrom: kmFrom == null ? this.kmFrom : kmFrom(),
        kmTo: kmTo == null ? this.kmTo : kmTo(),
        exercise: exercise == null ? this.exercise : exercise(),
        state: state == null ? this.state : state(),
      );

  /// Datum JJJJ-MM-TT im gewählten Jahr/Monat?
  bool dateOk(String date) {
    if (year != null && !date.startsWith('$year')) return false;
    if (month != null) {
      final m = date.length >= 7 ? int.tryParse(date.substring(5, 7)) : null;
      if (m != month) return false;
    }
    return true;
  }

  bool run(SportRun r) {
    if (!dateOk(r.date)) return false;
    if (state != null && r.state != state) return false;
    if (kind != null && (r.kind ?? '').trim().toLowerCase() != kind!.trim().toLowerCase()) return false;
    if (kmFrom != null && (r.km == null || r.km! < kmFrom! - 1e-9)) return false;
    if (kmTo != null && (r.km == null || r.km! > kmTo! + 1e-9)) return false;
    return true;
  }

  bool other(SportOtherData r) => dateOk(r.date) && (state == null || r.state == state);

  /// Passt der Satz zur eingegebenen Übung (Groß-/Kleinschreibung egal, Teil genügt)?
  bool exerciseOk(SportSet s) {
    final q = (exercise ?? '').trim().toLowerCase();
    return q.isEmpty || s.exercise.toLowerCase().contains(q);
  }
}

/// Krafttage (Datum → Sätze, neueste zuerst), gefiltert nach Jahr/Monat und Übung.
/// Mit Übung bleiben nur Tage, die diese Übung enthalten; [StrengthDay.matching] enthält
/// dann nur die Sätze dieser Übung, [StrengthDay.all] alle Sätze des Tages.
List<StrengthDay> strengthDays(Iterable<SportSet> sets, SportFilter f) {
  final byDay = <String, List<SportSet>>{};
  for (final s in sets) {
    if (s.deleted || !f.dateOk(s.date) || (f.state != null && s.state != f.state)) continue;
    byDay.putIfAbsent(s.date, () => []).add(s);
  }
  final days = byDay.keys.toList()..sort((a, b) => b.compareTo(a));
  final out = <StrengthDay>[];
  for (final d in days) {
    final all = byDay[d]!
      ..sort((a, b) => ((a.ord ?? 0) * 1000 + (a.setNo ?? 0)).compareTo((b.ord ?? 0) * 1000 + (b.setNo ?? 0)));
    final hit = [for (final s in all) if (f.exerciseOk(s)) s];
    if (hit.isEmpty) continue;
    out.add(StrengthDay(d, all, hit));
  }
  return out;
}

class StrengthDay {
  const StrengthDay(this.date, this.all, this.matching);
  final String date;
  final List<SportSet> all;
  final List<SportSet> matching;
}
