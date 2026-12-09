import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/finance_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/export/data_export.dart';
import 'package:eigene_app/export/xlsx_sheets.dart';
import 'package:eigene_app/import/mm_import.dart';
import 'package:eigene_app/logic/finance.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('Export im Money-Manager-Layout lässt sich wieder einlesen', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    Future<void> add(String date, String at, String acc, String? cat, String? sub, String? note, double amt, String kind,
        {String? to}) async {
      await repo.saveBooking(
          data: BookingsCompanion(
              date: Value(date),
              year: Value(int.parse(date.substring(0, 4))),
              at: Value(at),
              account: Value(acc),
              category: Value(cat),
              subcategory: Value(sub),
              note: Value(note),
              amount: Value(amt),
              kind: Value(kind),
              toAccount: Value(to),
              source: const Value(sourceMm)));
    }

    await add('2025-03-04', '10:15:30.000', 'Giro', 'Essen', 'Café', 'Kaffee', 3.5, kindExpense);
    await add('2025-03-05', '08:00:00.000', 'Giro', 'Gehalt', null, null, 2000, kindIncome);
    await add('2026-01-02', '12:00:00.000', 'Giro', null, null, 'Sparen', 150.25, kindTransfer, to: 'ETF');
    final before = await repo.watchAllBookings().first;

    final sheets = await buildDataSheets(repo);
    expect(sheets.first.name, 'Buchungen');
    final bytes = buildWorkbook(sheets);

    final db2 = AppDatabase.memory();
    final repo2 = await Repo.open(db2);
    final r = await MoneyManagerImporter.run(repo2, bytes, today: DateTime(2026, 12, 4));
    expect(r.added, 3);
    expect(r.problems, isEmpty);
    expect(r.allSame, isTrue);
    final after = await repo2.watchAllBookings().first;
    String k(Booking b) =>
        bookingKey(b.date, b.at, b.account, b.category, b.subcategory, b.note, b.amount, b.kind, b.toAccount);
    expect(after.map(k).toList()..sort(), before.map(k).toList()..sort());

    final y = await buildDataSheets(repo, year: 2026);
    expect(y.first.rows.length, 1);
    await db.close();
    await db2.close();
  });
}
