import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import 'db.dart';
import 'repo.dart';
import 'work_repo.dart';

/// Eintragstyp für „Kein Plausifehler“ (wird mit abgeglichen).
const plausiOkType = 'plausiok';

/// Ausgeblendete Befunde der Datenprüfung (gesamt und Finanzen).
extension PlausiRepo on Repo {
  static String idOf(String key) => 'po-${sha1.convert(utf8.encode(key)).toString().substring(0, 20)}';

  Stream<List<Entry>> watchDismissed() =>
      (db.select(db.entries)..where((t) => t.type.equals(plausiOkType) & t.deleted.equals(false))).watch();

  static Set<String> keysOf(Iterable<Entry> rows) {
    final out = <String>{};
    for (final e in rows) {
      try {
        final k = (jsonDecode(e.data) as Map)['key'];
        if (k is String) out.add(k);
      } catch (_) {}
    }
    return out;
  }

  /// Merkt den Befund als „Kein Plausifehler“. [label] erscheint in der Liste der ausgeblendeten.
  Future<void> dismissFinding(String key, String label) =>
      putEntry(idOf(key), plausiOkType, label, {'key': key});

  /// Der Befund wird wieder geprüft.
  Future<void> restoreFinding(String entryId) async {
    final s = await stamp();
    await db.customUpdate(
      'UPDATE entries SET deleted = 1, updated_at = ?, updated_by = ? WHERE id = ?',
      variables: [Variable(s), Variable(deviceId), Variable(entryId)],
      updates: {db.entries},
    );
  }
}
