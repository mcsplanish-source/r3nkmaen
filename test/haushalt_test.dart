import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/haushalt_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/import/haushalt_import.dart';
import 'package:eigene_app/logic/car.dart';
import 'package:eigene_app/logic/medical.dart';
import 'package:eigene_app/logic/recurrence.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/xlsx_fixture.dart';

MedBill bill(double amt, String billDate,
        {String? paid, String? aidA, double? aid, String? aidR, String? insA, double? ins, String? insR, bool closed = false}) =>
    MedBill(
      id: 'x', updatedAt: 0, updatedBy: '', deleted: false, createdAt: 0, title: 't', amount: amt,
      billDate: billDate, paidOn: paid, aidApplied: aidA, aidAmount: aid, aidReceived: aidR,
      insApplied: insA, insAmount: ins, insReceived: insR, closed: closed,
    );

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final today = DateTime(2026, 12, 4);

  test('Turnus: nächste Frist', () {
    expect(nextDue(DateTime(2026, 12, 28), 'monatlich', day: 28, after: today), DateTime(2027, 1, 28));
    expect(nextDue(DateTime(2026, 10, 28), 'monatlich', day: 28, after: today), DateTime(2026, 12, 28));
    expect(nextDue(DateTime(2026, 12, 5), 'monatlich', day: 5, after: today), DateTime(2027, 1, 5));
    expect(nextDue(DateTime(2026, 1, 31), 'monatlich', day: 31, after: DateTime(2026, 1, 31)), DateTime(2026, 2, 28));
    expect(nextDue(DateTime(2026, 11, 15), 'vierteljährlich', day: 15, after: today), DateTime(2027, 2, 15));
    expect(nextDue(DateTime(2026, 6, 1), 'jährlich', after: today), DateTime(2027, 6, 1));
  });

  test('Arzt: Status wie im Excel-Blatt', () {
    String st(MedBill b) => MedFigures(b, today).status;
    expect(st(bill(100, '2026-10-01', closed: true)), 'Abgeschlossen');
    expect(st(bill(100, '2026-10-01')), 'Rechnung offen');
    expect(st(bill(100, '2026-10-01', paid: '2026-10-05')), 'Noch nicht beantragt');
    expect(st(bill(100, '2026-10-01', paid: '2026-10-05', aidA: '2026-10-06', aid: 50)), 'Erstattung ausstehend');
    expect(st(bill(100, '2026-10-01', paid: '2026-10-05', aidA: '2026-10-06', aid: 50, aidR: '2026-10-20', insA: '2026-10-06', ins: 50)), 'Teilweise erstattet');
    expect(st(bill(100, '2026-10-01', paid: '2026-10-05', aidA: '2026-10-06', aid: 50, aidR: '2026-10-20', insA: '2026-10-06', ins: 50, insR: '2026-10-25')), 'Abgeschlossen');
    expect(st(bill(100, '2024-12-01', paid: '2024-12-05')), 'Frist abgelaufen');
    expect(st(bill(100, '2025-01-10', paid: '2025-01-12')), 'Frist beachten'); // Frist 10.01.2027, 37 Tage
    final f = MedFigures(bill(100, '2024-12-01'), today);
    expect(f.deadline, DateTime(2026, 12, 1));
  });

  test('PKW: Monate, Zinsen, TÜV', () {
    expect(monthsBetween(DateTime(2023, 5, 20), DateTime(2026, 12, 3)), 42);
    expect(monthsBetween(DateTime(2023, 5, 20), DateTime(2026, 12, 20)), 43);
    final v = Vehicle(
      id: 'v', updatedAt: 0, updatedBy: '', deleted: false, createdAt: 0, name: 'T', boughtOn: '2023-05-20',
      priceNoInterest: 10000, priceWithInterest: 11000, kmAtPurchase: 50000, tuvDue: '2026-12-20',
    );
    final f = CarFigures(v, const [], today);
    expect(f.tuvStatus(today)!.level, 1);
    expect(f.tuvStatus(DateTime(2027, 1, 1))!.level, 3);
    expect(f.tuvStatus(DateTime(2026, 1, 1))!.level, 0);
  });

  test('Repo: Aufgabe mit Turnus rückt beim Abhaken weiter, Fahrzeug anlegen', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    final t = DateTime.now();
    final due = DateTime(t.year, t.month, t.day);
    await repo.saveTask(
        title: 'Kontoauszug', area: 'Finanzen', priority: 'mittel', status: 'offen',
        dueOn: Repo.isoOfDate(due), repeat: 'monatlich', dueDay: due.day);
    var task = (await repo.watchTasks().first).single;
    await repo.setTaskDone(task, true);
    task = (await repo.watchTasks().first).single;
    expect(task.status, 'offen');
    expect(task.doneOn, isNotNull);
    expect(DateTime.parse(task.dueOn!).isAfter(due), isTrue);
    await db.close();
  });

  test('Übernahme „Haushalt“-Mappe (erfundene Daten): PKW, Arzt, Aufgaben', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    final bytes = haushaltFixture();
    final r = await HaushaltImporter.run(repo, bytes, today: today);
    expect(r.vehicles, 1);
    expect(r.bills, 3);
    expect(r.tasks, 4);
    expect(r.carItems, 2 + 1 + 1 + 1 + 2 + 4);
    expect(r.problems, hasLength(2)); // ungültiges Datum, unbekannter Turnus
    expect(r.problems.any((p) => p.contains('31.02.2025')), isTrue);
    // Zweiter Lauf legt nichts doppelt an
    final again = await HaushaltImporter.run(repo, bytes, today: today);
    expect(again.carItems + again.bills + again.tasks + again.vehicles, 0);

    final v = (await repo.watchVehicles().first).single;
    expect(v.name, 'Testauto');
    final items = await repo.watchCarItems(v.id).first;
    expect(items.where((i) => i.date == null).single.comment, contains('Datum im Excel: 31.02.2025'));
    final f = CarFigures(v, items, today);
    const total = 200 + 200 + 350 + 15 + 400 + 70 + 60.0;
    expect(f.total, closeTo(total, 0.001));
    expect(f.months, 34);
    expect(f.perMonth, closeTo(total / 34, 0.001));
    expect(f.kmNow, 62000);
    expect(f.kmDriven, 12000);
    expect(f.perKm, closeTo(total / 12000, 0.00001));
    expect(f.interestSaved, closeTo(11000 - 400, 0.001));
    expect(f.valueLoss, closeTo(3000, 0.001));
    expect(f.perMonthAfterSale, closeTo((total - 7000) / 34, 0.001));
    expect(f.perKmAfterSale, closeTo((total - 7000) / 12000, 0.00001));
    expect(f.avgConsumption, closeTo(40 / 3000 * 100, 0.0001));
    expect(f.tuvStatus(today)!.level, 1);
    final y = {for (final e in f.yearList) e.year: e};
    expect(y[2024]!.sum, closeTo(550, 0.001));
    expect(y[2024]!.byKind['werkstatt'], closeTo(350, 0.001));
    expect(y[2025]!.sum, closeTo(685, 0.001));
    expect(y[2024]!.km, 5000); // Monatsstand gegen Kilometer beim Kauf
    expect(y[2025]!.km, 3000); // „Ereignis“ zählt nicht
    expect(y[2026]!.km, 4000);

    final med = MedSummary(await repo.watchMedBills().first, today);
    expect(med.count, 3);
    expect(med.bills, closeTo(550, 0.001));
    expect(med.aid, closeTo(100, 0.001));
    expect(med.ins, closeTo(80, 0.001));
    expect(med.refund, closeTo(180, 0.001));
    expect(med.own, closeTo(370, 0.001));
    expect(med.quote, closeTo(180 / 550, 0.0001));
    expect(med.attention, 1); // Frist endet in 11 Tagen
    expect(med.open, 2);
    expect(med.years[2026]!.count, 2);
    expect(med.years[2026]!.bills, closeTo(500, 0.001));
    expect({for (final x in med.figures) x.b.title: x.status}, {
      'Zahnarzt Kontrolle': 'Abgeschlossen',
      'Physiotherapie': 'Noch nicht beantragt',
      'Labor': 'Frist beachten',
    });

    final tasks = await repo.watchTasks().first;
    expect(tasks.where((t) => t.repeat == 'monatlich').length, 2);
    expect(tasks.where((t) => t.doneOn != null).length, 2);
    // Erledigte rücken auf den nächsten Termin, offene bleiben bei ihrer Frist
    expect(tasks.firstWhere((t) => t.title == 'Kontoauszug Girokonto').dueOn, '2027-01-05');
    expect(tasks.firstWhere((t) => t.title == 'Kontoauszug Tagesgeld').dueOn, '2026-12-05');
    final heizung = tasks.firstWhere((t) => t.title == 'Heizung warten');
    expect(heizung.dueOn, '2027-10-01');
    expect(heizung.area, 'Allgemein');
    expect(heizung.startMonth, 10);
    expect(tasks.firstWhere((t) => t.title == 'Rauchmelder prüfen').repeat, isNull);
    await db.close();
  });

  // Optional: eigene Mappe prüfen (HAUSHALT_XLSX=/pfad/mappe.xlsx). Nur allgemeine Eigenschaften.
  final path = Platform.environment['HAUSHALT_XLSX'];
  test('Eigene „Haushalt“-Mappe (optional): Übernahme wiederholbar', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    final bytes = File(path!).readAsBytesSync();
    final r = await HaushaltImporter.run(repo, bytes, today: today);
    expect(r.vehicles + r.carItems + r.bills + r.tasks, greaterThan(0));
    final again = await HaushaltImporter.run(repo, bytes, today: today);
    expect(again.carItems + again.bills + again.tasks + again.vehicles, 0);
    expect((await repo.watchMedBills().first).length, r.bills);
    await db.close();
  }, skip: path == null ? 'HAUSHALT_XLSX nicht gesetzt' : false);
}

