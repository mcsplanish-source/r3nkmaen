import '../data/db.dart';

/// Auswertung Sport wie im Excel-Blatt „Sportanalyse“.

String paceText(num secPerKm) {
  final s = secPerKm.round();
  return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')} min/km';
}

String durText(int sec) {
  final h = sec ~/ 3600, m = (sec % 3600) ~/ 60, s = sec % 60;
  return '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
}

class SportMonth {
  int runs = 0, runSec = 0, hrN = 0, hrSum = 0;
  double runKm = 0;
  int kraftDays = 0, sets = 0, reps = 0;
  double volume = 0;
  int rides = 0, rideMin = 0;
  double rideCost = 0;
  int others = 0, otherSec = 0;
  double otherKm = 0, otherCost = 0;
  int sportDays = 0, dienstsport = 0;

  int get units => runs + kraftDays + rides + others;
  int get seconds => runSec + rideMin * 60 + otherSec;
  double? get avgPace => runKm > 0 ? runSec / runKm : null;
  int? get avgHr => hrN == 0 ? null : (hrSum / hrN).round();
}

class ExerciseStat {
  int sets = 0, reps = 0;
  double maxKg = 0, volume = 0;
}

class CountSum {
  int n = 0, sec = 0;
  double km = 0;
}

class SportYear {
  SportYear(this.year) : months = List.generate(12, (_) => SportMonth());
  final int year;
  final List<SportMonth> months;
  double longestRun = 0;
  double? fastestPace; // Sekunden je km
  final shoes = <String, CountSum>{};
  final kinds = <String, CountSum>{};
  final exercises = <String, ExerciseStat>{};
  final otherSports = <String, CountSum>{};
  final rideKinds = <String, CountSum>{};

  int sum(int Function(SportMonth) f) => months.fold(0, (a, m) => a + f(m));
  double sumD(double Function(SportMonth) f) => months.fold(0.0, (a, m) => a + f(m));

  int get units => sum((m) => m.units);
  int get seconds => sum((m) => m.seconds);
  int get sportDays => sum((m) => m.sportDays);
  int get runs => sum((m) => m.runs);
  double get runKm => sumD((m) => m.runKm);
  int get runSec => sum((m) => m.runSec);
  int get kraftDays => sum((m) => m.kraftDays);
  int get sets => sum((m) => m.sets);
  int get reps => sum((m) => m.reps);
  double get volume => sumD((m) => m.volume);
  int get rides => sum((m) => m.rides);
  int get rideMin => sum((m) => m.rideMin);
  double get rideCost => sumD((m) => m.rideCost);
  int get others => sum((m) => m.others);
  int get dienstsport => sum((m) => m.dienstsport);
  double? get avgPace => runKm > 0 ? runSec / runKm : null;
  int? get avgHr {
    final n = sum((m) => m.hrN);
    return n == 0 ? null : (sum((m) => m.hrSum) / n).round();
  }
}

int _month(String d) => int.parse(d.substring(5, 7)) - 1;

SportYear computeSport(
  int year, {
  required List<SportRun> runs,
  required List<SportSet> sets,
  required List<SportOtherData> others,
  required List<Ride> rides,
  Set<String> dienstsportDays = const {},
}) {
  final y = SportYear(year);
  final p = '$year-';
  final days = List.generate(12, (_) => <String>{});
  for (final r in runs) {
    if (r.deleted || !r.date.startsWith(p)) continue;
    final m = y.months[_month(r.date)];
    m.runs++;
    m.runSec += r.seconds ?? 0;
    m.runKm += r.km ?? 0;
    if (r.pulseAvg != null) {
      m.hrN++;
      m.hrSum += r.pulseAvg!;
    }
    days[_month(r.date)].add(r.date);
    if ((r.km ?? 0) > y.longestRun) y.longestRun = r.km!;
    if ((r.km ?? 0) > 0 && (r.seconds ?? 0) > 0) {
      final pace = r.seconds! / r.km!;
      if (y.fastestPace == null || pace < y.fastestPace!) y.fastestPace = pace;
    }
    final k = y.kinds.putIfAbsent((r.kind ?? '–').trim(), CountSum.new);
    k.n++;
    k.sec += r.seconds ?? 0;
    k.km += r.km ?? 0;
    final sh = (r.shoes ?? '').trim();
    if (sh.isNotEmpty) {
      final c = y.shoes.putIfAbsent(sh, CountSum.new);
      c.n++;
      c.km += r.km ?? 0;
      c.sec += r.seconds ?? 0;
    }
  }
  final kraftDays = List.generate(12, (_) => <String>{});
  for (final s in sets) {
    if (s.deleted || !s.date.startsWith(p)) continue;
    final mi = _month(s.date);
    final m = y.months[mi];
    m.sets++;
    m.reps += s.reps ?? 0;
    final vol = (s.kg ?? 0) * (s.reps ?? 0);
    m.volume += vol;
    kraftDays[mi].add(s.date);
    days[mi].add(s.date);
    final e = y.exercises.putIfAbsent(s.exercise, ExerciseStat.new);
    e.sets++;
    e.reps += s.reps ?? 0;
    e.volume += vol;
    if ((s.kg ?? 0) > e.maxKg) e.maxKg = s.kg!;
  }
  for (var i = 0; i < 12; i++) {
    y.months[i].kraftDays = kraftDays[i].length;
  }
  for (final r in rides) {
    if (r.deleted || !r.date.startsWith(p)) continue;
    final mi = _month(r.date);
    final m = y.months[mi];
    m.rides++;
    m.rideMin += r.minutes ?? 0;
    m.rideCost += r.cost ?? 0;
    days[mi].add(r.date);
    final k = y.rideKinds.putIfAbsent((r.kind ?? '–').trim(), CountSum.new);
    k.n++;
    k.sec += (r.minutes ?? 0) * 60;
  }
  for (final o in others) {
    if (o.deleted || !o.date.startsWith(p)) continue;
    final mi = _month(o.date);
    final m = y.months[mi];
    m.others++;
    m.otherSec += o.seconds ?? 0;
    m.otherKm += o.km ?? 0;
    m.otherCost += o.cost ?? 0;
    days[mi].add(o.date);
    final c = y.otherSports.putIfAbsent(o.sport.trim(), CountSum.new);
    c.n++;
    c.sec += o.seconds ?? 0;
    c.km += o.km ?? 0;
  }
  for (final d in dienstsportDays) {
    if (d.startsWith(p)) y.months[_month(d)].dienstsport++;
  }
  for (var i = 0; i < 12; i++) {
    y.months[i].sportDays = days[i].length;
  }
  return y;
}

/// „1:39:52“, „54:45“ (Minuten:Sekunden) oder „45“ (Minuten) → Sekunden.
int? parseDur(String s) {
  final t = s.trim();
  if (t.isEmpty) return null;
  final parts = t.split(':');
  if (parts.length == 1) {
    final d = double.tryParse(t.replaceAll(',', '.'));
    return d == null ? null : (d * 60).round();
  }
  final n = [for (final p in parts) int.tryParse(p)];
  if (n.contains(null) || parts.length > 3) return null;
  return parts.length == 3 ? n[0]! * 3600 + n[1]! * 60 + n[2]! : n[0]! * 60 + n[1]!;
}
