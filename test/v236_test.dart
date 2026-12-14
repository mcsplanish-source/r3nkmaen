import 'package:eigene_app/data/work_repo.dart';
import 'package:eigene_app/logic/work.dart';
import 'package:flutter_test/flutter_test.dart';

// Alle Daten in diesen Tests sind erfunden. Läuft mit TZ=Europe/Berlin (siehe CI).

void main() {
  const yc = YearConfig(startMin: 600, restVJ: 0, zusVJ: 0, jahr: 14400, zusAkt: 1200, azv: 960, lzk: 3000, mak: 0, stichMonat: 10);
  final calc = WorkCalc(WorkConfig(dienste: defaultDienste, zyklus: defaultZyklus, years: {2026: yc}), {});

  int istBis(int m, int letzterTag) {
    var s = 0;
    for (final x in calc.year(2026).days) {
      if (x.date.month == m && x.date.day <= letzterTag) s += x.ist;
    }
    return s;
  }

  test('Laufender Monat: Monatsbeginn nach vollem Soll plus Ist bis gestern, heute zählt nicht', () {
    for (final m in [1, 3, 6, 10, 12]) {
      final row = calc.year(2026).months[m - 1];
      final ende = DateTime(2026, m + 1, 0).day;
      for (var tag = 2; tag <= ende; tag++) {
        final heute = DateTime(2026, m, tag);
        expect(calc.tagesaktuellesKonto(2026, m, heute), row.startNachSoll + istBis(m, tag - 1), reason: '$tag.$m.');
        expect(calc.tagesaktuellesKonto(2026, m, heute), calc.stundenNachMonatssollAm(DateTime(2026, m, tag - 1)), reason: '$tag.$m.');
      }
    }
  });

  test('Am 1. und in künftigen Monaten ist noch nichts geleistet', () {
    for (var m = 1; m <= 12; m++) {
      final row = calc.year(2026).months[m - 1];
      expect(calc.tagesaktuellesKonto(2026, m, DateTime(2026, m, 1)), row.startNachSoll, reason: '1.$m.');
      expect(calc.tagesaktuellesKonto(2026, m, DateTime(2025, 12, 14)), row.startNachSoll, reason: 'Zukunft $m');
    }
  });

  test('Vergangene Monate zählen ganz: Stand am Monatsende', () {
    final heute = DateTime(2027, 1, 15);
    for (var m = 1; m <= 12; m++) {
      final ende = DateTime(2026, m + 1, 0);
      expect(calc.tagesaktuellesKonto(2026, m, heute), calc.standAm('Stundenkonto', ende), reason: 'Monat $m');
      expect(calc.tagesaktuellesKonto(2026, m, DateTime(2026, m + 1, 1)), calc.standAm('Stundenkonto', ende), reason: 'Tag nach Monatsende $m');
    }
  });

  test('Die übrige Rechnung bleibt unverändert', () {
    for (var m = 1; m <= 12; m++) {
      final r = calc.year(2026).months[m - 1];
      expect(r.startNachSoll, calc.uebertragVormonat(2026, m) - calc.monatssoll(DateTime(2026, m, 1)), reason: 'Monat $m');
    }
  });
}
