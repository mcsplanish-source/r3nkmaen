import 'package:eigene_app/logic/konto_abgleich.dart';
import 'package:eigene_app/data/work_repo.dart';
import 'package:eigene_app/logic/work.dart';
import 'package:flutter_test/flutter_test.dart';

// Alle Daten in diesen Tests sind erfunden. Läuft mit TZ=Europe/Berlin (siehe CI).

void main() {
  const yc = YearConfig(startMin: 600, restVJ: 0, zusVJ: 0, jahr: 14400, zusAkt: 1200, azv: 960, lzk: 3000, mak: 0, stichMonat: 10);
  final calc = WorkCalc(WorkConfig(dienste: defaultDienste, zyklus: defaultZyklus, years: {2026: yc}), {});

  int sollZwischen(DateTime von, DateTime bis) {
    var s = 0;
    for (final x in calc.year(von.year).days) {
      if (!x.date.isBefore(von) && !x.date.isAfter(bis)) s += x.soll;
    }
    return s;
  }

  test('Monatssoll ist die Summe der Tagessolls des Monats', () {
    for (var m = 1; m <= 12; m++) {
      final erster = DateTime(2026, m, 1);
      final letzter = DateTime(2026, m + 1, 0);
      expect(calc.monatssoll(DateTime(2026, m, 15)), sollZwischen(erster, letzter), reason: 'Monat $m');
      expect(calc.monatssoll(erster), calc.year(2026).months[m - 1].soll, reason: 'Monat $m wie Jahresrechnung');
    }
    expect(calc.monatssoll(DateTime(2026, 12, 14)), greaterThan(0));
  });

  test('Stunden abzüglich Monatssoll: Übertrag minus volles Soll plus Ist bis heute', () {
    for (final d in [DateTime(2026, 3, 1), DateTime(2026, 3, 29), DateTime(2026, 10, 25), DateTime(2026, 12, 14)]) {
      final stand = calc.standAm('Stundenkonto', d);
      final rest = sollZwischen(DateTime(d.year, d.month, d.day + 1), DateTime(d.year, d.month + 1, 0));
      expect(calc.restSollImMonat(d), rest, reason: '$d');
      expect(calc.stundenNachMonatssollAm(d), stand - rest, reason: '$d');
      // Gleichwertig: Stand am Vormonatsende minus volles Monatssoll plus Ist des Monats bis d
      final vormonat = DateTime(d.year, d.month, 0);
      final carry = vormonat.year == d.year ? calc.standAm('Stundenkonto', vormonat) : yc.startMin!;
      var ist = 0;
      for (final x in calc.year(d.year).days) {
        if (x.date.month == d.month && !x.date.isAfter(d)) ist += x.ist;
      }
      expect(calc.stundenNachMonatssollAm(d), carry - calc.monatssoll(d) + ist, reason: '$d');
    }
  });

  test('Am Monatsende ist es derselbe Wert wie das Stundenkonto, die Rechnung bleibt unverändert', () {
    for (var m = 1; m <= 12; m++) {
      final letzter = DateTime(2026, m + 1, 0);
      expect(calc.restSollImMonat(letzter), 0);
      expect(calc.stundenNachMonatssollAm(letzter), calc.standAm('Stundenkonto', letzter), reason: 'Monat $m');
    }
    expect(calc.standAm('Stundenkonto', DateTime(2026, 12, 31)), calc.year(2026).kontoEnd);
  });

  test('Abgleich: zusätzlicher Vergleichswert nur beim Stundenkonto, Differenz zum Programm bleibt', () {
    final d = DateTime(2026, 12, 14);
    final stand = calc.standAm('Stundenkonto', d);
    final nach = calc.stundenNachMonatssollAm(d);
    expect(nach, lessThan(stand));

    // Zeitnachweis zeigt den Stand abzüglich Monatssoll
    final a = kontoAbgleich(calc, 'Stundenkonto', d, nach);
    expect(a.berechnet, stand);
    expect(a.diff, nach - stand);
    expect(a.matches, isFalse);
    expect(a.nachMonatssoll, nach);
    expect(a.diffNachMonatssoll, 0);
    expect(a.matchesNachMonatssoll, isTrue);
    expect(a.causes.any((c) => c.contains('volle Monatssoll')), isTrue);

    // Zeitnachweis zeigt den Stand wie das Programm
    final b = kontoAbgleich(calc, 'Stundenkonto', d, stand);
    expect(b.matches, isTrue);
    expect(b.matchesNachMonatssoll, isFalse);
    expect(b.diffNachMonatssoll, stand - nach);

    // Anderer Wert: keine Übereinstimmung
    final c = kontoAbgleich(calc, 'Stundenkonto', d, stand + 7);
    expect(c.matches || c.matchesNachMonatssoll, isFalse);

    // Andere Konten haben keinen Vergleichswert
    final u = kontoAbgleich(calc, 'AZV', d, 0);
    expect(u.nachMonatssoll, isNull);
    expect(u.diffNachMonatssoll, isNull);
    expect(u.matchesNachMonatssoll, isFalse);
  });
}
