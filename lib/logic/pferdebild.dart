import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Längste Seite eines gespeicherten Pferdebilds in Pixeln.
const pferdebildMaxPx = 512;

/// JPEG-Qualität (0–100) beim Speichern.
const pferdebildQualitaet = 82;

/// Verkleinert ein Foto für die Pferdeliste und den Steckbrief.
///
/// * Dreht das Bild so, wie die Kamera es vermerkt hat (Hochformat bleibt Hochformat).
/// * Längste Seite höchstens [maxPx] Pixel, kleinere Bilder bleiben so groß.
/// * Speichert neu als JPEG und lässt dabei alle Metadaten weg (GPS-Ort, Aufnahmezeit,
///   Kameramodell ...).
///
/// Liefert null, wenn die Datei kein lesbares Bild ist.
Uint8List? pferdebildVerkleinern(Uint8List roh, {int maxPx = pferdebildMaxPx, int qualitaet = pferdebildQualitaet}) {
  img.Image? bild;
  try {
    bild = img.decodeImage(roh);
  } catch (_) {
    return null;
  }
  if (bild == null) return null;
  bild = img.bakeOrientation(bild);
  final lang = bild.width > bild.height ? bild.width : bild.height;
  if (lang > maxPx) {
    bild = bild.width >= bild.height
        ? img.copyResize(bild, width: maxPx, interpolation: img.Interpolation.average)
        : img.copyResize(bild, height: maxPx, interpolation: img.Interpolation.average);
  }
  // Durchsichtige Bilder (PNG) auf Weiß legen, JPEG kennt keine Transparenz.
  if (bild.hasAlpha) {
    final weiss = img.Image(width: bild.width, height: bild.height, numChannels: 3)
      ..clear(img.ColorRgb8(255, 255, 255));
    bild = img.compositeImage(weiss, bild);
  }
  bild.exif = img.ExifData();
  bild.iccProfile = null;
  bild.textData = null;
  return Uint8List.fromList(img.encodeJpg(bild, quality: qualitaet));
}

/// Argument für `compute`: verkleinert im Hintergrund, damit die Oberfläche nicht ruckelt.
Uint8List? pferdebildVerkleinernIsolate(Uint8List roh) => pferdebildVerkleinern(roh);

/// Längste Seite eines Beleg-Fotos: groß genug, dass ein Kassenbon lesbar bleibt.
const belegMaxPx = 1600;

/// JPEG-Qualität der Beleg-Fotos.
const belegQualitaet = 78;

/// Verkleinert ein Beleg-Foto (Kassenbon, Rechnung) wie [pferdebildVerkleinern], nur größer,
/// damit Beträge und Kleingedrucktes lesbar bleiben. Metadaten (GPS ...) fallen weg.
Uint8List? belegVerkleinern(Uint8List roh) => pferdebildVerkleinern(roh, maxPx: belegMaxPx, qualitaet: belegQualitaet);
