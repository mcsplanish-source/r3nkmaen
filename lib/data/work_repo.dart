import 'dart:convert';

import 'package:drift/drift.dart';

import '../logic/holidays.dart';
import '../logic/work.dart';
import 'db.dart';
import 'reiten_repo.dart';
import 'repo.dart';

const dienstType = 'dienstart';
const zyklusType = 'zyklus';
const rhythmusType = 'rhythmus';
const jahrType = 'arbeitsjahr';
const freeType = 'freierTag';
const ferienType = 'ferien';
const zufType = 'zufuehrung';
const einstType = 'arbeitseinst';
const feiertagType = 'feiertag';
const feiertagMarker = 'ft-eingerichtet';
const korrType = 'kontokorrektur';
const workTypes = [dienstType, zyklusType, rhythmusType, jahrType, freeType, ferienType, zufType, einstType, feiertagType, korrType];

Map<String, Object?> _json(String s) {
  try {
    final v = jsonDecode(s);
    return v is Map ? v.cast<String, Object?>() : {};
  } catch (_) {
    return {};
  }
}

int? _i(Object? v) => v is num ? v.round() : null;

/// Standard-Dienstarten wie im Excel-Blatt „Dienste“ (Nachtstunden aus v1.19).
const defaultDienste = <Dienstart>[
  Dienstart(name: 'Frühdienst', code: 'F', minutes: 440, credit: 420, night: 0),
  Dienstart(name: 'Spätdienst', code: 'S', minutes: 560, credit: 540, night: 120),
  Dienstart(name: 'Nachtdienst', code: 'N', minutes: 500, credit: 480, night: 480),
  Dienstart(name: 'Frei', code: '–', minutes: 0, credit: 0, night: 0),
  Dienstart(name: 'Urlaub', code: 'U', kind: 'plan', account: 'Urlaub', night: 0),
  Dienstart(name: 'Dienstbefreiung', code: 'DB', minutes: 0, night: 0),
  Dienstart(name: 'Frühdienst AZA', code: 'FAZA', minutes: 440, night: 0),
  Dienstart(name: 'Frühdienst Wache', code: 'FWac', minutes: 440, night: 0),
  Dienstart(name: 'Spätdienst Flex', code: 'SFle', minutes: 560),
  Dienstart(name: 'Nachtdienst Flex', code: 'NFle', minutes: 500),
  Dienstart(name: 'Einsatz', code: 'Ein', kind: 'soll', night: 0),
  Dienstart(name: 'TED', code: 'TED', kind: 'soll', night: 0),
  Dienstart(name: 'Sonstige', code: 'Son', kind: 'soll', night: 0),
  Dienstart(name: 'Lehrgang', code: 'Leh', kind: 'soll', night: 0),
  Dienstart(name: 'Einsatztraining', code: 'ET', kind: 'soll', night: 0),
  Dienstart(name: 'Dienstsport', code: 'DS', minutes: 0, night: 0),
  Dienstart(name: 'AZV', code: 'AZV', kind: 'plan', account: 'AZV', night: 0),
  Dienstart(name: 'Langzeitkonto', code: 'LZK', kind: 'plan', account: 'Langzeitkonto', night: 0),
  Dienstart(name: 'Mehrarbeitskonto', code: 'MAK', kind: 'plan', account: 'Mehrarbeitskonto', night: 0),
  krankheit,
];

/// Krankheit wirkt wie Urlaub (Gutschrift des Plan-Dienstes, nur an Diensttagen), ohne Abzug von einem Konto.
/// Nachtstunden des Plan-Dienstes zählen mit (wie beim Urlaub).
const krankheit = Dienstart(name: 'Krank', code: 'K', kind: 'plan', order: 100);

const defaultZyklus = <ZyklusTag>[
  ZyklusTag(1, 'Frühdienst 1', 'Frühdienst', 440),
  ZyklusTag(2, 'Frühdienst 2', 'Frühdienst', 440),
  ZyklusTag(3, 'Spätdienst 1', 'Spätdienst', 620),
  ZyklusTag(4, 'Spätdienst 2', 'Spätdienst', 560),
  ZyklusTag(5, 'Nachtdienst 1', 'Nachtdienst', 500),
  ZyklusTag(6, 'Nachtdienst 2', 'Nachtdienst', 500),
  ZyklusTag(7, 'Frei 1', 'Frei', 0),
  ZyklusTag(8, 'Frei 2', 'Frei', 0),
  ZyklusTag(9, 'Frei 3', 'Frei', 0),
  ZyklusTag(10, 'Frei 4', 'Frei', 0),
];

