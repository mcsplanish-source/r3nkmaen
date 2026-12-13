import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/reiten_repo.dart';
import '../../data/sport_repo.dart';
import '../../logic/sport.dart';
import '../../ui/services.dart';
import '../../ui/widgets.dart';
import '../arbeit/work_scope.dart';
import '../arbeit/work_widgets.dart';
import '../finanzen/fin_widgets.dart';
import '../reiten/forms.dart';

/// Alle Sportdaten eines Jahres für Auswertung und Kalender.
class SportData {
  SportData(this.runs, this.sets, this.others, this.rides, [this.plan = const []]);
  final List<PlanEintrag> plan;
  final List<SportRun> runs;
  final List<SportSet> sets;
  final List<SportOtherData> others;
  final List<Ride> rides;
}

/// Eine geplante Sporteinheit in Kurzform (für Kalender, Startseite und Hinweise).
class PlanEintrag {
  const PlanEintrag(this.date, this.text);
  final String date; // JJJJ-MM-TT
  final String text;
}

/// Geplante Einheiten (Zustand „geplant“) als Kurzliste, nach Datum sortiert.
/// Ein Krafttag zählt einmal, egal wie viele Sätze geplant sind.
List<PlanEintrag> planEintraege(Iterable<SportRun> runs, Iterable<SportSet> sets, Iterable<SportOtherData> others) {
  final out = <PlanEintrag>[];
  for (final r in runs) {
    if (r.state == 'geplant') out.add(PlanEintrag(r.date, '${r.kind ?? 'Lauf'}${r.km == null ? '' : ' ${r.km} km'}'));
  }
  final krafttage = {for (final x in sets) if (x.state == 'geplant') x.date};
  for (final d in krafttage) {
    out.add(PlanEintrag(d, 'Krafttraining'));
  }
  for (final o in others) {
    if (o.state == 'geplant') out.add(PlanEintrag(o.date, o.sport));
  }
  out.sort((a, b) => a.date.compareTo(b.date));
  return out;
}

/// Liefert nur die geplanten Einheiten als Kurzliste.
class PlanScope extends StatefulWidget {
  const PlanScope({super.key, required this.builder});
  final Widget Function(BuildContext context, List<PlanEintrag> plan) builder;
  @override
  State<PlanScope> createState() => _PlanScopeState();
}

class _PlanScopeState extends State<PlanScope> {
  final _subs = <StreamSubscription<Object?>>[];
  var _runs = <SportRun>[], _sets = <SportSet>[], _others = <SportOtherData>[];
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final repo = Services.of(context).repo;
    _subs.addAll([
      repo.watchRunsAll().listen((v) => setState(() => _runs = v), onError: (_) {}),
      repo.watchSetsAll().listen((v) => setState(() => _sets = v), onError: (_) {}),
      repo.watchOtherSportAll().listen((v) => setState(() => _others = v), onError: (_) {}),
    ]);
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, planEintraege(_runs, _sets, _others));
}

/// Liefert die vier Sport-Datenströme gebündelt.
class SportScope extends StatefulWidget {
  const SportScope({super.key, required this.builder});
  final Widget Function(BuildContext context, SportData data) builder;
  @override
  State<SportScope> createState() => _SportScopeState();
}

class _SportScopeState extends State<SportScope> {
  final _subs = <StreamSubscription<Object?>>[];
  var _runs = <SportRun>[], _sets = <SportSet>[], _others = <SportOtherData>[], _rides = <Ride>[];
  var _plan = <PlanEintrag>[];
  var _allRuns = <SportRun>[], _allSets = <SportSet>[], _allOthers = <SportOtherData>[];
  bool _started = false;