/// „Haushalt“-Mappe mit erfundenen Werten (Stichtag 04.12.2026).
Uint8List haushaltFixture() {
  final x = XlsxFixture();
  const p = 'PKW';
  // Fahrzeug 1 in Spalte E
  x.set(p, 7, 5, 'Testauto');
  x.set(p, 9, 5, '2020');
  x.set(p, 10, 5, DateTime(2024, 1, 15));
  x.set(p, 11, 5, 10000);
  x.set(p, 12, 5, 11000);
  x.set(p, 13, 5, 50000);
  x.set(p, 20, 5, 62000);
  x.set(p, 26, 5, DateTime(2027, 1, 15));
  x.set(p, 30, 5, 7000);
  x.set(p, 35, 5, 'erfundenes Fahrzeug');
  // Abschnitte: B Fahrzeug, C Datum, D Kategorie, E Kommentar, F Betrag/km, G Liter
  x.row(p, 60, ['PKW 1', DateTime(2024, 2, 1), 'Rate', null, 200], fromCol: 2);
  x.row(p, 61, ['PKW 1', DateTime(2025, 2, 1), 'Rate', null, 200], fromCol: 2);
  x.row(p, 62, ['PKW 2', DateTime(2025, 2, 1), 'Rate', null, 999], fromCol: 2); // kein Fahrzeug 2
  x.row(p, 184, ['PKW 1', DateTime(2024, 6, 1), 'Inspektion', 'Ölwechsel', 350], fromCol: 2);
  x.row(p, 338, ['PKW 1', DateTime(2025, 3, 1), 'Wäsche', null, 15], fromCol: 2);
  x.row(p, 442, ['PKW 1', DateTime(2025, 1, 10), 'Haftpflicht', null, 400], fromCol: 2);
  x.row(p, 546, ['PKW 1', DateTime(2025, 3, 10), 'Super', null, 70, 40], fromCol: 2);
  x.row(p, 547, ['PKW 1', '31.02.2025', 'Super', null, 60, 35], fromCol: 2);
  x.row(p, 750, ['PKW 1', DateTime(2024, 12, 31), 'Monatsstand', null, 55000], fromCol: 2);
  x.row(p, 751, ['PKW 1', DateTime(2025, 3, 31), 'Monatsstand', null, 58000], fromCol: 2);
  x.row(p, 752, ['PKW 1', DateTime(2025, 4, 15), 'Ereignis', 'Reifenwechsel', 58500], fromCol: 2);
  x.row(p, 753, ['PKW 1', DateTime(2026, 11, 30), 'Monatsstand', null, 62000], fromCol: 2);

  const a = 'Arzt & Vers.';
  // C Titel, E Betrag, F Rechnung, G bezahlt, H–J Beihilfe, K–M Versicherung, Q abgeschlossen
  x.row(a, 29, ['Zahnarzt Kontrolle', null, 200, DateTime(2026, 2, 1), DateTime(2026, 2, 5), DateTime(2026, 2, 6), 100,
      DateTime(2026, 2, 20), DateTime(2026, 2, 6), 80, DateTime(2026, 2, 25), null, null, null, 'Ja'], fromCol: 3);
  x.row(a, 30, ['Physiotherapie', null, 300, DateTime(2026, 5, 10), DateTime(2026, 5, 12)], fromCol: 3);
  x.row(a, 31, ['Labor', null, 50, DateTime(2024, 12, 15), DateTime(2024, 12, 20)], fromCol: 3);
  x.row(a, 32, ['ohne Betrag'], fromCol: 3);

  const t = 'Aufgaben';
  // C Titel, D Bereich, E Turnus, F Startmonat, G Tag, H Status, I Frist
  x.row(t, 12, ['Kontoauszug Girokonto', 'Finanzen', 'monatlich', 'Januar', 5, 'Erledigt', DateTime(2026, 12, 5)], fromCol: 3);
  x.row(t, 13, ['Kontoauszug Tagesgeld', 'Finanzen', 'monatlich', null, 5, null, DateTime(2026, 12, 5)], fromCol: 3);
  x.row(t, 14, ['Rauchmelder prüfen', 'Haushalt', 'alle 7 Jahre'], fromCol: 3);
  x.row(t, 15, ['Heizung warten', null, 'jährlich', 'Oktober', 1, 'Erledigt', DateTime(2026, 10, 1)], fromCol: 3);
  return x.bytes();
}
