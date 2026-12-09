import '../data/db.dart';

/// Geschätztes Maximum (Epley): Gewicht × (1 + Wiederholungen ÷ 30). Nur mit Gewicht und
/// mindestens einer Wiederholung; bei einer Wiederholung ist es das Gewicht selbst.
double? estimatedMax(double? kg, int? reps) {
  if (kg == null || kg <= 0 || reps == null || reps < 1) return null;
  return reps == 1 ? kg : kg * (1 + reps / 30);
}

class ExerciseDay {
  ExerciseDay(this.date);
  final String date;
  double bestKg = 0, e1rm = 0, volume = 0;
  int sets = 0;
}

class ExerciseStats {
  ExerciseStats(this.days, this.bestKg, this.bestKgDate, this.bestE1rm);
  final List<ExerciseDay> days; // alt → neu
  final double bestKg;
  final String? bestKgDate;
  final double bestE1rm;
}

ExerciseStats exerciseStats(Iterable<SportSet> all, String exercise) {
  final byDate = <String, ExerciseDay>{};
  var best = 0.0, bestE = 0.0;
  String? bestDate;
  for (final s in all) {
    if (s.deleted || s.exercise != exercise) continue;
    final d = byDate.putIfAbsent(s.date, () => ExerciseDay(s.date));
    d.sets++;
    final kg = s.kg ?? 0, reps = s.reps ?? 0;
    d.volume += kg * reps;
    if (reps >= 1 && kg > d.bestKg) d.bestKg = kg;
    final e = estimatedMax(s.kg, s.reps) ?? 0;
    if (e > d.e1rm) d.e1rm = e;
  }
  final days = byDate.values.toList()..sort((a, b) => a.date.compareTo(b.date));
  for (final d in days) {
    if (d.bestKg > best) {
      best = d.bestKg;
      bestDate = d.date;
    }
    if (d.e1rm > bestE) bestE = d.e1rm;
  }
  return ExerciseStats(days, best, bestDate, bestE);
}

/// Höchstes bisher geschafftes Gewicht (mit mindestens 1 Wiederholung) einer Übung vor einem Satz.
double bestKgBefore(Iterable<SportSet> all, String exercise, {String? exceptId}) {
  var best = 0.0;
  for (final s in all) {
    if (s.deleted || s.id == exceptId || s.exercise != exercise) continue;
    if ((s.reps ?? 0) >= 1 && (s.kg ?? 0) > best) best = s.kg!;
  }
  return best;
}
