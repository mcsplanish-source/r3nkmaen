import 'dart:convert';

import 'day.dart';
import 'recurrence.dart';

/// Ein Termin (übernommen aus Kal3nder, dort „Appointment“). Zeiten sind lokale
/// Uhrzeiten ohne Zeitzone. Bei Serien sind Beginn und Ende die des ersten Termins.
class Termin {
  const Termin({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    this.allDay = false,
    this.categoryId,
    this.location = '',
    this.note = '',
    this.recurrence,
    this.exdates = const {},
    this.reminder,
  });

  final String id;
  final String title;
  final DateTime start;

  /// Ende; bei ganztägigen Terminen der letzte Tag (00:00).
  final DateTime end;
  final bool allDay;
  final String? categoryId;
  final String location;
  final String note;

  /// Wiederholungsregel; `null` bei Einzelterminen.
  final Recurrence? recurrence;

  /// Ausgenommene Termine einer Serie (Starttage).
  final Set<Day> exdates;

  /// Eigene Erinnerung (gespeicherter Text, siehe ErinnerungWahl); `null` = Standard laut Einstellungen.
  final String? reminder;

  bool get isSeries => recurrence != null;

  Day get firstDay => Day.fromDateTime(start);

  /// Letzter Tag, an dem der Termin noch läuft. Ein Termin, der genau um
  /// 00:00 endet, gehört nicht mehr zum Folgetag.
  Day get lastDay {
    if (allDay) return Day.fromDateTime(end);
    final e = end.isAfter(start) && end.hour == 0 && end.minute == 0 ? end.subtract(const Duration(minutes: 1)) : end;
    return Day.fromDateTime(e);
  }

  /// Tage, die ein einzelner Termin der Serie überdeckt, minus 1.
  int get spanDays {
    final n = firstDay.daysUntil(lastDay);
    return n < 0 ? 0 : n;
  }

  /// Gilt für einen einzelnen Termin bzw. eine einzelne Ausprägung einer Serie.
  bool occursOn(Day d) => !d.isBefore(firstDay) && !d.isAfter(lastDay);

  /// Der Termin der Serie, der am Tag [day] beginnt (gleiche ID, Uhrzeit und Dauer).
  Termin instanceOn(Day day) {
    final shift = firstDay.daysUntil(day);
    if (shift == 0) return this;
    final s = DateTime(day.year, day.month, day.day, start.hour, start.minute);
    final DateTime e;
    if (allDay) {
      final d = Day.fromDateTime(end).addDays(shift);
      e = DateTime(d.year, d.month, d.day);
    } else {
      e = s.add(end.difference(start));
    }
    return copyWith(start: s, end: e);
  }

  Termin copyWith({
    String? id,
    String? title,
    DateTime? start,
    DateTime? end,
    bool? allDay,
    String? Function()? categoryId,
    String? location,
    String? note,
    Recurrence? Function()? recurrence,
    Set<Day>? exdates,
    String? Function()? reminder,
  }) =>
      Termin(
        id: id ?? this.id,
        title: title ?? this.title,
        start: start ?? this.start,
        end: end ?? this.end,
        allDay: allDay ?? this.allDay,
        categoryId: categoryId != null ? categoryId() : this.categoryId,
        location: location ?? this.location,
        note: note ?? this.note,
        recurrence: recurrence != null ? recurrence() : this.recurrence,
        exdates: exdates ?? this.exdates,
        reminder: reminder != null ? reminder() : this.reminder,
      );

  // ------------------------------------------------------------ Speicherformat

  /// „JJJJ-MM-TTTHH:MM“, ohne Sekunden und Zeitzone.
  static String stamp(DateTime t) =>
      '${Day.fromDateTime(t).toIso()}T${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  static DateTime parseStamp(String s) => DateTime.parse(s.length == 10 ? '${s}T00:00' : s);

  static String? recurrenceJson(Recurrence? r) => r == null ? null : jsonEncode(r.toJson());

  static Recurrence? recurrenceFrom(String? json) =>
      json == null || json.isEmpty ? null : Recurrence.fromJson(jsonDecode(json));

