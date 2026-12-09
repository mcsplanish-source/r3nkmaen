import 'dart:convert';

import 'package:drift/drift.dart';

import '../data/db.dart';
import '../data/defaults.dart';
import '../data/entry_specs.dart';
import '../data/repo.dart';
import 'xlsx_reader.dart';

/// Ergebnis einer Übernahme: je Bereich gefunden, neu übernommen, schon vorhanden.
class ImportLine {
  ImportLine(this.label);
  final String label;
  int found = 0;
  int added = 0;
  int existing = 0;
}

/// Vergleich Excel gegen Programm je Jahr.
class CompareRow {
  CompareRow(this.label, this.excelCount, this.excelHours, this.appCount, this.appHours);
  final String label;
  final int excelCount;
  final double excelHours;
  final int appCount;
  final double appHours;
  bool get same => excelCount == appCount && (excelHours - appHours).abs() < 0.05;
}

class ImportReport {
  final lines = <ImportLine>[];
  final problems = <String>[];
  final compareByYear = <CompareRow>[];
  final compareByHorse = <CompareRow>[];

  ImportLine line(String label) {
    final l = ImportLine(label);
    lines.add(l);
    return l;
  }

  bool get allSame =>
      compareByYear.every((r) => r.same) && compareByHorse.every((r) => r.same);
}

/// Liest das Excel-Reittagebuch (Version 1.x) ein.
/// Jede Zeile merkt sich ihre Herkunft („Datei|Blatt|Zeile“). Wird dieselbe
/// Datei noch einmal eingelesen, werden vorhandene Zeilen übersprungen:
/// es entstehen keine Doppelungen, und Änderungen im Programm bleiben erhalten.
class ReittagebuchImporter {
  ReittagebuchImporter(this.repo, this.book, this.fileKey);

  final Repo repo;
  final XlsxBook book;
  final String fileKey;

  AppDatabase get db => repo.db;
  final report = ImportReport();
  final _horseIds = <String, String>{}; // klein geschriebener Name -> id
  final _rideKeys = <String, String>{}; // Datum|horseId -> rideId (erste Einheit)

  String _origin(String sheet, Object row, [String extra = '']) =>
      '$fileKey|$sheet|$row$extra';

  static ImportReport? lastReport;

  static Future<ImportReport> run(Repo repo, Uint8List bytes, String fileKey) async {
    final imp = ReittagebuchImporter(repo, XlsxBook.open(bytes), fileKey);
    await imp._run();
    lastReport = imp.report;
    return imp.report;
  }

  Future<void> _run() async {
    await _loadHorseIds();
    await _lists();
    await _horses();
    await _steckbriefe();
    await _rides();
    await _details();
    await _calendars();
    await _finance();
    await _tasks();
    await _entries();
    await _checklists();
    await repo.persistClock();
    await _compare();
  }

  // ------------------------------------------------------------------ Hilfen

  Future<Set<String>> _origins(TableInfo t, GeneratedColumn<String> col) async {
    final rows = await (db.selectOnly(t)..addColumns([col])..where(col.isNotNull()))
        .map((r) => r.read(col)!)
        .get();
    return rows.where((o) => o.startsWith('$fileKey|')).toSet();
  }

  Future<void> _loadHorseIds() async {
    for (final h in await (db.select(db.horses)..where((t) => t.deleted.equals(false))).get()) {
      _horseIds[h.name.toLowerCase()] = h.id;
    }
  }

  Future<String> _horse(String? name, {String? status}) async {
    final n = (name == null || name.trim().isEmpty) ? 'unbekannt' : name.trim();
    final key = n.toLowerCase();
    final known = _horseIds[key];
    if (known != null) return known;
    final s = repo.stampFast();
    final id = repo.newId();
    await db.into(db.horses).insert(HorsesCompanion.insert(
          id: id,
          updatedAt: s,
          updatedBy: repo.deviceId,
          createdAt: s,
          name: n,
          status: Value(status),
          origin: Value(_origin('Pferd', n)),
        ));
    _horseIds[key] = id;
    return id;
  }

