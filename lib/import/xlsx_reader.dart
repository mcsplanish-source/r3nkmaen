import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

/// Ein Tabellenblatt: nur die Werte (bei Formeln der zuletzt berechnete Wert).
/// Zeilen und Spalten zählen ab 1, wie in Excel.
class XSheet {
  XSheet(this.name, this._cells, this.maxRow, this.maxCol);

  final String name;
  final Map<int, Map<int, Object?>> _cells;
  final int maxRow;
  final int maxCol;

  Object? at(int row, int col) => _cells[row]?[col];

  /// Text (Zahlen ohne unnötige Nachkommastellen), leer = null.
  String? text(int row, int col) {
    final v = at(row, col);
    if (v == null) return null;
    if (v is DateTime) return v.toIso8601String().substring(0, 10);
    if (v is double) {
      if (v == v.roundToDouble()) return v.round().toString();
      return v.toString();
    }
    final s = v.toString().trim();
    return s.isEmpty ? null : s;
  }

  double? number(int row, int col) {
    final v = at(row, col);
    if (v is double) return v;
    if (v is String) return double.tryParse(v.replaceAll(',', '.'));
    return null;
  }

  int? integer(int row, int col) => number(row, col)?.round();

  /// Datum als JJJJ-MM-TT oder null.
  /// Datum mit Uhrzeit (UTC-Angabe ohne Zeitzonenumrechnung) oder null.
  DateTime? dateTime(int row, int col) {
    final v = at(row, col);
    return v is DateTime ? v : null;
  }

  String? date(int row, int col) {
    final v = at(row, col);
    if (v is DateTime) return v.toIso8601String().substring(0, 10);
    return null;
  }

  bool rowHasData(int row, {int fromCol = 1, int? toCol}) {
    final r = _cells[row];
    if (r == null) return false;
    final end = toCol ?? maxCol;
    for (var c = fromCol; c <= end; c++) {
      final v = r[c];
      if (v != null && !(v is String && v.trim().isEmpty)) return true;
    }
    return false;
  }
}

/// Liest eine .xlsx-Datei (nur Werte, keine Formeln) ohne Excel.
class XlsxBook {
  XlsxBook._(this._archive, this._sheetPaths, this._shared, this._dateStyles);

  final Archive _archive;
  final Map<String, String> _sheetPaths; // Blattname -> Pfad im Archiv
  final List<String> _shared;
  final Set<int> _dateStyles; // Zellformat-Nummern, die Datumsformate sind
  final Map<String, XSheet> _cache = {};

  List<String> get sheetNames => _sheetPaths.keys.toList();

  static XlsxBook open(Uint8List bytes) {
    final archive = ZipDecoder().decodeBytes(bytes);
    String? read(String path) {
      final f = archive.findFile(path);
      if (f == null) return null;
      return _utf8(f.content as List<int>);
    }

    // Blattnamen -> Dateien
    final wb = XmlDocument.parse(read('xl/workbook.xml')!);
    final rels = XmlDocument.parse(read('xl/_rels/workbook.xml.rels')!);
    final relTarget = <String, String>{};
    for (final r in rels.findAllElements('Relationship')) {
      relTarget[r.getAttribute('Id')!] = r.getAttribute('Target')!;
    }
    final sheetPaths = <String, String>{};
    for (final s in wb.findAllElements('sheet')) {
      final rid = s.attributes
          .firstWhere((a) => a.name.local == 'id' && a.name.prefix == 'r')
          .value;
      var target = relTarget[rid]!;
      target = target.startsWith('/') ? target.substring(1) : 'xl/$target';
      sheetPaths[s.getAttribute('name')!] = target;
    }

    // Gemeinsame Texte
    final shared = <String>[];
    final ss = read('xl/sharedStrings.xml');
    if (ss != null) {
      for (final si in XmlDocument.parse(ss).findAllElements('si')) {
        shared.add(si.findAllElements('t').map((t) => t.innerText).join());
      }
    }

    // Datumsformate
    final dateStyles = <int>{};
    final styles = read('xl/styles.xml');
    if (styles != null) {
      final doc = XmlDocument.parse(styles);
      final custom = <int, String>{};
      for (final n in doc.findAllElements('numFmt')) {
        custom[int.parse(n.getAttribute('numFmtId')!)] = n.getAttribute('formatCode') ?? '';
      }
      final xfs = doc.findAllElements('cellXfs').firstOrNull;
      if (xfs != null) {
        var i = 0;
        for (final xf in xfs.findElements('xf')) {
          final id = int.tryParse(xf.getAttribute('numFmtId') ?? '0') ?? 0;
          if (_isDateFormat(id, custom[id])) dateStyles.add(i);
          i++;
        }
      }
    }
    return XlsxBook._(archive, sheetPaths, shared, dateStyles);
  }

