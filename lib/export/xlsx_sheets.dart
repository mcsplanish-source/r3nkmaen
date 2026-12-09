import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// Ein Blatt einer Excel-Datei: Kopfzeile und Zeilen aus Text, Zahlen und Datum/Uhrzeit.
class SheetData {
  SheetData(this.name, this.header, this.rows);
  final String name;
  final List<String> header;
  final List<List<Object?>> rows; // String, num, DateTime oder null
}

String _esc(String s) => s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');

String _col(int i) {
  var s = '';
  var n = i + 1;
  while (n > 0) {
    final r = (n - 1) % 26;
    s = String.fromCharCode(65 + r) + s;
    n = (n - 1) ~/ 26;
  }
  return s;
}

double _serial(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day, d.hour, d.minute, d.second).difference(DateTime.utc(1899, 12, 30)).inMilliseconds / 86400000;

String _sheetName(String n, Set<String> used) {
  var s = n.replaceAll(RegExp(r'[\\/?*\[\]:]'), '-');
  if (s.length > 31) s = s.substring(0, 31);
  var k = 2;
  var out = s;
  while (!used.add(out)) {
    out = '${s.substring(0, s.length > 28 ? 28 : s.length)} $k';
    k++;
  }
  return out;
}

/// Schreibt eine Excel-Datei mit mehreren Blättern (nur Werte, keine Formeln).
/// Stile: 0 normal, 1 Kopf (fett, grau), 2 Datum und Uhrzeit.
Uint8List buildWorkbook(List<SheetData> sheets) {
  final used = <String>{};
  final names = [for (final s in sheets) _sheetName(s.name, used)];
  final a = Archive();
  void add(String path, String content) => a.addFile(ArchiveFile.bytes(path, utf8.encode(content)));

  for (var i = 0; i < sheets.length; i++) {
    final s = sheets[i];
    final rows = StringBuffer();
    final widths = List<int>.filled(s.header.length, 8);
    void put(StringBuffer sb, int r, int c, Object? v, int style) {
      if (v == null || (v is String && v.isEmpty)) return;
      final ref = '${_col(c)}$r';
      if (v is DateTime) {
        sb.write('<c r="$ref" s="2"><v>${_serial(v)}</v></c>');
        if (c < widths.length && widths[c] < 20) widths[c] = 20;
      } else if (v is num) {
        sb.write('<c r="$ref" s="$style"><v>$v</v></c>');
        if (c < widths.length && widths[c] < 12) widths[c] = 12;
      } else {
        final t = v.toString();
        sb.write('<c r="$ref" s="$style" t="inlineStr"><is><t xml:space="preserve">${_esc(t)}</t></is></c>');
        if (c < widths.length) {
          final w = t.length + 2 > 50 ? 50 : t.length + 2;
          if (w > widths[c]) widths[c] = w;
        }
      }
    }

    final head = StringBuffer('<row r="1">');
    for (var c = 0; c < s.header.length; c++) {
      put(head, 1, c, s.header[c], 1);
    }
    head.write('</row>');
    rows.write(head);
    for (var r = 0; r < s.rows.length; r++) {
      final sb = StringBuffer('<row r="${r + 2}">');
      for (var c = 0; c < s.rows[r].length; c++) {
        put(sb, r + 2, c, s.rows[r][c], 0);
      }
      sb.write('</row>');
      rows.write(sb);
    }
    final cols = StringBuffer('<cols>');
    for (var c = 0; c < widths.length; c++) {
      cols.write('<col min="${c + 1}" max="${c + 1}" width="${widths[c]}" customWidth="1"/>');
    }
    cols.write('</cols>');
    add(
      'xl/worksheets/sheet${i + 1}.xml',
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
      '<sheetViews><sheetView workbookViewId="0"><pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/></sheetView></sheetViews>'
      '$cols<sheetData>$rows</sheetData></worksheet>',
    );
  }

  final ct = StringBuffer('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="xml" ContentType="application/xml"/>'
      '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
      '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>');
  for (var i = 0; i < sheets.length; i++) {
    ct.write('<Override PartName="/xl/worksheets/sheet${i + 1}.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>');
  }
  ct.write('</Types>');
  add('[Content_Types].xml', ct.toString());
  add(
    '_rels/.rels',
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
    '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
    '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
    '</Relationships>',
  );
  final wb = StringBuffer('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets>');
  final rels = StringBuffer('<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">');
  for (var i = 0; i < sheets.length; i++) {
    wb.write('<sheet name="${_esc(names[i])}" sheetId="${i + 1}" r:id="rId${i + 1}"/>');
    rels.write('<Relationship Id="rId${i + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet${i + 1}.xml"/>');
  }
  rels.write('<Relationship Id="rId${sheets.length + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/></Relationships>');
  wb.write('</sheets></workbook>');
  add('xl/workbook.xml', wb.toString());
  add('xl/_rels/workbook.xml.rels', rels.toString());
  add(
    'xl/styles.xml',
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
    '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
    '<numFmts count="1"><numFmt numFmtId="164" formatCode="yyyy\\-mm\\-dd\\ hh:mm:ss"/></numFmts>'
    '<fonts count="2"><font><sz val="11"/><name val="Calibri"/></font><font><b/><sz val="11"/><name val="Calibri"/></font></fonts>'
    '<fills count="3"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill>'
    '<fill><patternFill patternType="solid"><fgColor rgb="FFE5E5E5"/><bgColor indexed="64"/></patternFill></fill></fills>'
    '<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>'
    '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
    '<cellXfs count="3">'
    '<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>'
    '<xf numFmtId="0" fontId="1" fillId="2" borderId="0" xfId="0" applyFont="1" applyFill="1"/>'
    '<xf numFmtId="164" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/>'
    '</cellXfs><cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles></styleSheet>',
  );
  return Uint8List.fromList(ZipEncoder().encode(a));
}
