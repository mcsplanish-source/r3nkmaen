import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/work_repo.dart';
import 'package:eigene_app/logic/holidays.dart';
import 'package:eigene_app/logic/work.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  WorkConfig cfg(List<HolidayRule> rules, {Map<int, YearConfig> years = const {}}) =>
      WorkConfig(dienste: defaultDienste, zyklus: defaultZyklus, years: years, holidays: HolidayCalendar(rules));

  test('Vorbelegung verhält sich wie bisher', () {
    final c = WorkConfig(dienste: defaultDienste, zyklus: defaultZyklus);
    expect(c.holidays.forYear(2026).length, 9);
    expect(c.holidays.all(2026).length, 11);
    expect(c.holidayName(DateTime(2026, 12, 24)), 'Heiligabend (Soll-frei)');
    expect(c.holidayName(DateTime(2026, 12, 31)), 'Silvester (Soll-frei)');
    expect(c.sollFrei(DateTime(2026, 12, 24)), isTrue);
    expect(c.sollFrei(DateTime(2026, 4, 3)), isTrue); // Karfreitag
    expect(c.sollFrei(DateTime(2026, 4, 2)), isFalse);
    expect(Holidays.nameOf(DateTime(2026, 12, 24)), isNull); // in Kalendern kein Feiertag
    expect(Holidays.nameOf(DateTime(2026, 12, 25)), '1. Weihnachtstag');
  });

  test('Regeln: Ostern-Abstand, festes Datum, Gültigkeit von/bis, 29.02.', () {
    const rules = [
      HolidayRule(id: 'a', name: 'Rosenmontag', easter: true, offset: -48),
      HolidayRule(id: 'b', name: 'Schalttag', month: 2, day: 29),
      HolidayRule(id: 'c', name: 'Nur 2027', month: 6, day: 15, fromYear: 2027, toYear: 2027),
    ];
    final c = HolidayCalendar(rules);
    expect(c.forYear(2026)[DateTime(2026, 2, 16)], 'Rosenmontag');
    expect(c.forYear(2026).containsKey(DateTime(2026, 3, 1)), isFalse);
    expect(c.forYear(2028)[DateTime(2028, 2, 29)], 'Schalttag');
    expect(c.forYear(2027)[DateTime(2027, 6, 15)], 'Nur 2027');
    expect(c.forYear(2026).containsKey(DateTime(2026, 6, 15)), isFalse);
    expect(c.forYear(2028).containsKey(DateTime(2028, 6, 15)), isFalse);
  });

  test('Soll: 24.12. mit Soll, Feiertag gestrichen, ohne Soll-frei', () {
    // 24.12.2026 = Donnerstag, 03.04.2026 = Karfreitag, 01.01.2026 = Donnerstag
    final ohneHeiligabend = [for (final r in defaultHolidayRules) if (r.id != 'ft-heiligabend') r];
    expect(calcDay(cfg(ohneHeiligabend), DateTime(2026, 12, 24), null).soll, 480);
    expect(calcDay(cfg(defaultHolidayRules), DateTime(2026, 12, 24), null).soll, 0);
    final mitSoll = [for (final r in defaultHolidayRules) r.id == 'ft-neujahr' ? r.copyWith(sollfrei: false) : r];
    final d = calcDay(cfg(mitSoll), DateTime(2026, 1, 1), null);
    expect(d.soll, 480);
    expect(d.holiday, 'Neujahr'); // bleibt benannt
    final ohneKarfreitag = [for (final r in defaultHolidayRules) if (r.id != 'ft-karfreitag') r];
    expect(calcDay(cfg(ohneKarfreitag), DateTime(2026, 4, 3), null).soll, 480);
  });

  test('Stundenkonto früherer Jahre bleibt, wenn Feiertage ab 2027 geändert werden', () {
    final years = {2026: const YearConfig(startMin: 0), 2027: const YearConfig()};
    final alt = WorkCalc(cfg(defaultHolidayRules, years: years), {});
    final neu = WorkCalc(cfg([for (final r in defaultHolidayRules) r.id == 'ft-karfreitag' ? r.copyWith(toYear: 2026) : r], years: years), {});
    expect(neu.year(2026).sollTotal, alt.year(2026).sollTotal);
    expect(neu.year(2027).sollTotal, alt.year(2027).sollTotal + 480); // 2027: Karfreitag (26.03.) wird Arbeitstag
  });

  group('Datenbank', () {
    late AppDatabase db;
    late Repo repo;
    setUp(() async {
      db = AppDatabase.memory();
      repo = await Repo.open(db);
      await repo.seedWork();
      await repo.ensureWorkDefaults();
    });
    tearDown(() => db.close());

    Future<WorkConfig> load() async => buildWorkConfig(await (db.select(db.entries)..where((t) => t.deleted.equals(false))).get());

    test('Erststart legt die Vorbelegung einmal an, Wiederholung ändert nichts', () async {
      var c = await load();
      expect(c.holidays.rules.length, 11);
      await repo.ensureWorkDefaults();
      await repo.ensureWorkDefaults();
      c = await load();
      expect(c.holidays.rules.length, 11);
      expect(c.holidays.forYear(2026).length, 9);
    });

    test('Ältere Datenbank ohne Feiertags-Einträge: Vorbelegung gilt, danach bearbeitbar', () async {
      await db.customStatement("DELETE FROM entries WHERE type = 'feiertag'");
      var c = await load();
      expect(c.holidays.forYear(2026).length, 9); // Rückfall auf die Vorbelegung
      await repo.ensureWorkDefaults();
      c = await load();
      expect(c.holidays.rules.length, 11);
    });

    test('Streichen nur 2027: 2026 und 2028 bleiben', () async {
      var c = await load();
      final r = c.holidays.rules.firstWhere((x) => x.id == 'ft-pfingstmontag');
      await repo.saveHolidayRule(r, null, 2027, onlyThisYear: true);
      c = await load();
      expect(c.holidays.forYear(2026).containsValue('Pfingstmontag'), isTrue);
      expect(c.holidays.forYear(2027).containsValue('Pfingstmontag'), isFalse);
      expect(c.holidays.forYear(2028).containsValue('Pfingstmontag'), isTrue);
    });

    test('Streichen ab 2027 und Ändern ab 2027: frühere Jahre unverändert', () async {
      var c = await load();
      await repo.saveHolidayRule(c.holidays.rules.firstWhere((x) => x.id == 'ft-himmelfahrt'), null, 2027, onlyThisYear: false);
      final sil = c.holidays.rules.firstWhere((x) => x.id == 'ft-silvester');
      await repo.saveHolidayRule(sil, sil.copyWith(sollfrei: false), 2028, onlyThisYear: false);
      c = await load();
      expect(c.holidays.forYear(2026).containsValue('Christi Himmelfahrt'), isTrue);
      expect(c.holidays.forYear(2027).containsValue('Christi Himmelfahrt'), isFalse);
      expect(c.holidays.forYear(2035).containsValue('Christi Himmelfahrt'), isFalse);
      expect(c.sollFrei(DateTime(2027, 12, 31)), isTrue); // Freitag 31.12.2027, noch soll-frei
      expect(c.sollFrei(DateTime(2028, 12, 29)), isFalse); // Freitag in 2028: 31.12. ist ein Sonntag, Regel hier nur geprüft über all()
      expect(c.holidays.all(2028)[DateTime(2028, 12, 31)]!.sollfrei, isFalse);
      expect(c.holidays.all(2027)[DateTime(2027, 12, 31)]!.sollfrei, isTrue);
    });

    test('Ändern nur 2027 mitten in einer Regel teilt sie in drei Teile; Hinzufügen', () async {
      var c = await load();
      final r = c.holidays.rules.firstWhere((x) => x.id == 'ft-einheit');
      await repo.saveHolidayRule(r, r.copyWith(month: 10, day: 4, name: 'Einheit verschoben'), 2027, onlyThisYear: true);
      c = await load();
      expect(c.holidays.forYear(2026)[DateTime(2026, 10, 3)], 'Tag der Deutschen Einheit');
      expect(c.holidays.forYear(2027)[DateTime(2027, 10, 4)], 'Einheit verschoben');
      expect(c.holidays.forYear(2027).containsKey(DateTime(2027, 10, 3)), isFalse);
      expect(c.holidays.forYear(2028)[DateTime(2028, 10, 3)], 'Tag der Deutschen Einheit');
      await repo.saveHolidayRule(null, const HolidayRule(id: '', name: 'Betriebsfeier', month: 7, day: 10), 2027, onlyThisYear: false);
      c = await load();
      expect(c.holidays.forYear(2026).containsValue('Betriebsfeier'), isFalse);
      expect(c.holidays.forYear(2027)[DateTime(2027, 7, 10)], 'Betriebsfeier');
      expect(c.holidays.forYear(2031)[DateTime(2031, 7, 10)], 'Betriebsfeier');
    });

    test('Alles streichen bleibt gestrichen (kein Rückfall auf die Vorbelegung)', () async {
      var c = await load();
      for (final r in c.holidays.rules) {
        await repo.saveHolidayRule(r, null, 2000, onlyThisYear: false);
      }
      await repo.ensureWorkDefaults();
      c = await load();
      expect(c.holidays.forYear(2026), isEmpty);
    });
  });
}