  static String _utf8(List<int> bytes) => utf8.decode(bytes, allowMalformed: true);

  static bool _isDateFormat(int id, String? code) {
    if ((id >= 14 && id <= 22) || (id >= 27 && id <= 36) || (id >= 45 && id <= 47) || (id >= 50 && id <= 58)) {
      return true;
    }
    if (code == null) return false;
    // Text in Anführungszeichen und eckige Klammern ignorieren
    final c = code
        .replaceAll(RegExp(r'"[^"]*"'), '')
        .replaceAll(RegExp(r'\[[^\]]*\]'), '')
        .replaceAll(RegExp(r'\\.'), '')
        .toLowerCase();
    if (c == 'general') return false;
    return c.contains('d') || c.contains('y');
  }

  XSheet? sheet(String name) {
    if (_cache.containsKey(name)) return _cache[name];
    final path = _sheetPaths[name];
    if (path == null) return null;
    final f = _archive.findFile(path);
    if (f == null) return null;
    final doc = XmlDocument.parse(_utf8(f.content as List<int>));
    final cells = <int, Map<int, Object?>>{};
    var maxRow = 0, maxCol = 0;
    for (final c in doc.findAllElements('c')) {
      final ref = c.getAttribute('r');
      if (ref == null) continue;
      final (row, col) = _parseRef(ref);
      final t = c.getAttribute('t');
      final vEl = c.getElement('v');
      Object? value;
      if (t == 'inlineStr') {
        value = c.findAllElements('t').map((e) => e.innerText).join();
      } else if (vEl != null) {
        final raw = vEl.innerText;
        switch (t) {
          case 's':
            value = _shared[int.parse(raw)];
          case 'str':
            value = raw;
          case 'b':
            value = raw == '1';
          case 'e':
            value = null;
          default:
            final d = double.tryParse(raw);
            if (d != null && _dateStyles.contains(int.tryParse(c.getAttribute('s') ?? '0') ?? 0)) {
              value = _excelDate(d);
            } else {
              value = d;
            }
        }
      }
      if (value == null) continue;
      if (value is String && value.isEmpty) continue;
      (cells[row] ??= {})[col] = value;
      if (row > maxRow) maxRow = row;
      if (col > maxCol) maxCol = col;
    }
    return _cache[name] = XSheet(name, cells, maxRow, maxCol);
  }

  /// Gibt den Speicher eines Blattes wieder frei (große Mappen).
  void release(String name) => _cache.remove(name);

  static DateTime _excelDate(double serial) {
    // mit Uhrzeit (Bruchteil des Tages), auf Millisekunden gerundet
    final ms = ((serial - serial.floor()) * 86400000).round();
    return DateTime.utc(1899, 12, 30).add(Duration(days: serial.floor(), milliseconds: ms));
  }

  static (int, int) _parseRef(String ref) {
    var i = 0, col = 0;
    while (i < ref.length) {
      final u = ref.codeUnitAt(i);
      if (u >= 65 && u <= 90) {
        col = col * 26 + (u - 64);
        i++;
      } else {
        break;
      }
    }
    return (int.parse(ref.substring(i)), col);
  }
}
