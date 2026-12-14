import 'package:eigene_app/data/work_repo.dart';
import 'package:eigene_app/logic/work.dart';
import 'package:flutter_test/flutter_test.dart';

// Alle Daten in diesen Tests sind erfunden. Läuft mit TZ=Europe/Berlin (siehe CI).

void main() {
  const yc = YearConfig(startMin: 600, restVJ: 0, zusVJ: 0, jahr: 14400, zusAkt: 1200, azv: 960, lzk: 3000, mak: 0, stichMonat: 10);
  final calc = WorkCalc(WorkConfig(dienste: defaultDienste, zyklus: defaultZyklus, years: {2026: yc}), {});

  test('Überstunden aus dem Vormonat = Stundenkonto am Ende des Vormonats', () {
    final y = calc.year(2026);
    expect(calc.uebertragVormonat(2026, 1), yc.startMin, reason: 'Januar: Übertrag aus dem Vorjahr');
    for (var m = 2; m <= 12; m++) {
      final vormonatsende = DateTime(2026, m, 0); // auch über die Zeitumstellung Ende März/Oktober
      expect(calc.uebertragVormonat(2026, m), calc.standAm('Stundenkonto', vormonatsende), reason: 'Monat $m');
      expect(calc.uebertragVormonat(2026, m), y.months[m - 2].konto, reason: 'Monat $m wie Konto Monatsende im Vormonat');
    }
  });

  test('Januar des Folgejahres bringt das Jahresende mit, die Rechnung bleibt unverändert', () {
    expect(calc.uebertragVormonat(2027, 1), calc.year(2026).kontoEnd);
    expect(calc.uebertragVormonat(2027, 2), calc.standAm('Stundenkonto', DateTime(2027, 1, 31)));
    // Monatsbeginn nach vollem Soll ist weiterhin Übertrag minus Monatssoll
    for (var m = 1; m <= 12; m++) {
      final r = calc.year(2026).months[m - 1];
      expect(r.startNachSoll, calc.uebertragVormonat(2026, m) - calc.monatssoll(DateTime(2026, m, 1)), reason: 'Monat $m');
    }
  });

  test('Vorzeichen: Plus mit +, Minus mit -', () {
    expect(hhmm(750, sign: true), '+12:30');
    expect(hhmm(-90, sign: true), '-1:30');
    expect(hhmm(0, sign: true), '0:00');
  });
}
