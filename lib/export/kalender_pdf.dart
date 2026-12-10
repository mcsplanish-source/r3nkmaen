import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../data/db.dart';
import '../logic/kalender/auswertung.dart';
import '../logic/kalender/day.dart';
import '../logic/kalender/termin.dart';
import 'report_doc.dart';

const _monate = [
  'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember'
];
const _tage = ['Montag', 'Dienstag', 'Mittwoch', 'Donnerstag', 'Freitag', 'Samstag', 'Sonntag'];

/// Dienst und Feiertag eines Tages für den Ausdruck.
class DienstTag {
  const DienstTag({required this.code, required this.name, this.feiertag});
  final String code;
  final String name;
  final String? feiertag;
}

typedef DienstLookup = DienstTag? Function(Day d);

/// Helle Druckfarben je Dienstart (unabhängig vom Farbschema der App).
PdfColor dienstDruckFarbe(String name) {
  if (name.startsWith('Frühdienst')) return PdfColor.fromInt(0xFFFFF3B0);
  if (name.startsWith('Spätdienst')) return PdfColor.fromInt(0xFFFFD9A8);
  if (name.startsWith('Nachtdienst')) return PdfColor.fromInt(0xFFBBD7F5);
  if (name == 'Urlaub') return PdfColor.fromInt(0xFFC8E6C9);
  return PdfColor.fromInt(0xFFE3E3E3);
}

/// Kalender-Ausdrucke als PDF: Jahr (ein Monat je Seite), Woche und Tag.
/// Alle Termine stehen im Raster und zusätzlich vollständig in der Liste darunter.
class KalenderDruck {
  KalenderDruck({required this.termine, required this.cats, required Uint8List regular, required Uint8List bold, this.dienst})
      : _theme = pw.ThemeData.withFont(base: pw.Font.ttf(ByteData.sublistView(regular)), bold: pw.Font.ttf(ByteData.sublistView(bold)));

  final List<Termin> termine;
  final Map<String, CalCategory> cats;
  final pw.ThemeData _theme;

  /// Liefert den Dienst eines Tages; null = Dienst wird nicht gedruckt.
  final DienstLookup? dienst;

  PdfColor _color(Termin t) {
    final c = t.categoryId == null ? null : cats[t.categoryId!];
    return c == null ? PdfColors.grey700 : PdfColor.fromInt(c.color | 0xFF000000);
  }

  String _catName(Termin t) => (t.categoryId == null ? null : cats[t.categoryId!]?.name) ?? '';

  /// Uhrzeit-Text eines Termins an einem Tag: „08:30“, bei Folgetagen und ganztägig leer.
  String _zeit(Termin t, Day d) => t.allDay || d != t.firstDay ? '' : hhmm(t.start);

