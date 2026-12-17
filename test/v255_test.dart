// 2.55.0: „Daten exportieren“ enthält PKW, Arzt & Versicherung, alle Pferdedaten, Sparziele,
// Auswahllisten und alle übrigen Einträge. Alle Daten sind erfunden.
import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/haushalt_repo.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sparziel_repo.dart';
import 'package:eigene_app/export/data_export.dart';
import 'package:eigene_app/export/data_export_mehr.dart';
import 'package:eigene_app/export/xlsx_sheets.dart';
import 'package:eigene_app/logic/sparziel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late Repo repo;

  setUp(() async {
    db = AppDatabase.memory();
    repo = await Repo.open(db);
  });
  tearDown(() => db.close());

  Future<void> fuellen() async {
    final v = await repo.saveVehicle(
        data: const VehiclesCompanion(
            name: Value('Golf'), boughtOn: Value('2024-01-15'), priceNoInterest: Value(20000), kmAtPurchase: Value(10000), tuvDue: Value('2027-03-31'), notes: Value('grau')));
    Future<void> item(String kind, String date, double amount, {String? cat, double? liters, int? km, String? comment}) => repo.saveCarItem(
        data: CarItemsCompanion(
            vehicleId: Value(v), kind: Value(kind), date: Value(date), amount: Value(amount), category: Value(cat), liters: Value(liters), km: Value(km), comment: Value(comment)));
    await item('kraftstoff', '2025-05-02', 70.5, cat: 'Benzin', liters: 40, comment: 'Aral');
    await item('werkstatt', '2026-02-10', 300, cat: 'Reparatur');
    await item('km', '2025-05-31', 0, cat: 'Monatsstand', km: 15000);
    await item('km', '2026-02-28', 0, cat: 'Monatsstand', km: 20000);

    await repo.saveMedBill(
        data: const MedBillsCompanion(
            title: Value('Zahnarzt'), amount: Value(200), billDate: Value('2026-03-01'), paidOn: Value('2026-03-05'),
            aidApplied: Value('2026-03-06'), aidAmount: Value(100), aidReceived: Value('2026-04-01'),
            insApplied: Value('2026-03-06'), insAmount: Value(60), insReceived: Value('2026-04-02'), note: Value('Krone')));
    await repo.saveMedBill(data: const MedBillsCompanion(title: Value('Hausarzt'), amount: Value(50), billDate: Value('2025-11-20')));

    final h = await repo.saveHorse(data: const HorsesCompanion(name: Value('Flocke'), chip: Value('276-1'), farrier: Value('Herr Huf')));
    await repo.saveHealth(horseId: h, kind: 'Impfung', lastOn: '2026-01-01', intervalWeeks: 26, note: 'Tetanus');
    await repo.saveWeight(horseId: h, on: '2026-02-01', kg: 540);
    await repo.saveHorseDay(date: '2026-02-03', horseId: h, activity: 'Longieren', who: 'Anna');
    await repo.saveDayNote('2026-02-04', 'Schnee');
    final r = await repo.saveRide(
        data: RidesCompanion(date: const Value('2026-02-05'), horseId: Value(h), minutes: const Value(45), feeling: const Value('gut'), rateSeat: const Value(4)));
    await repo.saveDetail(rideId: r, data: const RideDetailsCompanion(exercise: Value('Schulterherein'), quality: Value(3), wentWell: Value('links')));

    await repo.saveSparziel(const Sparziel(id: '', name: 'Urlaub', betrag: 1000, ziel: '2027-06-30', start: '2026-01-01', startbetrag: 250));
    await repo.saveEntry(type: 'lektion', title: 'Volte', data: '{"sitz":"ruhig","takt":4}');
    await repo.saveEntry(type: 'budget', title: 'Essen', data: '{"betrag":300}');
  }

  Map<String, SheetData> byName(List<SheetData> l) => {for (final s in l) s.name: s};

  test('PKW, Arzt & Versicherung und Pferdedaten stehen vollständig im Export', () async {
    await fuellen();
    final s = byName(await buildDataSheets(repo));

    final fz = s['Fahrzeuge']!;
    expect(fz.rows, hasLength(1));
    final f = fz.rows.single;
    expect(f[fz.header.indexOf('Fahrzeug')], 'Golf');
    expect(f[fz.header.indexOf('TÜV / HU fällig bis')], DateTime(2027, 3, 31));
    expect(f[fz.header.indexOf('Notizen')], 'grau');
    expect(f[fz.header.indexOf('Gesamtausgaben')], 370.5);
    expect(f[fz.header.indexOf('Kilometerstand')], 20000);
    expect(f[fz.header.indexOf('km gefahren')], 10000);

    final k = s['PKW-Kosten']!;
    expect(k.rows, hasLength(2));
    expect(k.rows.first, [DateTime(2025, 5, 2), 'Golf', 'Kraftstoff', 'Benzin', 70.5, 40.0, 'Aral']);
    expect(k.rows.last[2], 'Werkstatt');
    expect(s['PKW-Kilometer']!.rows.map((r) => r[3]), [15000, 20000]);
    final j = s['PKW je Jahr']!;
    expect(j.rows.map((r) => r[1]), [2025, 2026]);
    expect(j.rows.last[j.header.indexOf('Summe')], 300.0);

    final a = s['Arztrechnungen']!;
    expect(a.rows.map((r) => r[1]), ['Hausarzt', 'Zahnarzt']);
    final z = a.rows.last;
    expect(z[a.header.indexOf('Erstattung gesamt')], 160.0);
    expect(z[a.header.indexOf('Eigenanteil')], 40.0);
    expect(z[a.header.indexOf('Versicherung erhalten am')], DateTime(2026, 4, 2));
    expect(z[a.header.indexOf('Notiz')], 'Krone');
    expect(z[a.header.indexOf('Frist bis')], DateTime(2028, 3, 1));
    expect(s['Arzt je Jahr']!.rows.map((r) => r[0]), [2025, 2026]);

    final p = s['Pferde']!;
    expect(p.rows.single[p.header.indexOf('Chip-Nummer')], '276-1');
    expect(p.rows.single[p.header.indexOf('Hufschmied')], 'Herr Huf');
    final re = s['Reiteinheiten']!;
    expect(re.rows.single[re.header.indexOf('Gefühl')], 'gut');
    expect(re.rows.single[re.header.indexOf('Sitz (1–5)')], 4);
    final u = s['Reit-Übungen']!;
    expect(u.rows.single[1], 'Flocke');
    expect(u.rows.single[u.header.indexOf('Übung')], 'Schulterherein');
    expect(u.rows.single[u.header.indexOf('Lief gut')], 'links');
    expect(s['Pferde-Gesundheit']!.rows.single, ['Flocke', 'Impfung', DateTime(2026), 26, DateTime(2026, 7, 2), 'Tetanus']);
    expect(s['Pferdegewicht']!.rows.single, [DateTime(2026, 2, 1), 'Flocke', 540.0]);
    expect(s['Pferdekalender']!.rows, [
      [DateTime(2026, 2, 3), 'Flocke', 'Longieren', 'Anna', null],
      [DateTime(2026, 2, 4), null, 'Tagesnotiz', null, 'Schnee'],
    ]);

    final sz = s['Sparziele']!;
    expect(sz.rows.single[0], 'Urlaub');
    expect(sz.rows.single[sz.header.indexOf('Gespart heute')], 250.0);

    final w = s['Weitere Einträge']!;
    final volte = w.rows.firstWhere((r) => r[1] == 'Volte');
    expect(volte[0], 'Reiten · Wissen: Lektionen & Übungen');
    expect(volte[3], 'Sitz: ruhig\nTakt: 4');
    expect(w.rows.firstWhere((r) => r[1] == 'Essen')[0], 'Finanzen · Budget');
    expect(w.rows.any((r) => r[1] == 'Urlaub'), isFalse, reason: 'Sparziele haben ein eigenes Blatt');

    // Alle Blattnamen passen in Excel (höchstens 31 Zeichen, eindeutig) und die Datei entsteht.
    expect(s.keys.every((n) => n.length <= 31), isTrue);
    expect(buildWorkbook(s.values.toList()), isNotEmpty);
  });

  test('Jahresauswahl gilt auch für PKW, Arzt und Pferdedaten', () async {
    await fuellen();
    final s = byName(await buildDataSheets(repo, year: 2025));
    expect(s['PKW-Kosten']!.rows.single[2], 'Kraftstoff');
    expect(s['PKW-Kilometer']!.rows, hasLength(1));
    expect(s['PKW je Jahr']!.rows.single[1], 2025);
    expect(s['Arztrechnungen']!.rows.single[1], 'Hausarzt');
    expect(s['Arzt je Jahr']!.rows.single[0], 2025);
    expect(s['Reit-Übungen']!.rows, isEmpty);
    expect(s['Pferdegewicht']!.rows, isEmpty);
    expect(s['Pferdekalender']!.rows, isEmpty);
    // Stammdaten gelten für alle Jahre.
    expect(s['Fahrzeuge']!.rows, hasLength(1));
    expect(s['Pferde-Gesundheit']!.rows, hasLength(1));
  });

  test('Inhalt eines Eintrags ist lesbar', () {
    Entry e(String type, String data) => Entry(id: 'x', type: type, title: 't', data: data, flag: false, updatedAt: 0, updatedBy: '', createdAt: 0, deleted: false);
    expect(entryInhalt(e('budget', '{"betrag":300.0,"konto":"Giro","aus":null}')), 'betrag: 300\nkonto: Giro');
    expect(entryInhalt(e('x', 'kein json')), 'kein json');
  });
}
