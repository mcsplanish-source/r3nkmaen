import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/logic/finance.dart';
import 'package:eigene_app/logic/reconcile.dart';
import 'package:flutter_test/flutter_test.dart';

Booking b(String id, String date, double amt, String kind, {String acc = 'Giro', String? to}) => Booking(
    id: id, updatedAt: 0, updatedBy: '', createdAt: 0, origin: null, deleted: false, date: date, year: 2026, at: '10:00:00.000',
    account: acc, category: 'x', subcategory: null, note: null, description: null, amount: amt, kind: kind,
    toAccount: to, source: 'mm', oneOff: false, horseId: null);

void main() {
  test('Saldo bis Stichtag und Ursachen', () {
    final all = [
      b('1', '2026-01-01', 1000, kindIncome),
      b('2', '2026-01-02', 50, kindExpense),
      b('3', '2026-01-03', 100, kindTransfer, to: 'ETF'),
      b('4', '2026-02-01', 20, kindExpense),
    ];
    expect(saldoAt(all, 0, 'Giro', '2026-01-31'), 850);
    expect(saldoAt(all, 0, 'ETF', '2026-01-31'), 100);
    expect(reconcile(all, 0, 'Giro', '2026-01-31', 850).matches, isTrue);
    final r = reconcile(all, 0, 'Giro', '2026-01-31', 800);
    expect(r.diff, -50);
    expect(r.causes.any((c) => c.contains('2026-01-02')), isTrue);
    expect(r.causes.any((c) => c.contains('Startsaldo')), isTrue);
  });
}