  String? _t(XSheet sh, int r, int c) => sh.text(r, c);

  // ------------------------------------------------------------------ Auswahllisten

  Future<void> _lists() async {
    final sd = book.sheet('Stammdaten');
    if (sd == null) return;
    final line = report.line('Auswahllisten');
    final byTitle = {for (final d in defaultLists) d.title.toLowerCase(): d.key};
    for (var c = 1; c <= sd.maxCol; c++) {
      final head = sd.text(4, c);
      if (head == null) continue;
      final key = byTitle[head.toLowerCase()];
      if (key == null) continue;
      for (var r = 5; r <= 204; r++) {
        final v = sd.text(r, c);
        if (v == null) continue;
        line.found++;
        await repo.addChoice(key, v);
      }
    }
    final st = book.sheet('Einstellungen & Anleitung');
    if (st != null) {
      for (var r = 13; r <= 22; r++) {
        final v = st.text(r, 1);
        if (v != null) await repo.addChoice('personen', v);
      }
    }
  }

  // ------------------------------------------------------------------ Pferde

  Future<void> _horses() async {
    final sh = book.sheet('Pferdearchiv');
    if (sh == null) return;
    final line = report.line('Pferde');
    for (var r = 6; r <= 205; r++) {
      final name = _t(sh, r, 2);
      if (name == null) continue;
      line.found++;
      final existed = _horseIds.containsKey(name.toLowerCase());
      final id = await _horse(name);
      if (existed) {
        line.existing++;
        continue;
      }
      line.added++;
      await (db.update(db.horses)..where((t) => t.id.equals(id))).write(HorsesCompanion(
        status: Value(_t(sh, r, 3)),
        since: Value(sh.date(r, 4)),
        place: Value(_t(sh, r, 5)),
        breed: Value(_t(sh, r, 6)),
        sex: Value(_t(sh, r, 7)),
        birthYear: Value(sh.integer(r, 8)),
        owner: Value(_t(sh, r, 9)),
        level: Value(_t(sh, r, 10)),
        quirks: Value(_t(sh, r, 11)),
        origin: Value(_origin('Pferdearchiv', r)),
      ));
      if (_t(sh, r, 3) != null) await repo.addChoice('pferdeStatus', _t(sh, r, 3)!);
    }
  }

  Future<void> _steckbriefe() async {
    final line = report.line('Steckbriefe (Gewichte, Gesundheitstermine)');
    final origins = {
      ...await _origins(db.horseWeights, db.horseWeights.origin),
      ...await _origins(db.horseHealth, db.horseHealth.origin),
    };
    for (final name in ['Steckbrief 1', 'Steckbrief 2']) {
      final sh = book.sheet(name);
      if (sh == null) continue;
      final horseName = _t(sh, 5, 3);
      if (horseName == null) continue;
      final id = await _horse(horseName);
      // Felder nur ergänzen, wenn im Programm noch leer
      final h = await (db.select(db.horses)..where((t) => t.id.equals(id))).getSingle();
      String? pick(String? cur, int row) => (cur == null || cur.isEmpty) ? _t(sh, row, 3) : cur;
      await (db.update(db.horses)..where((t) => t.id.equals(id))).write(HorsesCompanion(
        status: Value(pick(h.status, 6)),
        breed: Value(pick(h.breed, 7)),
        sex: Value(pick(h.sex, 8)),
        level: Value(pick(h.level, 10)),
        owner: Value(pick(h.owner, 11)),
        quirks: Value(pick(h.quirks, 13)),
        father: Value(pick(h.father, 18)),
        mother: Value(pick(h.mother, 19)),
        chip: Value(pick(h.chip, 20)),
        passport: Value(pick(h.passport, 21)),
        stable: Value(pick(h.stable, 22)),
        vet: Value(pick(h.vet, 23)),
        farrier: Value(pick(h.farrier, 24)),
        insurance: Value(pick(h.insurance, 25)),
        emergency: Value(pick(h.emergency, 26)),
        goals: Value(pick(h.goals, 27)),
        since: Value(h.since ?? sh.date(r12, 3)),
      ));
      for (var r = 19; r <= 30; r++) {
        final d = sh.date(r, 6);
        final kg = sh.number(r, 8);
        if (d == null || kg == null) continue;
        line.found++;
        final o = _origin(name, r, '|Gewicht');
        if (origins.contains(o)) {
          line.existing++;
          continue;
        }
        line.added++;
        final s = repo.stampFast();
        await db.into(db.horseWeights).insert(HorseWeightsCompanion.insert(
              id: repo.newId(), updatedAt: s, updatedBy: repo.deviceId, createdAt: s,
              origin: Value(o), horseId: id, on: d, kg: kg));
      }
      for (var r = 33; r <= 50; r++) {
        final kind = _t(sh, r, 2);
        if (kind == null) continue;
        final last = sh.date(r, 3), weeks = sh.integer(r, 4), note = _t(sh, r, 7);
        if (last == null && weeks == null && note == null) continue;
        line.found++;
        final o = _origin(name, r, '|Termin');
        if (origins.contains(o)) {
          line.existing++;
          continue;
        }
        line.added++;
        final s = repo.stampFast();
        await db.into(db.horseHealth).insert(HorseHealthCompanion.insert(
              id: repo.newId(), updatedAt: s, updatedBy: repo.deviceId, createdAt: s,
              origin: Value(o), horseId: id, kind: kind,
              lastOn: Value(last), intervalWeeks: Value(weeks), note: Value(note)));
      }
    }
  }

