import 'dart:convert';

import '../data/db.dart';
import '../data/entry_specs.dart';
import '../data/finance_repo.dart';
import '../data/vorlagen_repo.dart';
import '../data/work_repo.dart';
import '../features/notizen/notizen_page.dart';
import '../logic/car.dart';
import '../logic/dates.dart';
import '../logic/medical.dart';
import '../logic/sparziel.dart';
import '../logic/urlaubsplan.dart';
import 'xlsx_sheets.dart';

// Weitere Blätter für „Daten exportieren“ (ab 2.55.0): Haushalt (PKW, Arzt & Versicherung),
// alle Pferdedaten, Sparziele, Auswahllisten und alle übrigen Einträge. Jede Funktion bekommt
// die Zeilen schon gelesen, damit sie sich ohne Datenbank prüfen lässt.

DateTime? _d(String? iso) {
  if (iso == null || iso.length < 10) return null;
  final d = DateTime.tryParse(iso.substring(0, 10));
  return d == null ? null : DateTime(d.year, d.month, d.day);
}

bool _inYear(String? date, int? year) => year == null || (date != null && date.startsWith('$year'));
String? _ja(bool b) => b ? 'ja' : null;
double _r2(double v) => (v * 100).roundToDouble() / 100;
double? _r2n(double? v) => v == null ? null : _r2(v);

/// Excel nimmt höchstens 32 767 Zeichen je Zelle.
String? _cell(String? s) => s == null || s.length <= 32000 ? s : '${s.substring(0, 32000)} … (gekürzt)';

// ===================================================================== PKW

const _carKindLabel = {...carKinds, 'km': 'Kilometer'};

/// Blatt „Fahrzeuge“: alle Felder eines Fahrzeugs und die Kennzahlen wie in Haushalt → PKW.
SheetData fahrzeugeSheet(List<Vehicle> vehicles, List<CarItem> items, DateTime today) {
  return SheetData('Fahrzeuge', [
    'Fahrzeug', 'Erstzulassung', 'Kaufdatum', 'Kaufpreis ohne Zinsen', 'Kaufpreis mit Zinsen', 'km bei Kauf',
    'km aktuell (eingetragen)', 'TÜV / HU fällig bis', 'Verkaufsdatum', 'Verkaufspreis', 'km bei Verkauf', 'Notizen',
    'Gesamtausgaben', 'Monate in Besitz', 'Kosten pro Monat', 'Kilometerstand', 'km gefahren', 'Kosten pro km',
    'Ø Verbrauch l/100 km', 'Raten gezahlt', 'Zinsen gespart', 'Wertverlust', 'Kosten pro Monat nach Verkauf', 'Kosten pro km nach Verkauf',
  ], [
    for (final v in vehicles)
      () {
        final f = CarFigures(v, [for (final i in items) if (i.vehicleId == v.id) i], today);
        return <Object?>[
          v.name, v.firstReg, _d(v.boughtOn), v.priceNoInterest, v.priceWithInterest, v.kmAtPurchase,
          v.kmNow, _d(v.tuvDue), _d(v.sellDate), v.sellPrice, v.sellKm, v.notes,
          _r2(f.total), f.months, _r2n(f.perMonth), f.kmNow, f.kmDriven, _r2n(f.perKm),
          f.avgConsumption == null ? null : (f.avgConsumption! * 10).roundToDouble() / 10,
          _r2(f.interestPaid), _r2n(f.interestSaved), _r2n(f.valueLoss), _r2n(f.perMonthAfterSale), _r2n(f.perKmAfterSale),
        ];
      }()
  ]);
}

List<CarItem> _sorted(Iterable<CarItem> it) => it.toList()..sort((a, b) => (a.date ?? '').compareTo(b.date ?? ''));

/// Blatt „PKW-Kosten“: jede Kostenzeile (Raten, Werkstatt, Sonstige, Versicherung / Steuer, Kraftstoff).
SheetData pkwKostenSheet(List<CarItem> items, Map<String, String> vehicleName, {int? year}) {
  return SheetData('PKW-Kosten', ['Datum', 'Fahrzeug', 'Art', 'Kategorie / Kraftstoffart', 'Betrag', 'Liter', 'Kommentar'], [
    for (final i in _sorted(items.where((i) => i.kind != 'km' && _inYear(i.date, year))))
      [_d(i.date), vehicleName[i.vehicleId], _carKindLabel[i.kind] ?? i.kind, i.category, i.amount, i.liters, i.comment]
  ]);
}

