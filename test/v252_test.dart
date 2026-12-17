import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/finance_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/rueckgaengig.dart';
import 'package:eigene_app/data/sparziel_repo.dart';
import 'package:eigene_app/data/sync.dart';
import 'package:eigene_app/data/work_repo.dart';
import 'package:eigene_app/logic/finance.dart';
import 'package:eigene_app/logic/pferdebild.dart';
import 'package:eigene_app/logic/rueckblick.dart';
import 'package:eigene_app/logic/sparziel.dart';
import 'package:eigene_app/logic/work.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'migration_test.dart' show dropLogTriggers;
import 'v240_test.dart' show testFoto;

// Alle Daten in diesen Tests sind erfunden.

Booking buchung(String date, double amount, {String kind = kindExpense, String? account = 'Giro', String? toAccount, String cat = 'Lebensmittel', String id = ''}) =>
    Booking(
      id: id.isEmpty ? 'b-$date-$amount-$kind' : id,
      updatedAt: 1,
      updatedBy: 't',
      deleted: false,
      createdAt: 1,
      date: date,
      year: int.parse(date.substring(0, 4)),
      account: account,
      toAccount: toAccount,
      category: kind == kindTransfer ? null : cat,
      amount: amount,
      kind: kind,
      source: 'app',
      oneOff: false,
    );

SportRun lauf(String date, double km, int sec, {String state = 'erledigt'}) =>
    SportRun(id: 'r-$date-$km', updatedAt: 1, updatedBy: 't', deleted: false, createdAt: 1, date: date, km: km, seconds: sec, state: state);

SportSet satz(String date, {String state = 'erledigt'}) =>
    SportSet(id: 's-$date-${DateTime.now().microsecondsSinceEpoch}', updatedAt: 1, updatedBy: 't', deleted: false, createdAt: 1, date: date, exercise: 'Kniebeuge', state: state, kg: 40, reps: 10);

SportOtherData anderer(String date, int sec) =>
    SportOtherData(id: 'o-$date', updatedAt: 1, updatedBy: 't', deleted: false, createdAt: 1, date: date, sport: 'Schwimmen', seconds: sec, state: 'erledigt');

