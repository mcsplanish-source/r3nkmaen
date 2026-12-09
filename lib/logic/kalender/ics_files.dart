import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// Ein Kalender aus einer Importdatei.
class IcsSource {
  const IcsSource(this.name, this.text);

  final String name;
  final String text;
}

/// Liest eine .ics-Datei oder eine ZIP-Datei mit .ics-Dateien (Google-Export).
List<IcsSource> readIcsSources(Uint8List bytes, {String fallbackName = 'Kalender'}) {
  final isZip = bytes.length > 4 && bytes[0] == 0x50 && bytes[1] == 0x4B;
  if (!isZip) {
    final text = utf8.decode(bytes, allowMalformed: true);
    if (!text.contains('BEGIN:VCALENDAR')) throw const FormatException('Keine .ics-Datei.');
    return [IcsSource(fallbackName, text)];
  }
  final archive = ZipDecoder().decodeBytes(bytes);
  final out = <IcsSource>[];
  for (final f in archive.files) {
    if (!f.isFile || !f.name.toLowerCase().endsWith('.ics')) continue;
    final name = f.name.split('/').last.replaceAll(RegExp(r'\.ics$', caseSensitive: false), '');
    out.add(IcsSource(name, utf8.decode(f.content, allowMalformed: true)));
  }
  if (out.isEmpty) throw const FormatException('Die ZIP-Datei enthält keine .ics-Dateien.');
  return out;
}
