import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'report_doc.dart';

/// Erzeugt die PDF-Datei. [regular] und [bold] sind TrueType-Schriften (für Umlaute und €).
Future<Uint8List> buildPdf(ReportDoc doc, Uint8List regular, Uint8List bold, {Uint8List? logo}) async {
  final theme = pw.ThemeData.withFont(base: pw.Font.ttf(ByteData.sublistView(regular)), bold: pw.Font.ttf(ByteData.sublistView(bold)));
  final pdf = pw.Document(title: doc.title, creator: 'R3nkMän', theme: theme);
  final format = doc.landscape ? PdfPageFormat.a4.landscape : PdfPageFormat.a4;
  final dense = doc.blocks.any((b) => b.table?.dense ?? false);
  final margin = dense ? 14.0 : 28.0;

  pw.Widget table(ReportTable t) {
    final fs = t.dense ? 5.4 : 8.6;
    final pad = t.dense ? 1.0 : 3.0;
    final widths = <int, pw.TableColumnWidth>{
      for (var i = 0; i < t.columns.length; i++) i: pw.FlexColumnWidth(t.widths == null ? 1 : t.widths![i]),
    };
    pw.Widget cell(String s, int c, {int? fill, bool bold = false, bool head = false}) => pw.Container(
          color: head ? PdfColor.fromInt(0xFFE5E5E5) : (fill == null ? null : PdfColor.fromInt(fill)),
          padding: pw.EdgeInsets.symmetric(horizontal: pad + 1, vertical: pad),
          alignment: t.rightAligned.contains(c) ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
          child: pw.Text(s.isEmpty ? ' ' : s,
              style: pw.TextStyle(fontSize: fs, fontWeight: (bold || head) ? pw.FontWeight.bold : pw.FontWeight.normal)),
        );
    return pw.Table(
      columnWidths: widths,
      border: pw.TableBorder.all(width: 0.3, color: PdfColors.grey700),
      children: [
        pw.TableRow(repeat: true, children: [for (var c = 0; c < t.columns.length; c++) cell(t.columns[c], c, head: true)]),
        for (var i = 0; i < t.rows.length; i++)
          pw.TableRow(children: [
            for (var c = 0; c < t.rows[i].length; c++)
              cell(t.rows[i][c], c, fill: t.fills?[i][c], bold: t.boldLast && i == t.rows.length - 1),
          ]),
      ],
    );
  }

  pdf.addPage(pw.MultiPage(
    pageFormat: format,
    margin: pw.EdgeInsets.all(margin),
    footer: (c) => pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text('Seite ${c.pageNumber} von ${c.pagesCount}', style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey700))),
    build: (c) => [
      pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
        pw.Expanded(
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text(doc.title, style: pw.TextStyle(fontSize: dense ? 12 : 16, fontWeight: pw.FontWeight.bold)),
          if (doc.subtitle != null) pw.Text(doc.subtitle!, style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
        ])),
        if (logo != null) pw.Image(pw.MemoryImage(logo), width: dense ? 26 : 40, height: dense ? 26 : 40),
      ]),
      pw.SizedBox(height: dense ? 3 : 8),
      for (final b in doc.blocks) ...[
        if (b.heading != null)
          pw.Padding(
              padding: const pw.EdgeInsets.only(top: 6, bottom: 3),
              child: pw.Text(b.heading!, style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold))),
        for (final l in b.lines) pw.Text(l, style: const pw.TextStyle(fontSize: 8.6)),
        if (b.table != null) table(b.table!),
      ],
    ],
  ));
  return Uint8List.fromList(await pdf.save());
}
