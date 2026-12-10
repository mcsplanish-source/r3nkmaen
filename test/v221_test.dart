import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/logic/conflict_text.dart';
import 'package:eigene_app/logic/finance.dart';
import 'package:flutter_test/flutter_test.dart';

// Alle Daten in diesen Tests sind erfunden.

Booking b(String id, String date, double amt, String kind, {String acc = 'Giro', String? to, String cat = 'Essen'}) => Booking(
      id: id, updatedAt: 0, updatedBy: '', deleted: false, createdAt: 0, origin: '',
      date: date, year: int.parse(date.substring(0, 4)), account: acc, toAccount: to, category: cat,
      subcategory: '', note: null, amount: amt, kind: kind, source: 'app', oneOff: false, at: null, description: null,
      horseId: null, // ignore: avoid_redundant_argument_values
    );

void main() {
  final today = DateTime(2026, 12, 4);
  final all = [
    b('1', '2026-03-01', 1000, kindIncome, acc: 'Giro', cat: 'Gehalt'),
    b('2', '2026-03-02', 200, kindExpense, acc: 'Giro'),
    b('3', '2026-03-03', 300, kindTransfer, acc: 'Giro', to: 'Spar'),
    b('4', '2026-03-04', 50, kindExpense, acc: 'Spar'),
  ];

  test('Ohne Konto heben sich Transfers auf', () {
    final s = summarize(all, const FinFilter(), today);
    expect(s.accountView, isFalse);
    expect(s.income, 1000);
    expect(s.surplus, 750);
    expect(s.savingsRate, closeTo(0.75, 1e-9));
  });

  test('Quellkonto: Transfers aus mindern den Überschuss', () {
    final s = summarize(all, const FinFilter(account: 'Giro'), today);
    expect(s.transfers, 300);
    expect(s.incomeWithTransfers, 1000);
    expect(s.surplus, closeTo(1000 - 200 - 300, 1e-9));
    expect(s.savingsRate, closeTo(0.8, 1e-9)); // nur echte Einnahmen/Ausgaben
  });

  test('Zielkonto: eingehender Transfer zählt zu den Einnahmen', () {
    final s = summarize(all, const FinFilter(account: 'Spar'), today);
    expect(s.income, 0);
    expect(s.transfersIn, 300);
    expect(s.transferInFrom, {'Giro': 300});
    expect(s.incomeWithTransfers, 300);
    expect(s.surplus, closeTo(300 - 50, 1e-9));
    expect(s.savingsRate, isNull);
  });

  test('Kategorie-Filter blendet Transfers aus', () {
    final s = summarize(all, const FinFilter(account: 'Spar', category: 'Essen'), today);
    expect(s.transfersIn, 0);
  });

  test('Klartext für Konfliktfelder', () {
    expect(conflictChange('amount', 45.0, 54.0), 'Betrag: 45,00 € → 54,00 €');
    expect(conflictFieldLabel('to_account'), 'Zielkonto');
    expect(conflictFieldLabel('some_new_field'), 'Some new field');
    expect(conflictValue('deleted', 1), 'ja');
    expect(conflictValue('note', null), '–');
  });
}
