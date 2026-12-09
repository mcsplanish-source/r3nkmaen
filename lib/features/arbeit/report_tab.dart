import 'package:material_ui/material_ui.dart';

import '../../logic/work.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../finanzen/fin_widgets.dart';
import 'work_scope.dart';
import 'work_widgets.dart';

/// Auswertung: Soll/Ist je Monat, Stundenkonto, Diensttage und Dienste je Monat.
class WorkReportTab extends StatefulWidget {
  const WorkReportTab({super.key});
  @override
  State<WorkReportTab> createState() => _WorkReportTabState();
}

class _WorkReportTabState extends State<WorkReportTab> {
  int year = DateTime.now().year.clamp(2026, 2035);

  @override
  Widget build(BuildContext context) {
    return WorkScope(builder: (context, data) {
      final y = data.year(year);
      final rows = <List<String>>[
        for (var m = 0; m < 12; m++)
          [
            monthNames[m].substring(0, 3),
            '${y.months[m].sollDays}',
            hhmm(y.months[m].soll),
            hhmm(y.months[m].ist),
            hhmm(y.months[m].ist - y.months[m].soll, sign: true),
            hhmm(y.months[m].zuf),
            hhmm(y.months[m].carry),
            hhmm(y.months[m].startNachSoll, sign: true),
            hhmm(y.months[m].kappung),
            hhmm(y.months[m].konto),
            '${y.months[m].workDays}',
            hhmm(y.months[m].urlaub),
            hhmm(y.months[m].urlaubPlan),
          ],
        [
          'Jahr',
          '${y.sollDaysTotal}',
          hhmm(y.sollTotal),
          hhmm(y.istTotal),
          hhmm(y.istTotal - y.sollTotal, sign: true),
          hhmm(y.zufTotal),
          hhmm(y.values.startMin),
          '',
          hhmm(y.kappung),
          hhmm(y.kontoEnd),
          '${y.months.fold<int>(0, (a, r) => a + r.workDays)}',
          hhmm(y.urlaubTaken),
          hhmm(y.urlaubPlanned),
        ],
      ];
      final names = <String>[
        for (final d in data.config.dienste)
          if (y.months.any((m) => (m.counts[d.name] ?? 0) > 0)) d.name
      ];
      return ListView(padding: const EdgeInsets.all(12), children: [
        Align(alignment: Alignment.centerLeft, child: YearPick(year: year, onChanged: (i) => setState(() => year = i))),
        Wrap(spacing: 10, runSpacing: 10, children: [
          KpiTile('Soll Jahr', hhmm(y.sollTotal), sub: '${y.sollDaysTotal} Soll-Tage'),
          KpiTile('Ist Jahr', hhmm(y.istTotal)),
          KpiTile('Mehr/Minder', hhmm(y.istTotal - y.sollTotal, sign: true),
              color: y.istTotal - y.sollTotal < 0 ? AppColors.redText : AppColors.greenText),
          KpiTile('Stundenkonto Jahresende', hhmm(y.kontoEnd, sign: true),
              sub: 'Anfang ${hhmm(y.values.startMin, sign: true)}${y.kappung > 0 ? ' · gekappt ${hhmm(y.kappung)}' : ''}'),
          KpiTile('Krankheitstage', '${y.months.fold<int>(0, (a, r) => a + (r.counts['Krank'] ?? 0) + (r.counts['Krankheit'] ?? 0))}'),
        ]),
        const SizedBox(height: 10),
        SectionCard(
          title: 'Monatsübersicht $year',
          child: WorkTable(
            columns: const ['Monat', 'Soll-Tage', 'Soll', 'Ist', 'Mehr/Minder', 'Zuführung', 'Übertrag', 'Beginn n. Soll', 'Kappung', 'Konto', 'Diensttage', 'Urlaub gen.', 'Urlaub gepl.'],
            rows: rows,
            boldLast: true,
          ),
        ),
        SectionCard(
          title: 'Dienste je Monat',
          child: names.isEmpty
              ? const Text('Keine Dienste.')
              : WorkTable(
                  columns: ['Monat', ...names],
                  rows: [
                    for (var m = 0; m < 12; m++)
                      [monthNames[m].substring(0, 3), for (final n in names) '${y.months[m].counts[n] ?? 0}'],
                    ['Jahr', for (final n in names) '${y.months.fold<int>(0, (a, r) => a + (r.counts[n] ?? 0))}'],
                  ],
                  boldLast: true,
                ),
        ),
        const SizedBox(height: 40),
      ]);
    });
  }
}
