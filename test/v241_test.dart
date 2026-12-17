import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sync.dart';
import 'package:eigene_app/logic/pferde_sortierung.dart';
import 'package:flutter_test/flutter_test.dart';

import 'migration_test.dart' show dropLogTriggers;

// Alle Pferde und Daten in diesen Tests sind erfunden.

typedef P = ({String id, String name, String? since, bool fav});

List<String> sortiert(List<P> pferde, PferdeSortierung nach, Map<String, RittInfo> info) => [
      for (final p in sortierePferde<P>(pferde,
          nach: nach,
          id: (p) => p.id,
          name: (p) => p.name,
          since: (p) => p.since,
          favorit: (p) => p.fav,
          info: info))
        p.name,
    ];

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('Sortierung', () {
    final pferde = <P>[
      (id: 'a', name: 'Cora', since: '2019-04-01', fav: false),
      (id: 'b', name: 'anton', since: null, fav: false),
      (id: 'c', name: 'Bella', since: '2021-06-10', fav: false),
      (id: 'd', name: 'Dino', since: null, fav: false),
    ];
    final info = {
      'a': const RittInfo(erster: '2020-01-05', letzter: '2026-11-30', anzahl: 40),
      'b': const RittInfo(erster: '2018-03-03', letzter: '2026-12-10', anzahl: 7),
      'c': const RittInfo(erster: '2021-01-01', letzter: '2025-05-05', anzahl: 120),
    };

    test('Name A–Z ohne Rücksicht auf Groß-/Kleinschreibung', () {
      expect(sortiert(pferde, PferdeSortierung.name, info), ['anton', 'Bella', 'Cora', 'Dino']);
    });

    test('Erster Ritt: früheres Datum aus Steckbrief und Ritten, ohne Datum hinten', () {
      expect(ersterRitt('2019-04-01', info['a']), '2019-04-01');
      expect(ersterRitt('2021-06-10', info['c']), '2021-01-01');
      expect(ersterRitt(null, info['b']), '2018-03-03');
      expect(ersterRitt('', null), isNull);
      expect(sortiert(pferde, PferdeSortierung.ersterRittAlt, info), ['anton', 'Cora', 'Bella', 'Dino']);
      expect(sortiert(pferde, PferdeSortierung.ersterRittNeu, info), ['Bella', 'Cora', 'anton', 'Dino']);
    });

    test('Zuletzt geritten und Anzahl Ritte', () {
      expect(sortiert(pferde, PferdeSortierung.zuletzt, info), ['anton', 'Cora', 'Bella', 'Dino']);
      expect(sortiert(pferde, PferdeSortierung.anzahl, info), ['Bella', 'Cora', 'anton', 'Dino']);
    });

    test('Favoriten immer oben, untereinander in der gewählten Sortierung', () {
      final mitFav = [
        for (final p in pferde) (id: p.id, name: p.name, since: p.since, fav: p.id == 'd' || p.id == 'a'),
      ];
      expect(sortiert(mitFav, PferdeSortierung.name, info), ['Cora', 'Dino', 'anton', 'Bella']);
      expect(sortiert(mitFav, PferdeSortierung.anzahl, info), ['Cora', 'Dino', 'Bella', 'anton']);
    });

    test('Unbekannter gespeicherter Wert fällt auf Name zurück', () {
      expect(PferdeSortierung.vonKey('anzahl'), PferdeSortierung.anzahl);
      expect(PferdeSortierung.vonKey('quatsch'), PferdeSortierung.name);
      expect(PferdeSortierung.vonKey(null), PferdeSortierung.name);
    });
  });

  group('Datenbank', () {
    late AppDatabase db;
    late Repo repo;
    setUp(() async {
      db = AppDatabase.memory();
      repo = await Repo.open(db);
    });
    tearDown(() => db.close());

    test('Ritt-Kennzahlen folgen neuen und gelöschten Ritten', () async {
      final h = await repo.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
      expect(await repo.watchRittInfo().first, isEmpty);
      await repo.saveRide(data: RidesCompanion(date: const Value('2024-05-01'), horseId: Value(h)));
      final r2 = await repo.saveRide(data: RidesCompanion(date: const Value('2023-02-02'), horseId: Value(h)));
      await repo.saveRide(data: RidesCompanion(date: const Value('2026-12-01'), horseId: Value(h)));
      var i = (await repo.watchRittInfo().first)[h]!;
      expect((i.erster, i.letzter, i.anzahl), ('2023-02-02', '2026-12-01', 3));
      await repo.softDelete(db.rides, r2);
      i = (await repo.watchRittInfo().first)[h]!;
      expect((i.erster, i.letzter, i.anzahl), ('2024-05-01', '2026-12-01', 2));
    });

    test('Favorit setzen und lösen, neues Pferd ist kein Favorit', () async {
      final h = await repo.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
      expect((await repo.horses()).single.favorite, isFalse);
      await repo.setHorseFavorite(h, true);
      expect((await repo.horses()).single.favorite, isTrue);
      // Speichern der Stammdaten lässt den Favoriten stehen
      await repo.saveHorse(id: h, data: const HorsesCompanion(name: Value('Neuer Name')));
      expect((await repo.horses()).single.favorite, isTrue);
      await repo.setHorseFavorite(h, false);
      expect((await repo.horses()).single.favorite, isFalse);
    });
  });

  group('Abgleich', () {
    late AppDatabase da, dbb;
    late Repo a, b;
    late SyncService sa, sb;
    setUp(() async {
      da = AppDatabase.memory();
      dbb = AppDatabase.memory();
      a = await Repo.open(da);
      b = await Repo.open(dbb);
      sa = SyncService(a);
      sb = SyncService(b);
    });
    tearDown(() async {
      await da.close();
      await dbb.close();
    });

    Future<SyncResult> send(SyncService from, SyncService to) async {
      final peer = to.repo.deviceId;
      final f = await from.createFile(peerId: peer);
      final bytes = await from.encode(f, peerId: peer);
      return to.apply(to.decode(bytes));
    }

    test('Favorit geht hin und zurück', () async {
      final h = await a.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
      await send(sa, sb);
      expect((await b.horses()).single.favorite, isFalse);
      await Future<void>.delayed(const Duration(milliseconds: 4));
      await a.setHorseFavorite(h, true);
      final r = await send(sa, sb);
      expect(r.byTable['horses']!.changed, 1);
      expect((await b.horses()).single.favorite, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 4));
      await b.setHorseFavorite(h, false);
      await send(sb, sa);
      expect((await a.horses()).single.favorite, isFalse);
    });

    test('Datei eines Geräts ohne Favoriten-Spalte: Pferd kommt an, kein Favorit', () async {
      await a.saveHorse(data: const HorsesCompanion(name: Value('Altpferd')));
      final peer = b.deviceId;
      final f = await sa.createFile(peerId: peer);
      for (final row in f.tables['horses']!) {
        row.remove('favorite');
      }
      await sb.apply(sb.decode(await sa.encode(f, peerId: peer)));
      final h = (await b.horses()).single;
      expect(h.name, 'Altpferd');
      expect(h.favorite, isFalse);
    });
  });

  test('Datenbank der Version 15 wird auf 16 gehoben (Favoriten), Pferde bleiben', () async {
    final dir = Directory.systemTemp.createTempSync('eigene_app_mig16');
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase.file(file);
    var repo = await Repo.open(db);
    final hid = await repo.saveHorse(
        data: const HorsesCompanion(name: Value('Bleibt'), since: Value('2020-02-02'), status: Value('ehemalig')));
    await dropLogTriggers(db);
    await db.customStatement('ALTER TABLE horses DROP COLUMN favorite');
    await db.customStatement('PRAGMA user_version = 15');
    await db.close();
    db = AppDatabase.file(file);
    repo = await Repo.open(db);
    final h = (await repo.horses()).single;
    expect((h.name, h.since, h.status, h.favorite), ('Bleibt', '2020-02-02', 'ehemalig', false));
    await repo.setHorseFavorite(hid, true);
    expect((await repo.horses()).single.favorite, isTrue);
    expect(await db.customSelect('PRAGMA user_version').getSingle().then((r) => r.read<int>('user_version')),
        AppDatabase.currentSchema);
    await db.close();
  });
}
