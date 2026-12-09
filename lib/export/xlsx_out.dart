import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import 'report_doc.dart';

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

final _numRe = RegExp(r'^-?\d{1,15}(,\d+)?$');

/// Schreibt die Auswertung als einfache Excel-Datei (ein Blatt, Blöcke untereinander).
Uint8List buildXlsx(ReportDoc doc) {
  final fills = <int>[]; // ARGB, Index + 4 = Stil
  int styleOfFill(int argb) {
    var i = fills.indexOf(argb);
    if (i < 0) {
      fills.add(argb);
      i = fills.length - 1;
    }
    return i + 4;
  }

  // Stile: 0 normal, 1 fett, 2 Kopf (fett, grau), 3 Titel
  final rows = StringBuffer();
  var r = 0;
  final widths = <int, int>{};
  void note(int c, String v) {
    final w = v.length + 2;
    if (w > (widths[c] ?? 0)) widths[c] = w > 60 ? 60 : w;
  }

  void cell(StringBuffer sb, int c, String v, int style, {bool allowNumber = true}) {
    final ref = '${_col(c)}$r';
    if (v.isEmpty && style == 0) return;
    note(c, v);
    if (allowNumber && _numRe.hasMatch(v)) {
      sb.write('<c r="$ref" s="$style"><v>${v.replaceAll(',', '.')}</v></c>');
    } else {
      sb.write('<c r="$ref" s="$style" t="inlineStr"><is><t xml:space="preserve">${_esc(v)}</t></is></c>');
    }
  }

  void line(List<(String, int)> cells) {
    r++;
    final sb = StringBuffer('<row r="$r">');
    for (var c = 0; c < cells.length; c++) {
      cell(sb, c, cells[c].$1, cells[c].$2);
    }
    sb.write('</row>');
    rows.write(sb);
  }

  void blank() => r++;

  line([(doc.title, 3)]);
  if (doc.subtitle != null) line([(doc.subtitle!, 0)]);
  for (final b in doc.blocks) {
    blank();
    if (b.heading != null) line([(b.heading!, 1)]);
    for (final l in b.lines) {
      line([(l, 0)]);
    }
    final t = b.table;
    if (t == null) continue;
    line([for (final c in t.columns) (c, 2)]);
    for (var i = 0; i < t.rows.length; i++) {
      final last = t.boldLast && i == t.rows.length - 1;
      line([
        for (var c = 0; c < t.rows[i].length; c++)
          (t.rows[i][c], (t.fills != null && t.fills![i][c] != null) ? styleOfFill(t.fills![i][c]!) : (last ? 1 : 0)),
      ]);
    }
  }
  // Spaltenbreiten der Titelzeile nicht mitzählen (Titel läuft über)
  final cols = StringBuffer('<cols>');
  final keys = widths.keys.toList()..sort();
  for (final c in keys) {
    cols.write('<col min="${c + 1}" max="${c + 1}" width="${widths[c]}" customWidth="1"/>');
  }
  cols.write('</cols>');

  final sheet = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
      '${keys.isEmpty ? '' : cols}<sheetData>$rows</sheetData></worksheet>';

  final fillXml = StringBuffer(
      '<fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill>'
      '<fill><patternFill patternType="solid"><fgColor rgb="FFE5E5E5"/><bgColor indexed="64"/></patternFill></fill>');
  for (final f in fills) {
    fillXml.write(
        '<fill><patternFill patternType="solid"><fgColor rgb="${f.toRadixString(16).toUpperCase().padLeft(8, 'F')}"/><bgColor indexed="64"/></patternFill></fill>');
  }
  final xfs = StringBuffer()
    ..write('<xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>')
    ..write('<xf numFmtId="0" fontId="1" fillId="0" borderId="0" xfId="0" applyFont="1"/>')
    ..write('<xf numFmtId="0" fontId="1" fillId="2" borderId="0" xfId="0" applyFont="1" applyFill="1"/>')
    ..write('<xf numFmtId="0" fontId="2" fillId="0" borderId="0" xfId="0" applyFont="1"/>');
  for (var i = 0; i < fills.length; i++) {
    xfs.write('<xf numFmtId="0" fontId="0" fillId="${i + 3}" borderId="0" xfId="0" applyFill="1"/>');
  }
  final styles = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
      '<fonts count="3"><font><sz val="11"/><name val="Calibri"/></font>'
      '<font><b/><sz val="11"/><name val="Calibri"/></font>'
      '<font><b/><sz val="14"/><name val="Calibri"/></font></fonts>'
      '<fills count="${3 + fills.length}">$fillXml</fills>'
      '<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>'
      '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>'
      '<cellXfs count="${4 + fills.length}">$xfs</cellXfs>'
      '<cellStyles count="1"><cellStyle name="Normal" xfId="0" builtinId="0"/></cellStyles></styleSheet>';

  const ct = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
      '<Default Extension="xml" ContentType="application/xml"/>'
      '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>'
      '<Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>'
      '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>'
      '</Types>';
  const rootRels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>'
      '</Relationships>';
  final name = _esc(doc.title.length > 31 ? doc.title.substring(0, 31) : doc.title).replaceAll(RegExp(r'[\\/?*\[\]:]'), '-');
  final wb = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
      'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
      '<sheets><sheet name="$name" sheetId="1" r:id="rId1"/></sheets></workbook>';
  const wbRels = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>'
      '<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>'
      '</Relationships>';

  final a = Archive();
  void add(String path, String content) => a.addFile(ArchiveFile.bytes(path, utf8.encode(content)));
  add('[Content_Types].xml', ct);
  add('_rels/.rels', rootRels);
  add('xl/workbook.xml', wb);
  add('xl/_rels/workbook.xml.rels', wbRels);
  add('xl/styles.xml', styles);
  add('xl/worksheets/sheet1.xml', sheet);
  return Uint8List.fromList(ZipEncoder().encode(a));
}
