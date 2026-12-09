import 'holidays.dart';
import 'dates.dart';

/// Rechenregeln Arbeit (wie in „Haushalt 2026 NEU“: Kalender, Urlaubskonto, Auswertung).
/// Alle Zeiten sind ganze Minuten.

String hhmm(int m, {bool sign = false}) {
  final neg = m < 0;
  final a = m.abs();
  final s = '${a ~/ 60}:${(a % 60).toString().padLeft(2, '0')}';
  return neg ? '-$s' : (sign && m > 0 ? '+$s' : s);
}

/// „8:45“, „8,75“ oder „8.75“ → Minuten, sonst null. Auch „-3:30“.
int? parseHhmm(String s) {
  var t = s.trim();
  if (t.isEmpty) return null;
  var neg = false;
  if (t.startsWith('-') || t.startsWith('−')) {
    neg = true;
    t = t.substring(1);
  } else if (t.startsWith('+')) {
    t = t.substring(1);
  }
  int? v;
  final m = RegExp(r'^(\d+):(\d{1,2})$').firstMatch(t);
  if (m != null) {
    v = int.parse(m[1]!) * 60 + int.parse(m[2]!);
  } else {
    final d = double.tryParse(t.replaceAll(',', '.'));
    if (d != null) v = (d * 60).round();
  }
  return v == null ? null : (neg ? -v : v);
}