/// Feiertagsregel aus einem Eintrag.
HolidayRule holidayRuleOf(Entry e) {
  final d = _json(e.data);
  return HolidayRule(
    id: e.id,
    name: e.title,
    easter: d['easter'] == true,
    month: (_i(d['month']) ?? 1).clamp(1, 12),
    day: (_i(d['day']) ?? 1).clamp(1, 31),
    offset: _i(d['offset']) ?? 0,
    sollfrei: d['sollfrei'] != false,
    show: d['show'] != false,
    fromYear: _i(d['from']),
    toYear: _i(d['to']),
  );
}

Map<String, Object?> holidayData(HolidayRule r) => {
      'easter': r.easter,
      'month': r.month,
      'day': r.day,
      'offset': r.offset,
      'sollfrei': r.sollfrei,
      'show': r.show,
      'from': r.fromYear,
      'to': r.toYear,
    };

Map<String, Object?> dienstData(Dienstart d, int order) => {
      'code': d.code,
      'kind': d.kind,
      'min': d.minutes,
      'credit': d.credit,
      'account': d.account,
      'night': d.night,
      'order': order,
    };

/// Baut die Arbeitskonfiguration aus den Einträgen (Typen siehe [workTypes]).
WorkConfig buildWorkConfig(List<Entry> entries) {
  final dienste = <Dienstart>[];
  final zyklus = <ZyklusTag>[];
  final rhythms = <RhythmChange>[];
  final free = <FreeDay>[], ferien = <FreeDay>[];
  final transfers = <Transfer>[];
  final korrekturen = <Korrektur>[];
  final years = <int, YearConfig>{};
  var tagessoll = 480, refYear = defaultRefYear, refDay = defaultRefDay;
  var rules = const ZusRules();
  var tarif = const Tarifregeln();
  final feiertage = <HolidayRule>[];
  var feiertageEingerichtet = false;
  for (final e in entries) {
    if (e.deleted) continue;
    final d = _json(e.data);
    switch (e.type) {
      case dienstType:
        dienste.add(Dienstart(
          name: e.title,
          code: (d['code'] ?? '').toString(),
          kind: (d['kind'] ?? 'min').toString(),
          minutes: _i(d['min']) ?? 0,
          credit: _i(d['credit']) ?? 0,
          account: d['account'] as String?,
          night: _i(d['night']),
          order: _i(d['order']) ?? 0,
        ));
      case zyklusType:
        zyklus.add(ZyklusTag(_i(d['n']) ?? 0, e.title, (d['dienst'] ?? '').toString(), _i(d['min']) ?? 0));
      case rhythmusType:
        final from = dayOfIso(d['from'] as String?);
        final raw = d['tage'];
        if (from != null && raw is List && raw.isNotEmpty) {
          final tage = <ZyklusTag>[];
          for (var i = 0; i < raw.length; i++) {
            final t = raw[i] as Map;
            tage.add(ZyklusTag(i + 1, (t['label'] ?? 'Tag ${i + 1}').toString(), (t['dienst'] ?? '').toString(), _i(t['min']) ?? 0));
          }
          rhythms.add(RhythmChange(id: e.id, from: from, startDay: (_i(d['start']) ?? 1).clamp(1, tage.length), tage: tage, leapAdjust: d['leap'] == true));
        }
      case jahrType:
        final y = int.tryParse(e.title);
        if (y != null) {
          years[y] = YearConfig(
            startMin: _i(d['startMin']),
            restVJ: _i(d['restVJ']),
            zusVJ: _i(d['zusVJ']),
            jahr: _i(d['jahr']),
            zusAkt: _i(d['zusAkt']),
            azv: _i(d['azv']),
            lzk: _i(d['lzk']),
            mak: _i(d['mak']),
            stichMonat: _i(d['stichMonat']),
            grenze1: _i(d['grenze1']),
            grenze2: _i(d['grenze2']),
            zusAuto: d['zusAuto'] == true,
            zusCorr: _i(d['zusCorr']) ?? 0,
          );
        }
      case freeType:
      case ferienType:
        final a = dayOfIso(d['from'] as String?), b = dayOfIso(d['to'] as String?) ?? dayOfIso(d['from'] as String?);
        if (a != null && b != null) {
          (e.type == freeType ? free : ferien).add(FreeDay(e.title, a, b, sollfrei: d['sollfrei'] != false));
        }
      case zufType:
        final dt = dayOfIso(d['date'] as String?);
        if (dt != null) transfers.add(Transfer(dt, (d['konto'] ?? '').toString(), _i(d['min']) ?? 0, e.title));
      case korrType:
        final dt = dayOfIso(d['date'] as String?);
        final st = d['storno'];
        if (dt != null) {
          korrekturen.add(Korrektur(
            id: e.id,
            date: dt,
            konto: (d['konto'] ?? '').toString(),
            minutes: _i(d['min']) ?? 0,
            note: e.title,
            angelegt: d['angelegt']?.toString(),
            zeitnachweis: _i(d['zeitnachweis']),
            berechnet: _i(d['berechnet']),
            stornoAm: st is Map ? (st['am'] ?? '').toString() : null,
            stornoGrund: st is Map ? st['grund']?.toString() : null,
          ));
        }
      case feiertagType:
        if (e.id == feiertagMarker) {
          feiertageEingerichtet = true;
        } else {
          feiertage.add(holidayRuleOf(e));
        }
      case einstType:
        tagessoll = _i(d['tagessoll']) ?? tagessoll;
        refYear = _i(d['refYear']) ?? refYear;
        refDay = _i(d['refDay']) ?? refDay;
        rules = ZusRules(
          minNightMin: _i(d['zusMinNight']) ?? 2400,
          weeks: _i(d['zusWeeks']) ?? 5,
          monthsBase: _i(d['zusMonthsBase']) ?? 2,
          baseDays: (d['zusBaseDays'] as num?)?.toDouble() ?? 2,
          extraDays: (d['zusExtraDays'] as num?)?.toDouble() ?? 0.5,
          dayMin: _i(d['zusDayMin']) ?? 480,
        );
        const t0 = Tarifregeln();
        tarif = Tarifregeln(
          kontoCapOn: d['kontoCapOn'] != false,
          kontoCap: _i(d['kontoCap']) ?? t0.kontoCap,
          kontoCapFirst: _i(d['kontoCapFirst']) ?? t0.kontoCapFirst,
          kontoCapEvery: (_i(d['kontoCapEvery']) ?? t0.kontoCapEvery).clamp(1, 20),
          capMonth: (_i(d['capMonth']) ?? t0.capMonth).clamp(1, 12),
          capDay: (_i(d['capDay']) ?? t0.capDay).clamp(1, 31),
          azvVerfallAb: _i(d['azvVerfallAb']) ?? t0.azvVerfallAb,
          grenzeUrlaub: _i(d['grenzeUrlaub']) ?? t0.grenzeUrlaub,
          grenzeZus: _i(d['grenzeZus']) ?? t0.grenzeZus,
          zusMonatlichAb: _i(d['zusMonatlichAb']) ?? t0.zusMonatlichAb,
          zeitumstellungNacht: d['dstNacht'] == true,
        );
    }
  }
  dienste.sort((a, b) => a.order.compareTo(b.order));
  zyklus.sort((a, b) => a.n.compareTo(b.n));
  rhythms.sort((a, b) => a.from.compareTo(b.from));
  free.sort((a, b) => a.from.compareTo(b.from));
  ferien.sort((a, b) => a.from.compareTo(b.from));
  transfers.sort((a, b) => a.date.compareTo(b.date));
  korrekturen.sort((a, b) => '${a.date.toIso8601String()}${a.angelegt ?? ''}'.compareTo('${b.date.toIso8601String()}${b.angelegt ?? ''}'));
  return WorkConfig(
    tagessoll: tagessoll,
    dienste: dienste.isEmpty ? defaultDienste : dienste,
    zyklus: zyklus.length == 10 ? zyklus : defaultZyklus,
    refYear: refYear,
    refDay: refDay,
    rhythms: rhythms,
    freeDays: free,
    ferien: ferien,
    transfers: transfers,
    korrekturen: korrekturen,
    years: years,
    zusRules: rules,
    rules: tarif,
    holidays: feiertageEingerichtet ? HolidayCalendar(feiertage) : HolidayCalendar.standard(),
  );
}

