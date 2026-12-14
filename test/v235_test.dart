import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/kalender_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/logic/erinnerung.dart';
import 'package:eigene_app/logic/kalender/termin.dart';
import 'package:eigene_app/logic/pc_erinnerung.dart';
import 'package:eigene_app/logic/phone_sync.dart';
import 'package:flutter_test/flutter_test.dart';

// Alle Daten in diesen Tests sind erfunden.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Termin t(String s, String e, {bool allDay = false, String title = 'Test'}) =>
      Termin(id: '', title: title, start: DateTime.parse(s), end: DateTime.parse(e), allDay: allDay);

  group('Ruhezeit', () {
    const nacht = Ruhezeit(vonMin: 22 * 60, bisMin: 7 * 60);
    test('über Mitternacht', () {
      expect(nacht.enthaelt(DateTime(2026, 6, 1, 23, 0)), isTrue);
      expect(nacht.enthaelt(DateTime(2026, 6, 1, 6, 59)), isTrue);
      expect(nacht.enthaelt(DateTime(2026, 6, 1, 7, 0)), isFalse);
      expect(nacht.enthaelt(DateTime(2026, 6, 1, 21, 59)), isFalse);
      expect(nacht.verschiebe(DateTime(2026, 6, 1, 23, 30)), DateTime(2026, 6, 2, 7, 0));
      expect(nacht.verschiebe(DateTime(2026, 6, 2, 3, 0)), DateTime(2026, 6, 2, 7, 0));
      expect(nacht.verschiebe(DateTime(2026, 6, 2, 12, 0)), DateTime(2026, 6, 2, 12, 0));
      // Monatsende
      expect(nacht.verschiebe(DateTime(2026, 6, 30, 22, 0)), DateTime(2026, 7, 1, 7, 0));
    });
    test('am selben Tag und leer', () {
      const mittag = Ruhezeit(vonMin: 12 * 60, bisMin: 13 * 60);
      expect(mittag.verschiebe(DateTime(2026, 6, 1, 12, 30)), DateTime(2026, 6, 1, 13, 0));
      expect(mittag.enthaelt(DateTime(2026, 6, 1, 13, 0)), isFalse);
      const leer = Ruhezeit(vonMin: 600, bisMin: 600);
      expect(leer.enthaelt(DateTime(2026, 6, 1, 10, 0)), isFalse);
    });
  });

  test('Ruhezeit verschiebt Erinnerungen, Termine bleiben vor ihrem Beginn', () {
    const nacht = Ruhezeit(vonMin: 22 * 60, bisMin: 7 * 60);
    final jetzt = DateTime(2026, 6, 1, 20, 0);
    final termine = [
      t('2026-06-02T07:20', '2026-06-02T08:00', title: 'Früh'), // 6:50 liegt in der Ruhe → 7:00 ist noch vor 7:20
      t('2026-06-02T06:30', '2026-06-02T07:30', title: 'Sehr früh'), // 7:00 läge nach dem Beginn → bleibt 6:00
      t('2026-06-02T00:00', '2026-06-02T00:00', allDay: true, title: 'Ganztags'), // 8:00, nicht betroffen
    ];
    final r = planErinnerungen(now: jetzt, termine: termine, tasks: const [], vehicles: const [], ruhe: nacht);
    expect(r.firstWhere((e) => e.title == 'Früh').at, DateTime(2026, 6, 2, 7, 0));
    expect(r.firstWhere((e) => e.title == 'Sehr früh').at, DateTime(2026, 6, 2, 6, 0));
    expect(r.firstWhere((e) => e.title == 'Ganztags').at, DateTime(2026, 6, 2, 8, 0));
  });

  test('PhoneSync: Einstellungen für Abend vorher und Ruhezeit', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    final sync = PhoneSync(repo);
    expect(await sync.abendMin, isNull);
    expect(await sync.ruhezeit, isNull);
    await repo.setLocalValue(kErinnerungAbend, '1');
    await repo.setLocalValue(kErinnerungRuhe, '1');
    expect(await sync.abendMin, erinnerungAbendStandard);
    final r = (await sync.ruhezeit)!;
    expect((r.vonMin, r.bisMin), (ruhezeitVonStandard, ruhezeitBisStandard));
    await repo.setLocalValue(kErinnerungAbendUm, '${19 * 60 + 30}');
    await repo.setLocalValue(kErinnerungRuheVon, '${23 * 60}');
    await repo.setLocalValue(kErinnerungRuheBis, 'kaputt');
    expect(await sync.abendMin, 19 * 60 + 30);
    final r2 = (await sync.ruhezeit)!;
    expect((r2.vonMin, r2.bisMin), (23 * 60, ruhezeitBisStandard));
    expect(await sync.plane(now: DateTime(2026, 6, 1, 9)), isNull); // Erinnerungen selbst noch aus
    await db.close();
  });

  test('Abend vorher: Übersicht für morgen, leere Tage bleiben still', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await repo.saveTermin(t('2026-06-03T10:00', '2026-06-03T11:00', title: 'Zahnarzt'));
    await repo.saveTask(title: 'Steuer', area: 'Haushalt', priority: 'normal', status: 'offen', dueOn: '2026-06-03');
    final sync = PhoneSync(repo);
    await repo.setLocalValue(kErinnerungen, '1');
    final jetzt = DateTime(2026, 6, 1, 9, 0);

    var r = (await sync.plane(now: jetzt))!;
    expect(r.where((e) => e.key.startsWith('abend:')), isEmpty); // aus

    await repo.setLocalValue(kErinnerungAbend, '1');
    r = (await sync.plane(now: jetzt))!;
    final abend = r.where((e) => e.key.startsWith('abend:')).toList();
    final a = abend.firstWhere((e) => e.key == 'abend:2026-06-03');
    expect(a.at, DateTime(2026, 6, 2, 20, 0));
    expect(a.title, 'Vorschau Mi, 03.06.');
    expect(a.text, contains('10:00 Zahnarzt'));
    expect(a.text, contains('Aufgabe: Steuer'));
    // ein Tag ohne Eintrag und ohne Dienst: keine Vorschau
    expect(abend.where((e) => e.key == 'abend:2026-06-06'), isEmpty);

    // Uhrzeit einstellbar
    await repo.setLocalValue(kErinnerungAbendUm, '${18 * 60}');
    r = (await sync.plane(now: jetzt))!;
    expect(r.firstWhere((e) => e.key == 'abend:2026-06-03').at, DateTime(2026, 6, 2, 18, 0));

    // Ruhezeit verschiebt auch die Vorschau
    await repo.setLocalValue(kErinnerungAbendUm, '${23 * 60}');
    await repo.setLocalValue(kErinnerungRuhe, '1');
    r = (await sync.plane(now: jetzt))!;
    expect(r.firstWhere((e) => e.key == 'abend:2026-06-03').at, DateTime(2026, 6, 3, 7, 0));
    await db.close();
  });

  test('PC: fällige Erinnerungen kommen einmal, Schlummern wiederholt, Nachholen begrenzt', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await repo.saveTermin(t('2026-06-01T10:00', '2026-06-01T11:00', title: 'Zahnarzt')); // Erinnerung 9:30
    await repo.saveTermin(t('2026-06-01T07:30', '2026-06-01T08:00', title: 'Früher')); // Erinnerung 7:00
    final sync = PhoneSync(repo);
    final pc = PcErinnerung(sync);

    // aus: nichts
    expect(await pc.faellig(now: DateTime(2026, 6, 1, 9, 31)), isEmpty);

    await repo.setLocalValue(kErinnerungen, '1');
    await pc.eingeschaltet(now: DateTime(2026, 6, 1, 9, 0));
    // vor dem Einschalten Fälliges wird nicht nachgeholt, 9:30 schon
    var l = await pc.faellig(now: DateTime(2026, 6, 1, 9, 31));
    expect(l.map((e) => e.title), ['Zahnarzt']);
    // zweites Mal: nichts mehr
    expect(await pc.faellig(now: DateTime(2026, 6, 1, 9, 32)), isEmpty);

    // Schlummern: nach 10 Minuten wieder
    pc.schlummern(l, now: DateTime(2026, 6, 1, 9, 32));
    expect(await pc.faellig(now: DateTime(2026, 6, 1, 9, 41)), isEmpty);
    l = await pc.faellig(now: DateTime(2026, 6, 1, 9, 42));
    expect(l.map((e) => e.title), ['Zahnarzt']);
    expect(await pc.faellig(now: DateTime(2026, 6, 1, 9, 43)), isEmpty);

    // Neustart (neues Objekt): Gezeigtes bleibt gezeigt (steht in der Datenbank)
    expect(await PcErinnerung(sync).faellig(now: DateTime(2026, 6, 1, 9, 50)), isEmpty);
    await db.close();
  });

  test('PC: beim Start nachholen, aber höchstens 12 Stunden', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await repo.saveTermin(t('2026-06-01T07:30', '2026-06-01T08:00', title: 'Morgens')); // 7:00
    await repo.saveTermin(t('2026-06-01T20:30', '2026-06-01T21:00', title: 'Abends')); // 20:00
    await repo.setLocalValue(kErinnerungen, '1');
    await repo.setLocalValue(kErinnerungAb, '${DateTime(2026, 5, 1).millisecondsSinceEpoch}');
    final pc = PcErinnerung(PhoneSync(repo));
    // 20:30: Morgens (13,5 Stunden her) fällt heraus, Abends (30 Minuten her) wird nachgeholt
    final l = await pc.faellig(now: DateTime(2026, 6, 1, 20, 30));
    expect(l.map((e) => e.title), ['Abends']);
    await db.close();
  });
}
