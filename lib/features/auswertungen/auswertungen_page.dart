import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/finance_repo.dart';
import '../../data/haushalt_repo.dart';
import '../../data/reiten_repo.dart';
import '../../data/repo.dart';
import '../../data/sport_repo.dart';
import '../../data/work_repo.dart';
import 'package:drift/drift.dart' show BooleanExpressionOperators;
import '../../logic/car.dart';
import '../../logic/finance.dart';
import '../../logic/medical.dart';
import '../../logic/reports.dart';
import '../../logic/sport.dart';
import '../../logic/work.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../haushalt/med_page.dart' show medSettings;
import '../reiten/forms.dart';
import '../arbeit/work_widgets.dart';
import '../../ui/shell.dart';
import 'report_view.dart';
import '../rueckblick_page.dart';

/// Bereich Auswertungen: Monatsdruck, Jahresübersicht, Vorjahresvergleich, Jahreswechsel.
class AuswertungenPage extends StatelessWidget {
  const AuswertungenPage({super.key});

  /// Wird von der Jahreswechsel-Karte gesetzt: Reiter und Jahr, die beim nächsten Öffnen gelten.
  static int? startTab;
  static int? startYear;

  @override
  Widget build(BuildContext context) {
    final initial = startTab ?? 0;
    startTab = null;
    return DefaultTabController(
      length: 7,
      initialIndex: initial,
      child: Column(
        children: [
          Material(
            color: AppColors.card,
            child: const TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: [
                Tab(text: 'Rückblick'),
                Tab(text: 'Monatsdruck'),
                Tab(text: 'Jahresübersicht'),
                Tab(text: 'Vorjahresvergleich'),
                Tab(text: 'Jahreswechsel'),
                Tab(text: 'Jahresmappe'),
                Tab(text: 'Pferdekosten'),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(
              physics: NeverScrollableScrollPhysics(),
              children: [RueckblickAnsicht(), MonthPrintTab(), YearOverviewTab(), CompareTab(), YearChangeTab(), JahresmappeTab(), HorseCostTab()],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================ Daten

class ReportInputs {
  ReportInputs({
    required this.cfg,
    required this.calc,
    required this.runs,
    required this.sets,
    required this.others,
    required this.rides,
    required this.bookings,
    required this.vehicles,
    required this.carItems,
    required this.bills,
    required this.settings,
    required this.entries,
    this.horseNames = const {},
  });
  final WorkConfig cfg;
  final WorkCalc calc;
  final List<SportRun> runs;
  final List<SportSet> sets;
  final List<SportOtherData> others;
  final List<Ride> rides;
  final List<Booking> bookings;
  final List<Vehicle> vehicles;
  final List<CarItem> carItems;
  final List<MedBill> bills;
  final Map<String, String> settings;
  final Map<String, String> horseNames;
  final List<Entry> entries; // Vorjahreswerte und Jahreswechsel-Häkchen

  /// Tage (JJJJ-MM-TT) mit Sport, optional mit Text.
  Map<String, String> sportLabels() {
    final m = <String, List<String>>{};
    for (final r in runs) {
      m.putIfAbsent(r.date, () => []).add('Lauf${r.km == null ? '' : ' ${fmtNum(r.km, digits: 1)} km'}');
    }
    final kraft = <String>{};
    for (final s in sets) {
      if (kraft.add(s.date)) m.putIfAbsent(s.date, () => []).add('Kraft');
    }
    for (final o in others) {
      m.putIfAbsent(o.date, () => []).add(o.sport);
    }
    for (final r in rides) {
      m.putIfAbsent(r.date, () => []).add('Reiten');
    }
    return {for (final e in m.entries) e.key: e.value.join(', ')};
  }
}

Future<ReportInputs> loadInputs(Repo repo) async {
  final db = repo.db;
  final r = await Future.wait<Object>([
    repo.watchWorkEntries().first, // 0
    repo.watchWorkDays().first, // 1
    repo.watchRuns().first, // 2
    repo.watchSets().first, // 3
    repo.watchOtherSport().first, // 4
    repo.watchRides().first, // 5
    repo.watchAllBookings().first, // 6
    repo.watchVehicles().first, // 7
    (db.select(db.carItems)..where((t) => t.deleted.equals(false))).get(), // 8
    repo.watchMedBills().first, // 9
    repo.watchSettings().first, // 10
    (db.select(db.entries)..where((t) => t.type.isIn(const ['vjwert', 'jwcheck']) & t.deleted.equals(false))).get(), // 11
    repo.watchHorses().first, // 12
  ]);
  final cfg = buildWorkConfig(r[0] as List<Entry>);
  return ReportInputs(
    cfg: cfg,
    calc: WorkCalc(cfg, dayEntriesOf(r[1] as List<WorkDay>)),
    runs: r[2] as List<SportRun>,
    sets: r[3] as List<SportSet>,
    others: r[4] as List<SportOtherData>,
    rides: r[5] as List<Ride>,
    bookings: r[6] as List<Booking>,
    vehicles: r[7] as List<Vehicle>,
    carItems: r[8] as List<CarItem>,
    bills: r[9] as List<MedBill>,
    settings: r[10] as Map<String, String>,
    entries: r[11] as List<Entry>,
    horseNames: {for (final h in r[12] as List<Horse>) h.id: h.name},
  );
}

/// Lädt die Daten einmal; [reload] lädt neu (nach Eingaben in diesem Reiter).
class InputsLoader extends StatefulWidget {
  const InputsLoader({super.key, required this.builder});
  final Widget Function(BuildContext context, ReportInputs data, VoidCallback reload) builder;
  @override
  State<InputsLoader> createState() => _InputsLoaderState();
}

class _InputsLoaderState extends State<InputsLoader> {
  Future<ReportInputs>? _f;

  void _reload() => setState(() {
        _f = loadInputs(Services.of(context).repo)..ignore();
      });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _f ??= loadInputs(Services.of(context).repo)..ignore();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ReportInputs>(
      future: _f,
      builder: (context, snap) {
        if (snap.hasError) return Center(child: Text('Daten konnten nicht geladen werden: ${snap.error}'));
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        return widget.builder(context, snap.data!, _reload);
      },
    );
  }
}

// ============================================================================ Monatsdruck

class MonthPrintTab extends StatefulWidget {
  const MonthPrintTab({super.key});
  @override
  State<MonthPrintTab> createState() => _MonthPrintTabState();
}

class _MonthPrintTabState extends State<MonthPrintTab> {
  int year = DateTime.now().year.clamp(2026, 2035), month = DateTime.now().month;

  @override
  Widget build(BuildContext context) {
    return InputsLoader(builder: (context, d, reload) {
      final doc = monthReport(d.calc.year(year), d.cfg, month, sportLabels: d.sportLabels());
      return ListView(padding: const EdgeInsets.all(12), children: [
        Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          MonthYearBar(year: year, month: month, years: [for (var i = 2026; i <= 2035; i++) i], onChanged: (y, m) => setState(() {
                year = y;
                month = m ?? month;
              })),
          ExportBar(doc),
          IconButton(tooltip: 'Neu laden', onPressed: reload, icon: const Icon(Icons.refresh)),
        ]),
        const SizedBox(height: 8),
        ReportView(doc),
        const SizedBox(height: 40),
      ]);
    });
  }
}

// ============================================================================ Jahresübersicht

class YearOverviewTab extends StatefulWidget {
  const YearOverviewTab({super.key});
  @override
  State<YearOverviewTab> createState() => _YearOverviewTabState();
}

class _YearOverviewTabState extends State<YearOverviewTab> {
  int year = DateTime.now().year.clamp(2026, 2035);
  bool withSport = false;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    Services.of(context).repo.setting('jahresuebersichtSport').then((v) {
      if (mounted && v == '1') setState(() => withSport = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return InputsLoader(builder: (context, d, reload) {
      final doc = yearReport(d.calc.year(year), d.cfg, withSport: withSport, sportDays: d.sportLabels().keys.toSet());
      return ListView(padding: const EdgeInsets.all(12), children: [
        Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          MonthYearBar(year: year, years: [for (var i = 2026; i <= 2035; i++) i], onChanged: (y, m) => setState(() => year = y)),
          ExportBar(doc),
          IconButton(tooltip: 'Neu laden', onPressed: reload, icon: const Icon(Icons.refresh)),
        ]),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Sport in der Übersicht markieren'),
          subtitle: const Text('Ein Punkt hinter dem Dienst zeigt Sport an diesem Tag (gilt auch für PDF und Excel).'),
          value: withSport,
          onChanged: (v) {
            setState(() => withSport = v);
            Services.of(context).repo.setSetting('jahresuebersichtSport', v ? '1' : '0');
          },
        ),
        ReportView(doc),
        const SizedBox(height: 40),
      ]);
    });
  }
}

// ============================================================================ Vorjahresvergleich

Map<String, double> manualFigures(ReportInputs d, int y) {
  final p = 'vj-$y-';
  final out = <String, double>{};
  for (final e in d.entries) {
    if (e.type == 'vjwert' && e.id.startsWith(p)) {
      final v = (jsonDecode(e.data) as Map)['v'];
      if (v is num) out[e.id.substring(p.length)] = v.toDouble();
    }
  }
  return out;
}


/// Alle Kennzahlen eines Jahres (Arbeit, Sport, Finanzen, PKW, Arzt) für Vergleich und Jahresmappe.
Map<String, double> yearFigures(ReportInputs d, int y, DateTime today) {
  final out = <String, double>{};
  final first = d.cfg.firstConfiguredYear;
  if (first != 0 && y >= first) out.addAll(workFigures(d.calc.year(y)));
  final s = computeSport(y, runs: d.runs, sets: d.sets, others: d.others, rides: d.rides);
  if (s.units > 0 || s.sets > 0) out.addAll(sportFigures(s));
  final f = summarize(d.bookings, FinFilter(year: y), today);
  if (f.bookingCount > 0) out.addAll(financeFigures(f));
  final cars = [
    for (final v in d.vehicles) CarFigures(v, [for (final i in d.carItems) if (i.vehicleId == v.id) i], today),
  ];
  out.addAll(carFigures(cars, y));
  final st = medSettings(d.settings);
  out.addAll(medFigures(MedSummary(d.bills, today, fristMonths: st.months, warn: st.warn), y));
  return out;
}


class CompareTab extends StatefulWidget {
  const CompareTab({super.key});
  @override
  State<CompareTab> createState() => _CompareTabState();
}

class _CompareTabState extends State<CompareTab> {
  int year = DateTime.now().year;

  double? _parse(CmpKind k, String t) {
    if (t.trim().isEmpty) return null;
    switch (k) {
      case CmpKind.min:
        return parseHhmm(t)?.toDouble();
      case CmpKind.pct:
        final v = double.tryParse(t.trim().replaceAll('%', '').replaceAll(',', '.'));
        return v == null ? null : v / 100;
      case CmpKind.count:
      case CmpKind.eur:
      case CmpKind.num1:
        return double.tryParse(t.trim().replaceAll('.', '').replaceAll(',', '.'));
    }
  }

  Future<void> _edit(BuildContext context, CmpRow r, VoidCallback reload) async {
    final repo = Services.of(context).repo;
    final id = 'vj-$year-${r.def.key}';
    final res = await askFields(context, 'Vorjahreswert: ${r.def.label}',
        [('Wert für ${year - 1}', r.before == null ? '' : cmpFormat(r.def.kind, r.before!).replaceAll(' €', '').replaceAll(' %', '').replaceAll('.', ''))],
        hint: 'Leer lassen: der Wert wird wieder automatisch aus den Daten gerechnet (falls vorhanden).');
    if (res == null) return;
    if (res[0].isEmpty) {
      if (r.manual) await repo.softDelete(repo.db.entries, id);
    } else {
      final v = _parse(r.def.kind, res[0]);
      if (v == null) {
        if (context.mounted) toast(context, 'Bitte eine Zahl eingeben.');
        return;
      }
      await repo.putEntry(id, 'vjwert', r.def.key, {'v': v});
    }
    reload();
  }

  @override
  Widget build(BuildContext context) {
    return InputsLoader(builder: (context, d, reload) {
      final today = DateTime.now();
      final rows = compareRows(yearFigures(d, year, today), yearFigures(d, year - 1, today), manualFigures(d, year));
      final doc = compareDoc(year, rows);
      final sections = <String>[];
      for (final r in rows) {
        if (!sections.contains(r.def.section)) sections.add(r.def.section);
      }
      return ListView(padding: const EdgeInsets.all(12), children: [
        Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          MonthYearBar(year: year, onChanged: (y, m) => setState(() => year = y)),
          ExportBar(doc),
          IconButton(tooltip: 'Neu laden', onPressed: reload, icon: const Icon(Icons.refresh)),
        ]),
        Padding(
          padding: EdgeInsets.symmetric(vertical: 6),
          child: Text('Das Vorjahr wird aus den Daten gerechnet, wo welche da sind. Wo „–“ steht, kannst du den Wert durch Antippen '
              'der Vorjahresspalte von Hand eintragen (mit * markiert).',
              style: TextStyle(fontSize: 12, color: AppColors.textDim)),
        ),
        for (final s in sections)
          SectionCard(
            title: s,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 14,
                headingRowHeight: 34,
                dataRowMinHeight: 30,
                dataRowMaxHeight: 34,
                headingTextStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.text),
                dataTextStyle: TextStyle(fontSize: 12, color: AppColors.text),
                columns: const [
                  DataColumn(label: Text('Kennzahl')),
                  DataColumn(label: Text('Aktuell'), numeric: true),
                  DataColumn(label: Text('Vorjahr'), numeric: true),
                  DataColumn(label: Text('Veränderung'), numeric: true),
                  DataColumn(label: Text('%'), numeric: true),
                  DataColumn(label: Text('Trend')),
                ],
                rows: [
                  for (final r in rows.where((r) => r.def.section == s))
                    DataRow(cells: [
                      DataCell(Text(r.def.label)),
                      DataCell(Text(r.now == null ? '–' : cmpFormat(r.def.kind, r.now!))),
                      DataCell(
                        Text('${r.before == null ? '–' : cmpFormat(r.def.kind, r.before!)}${r.manual ? ' *' : ''}',
                            style: TextStyle(color: AppColors.inputText)),
                        onTap: () => _edit(context, r, reload),
                        showEditIcon: r.before == null,
                      ),
                      DataCell(Text(r.change == null ? '' : cmpFormat(r.def.kind, r.change!, sign: true))),
                      DataCell(Text(r.percent == null ? '' : '${r.percent! > 0 ? '+' : ''}${(r.percent! * 100).toStringAsFixed(1).replaceAll('.', ',')} %')),
                      DataCell(Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        color: r.verdict == 1 ? AppColors.green : (r.verdict == -1 ? AppColors.red : null),
                        child: Text(r.change == null || r.change!.abs() < 1e-9 ? '' : (r.change! > 0 ? 'höher' : 'niedriger')),
                      )),
                    ]),
                ],
              ),
            ),
          ),
        const SizedBox(height: 40),
      ]);
    });
  }
}