/// Blatt „PKW-Kilometer“: alle eingetragenen Kilometerstände.
SheetData pkwKilometerSheet(List<CarItem> items, Map<String, String> vehicleName, {int? year}) {
  return SheetData('PKW-Kilometer', ['Datum', 'Fahrzeug', 'Art', 'Kilometerstand', 'Bemerkung'], [
    for (final i in _sorted(items.where((i) => i.kind == 'km' && _inYear(i.date, year))))
      [_d(i.date), vehicleName[i.vehicleId], i.category, i.km, i.comment]
  ]);
}

/// Blatt „PKW je Jahr“: Kosten je Art, Summe, gefahrene km und € / km je Fahrzeug und Jahr.
SheetData pkwJahreSheet(List<Vehicle> vehicles, List<CarItem> items, DateTime today, {int? year}) {
  return SheetData('PKW je Jahr', ['Fahrzeug', 'Jahr', ...carKinds.values, 'Summe', 'km', '€ / km'], [
    for (final v in vehicles)
      for (final y in CarFigures(v, [for (final i in items) if (i.vehicleId == v.id) i], today).yearList)
        if (year == null || y.year == year)
          [v.name, y.year, for (final k in carKinds.keys) _r2(y.byKind[k] ?? 0), _r2(y.sum), y.km, _r2n(y.perKm)]
  ]);
}

// ===================================================================== Arzt & Versicherung

/// Blatt „Arztrechnungen“: alle Felder, dazu Erstattung, Eigenanteil, Status und Frist wie in der App.
SheetData arztSheet(List<MedBill> bills, DateTime today, {int fristMonths = frist, int warn = warnDays, int? year}) {
  final list = bills.where((b) => _inYear(b.billDate, year)).toList()
    ..sort((a, b) => (a.billDate ?? '').compareTo(b.billDate ?? ''));
  return SheetData('Arztrechnungen', [
    'Rechnungsdatum', 'Rechnung', 'Betrag', 'Überwiesen am', 'Beihilfe beantragt am', 'Beihilfe Betrag', 'Beihilfe erhalten am',
    'Versicherung beantragt am', 'Versicherung Betrag', 'Versicherung erhalten am', 'Erstattung gesamt', 'Eigenanteil',
    'Status', 'Frist bis', 'Abgeschlossen', 'Notiz',
  ], [
    for (final b in list)
      () {
        final f = MedFigures(b, today, fristMonths: fristMonths, warn: warn);
        return <Object?>[
          _d(b.billDate), b.title, b.amount, _d(b.paidOn), _d(b.aidApplied), b.aidAmount, _d(b.aidReceived),
          _d(b.insApplied), b.insAmount, _d(b.insReceived), _r2(f.refund), _r2(f.own),
          f.status, f.deadline, _ja(b.closed), b.note,
        ];
      }()
  ]);
}

/// Blatt „Arzt je Jahr“: die Jahresübersicht aus Haushalt → Arzt & Versicherung.
SheetData arztJahreSheet(List<MedBill> bills, DateTime today, {int? year}) {
  return SheetData('Arzt je Jahr', ['Jahr', 'Rechnungen', 'Summe', 'Beihilfe', 'Versicherung', 'Erstattung', 'Eigenanteil', 'Quote in %'], [
    for (final y in MedSummary(bills, today).yearList)
      if (year == null || y.year == year)
        [y.year, y.count, _r2(y.bills), _r2(y.aid), _r2(y.ins), _r2(y.refund), _r2(y.own), y.quote == null ? null : (y.quote! * 1000).roundToDouble() / 10]
  ]);
}

// ===================================================================== Pferde

SheetData pferdeSheet(List<Horse> horses) {
  return SheetData('Pferde', [
    'Name', 'Zuchtname', 'Status', 'Favorit', 'Erstmals geritten', 'Ort', 'Rasse', 'Geschlecht', 'Geburtsjahr', 'Besitzer',
    'Ausbildungsstand', 'Eigenarten', 'Vater', 'Mutter', 'Chip-Nummer', 'Pass-Nummer', 'Stall', 'Tierarzt', 'Hufschmied',
    'Versicherung', 'Notfallkontakt', 'Ziele',
  ], [
    for (final h in horses)
      [
        h.name, h.breedingName, h.status, _ja(h.favorite), _d(h.since), h.place, h.breed, h.sex, h.birthYear, h.owner,
        h.level, h.quirks, h.father, h.mother, h.chip, h.passport, h.stable, h.vet, h.farrier,
        h.insurance, h.emergency, h.goals,
      ]
  ]);
}

