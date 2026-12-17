import '../features/notizen/notizen_page.dart';
import '../data/db.dart';
import '../data/finance_repo.dart';
import '../data/kalender_repo.dart';
import '../data/repo.dart';
import '../logic/kalender/recurrence.dart';
import '../logic/kalender/termin.dart';
import '../data/reiten_repo.dart';
import '../data/sport_repo.dart';
import '../data/work_repo.dart';
import '../logic/finance.dart';
import '../logic/leistung.dart';
import '../logic/dates.dart';
import '../logic/work.dart';
import '../data/haushalt_repo.dart';
import '../data/sparziel_repo.dart';
import '../features/haushalt/med_page.dart' show medSettings;
import 'data_export_mehr.dart';
import 'xlsx_sheets.dart';

DateTime? _dt(String? date, [String? time]) {
  final d = date == null ? null : DateTime.tryParse(date);
  if (d == null) return null;
  final t = RegExp(r'^(\d{1,2}):(\d{2})(?::(\d{2}))?').firstMatch(time ?? '');
  if (t == null) return DateTime(d.year, d.month, d.day);
  return DateTime(d.year, d.month, d.day, int.parse(t[1]!), int.parse(t[2]!), int.tryParse(t[3] ?? '') ?? 0);
}

/// Die Buchungen im Layout des Money-Manager-Exports (Datum, Konto, Kategorie, Unterkategorie,
/// Notiz, EUR, Einnahmen/Ausgaben, Etikett, Beschreibung, Betrag, Währung).
/// Zuordnungshilfen aus dem Reittagebuch (ab 2024) sind keine Buchungen und fehlen.
SheetData moneyManagerSheet(Iterable<Booking> all, {int? year}) {
  final rows = <List<Object?>>[];
  final sorted = all
      .where((b) => !b.deleted && b.source != sourceRideBookAfter2024 && (year == null || b.year == year))
      .toList()
    ..sort((a, b) => '${a.date}${a.at}'.compareTo('${b.date}${b.at}'));
  for (final b in sorted) {
    final transfer = b.kind == kindTransfer;
    rows.add([
      _dt(b.date, b.at),
      b.account,
      transfer ? b.toAccount : catOf(b),
      transfer ? null : subOf(b),
      b.note,
      b.amount,
      switch (b.kind) {
        kindIncome => 'Einkommen',
        kindTransfer => 'Ausgehender Transfer',
        _ => 'Ausgabe',
      },
      null,
      b.description,
      b.amount,
      'EUR',
    ]);
  }
  return SheetData('Buchungen',
      ['Datum', 'Konto', 'Kategorie', 'Unterkategorie', 'Notiz', 'EUR', 'Einnahmen/Ausgaben', 'Etikett', 'Beschreibung', 'Betrag', 'Währung'], rows);
}

bool _inYear(String? date, int? year) => year == null || (date != null && date.startsWith('$year'));

