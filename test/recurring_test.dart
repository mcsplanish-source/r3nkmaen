import 'dart:convert';

import 'package:eigene_app/data/reiten_repo.dart';
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/finance_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/logic/recurring.dart';
import 'package:flutter_test/flutter_test.dart';

String iso(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('Termine: monatlich mit Monatsende, vierteljährlich, jährlich, Wochen, Ende', () {
    final m = recOccurrences(
        start: DateTime(2026, 1, 31), every: RecEvery.monthly, from: DateTime(2026, 1, 1), to: DateTime(2026, 4, 30));
    expect(m.map(iso), ['2026-01-31', '2026-02-28', '2026-03-31', '2026-04-30']);
    final q = recOccurrences(
        start: DateTime(2026, 2, 15), every: RecEvery.quarterly, from: DateTime(2026, 1, 1), to: DateTime(2026, 12, 31));
    expect(q.map(iso), ['2026-02-15', '2026-05-15', '2026-08-15', '2026-11-15']);
    final y = recOccurrences(
        start: DateTime(2024, 6, 1), every: RecEvery.yearly, from: DateTime(2026, 1, 1), to: DateTime(2027, 12, 31));
    expect(y.map(iso), ['2026-06-01', '2027-06-01']);
    final w = recOccurrences(
        start: DateTime(2026, 1, 1), every: RecEvery.weeks, weeks: 2, from: DateTime(2026, 1, 1), to: DateTime(2026, 2, 1));
    expect(w.map(iso), ['2026-01-01', '2026-01-15', '2026-01-29']);
    final e = recOccurrences(
        start: DateTime(2026, 1, 10), end: DateTime(2026, 2, 20), every: RecEvery.monthly, from: DateTime(2026, 1, 1), to: DateTime(2026, 12, 31));
    expect(e.map(iso), ['2026-01-10', '2026-02-10']);
  });

  Map<String, Object?> tplData(double amount, {String start = '2026-09-20'}) => {
        'kind': 'Ausgabe', 'amount': amount, 'account': 'Giro', 'category': 'Wohnen', 'note': '',
        'every': 'monthly', 'weeks': 1, 'start': start, 'end': null,
      };

  Future<List<Booking>> live(Repo repo) => repo.watchAllBookings().first;
  Future<List<Booking>> all(Repo repo) => repo.db.select(repo.db.bookings).get();
  final dec10 = DateTime(2026, 12, 10);

  test('Nur der laufende Monat; kein zweites Mal; Löschen und Vorlagenänderung ändern das nicht', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await repo.saveRecurring(name: 'Miete', data: tplData(800), now: dec10);
    var rows = await live(repo);
    expect(rows.length, 1); // nur Dezember, nicht Jan–Mär
    expect(rows.single.date, '2026-12-20');
    expect(rows.single.source, sourceRecurring);
    expect(rows.single.note, 'Miete');
    expect(await repo.generateRecurring(now: dec10), 0);
    // Gelöscht: kommt nicht wieder, auch nicht nach Änderung der Vorlage
    await repo.softDelete(repo.db.bookings, rows.single.id);
    expect(await repo.generateRecurring(now: dec10), 0);
    final tpl = (await repo.watchRecurring().first).single;
    await repo.saveRecurring(id: tpl.id, name: 'Miete', data: tplData(850), now: dec10);
    expect(await live(repo), isEmpty);
    // Im Januar kommt der Januar-Termin
    expect(await repo.generateRecurring(now: DateTime(2027, 1, 2)), 1);
    expect((await live(repo)).single.date, '2027-01-20');
    await db.close();
  });

  test('Verschobene Buchung: Folgetermine bleiben nach Regel, nichts doppelt, Änderung der Vorlage lässt sie stehen', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await repo.saveRecurring(name: 'Strom', data: tplData(90), now: dec10);
    final b = (await live(repo)).single;
    await repo.saveBooking(id: b.id, data: const BookingsCompanion(date: Value('2026-12-12'), amount: Value(93.5)));
    final moved = (await live(repo)).single;
    expect(FinanzenRepo.recRuleDate(moved), '2026-12-20');
    expect(FinanzenRepo.recEdited(moved), isTrue);
    expect(await repo.generateRecurring(now: dec10), 0);
    // Vorlage ändern: verschobene Buchung bleibt mit ihren Werten, kein zweiter Dezember-Termin
    final tpl = (await repo.watchRecurring().first).single;
    await repo.saveRecurring(id: tpl.id, name: 'Strom', data: tplData(95), now: dec10);
    var rows = await live(repo);
    expect(rows.length, 1);
    expect(rows.single.date, '2026-12-12');
    expect(rows.single.amount, 93.5);
    // Auch nach dem verschobenen Tag (heute = 15.12.): kein neuer Dezember-Termin
    expect(await repo.generateRecurring(now: DateTime(2026, 12, 15)), 0);
    // Januar: nur ein neuer Termin, auf dem Regeltag (20.), nicht am verschobenen Tag
    expect(await repo.generateRecurring(now: DateTime(2027, 1, 3)), 1);
    rows = await live(repo);
    expect(rows.map((x) => x.date).toList()..sort(), ['2026-12-12', '2027-01-20']);
    expect(rows.firstWhere((x) => x.date == '2027-01-20').amount, 95);
    await db.close();
  });

  test('Unveränderte künftige Buchung wird bei Vorlagenänderung ersetzt, vergangene nicht', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await repo.saveRecurring(name: 'Abo', data: tplData(10, start: '2026-12-05'), now: DateTime(2026, 12, 1));
    await repo.saveRecurring(name: 'Zeitung', data: tplData(20, start: '2026-12-25'), now: DateTime(2026, 12, 1));
    final tpls = await repo.watchRecurring().first;
    final abo = tpls.firstWhere((e) => e.title == 'Abo');
    final zeitung = tpls.firstWhere((e) => e.title == 'Zeitung');
    await repo.saveRecurring(id: abo.id, name: 'Abo', data: tplData(12, start: '2026-12-05'), now: dec10);
    await repo.saveRecurring(id: zeitung.id, name: 'Zeitung', data: tplData(25, start: '2026-12-25'), now: dec10);
    final rows = await live(repo);
    expect(rows.firstWhere((x) => x.note == 'Abo').amount, 10); // 5.12. liegt in der Vergangenheit
    expect(rows.firstWhere((x) => x.note == 'Zeitung').amount, 25); // 25.12. war noch offen -> neu
    expect(rows.length, 2);
    // Vorlage löschen: Unverändertes Künftiges geht, Bearbeitetes bleibt
    final z = rows.firstWhere((x) => x.note == 'Zeitung');
    await repo.saveBooking(id: z.id, data: const BookingsCompanion(date: Value('2026-12-22')));
    await repo.deleteRecurring(zeitung.id, now: dec10);
    expect((await live(repo)).length, 2);
    await repo.deleteRecurring(abo.id, now: dec10);
    expect((await live(repo)).map((x) => x.note).toSet(), {'Abo', 'Zeitung'});
    await db.close();
  });

  test('Umstieg von 2.12.0: Buchungen späterer Monate werden zurückgestellt, Bearbeitetes bleibt, nichts doppelt', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    // Vorlage ohne Erzeugung anlegen (Zustand wie bei 2.12.0: 3 Monate im Voraus)
    await repo.saveEntry(type: recurringType, title: 'Miete', data: jsonEncode({...tplData(800), 'ver': 1}));
    final tpl = (await repo.watchRecurring().first).single;
    Future<void> old(String date, {bool edited = false, String? movedTo}) async {
      final s = await repo.stamp();
      await db.into(db.bookings).insert(BookingsCompanion.insert(
          id: 'rec:${tpl.id}:1:$date', updatedAt: s, updatedBy: 'x', createdAt: s, year: int.parse(date.substring(0, 4)),
          amount: 800, date: Value(date), account: const Value('Giro'), category: const Value('Wohnen'),
          note: const Value('Miete'), source: const Value(sourceRecurring)));
      if (edited) {
        await repo.saveBooking(id: 'rec:${tpl.id}:1:$date', data: BookingsCompanion(amount: const Value(777), date: Value(movedTo ?? date)));
      }
    }
    await old('2026-12-20');
    await old('2027-01-20');
    await old('2027-02-20', edited: true, movedTo: '2027-02-18');
    await old('2027-03-20');
    expect((await live(repo)).length, 4);
    // Erster Start mit 2.13.0
    await repo.generateRecurring(now: dec10);
    var rows = await live(repo);
    expect(rows.map((x) => x.date).toList()..sort(), ['2026-12-20', '2027-02-18']);
    expect(rows.firstWhere((x) => x.date == '2027-02-18').amount, 777); // bearbeitet: bleibt
    // Zurückgestellte sind nicht gelöscht-von-Hand, sondern markiert
    final deferred = (await all(repo)).where((x) => x.deleted).toList();
    expect(deferred.map((x) => x.source).toSet(), {sourceRecurringLater});
    expect(deferred.length, 2);
    // Nochmal starten: nichts ändert sich
    expect(await repo.generateRecurring(now: dec10), 0);
    // Januar: der zurückgestellte Januar-Termin ist wieder da, genau einmal
    expect(await repo.generateRecurring(now: DateTime(2027, 1, 5)), 1);
    rows = await live(repo);
    expect(rows.where((x) => x.date == '2027-01-20').length, 1);
    expect(rows.length, 3);
    // Februar: bearbeitete Buchung (18.2.) bleibt, kein zweiter Februar-Termin
    expect(await repo.generateRecurring(now: DateTime(2027, 2, 1)), 0);
    expect((await live(repo)).where((x) => x.date!.startsWith('2027-02')).length, 1);
    // März: zurückgestellter Termin kommt wieder
    expect(await repo.generateRecurring(now: DateTime(2027, 3, 1)), 1);
    expect((await live(repo)).length, 4);
    await db.close();
  });
}
