import '../features/notizen/notizen_page.dart';
import '../data/db.dart';
import '../data/finance_repo.dart';
import '../data/repo.dart';
import '../data/reiten_repo.dart';
import '../data/sport_repo.dart';
import '../data/work_repo.dart';
import '../logic/finance.dart';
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

/// Alle Daten als Blätter: Buchungen im Money-Manager-Layout, dazu Konten, Reiten, Sport, Arbeit, Aufgaben.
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
  final tasks = await repo.watchTasks().first;
  final recurring = await repo.watchRecurring().first;
  final notes = [for (final e in await repo.watchEntries(notizType).first) (e, NoteData.parse(e.data))];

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
    SheetData('Pferde', ['Name', 'Zuchtname', 'Status', 'Ort', 'Rasse', 'Geschlecht', 'Geburtsjahr', 'Besitzer', 'Ausbildungsstand', 'Eigenarten', 'Stall', 'Tierarzt'], [
      for (final h in horses) [h.name, h.breedingName, h.status, h.place, h.breed, h.sex, h.birthYear, h.owner, h.level, h.quirks, h.stable, h.vet]
    ]),
    SheetData('Reiteinheiten', ['Datum', 'Pferd', 'Reiter', 'Art', 'Rahmen', 'Stunde Nr.', 'Trainer', 'Ort', 'Minuten', 'Kosten', 'Intensität', 'Schwerpunkt', 'Bemerkung'], [
      for (final r in rides.where((r) => _inYear(r.date, year)))
        [_dt(r.date), horseName[r.horseId], r.rider, r.kind, r.frame, r.lessonNo, r.trainer, r.place, r.minutes, r.cost, r.intensity, r.focus, r.remark]
    ]),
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
    SheetData('Arbeitstage', ['Datum', 'Änderung (Dienstart)', 'Urlaub geplant', 'Abweichende Minuten', 'Abweichende Nachtminuten', 'Notiz'], [
      for (final d in days.where((d) => _inYear(d.date, year))) [_dt(d.date), d.change, d.planned, d.hours, d.nightMin, d.note]
    ]),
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
    SheetData('Aufgaben', ['Titel', 'Bereich', 'Priorität', 'Status', 'Fällig', 'Erledigt', 'Notiz'], [
      for (final t in tasks) [t.title, t.area, t.priority, t.status, _dt(t.dueOn), _dt(t.doneOn), t.note]
    ]),
  ];
}
