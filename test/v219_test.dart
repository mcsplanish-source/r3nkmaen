import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/kalender_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/logic/kalender/day.dart';
import 'package:eigene_app/logic/kalender/ics.dart';
import 'package:eigene_app/logic/kalender/ics_files.dart';
import 'package:eigene_app/logic/kalender/recurrence.dart';
import 'package:flutter_test/flutter_test.dart';

// Alle Daten in diesen Tests sind erfunden.

const _ics = '''BEGIN:VCALENDAR
X-WR-CALNAME:Testkalender
BEGIN:VEVENT
UID:einzel-1
SUMMARY:Probe\\, mit Komma
LOCATION:Raum 1
DESCRIPTION:Zeile eins\\nZeile zwei
DTSTART:20270312T093000
DTEND:20270312T103000
END:VEVENT
BEGIN:VEVENT
UID:ganztag-1
SUMMARY:Ausflug
DTSTART;VALUE=DATE:20270320
DTEND;VALUE=DATE:20270323
END:VEVENT
BEGIN:VEVENT
UID:serie-1
SUMMARY:Wochentreff
DTSTART:20270301T180000
DTEND:20270301T190000
RRULE:FREQ=WEEKLY;COUNT=4
EXDATE:20270308T180000
END:VEVENT
BEGIN:VEVENT
UID:serie-2
SUMMARY:Erster Montag
DTSTART:20270104T200000
DTEND:20270104T210000
RRULE:FREQ=MONTHLY;BYDAY=1MO;UNTIL=20270430T000000Z
END:VEVENT
BEGIN:VEVENT
UID:abgesagt-1
SUMMARY:Abgesagt
DTSTART:20270401T100000
DTEND:20270401T110000
STATUS:CANCELLED
END:VEVENT
END:VCALENDAR
''';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('ICS lesen: Einzeltermin, ganztägig, Serie, aufgelöste Serie, abgesagt', () {
    final r = parseIcs(_ics, horizon: Day(2027, 12, 31));
    expect(r.calendarName, 'Testkalender');
    expect(r.cancelled, 1);
    expect(r.recurringSeries, 2);
    expect(r.expandedSeries, 1);

    final one = r.appointments.firstWhere((a) => a.id == 'ics:einzel-1');
    expect(one.title, 'Probe, mit Komma');
    expect(one.note, 'Zeile eins\nZeile zwei');
    expect(one.start, DateTime(2027, 3, 12, 9, 30));
    expect(one.end, DateTime(2027, 3, 12, 10, 30));

    final all = r.appointments.firstWhere((a) => a.id == 'ics:ganztag-1');
    expect(all.allDay, isTrue);
    expect(all.firstDay, Day(2027, 3, 20));
    expect(all.lastDay, Day(2027, 3, 22)); // DTEND ist exklusiv

    final s = r.appointments.firstWhere((a) => a.id == 'ics:serie-1');
    expect(s.recurrence!.freq, RecurrenceFreq.weekly);
    expect(s.recurrence!.until, Day(2027, 3, 22)); // 4 Termine ab 01.03.
    expect(s.exdates, {Day(2027, 3, 8)});

    // „jeden ersten Montag“ wird in Einzeltermine aufgelöst: 04.01., 01.02., 01.03., 05.04.
    final firstMondays = r.appointments.where((a) => a.id.startsWith('ics:serie-2:')).map((a) => a.firstDay).toList();
    expect(firstMondays, [Day(2027, 1, 4), Day(2027, 2, 1), Day(2027, 3, 1), Day(2027, 4, 5)]);
    expect(r.appointments.any((a) => a.title == 'Abgesagt'), isFalse);
  });

  test('ZIP mit mehreren .ics-Dateien und Fehler bei fremden Dateien', () {
    final zip = Archive()
      ..addFile(ArchiveFile.bytes('Takeout/Kalender/privat.ics', utf8.encode(_ics)))
      ..addFile(ArchiveFile.bytes('Takeout/readme.txt', utf8.encode('x')));
    final bytes = Uint8List.fromList(ZipEncoder().encode(zip));
    final sources = readIcsSources(bytes);
    expect(sources.map((s) => s.name), ['privat']);
    expect(() => readIcsSources(Uint8List.fromList(utf8.encode('kein Kalender'))), throwsFormatException);
  });

  test('Import: zweimal importieren legt nichts doppelt an, Gelöschtes bleibt gelöscht', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    addTearDown(db.close);
    final items = parseIcs(_ics, horizon: Day(2027, 12, 31)).appointments;

    final first = await repo.importTermine(items, categoryId: 'kat-privat');
    expect(first.added, items.length);
    expect(first.updated + first.unchanged + first.skippedDeleted, 0);
    expect((await repo.termine()).length, items.length);
    expect((await repo.termine()).every((t) => t.categoryId == 'kat-privat'), isTrue);

    final second = await repo.importTermine(items, categoryId: 'kat-familie');
    expect(second.unchanged, items.length);
    expect(second.added, 0);

    // Kategorie ändern, Titel in der Quelle ändern: Kategorie bleibt, Titel wird aktualisiert.
    final changed = [for (final a in items) a.id == 'ics:einzel-1' ? a.copyWith(title: 'Neuer Titel') : a];
    final third = await repo.importTermine(changed);
    expect(third.updated, 1);
    final one = (await repo.termin('ics:einzel-1'))!;
    expect(one.title, 'Neuer Titel');
    expect(one.categoryId, 'kat-privat');

    // Gelöscht bleibt gelöscht.
    await repo.deleteTermin('ics:einzel-1');
    final fourth = await repo.importTermine(items);
    expect(fourth.skippedDeleted, 1);
    expect(await repo.termin('ics:einzel-1'), isNull);
  });

  test('Import: aufgelöste Einzeltermine werden durch die spätere Serie ersetzt', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    addTearDown(db.close);
    final alt = parseIcs(_ics, horizon: Day(2027, 12, 31)).appointments;
    // Älterer Import: die Wochenserie als Einzeltermine
    final einzel = [
      for (final d in [Day(2027, 3, 1), Day(2027, 3, 15)])
        alt.firstWhere((a) => a.id == 'ics:serie-1').copyWith(
            id: 'ics:serie-1:${d.toIso()}', recurrence: () => null, exdates: const {}),
    ];
    await repo.importTermine(einzel);
    expect((await repo.termine()).length, 2);
    await repo.importTermine(alt.where((a) => a.id == 'ics:serie-1').toList());
    final ids = (await repo.termine()).map((t) => t.id).toList();
    expect(ids, ['ics:serie-1']);
  });
}