  static const r12 = 12;

  // ------------------------------------------------------------------ Reiteinheiten

  static int? _rating(XSheet sh, int r, int c) {
    final v = sh.integer(r, c);
    return (v != null && v >= 1 && v <= 5) ? v : null;
  }

  /// „Platz 2 von 3, Note 6,8“ zerlegen.
  static ({int? place, int? field, double? grade}) parsePlacing(String? s) {
    if (s == null) return (place: null, field: null, grade: null);
    final m = RegExp(r'Platz\s+(\d+)(?:\s+von\s+(\d+))?(?:.*?Note\s+([\d,\.]+))?').firstMatch(s);
    if (m == null) return (place: null, field: null, grade: null);
    return (
      place: int.tryParse(m[1]!),
      field: m[2] == null ? null : int.tryParse(m[2]!),
      grade: m[3] == null ? null : double.tryParse(m[3]!.replaceAll(',', '.')),
    );
  }

  static String? classOf(String? exam) {
    if (exam == null) return null;
    final m = RegExp(r'^([A-Za-z]+)').firstMatch(exam.trim());
    return m?[1];
  }

  Future<void> _rides() async {
    final sh = book.sheet('Reittagebuch');
    if (sh == null) return;
    final line = report.line('Reiteinheiten');
    final origins = await _origins(db.rides, db.rides.origin);
    // vorhandene Einheiten für die Zuordnung der Trainingsdetails
    for (final r in await (db.select(db.rides)..where((t) => t.deleted.equals(false))).get()) {
      _rideKeys.putIfAbsent('${r.date}|${r.horseId}', () => r.id);
    }
    final distinct = <String, Set<String>>{
      'trainer': {}, 'ort': {}, 'art': {}, 'rahmen': {}, 'intensitaet': {}, 'wetter': {},
    };
    final batch = <RidesCompanion>[];
    for (var r = 6; r <= sh.maxRow; r++) {
      final date = sh.date(r, 2);
      if (date == null) continue;
      line.found++;
      final o = _origin('Reittagebuch', r);
      if (origins.contains(o)) {
        line.existing++;
        continue;
      }
      final horseName = _t(sh, r, 4);
      if (horseName == null) {
        report.problems.add('Reittagebuch Zeile $r ($date): kein Pferd angegeben, übernommen mit „unbekannt“.');
      }
      final hid = await _horse(horseName);
      final kind = _t(sh, r, 6), frame = _t(sh, r, 7), trainer = _t(sh, r, 8);
      final place = _t(sh, r, 9), intensity = _t(sh, r, 12), weather = _t(sh, r, 18);
      if (kind != null) distinct['art']!.add(kind);
      if (frame != null) distinct['rahmen']!.add(frame);
      if (trainer != null) distinct['trainer']!.add(trainer);
      if (place != null) distinct['ort']!.add(place);
      if (intensity != null) distinct['intensitaet']!.add(intensity);
      if (weather != null) distinct['wetter']!.add(weather);
      final placing = _t(sh, r, 24);
      final pp = parsePlacing(placing);
      final exam = _t(sh, r, 23);
      final id = repo.newId();
      _rideKeys.putIfAbsent('$date|$hid', () => id);
      final s = repo.stampFast();
      batch.add(RidesCompanion.insert(
        id: id, updatedAt: s, updatedBy: repo.deviceId, createdAt: s,
        origin: Value(o),
        date: date, horseId: hid,
        rider: Value(_t(sh, r, 5)), kind: Value(kind), frame: Value(frame),
        trainer: Value(trainer), place: Value(place),
        minutes: Value(sh.integer(r, 10)), cost: Value(sh.number(r, 11)),
        intensity: Value(intensity), focus: Value(_t(sh, r, 13)),
        rateSeat: Value(_rating(sh, r, 14)), rateLoose: Value(_rating(sh, r, 15)),
        rateThrough: Value(_rating(sh, r, 16)), rateSatisfied: Value(_rating(sh, r, 17)),
        weather: Value(weather), remark: Value(_t(sh, r, 19)),
        feeling: Value(_t(sh, r, 20)), nextFocus: Value(_t(sh, r, 21)),
        tournamentPlace: Value(_t(sh, r, 22)), exam: Value(exam),
        tournamentClass: Value(classOf(exam)), placing: Value(placing),
        placeNo: Value(pp.place), fieldSize: Value(pp.field), grade: Value(pp.grade),
      ));
      line.added++;
    }
    await db.batch((b) => b.insertAll(db.rides, batch));
    for (final e in distinct.entries) {
      for (final v in e.value) {
        await repo.addChoice(e.key, v);
      }
    }
  }