// ============================================================================ Jahreswechsel

class YearChangeTab extends StatefulWidget {
  const YearChangeTab({super.key});
  @override
  State<YearChangeTab> createState() => _YearChangeTabState();
}

class _YearChangeTabState extends State<YearChangeTab> {
  late int year = _takeYear();

  static int _takeYear() {
    final y = (AuswertungenPage.startYear ?? DateTime.now().year).clamp(2026, 2034);
    AuswertungenPage.startYear = null;
    return y;
  }

  @override
  Widget build(BuildContext context) {
    return InputsLoader(builder: (context, d, reload) {
      final today = DateTime.now();
      final repo = Services.of(context).repo;
      final done = [
        for (var i = 0; i < yearChangeSteps.length; i++)
          d.entries.any((e) => e.id == 'jw-$year-$i' && e.type == 'jwcheck' && (jsonDecode(e.data) as Map)['done'] == true),
      ];
      final bal = balances(d.bookings, repo.startBalancesOf(d.settings), today);
      final doc = yearChangeDoc(year, d.calc.year(year), d.calc.year(year + 1), d.cfg, done,
          balances: {for (final k in (bal.keys.toList()..sort())) k: bal[k]!});
      return ListView(padding: const EdgeInsets.all(12), children: [
        Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          MonthYearBar(year: year, years: [for (var i = 2026; i <= 2034; i++) i], onChanged: (y, m) => setState(() => year = y)),
          ExportBar(doc),
          IconButton(tooltip: 'Neu laden', onPressed: reload, icon: const Icon(Icons.refresh)),
        ]),
        const SizedBox(height: 6),
        ReportView(doc, skipHeadingPrefix: 'D'),
        SectionCard(
          title: 'D  Checkliste (${done.where((x) => x).length} von ${yearChangeSteps.length} erledigt)',
          child: Column(children: [
            for (var i = 0; i < yearChangeSteps.length; i++)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                dense: true,
                title: Text('${i + 1}.  ${yearChangeSteps[i]}'),
                secondary: yearChangeTargets[i] == null
                    ? null
                    : IconButton(
                        tooltip: 'Dorthin springen',
                        icon: const Icon(Icons.open_in_new),
                        onPressed: () => Shell.navigate?.call(yearChangeTargets[i]!),
                      ),
                value: done[i],
                onChanged: (v) async {
                  await repo.putEntry('jw-$year-$i', 'jwcheck', yearChangeSteps[i], {'done': v == true});
                  reload();
                },
              ),
          ]),
        ),
        const SizedBox(height: 40),
      ]);
    });
  }
}

