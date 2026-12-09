import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'pdf_out.dart';
import 'report_doc.dart';
import 'xlsx_out.dart';

enum ExportFormat { pdf, excel }

/// Baut die Datei und lässt den Speicherort wählen. Liefert den Pfad oder null bei Abbruch.
Future<String?> exportDoc(ReportDoc doc, ExportFormat format) async {
  final bytes = switch (format) {
    ExportFormat.pdf => await buildPdf(
        doc,
        (await rootBundle.load('assets/fonts/Roboto-Regular.ttf')).buffer.asUint8List(),
        (await rootBundle.load('assets/fonts/Roboto-Bold.ttf')).buffer.asUint8List(),
        logo: (await rootBundle.load('assets/images/logo.png')).buffer.asUint8List()),
    ExportFormat.excel => buildXlsx(doc),
  };
  final ext = format == ExportFormat.pdf ? 'pdf' : 'xlsx';
  final uri = await FilePicker.saveFile(
    dialogTitle: format == ExportFormat.pdf ? 'PDF speichern' : 'Excel-Datei speichern',
    fileName: '${doc.fileBase}.$ext',
    bytes: bytes,
    mimeType: format == ExportFormat.pdf
        ? 'application/pdf'
        : 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  );
  if (uri == null) return null;
  return uri.scheme == 'file' ? uri.toFilePath() : '${doc.fileBase}.$ext';
}