/// Alle Daten als Blätter: Buchungen im Money-Manager-Layout, dazu Konten, Sparziele, Reiten (mit Übungen,
/// Gesundheit, Gewicht, Pferdekalender), Sport, Arbeit, Notizen, Aufgaben, Haushalt (PKW, Arzt & Versicherung),
/// Termine, Auswahllisten und alle übrigen Einträge.
Future<List<SheetData>> buildDataSheets(Repo repo, {int? year}) async {
  final bookings = await repo.watchAllBookings().first;
  final settings = await repo.watchSettings().first;
  final start = repo.startBalancesOf(settings);
  final bal = balances(bookings, start, DateTime.now());
  final choices = {for (final c in await repo.watchChoices('konto').first) c.label: c};
  final horses = await repo.watchHorses().first;
  final horseName = {for (final h in horses) h.id: h.name};
  final rides = await repo.watchRides().first;
  final runs = await repo.watchRuns().first;
  final sets = await repo.watchSets().first;
  final others = await repo.watchOtherSport().first;
  final days = await repo.watchWorkDays().first;
  final workEntries = await repo.watchWorkEntries().first;
  final tasks = await repo.watchTasks().first;
  final recurring = await repo.watchRecurring().first;
  final termine = await repo.termine();
  final calCats = await repo.watchCalCategories().first;
  final metrics = await repo.watchMetrics().first;
  final geplant = await _geplanteEinheiten(repo);
  final catName = {for (final c in calCats) c.id: c.name};
  final notes = [for (final e in await repo.watchEntries(notizType).first) (e, NoteData.parse(e.data))];
  final db = repo.db;
  final today = DateTime.now();
  final vehicles = await repo.watchVehicles().first;
  final vehicleName = {for (final v in vehicles) v.id: v.name};
  final carItems = await (db.select(db.carItems)..where((t) => t.deleted.equals(false))).get();
  final medBills = await repo.watchMedBills().first;
  final med = medSettings(settings);
  final health = await repo.watchAllHealth().first;
  final weights = await (db.select(db.horseWeights)..where((t) => t.deleted.equals(false))).get();
  final details = await repo.watchAllDetails().first;
  final horseDays = await (db.select(db.horseDays)..where((t) => t.deleted.equals(false))).get();
  final calNotes = await (db.select(db.calendarDays)..where((t) => t.deleted.equals(false))).get();
  final sparziele = await repo.watchSparziele().first;
  final allChoices = await (db.select(db.choices)..where((t) => t.deleted.equals(false))).get();
  final allEntries = await (db.select(db.entries)..where((t) => t.deleted.equals(false))).get();

  final accounts = {...choices.keys, ...bal.keys}.toList()..sort();
  return [
    moneyManagerSheet(bookings, year: year),
    SheetData('Konten', ['Konto', 'Startsaldo', 'Saldo heute', 'Ausgeblendet', 'Nicht berücksichtigt'], [
      for (final n in accounts)
        [
          n,
          start[n] ?? 0,
          bal[n] ?? 0,
          (choices[n]?.hidden ?? false) ? 'ja' : null,
          settings[FinRules.kExcluded(n)] == '1' ? 'ja' : null,
        ]
    ]),
    SheetData('Wiederkehrende Buchungen', ['Name', 'Daten (JSON)'], [
      for (final e in recurring) [e.title, e.data]
    ]),
    sparzieleSheet(sparziele, bookings, start, today),
    pferdeSheet(horses),
    reiteinheitenSheet(rides, horseName, year: year),
    reitUebungenSheet(details, rides, horseName, year: year),
    pferdeGesundheitSheet(health, horseName),
    pferdegewichtSheet(weights, horseName, year: year),
    pferdekalenderSheet(horseDays, calNotes, horseName, year: year),
    SheetData('Läufe', ['Datum', 'Einheit', 'km', 'Sekunden', 'Puls Ø', 'Puls max', 'Wetter', 'Schuhe', 'Uhr', 'Notiz'], [
      for (final r in runs.where((r) => _inYear(r.date, year)))
        [_dt(r.date), r.kind, r.km, r.seconds, r.pulseAvg, r.pulseMax, r.weather, r.shoes, r.watch, r.note]
    ]),
    SheetData('Kraft', ['Datum', 'Reihenfolge', 'Trainingsziel', 'Übung', 'Gerät', 'Ausführungsart', 'Seite', 'Satz', 'kg', 'Wiederholungen', 'Art', 'Notiz'], [
      for (final s in sets.where((s) => _inYear(s.date, year)))
        [_dt(s.date), s.ord, s.goal, s.exercise, s.device, s.variant, s.side, s.setNo, s.kg, s.reps, s.art, s.note]
    ]),
    SheetData('Anderer Sport', ['Datum', 'Sport', 'km', 'Sekunden', 'Puls Ø', 'Puls max', 'Wetter', 'Kosten', 'Uhr', 'Notiz'], [
      for (final o in others.where((o) => _inYear(o.date, year)))
        [_dt(o.date), o.sport, o.km, o.seconds, o.pulseAvg, o.pulseMax, o.weather, o.cost, o.watch, o.note]
    ]),
    arbeitstageSheet(workEntries, days, year: year),
    SheetData('Notizen', ['Titel', 'Art', 'Text / Punkte', 'Angeheftet', 'Archiviert'], [
      for (final n in notes)
        [
          n.$1.title,
          n.$2.list ? 'Checkliste' : 'Notiz',
          n.$2.list ? [for (final i in n.$2.items) '${i.done ? '[x]' : '[ ]'} ${i.text}'].join('\n') : n.$2.text,
          n.$2.pinned ? 'ja' : null,
          n.$2.archived ? 'ja' : null,
        ]
    ]),
    SheetData('Aufgaben', ['Titel', 'Bereich', 'Pferd', 'Priorität', 'Status', 'Fällig', 'Erledigt', 'Wiederholung', 'Frist-Tag im Monat', 'Ab Monat', 'Notiz'], [
      for (final t in tasks) [t.title, t.area, t.horse, t.priority, t.status, _dt(t.dueOn), _dt(t.doneOn), t.repeat, t.dueDay, t.startMonth, t.note]
    ]),
    fahrzeugeSheet(vehicles, carItems, today),
    pkwKostenSheet(carItems, vehicleName, year: year),
    pkwKilometerSheet(carItems, vehicleName, year: year),
    pkwJahreSheet(vehicles, carItems, today, year: year),
    arztSheet(medBills, today, fristMonths: med.months, warn: med.warn, year: year),
    arztJahreSheet(medBills, today, year: year),
    terminSheet(termine, catName, year: year),
    SheetData('Leistungswerte', ['Datum', 'Art', 'Wert', 'Quelle', 'Zonen (JSON)', 'Notiz'], [
      for (final m in metrics.reversed)
        [_dt(m.date), arten[m.kind]?.label ?? (m.kind == kZonen ? 'Zonen' : m.kind), m.kind == kZonen ? null : m.value, m.source, m.extra, m.note]
    ]),
    SheetData('Geplante Einheiten', ['Datum', 'Bereich', 'Zustand', 'Einheit', 'km', 'Sekunden', 'Notiz'], geplant),
    SheetData('Terminkategorien', ['Name', 'Farbe', 'In Auswertung'], [
      for (final c in calCats) [c.name, '#${(c.color & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}', c.inStats ? 'ja' : 'nein']
    ]),
    auswahllistenSheet(allChoices),
    weitereEintraegeSheet(allEntries),
  ];
}

