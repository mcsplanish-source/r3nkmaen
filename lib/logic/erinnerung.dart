import '../data/db.dart';
import 'erinnerung_wahl.dart';
import 'kalender/day.dart';
import 'kalender/termin.dart';
import 'work.dart';

/// Eine Erinnerung, die das Handy zu einer festen Zeit anzeigt.
class Erinnerung {
  const Erinnerung({required this.key, required this.at, required this.title, required this.text});

  /// Stabile Kennung (Termin, Tag, Art), damit eine Änderung die alte Erinnerung ersetzt.
  final String key;
  final DateTime at;
  final String title;
  final String text;

  Map<String, Object> toMap() => {
        'key': key,
        'at': at.millisecondsSinceEpoch,
        'title': title,
        'text': text,
      };
}

/// Voreinstellungen: Uhrzeit für Erinnerungen an ganze Tage, Vorlauf bei Terminen mit Uhrzeit.
const erinnerungMorgenMinute = 8 * 60;
const erinnerungVorlaufStandard = 30;
const erinnerungTageVoraus = 21;
const erinnerungMaximal = 90;

/// Voreinstellungen für „Abend vorher“ (20:00 Uhr) und Ruhezeiten (22:00 bis 7:00 Uhr), in Minuten ab Mitternacht.
const erinnerungAbendStandard = 20 * 60;
const ruhezeitVonStandard = 22 * 60;
const ruhezeitBisStandard = 7 * 60;

/// Zeitraum am Tag (auch über Mitternacht), in dem keine Erinnerung erscheinen soll.
/// Eine Erinnerung, die hineinfällt, kommt erst am Ende der Ruhezeit.
class Ruhezeit {
  const Ruhezeit({required this.vonMin, required this.bisMin});

  /// Beginn und Ende in Minuten ab Mitternacht. Sind beide gleich, gibt es keine Ruhezeit.
  final int vonMin;
  final int bisMin;

  bool get leer => vonMin == bisMin;

  bool enthaelt(DateTime t) {
    if (leer) return false;
    final m = t.hour * 60 + t.minute;
    return vonMin < bisMin ? (m >= vonMin && m < bisMin) : (m >= vonMin || m < bisMin);
  }

  /// Der Zeitpunkt selbst, wenn er außerhalb liegt; sonst das Ende der Ruhezeit.
  DateTime verschiebe(DateTime t) {
    if (!enthaelt(t)) return t;
    final m = t.hour * 60 + t.minute;
    final folgetag = vonMin > bisMin && m >= vonMin;
    return DateTime(t.year, t.month, t.day + (folgetag ? 1 : 0), 0, bisMin);
  }
}

String _hhmm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

String _datum(Day d) => '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.';

const _wochentage = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

/// „Heute“, „Morgen“ oder „Am Mi, 03.06.“, je nachdem, wie weit der Termin nach der Erinnerung liegt.
String _wann(Day erinnerung, Day termin) {
  final n = erinnerung.daysUntil(termin);
  if (n <= 0) return 'Heute';
  if (n == 1) return 'Morgen';
  return 'Am ${_wochentage[termin.weekday - 1]}, ${_datum(termin)}';
}

String _faellig(Day d, int tageVorher) =>
    tageVorher == 1 ? 'morgen' : 'am ${_wochentage[d.weekday - 1]}, ${_datum(d)}';