Map<String, DayEntry> dayEntriesOf(List<WorkDay> rows) => {
      for (final r in rows)
        if (!r.deleted)
          r.date: DayEntry(r.date, change: r.change, planned: r.planned, hours: r.hours, night: r.nightMin, note: r.note),
    };

/// Lese- und Schreibzugriffe für den Bereich Arbeit.
extension ArbeitRepo on Repo {
  Stream<List<Entry>> watchWorkEntries() =>
      (db.select(db.entries)..where((t) => t.type.isIn(workTypes) & t.deleted.equals(false))).watch();

  Stream<List<WorkDay>> watchWorkDays() => (db.select(db.workDays)..where((t) => t.deleted.equals(false))).watch();

  /// Legt einen Eintrag mit fester Kennung an, wenn es ihn (auch gelöscht) noch nicht gibt.
  /// [vorgabe]: Standardwert mit Zeitstempel 0 anlegen, damit echte Daten aus einer
  /// Abgleich-Datei beim Einlesen immer gewinnen (auch auf einem frisch eingerichteten Gerät).
  Future<bool> ensureEntry(String id, String type, String title, Map<String, Object?> data, {bool vorgabe = false}) async {
    final ex = await db.customSelect('SELECT 1 FROM entries WHERE id = ?', variables: [Variable(id)]).get();
    if (ex.isNotEmpty) return false;
    final s = vorgabe ? 0 : await stamp();
    await db.into(db.entries).insert(EntriesCompanion.insert(
        id: id, updatedAt: s, updatedBy: deviceId, createdAt: s, type: type, title: title, data: Value(jsonEncode(data))));
    return true;
  }