  // ------------------------------------------------------------------ Trainingsdetails

  Future<void> _details() async {
    final sh = book.sheet('Trainingsdetails');
    if (sh == null) return;
    final line = report.line('Trainingsdetails (Übungen)');
    final origins = await _origins(db.rideDetails, db.rideDetails.origin);
    for (var r = 6; r <= sh.maxRow; r++) {
      final date = sh.date(r, 1);
      final horseName = _t(sh, r, 2);
      if (date == null || horseName == null) continue;
      line.found++;
      final o = _origin('Trainingsdetails', r);
      if (origins.contains(o)) {
        line.existing++;
        continue;
      }
      final hid = _horseIds[horseName.toLowerCase()];
      final rideId = hid == null ? null : _rideKeys['$date|$hid'];
      if (rideId == null) {
        report.problems.add('Trainingsdetails Zeile $r ($date, $horseName): keine passende Einheit im Reittagebuch, nicht übernommen.');
        continue;
      }
      final s = repo.stampFast();
      await db.into(db.rideDetails).insert(RideDetailsCompanion.insert(
            id: repo.newId(), updatedAt: s, updatedBy: repo.deviceId, createdAt: s,
            origin: Value(o), rideId: rideId, orderNo: Value(r),
            section: Value(_t(sh, r, 5)), area: Value(_t(sh, r, 6)),
            exercise: Value(_t(sh, r, 7)), minutes: Value(sh.integer(r, 8)),
            reps: Value(_t(sh, r, 9)), quality: Value(_rating(sh, r, 10)),
            difficulty: Value(_rating(sh, r, 11)), reaction: Value(_t(sh, r, 12)),
            wentWell: Value(_t(sh, r, 13)), wasHard: Value(_t(sh, r, 14)),
            nextHint: Value(_t(sh, r, 15)),
          ));
      line.added++;
    }
  }