/// Berechnet die Erinnerungen für die nächsten Tage:
/// - Termine mit Uhrzeit: [vorlaufMin] Minuten vorher,
///   es sei denn, der Termin bzw. die Aufgabe hat eine eigene Erinnerung (siehe [ErinnerungWahl]) oder „keine“,
/// - ganztägige Termine und fällige Aufgaben: am Tag um 8:00 Uhr,
/// - TÜV/HU: sieben Tage vorher und am Fälligkeitstag um 8:00 Uhr.
/// - Abend vorher (wenn [abendMin] gesetzt ist): am Vorabend um diese Uhrzeit eine Übersicht
///   über den nächsten Tag (Dienst, Termine, Aufgaben, TÜV/HU); nötig dafür ist [dienstAm].
/// Fällt eine Erinnerung in die [ruhe], kommt sie erst am Ende der Ruhezeit. Bei Terminen
/// mit Uhrzeit gilt das nur, solange sie dann noch vor dem Beginn kommt.
/// Vergangenes wird weggelassen, nämlich alles vor [seit] (sonst vor [now]);
/// mehr als [erinnerungMaximal] werden nicht geplant.
List<Erinnerung> planErinnerungen({
  required DateTime now,
  required Iterable<Termin> termine,
  required Iterable<Task> tasks,
  required Iterable<Vehicle> vehicles,
  int vorlaufMin = erinnerungVorlaufStandard,
  int tageVoraus = erinnerungTageVoraus,
  Ruhezeit? ruhe,
  int? abendMin,
  DayCalc Function(DateTime day)? dienstAm,
  DateTime? seit,
}) {
  final grenze = seit != null && seit.isBefore(now) ? seit : now;
  final heute = Day.fromDateTime(grenze);
  final bis = heute.addDays(tageVoraus);
  final out = <Erinnerung>[];
  void add(String key, DateTime at, String title, String text, {DateTime? spaetestens}) {
    if (ruhe != null && ruhe.enthaelt(at)) {
      final neu = ruhe.verschiebe(at);
      if (spaetestens == null || !neu.isAfter(spaetestens)) at = neu;
    }
    if (at.isAfter(grenze)) out.add(Erinnerung(key: key, at: at, title: title, text: text));
  }

  // Eigene Erinnerungen („2 Tage vorher“ usw.) können für Termine nach [bis] schon in den Zeitraum fallen.
  for (final t in termineBetween(termine, heute, bis.addDays(60))) {
    final tag = t.firstDay;
    if (tag.isBefore(heute)) continue;
    final wahl = ErinnerungWahl.parse(t.reminder);
    if (wahl is ErinnerungAus) continue;
    final eigen = wahl.zeit(t.start, ganztaegig: t.allDay);
    final DateTime at = eigen ?? (t.allDay ? tag.atMinute(erinnerungMorgenMinute) : t.start.subtract(Duration(minutes: vorlaufMin)));
    if (Day.fromDateTime(at).isAfter(bis)) continue;
    final ort = t.location.trim().isEmpty ? '' : ' · ${t.location.trim()}';
    final wann = _wann(Day.fromDateTime(at), tag);
    add('termin:${t.id}:${tag.toIso()}', at, t.title, t.allDay ? '$wann, ganztägig$ort' : '$wann um ${_hhmm(t.start)} Uhr$ort',
        spaetestens: t.allDay ? null : t.start);
  }
  for (final a in tasks) {
    final due = a.dueOn;
    if (a.deleted || a.status == 'erledigt' || due == null || due.isEmpty) continue;
    final d = _tryParse(due);
    if (d == null || d.isBefore(heute)) continue;
    final wahl = ErinnerungWahl.parse(a.reminder);
    if (wahl is ErinnerungAus) continue;
    final eigen = wahl.zeit(DateTime(d.year, d.month, d.day), ganztaegig: true);
    final at = eigen ?? d.atMinute(erinnerungMorgenMinute);
    if (Day.fromDateTime(at).isAfter(bis)) continue;
    final vorher = Day.fromDateTime(at).daysUntil(d);
    add('aufgabe:${a.id}', at, vorher > 0 ? 'Aufgabe fällig ${_faellig(d, vorher)}' : 'Aufgabe fällig', a.title);
  }
  for (final v in vehicles) {
    final due = v.tuvDue;
    if (v.deleted || due == null || due.isEmpty) continue;
    final d = _tryParse(due);
    if (d == null) continue;
    final vorher = d.addDays(-7);
    if (!vorher.isBefore(heute) && !vorher.isAfter(bis)) {
      add('tuev7:${v.id}', vorher.atMinute(erinnerungMorgenMinute), 'TÜV/HU in einer Woche', '${v.name}: fällig am ${_datum(d)}');
    }
    if (!d.isBefore(heute) && !d.isAfter(bis)) {
      add('tuev:${v.id}', d.atMinute(erinnerungMorgenMinute), 'TÜV/HU heute fällig', v.name);
    }
  }
  if (abendMin != null && dienstAm != null) {
    // Eine Übersicht je Tag, am Vorabend: Tage von [heute] + 1 bis [bis] + 1.
    final tage = widgetTage(
        now: grenze, termine: termine, tasks: tasks, vehicles: vehicles, dienstAm: dienstAm, tage: tageVoraus + 2);
    for (var i = 0; i <= tageVoraus; i++) {
      final morgen = heute.addDays(i + 1);
      final zeilen = tage[morgen.toIso()];
      if (zeilen == null || zeilen.isEmpty || (zeilen.length == 1 && zeilen.first == 'Frei')) continue;
      final titel = 'Vorschau ${_wochentage[morgen.weekday - 1]}, ${_datum(morgen)}';
      add('abend:${morgen.toIso()}', heute.addDays(i).atMinute(abendMin), titel, zeilen.join(' · '));
    }
  }
  out.sort((a, b) => a.at.compareTo(b.at));
  return out.length > erinnerungMaximal ? out.sublist(0, erinnerungMaximal) : out;
}

Day? _tryParse(String iso) {
  try {
    return Day.parse(iso);
  } catch (_) {
    return null;
  }
}

/// Zeilen für das Handy-Widget je Tag (ISO-Datum): Dienst, Termine, Aufgaben und Fristen.
/// [dienstAm] liefert die Berechnung des Dienstes für einen Tag (aus der Arbeitsplanung).
Map<String, List<String>> widgetTage({
  required DateTime now,
  required Iterable<Termin> termine,
  required Iterable<Task> tasks,
  required Iterable<Vehicle> vehicles,
  required DayCalc Function(DateTime day) dienstAm,
  int tage = 7,
}) {
  final heute = Day.fromDateTime(now);
  final bis = heute.addDays(tage - 1);
  final byDay = termineByDay(termine, heute, bis);
  final out = <String, List<String>>{};
  for (var i = 0; i < tage; i++) {
    final d = heute.addDays(i);
    final iso = d.toIso();
    final zeilen = <String>[];
    final c = dienstAm(DateTime(d.year, d.month, d.day));
    final hat = c.std > 0 || c.bucket != null;
    final feier = c.holiday;
    if (hat) {
      zeilen.add('Dienst: ${c.dienst}');
    } else if (feier != null && feier.isNotEmpty) {
      zeilen.add(feier);
    } else {
      zeilen.add('Frei');
    }
    final ts = [...(byDay[iso] ?? const <Termin>[])]..sort((a, b) {
        if (a.allDay != b.allDay) return a.allDay ? -1 : 1;
        return a.start.compareTo(b.start);
      });
    for (final t in ts) {
      final beginnt = t.firstDay == d;
      zeilen.add(t.allDay || !beginnt ? t.title : '${_hhmm(t.start)} ${t.title}');
    }
    for (final a in tasks) {
      if (!a.deleted && a.status != 'erledigt' && a.dueOn == iso) zeilen.add('Aufgabe: ${a.title}');
    }
    for (final v in vehicles) {
      if (!v.deleted && v.tuvDue == iso) zeilen.add('TÜV/HU: ${v.name}');
    }
    out[iso] = zeilen;
  }
  return out;
}