  /// Daten eines Eintrags (leer, wenn es ihn nicht gibt).
  Future<Map<String, Object?>> entryData(String id) async {
    final ex = await (db.select(db.entries)..where((t) => t.id.equals(id))).getSingleOrNull();
    return ex == null ? {} : _json(ex.data);
  }

  /// Schreibt (oder überschreibt) einen Eintrag mit fester Kennung.
  Future<void> putEntry(String id, String type, String title, Map<String, Object?> data) async {
    final ex = await (db.select(db.entries)..where((t) => t.id.equals(id))).getSingleOrNull();
    final s = await stamp();
    if (ex == null) {
      await db.into(db.entries).insert(EntriesCompanion.insert(
          id: id, updatedAt: s, updatedBy: deviceId, createdAt: s, type: type, title: title, data: Value(jsonEncode(data))));
    } else {
      await (db.update(db.entries)..where((t) => t.id.equals(id))).write(EntriesCompanion(
          title: Value(title), data: Value(jsonEncode(data)), deleted: const Value(false),
          updatedAt: Value(s), updatedBy: Value(deviceId)));
    }
  }

  /// Standard-Dienstarten und Rhythmus anlegen (einmalig, mit festen Kennungen).
  Future<void> seedWork() async {
    final done = await db.customSelect("SELECT 1 FROM entries WHERE id = 'wk-einst'").get();
    if (done.isNotEmpty) return;
    for (var i = 0; i < defaultDienste.length; i++) {
      final d = defaultDienste[i];
      await ensureEntry('wk-dienst-${d.name}', dienstType, d.name, dienstData(d, i), vorgabe: true);
    }
    for (final z in defaultZyklus) {
      await ensureEntry('wk-zyklus-${z.n}', zyklusType, z.label, {'n': z.n, 'dienst': z.dienst, 'min': z.minutes}, vorgabe: true);
    }
    await ensureEntry('wk-einst', einstType, 'Einstellungen', {'tagessoll': 480, 'refYear': defaultRefYear, 'refDay': defaultRefDay}, vorgabe: true);
  }