  // ------------------------------------------------------------------ Pferdekalender

  Future<void> _calendars() async {
    final line = report.line('Pferdekalender (Einträge)');
    final dayLine = report.line('Pferdekalender (Tagesnotizen)');
    final origins = {
      ...await _origins(db.horseDays, db.horseDays.origin),
      ...await _origins(db.calendarDays, db.calendarDays.origin),
    };
    final names = book.sheetNames
        .where((n) => RegExp(r'^Kalender \d{4}$').hasMatch(n))
        .toList()
      ..sort();
    for (final name in names) {
      final sh = book.sheet(name)!;
      // Pferde der drei festen Spalten stehen in Zeile 4 (F, I, L)
      final blocks = <(int, String?)>[
        (6, _t(sh, 4, 6)),
        (9, _t(sh, 4, 9)),
        (12, _t(sh, 4, 12)),
      ];
      final entries = <HorseDaysCompanion>[];
      final notes = <CalendarDaysCompanion>[];
      for (var r = 6; r <= sh.maxRow; r++) {
        final date = sh.date(r, 1);
        if (date == null) continue;
        final dayNote = _t(sh, r, 5);
        if (dayNote != null) {
          dayLine.found++;
          final o = _origin(name, r, '|Tag');
          if (origins.contains(o)) {
            dayLine.existing++;
          } else {
            final s = repo.stampFast();
            notes.add(CalendarDaysCompanion.insert(
                id: repo.newId(), updatedAt: s, updatedBy: repo.deviceId, createdAt: s,
                origin: Value(o), date: date, note: Value(dayNote)));
            dayLine.added++;
          }
        }
        Future<void> add(String? horseName, int c, String tag) async {
          final act = _t(sh, r, c), who = _t(sh, r, c + 1), note = _t(sh, r, c + 2);
          if (act == null && who == null && note == null) return;
          line.found++;
          final o = _origin(name, r, '|$tag');
          if (origins.contains(o)) {
            line.existing++;
            return;
          }
          if (horseName == null) {
            report.problems.add('$name Zeile $r: Eintrag ohne Pferd in Spalte $tag, nicht übernommen.');
            return;
          }
          final hid = await _horse(horseName);
          final s = repo.stampFast();
          entries.add(HorseDaysCompanion.insert(
            id: repo.newId(), updatedAt: s, updatedBy: repo.deviceId, createdAt: s,
            origin: Value(o), date: date, horseId: hid,
            activity: Value(act), who: Value(who), note: Value(note),
          ));
          line.added++;
        }

        for (final (i, b) in blocks.indexed) {
          await add(b.$2, b.$1, 'P${i + 1}');
        }
        // „Weitere Pferde“: Pferd in Spalte O, dann Tätigkeit, Wer, Notiz
        final other = _t(sh, r, 15);
        if (other != null || _t(sh, r, 16) != null || _t(sh, r, 17) != null || _t(sh, r, 18) != null) {
          final act = _t(sh, r, 16), who = _t(sh, r, 17), note = _t(sh, r, 18);
          line.found++;
          final o = _origin(name, r, '|W');
          if (origins.contains(o)) {
            line.existing++;
          } else {
            // Ohne Pferdenamen: Sammelpferd, damit „wer hat betreut“ nicht verloren geht
            final hid = await _horse(other ?? 'Weitere Pferde', status: 'einmalig');
            final s = repo.stampFast();
            entries.add(HorseDaysCompanion.insert(
              id: repo.newId(), updatedAt: s, updatedBy: repo.deviceId, createdAt: s,
              origin: Value(o), date: date, horseId: hid,
              activity: Value(act), who: Value(who), note: Value(note),
            ));
            line.added++;
          }
        }
      }
      await db.batch((b) {
        b.insertAll(db.horseDays, entries);
        b.insertAll(db.calendarDays, notes);
      });
      for (final e in entries) {
        if (e.activity.value != null) await repo.addChoice('taetigkeit', e.activity.value!);
        if (e.who.value != null) await repo.addChoice('personen', e.who.value!);
      }
      book.release(name);
    }
  }

