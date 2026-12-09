import 'dart:typed_data';

import 'package:eigene_app/data/work_repo.dart';

import 'xlsx_fixture.dart';

/// Mappe im Aufbau der früheren Haushalts-Excel-Datei mit erfundenen Werten:
/// Blätter Einstellungen, Dienste, Kalender, Urlaubskonto, Feiertage (Arbeit)
/// und Lauftraining, Krafttraining, Anderer Sport, Reiten (Sport).
Uint8List arbeitSportFixture() {
  final x = XlsxFixture();

  // ---------------------------------------------------------------- Arbeit
  const e = 'Einstellungen';
  x.set(e, 5, 3, 2026); // Kalenderjahr
  x.set(e, 6, 3, const XTime(8)); // Tagessoll
  x.set(e, 7, 3, const XTime(10)); // Anfangsbestand Stundenkonto
  x.set(e, 8, 3, 'Plus');
  x.set(e, 17, 3, const XTime(8)); // Resturlaub Vorjahr
  x.set(e, 18, 3, const XTime(4)); // Zusatzurlaub Vorjahr
  x.set(e, 19, 3, const XTime.minutes(4800)); // Jahresurlaub
  x.set(e, 20, 3, const XTime(8)); // Zusatzurlaub aktuell
  x.set(e, 24, 3, 10); // Stichmonat
  x.set(e, 25, 3, const XTime.minutes(4800)); // Grenze Urlaub
  x.set(e, 26, 3, const XTime(8)); // Grenze Zusatzurlaub

  const d = 'Dienste';
  // Zyklus (H–K, Zeilen 6–15) wie die Voreinstellung
  for (final z in defaultZyklus) {
    x.row(d, 5 + z.n, [z.n, z.label, z.dienst, XTime.minutes(z.minutes)], fromCol: 8);
  }
  x.set(d, 18, 11, 2026); // Anker: Jahr
  x.set(d, 19, 11, 5); // Anker: Zyklustag am 1. Januar (07.–09.01. = Früh 1, Früh 2, Spät 1)
  // Dienstarten (B Name, C Kürzel, D Stunden/Plan/Soll, F Gutschrift)
  x.row(d, 6, ['Frühdienst', 'F', const XTime.minutes(440), null, const XTime.minutes(420)], fromCol: 2);
  x.row(d, 7, ['Urlaub', 'U', 'Plan'], fromCol: 2);
  x.row(d, 8, ['Lehrgang', 'Leh', 'Soll'], fromCol: 2);
  x.row(d, 9, ['Bereitschaft', 'BER', const XTime(4)], fromCol: 2); // neu

  const k = 'Kalender';
  // B Datum, G Änderung, H geplant, L abweichende Stunden, O Bemerkung
  void day(int row, DateTime date, {String? change, String? planned, XTime? hours, String? note}) {
    x.set(k, row, 2, date);
    if (change != null) x.set(k, row, 7, change);
    if (planned != null) x.set(k, row, 8, planned);
    if (hours != null) x.set(k, row, 12, hours);
    if (note != null) x.set(k, row, 15, note);
  }

  day(6, DateTime(2026, 1, 7), change: 'Urlaub');
  day(7, DateTime(2026, 1, 8), change: 'Urlaub');
  day(8, DateTime(2026, 1, 9), change: 'Urlaub');
  day(9, DateTime(2026, 1, 12), change: 'Lehrgang', hours: const XTime(12, 50));
  day(10, DateTime(2026, 1, 20), planned: 'Urlaub');
  day(11, DateTime(2026, 1, 21), note: 'nur eine Bemerkung');
  day(12, DateTime(2026, 1, 22), change: 'Sonderdienst'); // nicht in der Dienstartenliste
  day(13, DateTime(2026, 1, 23)); // leer: wird nicht übernommen
  day(14, DateTime(2026, 5, 11), change: 'Dienstsport');
  day(15, DateTime(2026, 5, 18), change: 'Urlaub');
  day(16, DateTime(2026, 5, 19), change: 'Urlaub');

  const u = 'Urlaubskonto';
  // B Bezeichnung, C Datum, D Konto, F Minuten
  x.row(u, 10, ['Zuführung', DateTime(2026, 3, 31), 'Langzeitkonto', null, const XTime(10)], fromCol: 2);
  x.row(u, 11, ['ohne Konto', DateTime(2026, 4, 30)], fromCol: 2);

  const f = 'Feiertage';
  x.row(f, 6, ['Neujahr', DateTime(2026, 1, 1), null, 'Ja'], fromCol: 2); // gesetzlich: übersprungen
  x.row(f, 7, ['Betriebsausflug', DateTime(2026, 6, 12), null, 'Ja'], fromCol: 2);
  x.row(f, 34, ['Sommerferien', DateTime(2026, 7, 1), DateTime(2026, 8, 10)], fromCol: 2);

  // ---------------------------------------------------------------- Sport
  const l = 'Lauftraining';
  // B Datum, C Art, D km, F Zeit, H Puls Ø, I Puls max, J Notiz, K Wetter, L Schuhe, M Uhr
  x.row(l, 1, ['Nr', 'Datum', 'Art', 'km']);
  x.row(l, 2, [DateTime(2026, 1, 3), 'Dauerlauf', 10, null, const XTime(1), null, 140, 165, null, 'trocken', 'Schuh A'], fromCol: 2);
  x.row(l, 3, [DateTime(2026, 1, 10), 'Intervall', 5, null, const XTime(0, 27, 30), null, 150, 178, null, null, 'Schuh A'], fromCol: 2);
  x.row(l, 4, [DateTime(2026, 2, 7), 'Dauerlauf', 12.5, null, const XTime(1, 15), null, 136, 150, null, null, 'Schuh B'], fromCol: 2);
  x.row(l, 5, [DateTime(2025, 12, 30), 'Dauerlauf', 8, null, const XTime(0, 48), null, 138], fromCol: 2); // Vorjahr
  x.row(l, 6, [null, 'ohne Datum', 3], fromCol: 2);

  const s = 'Krafttraining';
  // B Datum, C Reihenfolge, D Ziel, E Übung, F Gerät, G Variante, H Seite, I Satz, J kg, K Wdh.
  x.row(s, 1, ['Nr', 'Datum']);
  x.row(s, 2, [DateTime(2026, 1, 3), 1, 'Kraft', 'Kreuzheben', 'Langhantel', null, null, 1, 60, 8], fromCol: 2);
  x.row(s, 3, [DateTime(2026, 1, 3), 1, 'Kraft', 'Kreuzheben', 'Langhantel', null, null, 2, 70, 6], fromCol: 2);
  x.row(s, 4, [DateTime(2026, 1, 5), 2, 'Kraft', 'Kniebeuge', 'Langhantel', null, null, 1, 50, 10], fromCol: 2);
  x.row(s, 5, [DateTime(2026, 2, 7), 2, 'Kraft', 'Kniebeuge', 'Langhantel', null, null, 1, '55', '8'], fromCol: 2); // Text-Zahlen
  x.row(s, 6, [DateTime(2026, 2, 8), 3, 'Kraft'], fromCol: 2); // ohne Übung

  const o = 'Anderer Sport';
  // B Datum, C Sportart, D km, E Zeit, G Puls Ø, H Puls max, I Notiz, J Wetter, K Kosten
  x.row(o, 1, ['Nr', 'Datum']);
  x.row(o, 2, [DateTime(2026, 3, 1), 'Schwimmen', 1.5, const XTime(0, 40), null, 120, 140, null, null, 5], fromCol: 2);
  x.row(o, 3, [DateTime(2026, 3, 2)], fromCol: 2); // ohne Sportart

  x.row('Reiten', 2, [null, DateTime(2026, 4, 1), 'Dressur'], fromCol: 2);
  return x.bytes();
}
