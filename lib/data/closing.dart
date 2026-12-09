import 'repo.dart';

const closingKey = 'abschluss';

/// Abschlusstag: Alles bis einschließlich diesem Datum ist gesperrt (Buchungen, Dienste,
/// Sport, Reiteinheiten, Gewichte). Die Sperre sitzt als Trigger in der Datenbank,
/// gilt also für jede Eingabe, auch für Löschen und Importe.
extension Closing on Repo {
  /// Der Abschlusstag (JJJJ-MM-TT) oder null, wenn keiner gesetzt ist.
  Future<String?> closingDate() async {
    final v = await setting(closingKey);
    return (v == null || v.isEmpty) ? null : v;
  }

  Future<void> setClosingDate(String? iso) => setSetting(closingKey, iso ?? '');

  /// Ist das Datum gesperrt?
  Future<bool> isClosed(String? iso) async {
    final c = await closingDate();
    return c != null && iso != null && iso.compareTo(c) <= 0;
  }

  /// Führt [action] aus, ohne dass die Sperre greift. Nur für Abgleich zwischen Geräten und für
  /// Zuordnungsregeln (z. B. „einmaliger Posten“, Pferd-Zuordnung), die weder Datum noch Betrag ändern.
  Future<T> withLockBypass<T>(Future<T> Function() action) async {
    await db.customStatement("INSERT OR REPLACE INTO local_meta (key, value) VALUES ('lockBypass', '1')");
    try {
      return await action();
    } finally {
      await db.customStatement("INSERT OR REPLACE INTO local_meta (key, value) VALUES ('lockBypass', '0')");
    }
  }
}

/// Erkennt den Fehler der Datenbank-Sperre.
bool isClosingError(Object e) => e.toString().contains('Abschlusstag');
