import 'package:intl/intl.dart';

import '../data/db.dart';
import '../export/report_doc.dart';
import 'car.dart';
import 'finance.dart';
import 'medical.dart';
import 'sport.dart';
import 'work.dart';
import 'dates.dart';

/// Inhalte der Auswertungen (Monatsdruck, Jahresübersicht, Vorjahresvergleich, Jahreswechsel).
/// Alles hier ist reine Rechnung ohne Oberfläche; daraus entstehen PDF und Excel-Datei.

const monthLong = [
  'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember'
];
const _wd = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

int isoWeek(DateTime d) => isoWeekOf(d);

/// Hintergrundfarbe (ARGB) für eine Dienstart; null = keine.
int? dienstFill(String name) {
  if (name.startsWith('Frühdienst')) return 0xFFFFF2B8;
  if (name.startsWith('Spätdienst')) return 0xFFFBD5B0;
  if (name.startsWith('Nachtdienst')) return 0xFFC9D6F2;
  if (name == 'Urlaub') return 0xFFCDE8C4;
  if (name == 'Frei') return null;
  return 0xFFE6E0F0;
}

String _dmy(DateTime d) => '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
String _iso(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

// ============================================================================ Monatsdruck

/// [sportLabels]: Datum (JJJJ-MM-TT) → Text für die Spalte „Sport“ (z. B. „Lauf 8,2 km“).
ReportDoc monthReport(YearResult y, WorkConfig cfg, int month, {Map<String, String> sportLabels = const {}}) {
  final days = y.days.where((d) => d.date.month == month).toList();
  final m = y.months[month - 1];
  final rows = <List<String>>[];
  final fills = <List<int?>>[];
  var sportDays = 0;
  for (final d in days) {
    final iso = _iso(d.date);
    final labels = <String>[
      if (d.dienst == 'Dienstsport') 'Dienstsport',
      if (sportLabels[iso] != null) sportLabels[iso]!,
    ];
    if (sportLabels[iso] != null) sportDays++;
    final hol = [d.holiday, cfg.ferienName(d.date)].whereType<String>().join(' / ');
    rows.add([
      _dmy(d.date), _wd[d.date.weekday - 1], '${isoWeek(d.date)}', hol, d.dienst, hhmm(d.ist), labels.join(', '), d.entry?.note ?? '',
    ]);
    final bg = d.holiday != null ? 0xFFFFC7CE : (d.date.weekday >= 6 ? 0xFFEFEFEF : null);
    fills.add([bg, bg, bg, bg, dienstFill(d.dienst), dienstFill(d.dienst), null, null]);
  }
  final summary = ReportTable(
    columns: const ['Posten', 'Wert', 'Dienste', 'Anzahl'],
    rows: [
      ['Soll im Monat', hhmm(m.soll), 'Frühdienste', '${m.counts['Frühdienst'] ?? 0}'],
      ['Ist im Monat', hhmm(m.ist), 'Spätdienste', '${m.counts['Spätdienst'] ?? 0}'],
      ['Mehr-/Minderstunden', hhmm(m.ist - m.soll, sign: true), 'Nachtdienste', '${m.counts['Nachtdienst'] ?? 0}'],
      ['Konto Monatsende', hhmm(m.konto, sign: true), 'Sporttage', '$sportDays'],
      ['Urlaub genommen', hhmm(m.urlaub), 'Diensttage', '${m.workDays}'],
    ],
    rightAligned: const {1, 3},
  );
  return ReportDoc(
    title: 'Monatsansicht ${monthLong[month - 1]} ${y.year}',
    fileBase: 'Monatsansicht-${y.year}-${month.toString().padLeft(2, '0')}',
    blocks: [
      ReportBlock(
        table: ReportTable(
          columns: const ['Datum', 'Tag', 'KW', 'Feiertag / Ferien', 'Dienst', 'Std.', 'Sport', 'Bemerkungen'],
          rows: rows,
          fills: fills,
          widths: const [1.3, 0.6, 0.6, 2, 1.8, 0.8, 1.8, 2.2],
          rightAligned: const {5},
        ),
      ),
      ReportBlock(table: summary),
    ],
  );
}

// ============================================================================ Jahresübersicht

ReportDoc yearReport(YearResult y, WorkConfig cfg, {bool withSport = false, Set<String> sportDays = const {}}) {
  final rows = <List<String>>[];
  final fills = <List<int?>>[];
  for (var d = 1; d <= 31; d++) {
    final row = <String>[];
    final fr = <int?>[];
    for (var m = 1; m <= 12; m++) {
      final dim = DateTime(y.year, m + 1, 0).day;
      if (d > dim) {
        row.addAll(['', '', '']);
        fr.addAll([null, null, null]);
        continue;
      }
      final c = y.days[daysBetween(DateTime(y.year, 1, 1), DateTime(y.year, m, d))];
      final code = cfg.dienst(c.dienst)?.code ?? c.dienst;
      final sport = withSport && (sportDays.contains(_iso(c.date)) || c.dienst == 'Dienstsport') ? ' •' : '';
      row.addAll(['$d ${_wd[c.date.weekday - 1]}', '${code.isEmpty ? '–' : code}$sport', c.ist > 0 ? hhmm(c.ist) : '']);
      final bg = c.holiday != null ? 0xFFFFC7CE : (c.date.weekday >= 6 ? 0xFFEFEFEF : null);
      fr.addAll([bg, dienstFill(c.dienst), dienstFill(c.dienst)]);
    }
    rows.add(row);
    fills.add(fr);
  }
  final legend = <String>[];
  final items = [for (final a in cfg.dienste) '${a.code.isEmpty ? '–' : a.code} = ${a.name}'];
  for (var i = 0; i < items.length; i += 6) {
    legend.add(items.skip(i).take(6).join('    '));
  }
  if (withSport) legend.add('• = Sport an diesem Tag');
  return ReportDoc(
    title: 'Jahresübersicht ${y.year}',
    subtitle: 'Soll ${hhmm(y.sollTotal)} · Ist ${hhmm(y.istTotal)} · Mehr/Minder ${hhmm(y.istTotal - y.sollTotal, sign: true)} · '
        'Konto Jahresende ${hhmm(y.kontoEnd, sign: true)}',
    fileBase: 'Jahresuebersicht-${y.year}',
    landscape: true,
    blocks: [
      ReportBlock(
        table: ReportTable(
          columns: [for (var m = 0; m < 12; m++) ...[monthLong[m].substring(0, 3), 'Dienst', 'Std.']],
          rows: rows,
          fills: fills,
          widths: [for (var m = 0; m < 12; m++) ...const [1.25, 1.1, 1.15]],
          dense: true,
        ),
      ),
      ReportBlock(lines: legend),
    ],
  );
}

// ============================================================================ Vorjahresvergleich

enum CmpKind { min, eur, count, num1, pct }

class CmpDef {
  const CmpDef(this.section, this.key, this.label, this.kind, this.dir);
  final String section, key, label;
  final CmpKind kind;

  /// 1 = höher ist besser, −1 = niedriger ist besser, 0 = neutral.
  final int dir;
}

const compareDefs = <CmpDef>[
  CmpDef('Arbeitszeit', 'work.soll', 'Soll (Std)', CmpKind.min, 0),
  CmpDef('Arbeitszeit', 'work.ist', 'Ist (Std)', CmpKind.min, 0),
  CmpDef('Arbeitszeit', 'work.saldo', 'Mehr-/Minderstunden im Jahr', CmpKind.min, 1),
  CmpDef('Arbeitszeit', 'work.konto', 'Stundenkonto Jahresende', CmpKind.min, 1),
  CmpDef('Arbeitszeit', 'work.tage', 'Diensttage', CmpKind.count, 0),
  CmpDef('Arbeitszeit', 'work.frueh', 'Frühdienste', CmpKind.count, 0),
  CmpDef('Arbeitszeit', 'work.spaet', 'Spätdienste', CmpKind.count, 0),
  CmpDef('Arbeitszeit', 'work.nacht', 'Nachtdienste', CmpKind.count, 0),
  CmpDef('Arbeitszeit', 'work.urlaub', 'Urlaub genommen (Std)', CmpKind.min, 0),
  CmpDef('Arbeitszeit', 'work.urlaubStand', 'Urlaub Stand Dezember (Std)', CmpKind.min, 0),
  CmpDef('Finanzen', 'fin.income', 'Einnahmen', CmpKind.eur, 1),
  CmpDef('Finanzen', 'fin.expenses', 'Ausgaben gesamt (ohne Umbuchungen)', CmpKind.eur, -1),
  CmpDef('Finanzen', 'fin.surplus', 'Saldo', CmpKind.eur, 1),
  CmpDef('Finanzen', 'fin.rate', 'Sparquote', CmpKind.pct, 1),
  CmpDef('Sport', 'sport.units', 'Einheiten gesamt', CmpKind.count, 1),
  CmpDef('Sport', 'sport.hours', 'Trainingsstunden (ohne Kraft)', CmpKind.min, 1),
  CmpDef('Sport', 'sport.days', 'Sporttage', CmpKind.count, 1),
  CmpDef('Sport', 'sport.runs', 'Läufe', CmpKind.count, 1),
  CmpDef('Sport', 'sport.km', 'Lauf-Kilometer', CmpKind.num1, 1),
  CmpDef('Sport', 'sport.kraftDays', 'Krafttrainings-Tage', CmpKind.count, 1),
  CmpDef('Sport', 'sport.sets', 'Sätze (Kraft)', CmpKind.count, 1),
  CmpDef('Sport', 'sport.volume', 'Volumen Kraft (kg)', CmpKind.count, 1),
  CmpDef('Sport', 'sport.rides', 'Reit-Einheiten', CmpKind.count, 1),
  CmpDef('Sport', 'sport.rideHours', 'Reit-Stunden', CmpKind.min, 1),
  CmpDef('Sport', 'sport.rideCost', 'Reitkosten', CmpKind.eur, 0),
  CmpDef('Sport', 'sport.others', 'Einheiten Anderer Sport', CmpKind.count, 1),
  CmpDef('PKW und Arzt', 'car.cost', 'PKW-Kosten im Jahr', CmpKind.eur, -1),
  CmpDef('PKW und Arzt', 'car.km', 'PKW gefahrene Kilometer', CmpKind.count, 0),
  CmpDef('PKW und Arzt', 'med.bills', 'Arzt: Rechnungen im Rechnungsjahr', CmpKind.eur, -1),
  CmpDef('PKW und Arzt', 'med.refund', 'Arzt: Erstattung gesamt', CmpKind.eur, 1),
  CmpDef('PKW und Arzt', 'med.own', 'Arzt: Eigenanteil', CmpKind.eur, -1),
];

Map<String, double> workFigures(YearResult y) => {
      'work.soll': y.sollTotal.toDouble(),
      'work.ist': y.istTotal.toDouble(),
      'work.saldo': y.saldoYear.toDouble(),
      'work.konto': y.kontoEnd.toDouble(),
      'work.tage': y.months.fold<int>(0, (a, m) => a + m.workDays).toDouble(),
      'work.frueh': y.months.fold<int>(0, (a, m) => a + (m.counts['Frühdienst'] ?? 0)).toDouble(),
      'work.spaet': y.months.fold<int>(0, (a, m) => a + (m.counts['Spätdienst'] ?? 0)).toDouble(),
      'work.nacht': y.months.fold<int>(0, (a, m) => a + (m.counts['Nachtdienst'] ?? 0)).toDouble(),
      'work.urlaub': y.urlaubTaken.toDouble(),
      'work.urlaubStand': y.urlaubIst.last.total.toDouble(),
    };

Map<String, double> sportFigures(SportYear s) => {
      'sport.units': s.units.toDouble(),
      'sport.hours': (s.seconds / 60).roundToDouble(),
      'sport.days': s.sportDays.toDouble(),
      'sport.runs': s.runs.toDouble(),
      'sport.km': s.runKm,
      'sport.kraftDays': s.kraftDays.toDouble(),
      'sport.sets': s.sets.toDouble(),
      'sport.volume': s.volume.roundToDouble(),
      'sport.rides': s.rides.toDouble(),
      'sport.rideHours': s.rideMin.toDouble(),
      'sport.rideCost': s.rideCost,
      'sport.others': s.others.toDouble(),
    };

Map<String, double> financeFigures(FinSummary f) => {
      'fin.income': f.income,
      'fin.expenses': f.expenses,
      'fin.surplus': f.surplus,
      if (f.savingsRate != null) 'fin.rate': f.savingsRate!,
      for (final e in f.expensesByCat.entries) 'cat:${e.key}': e.value.sum,
    };

Map<String, double> carFigures(Iterable<CarFigures> cars, int year) {
  final out = <String, double>{};
  for (final c in cars) {
    final y = c.years[year];
    if (y != null) out['car.cost'] = (out['car.cost'] ?? 0) + y.sum;
    final k = c.yearKm[year];
    if (k != null) out['car.km'] = (out['car.km'] ?? 0) + k;
  }
  return out;
}

Map<String, double> medFigures(MedSummary m, int year) {
  final y = m.years[year];
  if (y == null) return {};
  return {'med.bills': y.bills, 'med.refund': y.refund, 'med.own': y.own};
}

class CmpRow {
  CmpRow(this.def, this.now, this.before, {this.manual = false});
  final CmpDef def;
  final double? now, before;
  final bool manual;
  double? get change => now == null || before == null ? null : now! - before!;
  double? get percent => change == null || before == 0 ? null : change! / before!.abs();

  /// 0 neutral, 1 günstig, −1 ungünstig.
  int get verdict {
    final c = change;
    if (c == null || c.abs() < 1e-9 || def.dir == 0) return 0;
    return (c > 0 ? 1 : -1) * def.dir;
  }
}

final _eurFmt = NumberFormat('#,##0.00', 'de_DE');
final _n1Fmt = NumberFormat('#,##0.0', 'de_DE');
final _n0Fmt = NumberFormat('#,##0', 'de_DE');

String cmpFormat(CmpKind k, double v, {bool sign = false}) {
  final p = sign && v > 0 ? '+' : '';
  switch (k) {
    case CmpKind.min:
      return hhmm(v.round(), sign: sign);
    case CmpKind.eur:
      return '$p${_eurFmt.format(v)} €';
    case CmpKind.count:
      return '$p${_n0Fmt.format(v.round())}';
    case CmpKind.num1:
      return '$p${_n1Fmt.format(v)}';
    case CmpKind.pct:
      return '$p${_n1Fmt.format(v * 100)} %';
  }
}

/// Zeilen des Vergleichs. [now] und [prev] sind die Kennzahlen der beiden Jahre
/// (fehlende Schlüssel = keine Daten), [manual] von Hand eingetragene Vorjahreswerte.
/// Am Ende folgen die größten Ausgabenkategorien des laufenden Jahres.
List<CmpRow> compareRows(Map<String, double> now, Map<String, double> prev, Map<String, double> manual, {int topCategories = 5}) {
  final out = <CmpRow>[];
  CmpRow row(CmpDef d) => CmpRow(d, now[d.key], manual[d.key] ?? prev[d.key], manual: manual.containsKey(d.key));
  for (final d in compareDefs) {
    out.add(row(d));
  }
  final cats = now.keys.where((k) => k.startsWith('cat:')).toList()..sort((a, b) => now[b]!.compareTo(now[a]!));
  for (final k in cats.take(topCategories)) {
    out.add(row(CmpDef('Finanzen: größte Ausgaben', k, k.substring(4), CmpKind.eur, -1)));
  }
  return out;
}

ReportDoc compareDoc(int year, List<CmpRow> rows) {
  final sections = <String>[];
  for (final r in rows) {
    if (!sections.contains(r.def.section)) sections.add(r.def.section);
  }
  return ReportDoc(
    title: 'Vorjahresvergleich $year gegenüber ${year - 1}',
    fileBase: 'Vorjahresvergleich-$year',
    blocks: [
      for (final s in sections)
        ReportBlock(
          heading: s,
          table: ReportTable(
            columns: const ['Kennzahl', 'Aktuell', 'Vorjahr', 'Veränderung', '%', 'Trend'],
            rows: [
              for (final r in rows.where((r) => r.def.section == s))
                [
                  r.def.label,
                  r.now == null ? '–' : cmpFormat(r.def.kind, r.now!),
                  r.before == null ? '–' : cmpFormat(r.def.kind, r.before!),
                  r.change == null ? '' : cmpFormat(r.def.kind, r.change!, sign: true),
                  r.percent == null ? '' : '${r.percent! > 0 ? '+' : ''}${_n1Fmt.format(r.percent! * 100)} %',
                  r.change == null || r.change!.abs() < 1e-9 ? '' : (r.change! > 0 ? 'höher' : 'niedriger'),
                ],
            ],
            fills: [
              for (final r in rows.where((r) => r.def.section == s))
                [null, null, null, null, null, r.verdict == 1 ? 0xFFE2EFDA : (r.verdict == -1 ? 0xFFFFC7CE : null)],
            ],
            rightAligned: const {1, 2, 3, 4},
            widths: const [3.2, 1.5, 1.5, 1.5, 1, 1.1],
          ),
        ),
      const ReportBlock(lines: ['Trend: höher / niedriger als im Vorjahr. Grün = günstig, Rot = ungünstig.']),
    ],
  );
}

// ============================================================================ Jahreswechsel

/// Schritte der Jahreswechsel-Checkliste (Reihenfolge = Nummer).
const yearChangeSteps = <String>[
  'Jahresurlaub und Zusatzurlaub für das neue Jahr mit dem Anspruch abgleichen (Arbeit → Dienste & Einstellungen → Werte)',
  'Zusatzurlaub für das neue Jahr auf „Manuell“ oder „Automatisch“ stellen',
  'Verfallmonat und Verfallgrenzen des Urlaubs prüfen',
  'Schichtrhythmus prüfen: stimmt der erste Dienst am 1. Januar mit dem echten Dienstplan überein?',
  'Feiertage kontrollieren, eigene freie Tage und Schulferien für das neue Jahr eintragen',
  'Zuführungen (AZV, Langzeit-, Mehrarbeitskonto) des neuen Jahres eintragen',
  'Finanzen: Kontostände zum 31.12. mit dem Kontoauszug vergleichen',
  'Finanzen: Budgets und Fixkosten für das neue Jahr anpassen',
  'PKW: TÜV-Termin, Kilometerstand und Fahrzeugdaten prüfen',
  'Arzt & Versicherung: offene Vorgänge und Fristen prüfen, Erstattungen nachtragen',
  'Aufgaben: Turnus, Startmonat und Fälligkeitstage prüfen',
  'Vorjahresvergleich: fehlende Vorjahreswerte nachtragen',
  'Datensicherung anlegen (Einstellungen → Sicherung)',
  'Kontrolle: 1. Januar im Kalender und die Summen in der Auswertung prüfen',
];

ReportDoc yearChangeDoc(int year, YearResult y, YearResult next, WorkConfig cfg, List<bool> done, {Map<String, double> balances = const {}}) {
  final ui = y.urlaubIst.last, up = y.urlaubPlan.last;
  final nv = next.values;
  final ci = cfg.cycleInfo(DateTime(year + 1, 1, 1));
  final startDay = ci.day;
  final z = ci.tag;
  String hz(int m) => hhmm(m);
  final blocks = <ReportBlock>[
    ReportBlock(
      heading: 'A  Arbeitszeit',
      table: ReportTable(
        columns: const ['Posten', 'IST / Wert', 'PLAN', 'Hinweis'],
        rows: [
          ['Neues Kalenderjahr', '${year + 1}', '–', 'Wochentage, Feiertage, Soll und Schichtrhythmus stellen sich selbst um.'],
          ['Anfangsbestand Stundenkonto ${year + 1}', hhmm(y.kontoEnd, sign: true), '–', 'Wird automatisch aus dem Konto Jahresende übernommen.'],
          ['Schichtrhythmus ${year + 1} beginnt mit', '${z.label} (Tag $startDay)', '–', 'Bitte mit dem echten Dienstplan vergleichen.'],
        ],
        widths: const [3, 2, 1, 4],
      ),
    ),
    ReportBlock(
      heading: 'B  Urlaub und Stundenkonten (Stand 31.12.)',
      table: ReportTable(
        columns: const ['Posten', 'IST', 'PLAN', 'Hinweis'],
        rows: [
          ['Resturlaub aus dem Vorjahr (neu)', hz(ui.standRest + ui.standJahr), hz(up.standRest + up.standJahr), 'Übrig gebliebener Resturlaub plus Jahresurlaub; wird übernommen.'],
          ['Zusatzurlaub aus dem Vorjahr (neu)', hz(ui.standZusVJ + ui.standZus), hz(up.standZusVJ + up.standZus), 'Übrig gebliebener Zusatzurlaub; wird übernommen.'],
          ['Jahresurlaub neues Jahr', hz(nv.jahr), '–', 'Vorschlag = Wert des laufenden Jahres. Mit dem neuen Anspruch abgleichen.'],
          ['Zusatzurlaub neues Jahr', hz(nv.zusAkt), '–', 'Je nach Einstellung manuell oder aus den Nachtstunden.'],
          ['AZV-Stand', hz(y.accounts['AZV']!.standIst), hz(y.accounts['AZV']!.standPlan), 'Wird übernommen.'],
          ['Langzeitkonto', hz(y.accounts['Langzeitkonto']!.standIst), hz(y.accounts['Langzeitkonto']!.standPlan), 'Stand zum 31.12.; kein Verfall.'],
          ['Mehrarbeitskonto', hz(y.accounts['Mehrarbeitskonto']!.standIst), hz(y.accounts['Mehrarbeitskonto']!.standPlan), 'Stand zum 31.12.; kein Verfall.'],
        ],
        widths: const [3, 1.2, 1.2, 4.5],
      ),
    ),
    if (balances.isNotEmpty)
      ReportBlock(
        heading: 'C  Finanzen: Kontostände (Stand heute, bis zum heutigen Tag gebucht)',
        table: ReportTable(
          columns: const ['Konto', 'Stand'],
          rows: [for (final e in balances.entries) [e.key, '${_eurFmt.format(e.value)} €']],
          rightAligned: const {1},
          widths: const [3, 2],
        ),
      ),
    ReportBlock(
      heading: 'D  Checkliste',
      table: ReportTable(
        columns: const ['Nr.', 'Schritt', 'Erledigt'],
        rows: [
          for (var i = 0; i < yearChangeSteps.length; i++) ['${i + 1}', yearChangeSteps[i], i < done.length && done[i] ? 'ja' : '[  ]'],
        ],
        widths: const [0.5, 8, 1],
      ),
    ),
    ReportBlock(lines: ['Erledigt: ${done.where((d) => d).length} von ${yearChangeSteps.length}']),
  ];
  return ReportDoc(
    title: 'Jahreswechsel $year → ${year + 1}',
    subtitle: 'Alle Werte zum Prüfen für das neue Jahr an einer Stelle. IST = tatsächlicher Stand zum 31.12., PLAN = inklusive geplanter Tage.',
    fileBase: 'Jahreswechsel-$year',
    blocks: blocks,
  );
}

// ============================================================================ Jahresmappe

/// Ein Dokument mit allem zum Jahr: Kennzahlen mit Vorjahr, Ausgaben je Kategorie, Reiten je Pferd.
ReportDoc jahresmappe(int year, Map<String, double> now, Map<String, double> before, Map<String, double> manual,
    Iterable<Booking> bookings, Iterable<Ride> rides, Map<String, String> horseNames, DateTime today) {
  final rows = compareRows(now, before, manual);
  final cmp = compareDoc(year, rows);
  final fin = summarize(bookings, FinFilter(year: year), today);
  final cats = fin.expensesByCat.entries.toList()..sort((a, b) => b.value.sum.compareTo(a.value.sum));
  final perHorse = <String, (int, int, double)>{};
  for (final r in rides.where((r) => r.date.startsWith('$year'))) {
    final v = perHorse[r.horseId] ?? (0, 0, 0.0);
    perHorse[r.horseId] = (v.$1 + 1, v.$2 + (r.minutes ?? 0), v.$3 + (r.cost ?? 0));
  }
  final horses = perHorse.entries.toList()
    ..sort((a, b) => (horseNames[a.key] ?? '').compareTo(horseNames[b.key] ?? ''));
  return ReportDoc(
    title: 'Jahresmappe $year',
    subtitle: 'Finanzen, Arbeit, Sport, Reiten, PKW und Arzt im Vergleich zu ${year - 1}',
    fileBase: 'Jahresmappe-$year',
    blocks: [
      ...cmp.blocks.where((b) => b.table != null),
      if (cats.isNotEmpty)
        ReportBlock(
          heading: 'Ausgaben nach Kategorie',
          table: ReportTable(
            columns: const ['Kategorie', 'Buchungen', 'Summe'],
            rows: [
              for (final c in cats) [c.key, '${c.value.count}', cmpFormat(CmpKind.eur, c.value.sum)],
              ['Gesamt', '${fin.expenseCount}', cmpFormat(CmpKind.eur, fin.expenses)],
            ],
            rightAligned: const {1, 2},
            widths: const [3, 1, 1.5],
            boldLast: true,
          ),
        ),
      if (horses.isNotEmpty)
        ReportBlock(
          heading: 'Reiten je Pferd',
          table: ReportTable(
            columns: const ['Pferd', 'Einheiten', 'Stunden', 'Kosten'],
            rows: [
              for (final h in horses)
                [
                  horseNames[h.key] ?? 'unbekannt',
                  '${h.value.$1}',
                  cmpFormat(CmpKind.min, h.value.$2.toDouble()),
                  cmpFormat(CmpKind.eur, h.value.$3),
                ],
            ],
            rightAligned: const {1, 2, 3},
            widths: const [3, 1, 1, 1.5],
          ),
        ),
      ...horseCostDoc(year, bookings, rides, horseNames, today).blocks.where((b) => b.table != null).map((b) => ReportBlock(heading: 'Pferdekosten: ${b.heading}', table: b.table, lines: b.lines)),
      const ReportBlock(lines: ['Grün = günstig, Rot = ungünstig gegenüber dem Vorjahr. Geplante Buchungen zählen nur, wenn sie fällig sind.']),
    ],
  );
}

/// Bereich (Index der Navigation), in dem der jeweilige Schritt der Jahreswechsel-Checkliste erledigt wird.
const yearChangeTargets = <int?>[7, 7, 7, 7, 7, 7, 6, 6, 8, 8, 3, null, 4, 2];

/// Das Jahr, dessen Jahreswechsel gerade ansteht: im Dezember das laufende, im Januar das vorige.
int? jahreswechselJahr(DateTime now) => now.month == 12 ? now.year : (now.month == 1 ? now.year - 1 : null);

// ============================================================================ Pferdekosten

/// Kosten je Pferd im Jahr, nach Kategorie, mit Vorjahr, Kosten je Einheit und je Monat.
/// Grundlage sind die Buchungen mit Pferd-Zuordnung.
ReportDoc horseCostDoc(int year, Iterable<Booking> bookings, Iterable<Ride> rides, Map<String, String> horseNames, DateTime today) {
  bool counts(Booking b) =>
      b.kind == kindExpense &&
      b.horseId != null &&
      b.source != sourceRideBookAfter2024 &&
      !isPlanned(b, today) &&
      FinRules.counts(b);
  final mine = bookings.where((b) => counts(b) && (b.year == year || b.year == year - 1)).toList();
  final horses = {for (final b in mine) b.horseId!}.toList()
    ..sort((a, b) => (horseNames[a] ?? '').compareTo(horseNames[b] ?? ''));
  final monthsDone = year < today.year ? 12 : (year == today.year ? today.month : 0);
  final blocks = <ReportBlock>[];
  var total = 0.0, totalPrev = 0.0;
  for (final h in horses) {
    final bs = mine.where((b) => b.horseId == h).toList();
    final cats = {for (final b in bs) catOf(b)}.toList()..sort();
    double sum(Iterable<Booking> l) => l.fold(0.0, (a, b) => a + b.amount);
    final now = bs.where((b) => b.year == year), prev = bs.where((b) => b.year == year - 1);
    final units = rides.where((r) => r.horseId == h && r.date.startsWith('$year')).length;
    final t = sum(now), tp = sum(prev);
    total += t;
    totalPrev += tp;
    blocks.add(ReportBlock(
      heading: horseNames[h] ?? 'unbekanntes Pferd',
      table: ReportTable(
        columns: ['Kategorie', '$year', '${year - 1}'],
        rows: [
          for (final c in cats)
            [c, cmpFormat(CmpKind.eur, sum(now.where((b) => catOf(b) == c))), cmpFormat(CmpKind.eur, sum(prev.where((b) => catOf(b) == c)))],
          ['Summe', cmpFormat(CmpKind.eur, t), cmpFormat(CmpKind.eur, tp)],
        ],
        rightAligned: const {1, 2},
        widths: const [3, 1.5, 1.5],
        boldLast: true,
      ),
      lines: [
        'Reiteinheiten $year: $units'
            '${units > 0 ? ' · Kosten je Einheit ${cmpFormat(CmpKind.eur, t / units)}' : ''}'
            '${monthsDone > 0 ? ' · Ø je Monat ${cmpFormat(CmpKind.eur, t / monthsDone)}' : ''}',
      ],
    ));
  }
  return ReportDoc(
    title: 'Pferdekosten $year',
    subtitle: 'Je Pferd, mit Vorjahr',
    fileBase: 'Pferdekosten-$year',
    blocks: [
      if (blocks.isEmpty) const ReportBlock(lines: ['Keine Buchungen mit Pferd-Zuordnung in diesem Zeitraum.']) else ...blocks,
      if (horses.length > 1)
        ReportBlock(heading: 'Alle Pferde', lines: [
          'Summe $year: ${cmpFormat(CmpKind.eur, total)} · ${year - 1}: ${cmpFormat(CmpKind.eur, totalPrev)}'
        ]),
    ],
  );
}