  pw.Widget _eintrag(Termin t, Day d, double fs) {
    final z = _zeit(t, d);
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 0.8),
      child: pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Container(width: 2.2, height: fs + 1, margin: const pw.EdgeInsets.only(right: 1.6, top: 0.5), color: _color(t)),
        pw.Expanded(
          child: pw.Text(z.isEmpty ? t.title : '$z ${t.title}', maxLines: 1, overflow: pw.TextOverflow.clip, style: pw.TextStyle(fontSize: fs)),
        ),
      ]),
    );
  }

  pw.Widget _monatsRaster(int year, int month, {required double cellH}) {
    final days = monthGridDays(year, month);
    final byDay = termineByDay(termine, days.first, days.last);
    final rows = <pw.TableRow>[
      pw.TableRow(children: [
        _kopf('KW'),
        for (final w in _tage) _kopf(w),
      ]),
    ];
    for (var i = 0; i < days.length; i += 7) {
      rows.add(pw.TableRow(children: [
        pw.Container(
            height: cellH,
            alignment: pw.Alignment.topCenter,
            padding: const pw.EdgeInsets.only(top: 2),
            color: PdfColors.grey200,
            child: pw.Text('${isoWeek(days[i]).week}', style: const pw.TextStyle(fontSize: 6.5, color: PdfColors.grey700))),
        for (var k = 0; k < 7; k++) _tageszelle(days[i + k], month, byDay[days[i + k].toIso()] ?? const [], cellH),
      ]));
    }
    return pw.Table(
      columnWidths: {0: const pw.FixedColumnWidth(18), for (var i = 1; i <= 7; i++) i: const pw.FlexColumnWidth(1)},
      border: pw.TableBorder.all(width: 0.4, color: PdfColors.grey600),
      children: rows,
    );
  }

  pw.Widget _kopf(String s) => pw.Container(
      color: PdfColors.grey300,
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      alignment: pw.Alignment.center,
      child: pw.Text(s, style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold)));

  pw.Widget _tageszelle(Day d, int month, List<Termin> list, double h) {
    final inMonth = d.month == month;
    final dt = dienst?.call(d);
    final rot = d.weekday == 7 || dt?.feiertag != null;
    final maxLines = dt?.feiertag != null ? 4 : 5;
    final shown = list.length > maxLines ? maxLines - 1 : list.length;
    final hasDienst = dt != null && dt.code.isNotEmpty && inMonth;
    return pw.Container(
      height: h,
      padding: const pw.EdgeInsets.all(2),
      color: hasDienst ? dienstDruckFarbe(dt.name) : (inMonth ? null : PdfColors.grey100),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Row(children: [
          pw.Text('${d.day}',
              style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: !inMonth ? PdfColors.grey500 : (rot ? PdfColors.red800 : PdfColors.black))),
          pw.Spacer(),
          if (hasDienst) pw.Text(dt.code, style: pw.TextStyle(fontSize: 7, fontWeight: pw.FontWeight.bold, color: PdfColors.grey800)),
        ]),
        if (dt?.feiertag != null && inMonth)
          pw.Text(dt!.feiertag!, maxLines: 1, overflow: pw.TextOverflow.clip, style: const pw.TextStyle(fontSize: 5.8, color: PdfColors.red800)),
        for (var i = 0; i < shown; i++) _eintrag(list[i], d, 6.2),
        if (list.length > shown)
          pw.Text('+ ${list.length - shown} weitere (siehe Liste)', style: const pw.TextStyle(fontSize: 5.8, color: PdfColors.grey700)),
      ]),
    );
  }

  /// Liste aller Termine zwischen [from] und [to] als Tabelle.
  List<pw.Widget> _liste(String titel, Day from, Day to) {
    final list = termineBetween(termine, from, to);
    if (list.isEmpty) {
      return [pw.Padding(padding: const pw.EdgeInsets.only(top: 6), child: pw.Text('$titel: keine Termine.', style: const pw.TextStyle(fontSize: 8)))];
    }
    pw.Widget c(String s, {bool bold = false}) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 3, vertical: 1.6),
        child: pw.Text(s, style: pw.TextStyle(fontSize: 7.4, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)));
    String datum(Termin t) {
      final a = t.firstDay, b = t.lastDay;
      String k(Day d) => '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.';
      return a == b ? k(a) : '${k(a)}–${k(b)}';
    }

    String zeit(Termin t) => t.allDay ? 'ganztägig' : '${hhmm(t.start)}–${hhmm(t.end)}';
    // Lange Listen beginnen auf einer neuen Seite, damit die Überschrift nicht allein am Seitenende steht.
    return [
      if (list.length > 9) pw.NewPage(),
      pw.Padding(
          padding: const pw.EdgeInsets.only(top: 8, bottom: 3),
          child: pw.Text('$titel (${list.length})', style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold))),
      pw.Table(
        columnWidths: const {
          0: pw.FixedColumnWidth(62),
          1: pw.FixedColumnWidth(66),
          2: pw.FlexColumnWidth(3),
          3: pw.FlexColumnWidth(1.4),
          4: pw.FlexColumnWidth(1.6),
        },
        border: pw.TableBorder.all(width: 0.3, color: PdfColors.grey600),
        children: [
          pw.TableRow(decoration: const pw.BoxDecoration(color: PdfColors.grey300), children: [
            c('Datum', bold: true), c('Zeit', bold: true), c('Termin', bold: true), c('Kategorie', bold: true), c('Ort', bold: true)
          ]),
          for (final t in list) pw.TableRow(children: [c(datum(t)), c(zeit(t)), c(t.title), c(_catName(t)), c(t.location)]),
        ],
      ),
    ];
  }

  /// Zwölf Seiten: ein Monat je Seite (A4 quer), darunter die Liste aller Termine des Monats.
  Future<Uint8List> jahr(int year) async {
    final pdf = pw.Document(title: 'Kalender $year', creator: 'R3nkMän', theme: _theme);
    for (var m = 1; m <= 12; m++) {
      final from = Day(year, m, 1), to = Day(year, m, Day.daysInMonth(year, m));
      pdf.addPage(pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(20),
        footer: (c) => pw.Align(
            alignment: pw.Alignment.centerRight, child: pw.Text('${_monate[m - 1]} $year', style: const pw.TextStyle(fontSize: 6.5, color: PdfColors.grey700))),
        build: (c) => [
          pw.Text('${_monate[m - 1]} $year', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 4),
          _monatsRaster(year, m, cellH: 64),
          ..._liste('Alle Termine im ${_monate[m - 1]}', from, to),
        ],
      ));
    }
    return Uint8List.fromList(await pdf.save());
  }

  /// Ein Monat (A4 quer) mit Liste.
  Future<Uint8List> monat(int year, int month) async {
    final pdf = pw.Document(title: '${_monate[month - 1]} $year', creator: 'R3nkMän', theme: _theme);
    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4.landscape,
      margin: const pw.EdgeInsets.all(20),
      build: (c) => [
        pw.Text('${_monate[month - 1]} $year', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 4),
        _monatsRaster(year, month, cellH: 64),
        ..._liste('Alle Termine im ${_monate[month - 1]}', Day(year, month, 1), Day(year, month, Day.daysInMonth(year, month))),
      ],
    ));
    return Uint8List.fromList(await pdf.save());
  }

  /// Eine Woche (Montag bis Sonntag, A4 quer): sieben Spalten mit allen Terminen.
  Future<Uint8List> woche(Day anyDayOfWeek) async {
    final mo = anyDayOfWeek.addDays(1 - anyDayOfWeek.weekday);
    final so = mo.addDays(6);
    final byDay = termineByDay(termine, mo, so);
    final kw = isoWeek(mo);
    final pdf = pw.Document(title: 'Woche ${kw.week}', creator: 'R3nkMän', theme: _theme);
    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4.landscape,
      margin: const pw.EdgeInsets.all(20),
      build: (c) => [
        pw.Text('Woche ${kw.week} · ${deDate(mo)} bis ${deDate(so)}', style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        pw.Table(
          border: pw.TableBorder.all(width: 0.4, color: PdfColors.grey600),
          children: [
            pw.TableRow(children: [for (var i = 0; i < 7; i++) _kopf('${_tage[i]} ${mo.addDays(i).day}.${mo.addDays(i).month}.')]),
            pw.TableRow(children: [
              for (var i = 0; i < 7; i++)
                pw.Container(
                  constraints: const pw.BoxConstraints(minHeight: 300),
                  padding: const pw.EdgeInsets.all(3),
                  child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                    ..._dienstZeile(mo.addDays(i)),
                    for (final t in byDay[mo.addDays(i).toIso()] ?? const <Termin>[]) _langEintrag(t, mo.addDays(i)),
                  ]),
                ),
            ]),
          ],
        ),
      ],
    ));
    return Uint8List.fromList(await pdf.save());
  }

  /// Dienst und Feiertag als kleine Zeile über den Terminen eines Tages (Woche, Tag).
  List<pw.Widget> _dienstZeile(Day d) {
    final dt = dienst?.call(d);
    if (dt == null) return const [];
    return [
      if (dt.name.isNotEmpty)
        pw.Container(
          width: double.infinity,
          margin: const pw.EdgeInsets.only(bottom: 4),
          padding: const pw.EdgeInsets.all(2),
          color: dienstDruckFarbe(dt.name),
          child: pw.Text(dt.code.isEmpty ? dt.name : '${dt.code} · ${dt.name}', style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold)),
        ),
      if (dt.feiertag != null)
        pw.Padding(padding: const pw.EdgeInsets.only(bottom: 3), child: pw.Text(dt.feiertag!, style: const pw.TextStyle(fontSize: 7, color: PdfColors.red800))),
    ];
  }

  pw.Widget _langEintrag(Termin t, Day d) {
    final z = t.allDay ? 'ganztägig' : (d == t.firstDay ? '${hhmm(t.start)}–${hhmm(t.end)}' : 'weiter');
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 4),
      padding: const pw.EdgeInsets.only(left: 3),
      decoration: pw.BoxDecoration(border: pw.Border(left: pw.BorderSide(color: _color(t), width: 2))),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text(z, style: const pw.TextStyle(fontSize: 6.8, color: PdfColors.grey700)),
        pw.Text(t.title, style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold)),
        if (t.location.isNotEmpty) pw.Text(t.location, style: const pw.TextStyle(fontSize: 7)),
      ]),
    );
  }

  /// Ein Tag (A4 hoch): alle Termine mit Zeit, Ort und Notiz.
  Future<Uint8List> tag(Day d) async {
    final list = termineBetween(termine, d, d);
    final pdf = pw.Document(title: deDate(d), creator: 'R3nkMän', theme: _theme);
    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(28),
      build: (c) => [
        pw.Text('${_tage[d.weekday - 1]}, ${deDate(d)}', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 8),
        ..._dienstZeile(d),
        if (list.isEmpty) pw.Text('Keine Termine.'),
        for (final t in list)
          pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 6),
            padding: const pw.EdgeInsets.only(left: 6, top: 2, bottom: 2),
            decoration: pw.BoxDecoration(border: pw.Border(left: pw.BorderSide(color: _color(t), width: 3))),
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Text(t.allDay ? 'ganztägig' : '${hhmm(t.start)}–${hhmm(t.end)}', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
              pw.Text(t.title, style: pw.TextStyle(fontSize: 11.5, fontWeight: pw.FontWeight.bold)),
              if (_catName(t).isNotEmpty) pw.Text(_catName(t), style: const pw.TextStyle(fontSize: 8.5)),
              if (t.location.isNotEmpty) pw.Text('Ort: ${t.location}', style: const pw.TextStyle(fontSize: 9)),
              if (t.note.isNotEmpty) pw.Text(t.note, style: const pw.TextStyle(fontSize: 9)),
            ]),
          ),
      ],
    ));
    return Uint8List.fromList(await pdf.save());
  }
}

/// Terminauswertung als Tabelle (für Bildschirm, PDF und Excel).
ReportDoc terminAuswertungDoc(List<AuswertungZeile> rows, String zeitraum, String fileBase) {
  final n = rows.fold<int>(0, (a, r) => a + r.count);
  final h = rows.fold<double>(0, (a, r) => a + r.hours);
  final d = rows.fold<int>(0, (a, r) => a + r.allDayDays);
  return ReportDoc(
    title: 'Terminauswertung $zeitraum',
    subtitle: 'Termine je Kategorie. Stunden zählen nur Termine mit Uhrzeit; ganztägige Termine stehen als Tage daneben. '
        'Kategorien, die von der Auswertung ausgenommen sind, fehlen.',
    fileBase: fileBase,
    blocks: [
      ReportBlock(
        table: ReportTable(
          columns: const ['Kategorie', 'Termine', 'Stunden', 'Ganztägige Tage'],
          rows: [
            for (final r in rows) [r.name, '${r.count}', stundenText(r.hours), '${r.allDayDays}'],
            ['Summe', '$n', stundenText(h), '$d'],
          ],
          rightAligned: const {1, 2, 3},
          widths: const [3, 1, 1, 1.3],
          boldLast: true,
        ),
      ),
    ],
  );
}
