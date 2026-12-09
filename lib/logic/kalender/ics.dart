// Übernommen aus Kal3nder (lib/domain/ics.dart); Appointment heißt hier Termin.
import 'day.dart';
import 'termin.dart';
import 'recurrence.dart';

/// Ergebnis beim Lesen einer .ics-Datei (iCalendar, z. B. Export aus Google Kalender).
class IcsResult {
  IcsResult({
    required this.appointments,
    this.calendarName = '',
    this.recurringSeries = 0,
    this.expandedSeries = 0,
    this.partialSeries = 0,
    this.foreignZones = const {},
    this.cancelled = 0,
  });

  /// Termine, bereit zum Einfügen (Kategorie noch leer). Die ID ist aus der
  /// Google-Kennung abgeleitet, damit ein erneuter Abgleich keine Dubletten erzeugt.
  final List<Termin> appointments;
  final String calendarName;

  /// Wiederkehrende Serien insgesamt; die meisten werden als Serientermin übernommen.
  final int recurringSeries;

  /// Davon Serien mit besonderen Regeln, die in Einzeltermine aufgelöst wurden (bis zwei Jahre voraus).
  final int expandedSeries;

  /// Serien mit Regeln, die nicht vollständig unterstützt werden (nur die unterstützten Termine sind enthalten).
  final int partialSeries;

  /// Zeitzonen außer Europa, die nicht umgerechnet wurden.
  final Set<String> foreignZones;
  final int cancelled;

  Day? get firstDay => appointments.isEmpty ? null : appointments.map((a) => a.firstDay).reduce((a, b) => a.isBefore(b) ? a : b);
  Day? get lastDay => appointments.isEmpty ? null : appointments.map((a) => a.lastDay).reduce((a, b) => a.isAfter(b) ? a : b);
}

class _Prop {
  _Prop(this.name, this.params, this.value);
  final String name;
  final Map<String, String> params;
  final String value;
}

class _When {
  _When(this.y, this.m, this.d, this.h, this.min, {required this.dateOnly, required this.utc, this.tzid});
  final int y, m, d, h, min;
  final bool dateOnly;
  final bool utc;
  final String? tzid;

  DateTime get local => utc ? DateTime.utc(y, m, d, h, min).toLocal() : DateTime(y, m, d, h, min);
  Day get day => Day(y, m, d);
}

class _Event {
  String uid = '';
  String title = '';
  String location = '';
  String note = '';
  _When? start;
  _When? end;
  String? rrule;
  final exdates = <String>{};
  final exdateDays = <Day>{};
  _When? recurrenceId;
  bool cancelled = false;
}

