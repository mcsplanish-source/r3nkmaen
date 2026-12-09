import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// Kleine Excel-Mappe für Tests mit erfundenen Daten (mehrere Blätter).
/// Werte: String (Text), num (Zahl), DateTime (Datum bzw. Datum mit Uhrzeit),
/// [XTime] (Uhrzeit/Dauer als Tagesbruchteil wie in Excel).
class XlsxFixture {
  final _sheets = <String, Map<int, Map<int, Object>>>{};

  /// Setzt eine Zelle (Zeile und Spalte ab 1, wie in Excel).
  void set(String sheet, int row, int col, Object value) =>
      ((_sheets[sheet] ??= {})[row] ??= {})[col] = value;

  /// Setzt mehrere Zellen einer Zeile ab Spalte [fromCol]; null bleibt leer.
  void row(String sheet, int row, List<Object?> values, {int fromCol = 1}) {
    for (var i = 0; i < values.length; i++) {
      final v = values[i];
      if (v != null) set(sheet, row, fromCol + i, v);
    }
  }

  /// Legt ein leeres Blatt an (falls nur der Name gebraucht wird).
  void sheet(String name) => _sheets[name] ??= {};

  Uint8List bytes() {
    final a = Archive();
    void add(String path, String text) {
      a.addFile(ArchiveFile.bytes(path, utf8.encode(text)));
    }

    final names = _sheets.keys.toList();
    add('[Content_Types].xml',
        '<?xml version="1.0" encoding="UTF-8"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/></Types>');
    add('xl/workbook.xml',
        '<?xml version="1.0" encoding="UTF-8"?><workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><sheets>'
        '${[for (var i = 0; i < names.length; i++) '<sheet name="${_esc(names[i])}" sheetId="${i + 1}" r:id="rId${i + 1}"/>'].join()}'
        '</sheets></workbook>');
    add('xl/_rels/workbook.xml.rels',
        '<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '${[for (var i = 0; i < names.length; i++) '<Relationship Id="rId${i + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet${i + 1}.xml"/>'].join()}'
        '</Relationships>');
    // Stil 0 normal, 1 Datum (14), 2 Datum mit Uhrzeit (22), 3 Uhrzeit (Zahl, kein Datum)
    add('xl/styles.xml',
        '<?xml version="1.0" encoding="UTF-8"?><styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">'
        '<cellXfs count="4"><xf numFmtId="0"/><xf numFmtId="14"/><xf numFmtId="22"/><xf numFmtId="0"/></cellXfs></styleSheet>');
    for (var i = 0; i < names.length; i++) {
      final rows = _sheets[names[i]]!;
      final sb = StringBuffer(
          '<?xml version="1.0" encoding="UTF-8"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>');
      for (final r in rows.keys.toList()..sort()) {
        sb.write('<row r="$r">');
        final cells = rows[r]!;
        for (final c in cells.keys.toList()..sort()) {
          final ref = '${_col(c)}$r';
          final v = cells[c]!;
          if (v is String) {
            sb.write('<c r="$ref" t="inlineStr"><is><t xml:space="preserve">${_esc(v)}</t></is></c>');
          } else if (v is num) {
            sb.write('<c r="$ref"><v>$v</v></c>');
          } else if (v is DateTime) {
            final withTime = v.hour != 0 || v.minute != 0 || v.second != 0 || v.millisecond != 0;
            sb.write('<c r="$ref" s="${withTime ? 2 : 1}"><v>${_serial(v)}</v></c>');
          } else if (v is XTime) {
            sb.write('<c r="$ref" s="3"><v>${v.seconds / 86400}</v></c>');
          } else {
            throw ArgumentError('Unbekannter Zellwert: $v');
          }
        }
        sb.write('</row>');
      }
      sb.write('</sheetData></worksheet>');
      add('xl/worksheets/sheet${i + 1}.xml', sb.toString());
    }
    return Uint8List.fromList(ZipEncoder().encode(a));
  }

  static double _serial(DateTime d) {
    final u = DateTime.utc(d.year, d.month, d.day, d.hour, d.minute, d.second, d.millisecond);
    return u.difference(DateTime.utc(1899, 12, 30)).inMilliseconds / 86400000;
  }

  static String _col(int c) {
    var s = '';
    var n = c;
    while (n > 0) {
      final r = (n - 1) % 26;
      s = String.fromCharCode(65 + r) + s;
      n = (n - 1) ~/ 26;
    }
    return s;
  }

  static String _esc(String s) =>
      s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');
}

/// Uhrzeit oder Dauer, in Excel als Bruchteil eines Tages gespeichert.
class XTime {
  const XTime(int h, [int m = 0, int s = 0]) : seconds = h * 3600 + m * 60 + s;
  const XTime.minutes(int m) : seconds = m * 60;
  final int seconds;
}