// ============================================================================ Jahresmappe

/// Alles zu einem Jahr in einem Dokument (PDF oder Excel): Kennzahlen mit Vorjahr,
/// Ausgaben je Kategorie, Reiten je Pferd.
class JahresmappeTab extends StatefulWidget {
  const JahresmappeTab({super.key});
  @override
  State<JahresmappeTab> createState() => _JahresmappeTabState();
}

class _JahresmappeTabState extends State<JahresmappeTab> {
  int year = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    return InputsLoader(builder: (context, d, reload) {
      final doc = jahresmappe(year, yearFigures(d, year, DateTime.now()), yearFigures(d, year - 1, DateTime.now()),
          manualFigures(d, year), d.bookings, d.rides, d.horseNames, DateTime.now());
      return ListView(padding: const EdgeInsets.all(12), children: [
        Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          MonthYearBar(year: year, onChanged: (y, m) => setState(() => year = y)),
          ExportBar(doc),
        ]),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 6),
          child: Text('Die Jahresmappe fasst Finanzen, Arbeit, Sport, Reiten, PKW und Arzt für ein Jahr zusammen, '
              'mit dem Vorjahr zum Vergleich. Als PDF zum Ablegen oder als Excel-Datei mit denselben Zahlen.',
              style: TextStyle(fontSize: 12)),
        ),
        ReportView(doc),
        const SizedBox(height: 40),
      ]);
    });
  }
}

// ============================================================================ Pferdekosten

class HorseCostTab extends StatefulWidget {
  const HorseCostTab({super.key});
  @override
  State<HorseCostTab> createState() => _HorseCostTabState();
}

class _HorseCostTabState extends State<HorseCostTab> {
  int year = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    return InputsLoader(builder: (context, d, reload) {
      final doc = horseCostDoc(year, d.bookings, d.rides, d.horseNames, DateTime.now());
      return ListView(padding: const EdgeInsets.all(12), children: [
        Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          MonthYearBar(year: year, onChanged: (y, m) => setState(() => year = y)),
          ExportBar(doc),
        ]),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 6),
          child: Text('Kosten je Pferd aus den Buchungen, denen ein Pferd zugeordnet ist (Finanzen → Buchung → Pferd), '
              'nach Kategorie, mit Vorjahr, Kosten je Reiteinheit und je Monat.',
              style: TextStyle(fontSize: 12)),
        ),
        ReportView(doc),
        const SizedBox(height: 40),
      ]);
    });
  }
}