SheetData reiteinheitenSheet(List<Ride> rides, Map<String, String> horseName, {int? year}) {
  return SheetData('Reiteinheiten', [
    'Datum', 'Pferd', 'Reiter', 'Art', 'Rahmen', 'Stunde Nr.', 'Trainer', 'Ort', 'Minuten', 'Kosten', 'Intensität', 'Schwerpunkt',
    'Sitz (1–5)', 'Losgelassenheit (1–5)', 'Durchlässigkeit (1–5)', 'Zufriedenheit (1–5)', 'Wetter', 'Gefühl',
    'Nächster Schwerpunkt', 'Turnierort', 'Prüfung', 'Klasse', 'Platzierung', 'Platz', 'Starter', 'Note',
    'Puls Ø', 'Puls max', 'Bemerkung',
  ], [
    for (final r in rides.where((r) => _inYear(r.date, year)))
      [
        _d(r.date), horseName[r.horseId], r.rider, r.kind, r.frame, r.lessonNo, r.trainer, r.place, r.minutes, r.cost, r.intensity, r.focus,
        r.rateSeat, r.rateLoose, r.rateThrough, r.rateSatisfied, r.weather, r.feeling,
        r.nextFocus, r.tournamentPlace, r.exam, r.tournamentClass, r.placing, r.placeNo, r.fieldSize, r.grade,
        r.pulseAvg, r.pulseMax, r.remark,
      ]
  ]);
}

/// Blatt „Reit-Übungen“: die Trainingsdetails jeder Reiteinheit.
SheetData reitUebungenSheet(List<RideDetail> details, List<Ride> rides, Map<String, String> horseName, {int? year}) {
  final ride = {for (final r in rides) r.id: r};
  final list = [for (final d in details) if (ride[d.rideId] != null && _inYear(ride[d.rideId]!.date, year)) d]
    ..sort((a, b) {
      final c = ride[a.rideId]!.date.compareTo(ride[b.rideId]!.date);
      return c != 0 ? c : a.orderNo.compareTo(b.orderNo);
    });
  return SheetData('Reit-Übungen', [
    'Datum', 'Pferd', 'Nr.', 'Abschnitt', 'Bereich', 'Übung', 'Minuten', 'Wiederholungen', 'Qualität (1–5)', 'Schwierigkeit (1–5)',
    'Reaktion', 'Lief gut', 'War schwer', 'Hinweis fürs nächste Mal',
  ], [
    for (final d in list)
      [
        _d(ride[d.rideId]!.date), horseName[ride[d.rideId]!.horseId], d.orderNo, d.section, d.area, d.exercise, d.minutes, d.reps,
        d.quality, d.difficulty, d.reaction, d.wentWell, d.wasHard, d.nextHint,
      ]
  ]);
}

/// Blatt „Pferde-Gesundheit“: Impfung, Wurmkur, Hufschmied … mit nächstem Termin.
SheetData pferdeGesundheitSheet(List<HorseHealthData> health, Map<String, String> horseName) {
  final list = health.toList()..sort((a, b) => '${horseName[a.horseId]}${a.kind}'.compareTo('${horseName[b.horseId]}${b.kind}'));
  return SheetData('Pferde-Gesundheit', ['Pferd', 'Art', 'Zuletzt am', 'Intervall (Wochen)', 'Nächster Termin', 'Notiz'], [
    for (final h in list)
      [
        horseName[h.horseId], h.kind, _d(h.lastOn), h.intervalWeeks,
        _d(h.lastOn) == null || (h.intervalWeeks ?? 0) <= 0 ? null : addDays(_d(h.lastOn)!, h.intervalWeeks! * 7),
        h.note,
      ]
  ]);
}

SheetData pferdegewichtSheet(List<HorseWeight> weights, Map<String, String> horseName, {int? year}) {
  final list = weights.where((w) => _inYear(w.on, year)).toList()..sort((a, b) => a.on.compareTo(b.on));
  return SheetData('Pferdegewicht', ['Datum', 'Pferd', 'kg'], [
    for (final w in list) [_d(w.on), horseName[w.horseId], w.kg]
  ]);
}

/// Blatt „Pferdekalender“: wer sich wann um welches Pferd gekümmert hat, dazu die Tagesnotizen.
SheetData pferdekalenderSheet(List<HorseDay> days, List<CalendarDay> notes, Map<String, String> horseName, {int? year}) {
  final rows = <List<Object?>>[
    for (final d in days.where((d) => _inYear(d.date, year))) [_d(d.date), horseName[d.horseId], d.activity, d.who, d.note],
    for (final n in notes.where((n) => _inYear(n.date, year) && (n.note ?? '').isNotEmpty)) [_d(n.date), null, 'Tagesnotiz', null, n.note],
  ]..sort((a, b) => (a[0] as DateTime? ?? DateTime(0)).compareTo(b[0] as DateTime? ?? DateTime(0)));
  return SheetData('Pferdekalender', ['Datum', 'Pferd', 'Tätigkeit', 'Wer', 'Notiz'], rows);
}

// ===================================================================== Finanzen