  // ------------------------------------------------------------------ Ausgaben

  Future<void> _finance() async {
    final sh = book.sheet('Finanzen');
    if (sh == null) return;
    final line = report.line('Ausgaben (werden Buchungen)');
    final origins = await _origins(db.bookings, db.bookings.origin);
    for (var r = 6; r <= sh.maxRow; r++) {
      final amount = sh.number(r, 7);
      if (amount == null) continue;
      line.found++;
      final o = _origin('Finanzen', r);
      if (origins.contains(o)) {
        line.existing++;
        continue;
      }
      final date = sh.date(r, 2);
      final year = date != null ? int.parse(date.substring(0, 4)) : sh.integer(r, 9);
      if (year == null) {
        report.problems.add('Finanzen Zeile $r: weder Datum noch Jahr, nicht übernommen.');
        continue;
      }
      final horseName = _t(sh, r, 6);
      final hid = horseName == null ? null : await _horse(horseName);
      final desc = [_t(sh, r, 5), _t(sh, r, 8)].whereType<String>().join(' · ');
      final s = repo.stampFast();
      await db.into(db.bookings).insert(BookingsCompanion.insert(
            id: repo.newId(), updatedAt: s, updatedBy: repo.deviceId, createdAt: s,
            origin: Value(o), date: Value(date), year: year,
            category: Value(_t(sh, r, 4)), note: Value(desc.isEmpty ? null : desc),
            amount: amount, kind: const Value('Ausgabe'), horseId: Value(hid),
            // ab 2024 führt Money Manager: wird in Etappe 4 mit dessen Buchungen abgeglichen
            source: Value(year >= 2024 ? 'reittagebuch-ab2024' : 'reittagebuch'),
          ));
      line.added++;
    }
  }

  // ------------------------------------------------------------------ Aufgaben

  Future<void> _tasks() async {
    final sh = book.sheet('Aufgaben');
    if (sh == null) return;
    final line = report.line('Aufgaben');
    final origins = await _origins(db.tasks, db.tasks.origin);
    for (var r = 6; r <= sh.maxRow; r++) {
      final title = _t(sh, r, 3);
      if (title == null) continue;
      line.found++;
      final o = _origin('Aufgaben', r);
      if (origins.contains(o)) {
        line.existing++;
        continue;
      }
      final s = repo.stampFast();
      final status = _t(sh, r, 5) ?? 'offen';
      await db.into(db.tasks).insert(TasksCompanion.insert(
            id: repo.newId(), updatedAt: s, updatedBy: repo.deviceId, createdAt: s,
            origin: Value(o), title: title, area: const Value('Reiten'),
            horse: Value(_t(sh, r, 2)), priority: Value(_t(sh, r, 4) ?? 'mittel'),
            status: Value(status), doneOn: Value(sh.date(r, 7)), note: Value(_t(sh, r, 8)),
          ));
      line.added++;
    }
  }

  // ------------------------------------------------------------------ Wissen und Listen

