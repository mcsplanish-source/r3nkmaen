import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/finance_repo.dart';
import '../../logic/finance.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../reiten/forms.dart';
import 'fin_charts.dart';
import 'fin_widgets.dart';

/// Übersicht: Kennzahlen und Kategorien mit Filtern (wie die Startseite der Auswertung).
class FinOverviewPage extends StatefulWidget {
  const FinOverviewPage({super.key});
  @override
  State<FinOverviewPage> createState() => _FinOverviewPageState();
}

class _FinOverviewPageState extends State<FinOverviewPage> {
  /// Der Filter bleibt erhalten, wenn die Seite nach dem Umschalten einer Rechenregel neu aufgebaut wird.
  static FinFilter? _kept;
  late FinFilter f = _kept ?? FinFilter(year: DateTime.now().year, month: DateTime.now().month);

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _kept = f;
  }

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return StreamBuilder<List<Booking>>(
      stream: repo.watchAllBookings(),
      builder: (context, snap) {
        final all = snap.data ?? const <Booking>[];
        if (snap.connectionState == ConnectionState.waiting) return const SizedBox();
        if (all.isEmpty) {
          return const EmptyNote('Noch keine Buchungen. Unter Einstellungen → Datenübernahme den Excel-Export von Money Manager '
              'einlesen oder unter „Buchungen“ eine neue anlegen.');
        }
        final today = DateTime.now();
        final counted = all.where((b) => b.source != sourceRideBookAfter2024).toList();
        final years = {for (final b in counted) b.year}.toList()..sort((a, b) => b.compareTo(a));
        final accounts = {for (final b in counted) if ((b.account ?? '').isNotEmpty) b.account!}.toList()..sort();
        final cats = {for (final b in counted) if (b.kind != kindTransfer) catOf(b)}.toList()..sort();
        final subs = {
          for (final b in counted)
            if (b.kind != kindTransfer && (f.category == null || catOf(b) == f.category) && subOf(b).isNotEmpty) subOf(b)
        }.toList()
          ..sort();
        final s = summarize(all, f, today);
        final planned = all.where((b) => isFuture(b, today) && f.matches(b) && b.source != sourceRideBookAfter2024).length;
        final expCats = s.expensesByCat.entries.toList()..sort((a, b) => b.value.sum.compareTo(a.value.sum));
        final incCats = s.incomeByCat.entries.toList()..sort((a, b) => b.value.sum.compareTo(a.value.sum));
        final label = [
          f.year?.toString() ?? 'alle Jahre',
          if (f.month != null) monthNames[f.month! - 1],
          if (f.account != null) f.account!,
          if (f.category != null) f.category!,
        ].join(' · ');
        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Wrap(spacing: 8, runSpacing: 8, children: [
              FilterDrop<int>(label: 'Jahr', value: f.year, items: years, show: (v) => '$v', width: 110,
                  onChanged: (v) => setState(() => f = f.copyWith(year: () => v))),
              FilterDrop<int>(label: 'Monat', value: f.month, items: List.generate(12, (i) => i + 1),
                  show: (v) => monthNames[v - 1], width: 145,
                  onChanged: (v) => setState(() => f = f.copyWith(month: () => v))),
              FilterDrop<String>(label: 'Konto', value: f.account, items: accounts, show: (v) => v, width: 170,
                  onChanged: (v) => setState(() => f = f.copyWith(account: () => v))),
              FilterDrop<String>(label: 'Kategorie', value: f.category, items: cats, show: (v) => v, width: 200,
                  onChanged: (v) => setState(() => f = f.copyWith(category: () => v, sub: () => null))),
              FilterDrop<String>(label: 'Unterkategorie', value: f.sub, items: subs, show: (v) => v, width: 200,
                  onChanged: (v) => setState(() => f = f.copyWith(sub: () => v))),
              FilterChip(
                label: const Text('Einmalige Posten'),
                selected: f.includeOneOff,
                onSelected: (v) => setState(() => f = f.copyWith(includeOneOff: v)),
              ),
            ]),
            const SizedBox(height: 10),
            PlannedSwitchCard(repo: repo),
            const SizedBox(height: 10),
            Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              KpiTile('Einnahmen', fmtEur(s.incomeWithTransfers),
                  color: AppColors.positive,
                  sub: s.accountView && s.transfersIn > 0
                      ? '${s.incomeCount} Buchungen · davon ${fmtEur(s.transfersIn)} Transfer von ${s.transferInFrom.keys.join(', ')}'
                      : '${s.incomeCount} Buchungen'),
              KpiTile('Ausgaben', fmtEur(s.expenses), color: AppColors.redText, sub: '${s.expenseCount} Buchungen'),
              KpiTile('Überschuss', fmtEur(s.surplus, sign: true),
                  color: s.surplus >= 0 ? AppColors.positive : AppColors.redText,
                  sub: s.accountView && (s.transfers != 0 || s.transfersIn != 0) ? 'inkl. Transfers dieses Kontos' : null),
              KpiTile('Sparquote', fmtPct(s.savingsRate), sub: 'Überschuss / Einnahmen'),
              KpiTile('Ø Ausgaben je Monat', fmtEur(s.avgExpensesPerMonth), sub: '${s.monthCount} Monate mit Daten'),
              KpiTile(s.accountView ? 'Transfers aus' : 'Transfers', fmtEur(s.transfers), sub: '${s.transferCount} Buchungen'),
            ]),
            if (planned > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(FinRules.includePlanned
                    ? '$planned geplante Buchungen (Datum in der Zukunft) sind mitgerechnet.'
                    : '$planned geplante Buchungen (Datum in der Zukunft) zählen noch nicht.',
                    style: TextStyle(color: AppColors.textDim, fontSize: 12)),
              ),
            const SizedBox(height: 12),
            SectionCard(
              title: 'Ausgaben nach Kategorie',
              child: expCats.isEmpty
                  ? const Text('Keine Ausgaben im gewählten Bereich.')
                  : Column(children: [
                      for (final e in expCats)
                        BarRow(
                          label: '${e.key}  (${e.value.count})',
                          value: fmtEur(e.value.sum),
                          share: s.expenses == 0 ? 0 : e.value.sum / s.expenses,
                          onTap: () => setState(() => f = f.copyWith(category: () => e.key, sub: () => null)),
                        ),
                    ]),
            ),
            const SizedBox(height: 12),
            SectionCard(
              title: 'Einnahmen nach Kategorie',
              child: incCats.isEmpty
                  ? const Text('Keine Einnahmen im gewählten Bereich.')
                  : Column(children: [
                      for (final e in incCats)
                        BarRow(
                          label: '${e.key}  (${e.value.count})',
                          value: fmtEur(e.value.sum),
                          share: s.income == 0 ? 0 : e.value.sum / s.income,
                          color: AppColors.positive,
                        ),
                    ]),
            ),
            const SizedBox(height: 12),
            PieChartCard(
              title: 'Verteilung der Ausgaben · $label',
              items: [for (final e in expCats) MapEntry(e.key, e.value.sum)],
            ),
            const SizedBox(height: 40),
          ],
        );
      },
    );
  }
}
