import 'package:flutter/foundation.dart';

import 'repo.dart';

/// Ist der Schreibschutz an? (Oberfläche zeigt dann einen Hinweis.)
final ValueNotifier<bool> writeProtected = ValueNotifier<bool>(false);

const writeProtectKey = 'schreibschutz';

/// Schreibschutz: Die Datenbankverbindung wird auf „nur lesen“ gestellt. So ist
/// wirklich jede Änderung gesperrt (Eingabemasken, Löschen, Abgleich, Import),
/// nicht nur die Schaltflächen.
extension WriteGuard on Repo {
  Future<void> _setQueryOnly(bool on) => db.customStatement('PRAGMA query_only = ${on ? 'ON' : 'OFF'}');

  /// Beim Start: gemerkten Zustand herstellen.
  Future<void> applyWriteProtect() async {
    final on = await localValue(writeProtectKey) == '1';
    if (on) await _setQueryOnly(true);
    writeProtected.value = on;
  }

  Future<void> setWriteProtect(bool on) async {
    if (on) {
      await setLocalValue(writeProtectKey, '1');
      await _setQueryOnly(true);
    } else {
      await _setQueryOnly(false);
      await setLocalValue(writeProtectKey, '0');
    }
    writeProtected.value = on;
  }
}

/// Erkennt den Fehler, der entsteht, wenn bei Schreibschutz etwas geändert werden soll.
bool isWriteProtectError(Object e) {
  final t = e.toString().toLowerCase();
  return writeProtected.value && (t.contains('readonly') || t.contains('read-only') || t.contains('query_only'));
}