String _unescape(String s) => s
    .replaceAll(r'\n', '\n')
    .replaceAll(r'\N', '\n')
    .replaceAll(r'\,', ',')
    .replaceAll(r'\;', ';')
    .replaceAll(r'\\', r'\');

List<String> _unfold(String text) {
  final out = <String>[];
  for (final raw in text.replaceAll('\r\n', '\n').replaceAll('\r', '\n').split('\n')) {
    if (raw.isEmpty) continue;
    if ((raw.startsWith(' ') || raw.startsWith('\t')) && out.isNotEmpty) {
      out[out.length - 1] += raw.substring(1);
    } else {
      out.add(raw);
    }
  }
  return out;
}

_Prop? _parseLine(String line) {
  var inQuote = false;
  var colon = -1;
  for (var i = 0; i < line.length; i++) {
    final c = line[i];
    if (c == '"') inQuote = !inQuote;
    if (c == ':' && !inQuote) {
      colon = i;
      break;
    }
  }
  if (colon < 0) return null;
  final head = line.substring(0, colon).split(';');
  final params = <String, String>{};
  for (final p in head.skip(1)) {
    final eq = p.indexOf('=');
    if (eq > 0) params[p.substring(0, eq).toUpperCase()] = p.substring(eq + 1).replaceAll('"', '');
  }
  return _Prop(head.first.toUpperCase(), params, line.substring(colon + 1));
}

_When? _parseWhen(String value, Map<String, String> params) {
  final v = value.trim();
  final m = RegExp(r'^(\d{4})(\d{2})(\d{2})(?:T(\d{2})(\d{2})(\d{2})?(Z)?)?$').firstMatch(v);
  if (m == null) return null;
  final dateOnly = m.group(4) == null || params['VALUE'] == 'DATE';
  return _When(
    int.parse(m.group(1)!),
    int.parse(m.group(2)!),
    int.parse(m.group(3)!),
    dateOnly ? 0 : int.parse(m.group(4)!),
    dateOnly ? 0 : int.parse(m.group(5)!),
    dateOnly: dateOnly,
    utc: m.group(7) != null && !dateOnly,
    tzid: params['TZID'],
  );
}

String _key(_When w) => w.dateOnly ? '${w.y}${w.m}${w.d}' : '${w.local.millisecondsSinceEpoch}';

const _weekdayCodes = {'MO': 1, 'TU': 2, 'WE': 3, 'TH': 4, 'FR': 5, 'SA': 6, 'SU': 7};

/// Liest .ics-Text. Wiederkehrende Termine (RRULE) werden bis [horizon] (Standard:
/// zwei Jahre ab heute) in Einzeltermine aufgelöst.
IcsResult parseIcs(String text, {Day? horizon}) {
  final limit = horizon ?? Day.today().addDays(730);
  final events = <_Event>[];
  var calName = '';
  _Event? cur;
  for (final line in _unfold(text)) {
    final p = _parseLine(line);
    if (p == null) continue;
    if (p.name == 'BEGIN' && p.value.toUpperCase() == 'VEVENT') {
      cur = _Event();
      continue;
    }
    if (p.name == 'END' && p.value.toUpperCase() == 'VEVENT') {
      if (cur != null && cur.start != null) events.add(cur);
      cur = null;
      continue;
    }
    if (cur == null) {
      if (p.name == 'X-WR-CALNAME') calName = _unescape(p.value);
      continue;
    }
    switch (p.name) {
      case 'UID':
        cur.uid = p.value.trim();
      case 'SUMMARY':
        cur.title = _unescape(p.value).trim();
      case 'LOCATION':
        cur.location = _unescape(p.value).trim();
      case 'DESCRIPTION':
        cur.note = _unescape(p.value).trim();
      case 'DTSTART':
        cur.start = _parseWhen(p.value, p.params);
      case 'DTEND':
        cur.end = _parseWhen(p.value, p.params);
      case 'RRULE':
        cur.rrule = p.value.trim();
      case 'EXDATE':
        for (final part in p.value.split(',')) {
          final w = _parseWhen(part, p.params);
          if (w != null) {
            cur.exdates.add(_key(w));
            cur.exdateDays.add(w.day);
          }
        }
      case 'RECURRENCE-ID':
        cur.recurrenceId = _parseWhen(p.value, p.params);
      case 'STATUS':
        cur.cancelled = p.value.trim().toUpperCase() == 'CANCELLED';
    }
  }

  final byId = <String, Termin>{};
  final removed = <String>{};
  var series = 0, expanded = 0, partial = 0, cancelled = 0;
  final zones = <String>{};

  String idFor(_Event e, _When occurrence, {required bool recurring}) {
    final uid = e.uid.isEmpty ? '${e.title}|${_key(e.start!)}' : e.uid;
    return recurring ? 'ics:$uid:${_key(occurrence)}' : 'ics:$uid';
  }

  Termin build(_Event e, String id, DateTime start, DateTime end, bool allDay) => Termin(
        id: id,
        title: e.title.isEmpty ? '(ohne Titel)' : e.title,
        start: start,
        end: end,
        allDay: allDay,
        location: e.location,
        note: e.note,
      );

  // Reihenfolge: erst Serien und Einzeltermine, dann Änderungen einzelner Termine.
  final masters = events.where((e) => e.recurrenceId == null);
  final overrides = events.where((e) => e.recurrenceId != null);

  for (final e in masters) {
    final s = e.start!;
    final tz = s.tzid;
    if (tz != null && !tz.startsWith('Europe/') && tz != 'UTC' && tz != 'GMT') zones.add(tz);
    final allDay = s.dateOnly;
    // Dauer in Minuten (Uhrzeit-Termine) bzw. in Tagen (ganztägig)
    int durMin = 0;
    int spanDays = 0;
    if (allDay) {
      final endDay = e.end?.day;
      spanDays = endDay == null ? 0 : (s.day.daysUntil(endDay) - 1).clamp(0, 10000);
    } else if (e.end != null && !e.end!.dateOnly) {
      durMin = e.end!.local.difference(s.local).inMinutes;
      if (durMin < 0) durMin = 0;
    }

    DateTime startAt(Day d) {
      if (allDay) return DateTime(d.year, d.month, d.day);
      final wall = s.utc ? DateTime.utc(d.year, d.month, d.day, s.h, s.min).toLocal() : DateTime(d.year, d.month, d.day, s.h, s.min);
      return wall;
    }

    DateTime endAt(Day d, DateTime st) {
      if (allDay) {
        final last = d.addDays(spanDays);
        return DateTime(last.year, last.month, last.day);
      }
      return st.add(Duration(minutes: durMin));
    }

    if (e.rrule == null) {
      if (e.cancelled) {
        cancelled++;
        continue;
      }
      final st = startAt(s.day);
      final id = idFor(e, s, recurring: false);
      byId[id] = build(e, id, st, endAt(s.day, st), allDay);
      continue;
    }

    series++;
    final rule = e.cancelled ? null : _supportedRule(e.rrule!, s.day);
    if (rule != null) {
      final id = idFor(e, s, recurring: false);
      final first = startAt(s.day);
      byId[id] = build(e, id, first, endAt(s.day, first), allDay)
          .copyWith(recurrence: () => rule, exdates: e.exdateDays);
      continue;
    }
    expanded++;
    final occurrences = _expand(e.rrule!, s.day, limit, onPartial: () => partial++);
    for (final day in occurrences) {
      final st = startAt(day);
      final occ = _When(day.year, day.month, day.day, s.h, s.min, dateOnly: allDay, utc: s.utc);
      if (e.exdates.contains(_key(occ))) continue;
      if (e.cancelled) continue;
      final id = idFor(e, occ, recurring: true);
      byId[id] = build(e, id, st, endAt(day, st), allDay);
    }
  }

  for (final e in overrides) {
    final r = e.recurrenceId!;
    final id = 'ics:${e.uid}:${_key(r)}';
    final masterId = 'ics:${e.uid}';
    final master = byId[masterId];
    if (master != null && master.isSeries) {
      byId[masterId] = master.copyWith(exdates: {...master.exdates, r.day});
    }
    if (e.cancelled) {
      removed.add(id);
      byId.remove(id);
      cancelled++;
      continue;
    }
    final s = e.start!;
    final allDay = s.dateOnly;
    DateTime st = allDay ? DateTime(s.y, s.m, s.d) : s.local;
    DateTime en;
    if (allDay) {
      final endDay = e.end?.day;
      final last = endDay == null ? s.day : s.day.addDays((s.day.daysUntil(endDay) - 1).clamp(0, 10000));
      en = DateTime(last.year, last.month, last.day);
    } else {
      en = e.end != null && !e.end!.dateOnly ? e.end!.local : st;
    }
    byId[id] = build(e, id, st, en, allDay);
  }

  final list = byId.values.toList()..sort((a, b) => a.start.compareTo(b.start));
  return IcsResult(
    appointments: list,
    calendarName: calName,
    recurringSeries: series,
    expandedSeries: expanded,
    partialSeries: partial,
    foreignZones: zones,
    cancelled: cancelled,
  );
}

/// Löst eine einfache Wiederholungsregel auf. Nicht unterstützte Teile rufen [onPartial] auf.
List<Day> _expand(String rule, Day start, Day limit, {required void Function() onPartial}) {
  final parts = <String, String>{};
  for (final kv in rule.split(';')) {
    final eq = kv.indexOf('=');
    if (eq > 0) parts[kv.substring(0, eq).toUpperCase()] = kv.substring(eq + 1);
  }
  final freq = parts['FREQ'];
  final interval = int.tryParse(parts['INTERVAL'] ?? '') ?? 1;
  final count = int.tryParse(parts['COUNT'] ?? '');
  Day? until;
  final u = parts['UNTIL'];
  if (u != null) {
    final m = RegExp(r'^(\d{4})(\d{2})(\d{2})').firstMatch(u);
    if (m != null) until = Day(int.parse(m.group(1)!), int.parse(m.group(2)!), int.parse(m.group(3)!));
  }
  var end = limit;
  if (until != null && until.isBefore(end)) end = until;
  if (parts.containsKey('BYSETPOS') || parts.containsKey('BYWEEKNO') || parts.containsKey('BYYEARDAY')) onPartial();

  // BYDAY: optionale Ordnungszahl, z. B. 1MO oder -1FR
  final byDay = <({int? nth, int weekday})>[];
  for (final t in (parts['BYDAY'] ?? '').split(',')) {
    final m = RegExp(r'^([+-]?\d+)?(MO|TU|WE|TH|FR|SA|SU)$').firstMatch(t.trim());
    if (m != null) byDay.add((nth: m.group(1) == null ? null : int.parse(m.group(1)!), weekday: _weekdayCodes[m.group(2)!]!));
  }
  final byMonthDay = [for (final t in (parts['BYMONTHDAY'] ?? '').split(',')) if (int.tryParse(t) != null) int.parse(t)];

  final out = <Day>[];
  var produced = 0;
  bool take(Day d) {
    if (d.isBefore(start)) return true;
    produced++;
    if (count != null && produced > count) return false;
    if (d.isAfter(end)) return false;
    out.add(d);
    return out.length < 5000;
  }

  switch (freq) {
    case 'DAILY':
      for (var k = 0;; k++) {
        if (!take(start.addDays(k * interval))) break;
      }
    case 'WEEKLY':
      final days = byDay.isEmpty ? [start.weekday] : (byDay.map((b) => b.weekday).toList()..sort());
      final week0 = start.addDays(-(start.weekday - 1));
      var stop = false;
      for (var k = 0; !stop; k++) {
        final monday = week0.addDays(7 * k * interval);
        for (final wd in days) {
          if (!take(monday.addDays(wd - 1))) {
            stop = true;
            break;
          }
        }
      }
    case 'MONTHLY':
      var stop = false;
      for (var k = 0; !stop; k++) {
        final first = Day(start.year, start.month + k * interval, 1);
        final dim = Day.daysInMonth(first.year, first.month);
        final candidates = <Day>[];
        if (byDay.isNotEmpty) {
          for (final b in byDay) {
            if (b.nth == null) {
              for (var d = 1; d <= dim; d++) {
                final c = Day(first.year, first.month, d);
                if (c.weekday == b.weekday) candidates.add(c);
              }
            } else if (b.nth! > 0) {
              final offset = (b.weekday - first.weekday + 7) % 7;
              final d = 1 + offset + 7 * (b.nth! - 1);
              if (d <= dim) candidates.add(Day(first.year, first.month, d));
            } else {
              final lastD = Day(first.year, first.month, dim);
              final offset = (lastD.weekday - b.weekday + 7) % 7;
              final d = dim - offset + 7 * (b.nth! + 1);
              if (d >= 1) candidates.add(Day(first.year, first.month, d));
            }
          }
        } else {
          for (final md in (byMonthDay.isEmpty ? [start.day] : byMonthDay)) {
            final d = md > 0 ? md : dim + md + 1;
            if (d >= 1 && d <= dim) candidates.add(Day(first.year, first.month, d));
          }
        }
        candidates.sort((a, b) => a.compareTo(b));
        for (final c in candidates) {
          if (!take(c)) {
            stop = true;
            break;
          }
        }
        if (!stop && first.isAfter(end)) break;
      }
    case 'YEARLY':
      for (var k = 0;; k++) {
        final y = start.year + k * interval;
        if (start.month == 2 && start.day == 29 && !Day.isLeap(y)) {
          if (Day(y, 1, 1).isAfter(end)) break;
          continue;
        }
        if (!take(Day(y, start.month, start.day))) break;
      }
    default:
      onPartial();
      out.add(start);
  }
  return out;
}

/// Übersetzt eine Google-/iCalendar-Regel in eine Serie, wenn sie einfach genug ist; sonst `null`.
Recurrence? _supportedRule(String rule, Day start) {
  final parts = <String, String>{};
  for (final kv in rule.split(';')) {
    final eq = kv.indexOf('=');
    if (eq > 0) parts[kv.substring(0, eq).toUpperCase()] = kv.substring(eq + 1);
  }
  const unsupported = ['BYSETPOS', 'BYWEEKNO', 'BYYEARDAY', 'BYHOUR', 'BYMINUTE', 'BYSECOND'];
  if (unsupported.any(parts.containsKey)) return null;
  final freq = switch (parts['FREQ']) {
    'DAILY' => RecurrenceFreq.daily,
    'WEEKLY' => RecurrenceFreq.weekly,
    'MONTHLY' => RecurrenceFreq.monthly,
    'YEARLY' => RecurrenceFreq.yearly,
    _ => null,
  };
  if (freq == null) return null;
  final interval = int.tryParse(parts['INTERVAL'] ?? '1') ?? 1;
  if (interval < 1 || interval > 99) return null;

  var weekdays = <int>{};
  final byDay = parts['BYDAY'];
  if (byDay != null) {
    if (freq != RecurrenceFreq.weekly) return null;
    for (final t in byDay.split(',')) {
      final wd = _weekdayCodes[t.trim()];
      if (wd == null) return null; // z. B. 1MO (jeden ersten Montag)
      weekdays.add(wd);
    }
  }
  final byMonthDay = parts['BYMONTHDAY'];
  if (byMonthDay != null) {
    if (freq != RecurrenceFreq.monthly || byMonthDay.trim() != '${start.day}') return null;
  }
  final byMonth = parts['BYMONTH'];
  if (byMonth != null) {
    if (freq != RecurrenceFreq.yearly || byMonth.trim() != '${start.month}') return null;
  }
  if (weekdays.length == 1 && weekdays.first == start.weekday) weekdays = {};

  Day? until;
  final u = parts['UNTIL'];
  if (u != null) {
    final m = RegExp(r'^(\d{4})(\d{2})(\d{2})').firstMatch(u);
    if (m == null) return null;
    until = Day(int.parse(m.group(1)!), int.parse(m.group(2)!), int.parse(m.group(3)!));
  }
  final count = int.tryParse(parts['COUNT'] ?? '');
  var r = Recurrence(freq: freq, interval: interval, weekdays: weekdays, until: until);
  if (count != null) {
    // Anzahl in ein Enddatum umrechnen: der count-te Termin ist der letzte.
    final days = <Day>[];
    var d = start;
    final guard = start.addDays(366 * 100);
    while (days.length < count && !d.isAfter(guard)) {
      if (r.occursOn(start, d)) days.add(d);
      d = d.addDays(1);
    }
    if (days.isEmpty) return null;
    r = r.copyWith(until: () => days.last);
  }
  return r;
}
