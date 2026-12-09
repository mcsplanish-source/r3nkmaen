import 'day.dart';

enum RecurrenceFreq {
  daily('daily'),
  weekly('weekly'),
  monthly('monthly'),
  yearly('yearly');

  const RecurrenceFreq(this.key);

  final String key;

  static RecurrenceFreq fromKey(String key) =>
      values.firstWhere((f) => f.key == key, orElse: () => RecurrenceFreq.weekly);
}

/// Übernommen aus Kal3nder (lib/domain/recurrence.dart).
///
/// Wiederholungsregel eines Serientermins. Der erste Termin ist der Beginn des Termins selbst.
class Recurrence {
  const Recurrence({
    required this.freq,
    this.interval = 1,
    this.weekdays = const {},
    this.until,
  });

  final RecurrenceFreq freq;

  /// Alle [interval] Tage/Wochen/Monate/Jahre.
  final int interval;

  /// Nur wöchentlich: Wochentage (1 = Montag … 7 = Sonntag). Leer = Wochentag des Beginns.
  final Set<int> weekdays;

  /// Letzter Tag, an dem noch ein Termin beginnen darf; `null` = unbegrenzt.
  final Day? until;

  Recurrence copyWith({RecurrenceFreq? freq, int? interval, Set<int>? weekdays, Day? Function()? until}) => Recurrence(
        freq: freq ?? this.freq,
        interval: interval ?? this.interval,
        weekdays: weekdays ?? this.weekdays,
        until: until != null ? until() : this.until,
      );

  /// Beginnt an [d] ein Termin der Serie, die am Tag [start] beginnt?
  bool occursOn(Day start, Day d) {
    if (d.isBefore(start)) return false;
    final u = until;
    if (u != null && d.isAfter(u)) return false;
    final n = interval < 1 ? 1 : interval;
    switch (freq) {
      case RecurrenceFreq.daily:
        return start.daysUntil(d) % n == 0;
      case RecurrenceFreq.weekly:
        final days = weekdays.isEmpty ? {start.weekday} : weekdays;
        if (!days.contains(d.weekday)) return false;
        final w0 = start.addDays(-(start.weekday - 1));
        final w1 = d.addDays(-(d.weekday - 1));
        return (w0.daysUntil(w1) ~/ 7) % n == 0;
      case RecurrenceFreq.monthly:
        if (d.day != start.day) return false;
        final months = (d.year - start.year) * 12 + d.month - start.month;
        return months % n == 0;
      case RecurrenceFreq.yearly:
        if (d.day != start.day || d.month != start.month) return false;
        return (d.year - start.year) % n == 0;
    }
  }

  /// Alle Starttage zwischen [from] und [to] (einschließlich).
  List<Day> occurrencesBetween(Day start, Day from, Day to) {
    final out = <Day>[];
    var d = from.isBefore(start) ? start : from;
    var end = to;
    if (until != null && until!.isBefore(end)) end = until!;
    for (; !d.isAfter(end); d = d.addDays(1)) {
      if (occursOn(start, d)) out.add(d);
    }
    return out;
  }

  Map<String, Object?> toJson() => {
        'freq': freq.key,
        'interval': interval,
        'weekdays': (weekdays.toList()..sort()),
        'until': until?.toIso(),
      };

  static Recurrence? fromJson(Object? raw) {
    if (raw is! Map) return null;
    return Recurrence(
      freq: RecurrenceFreq.fromKey('${raw['freq']}'),
      interval: (raw['interval'] as num?)?.toInt() ?? 1,
      weekdays: {for (final w in (raw['weekdays'] as List? ?? const [])) (w as num).toInt()},
      until: raw['until'] == null ? null : Day.parse('${raw['until']}'),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Recurrence &&
      other.freq == freq &&
      other.interval == interval &&
      other.until == until &&
      other.weekdays.length == weekdays.length &&
      other.weekdays.containsAll(weekdays);

  @override
  int get hashCode => Object.hash(freq, interval, until, weekdays.length);
}
