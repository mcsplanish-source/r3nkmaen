import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/lan_sync.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sync.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Repo a, b;
  late SyncService sa, sb;
  late AppDatabase da, dbb;
  late LanSyncServer server;
  late LanSyncClient client;

  setUp(() async {
    da = AppDatabase.memory();
    dbb = AppDatabase.memory();
    a = await Repo.open(da); // Anbieter
    b = await Repo.open(dbb); // Suchender
    sa = SyncService(a);
    sb = SyncService(b);
    server = LanSyncServer(sa);
    client = LanSyncClient(sb);
    await server.start(port: 0, discoveryPort: 48799);
  });
  tearDown(() async {
    await server.stop();
    await da.close();
    await dbb.close();
  });

  Future<LanDevice> dev() => client.hello('127.0.0.1', server.port);

  test('Suchen findet das anbietende Gerät (eigene Kennung wird ignoriert)', () async {
    final found = await client.discover(
        discoveryPort: 48799, wait: const Duration(milliseconds: 600), targets: [InternetAddress('127.0.0.1')]);
    expect(found.single.id, a.deviceId);
    expect(found.single.port, server.port);
  });

  test('Kopplung mit falschem Code scheitert, mit richtigem klappt', () async {
    final d = await dev();
    server.newCode();
    await expectLater(client.pair(d, '000000'), throwsA(isA<LanException>()));
    expect(await sb.pairKey(a.deviceId), isNull);
    await client.pair(d, server.code!);
    expect(await sb.pairKey(a.deviceId), isNotNull);
    expect(await sa.pairKey(b.deviceId), await sb.pairKey(a.deviceId));
    expect(server.code, isNull, reason: 'Code gilt nur einmal');
  });

  test('Nach fünf falschen Codes ist der Code gesperrt', () async {
    final d = await dev();
    final code = server.newCode();
    for (var i = 0; i < 5; i++) {
      await expectLater(client.pair(d, '000000'), throwsA(isA<LanException>()));
    }
    await expectLater(client.pair(d, code), throwsA(isA<LanException>()));
  });

  test('Ohne Kopplung kein Abgleich', () async {
    final d = await dev();
    await expectLater(client.syncWith(d), throwsA(predicate((e) => e is LanException && e.needsPairing)));
  });

  test('Abgleich in beide Richtungen über WLAN, danach wieder nichts Neues', () async {
    final hid = await a.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
    await a.saveWeight(horseId: hid, on: '2026-12-01', kg: 500);
    await b.saveTask(title: 'Vom Handy', area: 'Reiten', priority: 'hoch', status: 'offen');
    final d = await dev();
    server.newCode();
    await client.pair(d, server.code!);

    final events = <String>[];
    server.events.listen(events.add);
    final out = await client.syncWith(d);
    expect(out.received.added, greaterThan(0));
    expect((await b.horses()).single.name, 'Testpferd');
    expect((await dbb.select(dbb.horseWeights).get()).single.kg, 500);
    expect((await a.watchTasks().first).single.title, 'Vom Handy');

    await Future<void>.delayed(const Duration(milliseconds: 50));
    final again = await client.syncWith(d);
    expect(again.received.nothingToDo, isTrue);
    expect(again.sentRows, 0);
    expect(events, isNotEmpty);
  });

  test('Nach mehr als 30 Minuten ohne Abgleich ist der Code wieder nötig', () async {
    final d = await dev();
    server.newCode();
    await client.pair(d, server.code!);
    await client.syncWith(d); // frisch: ohne Code
    final later = DateTime.now().add(const Duration(minutes: 31));
    expect(await sb.codeRequired(d.id), isFalse);
    expect(await sb.codeRequired(d.id, now: later), isTrue);
    expect(await sa.codeRequired(sb.repo.deviceId, now: later), isTrue);
    // Zeitstempel zurückdrehen: Abgleich verlangt die Kopplung neu
    await dbb.customStatement("UPDATE local_meta SET value = '1' WHERE key LIKE 'pairauth:%'");
    await dbb.customStatement("UPDATE local_meta SET value = replace(value, '\"lastReceived\"', '\"x\"') WHERE key LIKE 'peer:%'");
    await dbb.customStatement("UPDATE local_meta SET value = replace(value, '\"lastSent\"', '\"y\"') WHERE key LIKE 'peer:%'");
    await expectLater(client.syncWith(d), throwsA(isA<LanException>().having((e) => e.needsPairing, 'needsPairing', true)));
    server.newCode();
    await client.pair(d, server.code!);
    await client.syncWith(d);
  });

  test('Falscher Schlüssel wird abgewiesen und die Kopplung vergessen', () async {
    final d = await dev();
    server.newCode();
    await client.pair(d, server.code!);
    await sb.storePairKey(a.deviceId, 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=');
    await expectLater(client.syncWith(d), throwsA(predicate((e) => e is LanException && e.needsPairing)));
    expect(await sb.pairKey(a.deviceId), isNull);
  });
}