/// Blatt „Arbeitstage“: jeder Tag des Zeitraums mit dem Dienst laut Plan, dazu die
/// eigenen Änderungen des Tages. Zeitraum: das gewählte Jahr, sonst vom ersten
/// geänderten Tag (spätestens 1. Januar dieses Jahres) bis Ende dieses Jahres.
/// Ist Arbeit noch nicht eingerichtet, stehen nur die geänderten Tage darin.
SheetData arbeitstageSheet(List<Entry> workEntries, List<WorkDay> days, {int? year, DateTime? now}) {
  const header = ['Datum', 'Dienst laut Plan', 'Änderung (Dienstart)', 'Urlaub geplant', 'Abweichende Minuten', 'Abweichende Nachtminuten', 'Notiz'];
  final byDate = {for (final d in days) if (!d.deleted && _inYear(d.date, year)) d.date: d};
  List<Object?> row(DateTime date, String iso, String? plan) {
    final w = byDate[iso];
    return [date, plan, w?.change, w?.planned, w?.hours, w?.nightMin, w?.note];
  }

  if (workEntries.isEmpty) {
    final keys = byDate.keys.toList()..sort();
    return SheetData('Arbeitstage', header, [for (final k in keys) row(_dt(k)!, k, null)]);
  }
  final cfg = buildWorkConfig(workEntries);
  final n = now ?? DateTime.now();
  DateTime from, to;
  if (year != null) {
    from = DateTime(year);
    to = DateTime(year, 12, 31);
  } else {
    from = DateTime(n.year);
    for (final k in byDate.keys) {
      final d = dayOfIso(k);
      if (d != null && d.isBefore(from)) from = d;
    }
    to = DateTime(n.year, 12, 31);
  }
  final rows = <List<Object?>>[];
  for (var d = from; !d.isAfter(to); d = addDays(d, 1)) {
    final iso = isoOfDay(d);
    rows.add(row(d, iso, calcDay(cfg, d, null).plan.dienst));
  }
  return SheetData('Arbeitstage', header, rows);
}

