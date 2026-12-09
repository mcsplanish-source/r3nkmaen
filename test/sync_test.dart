import 'dart:typed_data';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/haushalt_repo.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sport_repo.dart';
import 'package:eigene_app/data/work_repo.dart';
import 'package:eigene_app/data/sync.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Repo a, b;
  late SyncService sa, sb;
  late AppDatabase da, dbb;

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

  Future<void> tick() => Future<void>.delayed(const Duration(milliseconds: 4));

  /// Datei von [from] erstellen und bei [to] einlesen (über Bytes, wie beim USB-Stick).
  Future<SyncResult> send(
    SyncService from,
    SyncService to, {
    bool delta = false,
  }) async {
    final peer = delta ? to.repo.deviceId : null;
    final f = await from.createFile(peerId: peer);
    final bytes = await from.encode(f, peerId: peer);
    final read = to.decode(bytes);
    final preview = await to.preview(read);
    final applied = await to.apply(read);
    expect(applied.added, preview.added);
    expect(applied.changed, preview.changed);
    return applied;
  }

  Future<int> count(AppDatabase d, String table) async =>
      (await d.customSelect('SELECT COUNT(*) AS n FROM $table').getSingle())
          .read<int>('n');

  test(
    'Erster Abgleich überträgt Daten, Standardlisten werden nicht doppelt',
    () async {
      final hid = await a.saveHorse(
        data: const HorsesCompanion(name: Value('Testpferd')),
      );
      await a.saveRide(
        data: RidesCompanion(
          date: const Value('2026-12-01'),
          horseId: Value(hid),
          minutes: const Value(45),
        ),
      );
      final choicesB = await count(dbb, 'choices');
      final r = await send(sa, sb);
      expect(r.nothingToDo, isFalse);
      expect((await b.horses()).single.name, 'Testpferd');
      expect((await b.watchRides().first).single.minutes, 45);
      expect(
        await count(dbb, 'choices'),
        choicesB,
        reason: 'keine doppelten Auswahllisten',
      );
      expect(await count(da, 'choices'), choicesB);
    },
  );

  test('Alle Tabellen lassen sich übertragen (auch Spalten wie „on“)', () async {
    final hid = await a.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
    await a.saveWeight(horseId: hid, on: '2026-12-01', kg: 512.5);
    await a.saveHealth(horseId: hid, kind: 'Impfung', lastOn: '2026-01-01', intervalWeeks: 52);
    final rid = await a.saveRide(
        data: RidesCompanion(date: const Value('2026-12-01'), horseId: Value(hid), grade: const Value(7.5)));
    await a.saveDetail(rideId: rid, data: const RideDetailsCompanion(exercise: Value('Volte'), quality: Value(4)));
    await a.saveHorseDay(date: '2026-12-02', horseId: hid, activity: 'Reiten', who: 'Person B');
    await a.saveDayNote('2026-12-02', 'Schmied');
    await a.saveEntry(type: 'lektion', title: 'Schulterherein', data: '{"sitz":"gerade"}', flag: true);
    await a.saveTask(title: 'Hufe', area: 'Reiten', priority: 'hoch', status: 'offen', repeat: 'monatlich', dueDay: 5);
    final vid = await a.saveVehicle(data: const VehiclesCompanion(name: Value('Testwagen'), tuvDue: Value('2027-05-01')));
    await a.saveCarItem(
        data: CarItemsCompanion(vehicleId: Value(vid), kind: const Value('kraftstoff'), amount: const Value(55.5), liters: const Value(40)));
    await a.saveMedBill(data: const MedBillsCompanion(title: Value('Zahnarzt'), amount: Value(120), aidAmount: Value(60)));
    await a.saveWorkDay('2026-12-03', change: 'Urlaub', hours: 480, note: 'Test');
    await a.saveRun(data: const SportRunsCompanion(date: Value('2026-12-03'), km: Value(7.5), seconds: Value(3000)));
    await a.saveSet(data: const SportSetsCompanion(date: Value('2026-12-03'), exercise: Value('Kreuzheben'), kg: Value(64), reps: Value(20)));
    await a.saveOtherSport(data: const SportOtherCompanion(date: Value('2026-12-03'), sport: Value('Radfahren'), cost: Value(3)));
    await a.setSetting('name', 'Name Test');
    await da.into(da.bookings).insert(BookingsCompanion.insert(
        id: 'b1', updatedAt: a.stampFast(), updatedBy: a.deviceId, createdAt: 1, year: 2026, amount: 12.5));
    await send(sa, sb);
    expect((await dbb.select(dbb.horseWeights).get()).single.kg, 512.5);
    expect((await dbb.select(dbb.horseWeights).get()).single.on, '2026-12-01');
    expect((await dbb.select(dbb.horseHealth).get()).single.intervalWeeks, 52);
    expect((await dbb.select(dbb.rides).get()).single.grade, 7.5);
    expect((await dbb.select(dbb.rideDetails).get()).single.exercise, 'Volte');
    expect((await dbb.select(dbb.horseDays).get()).single.who, 'Person B');
    expect((await dbb.select(dbb.calendarDays).get()).single.note, 'Schmied');
    final e = (await dbb.select(dbb.entries).get()).single;
    expect(e.flag, isTrue);
    expect(await b.setting('name'), 'Name Test');
    expect((await dbb.select(dbb.bookings).get()).single.amount, 12.5);
    expect((await b.watchTasks().first).single.title, 'Hufe');
    expect((await b.watchTasks().first).single.repeat, 'monatlich');
    expect((await b.watchVehicles().first).single.tuvDue, '2027-05-01');
    expect((await dbb.select(dbb.carItems).get()).single.liters, 40);
    expect((await b.watchMedBills().first).single.aidAmount, 60);
    expect((await dbb.select(dbb.workDays).get()).single.hours, 480);
    expect((await dbb.select(dbb.sportRuns).get()).single.km, 7.5);
    expect((await dbb.select(dbb.sportSets).get()).single.reps, 20);
    expect((await dbb.select(dbb.sportOther).get()).single.sport, 'Radfahren');
  });

  test('Dieselbe Datei zweimal einlesen ändert nichts', () async {
    await a.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
    final f = await sa.createFile();
    final bytes = await sa.encode(f);
    await sb.apply(sb.decode(bytes));
    final again = await sb.apply(sb.decode(bytes));
    expect(again.nothingToDo, isTrue);
    expect(again.added, 0);
    expect(await count(dbb, 'horses'), 1);
  });

  test(
    'Nacheinander geänderte Einträge: kein Konflikt, neuere Fassung gilt',
    () async {
      await a.saveTask(
        title: 'Hufe',
        area: 'Reiten',
        priority: 'hoch',
        status: 'offen',
      );
      await send(sa, sb);
      final id = (await b.watchTasks().first).single.id;
      await tick();
      final t = (await b.watchTasks().first).single;
      await b.saveTask(
        id: id,
        title: 'Hufe prüfen',
        area: t.area,
        priority: t.priority,
        status: t.status,
      );
      final r = await send(sb, sa, delta: true);
      expect(r.conflicts, 0);
      expect((await a.watchTasks().first).single.title, 'Hufe prüfen');
      expect(await da.select(da.conflicts).get(), isEmpty);
    },
  );

  test('Gleichzeitige Änderung: Neuere gewinnt, Ältere in der Konfliktliste, Zurückholen geht', () async {
    await a.saveTask(
      title: 'Hufe',
      area: 'Reiten',
      priority: 'hoch',
      status: 'offen',
    );
    await send(sa, sb);
    await send(sb, sa); // beide kennen einander
    final id = (await a.watchTasks().first).single.id;
    // A ändert zuerst, B danach (neuer)
    await a.saveTask(
      id: id,
      title: 'Version A',
      area: 'Reiten',
      priority: 'hoch',
      status: 'offen',
    );
    await tick();
    await b.saveTask(
      id: id,
      title: 'Version B',
      area: 'Reiten',
      priority: 'hoch',
      status: 'offen',
    );
    final toB = await send(sa, sb, delta: true);
    // bei B: A ist älter -> B behält, A kommt in die Konfliktliste
    expect(toB.conflicts, 1);
    expect((await b.watchTasks().first).single.title, 'Version B');
    await send(sb, sa, delta: true);
    expect((await a.watchTasks().first).single.title, 'Version B');
    // Die Konfliktliste steht bei dem Gerät, das beide Fassungen gesehen hat (B)
    final conf = await sb.watchConflicts().first;
    expect(conf.single.rowId, id);
    final other = {
      for (final e
          in (await dbb.customSelect('SELECT * FROM tasks').get())
              .first
              .data
              .entries)
        e.key: e.value,
    }..['title'] = 'Version A';
    expect(
      SyncService.diff(
        await sb.currentRow(conf.single),
        other,
      ).any((d) => d.$1 == 'title'),
      isTrue,
    );
    await sb.restore(conf.single);
    expect((await b.watchTasks().first).single.title, 'Version A');
    expect(await sb.watchConflicts().first, isEmpty);
    // Zurückgeholte Fassung wandert beim nächsten Abgleich zu A
    await send(sb, sa, delta: true);
    expect((await a.watchTasks().first).single.title, 'Version A');
    // und danach gibt es keine Rückmeldung mehr
    expect((await send(sa, sb, delta: true)).conflicts, 0);
  });

  test('Löschen kommt auf dem anderen Gerät an', () async {
    final hid = await a.saveHorse(
      data: const HorsesCompanion(name: Value('Testpferd')),
    );
    await send(sa, sb);
    await send(sb, sa);
    await tick();
    await a.softDelete(a.db.horses, hid);
    await send(sa, sb, delta: true);
    expect(await b.horses(), isEmpty);
    expect(
      await count(dbb, 'horses'),
      1,
      reason: 'bleibt als gelöscht markiert',
    );
  });

  test('Datei enthält nur, was das andere Gerät noch nicht kennt', () async {
    await a.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
    await send(sa, sb);
    await send(sb, sa);
    final full = (await sa.createFile()).rowCount;
    final delta = (await sa.createFile(peerId: b.deviceId)).rowCount;
    expect(delta, lessThan(full));
    expect(delta, 0);
    await tick();
    await a.saveHorse(data: const HorsesCompanion(name: Value('Testpony')));
    expect((await sa.createFile(peerId: b.deviceId)).rowCount, 1);
  });

  test('Eigene Datei und fremde Dateien werden abgewiesen', () async {
    final f = await sa.createFile();
    final own = sa.decode(await sa.encode(f));
    expect(() => sa.preview(own), throwsA(isA<SyncException>()));
    expect(
      () => sa.decode(Uint8List.fromList([1, 2, 3])),
      throwsA(isA<SyncException>()),
    );
  });
}
