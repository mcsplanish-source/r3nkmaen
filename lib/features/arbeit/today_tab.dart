import 'package:material_ui/material_ui.dart';

import '../../logic/work.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../finanzen/fin_widgets.dart';
import 'calendar_tab.dart';
import 'work_scope.dart';

/// Verfallswarnung für Urlaub (Plan inklusive geplanter Tage), null wenn nichts verfällt.
String? urlaubVerfallHinweis(WorkData data, int year) {
  final y = data.year(year);
  final sm = y.values.stichMonat;
  final i = y.urlaubIst[sm - 1];
  final p = y.urlaubPlan[sm - 1];
  final vi = i.verfall;
  final vp = p.verfall;
  if (vi > 0) return 'Zum Stichtag (${monthNames[sm - 1]}) verfallen ${hhmm(vi)} Urlaub – auch ohne die geplanten Tage.';
  if (vp > 0) return 'Mit der aktuellen Planung verfallen im ${monthNames[sm - 1]} noch ${hhmm(vp)} Urlaub. Bitte vorher einplanen.';
  return null;
}

/// Startseite des Bereichs Arbeit: heutiger Dienst, Konten, nächste Tage.
class WorkTodayTab extends StatelessWidget {
  const WorkTodayTab({super.key});

  @override
  Widget build(BuildContext context) {
    return WorkScope(builder: (context, data) {
      final t = data.today;
      final d = data.day(t);
      final y = data.year(t.year);
      final m = y.months[t.month - 1];
      DayCalc? next;
      for (var i = 1; i <= 60 && next == null; i++) {
        final x = data.day(DateTime(t.year, t.month, t.day + i));
        if (x.ist > 0 && x.bucket == null) next = x;
      }
      final ui = y.urlaubIst.last, up = y.urlaubPlan.last;
      final warn = urlaubVerfallHinweis(data, t.year);
      final konto = data.kontoToday();
      final kNachSoll = data.kontoNachSollToday();
      final kapWarn = data.kappungHinweis(), azvWarn = data.azvHinweis();
      final nextDays = [for (var i = 1; i <= 7; i++) data.day(DateTime(t.year, t.month, t.day + i))];
      return ListView(padding: const EdgeInsets.all(12), children: [
        SectionCard(
          title: 'Heute – ${longDateFmt.format(t)}',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(d.dienst, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text('Ist ${hhmm(d.ist)} · Soll ${hhmm(d.soll)}${d.holiday != null ? ' · ${d.holiday}' : ''}'),
            if (d.changed) Text('Geändert, Plan wäre: ${d.plan.label}', style: TextStyle(color: AppColors.textDim)),
            if (next != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('Nächster Dienst: ${weekdayShort[next.date.weekday - 1]} ${dateFmt.format(next.date)} – ${next.dienst}'),
              ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                  onPressed: () => quickDay(context, data, t),
                  icon: const Icon(Icons.edit_calendar),
                  label: const Text('Heute ändern')),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 10, runSpacing: 10, children: [
          KpiTile('Stundenkonto heute', hhmm(konto, sign: true), sub: 'Nach vollem Monatssoll ${hhmm(kNachSoll, sign: true)}', color: konto < 0 ? AppColors.redText : AppColors.greenText),
          KpiTile('Monat ${monthNames[t.month - 1]}', 'Ist ${hhmm(m.ist)}', sub: 'Soll ${hhmm(m.soll)} · ${hhmm(m.ist - m.soll, sign: true)}'),
          KpiTile('Urlaub Stand IST', hhmm(ui.total), sub: 'Plan ${hhmm(up.total)}'),
          KpiTile('Diensttage ${t.year}', '${y.months.fold<int>(0, (a, r) => a + r.workDays)}'),
          for (final k in ['AZV', 'Langzeitkonto', 'Mehrarbeitskonto'])
            KpiTile(k, hhmm(y.accounts[k]!.standIst), sub: 'Plan ${hhmm(y.accounts[k]!.standPlan)}'),
        ]),
        if (warn != null) Padding(padding: const EdgeInsets.only(top: 10), child: AmpelChip(warn, level: 2)),
        if (kapWarn != null) Padding(padding: const EdgeInsets.only(top: 10), child: AmpelChip(kapWarn, level: 2)),
        if (azvWarn != null) Padding(padding: const EdgeInsets.only(top: 10), child: AmpelChip(azvWarn, level: 2)),
        if (ui.over > 0 || y.urlaubIst.any((u) => u.over > 0))
          const Padding(padding: EdgeInsets.only(top: 10), child: AmpelChip('Urlaub ist überzogen.', level: 3)),
        const SizedBox(height: 12),
        SectionCard(
          title: 'Nächste 7 Tage',
          child: Column(children: [
            for (final x in nextDays)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                onTap: () => quickDay(context, data, x.date),
                leading: SizedBox(width: 56, child: Text('${weekdayShort[x.date.weekday - 1]} ${x.date.day}.${x.date.month}.')),
                title: Text(x.dienst, style: TextStyle(fontWeight: x.changed ? FontWeight.bold : FontWeight.normal)),
                subtitle: x.holiday != null ? Text(x.holiday!) : null,
                trailing: Text(hhmm(x.ist)),
              ),
          ]),
        ),
        const SizedBox(height: 40),
      ]);
    });
  }
}
