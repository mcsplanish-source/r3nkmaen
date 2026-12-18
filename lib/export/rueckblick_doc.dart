import '../logic/bestleistung.dart';
import '../logic/rueckblick.dart';
import '../logic/sparziel.dart';
import '../logic/work.dart' show hhmm;
import 'report_doc.dart';

/// Rückblick als Auswertung für die PDF (ab 2.57): dieselben Texte wie auf der Seite,
/// dazu beim Jahr die Monate, alle Pferde, neue Bestleistungen und Sparziele.
ReportDoc rueckblickDoc({
  required Rueckblick r,
  required Rueckblick vorher,
  required String Function(num v, {bool sign}) euro,
  required DateTime erstellt,
  List<Rueckblick> monate = const [],
  List<NeueBestleistung> neueBestleistungen = const [],
  List<(Sparziel, SparStand)> sparziele = const [],
  bool zukunft = false,
}) {
  final z = r.zeitraum;
  String d(DateTime x) => '${x.day.toString().padLeft(2, '0')}.${x.month.toString().padLeft(2, '0')}.${x.year}';
  final bis = DateTime.parse(r.bisIso);
  final blocks = <ReportBlock>[
    ReportBlock(lines: [zukunft ? 'Dieser Zeitraum liegt noch in der Zukunft.' : rueckblickSatz(r, (x) => euro(x, sign: true), aktuell: r.laeuft)]),
  ];

  // Die vier Kacheln als Tabelle: Bereich, Wert, Einzelheiten, Vergleich.
  final k = rbKachelDaten(r, vorher, euro);
  blocks.add(ReportBlock(
    heading: 'Überblick',
    table: ReportTable(
      columns: ['Bereich', 'Wert', 'Einzelheiten', z.vorWort],
      widths: const [1.1, 1.2, 3.2, 1.5],
      rows: [
        for (final x in k) [x.titel, x.wert, x.zeilen.join('\n'), (x.vergleich ?? '–').replaceFirst('${z.vorWort}: ', '')],
      ],
      fills: [
        for (final x in k) [null, x.gutSchlecht == null ? null : (x.gutSchlecht! ? 0xFFDFF0D8 : 0xFFF8D7DA), null, null],
      ],
    ),
  ));

  if (z.jahr && monate.isNotEmpty) {
    blocks.add(ReportBlock(
      heading: 'Monate',
      table: ReportTable(
        columns: const ['Monat', 'Einnahmen', 'Ausgaben', 'Überschuss', 'Sport', 'Lauf-km', 'Ritte', 'Arbeitszeit'],
        rightAligned: const {1, 2, 3, 4, 5, 6, 7},
        boldLast: true,
        rows: [
          for (final m in monate)
            [
              rbMonateKurz[m.zeitraum.von.month - 1],
              m.buchungen == 0 ? '–' : euro(m.einnahmen),
              m.buchungen == 0 ? '–' : euro(m.ausgaben),
              m.buchungen == 0 ? '–' : euro(m.ueberschuss, sign: true),
              '${m.sportEinheiten}',
              m.laufKm == 0 ? '–' : m.laufKm.toStringAsFixed(1).replaceAll('.', ','),
              '${m.ritte}',
              m.arbeitDa ? hhmm(m.istMin) : '–',
            ],
          [
            'Jahr',
            r.buchungen == 0 ? '–' : euro(r.einnahmen),
            r.buchungen == 0 ? '–' : euro(r.ausgaben),
            r.buchungen == 0 ? '–' : euro(r.ueberschuss, sign: true),
            '${r.sportEinheiten}',
            r.laufKm == 0 ? '–' : r.laufKm.toStringAsFixed(1).replaceAll('.', ','),
            '${r.ritte}',
            r.arbeitDa ? hhmm(r.istMin) : '–',
          ],
        ],
      ),
    ));
  }

  if (r.pferde.length > 3) {
    final l = r.pferde.entries.toList()..sort((a, b) => b.value != a.value ? b.value.compareTo(a.value) : a.key.compareTo(b.key));
    blocks.add(ReportBlock(
      heading: 'Ritte je Pferd',
      table: ReportTable(columns: const ['Pferd', 'Ritte'], widths: const [4, 1], rightAligned: const {1}, rows: [
        for (final e in l) [e.key, '${e.value}'],
      ]),
    ));
  }

  if (neueBestleistungen.isNotEmpty) {
    blocks.add(ReportBlock(
      heading: 'Neue Bestleistungen',
      table: ReportTable(
        columns: const ['Bereich', 'Leistung', 'Wert', 'Datum', 'Vorher'],
        widths: const [1.6, 2.4, 1.3, 1.1, 2.0],
        rows: [for (final b in neueBestleistungen) bestleistungZeile(b)],
      ),
    ));
  }

  if (sparziele.isNotEmpty) {
    blocks.add(ReportBlock(
      heading: 'Sparziele',
      table: ReportTable(
        columns: const ['Ziel', 'Gespart', 'Zielbetrag', 'Fehlt noch', 'Zieldatum'],
        widths: const [2.6, 1.3, 1.3, 1.3, 1.1],
        rightAligned: const {1, 2, 3},
        rows: [
          for (final (s, st) in sparziele)
            [s.name, euro(st.gespart), euro(st.betrag), euro(st.rest), DateTime.tryParse(s.ziel) == null ? s.ziel : d(DateTime.parse(s.ziel))],
        ],
      ),
    ));
  }

  final art = switch (z.art) { RbArt.woche => 'Wochenrückblick', RbArt.monat => 'Monatsrückblick', RbArt.jahr => 'Jahresrückblick' };
  final datei = switch (z.art) {
    RbArt.woche => 'Rueckblick-${z.von.add(const Duration(days: 3)).year}-KW${isoWeekText(z)}',
    RbArt.monat => 'Rueckblick-${z.von.year}-${z.von.month.toString().padLeft(2, '0')}',
    RbArt.jahr => 'Rueckblick-${z.von.year}',
  };
  return ReportDoc(
    title: '$art ${z.label.replaceFirst('Jahr ', '')}',
    subtitle: '${d(z.von)} bis ${d(z.bis)}${r.laeuft && !zukunft ? ' · gezählt bis ${d(bis)}' : ''} · erstellt am ${d(erstellt)}',
    fileBase: datei,
    blocks: blocks,
  );
}

/// KW zweistellig, für Dateinamen.
String isoWeekText(RbZeitraum z) => RegExp(r'KW (\d+)').firstMatch(z.label)!.group(1)!.padLeft(2, '0');

/// Eine Zeile „Bereich, Leistung, Wert, Datum, Vorher“ für Tabellen mit neuen Bestleistungen.
List<String> bestleistungZeile(NeueBestleistung n) {
  final b = n.rekord;
  return [rekordBereich(b), b.titel, b.beste.wert, rekordDatum(b.beste.datum), '${n.vorher.wert} (${rekordDatum(n.vorher.datum)})'];
}