Ride ritt(String date, String horse, int min) =>
    Ride(id: 'ritt-$date-$horse', updatedAt: 1, updatedBy: 't', deleted: false, createdAt: 1, date: date, horseId: horse, minutes: min);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  // ============================================================================ Belege
  group('Beleg-Fotos', () {
    test('Verkleinern: längste Seite 1600, lesbar, ohne GPS und Kameradaten', () {
      final roh = testFoto(w: 3000, h: 4000);
      final klein = belegVerkleinern(roh)!;
      final b = img.decodeJpg(klein)!;
      expect(b.width, 1200);
      expect(b.height, 1600);
      expect(klein.length, lessThan(roh.length));
      final exif = img.decodeJpgExif(klein);
      expect(exif == null || exif.isEmpty, isTrue);
      expect(latin1.decode(klein, allowInvalid: true).contains('Testkamera'), isFalse);
    });

    late AppDatabase db;
    late Repo repo;
    setUp(() async {
      db = AppDatabase.memory();
      repo = await Repo.open(db);
    });
    tearDown(() => db.close());

    Future<String> neueBuchung() => repo.saveBooking(
        data: const BookingsCompanion(date: Value('2026-12-10'), year: Value(2026), amount: Value(12.5), account: Value('Giro'), category: Value('Haushalt')));

    test('Bis zu drei Belege speichern, Reihenfolge, Zähler, Entfernen markiert nur', () async {
      final id = await neueBuchung();
      final f1 = belegVerkleinern(testFoto(w: 400, h: 300))!;
      final f2 = belegVerkleinern(testFoto(w: 300, h: 400))!;
      final f3 = belegVerkleinern(testFoto(w: 500, h: 500))!;
      await repo.setReceipts(id, [f1, f2, f3]);
      expect(await repo.receipts(id), [f1, f2, f3]);
      expect(await repo.watchReceiptCounts().first, {id: 3});
      expect(() => repo.setReceipts(id, [f1, f2, f3, f1]), throwsArgumentError);

      // Mittleres entfernen: Platz 2 bekommt das dritte Bild, Platz 3 wird gelöscht markiert.
      await repo.setReceipts(id, [f1, f3]);
      expect(await repo.receipts(id), [f1, f3]);
      final rows = await (db.select(db.bookingReceipts)..where((t) => t.bookingId.equals(id))).get();
      expect(rows, hasLength(3));
      expect(rows.where((r) => r.deleted).single.slot, 3);
      expect(rows.where((r) => r.deleted).single.image, '');
      expect(rows.map((r) => r.id).toSet(), {for (var s = 1; s <= 3; s++) FinanzenRepo.receiptId(id, s)});
    });

    test('Unveränderte Belege werden nicht neu gestempelt', () async {
      final id = await neueBuchung();
      final f1 = belegVerkleinern(testFoto(w: 400, h: 300))!;
      await repo.setReceipts(id, [f1]);
      final vorher = (await db.select(db.bookingReceipts).get()).single.updatedAt;
      await repo.setReceipts(id, [f1]);
      expect((await db.select(db.bookingReceipts).get()).single.updatedAt, vorher);
    });

    test('Buchung löschen und Rückgängig: Belege bleiben erhalten und sind nach Rückgängig wieder da', () async {
      final id = await neueBuchung();
      final id2 = await neueBuchung();
      final f = belegVerkleinern(testFoto(w: 400, h: 300))!;
      await repo.setReceipts(id, [f]);
      await repo.setReceipts(id2, [f, f]);
      final marke = await repo.rueckMarke();
      await repo.deleteBooking(id);
      await repo.bulkDeleteBookings([id2]);
      expect(await repo.receipts(id), hasLength(1), reason: 'Belege bleiben an der gelöschten Buchung');
      expect(await repo.receipts(id2), hasLength(2));
      await repo.rueckgaengigSeit(marke);
      expect((await repo.watchAllBookings().first).map((b) => b.id), containsAll([id, id2]));
      expect(await repo.receipts(id2), hasLength(2));
    });

    test('Belege stehen nicht im Änderungsprotokoll', () async {
      final id = await neueBuchung();
      await repo.setReceipts(id, [belegVerkleinern(testFoto(w: 400, h: 300))!]);
      final log = await (db.select(db.changeLog)..where((t) => t.tbl.equals('booking_receipts'))).get();
      expect(log, isEmpty);
    });

    test('Abgleich: Belege kommen an, Entfernen kommt an', () async {
      final dbb = AppDatabase.memory();
      final b = await Repo.open(dbb);
      final sa = SyncService(repo), sb = SyncService(b);
      Future<SyncResult> send(SyncService from, SyncService to) async {
        final peer = to.repo.deviceId;
        final f = await from.createFile(peerId: peer);
        return to.apply(to.decode(await from.encode(f, peerId: peer)));
      }

      final id = await neueBuchung();
      final f1 = belegVerkleinern(testFoto(w: 400, h: 300))!;
      final f2 = belegVerkleinern(testFoto(w: 600, h: 300))!;
      await repo.setReceipts(id, [f1, f2]);
      final r = await send(sa, sb);
      expect(r.byTable['booking_receipts']!.added, 2);
      expect(await b.receipts(id), [f1, f2]);
      await send(sb, sa);
      await Future<void>.delayed(const Duration(milliseconds: 4));
      await repo.setReceipts(id, [f2]);
      await send(sa, sb);
      expect(await b.receipts(id), [f2]);
      await dbb.close();
    });
  });

  test('Datenbank der Version 16 wird gehoben (Belege ab 17), Buchungen bleiben', () async {
    final dir = Directory.systemTemp.createTempSync('eigene_app_mig17');
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase.file(file);
    var repo = await Repo.open(db);
    final id = await repo.saveBooking(data: const BookingsCompanion(date: Value('2026-01-05'), year: Value(2026), amount: Value(3), account: Value('Giro'), category: Value('X')));
    await dropLogTriggers(db);
    await db.customStatement('DROP TABLE booking_receipts');
    await db.customStatement('PRAGMA user_version = 16');
    await db.close();
    db = AppDatabase.file(file);
    repo = await Repo.open(db);
    expect(await repo.receipts(id), isEmpty);
    await repo.setReceipts(id, [belegVerkleinern(testFoto(w: 300, h: 200))!]);
    expect(await repo.receipts(id), hasLength(1));
    expect(await db.customSelect('PRAGMA user_version').getSingle().then((r) => r.read<int>('user_version')), AppDatabase.currentSchema);
    await db.close();
  });

  // ============================================================================ Sparziele
  group('Sparziele', () {
    final today = DateTime(2026, 12, 17);

    test('Speichern und Lesen (JSON), fehlerhafte Einträge fallen weg', () {
      const z = Sparziel(id: 'x', name: 'Urlaub', betrag: 1500, ziel: '2027-06-01', start: '2026-12-01', konto: 'Giro', startbetrag: 200);
      final back = Sparziel.parse('x', 'Urlaub', z.toJson())!;
      expect(back.betrag, 1500);
      expect(back.ziel, '2027-06-01');
      expect(back.quelle, SparQuelle.ueberschuss);
      expect(back.konto, 'Giro');
      expect(back.startbetrag, 200);
      expect(Sparziel.parse('y', 'kaputt', '{"betrag": 5}'), isNull);
      expect(Sparziel.parse('y', 'kaputt', 'kein json'), isNull);
    });

    test('Überschuss seit Start plus Startbetrag; Transfers heben sich auf; geplante zählen nicht', () {
      final all = [
        buchung('2026-11-30', 999, kind: kindIncome), // vor dem Start
        buchung('2026-12-01', 2000, kind: kindIncome),
        buchung('2026-12-05', 300),
        buchung('2026-12-06', 500, kind: kindTransfer, toAccount: 'Tagesgeld'),
        buchung('2026-12-24', 100), // geplant
      ];
      const z = Sparziel(id: 'x', name: 'Urlaub', betrag: 3000, ziel: '2027-06-01', start: '2026-12-01', startbetrag: 100);
      final s = sparStand(z, all, const {}, today);
      expect(s.gespart, 100 + 2000 - 300);
      expect(s.rest, 3000 - 1800);
      expect(s.anteil, closeTo(0.6, 1e-9));
      expect(s.tageRest, 166);
      expect(s.proMonatNoetig, closeTo(1200 / (166 / 30.4375), 0.01));
      // 16 Tage seit Start (< 1 Monat): Tempo = Zuwachs je ganzer Monat
      expect(s.proMonatBisher, closeTo(1700, 0.01));
      expect(s.kurs, SparKurs.aufKurs);

      // Nur Konto Tagesgeld: der eingehende Transfer zählt
      const t = Sparziel(id: 'y', name: 'Rücklage', betrag: 1000, ziel: '2027-12-31', start: '2026-12-01', konto: 'Tagesgeld');
      expect(sparStand(t, all, const {}, today).gespart, 500);
    });

    test('Sparkonto: Kontostand mit Startsaldo; erreicht und vorbei', () {
      final all = [buchung('2026-12-06', 500, kind: kindTransfer, toAccount: 'Tagesgeld')];
      const z = Sparziel(id: 'x', name: 'Polster', betrag: 1500, ziel: '2027-12-31', start: '2026-01-01', quelle: SparQuelle.konto, konto: 'Tagesgeld');
      final s = sparStand(z, all, const {'Tagesgeld': 1000}, today);
      expect(s.gespart, 1500);
      expect(s.kurs, SparKurs.erreicht);
      expect(s.proMonatNoetig, isNull);
      const v = Sparziel(id: 'v', name: 'Alt', betrag: 5000, ziel: '2026-12-01', start: '2026-01-01', quelle: SparQuelle.konto, konto: 'Tagesgeld');
      final sv = sparStand(v, all, const {'Tagesgeld': 1000}, today);
      expect(sv.kurs, SparKurs.vorbei);
      expect(kursStufe(sv.kurs), 3);
      // Konto ohne Tempo: nach Zeitanteil (Jahr fast um, erst 30 %) = hinter dem Plan
      const w = Sparziel(id: 'w', name: 'Weit', betrag: 5000, ziel: '2026-12-31', start: '2026-01-01', quelle: SparQuelle.konto, konto: 'Tagesgeld');
      expect(sparStand(w, all, const {'Tagesgeld': 1000}, today).kurs, SparKurs.zurueck);
    });

    test('Ablage in der Datenbank (Eintrag „sparziel“), sortiert, löschen', () async {
      final db = AppDatabase.memory();
      final repo = await Repo.open(db);
      await repo.saveSparziel(const Sparziel(id: '', name: 'B', betrag: 10, ziel: '2027-05-01', start: '2026-12-01'));
      await repo.saveSparziel(const Sparziel(id: '', name: 'A', betrag: 10, ziel: '2027-01-01', start: '2026-12-01'));
      var l = await repo.watchSparziele().first;
      expect(l.map((z) => z.name), ['A', 'B']);
      final a = l.first;
      await repo.saveSparziel(Sparziel(id: a.id, name: 'A', betrag: 10, ziel: a.ziel, start: a.start, erledigt: true));
      l = await repo.watchSparziele().first;
      expect(l.map((z) => z.name), ['B', 'A'], reason: 'abgelegte zuletzt');
      await repo.deleteSparziel(a.id);
      expect((await repo.watchSparziele().first).map((z) => z.name), ['B']);
      await db.close();
    });
  });

  // ============================================================================ Rückblick
  group('Rückblick', () {
    test('Woche und Monat: Grenzen, Beschriftung, davor und danach (über die Zeitumstellung)', () {
      final w = RbZeitraum.woche(DateTime(2026, 12, 17));
      expect(w.vonIso, '2026-12-14');
      expect(w.bisIso, '2026-12-20');
      expect(w.label, 'KW 51 · 14.12.–20.12.2026');
      expect(w.vorher.vonIso, '2026-12-07');
      expect(w.danach.vonIso, '2026-12-21');
      final o = RbZeitraum.woche(DateTime(2026, 10, 26)); // Woche nach der Zeitumstellung
      expect(o.vorher.vonIso, '2026-10-19');
      expect(o.vorher.bisIso, '2026-10-25');
      final m = RbZeitraum.monat(DateTime(2026, 12, 17));
      expect(m.vonIso, '2026-12-01');
      expect(m.bisIso, '2026-12-31');
      expect(m.label, 'Dezember 2026');
      expect(m.vorher.label, 'November 2026');
      expect(RbZeitraum.monat(DateTime(2026, 1, 3)).vorher.label, 'Dezember 2025');
      expect(m.enthaelt(DateTime(2026, 12, 31)), isTrue);
      expect(m.enthaelt(DateTime(2027, 1, 1)), isFalse);
    });

    test('Zahlen einer Woche, nur bis heute', () {
      final today = DateTime(2026, 12, 17); // Donnerstag
      final r = rueckblick(
        RbZeitraum.woche(today),
        today,
        bookings: [
          buchung('2026-12-14', 2500, kind: kindIncome, cat: 'Gehalt'),
          buchung('2026-12-15', 80.5),
          buchung('2026-12-16', 120, cat: 'Reiten'),
          buchung('2026-12-19', 999), // geplant, zählt nicht
          buchung('2026-12-13', 777), // Vorwoche
        ],
        runs: [lauf('2026-12-14', 10, 3000), lauf('2026-12-16', 5, 1500), lauf('2026-12-15', 8, 2400, state: 'geplant')],
        sets: [satz('2026-12-15'), satz('2026-12-15'), satz('2026-12-17')],
        others: [anderer('2026-12-16', 1800)],
        rides: [ritt('2026-12-14', 'p1', 45), ritt('2026-12-16', 'p1', 60), ritt('2026-12-17', 'p2', 30), ritt('2026-12-18', 'p2', 30)],
        pferdeNamen: const {'p1': 'Fuchs', 'p2': 'Schimmel'},
      );
      expect(r.einnahmen, 2500);
      expect(r.ausgaben, 200.5);
      expect(r.ueberschuss, 2299.5);
      expect(r.buchungen, 3);
      expect(r.groessteAusgabeKat, 'Reiten');
      expect(r.laeufe, 2);
      expect(r.laufKm, 15);
      expect(r.laufSek, 4500);
      expect(r.krafttage, 2);
      expect(r.andere, 1);
      expect(r.sportEinheiten, 5);
      expect(r.sportSek, 6300);
      expect(r.ritte, 3);
      expect(r.reitMin, 135);
      expect(r.pferde, {'Fuchs': 2, 'Schimmel': 1});
      expect(r.arbeitDa, isFalse);
      expect(r.laeuft, isTrue);
      expect(rueckblickSatz(r, (x) => '${x.round()} €', aktuell: true),
          'Diese Woche bisher: 5 × Sport, 3 Ritte, Überschuss 2300 €.');
    });

    test('Arbeitsstunden nach Dienstplan: Ist, Soll, Arbeitstage', () {
      final c = WorkConfig(dienste: defaultDienste, zyklus: defaultZyklus);
      final z = RbZeitraum.woche(DateTime(2026, 1, 21));
      final heute = DateTime(2026, 2, 1);
      final r = rueckblick(z, heute, bookings: const [], runs: const [], sets: const [], others: const [], rides: const [], work: c);
      var ist = 0, soll = 0, tage = 0;
      for (var d = z.von; !d.isAfter(z.bis); d = DateTime(d.year, d.month, d.day + 1)) {
        final x = calcDay(c, d, null);
        ist += x.ist;
        soll += x.soll;
        if (x.isWorkDay) tage++;
      }
      expect(r.arbeitDa, isTrue);
      expect(r.istMin, ist);
      expect(r.sollMin, soll);
      expect(r.arbeitstage, tage);
      expect(r.istMin, greaterThan(0));
      expect(r.saldoMin, ist - soll);
    });

    test('Leerer Zeitraum', () {
      final r = rueckblick(RbZeitraum.monat(DateTime(2020, 2, 1)), DateTime(2026, 12, 17),
          bookings: const [], runs: const [], sets: const [], others: const [], rides: const []);
      expect(r.leer, isTrue);
      expect(rueckblickSatz(r, (x) => '$x'), 'In diesem Zeitraum ist noch nichts eingetragen.');
    });
  });

  test('Belege sind Base64 im Abgleich und nicht zu groß', () {
    final f = belegVerkleinern(testFoto(w: 2400, h: 3200))!;
    expect(base64Encode(f).length, lessThan(700 * 1024));
    expect(Uint8List.fromList(f).length, greaterThan(1000));
  });
}
