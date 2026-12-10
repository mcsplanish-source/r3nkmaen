import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/closing.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/kalender_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/logic/kalender/recurrence.dart';
import 'package:eigene_app/logic/kalender/termin.dart';
import 'package:flutter_test/flutter_test.dart';

// Alle Daten in diesen Tests sind erfunden.

Termin t(String id, String s, String e, {Recurrence? rec}) =>
    Termin(id: id, title: 'Test $id', start: DateTime.parse(s), end: DateTime.parse(e), recurrence: rec);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('Abschlusstag sperrt Einzeltermine, Serien bleiben änderbar', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    final alt = await repo.saveTermin(t('', '2025-06-01T10:00', '2025-06-01T11:00'));
    final serie = await repo.saveTermin(t('', '2025-01-06T08:00', '2025-01-06T09:00',
        rec: const Recurrence(freq: RecurrenceFreq.weekly, interval: 1)));
    await repo.setClosingDate('2025-12-31');

    await expectLater(repo.saveTermin(t('', '2025-12-31T10:00', '2025-12-31T11:00')), throwsA(predicate(isClosingError)));
    await expectLater(repo.saveTermin(t(alt, '2025-06-01T10:00', '2025-06-01T12:00')), throwsA(predicate(isClosingError)));
    await expectLater(repo.deleteTermin(alt), throwsA(predicate(isClosingError)));
    // Neuer Einzeltermin nach dem Abschlusstag geht; ihn in die Sperre zu verschieben nicht.
    final neu = await repo.saveTermin(t('', '2026-01-02T10:00', '2026-01-02T11:00'));
    await expectLater(repo.saveTermin(t(neu, '2025-01-02T10:00', '2025-01-02T11:00')), throwsA(predicate(isClosingError)));
    // Die laufende Serie bleibt änderbar.
    await repo.saveTermin(t(serie, '2025-01-06T08:00', '2025-01-06T10:00', rec: const Recurrence(freq: RecurrenceFreq.weekly, interval: 1)));
    await repo.setClosingDate(null);
    await repo.deleteTermin(alt);
    await db.close();
  });
}
