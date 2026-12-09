import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Wo liegen die Daten?
///
/// * **Portabel** (Windows): Liegt neben der Programmdatei eine Datei
///   `portable.txt`, werden Datenbank und Sicherungen im Ordner `daten` neben
///   dem Programm gespeichert. Der ganze Ordner lässt sich dann zum Beispiel
///   auf einen USB-Stick kopieren und überall starten.
/// * Sonst: im Benutzerordner des Geräts (normale Installation, Android).
class DataLocation {
  const DataLocation(this.directory, {required this.portable});

  final Directory directory;
  final bool portable;

  static const markerName = 'portable.txt';
  static const portableFolder = 'daten';

  /// Für Tests und die eigentliche Auswahl: [exeDir] ist der Ordner der
  /// Programmdatei, [fallback] der normale Datenordner.
  static DataLocation resolve({required Directory? exeDir, required Directory fallback}) {
    if (exeDir != null && File(p.join(exeDir.path, markerName)).existsSync()) {
      return DataLocation(Directory(p.join(exeDir.path, portableFolder)), portable: true);
    }
    return DataLocation(fallback, portable: false);
  }

  static Future<DataLocation> find() async {
    final exeDir = Platform.isWindows ? File(Platform.resolvedExecutable).parent : null;
    final support = await getApplicationSupportDirectory();
    final loc = resolve(exeDir: exeDir, fallback: support);
    await loc.directory.create(recursive: true);
    return loc;
  }
}