/// Geplante und ausgefallene Einheiten, getrennt von den zählenden Blättern.
Future<List<List<Object?>>> _geplanteEinheiten(Repo repo) async {
  final out = <List<Object?>>[];
  for (final r in await repo.watchRunsAll().first) {
    if (r.state != 'erledigt') out.add([_dt(r.date), 'Laufen', r.state, r.kind, r.km, r.seconds, r.note]);
  }
  for (final o in await repo.watchOtherSportAll().first) {
    if (o.state != 'erledigt') out.add([_dt(o.date), 'Anderer Sport', o.state, o.sport, o.km, o.seconds, o.note]);
  }
  final tage = <String, List<SportSet>>{};
  for (final s in await repo.watchSetsAll().first) {
    if (s.state != 'erledigt') tage.putIfAbsent('${s.date}|${s.state}', () => []).add(s);
  }
  for (final e in tage.entries) {
    final p = e.key.split('|');
    out.add([_dt(p[0]), 'Kraft', p[1], e.value.map((s) => s.exercise).toSet().join(', '), null, null, '${e.value.length} Sätze']);
  }
  return out;
}

/// Wiederholung als Text, z. B. „alle 2 Wochen bis 31.12.2026“.
String wiederholungText(Recurrence? r) {
  if (r == null) return '';
  final unit = switch (r.freq) {
    RecurrenceFreq.daily => r.interval == 1 ? 'täglich' : 'alle ${r.interval} Tage',
    RecurrenceFreq.weekly => r.interval == 1 ? 'wöchentlich' : 'alle ${r.interval} Wochen',
    RecurrenceFreq.monthly => r.interval == 1 ? 'monatlich' : 'alle ${r.interval} Monate',
    _ => r.interval == 1 ? 'jährlich' : 'alle ${r.interval} Jahre',
  };
  final u = r.until;
  return u == null ? unit : '$unit bis ${u.day.toString().padLeft(2, '0')}.${u.month.toString().padLeft(2, '0')}.${u.year}';
}

/// Das Blatt „Termine“. Mit Jahr: Einzeltermine dieses Jahres und alle Serien (mit ihrer Regel).
SheetData terminSheet(Iterable<Termin> all, Map<String, String> catName, {int? year}) {
  final list = all.where((t) => year == null || t.isSeries || t.start.year == year || t.end.year == year).toList()
    ..sort((a, b) => a.start.compareTo(b.start));
  return SheetData('Termine', ['Titel', 'Beginn', 'Ende', 'Ganztägig', 'Kategorie', 'Ort', 'Notiz', 'Wiederholung'], [
    for (final t in list)
      [
        t.title,
        t.allDay ? DateTime(t.start.year, t.start.month, t.start.day) : t.start,
        t.allDay ? DateTime(t.end.year, t.end.month, t.end.day) : t.end,
        t.allDay ? 'ja' : null,
        t.categoryId == null ? null : catName[t.categoryId!],
        t.location.isEmpty ? null : t.location,
        t.note.isEmpty ? null : t.note,
        wiederholungText(t.recurrence),
      ]
  ]);
}
