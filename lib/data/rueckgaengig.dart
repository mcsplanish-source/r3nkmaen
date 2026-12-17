import 'package:drift/drift.dart';

import 'changelog.dart';
import 'db.dart';
import 'repo.dart';

/// Rückgängig machen der letzten Aktion (Löschen, Mehrfachänderung, Kopie).
///
/// Jede Änderung an den Daten landet über Trigger im Änderungsprotokoll, mit dem
/// Stand davor. Vor der Aktion wird die letzte Protokollnummer gemerkt; Rückgängig
/// stellt alle seither auf diesem Gerät protokollierten Änderungen in umgekehrter
/// Reihenfolge wieder her (Angelegtes wird gelöscht, Gelöschtes kommt zurück).
/// Das ist selbst eine Änderung und kommt beim Abgleich auf die anderen Geräte.
extension Rueckgaengig on Repo {
  /// Merkpunkt vor einer Aktion.
  Future<int> rueckMarke() async {
    final r = await db.customSelect('SELECT IFNULL(MAX(id), 0) AS m FROM change_log').getSingle();
    return r.read<int>('m');
  }

  Future<List<ChangeLogData>> _seit(int marke) => (db.select(db.changeLog)
        ..where((t) => t.id.isBiggerThanValue(marke) & t.byDevice.equals(deviceId))
        ..orderBy([(t) => OrderingTerm.desc(t.id)]))
      .get();

  /// Wie viele Änderungen seit [marke] auf diesem Gerät entstanden sind.
  Future<int> aenderungenSeit(int marke) async => (await _seit(marke)).length;

  /// Nimmt alle Änderungen seit [marke] zurück. Ergebnis: Anzahl der zurückgenommenen
  /// Änderungen. Scheitert eine (zum Beispiel am Abschlusstag), bleibt alles, wie es war,
  /// und der Fehler wird weitergegeben.
  Future<int> rueckgaengigSeit(int marke) async {
    final liste = await _seit(marke);
    if (liste.isEmpty) return 0;
    final log = ChangeLogService(this);
    await db.transaction(() async {
      for (final e in liste) {
        await log.restore(e);
      }
    });
    return liste.length;
  }
}
