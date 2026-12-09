import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/logic/finance.dart';
import 'package:eigene_app/logic/reports.dart';
import 'package:flutter_test/flutter_test.dart';

Booking b(String id, String date, double amt, String cat, String? horse) => Booking(
    id: id, updatedAt: 0, updatedBy: '', createdAt: 0, origin: null, deleted: false, date: date, year: int.parse(date.substring(0, 4)),
    account: 'Giro', category: cat, subcategory: null, note: null, description: null, amount: amt, kind: kindExpense,
    toAccount: null, source: 'mm', oneOff: false, horseId: horse);

void main() {
  test('Pferdekosten je Pferd, Vorjahr und Jahreswechsel-Zeitraum', () {
    final doc = horseCostDoc(2026, [
      b('1', '2026-03-01', 100, 'Futter', 'h1'),
      b('2', '2026-04-01', 50, 'Schmied', 'h1'),
      b('3', '2025-03-01', 80, 'Futter', 'h1'),
      b('4', '2026-05-01', 999, 'Futter', null),
    ], const [], {'h1': 'Testpferd'}, DateTime(2026, 12, 5));
    expect(doc.blocks.first.heading, 'Testpferd');
    final rows = doc.blocks.first.table!.rows;
    expect(rows.last.first, 'Summe');
    expect(rows.last[1], contains('150'));
    expect(rows.last[2], contains('80'));
    expect(doc.blocks.first.lines.first, contains('Ø je Monat'));
    expect(jahreswechselJahr(DateTime(2026, 12, 5)), 2026);
    expect(jahreswechselJahr(DateTime(2027, 1, 20)), 2026);
    expect(jahreswechselJahr(DateTime(2027, 6, 1)), isNull);
  });
}
