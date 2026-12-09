import 'package:eigene_app/logic/hlc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Zeitstempel wachsen immer, auch bei stehender Uhr', () {
    final c = HybridClock(nowMs: () => 1000);
    final a = c.next(), b = c.next(), d = c.next();
    expect(b, greaterThan(a));
    expect(d, greaterThan(b));
  });

  test('Zurückgestellte Uhr erzeugt keinen kleineren Zeitstempel', () {
    var now = 5000;
    final c = HybridClock(nowMs: () => now);
    final first = c.next();
    now = 1000; // Uhr geht plötzlich falsch
    expect(c.next(), greaterThan(first));
  });

  test('Beobachteter fremder Zeitstempel wird überholt', () {
    final c = HybridClock(nowMs: () => 1000);
    final remote = HybridClock.pack(9000, 3);
    c.observe(remote);
    expect(c.next(), greaterThan(remote));
  });

  test('Packen und Entpacken', () {
    final s = HybridClock.pack(123456789, 42);
    expect(HybridClock.physicalOf(s), 123456789);
    expect(HybridClock.counterOf(s), 42);
  });
}
