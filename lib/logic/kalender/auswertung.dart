import '../../data/db.dart';
import 'day.dart';
import 'termin.dart';

/// Eine Zeile der Terminauswertung: je Kategorie Anzahl, Stunden und ganztägige Tage.
class AuswertungZeile {
  const AuswertungZeile(this.name, this.count, this.hours, this.allDayDays);
  final String name;
  final int count;

  /// Dauer der Termine mit Uhrzeit.
  final double hours;

  /// Tage, die ganztägige Termine im Zeitraum überdecken.
  final int allDayDays;
}

const ohneKategorie = 'Ohne Kategorie';

/// Zählt die Termine (Serien aufgelöst), die zwischen [from] und [to] beginnen, je Kategorie.
/// Kategorien, die nicht in die Auswertung sollen („inStats“ aus), fehlen. Sortiert nach Stunden,
/// dann nach Anzahl; Termine ohne Kategorie stehen zuletzt.
List<AuswertungZeile> terminAuswertung(Iterable<Termin> all, Map<String, CalCategory> cats, Day from, Day to) {
  final count = <String, int>{};
  final minutes = <String, int>{};
  final days = <String, int>{};
  for (final t in termineBetween(all, from, to)) {
    if (t.firstDay.isBefore(from) || t.firstDay.isAfter(to)) continue;
    final c = t.categoryId == null ? null : cats[t.categoryId!];
    if (c != null && !c.inStats) continue;
    final name = c?.name ?? ohneKategorie;
    count[name] = (count[name] ?? 0) + 1;
    if (t.allDay) {
      final last = t.lastDay.isAfter(to) ? to : t.lastDay;
      days[name] = (days[name] ?? 0) + t.firstDay.daysUntil(last) + 1;
    } else {
      minutes[name] = (minutes[name] ?? 0) + t.end.difference(t.start).inMinutes;
    }
  }
  final rows = [
    for (final n in count.keys) AuswertungZeile(n, count[n]!, (minutes[n] ?? 0) / 60, days[n] ?? 0),
  ]..sort((a, b) {
      if ((a.name == ohneKategorie) != (b.name == ohneKategorie)) return a.name == ohneKategorie ? 1 : -1;
      final h = b.hours.compareTo(a.hours);
      if (h != 0) return h;
      final c = b.count.compareTo(a.count);
      return c != 0 ? c : a.name.compareTo(b.name);
    });
  return rows;
}

/// „12,5“ für 12,5 Stunden.
String stundenText(double h) => h.toStringAsFixed(h == h.roundToDouble() ? 0 : 1).replaceAll('.', ',');

String hhmm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

String deDate(Day d) => '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