  Future<void> _entries() async {
    final origins = await _origins(db.entries, db.entries.origin);

    Future<void> sheetEntries({
      required String sheetName,
      required String type,
      required int firstRow,
      required int titleCol,
      required Map<String, int> cols,
      Set<String> numeric = const {},
      Set<String> dates = const {},
      int? flagCol,
      int? titleFallbackCol,
      Map<String, int> stars = const {},
    }) async {
      final sh = book.sheet(sheetName);
      if (sh == null) return;
      final line = report.line(specOf(type).title);
      for (var r = firstRow; r <= sh.maxRow; r++) {
        final title = _t(sh, r, titleCol) ?? (titleFallbackCol == null ? null : _t(sh, r, titleFallbackCol));
        if (title == null) continue;
        line.found++;
        final o = _origin(sheetName, r);
        if (origins.contains(o)) {
          line.existing++;
          continue;
        }
        final data = <String, Object?>{};
        cols.forEach((k, c) {
          if (numeric.contains(k)) {
            final n = sh.number(r, c);
            if (n != null) data[k] = n == n.roundToDouble() ? n.round() : n;
          } else if (dates.contains(k)) {
            final d = sh.date(r, c);
            if (d != null) data[k] = d;
          } else {
            final v = _t(sh, r, c);
            if (v != null) data[k] = v;
          }
        });
        stars.forEach((k, c) {
          final v = _t(sh, r, c);
          if (v != null) data[k] = v.replaceAll(RegExp(r'[^*]'), '').length;
        });
        final s = repo.stampFast();
        await db.into(db.entries).insert(EntriesCompanion.insert(
              id: repo.newId(), updatedAt: s, updatedBy: repo.deviceId, createdAt: s,
              origin: Value(o), type: type, title: title, data: Value(jsonEncode(data)),
              flag: Value(flagCol != null && _t(sh, r, flagCol) != null),
            ));
        line.added++;
      }
    }

    await sheetEntries(
      sheetName: 'Lektionen & Übungen', type: 'lektion', firstRow: 8, titleCol: 3,
      cols: {'sitz': 4, 'bemerkung': 5}, flagCol: 1,
      stars: {
        'takt': 6, 'losgelassenheit': 7, 'anlehnung': 8, 'schwung': 9, 'geraderichtung': 10,
        'versammlung': 11, 'hinterhand': 12, 'koordination': 13, 'gymnastizierung': 14,
      },
    );
    await sheetEntries(
      sheetName: 'Seitengänge', type: 'seitengang', firstRow: 6, titleCol: 2,
      cols: {
        'ziel': 3, 'vorbereitung': 4, 'gewicht': 5, 'schenkelInnen': 6, 'schenkelAussen': 7,
        'zuegelInnen': 8, 'zuegelAussen': 9, 'bemerkung': 10,
      },
    );
    await sheetEntries(
      sheetName: 'Grundsätze & Tipps', type: 'grundsatz', firstRow: 6, titleCol: 2,
      cols: {'beschreibung': 3, 'pferd': 4, 'zuletzt': 5}, dates: {'zuletzt'},
    );
    await sheetEntries(
      sheetName: 'Bücher', type: 'buch', firstRow: 6, titleCol: 2,
      cols: {'autor': 3, 'isbn': 4, 'inhalt': 5, 'bemerkung': 6, 'jahr': 7, 'stand': 8},
      numeric: {'jahr'},
    );
    await sheetEntries(
      sheetName: 'Links', type: 'link', firstRow: 6, titleCol: 3, titleFallbackCol: 4,
      cols: {'kategorie': 2, 'link': 4, 'ausrichtung': 5},
    );
    await sheetEntries(
      sheetName: 'Turnierorte', type: 'turnierort', firstRow: 6, titleCol: 2,
      cols: {
        'entfernung': 3, 'anfahrt': 4, 'platz': 5, 'parken': 6, 'ambiente': 7, 'wiederHin': 8,
      },
    );
    await sheetEntries(
      sheetName: 'Stallungen', type: 'stall', firstRow: 6, titleCol: 2,
      cols: {
        'ausrichtung': 3, 'entfernung': 4, 'ort': 5, 'kontakt': 6, 'preis': 7, 'haltung': 8,
        'anlage': 9, 'bemerkung': 10, 'link': 11,
      },
      numeric: {'preis'},
    );
  }

