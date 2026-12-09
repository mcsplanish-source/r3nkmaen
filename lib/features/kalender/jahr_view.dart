import 'package:material_ui/material_ui.dart';

import '../../logic/dates.dart';
import '../../logic/holidays.dart';
import '../../logic/work.dart';
import '../../ui/theme.dart';
import '../arbeit/work_scope.dart';
import 'ebenen.dart';
import 'tages_daten.dart';

const _monate = ['Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember'];

/// Jahresübersicht: zwölf Mini-Monate, Dienste farbig hinterlegt, Punkt unter Tagen mit Einträgen.
class JahrAnsicht extends StatelessWidget {
  const JahrAnsicht({
    super.key,
    required this.year,
    required this.work,
    required this.daten,
    required this.ebenen,
    required this.onMonthTap,
    required this.onDayTap,
  });

  final int year;
  final WorkData work;
  final TagesDaten daten;
  final Ebenen ebenen;
  final ValueChanged<int> onMonthTap;
  final ValueChanged<DateTime> onDayTap;

  @override
  Widget build(BuildContext context) {
    final y = work.year(year);
    return LayoutBuilder(builder: (context, c) {
      final cols = c.maxWidth >= 1000 ? 4 : (c.maxWidth >= 640 ? 3 : 2);
      final rows = (12 / cols).ceil();
      return SingleChildScrollView(
        padding: const EdgeInsets.all(8),
        child: Column(children: [
          for (var r = 0; r < rows; r++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (var i = 0; i < cols; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: r * cols + i < 12 ? _MiniMonat(month: r * cols + i + 1, parent: this, y: y) : const SizedBox.shrink(),
                    ),
                  ),
              ]),
            ),
          Text('Hintergrund: Dienst. Punkt: Termine oder andere Einträge. Monat oder Tag antippen.',
              style: TextStyle(fontSize: 12, color: AppColors.textDim)),
          const SizedBox(height: 30),
        ]),
      );
    });
  }
}

class _MiniMonat extends StatelessWidget {
  const _MiniMonat({required this.month, required this.parent, required this.y});
  final int month;
  final JahrAnsicht parent;
  final YearResult y;

  @override
  Widget build(BuildContext context) {
    final year = parent.year;
    final first = DateTime(year, month, 1);
    final days = DateTime(year, month + 1, 0).day;
    final lead = first.weekday - 1;
    final rows = ((lead + days) / 7).ceil();
    final today = DateTime.now();
    Widget cell(int i) {
      final dn = i - lead + 1;
      if (dn < 1 || dn > days) return const Expanded(child: SizedBox(height: 26));
      final dt = DateTime(year, month, dn);
      final iso = isoOfDay(dt);
      final d = y.days[daysBetween(DateTime(year, 1, 1), dt)];
      final bg = parent.ebenen.on(Ebene.dienst) ? AppColors.dienst(d.dienst) : null;
      final red = dt.weekday == 7 || Holidays.nameOf(dt) != null;
      final isToday = dt.year == today.year && dt.month == today.month && dt.day == today.day;
      final hasTermin = parent.ebenen.on(Ebene.termine) && parent.daten.termineAm(iso).isNotEmpty;
      final other = parent.daten.dots(iso, parent.ebenen, dienstsport: d.dienst == 'Dienstsport').isNotEmpty;
      return Expanded(
        child: InkWell(
          onTap: () => parent.onDayTap(dt),
          child: Container(
            height: 26,
            margin: const EdgeInsets.all(0.5),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(3),
              border: isToday ? Border.all(color: AppColors.petrol, width: 2) : null,
            ),
            alignment: Alignment.center,
            child: Stack(alignment: Alignment.center, children: [
              Text('$dn',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: isToday ? FontWeight.bold : null,
                      color: red ? AppColors.redText : AppColors.text)),
              if (hasTermin || other)
                Positioned(
                  bottom: 1,
                  child: Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(color: hasTermin ? Ebene.termine.color : AppColors.textDim, shape: BoxShape.circle)),
                ),
            ]),
          ),
        ),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      InkWell(
        onTap: () => parent.onMonthTap(month),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(_monate[month - 1], style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.petrol)),
        ),
      ),
      Row(children: [
        for (final n in weekdayShort)
          Expanded(child: Text(n.substring(0, 1), textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: AppColors.textDim))),
      ]),
      for (var r = 0; r < rows; r++) Row(children: [for (var c = 0; c < 7; c++) cell(r * 7 + c)]),
    ]);
  }
}