  /// Ergänzt beim Start Dienstarten, die es in älteren Fassungen noch nicht gab (Krank).
  /// Legt nichts an, wenn es schon eine Dienstart „Krank“/„Krankheit“ gibt oder sie gelöscht wurde.
  Future<void> ensureWorkDefaults() async {
    final seeded = await db.customSelect("SELECT 1 FROM entries WHERE id = 'wk-einst'").get();
    if (seeded.isEmpty) return; // seedWork legt alles an
    // Feiertage: einmalig die Vorbelegung (bundesweite Feiertage, 24.12., 31.12.) als bearbeitbare Regeln anlegen.
    final eingerichtet = await db.customSelect('SELECT 1 FROM entries WHERE id = ?', variables: [Variable(feiertagMarker)]).get();
    if (eingerichtet.isEmpty) {
      for (final r in defaultHolidayRules) {
        await ensureEntry(r.id, feiertagType, r.name, holidayData(r), vorgabe: true);
      }
      await ensureEntry(feiertagMarker, feiertagType, 'Feiertage eingerichtet', {'marker': true}, vorgabe: true);
    }
    final byName = await db
        .customSelect("SELECT 1 FROM entries WHERE type = ? AND deleted = 0 AND lower(title) IN ('krank', 'krankheit')",
            variables: [Variable(dienstType)])
        .get();
    if (byName.isNotEmpty) return;
    final order = await db.customSelect(
        "SELECT COUNT(*) AS n FROM entries WHERE type = ? AND deleted = 0", variables: [Variable(dienstType)]).getSingle();
    await ensureEntry('wk-dienst-Krank', dienstType, krankheit.name, dienstData(krankheit, order.read<int>('n')), vorgabe: true);
  }

  /// Ändert, löscht oder ergänzt eine Feiertagsregel für [year].
  /// [old] = bisherige Regel (null = neu), [neu] = neue Fassung (null = löschen).
  /// [onlyThisYear]: nur [year] ändert sich, davor und danach gilt die alte Regel weiter.
  /// Sonst gilt die neue Fassung ab [year]; frühere Jahre bleiben unverändert (Soll und Stundenkonto früherer Jahre ändern sich nie).
  Future<void> saveHolidayRule(HolidayRule? old, HolidayRule? neu, int year, {required bool onlyThisYear}) async {
    final pieces = <HolidayRule>[];
    if (old != null) {
      if (old.fromYear == null || old.fromYear! < year) pieces.add(old.copyWith(toYear: year - 1));
      if (onlyThisYear && (old.toYear == null || old.toYear! > year)) pieces.add(old.copyWith(fromYear: year + 1));
    }
    if (neu != null) {
      pieces.add(neu.copyWith(fromYear: year, toYear: onlyThisYear ? year : old?.toYear, clearTo: !onlyThisYear && old?.toYear == null));
    }
    var reuse = old?.id;
    for (final r in pieces) {
      final id = reuse ?? 'ft-${newId()}';
      reuse = null;
      await putEntry(id, feiertagType, r.name, holidayData(r));
    }
    if (reuse != null) await softDelete(db.entries, reuse);
  }

  Future<void> saveWorkDay(String date,
      {String? change, String? planned, int? hours, int? night, String? note}) async {
    final id = 'wd-$date';
    final empty = change == null && planned == null && hours == null && night == null && (note ?? '').isEmpty;
    final ex = await (db.select(db.workDays)..where((t) => t.id.equals(id))).getSingleOrNull();
    final s = await stamp();
    if (empty) {
      if (ex != null && !ex.deleted) await softDelete(db.workDays, id);
      return;
    }
    final n = (note ?? '').isEmpty ? null : note;
    if (ex == null) {
      await db.into(db.workDays).insert(WorkDaysCompanion.insert(
          id: id, updatedAt: s, updatedBy: deviceId, createdAt: s, date: date,
          change: Value(change), planned: Value(planned), hours: Value(hours), nightMin: Value(night), note: Value(n)));
    } else {
      await (db.update(db.workDays)..where((t) => t.id.equals(id))).write(WorkDaysCompanion(
          change: Value(change), planned: Value(planned), hours: Value(hours), nightMin: Value(night), note: Value(n),
          deleted: const Value(false), updatedAt: Value(s), updatedBy: Value(deviceId)));
    }
  }

  /// Mehrere Tage gleichzeitig setzen (Zeitraum), vorhandene Stunden/Bemerkung bleiben.
  Future<void> saveWorkRange(List<String> dates, {String? change, String? planned, bool clearPlanned = false}) async {
    final existing = {
      for (final r in await (db.select(db.workDays)..where((t) => t.deleted.equals(false))).get()) r.date: r
    };
    for (final d in dates) {
      final e = existing[d];
      await saveWorkDay(d,
          change: change ?? e?.change, planned: clearPlanned ? null : (planned ?? e?.planned), hours: e?.hours, night: e?.nightMin, note: e?.note);
    }
  }
}