  Future<void> _checklists() async {
    final sh = book.sheet('Checklisten');
    if (sh == null) return;
    final line = report.line('Checklisten');
    final origins = await _origins(db.entries, db.entries.origin);
    // Kopf einer Liste: Zeile mit „CHECKLISTE …“ in Spalte A
    final heads = <int>[];
    for (var r = 1; r <= sh.maxRow; r++) {
      final v = _t(sh, r, 1);
      if (v != null && v.toUpperCase().startsWith('CHECKLISTE') && !v.toUpperCase().startsWith('CHECKLISTEN')) {
        heads.add(r);
      }
    }
    for (var i = 0; i < heads.length; i++) {
      final start = heads[i];
      final end = i + 1 < heads.length ? heads[i + 1] - 1 : sh.maxRow;
      line.found++;
      final o = _origin('Checklisten', start);
      if (origins.contains(o)) {
        line.existing++;
        continue;
      }
      // Gruppenüberschriften stehen in einer Zeile, deren Text mit „1  “ beginnt
      final groups = <Map<String, Object?>>[];
      for (var r = start; r <= end; r++) {
        for (var c = 1; c <= sh.maxCol; c++) {
          final v = _t(sh, r, c);
          if (v != null && RegExp(r'^\d+\s{2,}\S').hasMatch(v)) {
            final items = <String>[];
            for (var rr = r + 1; rr <= end; rr++) {
              final it = _t(sh, rr, c);
              if (it == null) break;
              final qty = _t(sh, rr, c + 1);
              items.add(qty != null && RegExp(r'^\d+\s*x$').hasMatch(qty) ? '$it ($qty)' : it);
            }
            groups.add({'title': v.replaceFirst(RegExp(r'^\d+\s+'), ''), 'items': items});
          }
        }
      }
      final title = _t(sh, start, 1)!
          .replaceFirst(RegExp(r'^CHECKLISTE\s*', caseSensitive: false), '')
          .trim();
      final s = repo.stampFast();
      await db.into(db.entries).insert(EntriesCompanion.insert(
            id: repo.newId(), updatedAt: s, updatedBy: repo.deviceId, createdAt: s,
            origin: Value(o), type: 'checkliste',
            title: title.isEmpty ? 'Checkliste' : '${title[0]}${title.substring(1).toLowerCase()}',
            data: Value(jsonEncode({'groups': groups, 'done': <String>[]})),
          ));
      line.added++;
    }
  }

  // ------------------------------------------------------------------ Vergleich

  Future<void> _compare() async {
    final sh = book.sheet('Reittagebuch');
    if (sh == null) return;
    final byYear = <String, (int, double)>{};
    final byHorse = <String, (int, double)>{};
    for (var r = 6; r <= sh.maxRow; r++) {
      final d = sh.date(r, 2);
      if (d == null) continue;
      final min = (sh.integer(r, 10) ?? 0) / 60.0;
      final y = d.substring(0, 4);
      final h = _t(sh, r, 4) ?? 'unbekannt';
      byYear[y] = ((byYear[y]?.$1 ?? 0) + 1, (byYear[y]?.$2 ?? 0) + min);
      byHorse[h] = ((byHorse[h]?.$1 ?? 0) + 1, (byHorse[h]?.$2 ?? 0) + min);
    }
    // Programm: nur Einheiten aus dieser Datei
    final rides = await (db.select(db.rides)
          ..where((t) => t.deleted.equals(false) & t.origin.like('$fileKey|Reittagebuch|%')))
        .get();
    final names = {
      for (final h in await db.select(db.horses).get()) h.id: h.name,
    };
    final appYear = <String, (int, double)>{};
    final appHorse = <String, (int, double)>{};
    for (final r in rides) {
      final y = r.date.substring(0, 4);
      final h = names[r.horseId] ?? 'unbekannt';
      final min = (r.minutes ?? 0) / 60.0;
      appYear[y] = ((appYear[y]?.$1 ?? 0) + 1, (appYear[y]?.$2 ?? 0) + min);
      appHorse[h] = ((appHorse[h]?.$1 ?? 0) + 1, (appHorse[h]?.$2 ?? 0) + min);
    }
    for (final y in byYear.keys.toList()..sort()) {
      final a = appYear[y] ?? (0, 0.0);
      report.compareByYear.add(CompareRow(y, byYear[y]!.$1, byYear[y]!.$2, a.$1, a.$2));
    }
    for (final h in byHorse.keys.toList()..sort()) {
      final a = appHorse[h] ?? (0, 0.0);
      report.compareByHorse.add(CompareRow(h, byHorse[h]!.$1, byHorse[h]!.$2, a.$1, a.$2));
    }
  }
}
