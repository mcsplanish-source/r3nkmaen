import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/kal3nder_uebernahme.dart';
import 'package:eigene_app/data/kalender_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/logic/kalender/day.dart';
import 'package:eigene_app/logic/kalender/recurrence.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/kal3nder_fixture.dart';

// Alle Daten in diesen Tests sind erfunden.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Kal3nderFixture fx;
  setUpAll(() async => fx = await Kal3nderFixture.bauen());

  test('Sicherung lesen: falsche Datei und unvollständige Datei', () {
    expect(() => Kal3nderSicherung.lesen(Uint8List.fromList(utf8.encode('irgendwas anderes, kein Kalender'))),
        throwsA(isA<KeineSicherung>()));
    expect(() => Kal3nderSicherung.lesen(Uint8List.sublistView(fx.bytes, 0, 20)), throwsA(isA<KeineSicherung>()));
  });

  test('Entsperren: Passwort, Wiederherstellungsschlüssel, falsches Passwort', () async {
    final s = Kal3nderSicherung.lesen(fx.bytes);
    expect(await s.entsperren(Kal3nderFixture.passwort), fx.dataKey);
    expect(await s.entsperren('abcde fghjk lmnpq-rstuv', wiederherstellung: true), fx.dataKey);
    await expectLater(s.entsperren('falsch'), throwsA(isA<FalschesGeheimnis>()));
    await expectLater(s.entsperren('FALSCH', wiederherstellung: true), throwsA(isA<FalschesGeheimnis>()));
  });

  test('Daten lesen: Termine, Serien, Kategorien, Zählung der nicht übernommenen Daten', () async {
    final s = Kal3nderSicherung.lesen(fx.bytes);
    final d = kal3nderLesen(s.datenbank, await s.entsperren(Kal3nderFixture.passwort));
    expect(d.termine.map((t) => t.title), ['Wochentreff', 'Probe', 'Ausflug']); // nach Beginn sortiert, ohne Gelöschtes
    expect(d.serien, 1);
    expect(d.kategorien.map((k) => k.name), ['Privat', 'Garten']); // ohne gelöschte
    final serie = d.termine.firstWhere((t) => t.id == 'a-2');
    expect(serie.recurrence!.freq, RecurrenceFreq.weekly);
    expect(serie.recurrence!.until, Day(2027, 3, 29));
    expect(serie.exdates, {Day(2027, 3, 8)});
    final ausflug = d.termine.firstWhere((t) => t.id == 'a-3');
    expect(ausflug.allDay, isTrue);
    expect((d.abweichungen, d.urlaubsplanungen, d.zeitbuchungen, d.tagesregeln), (1, 1, 2, 0));
  });

  test('Falscher Schlüssel für die Datenbank wird gemeldet', () async {
    final s = Kal3nderSicherung.lesen(fx.bytes);
    expect(() => kal3nderLesen(s.datenbank, Uint8List(32)), throwsA(isA<KeineSicherung>()));
  });

  test('Übernehmen: Kategorien nach Namen zusammenführen, zweimal ist gefahrlos, Gelöschtes bleibt gelöscht', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    addTearDown(db.close);
    final s = Kal3nderSicherung.lesen(fx.bytes);
    final d = kal3nderLesen(s.datenbank, await s.entsperren(Kal3nderFixture.passwort));

    final r1 = await kal3nderUebernehmen(repo, d);
    expect(r1.kategorienVorhanden, 1); // „Privat“ gibt es schon
    expect(r1.kategorienNeu, 1); // „Garten“
    expect((r1.termine.added, r1.termine.updated, r1.termine.unchanged), (3, 0, 0));
    final cats = {for (final c in await repo.calCategories()) c.name: c};
    expect(cats['Garten']!.color, 0xFF7CB342);
    expect(cats['Garten']!.inStats, isFalse);
    final probe = (await repo.termin('a-1'))!;
    expect(probe.categoryId, 'kat-privat'); // auf die vorhandene Kategorie gelegt
    expect(probe.location, 'Raum 1');
    expect((await repo.termin('a-2'))!.categoryId, cats['Garten']!.id);
    expect((await repo.termin('a-3'))!.categoryId, isNull);
    expect((await repo.termin('a-2'))!.exdates, {Day(2027, 3, 8)});

    final r2 = await kal3nderUebernehmen(repo, d);
    expect(r2.kategorienNeu, 0);
    expect((r2.termine.added, r2.termine.unchanged), (0, 3));
    expect((await repo.calCategories()).where((c) => c.name == 'Garten').length, 1);

    await repo.deleteTermin('a-1');
    final r3 = await kal3nderUebernehmen(repo, d);
    expect(r3.termine.skippedDeleted, 1);
    expect(await repo.termin('a-1'), isNull);
  });
}