SheetData sparzieleSheet(List<Sparziel> ziele, Iterable<Booking> bookings, Map<String, double> start, DateTime today) {
  return SheetData('Sparziele', [
    'Name', 'Zielbetrag', 'Ziel bis', 'Gezählt ab', 'Gemessen an', 'Konto', 'Startbetrag', 'Erledigt', 'Gespart heute', 'Fehlt noch', 'Pro Monat nötig',
  ], [
    for (final z in ziele)
      () {
        final s = sparStand(z, bookings, start, today);
        return <Object?>[
          z.name, z.betrag, _d(z.ziel), _d(z.start), z.quelle == SparQuelle.konto ? 'Kontostand' : 'Überschuss', z.konto,
          z.startbetrag, _ja(z.erledigt), _r2(s.gespart), _r2(s.rest), _r2n(s.proMonatNoetig),
        ];
      }()
  ]);
}

// ===================================================================== Auswahllisten und übrige Einträge

SheetData auswahllistenSheet(List<Choice> choices) {
  final list = choices.toList()
    ..sort((a, b) {
      final c = a.listKey.compareTo(b.listKey);
      return c != 0 ? c : a.sortOrder.compareTo(b.sortOrder);
    });
  return SheetData('Auswahllisten', ['Liste', 'Eintrag', 'Reihenfolge', 'Ausgeblendet'], [
    for (final c in list) [c.listKey, c.label, c.sortOrder, _ja(c.hidden)]
  ]);
}

/// Einträge, die schon ein eigenes Blatt haben (oder nur interne Merker sind).
const _eigenesBlatt = {notizType, recurringType, sparzielType, 'plausiok'};

final _artName = <String, String>{
  for (final s in entrySpecs) s.type: 'Reiten · Wissen: ${s.title}',
  checklistType: 'Reiten · Checkliste',
  vorlageReit: 'Reiten · Vorlage Reiteinheit',
  vorlageKraft: 'Sport · Vorlage Kraft',
  horseRuleType: 'Finanzen · Pferde-Regel',
  budgetType: 'Finanzen · Budget',
  fixType: 'Finanzen · Fixkosten',
  oneOffRuleType: 'Finanzen · Regel einmaliger Posten',
  'jwcheck': 'Finanzen · Jahreswechsel-Häkchen',
  'vjwert': 'Finanzen · Vorjahreswert',
  dienstType: 'Arbeit · Dienstart',
  zyklusType: 'Arbeit · Zyklus',
  rhythmusType: 'Arbeit · Rhythmus',
  jahrType: 'Arbeit · Arbeitsjahr',
  freeType: 'Arbeit · Freier Tag',
  ferienType: 'Arbeit · Ferien',
  zufType: 'Arbeit · Zuführung',
  einstType: 'Arbeit · Einstellungen',
  feiertagType: 'Arbeit · Feiertag',
  korrType: 'Arbeit · Kontokorrektur',
  urlaubsplanType: 'Arbeit · Urlaubsplan',
};

String _wert(Object? v) => switch (v) {
      null => '',
      String s => s,
      num n => n is double && n == n.roundToDouble() ? n.toInt().toString() : '$n',
      bool b => b ? 'ja' : 'nein',
      _ => jsonEncode(v),
    };

/// Inhalt eines Eintrags lesbar: bei Wissensarten mit den Feldnamen der App,
/// sonst „Schlüssel: Wert“ je Zeile.
String entryInhalt(Entry e) {
  Object? data;
  try {
    data = jsonDecode(e.data);
  } catch (_) {
    return e.data;
  }
  if (data is! Map) return _wert(data);
  final spec = entrySpecs.where((s) => s.type == e.type).firstOrNull;
  final label = {for (final f in spec?.fields ?? const <EntryField>[]) f.key: f.label};
  return [
    for (final k in data.keys)
      if (data[k] != null && _wert(data[k]).isNotEmpty) '${label[k] ?? k}: ${_wert(data[k])}'
  ].join('\n');
}

/// Blatt „Weitere Einträge“: alles aus der Eintrags-Tabelle ohne eigenes Blatt
/// (Wissen, Checklisten, Vorlagen, Budgets, Fixkosten, Regeln, Einstellungen der Arbeit, Urlaubspläne …).
SheetData weitereEintraegeSheet(List<Entry> entries) {
  final list = [for (final e in entries) if (!e.deleted && !_eigenesBlatt.contains(e.type)) e]
    ..sort((a, b) {
      final c = (_artName[a.type] ?? a.type).compareTo(_artName[b.type] ?? b.type);
      return c != 0 ? c : a.title.compareTo(b.title);
    });
  return SheetData('Weitere Einträge', ['Bereich · Art', 'Titel', 'Markiert', 'Inhalt'], [
    for (final e in list) [_artName[e.type] ?? e.type, e.title, _ja(e.flag), _cell(entryInhalt(e))]
  ]);
}
