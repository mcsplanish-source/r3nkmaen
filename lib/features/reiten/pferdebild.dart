import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show compute, visibleForTesting;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../logic/pferdebild.dart';
import '../../ui/horseshoe.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';

/// Woher das Bild kommt.
enum BildQuelle { galerie, kamera }

/// Kamera gibt es nur am Handy; am PC öffnet „Bild wählen“ die Dateiauswahl.
bool get kameraVerfuegbar => Platform.isAndroid || Platform.isIOS;

/// Für Tests: ersetzt Galerie, Kamera und Dateiauswahl (liefert die Rohbytes).
@visibleForTesting
Future<Uint8List?> Function(BildQuelle quelle)? bildAuswahlFuerTests;

Future<Uint8List?> _rohbild(BildQuelle quelle, String titel) async {
  final test = bildAuswahlFuerTests;
  if (test != null) return test(quelle);
  if (Platform.isAndroid || Platform.isIOS) {
    // Android-Fotoauswahl bzw. Kamera-App: die App sieht nur das eine gewählte Bild
    // und braucht dafür keine Berechtigung.
    final x = await ImagePicker().pickImage(
      source: quelle == BildQuelle.kamera ? ImageSource.camera : ImageSource.gallery,
      requestFullMetadata: false,
    );
    return x?.readAsBytes();
  }
  final f = await FilePicker.pickFile(dialogTitle: titel, type: FileType.image);
  final path = f?.path;
  if (path == null) return null;
  return File(path).readAsBytes();
}

/// Lässt ein Bild wählen oder aufnehmen und liefert es verkleinert (JPEG ohne Metadaten).
/// null = abgebrochen oder nicht lesbar (dann gibt es einen Hinweis).
///
/// [verkleinern] muss eine Funktion auf oberster Ebene sein (läuft im Hintergrund);
/// Standard ist das Pferdebild (512 px), für Belege [belegVerkleinern].
Future<Uint8List?> bildHolen(BuildContext context, BildQuelle quelle,
    {Uint8List? Function(Uint8List) verkleinern = pferdebildVerkleinernIsolate,
    String titel = 'Bild für das Pferd auswählen'}) async {
  final Uint8List? roh;
  try {
    roh = await _rohbild(quelle, titel);
  } catch (e) {
    if (context.mounted) toast(context, 'Das Bild konnte nicht geöffnet werden.');
    return null;
  }
  if (roh == null) return null;
  final klein = bildAuswahlFuerTests != null ? verkleinern(roh) : await compute(verkleinern, roh);
  if (klein == null && context.mounted) toast(context, 'Diese Datei ist kein lesbares Bild (JPEG, PNG, WebP ...).');
  return klein;
}

/// Rundes Pferdebild; ohne Bild das Hufeisen wie bisher.
class PferdAvatar extends StatelessWidget {
  const PferdAvatar({super.key, this.bild, this.radius = 20});
  final Uint8List? bild;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final b = bild;
    if (b == null) {
      return CircleAvatar(
          radius: radius,
          backgroundColor: AppColors.petrol,
          child: HorseshoeIcon(color: Colors.white, size: radius));
    }
    return CircleAvatar(radius: radius, backgroundColor: AppColors.petrol, backgroundImage: MemoryImage(b));
  }
}

/// Bildbereich oben im Steckbrief: Vorschau und Knöpfe zum Wählen, Fotografieren, Entfernen.
class PferdebildFeld extends StatelessWidget {
  const PferdebildFeld({super.key, required this.bild, required this.onNeu, required this.onEntfernen});
  final Uint8List? bild;
  final ValueChanged<Uint8List> onNeu;
  final VoidCallback onEntfernen;

  Future<void> _holen(BuildContext context, BildQuelle q) async {
    final b = await bildHolen(context, q);
    if (b != null) onNeu(b);
  }

  @override
  Widget build(BuildContext context) {
    final b = bild;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          GestureDetector(
            onTap: b == null
                ? null
                : () => showDialog<void>(
                      context: context,
                      builder: (c) => Dialog(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(onTap: () => Navigator.pop(c), child: Image.memory(b, fit: BoxFit.contain)),
                      ),
                    ),
            child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              key: const ValueKey('pferdebild-vorschau'),
              width: 120,
              height: 120,
              color: AppColors.petrol,
              child: b == null
                  ? Center(child: HorseshoeIcon(color: Colors.white, size: 48))
                  : Image.memory(b, fit: BoxFit.cover, gaplessPlayback: true),
            ),
          ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _holen(context, BildQuelle.galerie),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: Text(b == null ? 'Bild wählen' : 'Bild ändern'),
                ),
                if (kameraVerfuegbar)
                  OutlinedButton.icon(
                    onPressed: () => _holen(context, BildQuelle.kamera),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Foto aufnehmen'),
                  ),
                if (b != null)
                  TextButton.icon(
                    onPressed: onEntfernen,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Bild entfernen'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