  static String? exdatesJson(Termin t) => t.recurrence == null || t.exdates.isEmpty
      ? null
      : jsonEncode([for (final d in t.exdates.toList()..sort()) d.toIso()]);

  static Set<Day> exdatesFrom(String? json) => json == null || json.isEmpty
      ? const {}
      : {for (final s in (jsonDecode(json) as List)) Day.parse('$s')};
}

/// Alle Termine (Serien aufgelöst), die zwischen [from] und [to] (einschließlich) stattfinden,
/// nach Beginn sortiert. Mehrtägige Termine erscheinen auch, wenn sie vor [from] beginnen.
List<Termin> termineBetween(Iterable<Termin> all, Day from, Day to) {
  final out = <Termin>[];
  for (final a in all) {
    final r = a.recurrence;
    if (r == null) {
      if (!a.firstDay.isAfter(to) && !a.lastDay.isBefore(from)) out.add(a);
      continue;
    }
    for (final d in r.occurrencesBetween(a.firstDay, from.addDays(-a.spanDays), to)) {
      if (a.exdates.contains(d)) continue;
      out.add(a.instanceOn(d));
    }
  }
  out.sort((x, y) {
    final c = x.start.compareTo(y.start);
    if (c != 0) return c;
    if (x.allDay != y.allDay) return x.allDay ? -1 : 1;
    return x.title.compareTo(y.title);
  });
  return out;
}

/// Termine je Tag (ISO-Datum) für den Zeitraum; mehrtägige Termine stehen an jedem ihrer Tage.
Map<String, List<Termin>> termineByDay(Iterable<Termin> all, Day from, Day to) {
  final map = <String, List<Termin>>{};
  for (final t in termineBetween(all, from, to)) {
    var d = t.firstDay.isBefore(from) ? from : t.firstDay;
    final last = t.lastDay.isAfter(to) ? to : t.lastDay;
    for (; !d.isAfter(last); d = d.addDays(1)) {
      map.putIfAbsent(d.toIso(), () => []).add(t);
    }
  }
  return map;
}

const _wd = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

/// Uhrzeit für Listen: „ganztägig“, „09:00–10:30“ oder bei mehrtägigen Terminen mit Datum.
String terminZeit(Termin t, {Day? on}) {
  String hm(DateTime x) => '${x.hour.toString().padLeft(2, '0')}:${x.minute.toString().padLeft(2, '0')}';
  if (t.allDay) {
    return t.spanDays == 0 ? 'ganztägig' : 'ganztägig bis ${t.lastDay.toGerman().substring(0, 6)}';
  }
  if (t.spanDays == 0) return '${hm(t.start)}–${hm(t.end)}';
  if (on != null && on != t.firstDay) {
    return on == t.lastDay ? 'bis ${hm(t.end)}' : 'ganztägig (läuft weiter)';
  }
  return '${hm(t.start)}–${t.lastDay.toGerman().substring(0, 6)} ${hm(t.end)}';
}

/// Beschreibung einer Serienregel, z. B. „alle 2 Wochen Mo, Do bis 31.12.2027“.
String recurrenceLabel(Recurrence r, Day start) {
  final n = r.interval < 1 ? 1 : r.interval;
  final String base;
  switch (r.freq) {
    case RecurrenceFreq.daily:
      base = n == 1 ? 'täglich' : 'alle $n Tage';
    case RecurrenceFreq.weekly:
      final days = (r.weekdays.isEmpty ? {start.weekday} : r.weekdays).toList()..sort();
      base = '${n == 1 ? 'wöchentlich' : 'alle $n Wochen'} ${days.map((d) => _wd[d - 1]).join(', ')}';
    case RecurrenceFreq.monthly:
      base = '${n == 1 ? 'monatlich' : 'alle $n Monate'} am ${start.day}.';
    case RecurrenceFreq.yearly:
      base = '${n == 1 ? 'jährlich' : 'alle $n Jahre'} am ${start.day}.${start.month}.';
  }
  return r.until == null ? base : '$base bis ${r.until!.toGerman()}';
}