  void _replan() => _plan = planEintraege(_allRuns, _allSets, _allOthers);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final repo = Services.of(context).repo;
    _subs.addAll([
      repo.watchRunsAll().listen((v) => setState(() {
            _allRuns = v;
            _replan();
          })),
      repo.watchSetsAll().listen((v) => setState(() {
            _allSets = v;
            _replan();
          })),
      repo.watchOtherSportAll().listen((v) => setState(() {
            _allOthers = v;
            _replan();
          })),
      repo.watchRuns().listen((v) => setState(() => _runs = v)),
      repo.watchSets().listen((v) => setState(() => _sets = v)),
      repo.watchOtherSport().listen((v) => setState(() => _others = v)),
      repo.watchRides().listen((v) => setState(() => _rides = v)),
    ]);
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, SportData(_runs, _sets, _others, _rides, _plan));
}

/// Dienstsport-Tage aus dem Arbeitskalender (Dienstart „Dienstsport“).
Set<String> dienstsportDays(WorkData w, int year) =>
    {for (final d in w.year(year).days) if (d.dienst == 'Dienstsport') isoOf(d.date)};

String isoOf(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class SportOverviewTab extends StatefulWidget {
  const SportOverviewTab({super.key});
  @override
  State<SportOverviewTab> createState() => _SportOverviewTabState();
}

class _SportOverviewTabState extends State<SportOverviewTab> {
  int year = DateTime.now().year.clamp(2020, 2035);

  @override
  Widget build(BuildContext context) {
    return WorkScope(
      builder: (context, work) => SportScope(builder: (context, d) {
        final y = computeSport(year,
            runs: d.runs, sets: d.sets, others: d.others, rides: d.rides, dienstsportDays: dienstsportDays(work, year));
        final mn = [for (var i = 0; i < 12; i++) monthNames[i].substring(0, 3)];
        String pace(double? p) => p == null ? '–' : paceText(p).replaceAll(' min/km', '');
        final exercises = y.exercises.entries.toList()..sort((a, b) => b.value.sets.compareTo(a.value.sets));
        return ListView(padding: const EdgeInsets.all(12), children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(icon: const Icon(Icons.chevron_left), tooltip: 'Vorjahr', onPressed: () => setState(() => year--)),
              Text('$year', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              IconButton(icon: const Icon(Icons.chevron_right), tooltip: 'Nächstes Jahr', onPressed: () => setState(() => year++)),
            ]),
          ),
          Wrap(spacing: 10, runSpacing: 10, children: [
            KpiTile('Einheiten gesamt', '${y.units}', sub: '${y.sportDays} Sporttage'),
            KpiTile('Trainingsstunden', durText(y.seconds).substring(0, durText(y.seconds).lastIndexOf(':')), sub: 'ohne Kraft'),
            KpiTile('Läufe', '${y.runs}', sub: '${fmtNum(y.runKm, digits: 1)} km'),
            KpiTile('Krafttage', '${y.kraftDays}', sub: '${y.sets} Sätze'),
            KpiTile('Reiten', '${y.rides}', sub: '${(y.rideMin / 60).toStringAsFixed(1).replaceAll('.', ',')} h'),
            KpiTile('Anderer Sport', '${y.others}'),
            if (y.dienstsport > 0) KpiTile('Dienstsport', '${y.dienstsport} Tage', sub: 'aus dem Arbeitskalender'),
          ]),
          const SizedBox(height: 10),
          SectionCard(
            title: 'Einheiten und Stunden je Monat',
            child: WorkTable(
              columns: ['Posten', ...mn, 'Jahr'],
              rows: [
                ['Läufe', for (final m in y.months) '${m.runs}', '${y.runs}'],
                ['Krafttage', for (final m in y.months) '${m.kraftDays}', '${y.kraftDays}'],
                ['Reiten', for (final m in y.months) '${m.rides}', '${y.rides}'],
                ['Anderer Sport', for (final m in y.months) '${m.others}', '${y.others}'],
                ['Einheiten', for (final m in y.months) '${m.units}', '${y.units}'],
                ['Stunden', for (final m in y.months) (m.seconds / 3600).toStringAsFixed(1), (y.seconds / 3600).toStringAsFixed(1)],
                ['Sporttage', for (final m in y.months) '${m.sportDays}', '${y.sportDays}'],
              ],
              boldLast: true,
            ),
          ),
          SectionCard(
            title: 'Laufen',
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              WorkTable(
                columns: ['Posten', ...mn, 'Jahr'],
                rows: [
                  ['Kilometer', for (final m in y.months) fmtNum(m.runKm, digits: 1), fmtNum(y.runKm, digits: 1)],
                  ['Laufzeit (h)', for (final m in y.months) (m.runSec / 3600).toStringAsFixed(1), (y.runSec / 3600).toStringAsFixed(1)],
                  ['Ø Pace', for (final m in y.months) pace(m.avgPace), pace(y.avgPace)],
                  ['Ø ØHF', for (final m in y.months) '${m.avgHr ?? '–'}', '${y.avgHr ?? '–'}'],
                ],
              ),
              const SizedBox(height: 8),
              Text('Längster Lauf ${fmtNum(y.longestRun, digits: 2)} km · schnellster Lauf '
                  '${y.fastestPace == null ? '–' : paceText(y.fastestPace!)}'),
              const SizedBox(height: 8),
              if (y.kinds.isNotEmpty)
                WorkTable(
                  columns: const ['Einheit', 'Läufe', 'km', 'Zeit'],
                  rows: [
                    for (final k in (y.kinds.entries.toList()..sort((a, b) => b.value.n.compareTo(a.value.n))))
                      [k.key, '${k.value.n}', fmtNum(k.value.km, digits: 1), durText(k.value.sec)],
                  ],
                ),
              if (y.shoes.isNotEmpty) ...[
                const SizedBox(height: 8),
                WorkTable(
                  columns: const ['Schuhe', 'Läufe', 'km'],
                  rows: [for (final k in y.shoes.entries) [k.key, '${k.value.n}', fmtNum(k.value.km, digits: 1)]],
                ),
              ],
            ]),
          ),
          SectionCard(
            title: 'Krafttraining (jede Zeile ein Satz)',
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              WorkTable(
                columns: ['Posten', ...mn, 'Jahr'],
                rows: [
                  ['Trainingstage', for (final m in y.months) '${m.kraftDays}', '${y.kraftDays}'],
                  ['Sätze', for (final m in y.months) '${m.sets}', '${y.sets}'],
                  ['Wiederholungen', for (final m in y.months) '${m.reps}', '${y.reps}'],
                  ['Volumen (kg)', for (final m in y.months) fmtNum(m.volume, digits: 0), fmtNum(y.volume, digits: 0)],
                ],
              ),
              const SizedBox(height: 8),
              const Text('Bestleistungen je Übung', style: TextStyle(fontWeight: FontWeight.bold)),
              if (exercises.isEmpty) const Text('Keine Sätze in diesem Jahr.'),
              if (exercises.isNotEmpty)
                WorkTable(
                  columns: const ['Übung', 'Sätze', 'Max. kg'],
                  rows: [for (final e in exercises) [e.key, '${e.value.sets}', fmtNum(e.value.maxKg, digits: 1)]],
                ),
            ]),
          ),
          SectionCard(
            title: 'Reiten (aus dem Reittagebuch)',
            child: WorkTable(
              columns: ['Posten', ...mn, 'Jahr'],
              rows: [
                ['Einheiten', for (final m in y.months) '${m.rides}', '${y.rides}'],
                ['Stunden', for (final m in y.months) (m.rideMin / 60).toStringAsFixed(1), (y.rideMin / 60).toStringAsFixed(1)],
                ['Kosten (€)', for (final m in y.months) fmtNum(m.rideCost, digits: 0), fmtNum(y.rideCost, digits: 0)],
              ],
            ),
          ),
          if (y.otherSports.isNotEmpty)
            SectionCard(
              title: 'Anderer Sport',
              child: WorkTable(
                columns: const ['Sportart', 'Einheiten', 'km', 'Zeit'],
                rows: [for (final k in y.otherSports.entries) [k.key, '${k.value.n}', fmtNum(k.value.km, digits: 1), durText(k.value.sec)]],
              ),
            ),
          const SizedBox(height: 40),
        ]);
      }),
    );
  }
}
