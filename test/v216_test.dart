import 'package:eigene_app/data/work_repo.dart';
import 'package:eigene_app/logic/work.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  WorkConfig cfg(Map<int, YearConfig> years, {int ab = 2027}) => WorkConfig(
      dienste: defaultDienste, zyklus: defaultZyklus, years: years, rules: Tarifregeln(zusMonatlichAb: ab));
  int sum(List<int> l, int from, int to) => l.sublist(from, to).fold(0, (a, b) => a + b);

  test('Monatliche Gutschrift: zum 1. des Folgemonats, Oktober erst im November', () {
    final y = WorkCalc(cfg({2027: const YearConfig(zusVJ: 0, restVJ: 0, jahr: 0)}), {}).year(2027);
    expect(y.zusMonthly, isTrue);
    expect(y.values.zusAkt, 0); // erstes Jahr mit monatlicher Gutschrift: Start 0
    final earned = y.zusEarned;
    expect(sum(earned, 0, 12), y.zusAutoClaim[11]); // Summe = Anspruch zum Jahresende
    expect(y.zusAutoClaim[11], lessThanOrEqualTo(56 * 60));
    // Januar: keine Gutschrift im Monat, Februar: Gutschrift des Januars
    expect(y.urlaubIst[0].gutschrift, 0);
    expect(y.urlaubIst[1].gutschrift, earned[0]);
    // Oktober: Gutschrift des September ist da, die des Oktober nicht
    expect(y.urlaubIst[9].gutschrift, earned[8]);
    expect(y.urlaubIst[9].standZus, sum(earned, 0, 9));
    // November: Oktober-Gutschrift kommt dazu (nach dem Verfall), Dezember: November-Gutschrift
    expect(y.urlaubIst[10].gutschrift, earned[9]);
    expect(y.urlaubIst[10].standZus, sum(earned, 0, 10));
    expect(y.urlaubIst[11].standZus, sum(earned, 0, 11)); // Dezember-Gutschrift erst am 1. Januar
    // Mit zwölf erfüllten Monaten: 56 Std.
    expect(y.zusAutoClaim[11], 3360);
    // Folgejahr: Dezember-Gutschrift als Startwert, Rest als Zusatz Vorjahr
    final w = WorkCalc(cfg({2027: const YearConfig(zusVJ: 0, restVJ: 0, jahr: 0), 2028: const YearConfig()}), {});
    final y28 = w.year(2028);
    expect(y28.values.zusAkt, w.year(2027).zusEarned[11]);
    expect(y28.values.zusVJ, w.year(2027).urlaubIst.last.standZusVJ + w.year(2027).urlaubIst.last.standZus);
  });

  test('Oktober-Gutschrift ist im Oktober nicht nutzbar', () {
    final c = cfg({2027: const YearConfig(zusVJ: 0, restVJ: 0, jahr: 0)});
    final probe = WorkCalc(c, {}).year(2027);
    // Alle Plan-Diensttage im Oktober als Urlaub: mehr als das Zusatzkonto hergibt
    final e = <String, DayEntry>{};
    for (var d = 1; d <= 31; d++) {
      final dt = DateTime(2027, 10, d);
      if (calcDay(c, dt, null).std > 0) e['2027-10-${d.toString().padLeft(2, '0')}'] = DayEntry('2027-10-${d.toString().padLeft(2, '0')}', change: 'Urlaub');
    }
    final y = WorkCalc(c, e).year(2027);
    final u = y.urlaubIst[9];
    expect(u.take, greaterThan(sum(probe.zusEarned, 0, 9)));
    expect(u.fZus, sum(probe.zusEarned, 0, 9)); // höchstens Gutschriften Januar bis September
    expect(u.over, u.take - u.fZus);
    expect(y.urlaubIst[10].standZus, probe.zusEarned[9]); // Oktober-Gutschrift im November da
  });

  test('Kappung 44 Std. zum Stichtag bei monatlicher Gutschrift: zuerst der Rest Vorjahr', () {
    final probe = WorkCalc(cfg({2027: const YearConfig(zusVJ: 0, restVJ: 0, jahr: 0)}), {}).year(2027);
    final s = sum(probe.zusEarned, 0, 9);
    final y = WorkCalc(cfg({2027: const YearConfig(zusVJ: 1000, restVJ: 0, jahr: 0)}), {}).year(2027);
    final over = (1000 + s - 2640).clamp(0, 1 << 30);
    final u = y.urlaubIst[9];
    expect(u.verfallZus, over < 1000 ? over : 1000);
    expect(u.verfallZusAkt, over > 1000 ? over - 1000 : 0);
    expect(u.standZusVJ + u.standZus, (1000 + s) < 2640 ? 1000 + s : 2640);
    // Voller Rest Vorjahr 50 Std.: der Rest geht zuerst, danach wird der aktuelle Anteil gekürzt
    final y2 = WorkCalc(cfg({2027: const YearConfig(zusVJ: 3000, restVJ: 0, jahr: 0)}), {}).year(2027);
    expect(y2.urlaubIst[9].standZusVJ + y2.urlaubIst[9].standZus, 2640);
    expect(y2.urlaubIst[9].verfallZus, 3000 + s - 2640 >= 3000 ? 3000 : 3000 + s - 2640);
  });

  test('Handeingetragener Startwert und Korrektur gelten im Monatsmodus', () {
    final y = WorkCalc(cfg({2027: const YearConfig(zusAkt: 480, zusCorr: 60)}), {}).year(2027);
    expect(y.values.zusAkt, 540);
    expect(y.urlaubIst[0].standZus, 540);
  });

  test('Ausgeschaltet (0) oder früheres Jahr: Jahreswert wie bisher', () {
    const yc = YearConfig(zusAkt: 480, zusVJ: 0, restVJ: 0, jahr: 0);
    final aus = WorkCalc(cfg({2027: yc}, ab: 0), {}).year(2027);
    expect(aus.zusMonthly, isFalse);
    expect(aus.values.zusAkt, 480);
    expect(aus.urlaubIst[0].standZus, 480);
    expect(aus.urlaubIst[0].gutschrift, 0);
    final frueh = WorkCalc(cfg({2026: yc}, ab: 2027), {}).year(2026);
    expect(frueh.zusMonthly, isFalse);
    expect(frueh.values.zusAkt, 480);
    // Jahreswert-Automatik unverändert
    final auto = WorkCalc(cfg({2026: const YearConfig(zusAuto: true, jahr: 0)}, ab: 2027), {}).year(2026);
    expect(auto.values.zusAkt, auto.zusAutoValue);
  });

  test('Einstellung wird gelesen; ohne Eintrag gilt 2027', () {
    expect(buildWorkConfig([]).rules.zusMonatlichAb, 2027);
    expect(const Tarifregeln().zusMonthly(2026), isFalse);
    expect(const Tarifregeln().zusMonthly(2027), isTrue);
    expect(const Tarifregeln(zusMonatlichAb: 0).zusMonthly(2040), isFalse);
  });
}
