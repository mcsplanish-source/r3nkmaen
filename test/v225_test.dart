import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/haushalt_repo.dart';
import 'package:eigene_app/data/kalender_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/logic/erinnerung.dart';
import 'package:eigene_app/logic/kalender/recurrence.dart';
import 'package:eigene_app/logic/kalender/termin.dart';
import 'package:eigene_app/logic/phone_sync.dart';
import 'package:eigene_app/platform/phone_bridge.dart';
import 'package:flutter_test/flutter_test.dart';

// Alle Daten in diesen Tests sind erfunden.

class FakeBridge extends PhoneBridge {
  FakeBridge();
  List<Erinnerung>? reminders;
  Map<String, List<String>>? widget;
  int calls = 0;
  @override
  bool get available => true;
  @override
  Future<void> sync({List<Erinnerung>? reminders, Map<String, List<String>>? widget, Map<String, Object?>? overview, Map<String, String>? format, bool privat = false}) async {
    calls++;
    this.reminders = reminders;
    this.widget = widget;
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final jetzt = DateTime(2026, 6, 1, 9, 0);

  Termin t(String id, String s, String e, {bool allDay = false, Recurrence? rec, String loc = ''}) => Termin(
      id: id, title: 'T$id', start: DateTime.parse(s), end: DateTime.parse(e), allDay: allDay, recurrence: rec, location: loc);

  test('Erinnerungen: Vorlauf, ganze Tage, Vergangenes, Serie', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await repo.saveTask(title: 'Steuer', area: 'Haushalt', priority: 'normal', status: 'offen', dueOn: '2026-06-03');
    await repo.saveTask(title: 'Alt', area: 'Haushalt', priority: 'normal', status: 'offen', dueOn: '2026-05-01');
    await repo.saveTask(title: 'Fertig', area: 'Haushalt', priority: 'normal', status: 'erledigt', dueOn: '2026-06-04');
    await repo.saveVehicle(data: const VehiclesCompanion(name: Value('Testwagen'), tuvDue: Value('2026-06-08')));
    final tasks = await db.select(db.tasks).get();
    final fz = await db.select(db.vehicles).get();
    final termine = [
      t('1', '2026-06-01T10:00', '2026-06-01T11:00', loc: 'Praxis'), // heute 10:00, Vorlauf 30 → 9:30
      t('2', '2026-06-01T09:10', '2026-06-01T09:40'), // Erinnerung 8:40 liegt schon hinter uns
      t('3', '2026-06-02T00:00', '2026-06-02T00:00', allDay: true),
      t('4', '2026-06-02T07:00', '2026-06-02T08:00', rec: const Recurrence(freq: RecurrenceFreq.daily, interval: 1)),
    ];
    final r = planErinnerungen(now: jetzt, termine: termine, tasks: tasks, vehicles: fz, tageVoraus: 10);
    final e1 = r.firstWhere((e) => e.key.startsWith('termin:1:'));
    expect(e1.at, DateTime(2026, 6, 1, 9, 30));
    expect(e1.text, contains('10:00'));
    expect(e1.text, contains('Praxis'));
    expect(r.where((e) => e.key.startsWith('termin:2:')), isEmpty);
    expect(r.firstWhere((e) => e.key.startsWith('termin:3:')).at, DateTime(2026, 6, 2, 8, 0));
    // Serie: jeden Tag eine eigene Erinnerung, 30 Minuten vorher
    final serie = r.where((e) => e.key.startsWith('termin:4:')).toList();
    expect(serie.length, 10);
    expect(serie.first.at, DateTime(2026, 6, 2, 6, 30));
    // Aufgaben: nur offene und nicht vergangene
    expect(r.where((e) => e.key.startsWith('aufgabe:')).map((e) => e.text), ['Steuer']);
    // TÜV: eine Woche vorher und am Tag
    // eine Woche vorher wäre heute 8:00 Uhr und damit schon vorbei
    expect(r.where((e) => e.key.startsWith('tuev7:')), isEmpty);
    expect(r.where((e) => e.key.startsWith('tuev:')).single.at, DateTime(2026, 6, 8, 8, 0));
    // sortiert
    for (var i = 1; i < r.length; i++) {
      expect(r[i].at.isBefore(r[i - 1].at), isFalse);
    }
    await db.close();
  });

  test('Erinnerungen: Obergrenze', () {
    final viele = [
      for (var i = 0; i < 100; i++) t('$i', '2026-06-02T10:00', '2026-06-02T11:00'),
    ];
    final r = planErinnerungen(now: jetzt, termine: viele, tasks: const [], vehicles: const []);
    expect(r.length, erinnerungMaximal);
  });

  test('PhoneSync: aus = nichts wird übergeben; an = Erinnerungen und Widget', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await repo.saveTermin(t('', '2026-06-01T10:00', '2026-06-01T11:00'));
    await repo.saveTask(title: 'Steuer', area: 'Haushalt', priority: 'normal', status: 'offen', dueOn: '2026-06-01');
    final bridge = FakeBridge();
    final sync = PhoneSync(repo, bridge: bridge);

    await sync.run(now: jetzt);
    expect(bridge.calls, 1);
    expect(bridge.reminders, isNull);
    expect(bridge.widget, isNull);

    await repo.setLocalValue(kErinnerungen, '1');
    await repo.setLocalValue(kErinnerungVorlauf, '15');
    await sync.run(now: jetzt);
    expect(bridge.reminders, isNotNull);
    expect(bridge.reminders!.map((e) => e.at), contains(DateTime(2026, 6, 1, 9, 45)));
    expect(bridge.widget, isNull);

    await repo.setLocalValue(kWidgetInhalt, '1');
    await sync.run(now: jetzt);
    final heute = bridge.widget!['2026-06-01']!;
    expect(heute.any((z) => z.startsWith('10:00 ')), isTrue);
    expect(heute, contains('Aufgabe: Steuer'));
    expect(bridge.widget!.length, 7);
    await db.close();
  });

  test('PhoneSync ohne Android macht nichts', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await PhoneSync(repo).run(now: jetzt); // PhoneBridge.available ist am PC falsch
    await db.close();
  });
}
