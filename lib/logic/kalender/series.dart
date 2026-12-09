import 'day.dart';
import 'termin.dart';

/// Übernommen aus Kal3nder (lib/domain/series.dart).
///
/// Worauf sich eine Änderung an einem Serientermin bezieht.
enum SeriesScope {
  only('Nur dieser Termin'),
  following('Dieser und alle folgenden'),
  all('Alle Termine der Serie');

  const SeriesScope(this.label);
  final String label;
}

/// Ergebnis einer Änderung: zu speichernde und zu löschende Termine.
class SeriesChange {
  const SeriesChange({this.save = const [], this.delete = const []});

  final List<Termin> save;
  final List<Termin> delete;
}

Day _dayBefore(Day d) => d.addDays(-1);

/// Löscht aus der Serie [master] den Termin am Tag [occurrence].
SeriesChange deleteInSeries(Termin master, Day occurrence, SeriesScope scope) {
  final r = master.recurrence;
  if (r == null || scope == SeriesScope.all) return SeriesChange(delete: [master]);
  if (scope == SeriesScope.only) {
    return SeriesChange(save: [master.copyWith(exdates: {...master.exdates, occurrence})]);
  }
  // dieser und alle folgenden
  if (!occurrence.isAfter(master.firstDay)) return SeriesChange(delete: [master]);
  return SeriesChange(save: [
    master.copyWith(recurrence: () => r.copyWith(until: () => _dayBefore(occurrence))),
  ]);
}

/// Wendet die Änderung [edited] (ein Termin, der am Tag [occurrence] stattfindet; Zeiten ggf. geändert,
/// [Termin.recurrence] ist die gewünschte neue Regel) auf die Serie [master] an.
/// [newId] liefert die Kennung für neu entstehende Termine.
SeriesChange editInSeries(
  Termin master,
  Termin edited,
  Day occurrence,
  SeriesScope scope,
  String Function() newId,
) {
  if (master.recurrence == null) return SeriesChange(save: [edited.copyWith(id: master.id)]);

  switch (scope) {
    case SeriesScope.only:
      return SeriesChange(save: [
        master.copyWith(exdates: {...master.exdates, occurrence}),
        edited.copyWith(id: newId(), recurrence: () => null, exdates: const {}),
      ]);

    case SeriesScope.all:
      // Verschiebt der Nutzer den Termin um n Tage, verschiebt sich die ganze Serie um n Tage.
      final shift = occurrence.daysUntil(edited.firstDay);
      final newFirst = master.firstDay.addDays(shift);
      final start = DateTime(newFirst.year, newFirst.month, newFirst.day, edited.start.hour, edited.start.minute);
      final endDay = newFirst.addDays(edited.spanDays);
      final end = edited.allDay ? DateTime(endDay.year, endDay.month, endDay.day) : start.add(edited.end.difference(edited.start));
      return SeriesChange(save: [
        edited.copyWith(
          id: master.id,
          start: start,
          end: end,
          exdates: {for (final d in master.exdates) d.addDays(shift)},
        ),
      ]);

    case SeriesScope.following:
      if (!occurrence.isAfter(master.firstDay)) {
        return editInSeries(master, edited, occurrence, SeriesScope.all, newId);
      }
      final oldRule = master.recurrence!;
      final head = master.copyWith(
        recurrence: () => oldRule.copyWith(until: () => _dayBefore(occurrence)),
        exdates: {for (final d in master.exdates) if (d.isBefore(occurrence)) d},
      );
      final tail = edited.copyWith(
        id: newId(),
        exdates: {for (final d in master.exdates) if (!d.isBefore(occurrence)) d},
      );
      return SeriesChange(save: [head, tail]);
  }
}
