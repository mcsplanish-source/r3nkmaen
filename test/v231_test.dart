import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/work_repo.dart';
import 'package:eigene_app/logic/konto_abgleich.dart';
import 'package:eigene_app/logic/work.dart';
import 'package:flutter_test/flutter_test.dart';

// Alle Daten in diesen Tests sind erfunden. Läuft mit TZ=Europe/Berlin (siehe CI).

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  const yc = YearConfig(startMin: 600, restVJ: 0, zusVJ: 0, jahr: 14400, zusAkt: 1200, azv: 960, lzk: 3000, mak: 0, stichMonat: 10);
  WorkConfig cfg({List<Korrektur> k = const [], List<Transfer> t = const []}) =>
      WorkConfig(dienste: defaultDienste, zyklus: defaultZyklus, years: {2026: yc, 2027: const YearConfig()}, korrekturen: k, transfers: t);
  Korrektur kk(String id, DateTime d, String konto, int min, {bool storno = false}) =>
      Korrektur(id: id, date: d, konto: konto, minutes: min, note: 'Test $id', stornoAm: storno ? '2026-12-01T10:00:00Z' : null);

  test('Korrekturen wirken ab ihrem Datum auf jedes Konto, stornierte nicht', () {
    final ohne = WorkCalc(cfg(), {});
    final mit = WorkCalc(
        cfg(k: [
          kk('a', DateTime(2026, 5, 10), 'Stundenkonto', 90),
          kk('b', DateTime(2026, 5, 10), 'AZV', -60),
          kk('c', DateTime(2026, 5, 10), 'Langzeitkonto', 120),
          kk('d', DateTime(2026, 5, 10), 'Urlaub', 480),
          kk('e', DateTime(2026, 5, 10), 'Zusatzurlaub', -120),
          kk('x', DateTime(2026, 5, 10), 'Stundenkonto', 9999, storno: true),
        ]),
        {});
    for (final konto in korrKonten) {
      expect(mit.standAm(konto, DateTime(2026, 5, 9)), ohne.standAm(konto, DateTime(2026, 5, 9)), reason: konto);
    }
    final d = DateTime(2026, 5, 10);
    expect(mit.standAm('Stundenkonto', d) - ohne.standAm('Stundenkonto', d), 90);
    expect(mit.standAm('AZV', d) - ohne.standAm('AZV', d), -60);
    expect(mit.standAm('Langzeitkonto', d) - ohne.standAm('Langzeitkonto', d), 120);
    expect(mit.standAm('Urlaub', d) - ohne.standAm('Urlaub', d), 480);
    expect(mit.standAm('Zusatzurlaub', d) - ohne.standAm('Zusatzurlaub', d), -120);
    // Jahresrechnung und Übertrag ins Folgejahr
    expect(mit.year(2026).kontoEnd - ohne.year(2026).kontoEnd, 90);
    expect(mit.year(2026).accounts['AZV']!.standIst - ohne.year(2026).accounts['AZV']!.standIst, -60);
    expect(mit.year(2027).values.lzk - ohne.year(2027).values.lzk, 120);
    expect(mit.year(2026).urlaubIst[5].standJahr - ohne.year(2026).urlaubIst[5].standJahr, 480);
  });

  test('Stand am Jahresende passt zur Jahresrechnung', () {
    final c = WorkCalc(cfg(k: [kk('a', DateTime(2026, 3, 1), 'Stundenkonto', 30)]), {});
    final y = c.year(2026);
    expect(c.standAm('Stundenkonto', DateTime(2026, 12, 31)), y.kontoEnd);
    expect(c.standAm('AZV', DateTime(2026, 12, 31)), y.accounts['AZV']!.standIst);
    final u = y.urlaubIst.last;
    expect(c.standAm('Urlaub', DateTime(2026, 12, 31)) + c.standAm('Zusatzurlaub', DateTime(2026, 12, 31)), u.total);
  });

  test('Sommer- und Winterzeit: Tage um die Umstellung zählen genau einmal', () {
    final c = WorkCalc(cfg(), {});
    final y = c.year(2026);
    expect(y.days.length, 365);
    expect(y.days.map((d) => d.date.day).toList().where((x) => x == 29).length, 11); // kein Tag doppelt oder fehlend
    for (final (a, b) in [(DateTime(2026, 3, 28), DateTime(2026, 3, 29)), (DateTime(2026, 10, 24), DateTime(2026, 10, 25))]) {
      final x = y.days.firstWhere((d) => d.date == b);
      expect(c.standAm('Stundenkonto', b) - c.standAm('Stundenkonto', a), x.ist - x.soll);
      final ka = WorkCalc(cfg(k: [kk('s', b, 'Stundenkonto', 45)]), {});
      expect(ka.standAm('Stundenkonto', a), c.standAm('Stundenkonto', a));
      expect(ka.standAm('Stundenkonto', b) - c.standAm('Stundenkonto', b), 45);
    }
    // Abgleich über die Umstellung hinweg findet den Vortag als Stichtag
    final ab = kontoAbgleich(c, 'Stundenkonto', DateTime(2026, 3, 30), c.standAm('Stundenkonto', DateTime(2026, 3, 31)));
    expect(ab.berechnet, c.standAm('Stundenkonto', DateTime(2026, 3, 30)));
    final vm = kontoAbgleich(c, 'Stundenkonto', DateTime(2026, 4, 2), c.standAm('Stundenkonto', DateTime(2026, 3, 31)) + (c.standAm('Stundenkonto', DateTime(2026, 4, 2)) == c.standAm('Stundenkonto', DateTime(2026, 3, 31)) ? 7 : 0));
    expect(vm.matches, isFalse);
  });

  test('Schalter Zeitumstellung: Nachtdienst Ende März -1 Std., Ende Oktober +1 Std., sonst unverändert', () {
    expect(zeitumstellungNachTag(DateTime(2026, 3, 28)), -60);
    expect(zeitumstellungNachTag(DateTime(2026, 10, 24)), 60);
    expect(zeitumstellungNachTag(DateTime(2027, 3, 27)), -60);
    expect(zeitumstellungNachTag(DateTime(2027, 10, 30)), 60);
    // Umstellung 2026: 29.03./25.10., 2027: 28.03./31.10., 2028: 26.03./29.10. (jeweils letzter Sonntag)
    expect(zeitumstellungNachTag(DateTime(2028, 3, 25)), -60);
    expect(zeitumstellungNachTag(DateTime(2028, 10, 28)), 60);
    expect(zeitumstellungNachTag(DateTime(2027, 3, 20)), 0);
    expect(zeitumstellungNachTag(DateTime(2027, 10, 23)), 0);
    // Gegenprobe mit der Zeitzone des Rechners (CI und lokal: Europe/Berlin)
    for (var y = 2026; y <= 2035; y++) {
      for (var d = DateTime(y, 1, 1); d.year == y; d = DateTime(d.year, d.month, d.day + 1)) {
        final next = DateTime(d.year, d.month, d.day + 1), after = DateTime(d.year, d.month, d.day + 2);
        final tz = after.timeZoneOffset.inMinutes - next.timeZoneOffset.inMinutes;
        if (DateTime.now().timeZoneName == 'CET' || DateTime.now().timeZoneName == 'CEST') {
          expect(zeitumstellungNachTag(d), -tz, reason: '$d');
        }
      }
    }
    expect(zeitumstellungNachTag(DateTime(2026, 3, 29)), 0);
    expect(zeitumstellungNachTag(DateTime(2026, 3, 21)), 0);
    WorkConfig c(bool on) => WorkConfig(dienste: defaultDienste, zyklus: defaultZyklus, rules: Tarifregeln(zeitumstellungNacht: on));
    for (final (tag, delta) in [(DateTime(2026, 3, 28), -60), (DateTime(2026, 10, 24), 60)]) {
      final e = DayEntry(isoOfDay(tag), change: 'Nachtdienst');
      final aus = calcDay(c(false), tag, e), an = calcDay(c(true), tag, e);
      expect(an.ist, aus.ist + delta);
      expect(an.night, aus.night + delta);
      // Frühdienst, eingetragene Stunden und Urlaub bleiben unverändert
      expect(calcDay(c(true), tag, DayEntry(isoOfDay(tag), change: 'Frühdienst')).ist, calcDay(c(false), tag, DayEntry(isoOfDay(tag), change: 'Frühdienst')).ist);
      expect(calcDay(c(true), tag, DayEntry(isoOfDay(tag), change: 'Nachtdienst', hours: 500)).ist, 500);
      expect(calcDay(c(true), tag, DayEntry(isoOfDay(tag), change: 'Urlaub')).ist, calcDay(c(false), tag, DayEntry(isoOfDay(tag), change: 'Urlaub')).ist);
      // Andere Tage: Nachtdienst normal
      expect(calcDay(c(true), DateTime(tag.year, tag.month, tag.day - 7), e).ist, aus.ist);
      // Stundenkonto übernimmt die Änderung
      final ka = WorkCalc(c(false), {isoOfDay(tag): e}), kb = WorkCalc(c(true), {isoOfDay(tag): e});
      expect(kb.year(2026).kontoEnd - ka.year(2026).kontoEnd, delta);
    }
  });

  test('Schalter Zeitumstellung wird gespeichert und geladen', () async {
    expect(buildWorkConfig([]).rules.zeitumstellungNacht, isFalse);
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await repo.putEntry('wk-einst', einstType, 'Einstellungen', {'tagessoll': 480, 'dstNacht': true});
    expect(buildWorkConfig(await db.select(db.entries).get()).rules.zeitumstellungNacht, isTrue);
    await db.close();
  });

  test('Abgleich: Differenz, Vorzeichen, Vormonat, Korrektur und große Abweichung', () {
    final calc = WorkCalc(cfg(k: [kk('a', DateTime(2026, 6, 1), 'AZV', 300)]), {});
    final d = DateTime(2026, 6, 15);
    final s = calc.standAm('AZV', d);
    expect(kontoAbgleich(calc, 'AZV', d, s).matches, isTrue);
    expect(kontoAbgleich(calc, 'AZV', d, s).causes, isEmpty);
    final r = kontoAbgleich(calc, 'AZV', d, s - 300);
    expect(r.diff, -300);
    expect(r.causes.any((c) => c.contains('Korrektur vom 01.06.2026')), isTrue);
    final neg = kontoAbgleich(calc, 'AZV', d, -s);
    expect(neg.causes.first, contains('Vorzeichen'));
    final vm = kontoAbgleich(calc, 'Stundenkonto', d, calc.standAm('Stundenkonto', DateTime(2026, 5, 31)));
    if (!vm.matches) expect(vm.causes.any((c) => c.contains('31.05.2026')), isTrue);
    final gross = kontoAbgleich(calc, 'Stundenkonto', d, calc.standAm('Stundenkonto', d) + 45 * 60 + 7);
    expect(gross.causes.last, contains('Große Abweichung'));
  });

  test('Abgleich Urlaub: Wert für Urlaub und Zusatzurlaub zusammen wird erkannt', () {
    final calc = WorkCalc(cfg(), {});
    final d = DateTime(2026, 4, 1);
    final u = calc.urlaubAm(d);
    final r = kontoAbgleich(calc, 'Urlaub', d, u.$1 + u.$2);
    expect(r.diff, u.$2);
    expect(r.causes.any((c) => c.contains('zusammen')), isTrue);
  });

  test('Prüfung einer Korrektur: Minus, doppelt, Gegenbuchung, Zukunft', () {
    final calc = WorkCalc(cfg(k: [kk('a', DateTime(2026, 6, 1), 'AZV', 300)]), {});
    final heute = DateTime(2026, 7, 1);
    expect(korrekturPruefen(calc, 'Langzeitkonto', DateTime(2026, 6, 1), 60, heute: heute), isEmpty);
    expect(korrekturPruefen(calc, 'Langzeitkonto', DateTime(2026, 6, 1), -6000, heute: heute).join(), contains('Minus'));
    expect(korrekturPruefen(calc, 'AZV', DateTime(2026, 6, 1), 300, heute: heute).join(), contains('Doppelt'));
    expect(korrekturPruefen(calc, 'AZV', DateTime(2026, 6, 20), -300, heute: heute).join(), contains('Stornieren'));
    expect(korrekturPruefen(calc, 'AZV', DateTime(2026, 8, 1), 10, heute: heute).join(), contains('Zukunft'));
  });

  test('Prüfung einer Zuführung: über das Stundenkonto hinaus und negativ', () {
    final calc = WorkCalc(cfg(), {});
    final d = DateTime(2026, 2, 1);
    final s = calc.standAm('Stundenkonto', d);
    expect(zufuehrungPruefen(calc, d, 'Langzeitkonto', s > 0 ? s : 0).where((h) => h.contains('größer')), isEmpty);
    expect(zufuehrungPruefen(calc, d, 'Langzeitkonto', s.abs() + 60).join(), contains('größer als das Stundenkonto'));
    expect(zufuehrungPruefen(calc, d, 'Langzeitkonto', -60).join(), contains('zurück'));
  });

  test('Korrektur speichern, laden und stornieren', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await repo.putEntry('kk-1', korrType, 'laut Zeitnachweis', {'date': '2026-03-29', 'konto': 'AZV', 'min': -90, 'angelegt': '2026-12-14T10:00:00Z', 'zeitnachweis': 100, 'berechnet': 190});
    var c = buildWorkConfig(await db.select(db.entries).get());
    expect(c.korrekturen.single.minutes, -90);
    expect(c.korrekturen.single.date, DateTime(2026, 3, 29));
    expect(c.korrekturen.single.zeitnachweis, 100);
    expect(c.aktiveKorrekturen, hasLength(1));
    await repo.putEntry('kk-1', korrType, 'laut Zeitnachweis',
        {'date': '2026-03-29', 'konto': 'AZV', 'min': -90, 'storno': {'am': '2026-12-14T11:00:00Z', 'grund': 'falscher Monat'}});
    c = buildWorkConfig(await db.select(db.entries).get());
    expect(c.korrekturen.single.storniert, isTrue);
    expect(c.korrekturen.single.stornoGrund, 'falscher Monat');
    expect(c.aktiveKorrekturen, isEmpty);
    await db.close();
  });
}
