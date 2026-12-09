import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/closing.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/finance_repo.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sport_repo.dart';
import 'package:flutter_test/flutter_test.dart';

BookingsCompanion booking(String date, double amt, {String acc = 'A'}) => BookingsCompanion(
    date: Value(date), year: Value(int.parse(date.substring(0, 4))), account: Value(acc),
    category: const Value('X'), amount: Value(amt), kind: const Value('Ausgabe'));

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('Abschlusstag sperrt Anlegen, Ändern und Löschen bis zum Datum', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    final id = await repo.saveBooking(data: booking('2025-06-01', 10));
    await repo.saveRun(data: SportRunsCompanion(date: const Value('2025-12-31'), km: const Value(5)));
    await repo.setClosingDate('2025-12-31');

    await expectLater(repo.saveBooking(data: booking('2025-12-31', 5)), throwsA(predicate(isClosingError)));
    await expectLater(repo.saveBooking(id: id, data: const BookingsCompanion(amount: Value(99))), throwsA(predicate(isClosingError)));
    await expectLater(repo.softDelete(db.bookings, id), throwsA(predicate(isClosingError)));
    // Datum in die Sperre verschieben ist ebenfalls gesperrt
    final ok = await repo.saveBooking(data: booking('2026-01-01', 7));
    await expectLater(repo.saveBooking(id: ok, data: const BookingsCompanion(date: Value('2025-01-01'))), throwsA(predicate(isClosingError)));
    await expectLater(repo.saveRun(data: SportRunsCompanion(date: const Value('2025-03-01'))), throwsA(predicate(isClosingError)));
    // Nach dem Abschlusstag geht alles
    await repo.saveBooking(id: ok, data: const BookingsCompanion(amount: Value(8)));
    expect((await repo.watchAllBookings().first).where((b) => b.id == ok).single.amount, 8);
    // Lesen und Zuordnungsregeln gehen weiter
    expect(await repo.watchAllBookings().first, hasLength(2));
    await repo.addOneOffRule('*', null, 'x');
    await repo.saveEntry(type: 'x', title: 't', data: '{}');
    // Aufheben
    await repo.setClosingDate(null);
    await repo.saveBooking(id: id, data: const BookingsCompanion(amount: Value(11)));
    await db.close();
  });

  test('Konto mit gesperrten Buchungen lässt sich nicht umbenennen; Ausnahme-Funktion für Abgleich', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await repo.saveBooking(data: booking('2025-06-01', 10, acc: 'Alt'));
    await repo.setClosingDate('2025-12-31');
    expect(await repo.accountHasClosedBookings('Alt'), isTrue);
    await expectLater(repo.renameAccount('Alt', 'Neu'), throwsA(isA<StateError>()));
    final bypassed = await repo.withLockBypass(() => repo.saveBooking(data: booking('2025-07-01', 3)));
    expect(bypassed, isNotEmpty);
    expect(await repo.isClosed('2025-07-01'), isTrue);
    expect(await repo.isClosed('2026-01-01'), isFalse);
    await db.close();
  });
}
