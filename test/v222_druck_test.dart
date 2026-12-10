import 'dart:io';

import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/export/kalender_pdf.dart';
import 'package:eigene_app/logic/kalender/auswertung.dart';
import 'package:eigene_app/logic/kalender/day.dart';
import 'package:eigene_app/logic/kalender/recurrence.dart';
import 'package:eigene_app/logic/kalender/termin.dart';
import 'package:flutter_test/flutter_test.dart';

// Alle Daten in diesen Tests sind erfunden.

CalCategory cat(String id, String name, {bool inStats = true}) => CalCategory(
    id: id, updatedAt: 0, updatedBy: '', deleted: false, createdAt: 0, origin: null, name: name, color: 0xFF2E7D32, inStats: inStats, sortOrder: 0);

Termin t(String id, String s, String e, {String? cat, bool allDay = false, Recurrence? rec}) => Termin(
    id: id, title: 'Termin $id', start: DateTime.parse(s), end: DateTime.parse(e), allDay: allDay, categoryId: cat, recurrence: rec, location: 'Ort $id');

void main() {
  final cats = {'a': cat('a', 'Arzt'), 'b': cat('b', 'Privat'), 'x': cat('x', 'Intern', inStats: false)};
  final termine = [
    t('1', '2026-03-02T09:00', '2026-03-02T10:30', cat: 'a'),
    t('2', '2026-03-03T09:00', '2026-03-03T09:30', cat: 'a'),
    t('3', '2026-03-10', '2026-03-12', cat: 'b', allDay: true),
    t('4', '2026-03-15T12:00', '2026-03-15T13:00'),
    t('5', '2026-03-16T12:00', '2026-03-16T13:00', cat: 'x'),
    t('6', '2026-03-02T18:00', '2026-03-02T19:00', cat: 'b', rec: const Recurrence(freq: RecurrenceFreq.weekly)),
  ];

  test('Terminauswertung je Kategorie', () {
    final r = terminAuswertung(termine, cats, Day(2026, 3, 1), Day(2026, 3, 31));
    final by = {for (final z in r) z.name: z};
    expect(by['Arzt']!.count, 2);
    expect(by['Arzt']!.hours, closeTo(2.0, 1e-9));
    expect(by['Privat']!.count, 1 + 5); // eine ganztägige Reise + 5 Montage der Serie
    expect(by['Privat']!.allDayDays, 3);
    expect(by['Privat']!.hours, closeTo(5.0, 1e-9));
    expect(by[ohneKategorie]!.count, 1);
    expect(by.containsKey('Intern'), isFalse); // nicht in der Auswertung
    expect(r.last.name, ohneKategorie);
    expect(stundenText(12.5), '12,5');
    expect(stundenText(3), '3');
  });

  test('Jahres-, Wochen- und Tagesdruck erzeugen ein PDF', () async {
    final reg = File('assets/fonts/Roboto-Regular.ttf').readAsBytesSync();
    final bold = File('assets/fonts/Roboto-Bold.ttf').readAsBytesSync();
    final many = [
      ...termine,
      for (var i = 0; i < 9; i++) t('v$i', '2026-03-20T0$i:00', '2026-03-20T0$i:30', cat: 'a'),
    ];
    final d = KalenderDruck(
        termine: many,
        cats: cats,
        regular: reg,
        bold: bold,
        dienst: (day) => day.weekday == 1
            ? const DienstTag(code: 'FD', name: 'Frühdienst')
            : (day.day == 5 ? const DienstTag(code: '', name: '', feiertag: 'Testfeiertag') : null));
    final jahr = await d.jahr(2026);
    final woche = await d.woche(Day(2026, 3, 3));
    final tag = await d.tag(Day(2026, 3, 20));
    for (final b in [jahr, woche, tag]) {
      expect(String.fromCharCodes(b.take(5)), '%PDF-');
    }
    final dir = Platform.environment['R3_DRUCK_OUT'];
    if (dir != null) {
      File('$dir/jahr.pdf').writeAsBytesSync(jahr);
      File('$dir/woche.pdf').writeAsBytesSync(woche);
      File('$dir/tag.pdf').writeAsBytesSync(tag);
    }
  });
}
