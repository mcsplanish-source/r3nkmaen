import 'package:drift/drift.dart' show driftRuntimeOptions, BooleanExpressionOperators;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/work_repo.dart';
import 'package:eigene_app/logic/work.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  WorkConfig cfg({Map<int, YearConfig> years = const {}, List<Transfer> transfers = const [], Tarifregeln rules = const Tarifregeln()}) =>
      WorkConfig(dienste: defaultDienste, zyklus: defaultZyklus, years: years, transfers: transfers, rules: rules);

  test('Zusatzurlaub-Kappung: zuerst Rest Vorjahr, dann aktuell', () {
    // Rest VJ 30:00 + aktuell 30:00 = 60:00, Grenze 44:00 -> 16:00 verfallen, alle aus dem Rest.
    var y = WorkCalc(cfg(years: {2026: const YearConfig(zusVJ: 1800, zusAkt: 1800, grenze1: 14400, grenze2: 2640, jahr: 0, stichMonat: 10)}), {}).year(2026);
    expect(y.urlaubIst[9].verfallZus, 960);
    expect(y.urlaubIst[9].verfallZusAkt, 0);
    expect(y.urlaubIst[9].standZusVJ, 840);
    expect(y.urlaubIst[9].standZus, 1800);
    // Rest VJ 10:00 + aktuell 50:00 = 60:00 -> Rest 10:00 weg, danach aktuell um 6:00 gekürzt.
    y = WorkCalc(cfg(years: {2026: const YearConfig(zusVJ: 600, zusAkt: 3000, grenze1: 14400, grenze2: 2640, jahr: 0, stichMonat: 10)}), {}).year(2026);
    expect(y.urlaubIst[9].verfallZus, 600);
    expect(y.urlaubIst[9].verfallZusAkt, 360);
    expect(y.urlaubIst[9].standZus, 2640);
    expect(y.urlaubIst[9].verfall, 960);
    expect(y.urlaubIst[8].standZus, 3000); // davor unverändert
    // Folgejahr übernimmt den gekappten Stand
    final y27 = WorkCalc(cfg(years: {2026: const YearConfig(zusVJ: 600, zusAkt: 3000, grenze1: 14400, grenze2: 2640, jahr: 0, stichMonat: 10)}), {}).year(2027);
    expect(y27.values.zusVJ, 2640);
  });

  test('Urlaubskonto: Rest verfällt über 240 Std., Voreinstellung der Grenzen', () {
    // Nichts eingetragen: Voreinstellung 240:00 / 44:00.
    final y = WorkCalc(cfg(years: {2026: const YearConfig(restVJ: 4800, jahr: 14400, zusVJ: 0, zusAkt: 0)}), {}).year(2026);
    expect(y.values.grenze1, 14400);
    expect(y.values.grenze2, 2640);
    expect(y.urlaubIst[9].verfallRest, 4800);
    // Eingetragene Werte gewinnen, auch im Folgejahr.
    final c = cfg(years: {2026: const YearConfig(grenze1: 9600, grenze2: 1200), 2027: const YearConfig()});
    expect(WorkCalc(c, {}).year(2027).values.grenze1, 9600);
    expect(WorkCalc(c, {}).year(2027).values.grenze2, 1200);
  });

  test('AZV: Rest verfällt zum 31.12., Anfangsbestand von Hand bleibt', () {
    final c = cfg(years: {2026: const YearConfig(azv: 480), 2027: const YearConfig(), 2028: const YearConfig(azv: 480)});
    final w = WorkCalc(c, {});
    expect(w.year(2026).azvVerfall, 480);
    expect(w.year(2027).values.azv, 0);
    expect(w.year(2027).azvVerfall, 0);
    expect(w.year(2028).values.azv, 480);
    // AZV genommen: nur der Rest verfällt
    final e = {'2026-02-04': const DayEntry('2026-02-04', change: 'AZV')};
    final y = WorkCalc(c, e).year(2026);
    expect(y.accounts['AZV']!.standIst, lessThan(480));
    expect(y.azvVerfall, y.accounts['AZV']!.standIst);
    // vor dem Stichjahr: Übernahme wie bisher
    final alt = WorkCalc(cfg(years: {2026: const YearConfig(azv: 480), 2027: const YearConfig()}, rules: const Tarifregeln(azvVerfallAb: 2030)), {});
    expect(alt.year(2027).values.azv, 480);
    expect(alt.year(2026).azvVerfall, 0);
  });

  test('Stundenkonto-Kappung: ungerade Jahre ab 2027, Übertragung mindert, Folgejahr übernimmt', () {
    final base = {2026: const YearConfig(startMin: 40000), 2027: const YearConfig(), 2028: const YearConfig(), 2029: const YearConfig()};
    final w = WorkCalc(cfg(years: base), {});
    // 2026 gerade: keine Kappung, Stand wird übernommen
    expect(w.year(2026).kappung, 0);
    final end26 = w.year(2026).kontoEnd;
    expect(w.year(2027).values.startMin, end26);
    // 2027: auf 100:00 gekappt
    final y27 = w.year(2027);
    expect(y27.kappungDate, DateTime(2027, 12, 31));
    expect(y27.kontoVorKappung, greaterThan(6000));
    expect(y27.kontoEnd, 6000);
    expect(y27.kappung, y27.kontoVorKappung - 6000);
    expect(y27.months[11].kappung, y27.kappung);
    expect(y27.months[10].kappung, 0);
    // 2028 gerade: startet mit 100:00, keine Kappung
    expect(w.year(2028).values.startMin, 6000);
    expect(w.year(2028).kappung, 0);
    expect(w.year(2029).kappungDate, DateTime(2029, 12, 31));
    // Übertragung ins Langzeitkonto vor dem Stichtag: weniger Verfall
    final t = cfg(years: base, transfers: [Transfer(DateTime(2027, 6, 1), 'Langzeitkonto', 3000, '')]);
    final y27t = WorkCalc(t, {}).year(2027);
    expect(y27t.kontoVorKappung, y27.kontoVorKappung - 3000);
    expect(y27t.kappung, y27.kappung - 3000);
    // Grenze und Rhythmus einstellbar
    final anders = WorkCalc(cfg(years: base, rules: const Tarifregeln(kontoCap: 4800, kontoCapFirst: 2026, kontoCapEvery: 1)), {});
    expect(anders.year(2026).kontoEnd, 4800);
    expect(anders.year(2028).kappungDate, DateTime(2028, 12, 31));
    // Ausgeschaltet
    expect(WorkCalc(cfg(years: base, rules: const Tarifregeln(kontoCapOn: false)), {}).year(2027).kappung, 0);
    // Weniger als die Grenze: nichts verfällt
    final klein = WorkCalc(cfg(years: {2027: const YearConfig(startMin: 0)}), {}).year(2027);
    expect(klein.kappung, 0);
  });

  test('Monatsbeginn nach Abzug des vollen Monatssolls', () {
    final y = WorkCalc(cfg(years: {2026: const YearConfig(startMin: 600)}), {}).year(2026);
    final jan = y.months[0];
    expect(jan.startNachSoll, 600 - jan.soll);
    // Am Monatsende zeigen beide Varianten dasselbe (ohne Zuführung)
    expect(jan.startNachSoll + jan.ist, jan.konto);
  });

  test('Krank wirkt wie Urlaub, ohne Kontoabzug', () {
    final c = cfg();
    // 23.01.2026 = Spätdienst (Gutschrift 540), mit Nacht 120
    final k = calcDay(c, DateTime(2026, 1, 23), const DayEntry('2026-01-23', change: 'Krank'));
    expect(k.ist, 540);
    expect(k.bucket, isNull);
    expect(k.bucketMin, 0);
    expect(k.night, 120);
    // freier Tag: keine Gutschrift
    final frei = calcDay(c, DateTime(2026, 1, 7), const DayEntry('2026-01-07', change: 'Krank'));
    expect(frei.plan.dienst, 'Frei');
    expect(frei.ist, 0);
    // Urlaubskonto bleibt unberührt
    final y = WorkCalc(cfg(years: {2026: const YearConfig(jahr: 4800)}), {'2026-01-23': const DayEntry('2026-01-23', change: 'Krank')}).year(2026);
    expect(y.months[0].urlaub, 0);
    expect(y.urlaubIst[0].standJahr, 4800);
    expect(y.months[0].counts['Krank'], 1);
  });

  group('Datenbank', () {
    late AppDatabase db;
    late Repo repo;
    setUp(() async {
      db = AppDatabase.memory();
      repo = await Repo.open(db);
    });
    tearDown(() => db.close());

    Future<List<Entry>> dienste() => (db.select(db.entries)..where((t) => t.type.equals(dienstType) & t.deleted.equals(false))).get();

    test('Frische Installation enthält Krank; ältere Datenbank bekommt es genau einmal', () async {
      await repo.seedWork();
      expect((await dienste()).where((e) => e.title == 'Krank').length, 1);
      await repo.ensureWorkDefaults();
      await repo.ensureWorkDefaults();
      expect((await dienste()).where((e) => e.title == 'Krank').length, 1);

      // Älterer Stand: Dienstart Krank gibt es nicht, alle anderen Einträge bleiben unverändert.
      await db.customStatement("DELETE FROM entries WHERE id = 'wk-dienst-Krank'");
      final vorher = (await dienste()).map((e) => '${e.id}|${e.title}|${e.data}').toSet();
      await repo.ensureWorkDefaults();
      final nachher = await dienste();
      expect(nachher.length, vorher.length + 1);
      expect(nachher.map((e) => '${e.id}|${e.title}|${e.data}').toSet().containsAll(vorher), isTrue);
      final cfgNeu = buildWorkConfig(await db.select(db.entries).get());
      expect(cfgNeu.dienst('Krank')?.kind, 'plan');
      expect(cfgNeu.dienst('Krank')?.account, isNull);
    });

    test('Selbst angelegte Dienstart „Krankheit“ oder gelöschtes Krank werden respektiert', () async {
      await repo.seedWork();
      await db.customStatement("DELETE FROM entries WHERE id = 'wk-dienst-Krank'");
      await repo.putEntry('mein-krank', dienstType, 'Krankheit', {'kind': 'plan', 'min': 0, 'credit': 0, 'order': 50});
      await repo.ensureWorkDefaults();
      expect((await dienste()).where((e) => e.title.startsWith('Krank')).length, 1);
      // gelöscht -> bleibt gelöscht
      await db.customStatement("UPDATE entries SET deleted = 1 WHERE id = 'mein-krank'");
      await repo.ensureWorkDefaults();
      expect((await dienste()).where((e) => e.title.startsWith('Krank')).length, 1);
    });

    test('Einstellungen mit Tarifregeln speichern und laden; ohne Einträge gelten die Voreinstellungen', () async {
      final leer = buildWorkConfig([]);
      expect(leer.rules.kontoCap, 6000);
      expect((leer.refYear, leer.refDay), (defaultRefYear, defaultRefDay));
      expect(leer.rules.kontoCapFirst, 2027);
      expect(leer.rules.kontoCapEvery, 2);
      await repo.putEntry('wk-einst', einstType, 'Einstellungen', {
        'tagessoll': 480, 'refYear': 2028, 'refDay': 5,
        'kontoCapOn': true, 'kontoCap': 7200, 'kontoCapFirst': 2029, 'kontoCapEvery': 3, 'capMonth': 6, 'capDay': 30, 'azvVerfallAb': 2027,
      });
      final c = buildWorkConfig(await db.select(db.entries).get());
      expect(c.rules.kontoCap, 7200);
      expect((c.refYear, c.refDay), (2028, 5)); // gespeicherter Anker hat Vorrang vor der Voreinstellung
      expect(c.rules.kontoCapEvery, 3);
      expect(c.rules.capApplies(2029), isTrue);
      expect(c.rules.capApplies(2030), isFalse);
      expect(c.rules.capApplies(2032), isTrue);
      expect(c.rules.capDate(2029), DateTime(2029, 6, 30));
      expect(c.rules.azvVerfallAb, 2027);
      // Alte Einstellungen ohne neue Felder: Voreinstellungen
      await repo.putEntry('wk-einst', einstType, 'Einstellungen', {'tagessoll': 480, 'refYear': 2028, 'refDay': 5});
      expect(buildWorkConfig(await db.select(db.entries).get()).rules.kontoCap, 6000);
    });
  });
}