String isoOfDay(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime? dayOfIso(String? s) => s == null || s.length < 10 ? null : DateTime.tryParse(s.substring(0, 10));

const accountNames = ['Urlaub', 'AZV', 'Langzeitkonto', 'Mehrarbeitskonto'];

/// Voreinstellung des Rhythmus-Ankers für neue Installationen: am 1. Januar [defaultRefYear]
/// gilt Tag [defaultRefDay] des 10-Tage-Rhythmus. Bestehende Daten speichern ihren Anker
/// in den Arbeits-Einstellungen und sind davon nicht betroffen.
const defaultRefYear = 2026;
const defaultRefDay = 1;

/// Eine Dienstart. [kind]: „min“ feste Stunden, „plan“ Gutschrift des Plan-Dienstes, „soll“ Tagessoll.
class Dienstart {
  const Dienstart({
    required this.name,
    this.code = '',
    this.kind = 'min',
    this.minutes = 0,
    this.credit = 0,
    this.account,
    this.night,
    this.order = 0,
  });
  final String name, code, kind;
  final int minutes, credit, order;
  final String? account; // Urlaub, AZV, Langzeitkonto, Mehrarbeitskonto
  final int? night; // Nachtminuten (20–6 Uhr); null = unbekannt (Flex)
}

class ZyklusTag {
  const ZyklusTag(this.n, this.label, this.dienst, this.minutes);
  final int n; // 1–10
  final String label, dienst;
  final int minutes;
}

/// Ein neuer Schichtrhythmus ab einem Stichtag (beliebige Länge).
/// Davor gilt der vorherige Rhythmus (zuletzt der 10-Tage-Rhythmus).
class RhythmChange {
  const RhythmChange({required this.id, required this.from, required this.startDay, required this.tage, this.leapAdjust = false});
  final String id;
  final DateTime from;

  /// Tag des Rhythmus (1 bis Länge), mit dem er am Stichtag beginnt.
  final int startDay;
  final List<ZyklusTag> tage;

  /// Schalttag-Ausgleich: Der 29.02. zählt im Rhythmus immer mit; in Jahren ohne
  /// 29.02. wird er übersprungen (wie beim bisherigen 10-Tage-Rhythmus).
  final bool leapAdjust;
  int get length => tage.length;

  /// Rhythmustag (1-basiert) eines Datums ab dem Stichtag.
  int dayOf(DateTime d) {
    var days = daysBetween(from, d);
    if (leapAdjust && days > 0) {
      final f = DateTime.utc(from.year, from.month, from.day), t = DateTime.utc(d.year, d.month, d.day);
      for (var y = from.year; y <= d.year; y++) {
        final leap = DateTime.utc(y, 3, 0).day == 29;
        final mar1 = DateTime.utc(y, 3, 1);
        if (!leap && mar1.isAfter(f) && !mar1.isAfter(t)) days++;
      }
    }
    return ((startDay - 1 + days) % length + length) % length + 1;
  }
}

class FreeDay {
  const FreeDay(this.name, this.from, this.to, {this.sollfrei = true});
  final String name;
  final DateTime from, to;
  final bool sollfrei;
  bool covers(DateTime d) => !d.isBefore(from) && !d.isAfter(to);
}

class Transfer {
  const Transfer(this.date, this.konto, this.minutes, this.note);
  final DateTime date;
  final String konto;
  final int minutes;
  final String note;
}

/// Eingaben je Jahr; fehlende Werte werden aus dem Vorjahr abgeleitet.
class YearConfig {
  const YearConfig({
    this.startMin,
    this.restVJ,
    this.zusVJ,
    this.jahr,
    this.zusAkt,
    this.azv,
    this.lzk,
    this.mak,
    this.stichMonat,
    this.grenze1,
    this.grenze2,
    this.zusAuto = false,
    this.zusCorr = 0,
  });
  final int? startMin, restVJ, zusVJ, jahr, zusAkt, azv, lzk, mak, stichMonat, grenze1, grenze2;
  final bool zusAuto;
  final int zusCorr;
}

/// Regelparameter für den Zusatzurlaub bei Wechselschicht.
class ZusRules {
  const ZusRules({
    this.minNightMin = 2400,
    this.weeks = 5,
    this.monthsBase = 2,
    this.baseDays = 2,
    this.extraDays = 0.5,
    this.dayMin = 480,
  });
  final int minNightMin, weeks, monthsBase, dayMin;
  final double baseDays, extraDays;
}

/// Einstellbare Regeln aus dem Tarifvertrag (Stundenkonto-Kappung, AZV-Verfall, Voreinstellung Urlaubsgrenzen).
class Tarifregeln {
  const Tarifregeln({
    this.kontoCapOn = true,
    this.kontoCap = 6000,
    this.kontoCapFirst = 2027,
    this.kontoCapEvery = 2,
    this.capMonth = 12,
    this.capDay = 31,
    this.azvVerfallAb = 2026,
    this.grenzeUrlaub = 14400,
    this.grenzeZus = 2640,
    this.zusMonatlichAb = 2027,
  });

  /// Kappung des Stundenkontos am Stichtag: Grenze in Minuten (Standard 100:00),
  /// erstmals im Jahr [kontoCapFirst], danach alle [kontoCapEvery] Jahre (2 = ungerade Jahre ab 2027).
  final bool kontoCapOn;
  final int kontoCap, kontoCapFirst, kontoCapEvery, capMonth, capDay;

  /// AZV-Rest verfällt zum 31.12. ab diesem Jahr (erstes betroffenes Jahresende).
  final int azvVerfallAb;

  /// Voreinstellung der Urlaubs-Verfallgrenzen, wenn in keinem Jahr etwas eingetragen ist.
  final int grenzeUrlaub, grenzeZus;

  /// Zusatzurlaub wird ab diesem Jahr monatlich gutgeschrieben (0 = aus, Jahreswert wie bisher).
  final int zusMonatlichAb;
  bool zusMonthly(int year) => zusMonatlichAb > 0 && year >= zusMonatlichAb;

  bool capApplies(int year) =>
      kontoCapOn && year >= kontoCapFirst && (kontoCapEvery <= 1 || (year - kontoCapFirst) % kontoCapEvery == 0);
  DateTime capDate(int year) => DateTime(year, capMonth, capDay);
}

class DayEntry {
  const DayEntry(this.date, {this.change, this.planned, this.hours, this.night, this.note});
  final String date;
  final String? change, planned, note;
  final int? hours, night;
}

class WorkConfig {
  WorkConfig({
    this.tagessoll = 480,
    required this.dienste,
    required this.zyklus,
    this.refYear = defaultRefYear,
    this.refDay = defaultRefDay,
    this.rhythms = const [],
    this.freeDays = const [],
    this.ferien = const [],
    this.transfers = const [],
    this.years = const {},
    this.zusRules = const ZusRules(),
    this.rules = const Tarifregeln(),
    HolidayCalendar? holidays,
  })  : holidays = holidays ?? HolidayCalendar.standard(),
        _byName = {for (final d in dienste) d.name: d};

  final int tagessoll, refYear, refDay;
  final List<Dienstart> dienste;
  final List<ZyklusTag> zyklus; // 10 Einträge
  final List<RhythmChange> rhythms; // nach Stichtag sortiert
  final List<FreeDay> freeDays, ferien;
  final List<Transfer> transfers;
  final Map<int, YearConfig> years;
  final ZusRules zusRules;
  final Tarifregeln rules;
  final HolidayCalendar holidays;
  final Map<String, Dienstart> _byName;

  Dienstart? dienst(String? name) => name == null ? null : _byName[name];

  /// Zyklustag (1–10) am 1. Januar: Der Zyklus zählt je Jahr 366 Tage.
  int startDay(int year) => ((refDay - 1 + 366 * (year - refYear)) % 10) + 1;

  /// Zyklustag eines Datums (der 29.02. zählt immer mit).
  int cycleDay(DateTime d) {
    final idx = daysBetween(DateTime(d.year, 1, 1), d);
    final leap = DateTime(d.year, 3, 0).day == 29;
    final skip = !leap && !d.isBefore(DateTime(d.year, 3, 1)) ? 1 : 0;
    return ((startDay(d.year) - 1 + idx + skip) % 10) + 1;
  }

  /// Der ab [d] geltende neue Rhythmus, null = noch der alte 10-Tage-Rhythmus.
  RhythmChange? rhythmFor(DateTime d) {
    RhythmChange? r;
    final day = DateTime(d.year, d.month, d.day);
    for (final x in rhythms) {
      if (!x.from.isAfter(day)) r = x;
    }
    return r;
  }

  /// Plan-Tag, Nummer im Rhythmus und Länge des Rhythmus.
  ({ZyklusTag tag, int day, int length}) cycleInfo(DateTime d) {
    final r = rhythmFor(d);
    if (r != null) {
      final n = r.dayOf(d);
      return (tag: r.tage[n - 1], day: n, length: r.length);
    }
    final n = cycleDay(d);
    return (tag: zyklus[(n - 1).clamp(0, zyklus.length - 1)], day: n, length: zyklus.length);
  }

  ZyklusTag plan(DateTime d) => cycleInfo(d).tag;

  /// Name des Feiertags, auch 24./31.12. (Soll-frei) und eigene freie Tage.
  String? holidayName(DateTime d) {
    final h = holidays.ruleOn(d);
    if (h != null) return h.name;
    for (final f in freeDays) {
      if (f.covers(d)) return f.name;
    }
    return null;
  }

  bool sollFrei(DateTime d) {
    if (holidays.ruleOn(d)?.sollfrei ?? false) return true;
    return freeDays.any((f) => f.sollfrei && f.covers(d));
  }

  String? ferienName(DateTime d) {
    for (final f in ferien) {
      if (f.covers(d)) return f.name;
    }
    return null;
  }

  int get firstConfiguredYear => years.isEmpty ? 0 : years.keys.reduce((a, b) => a < b ? a : b);
}

/// Berechneter Tag.
class DayCalc {
  DayCalc({
    required this.date,
    required this.entry,
    required this.plan,
    required this.holiday,
    required this.soll,
    required this.dienst,
    required this.std,
    required this.ist,
    required this.bucket,
    required this.bucketMin,
    required this.plannedBucket,
    required this.plannedMin,
    required this.night,
  });
  final DateTime date;
  final DayEntry? entry;
  final ZyklusTag plan;
  final String? holiday;
  final int soll;
  final String dienst;
  final int std; // Std. Plan
  final int ist;
  final String? bucket; // genommen: Urlaub, AZV, …
  final int bucketMin;
  final String? plannedBucket; // geplant (nur ohne Änderung)
  final int plannedMin;
  final int night;
  bool get isWorkDay => ist > 0 && bucket == null;
  bool get changed => entry?.change != null;
}

int _clampMin(int a, int b) => a < b ? a : b;
int _maxMin(int a, int b) => a > b ? a : b;

DayCalc calcDay(WorkConfig c, DateTime d, DayEntry? e) {
  final z = c.plan(d);
  final wd = d.weekday;
  final soll = (wd <= 5 && !c.sollFrei(d)) ? c.tagessoll : 0;
  int stdOf(Dienstart? da, {required String? planDienst}) {
    if (da == null) return 0;
    if (da.kind == 'plan') return c.dienst(planDienst)?.credit ?? 0;
    if (da.kind == 'soll') return soll;
    return da.minutes;
  }

  final change = e?.change;
  final dienst = change ?? z.dienst;
  final std = change != null ? stdOf(c.dienst(change), planDienst: z.dienst) : z.minutes;
  final ist = e?.hours ?? std;
  final acc = c.dienst(dienst)?.account;
  final planned = e?.planned;
  String? pBucket;
  var pMin = 0;
  if (planned != null && change == null) {
    final pa = c.dienst(planned);
    pBucket = pa?.account;
    if (pBucket != null) pMin = stdOf(pa, planDienst: z.dienst);
  }
  var night = e?.night;
  night ??= _maxMin(c.dienst(z.dienst)?.night ?? 0, change == null ? 0 : (c.dienst(change)?.night ?? 0));
  return DayCalc(
    date: d,
    entry: e,
    plan: z,
    holiday: c.holidayName(d),
    soll: soll,
    dienst: dienst,
    std: std,
    ist: ist,
    bucket: acc,
    bucketMin: acc != null ? ist : 0,
    plannedBucket: pBucket,
    plannedMin: pMin,
    night: night,
  );
}

class UrlaubMonth {
  int take = 0, fRest = 0, fZusVJ = 0, fJahr = 0, fZus = 0, over = 0, verfallRest = 0, verfallZus = 0, verfallZusAkt = 0;
  int standRest = 0, standZusVJ = 0, standJahr = 0, standZus = 0;
  /// Alles, was zum Stichtag verfällt (Urlaub, Zusatz Vorjahr, Zusatz aktuell).
  int gutschrift = 0; // Zusatzurlaub, der zum Monatsersten gutgeschrieben wurde (nur bei monatlicher Gutschrift)
  int get verfall => verfallRest + verfallZus + verfallZusAkt;
  int get total => standRest + standZusVJ + standJahr + standZus;
}

class MonthRow {
  int sollDays = 0, soll = 0, ist = 0, workDays = 0, urlaub = 0, urlaubPlan = 0, zuf = 0, night = 0;
  int carry = 0; // Übertrag Vormonat
  int kappung = 0; // Verfall durch Kappung des Stundenkontos am Stichtag
  int get saldo => ist - soll - zuf;
  int get konto => carry + saldo - kappung;

  /// Stand zum Monatsbeginn nach Abzug des vollen Monatssolls.
  int get startNachSoll => carry - soll;
  final counts = <String, int>{};
}

class YearValues {
  YearValues({
    required this.startMin,
    required this.restVJ,
    required this.zusVJ,
    required this.jahr,
    required this.zusAkt,
    required this.azv,
    required this.lzk,
    required this.mak,
    required this.stichMonat,
    required this.grenze1,
    required this.grenze2,
  });
  final int startMin, restVJ, zusVJ, jahr, zusAkt, azv, lzk, mak, stichMonat, grenze1, grenze2;
}

class AccountStand {
  AccountStand(this.name, this.start);
  final String name;
  final int start;
  int taken = 0, planned = 0, transfers = 0;
  int get standIst => start + transfers - taken;
  int get standPlan => start + transfers - taken - planned;
}

class YearResult {
  YearResult(this.year, this.values, this.days, this.months, this.urlaubIst, this.urlaubPlan, this.accounts,
      this.zusAutoValue, this.zusAutoMonthNight, this.zusAutoClaim,
      {this.kappung = 0, this.kappungDate, this.kontoVorKappung = 0, this.azvVerfall = 0, this.zusMonthly = false, this.zusEarned = const []});
  final int year;
  final YearValues values;
  final List<DayCalc> days;
  final List<MonthRow> months;
  final List<UrlaubMonth> urlaubIst, urlaubPlan;
  final Map<String, AccountStand> accounts;
  final int zusAutoValue;
  final List<int> zusAutoMonthNight, zusAutoClaim;

  /// Kappung des Stundenkontos: verfallene Minuten, Stichtag und Stand davor (0 = nicht betroffen).
  final int kappung, kontoVorKappung;
  final DateTime? kappungDate;

  /// AZV-Rest, der zum 31.12. verfällt.
  final int azvVerfall;

  /// Monatliche Gutschrift Zusatzurlaub: im Monat verdiente Minuten, gebucht zum 1. des Folgemonats (Dezember: 1. Januar).
  final bool zusMonthly;
  final List<int> zusEarned;

  int get sollTotal => months.fold(0, (a, m) => a + m.soll);
  int get istTotal => months.fold(0, (a, m) => a + m.ist);
  int get sollDaysTotal => months.fold(0, (a, m) => a + m.sollDays);
  int get zufTotal => months.fold(0, (a, m) => a + m.zuf);
  int get saldoYear => istTotal - sollTotal - zufTotal;
  int get kontoEnd => months.last.konto;
  int get urlaubTaken => months.fold(0, (a, m) => a + m.urlaub);
  int get urlaubPlanned => months.fold(0, (a, m) => a + m.urlaubPlan);
  int get urlaubStartTotal => values.restVJ + values.zusVJ + values.jahr + values.zusAkt;
}

/// Rechnet ein Jahr nach dem anderen und leitet fehlende Anfangswerte aus dem Vorjahr ab.
class WorkCalc {
  WorkCalc(this.config, this.entries);
  final WorkConfig config;
  final Map<String, DayEntry> entries;
  final _years = <int, YearResult>{};

  YearResult year(int y) => _years.putIfAbsent(y, () => _compute(y));

  YearValues _values(int y, {int? zusOverride}) {
    final cfg = config.years[y] ?? const YearConfig();
    final first = config.firstConfiguredYear;
    final canDerive = first != 0 && y > first;
    YearResult? prev;
    YearConfig? prevCfg;
    if (canDerive) {
      prev = year(y - 1);
      prevCfg = config.years[y - 1];
    }
    int latest(int? Function(YearConfig) get) {
      for (var k = y - 1; k >= first && first != 0; k--) {
        final v = config.years[k] == null ? null : get(config.years[k]!);
        if (v != null) return v;
      }
      return 0;
    }

    int grenze(int? Function(YearConfig) get, int fallback) {
      for (var k = y; k >= first && first != 0; k--) {
        final v = config.years[k] == null ? null : get(config.years[k]!);
        if (v != null) return v;
      }
      return fallback;
    }

    final pl = prev?.urlaubIst.last;
    // AZV-Rest verfällt zum 31.12.: Das Folgejahr beginnt dann bei 0, außer es ist ein Anfangsbestand eingetragen.
    final azvCarry = (prev != null && (y - 1) >= config.rules.azvVerfallAb) ? 0 : (prev?.accounts['AZV']?.standIst ?? 0);
    return YearValues(
      startMin: cfg.startMin ?? (prev?.kontoEnd ?? 0),
      restVJ: cfg.restVJ ?? (pl == null ? 0 : pl.standRest + pl.standJahr),
      zusVJ: cfg.zusVJ ?? (pl == null ? 0 : pl.standZusVJ + pl.standZus),
      jahr: cfg.jahr ?? (prev?.values.jahr ?? 0),
      zusAkt: config.rules.zusMonthly(y)
          // Monatliche Gutschrift: Start = Dezember-Gutschrift des Vorjahres (nur wenn das Vorjahr schon monatlich rechnet) + Korrektur.
          ? _maxMin(0, (cfg.zusAkt ?? ((prev != null && prev.zusMonthly) ? prev.zusEarned[11] : 0)) + cfg.zusCorr)
          : (zusOverride ?? cfg.zusAkt ?? (prevCfg?.zusAkt ?? prev?.values.zusAkt ?? 0)),
      azv: cfg.azv ?? azvCarry,
      lzk: cfg.lzk ?? (prev?.accounts['Langzeitkonto']?.standIst ?? 0),
      mak: cfg.mak ?? (prev?.accounts['Mehrarbeitskonto']?.standIst ?? 0),
      stichMonat: cfg.stichMonat ?? (latest((c) => c.stichMonat) == 0 ? 10 : latest((c) => c.stichMonat)),
      grenze1: grenze((c) => c.grenze1, config.rules.grenzeUrlaub),
      grenze2: grenze((c) => c.grenze2, config.rules.grenzeZus),
    );
  }

  List<UrlaubMonth> _urlaub(YearValues v, List<int> take, [List<int>? posted]) {
    var rest = v.restVJ, zusVJ = v.zusVJ, jahr = v.jahr, zus = v.zusAkt;
    final out = <UrlaubMonth>[];
    for (var m = 1; m <= 12; m++) {
      final t = take[m - 1];
      final u = UrlaubMonth()..take = t;
      // Gutschrift zum Monatsersten (erst ab diesem Tag nutzbar)
      final g = posted == null ? 0 : posted[m - 1];
      zus += g;
      u.gutschrift = g;
      u.fRest = _clampMin(rest, t);
      u.fZusVJ = _clampMin(zusVJ, t - u.fRest);
      u.fJahr = _clampMin(jahr, t - u.fRest - u.fZusVJ);
      u.fZus = _clampMin(zus, t - u.fRest - u.fZusVJ - u.fJahr);
      u.over = _maxMin(0, t - u.fRest - u.fZusVJ - u.fJahr - u.fZus);
      if (m == v.stichMonat) {
        u.verfallRest = _clampMin(rest - u.fRest, _maxMin(0, (rest - u.fRest) + (jahr - u.fJahr) - v.grenze1));
        // Zusatzurlaub: Summe aus Rest Vorjahr und aktuell wird gekappt, zuerst der Rest Vorjahr.
        final zusOver = _maxMin(0, (zusVJ - u.fZusVJ) + (zus - u.fZus) - v.grenze2);
        u.verfallZus = _clampMin(zusVJ - u.fZusVJ, zusOver);
        u.verfallZusAkt = _clampMin(zus - u.fZus, zusOver - u.verfallZus);
      }
      rest = rest - u.fRest - u.verfallRest;
      zusVJ = zusVJ - u.fZusVJ - u.verfallZus;
      jahr = jahr - u.fJahr;
      zus = zus - u.fZus - u.verfallZusAkt;
      u.standRest = rest;
      u.standZusVJ = zusVJ;
      u.standJahr = jahr;
      u.standZus = zus;
      out.add(u);
    }
    return out;
  }

  YearResult _compute(int y) {
    final cfg = config.years[y] ?? const YearConfig();
    var v = _values(y);
    final days = <DayCalc>[];
    final last = DateTime(y, 12, 31);
    for (var d = DateTime(y, 1, 1); !d.isAfter(last); d = DateTime(d.year, d.month, d.day + 1)) {
      days.add(calcDay(config, d, entries[isoOfDay(d)]));
    }
    final months = List.generate(12, (_) => MonthRow());
    final taken = List.filled(12, 0), planned = List.filled(12, 0);
    final accounts = {
      'AZV': AccountStand('AZV', v.azv),
      'Langzeitkonto': AccountStand('Langzeitkonto', v.lzk),
      'Mehrarbeitskonto': AccountStand('Mehrarbeitskonto', v.mak),
    };
    final nightM = List.filled(12, 0);
    for (final d in days) {
      final m = d.date.month - 1;
      final r = months[m];
      if (d.soll > 0) r.sollDays++;
      r.soll += d.soll;
      r.ist += d.ist;
      if (d.ist > 0) r.workDays++;
      r.counts[d.dienst] = (r.counts[d.dienst] ?? 0) + 1;
      nightM[m] += d.night;
      if (d.bucket == 'Urlaub') {
        r.urlaub += d.bucketMin;
        taken[m] += d.bucketMin;
      }
      if (d.plannedBucket == 'Urlaub') {
        r.urlaubPlan += d.plannedMin;
        planned[m] += d.plannedMin;
      }
      final a = accounts[d.bucket];
      if (a != null) a.taken += d.bucketMin;
      final pa = accounts[d.plannedBucket];
      if (pa != null) pa.planned += d.plannedMin;
    }
    for (final t in config.transfers) {
      if (t.date.year != y) continue;
      months[t.date.month - 1].zuf += t.minutes;
      accounts[t.konto]?.transfers += t.minutes;
    }
    // Zusatzurlaub aus Nachtstunden
    final rules = config.zusRules;
    final claim = List.filled(12, 0);
    var fulfilled = 0;
    for (var m = 0; m < 12; m++) {
      final dim = DateTime(y, m + 2, 0).day;
      final minReq = (rules.minNightMin * dim / (7 * rules.weeks)).round();
      if (nightM[m] >= minReq) fulfilled++;
      claim[m] = fulfilled >= rules.monthsBase
          ? ((rules.baseDays + (fulfilled - rules.monthsBase) * rules.extraDays) * rules.dayMin).round()
          : 0;
    }
    final stich = v.stichMonat;
    final prevClaim = stich > 1 ? claim[stich - 2] : 0;
    final zusAuto = _maxMin(0, prevClaim + cfg.zusCorr);
    if (cfg.zusAuto && !config.rules.zusMonthly(y)) v = _values(y, zusOverride: zusAuto);

    // Kappung des Stundenkontos am Stichtag (z. B. 100 Std. am 31.12. in ungeraden Jahren).
    var kappung = 0, vor = 0;
    DateTime? kDate;
    final rl = config.rules;
    if (rl.capApplies(y)) {
      kDate = rl.capDate(y);
      var k = v.startMin;
      for (final d in days) {
        if (d.date.isAfter(kDate)) break;
        k += d.ist - d.soll;
      }
      for (final t in config.transfers) {
        if (t.date.year == y && !t.date.isAfter(kDate)) k -= t.minutes;
      }
      vor = k;
      kappung = _maxMin(0, k - rl.kontoCap);
      if (kappung > 0) months[kDate.month - 1].kappung = kappung;
    }
    var carry = v.startMin;
    for (final r in months) {
      r.carry = carry;
      carry = r.konto;
    }
    final azvEnd = accounts['AZV']!.standIst;
    final monthly = config.rules.zusMonthly(y);
    final earned = [for (var m = 0; m < 12; m++) claim[m] - (m > 0 ? claim[m - 1] : 0)];
    // Gutschrift des Vormonats kommt zum Monatsersten; im Januar steckt die Dezember-Gutschrift des Vorjahres schon im Startwert.
    final posted = monthly ? [for (var m = 0; m < 12; m++) m == 0 ? 0 : earned[m - 1]] : null;
    return YearResult(y, v, days, months, _urlaub(v, taken, posted), _urlaub(v, [for (var i = 0; i < 12; i++) taken[i] + planned[i]], posted),
        accounts, zusAuto, nightM, claim,
        kappung: kappung,
        kappungDate: kDate,
        kontoVorKappung: vor,
        azvVerfall: y >= rl.azvVerfallAb ? _maxMin(0, azvEnd) : 0,
        zusMonthly: monthly,
        zusEarned: earned);
  }
}
