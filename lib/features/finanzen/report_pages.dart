import 'package:material_ui/material_ui.dart';

import '../../data/plausi_repo.dart';
import '../../data/db.dart';
import '../../data/finance_repo.dart';
import '../../logic/finance.dart';
import '../../logic/finance_check.dart';
import '../../logic/finance_report.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../reiten/forms.dart';
import 'bookings_page.dart';
import 'fin_charts.dart';
import 'fin_widgets.dart';
import 'recurring_card.dart';
import '../pruefung_page.dart' show HiddenFindings;
import '../../ui/rueckgaengig.dart';

Color get _green => AppColors.positive;
Color get _red => AppColors.redText;

Widget _bookingsBuilder(Widget Function(BuildContext, List<Booking>) build) => Builder(builder: (context) {
      final repo = Services.of(context).repo;
      return StreamBuilder<List<Booking>>(
        stream: repo.watchAllBookings(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const SizedBox();
          final all = snap.data ?? const <Booking>[];
          if (all.isEmpty) return const EmptyNote('Noch keine Buchungen. Unter Einstellungen → Datenübernahme den Excel-Export einlesen.');
          return build(context, all);
        },
      );
    });

List<int> _yearsOf(List<Booking> all) =>
    ({for (final b in all) if (b.source != sourceRideBookAfter2024) b.year}.toList()..sort((a, b) => b.compareTo(a)));

Widget _trendText(double now, double before, {bool moreIsBad = true}) {
  final t = trend(now, before);
  final color = t == '=' ? AppColors.textDim : ((t == '▲') == moreIsBad ? _red : _green);
  return Text(t, style: TextStyle(color: color, fontWeight: FontWeight.bold));
}

// ------------------------------------------------------------------ Jahresbericht

class YearReportPage extends StatefulWidget {
  const YearReportPage({super.key});
  @override
  State<YearReportPage> createState() => _YearReportPageState();
}

class _YearReportPageState extends State<YearReportPage> {
  int? year;
  bool oneOff = true;

  @override
  Widget build(BuildContext context) {
    return _bookingsBuilder((context, all) {
      final today = DateTime.now();
      final years = _yearsOf(all);
      final y = years.contains(year) ? year! : (years.contains(today.year) ? today.year : years.first);
      final cur = yearFigures(all, y, oneOff, today);
      final prev = yearFigures(all, y - 1, oneOff, today);
      final hasPrev = prev.s.monthCount > 0;
      final mm = monthMatrix(all, FinFilter(year: y, includeOneOff: oneOff), today);
      final inc = mm.income[y] ?? List.filled(12, 0.0);
      final exp = mm.expenses[y] ?? List.filled(12, 0.0);
      final partial = cur.s.monthCount < 12;
      Widget row(String label, double a, double? b, {bool moreIsBad = true, bool bold = false}) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(children: [
              Expanded(flex: 3, child: Text(label, style: TextStyle(fontWeight: bold ? FontWeight.bold : null))),
              Expanded(flex: 2, child: Text(fmtEur(a), textAlign: TextAlign.right)),
              Expanded(flex: 2, child: Text(b == null ? '–' : fmtEur(b), textAlign: TextAlign.right, style: TextStyle(color: AppColors.textDim))),
              SizedBox(width: 28, child: b == null ? null : Center(child: _trendText(a, b, moreIsBad: moreIsBad))),
            ]),
          );
      return ListView(padding: const EdgeInsets.all(12), children: [
        Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          FilterDrop<int>(label: 'Jahr', value: y, items: years, show: (v) => '$v', width: 110,
              onChanged: (v) => setState(() => year = v)),
          FilterChip(label: const Text('Einmalige Posten'), selected: oneOff, onSelected: (v) => setState(() => oneOff = v)),
        ]),
        const SizedBox(height: 10),
        SectionCard(
          title: 'Jahresbericht $y',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Expanded(flex: 3, child: SizedBox()),
              Expanded(flex: 2, child: Text('$y', textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.bold))),
              Expanded(flex: 2, child: Text('${y - 1}', textAlign: TextAlign.right, style: TextStyle(color: AppColors.textDim))),
              const SizedBox(width: 28),
            ]),
            row('Einnahmen', cur.s.income, hasPrev ? prev.s.income : null, moreIsBad: false),
            row('Ausgaben', cur.s.expenses, hasPrev ? prev.s.expenses : null),
            row('Überschuss', cur.s.surplus, hasPrev ? prev.s.surplus : null, moreIsBad: false, bold: true),
            row('Ø Ausgaben je Monat', cur.avgExpenses, hasPrev ? prev.avgExpenses : null),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('Sparquote ${fmtPct(cur.s.savingsRate)} · ${cur.s.monthCount} Monate mit Daten'
                  '${hasPrev ? ' (Vorjahr ${prev.s.monthCount})' : ''}',
                  style: TextStyle(color: AppColors.textDim, fontSize: 12)),
            ),
          ]),
        ),
        if (partial && cur.s.monthCount > 0) ...[
          const SizedBox(height: 12),
          SectionCard(
            title: 'Hochrechnung auf 12 Monate',
            accent: AppColors.petrolDark,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Ausgaben: ${fmtEur(cur.projectedExpenses)}'),
              Text('Überschuss: ${fmtEur(cur.projectedSurplus, sign: true)}'),
              Text('Grundlage: Durchschnitt der Monate mit Daten.', style: TextStyle(color: AppColors.textDim, fontSize: 12)),
            ]),
          ),
        ],
        const SizedBox(height: 12),
        SectionCard(
          title: 'Monatsverlauf $y',
          child: Column(children: [
            const Row(children: [
              Expanded(flex: 2, child: Text('Monat', style: TextStyle(fontSize: 11))),
              Expanded(flex: 2, child: Text('Einnahmen', textAlign: TextAlign.right, style: TextStyle(fontSize: 11))),
              Expanded(flex: 2, child: Text('Ausgaben', textAlign: TextAlign.right, style: TextStyle(fontSize: 11))),
              Expanded(flex: 2, child: Text('Überschuss', textAlign: TextAlign.right, style: TextStyle(fontSize: 11))),
            ]),
            for (var m = 0; m < 12; m++)
              if (inc[m] != 0 || exp[m] != 0)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(children: [
                    // Schmal (Handy, große Schrift): Monat abgekürzt, damit „September“ nicht umbricht.
                    Expanded(
                        flex: 2,
                        child: Text(MediaQuery.sizeOf(context).width < 360 * MediaQuery.textScalerOf(context).scale(1)
                            ? monthNames[m].substring(0, 3)
                            : monthNames[m])),
                    Expanded(flex: 2, child: Text(fmtEur(inc[m]), textAlign: TextAlign.right)),
                    Expanded(flex: 2, child: Text(fmtEur(exp[m]), textAlign: TextAlign.right)),
                    Expanded(
                        flex: 2,
                        child: Text(fmtEur(inc[m] - exp[m], sign: true),
                            textAlign: TextAlign.right, style: TextStyle(color: inc[m] - exp[m] >= 0 ? _green : _red))),
                  ]),
                ),
          ]),
        ),
        const SizedBox(height: 12),
        MonthBarChartCard(title: 'Einnahmen und Ausgaben je Monat $y', income: inc, expenses: exp),
        const SizedBox(height: 40),
      ]);
    });
  }
}

// ------------------------------------------------------------------ Verlauf

class TrendPage extends StatefulWidget {
  const TrendPage({super.key});
  @override
  State<TrendPage> createState() => _TrendPageState();
}

class _TrendPageState extends State<TrendPage> {
  FinFilter f = const FinFilter();
  String measure = 'Ausgaben';

  @override
  Widget build(BuildContext context) {
    return _bookingsBuilder((context, all) {
      final today = DateTime.now();
      final counted = all.where((b) => b.source != sourceRideBookAfter2024).toList();
      final accounts = {for (final b in counted) if ((b.account ?? '').isNotEmpty) b.account!}.toList()..sort();
      final cats = {for (final b in counted) if (b.kind != kindTransfer) catOf(b)}.toList()..sort();
      final mm = monthMatrix(all, f, today);
      List<double> series(int y) => switch (measure) {
            'Einnahmen' => mm.income[y]!,
            'Überschuss' => mm.surplus(y),
            _ => mm.expenses[y]!,
          };
      final years = mm.years.reversed.toList(); // neuestes Jahr links
      return ListView(padding: const EdgeInsets.all(12), children: [
        Wrap(spacing: 8, runSpacing: 8, children: [
          PassendeBreite(
            minWidth: 150,
            child: DropdownButtonFormField<String>(
              initialValue: measure,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Anzeige', isDense: true),
              items: [for (final m in const ['Ausgaben', 'Einnahmen', 'Überschuss']) DropdownMenuItem(value: m, child: Text(m))],
              onChanged: (v) => setState(() => measure = v ?? 'Ausgaben'),
            ),
          ),
          FilterDrop<String>(label: 'Konto', value: f.account, items: accounts, show: (v) => v, width: 170,
              onChanged: (v) => setState(() => f = f.copyWith(account: () => v))),
          FilterDrop<String>(label: 'Kategorie', value: f.category, items: cats, show: (v) => v, width: 200,
              onChanged: (v) => setState(() => f = f.copyWith(category: () => v))),
          FilterChip(label: const Text('Einmalige Posten'), selected: f.includeOneOff,
              onSelected: (v) => setState(() => f = f.copyWith(includeOneOff: v))),
        ]),
        const SizedBox(height: 10),
        SectionCard(
          title: '$measure je Monat',
          child: years.isEmpty
              ? const Text('Keine Daten im gewählten Bereich.')
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columnSpacing: 18,
                    headingRowHeight: 36,
                    dataRowMinHeight: 30,
                    dataRowMaxHeight: 34,
                    columns: [
                      const DataColumn(label: Text('Monat')),
                      for (final y in years) DataColumn(label: Text('$y'), numeric: true),
                    ],
                    rows: [
                      for (var m = 0; m < 12; m++)
                        DataRow(cells: [
                          DataCell(Text(monthNames[m].substring(0, 3))),
                          for (final y in years)
                            DataCell(Text(() {
                              final v = series(y)[m];
                              final any = (mm.income[y]![m] != 0) || (mm.expenses[y]![m] != 0);
                              return any ? fmtEur(v) : '–';
                            }())),
                        ]),
                      DataRow(color: WidgetStatePropertyAll(AppColors.petrol.withValues(alpha: 0.08)), cells: [
                        const DataCell(Text('Summe', style: TextStyle(fontWeight: FontWeight.bold))),
                        for (final y in years)
                          DataCell(Text(fmtEur(mm.sum(series(y))), style: const TextStyle(fontWeight: FontWeight.bold))),
                      ]),
                      DataRow(cells: [
                        const DataCell(Text('Tendenz')),
                        for (var i = 0; i < years.length; i++)
                          DataCell(i == years.length - 1
                              ? const Text('')
                              : _trendText(mm.sum(series(years[i])), mm.sum(series(years[i + 1])),
                                  moreIsBad: measure == 'Ausgaben')),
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

// ------------------------------------------------------------------ Budget und Fixkosten

class BudgetPage extends StatefulWidget {
  const BudgetPage({super.key});
  @override
  State<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends State<BudgetPage> {
  int? year;
  int? month;
  bool oneOff = true;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return _bookingsBuilder((context, all) => StreamBuilder<List<Entry>>(
          stream: repo.watchBudgets(),
          builder: (context, bs) => StreamBuilder<List<Entry>>(
            stream: repo.watchFixCosts(),
            builder: (context, fs) {
              final today = DateTime.now();
              final budgets = FinRules.budgetOn ? FinanzenRepo.budgetMap(bs.data ?? const []) : <String, double>{};
              final budgetAll = FinanzenRepo.budgetAll(bs.data ?? const []);
              final fix = FinanzenRepo.fixList(fs.data ?? const []);
              final years = _yearsOf(all);
              final y = year != null && years.contains(year) ? year : (years.contains(today.year) ? today.year : years.first);
              final f = FinFilter(year: y, month: month, includeOneOff: oneOff);
              final limits = FinanzenRepo.fixLimits(fs.data ?? const []);
              final rows = budgetRows(all, budgets, f, today, months: month != null ? 1 : null);
              final fr = fixRows(all, fix, const FinFilter(), today, limits: limits);
              final frNow = fixRows(all, fix, f, today, limits: limits);
              final fixYears = {for (final r in fr) ...r.byYear.keys}.toList()..sort((a, b) => b.compareTo(a));
              final top = topExpenses(all, f, today, n: month == null ? 10 : 5);
              // Monatsansicht: gewählter Monat und die zwei Monate davor zum Vergleich
              final months = month == null
                  ? const <String>[]
                  : [
                      for (var i = 0; i < 3; i++)
                        () {
                          final d = DateTime(y ?? today.year, month! - i, 1);
                          return '${d.year}-${d.month.toString().padLeft(2, '0')}';
                        }()
                    ];
              String monthLabel(String m) => '${monthNames[int.parse(m.substring(5)) - 1]} ${m.substring(0, 4)}';
              final s = summarize(all, f, today);
              final fixThis = frNow.fold<double>(0, (a, r) => a + r.total);
              return ListView(padding: const EdgeInsets.all(12), children: [
                Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  FilterDrop<int>(label: 'Jahr', value: y, items: years, show: (v) => '$v', width: 110,
                      onChanged: (v) => setState(() => year = v)),
                  FilterDrop<int>(label: 'Monat', value: month, items: List.generate(12, (i) => i + 1),
                      show: (v) => monthNames[v - 1], width: 145, onChanged: (v) => setState(() => month = v)),
                  FilterChip(label: const Text('Einmalige Posten'), selected: oneOff, onSelected: (v) => setState(() => oneOff = v)),
                ]),
                const SizedBox(height: 10),
                Card(
                  child: SwitchListTile(
                    title: const Text('Budget verwenden'),
                    subtitle: const Text('Aus: Die Budgetwerte bleiben gespeichert, werden aber nirgends angezeigt oder gerechnet.'),
                    value: FinRules.budgetOn,
                    onChanged: (v) => repo.setSetting(FinRules.kBudget, v ? '1' : '0'),
                  ),
                ),
                if (FinRules.budgetOn) SectionCard(
                  title: 'Budget Soll / Ist ${month == null ? '$y' : '${monthNames[month! - 1]} $y'}',
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(month == null
                        ? 'Soll = Monatsbudget × ${s.monthCount} Monate mit Daten. Ab 90 % „knapp“, über 100 % „überschritten“.'
                        : 'Soll = Monatsbudget für den Monat ${monthNames[month! - 1]}. Ab 90 % „knapp“, über 100 % „überschritten“.',
                        style: TextStyle(color: AppColors.textDim, fontSize: 12)),
                    const SizedBox(height: 6),
                    if (rows.isEmpty)
                      const Text('Noch keine Monatsbudgets. Unten „Bearbeiten“ oder unter Einstellungen → Datenübernahme → Finanzen die Einstellungen aus der Auswertung einlesen.'),
                    for (final r in rows)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(children: [
                          Expanded(flex: 4, child: Text(r.category, overflow: TextOverflow.ellipsis)),
                          Expanded(flex: 3, child: Text('${fmtEur(r.ist)} / ${fmtEur(r.soll)}', textAlign: TextAlign.right, style: const TextStyle(fontSize: 12))),
                          const SizedBox(width: 6),
                          SizedBox(width: 96, child: AmpelChip(r.status, level: const [0, 1, 3][r.level])),
                        ]),
                      ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                          onPressed: () => _editBudgets(context, all, budgetAll),
                          icon: const Icon(Icons.edit, size: 18),
                          label: const Text('Budgets bearbeiten')),
                    ),
                  ]),
                ),
                const SizedBox(height: 12),
                const RecurringCard(),
                const SizedBox(height: 12),
                SectionCard(
                  title: 'Fixkosten',
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if (fr.isEmpty)
                      const Text('Noch keine Fixkostenliste. Unter Einstellungen → Datenübernahme → Finanzen die Einstellungen aus der Auswertung einlesen.')
                    else ...[
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columnSpacing: 16,
                          headingRowHeight: 34,
                          dataRowMinHeight: 28,
                          dataRowMaxHeight: 34,
                          columns: [
                            const DataColumn(label: Text('Kategorie / Unterkategorie')),
                            if (month == null) for (final fy in fixYears) DataColumn(label: Text('$fy'), numeric: true),
                            if (month == null) const DataColumn(label: Text('Summe'), numeric: true),
                            for (final m in months) DataColumn(label: Text(monthLabel(m)), numeric: true),
                          ],
                          rows: [
                            for (final r in fr)
                              DataRow(cells: [
                                DataCell(Text('${r.category}${r.sub.isEmpty ? '' : ' · ${r.sub}'}')),
                                if (month == null) for (final fy in fixYears) DataCell(Text(fmtEur(r.byYear[fy] ?? 0))),
                                if (month == null) DataCell(Text(fmtEur(r.total))),
                                for (final m in months) DataCell(Text(fmtEur(r.byMonth[m] ?? 0))),
                              ]),
                            DataRow(cells: [
                              const DataCell(Text('Summe', style: TextStyle(fontWeight: FontWeight.bold))),
                              if (month == null)
                                for (final fy in fixYears)
                                  DataCell(Text(fmtEur(fr.fold<double>(0, (a, r) => a + (r.byYear[fy] ?? 0))),
                                      style: const TextStyle(fontWeight: FontWeight.bold))),
                              if (month == null)
                                DataCell(Text(fmtEur(fr.fold<double>(0, (a, r) => a + r.total)),
                                    style: const TextStyle(fontWeight: FontWeight.bold))),
                              for (final m in months)
                                DataCell(Text(fmtEur(fr.fold<double>(0, (a, r) => a + (r.byMonth[m] ?? 0))),
                                    style: const TextStyle(fontWeight: FontWeight.bold))),
                            ]),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text('Fixkostenquote ${month == null ? '$y' : '${monthNames[month! - 1]} $y'}: ${fmtPct(s.expenses == 0 ? null : fixThis / s.expenses)} der Ausgaben '
                          '(Fixkosten ${fmtEur(fixThis)} von ${fmtEur(s.expenses)}).'),
                    ],
                    Align(
                      alignment: Alignment.centerRight,
                      child: Wrap(spacing: 4, children: [
                        TextButton.icon(
                            onPressed: () => _editFix(context, FinanzenRepo.fixDefs(fs.data ?? const [])),
                            icon: const Icon(Icons.tune, size: 18),
                            label: const Text('Fixkosten bearbeiten')),
                        TextButton.icon(
                            onPressed: () => _addFix(context, all),
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Fixkosten ergänzen')),
                      ]),
                    ),
                  ]),
                ),
                const SizedBox(height: 12),
                SectionCard(
                  title: month == null ? 'Größte Einzelausgaben $y' : 'Größte Einzelausgaben ${monthNames[month! - 1]} $y',
                  child: Column(children: [
                    if (top.isEmpty) const Text('Keine Ausgaben.'),
                    for (final b in top)
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text('${catOf(b)}${b.note == null || b.note!.isEmpty ? '' : ' · ${b.note}'}',
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text(b.date ?? ''),
                        trailing: Text(fmtEur(b.amount), style: const TextStyle(fontWeight: FontWeight.w600)),
                        onTap: () => openBooking(context, booking: b),
                      ),
                  ]),
                ),
                const SizedBox(height: 40),
              ]);
            },
          ),
        ));
  }

  Future<void> _editBudgets(BuildContext context, List<Booking> all, Map<String, (double, bool)> budgets) async {
    final repo = Services.of(context).repo;
    final cats = {
      ...budgets.keys,
      for (final b in all) if (b.kind == kindExpense && b.source != sourceRideBookAfter2024) catOf(b),
    }.toList()
      ..sort();
    final ctl = {
      for (final c in cats) c: TextEditingController(text: budgets[c] == null ? '' : budgets[c]!.$1.toStringAsFixed(0))
    };
    final active = {for (final c in cats) c: budgets[c]?.$2 ?? true};
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Monatsbudgets'),
        content: SizedBox(
          width: 400,
          child: StatefulBuilder(
            builder: (ctx, setS) => ListView(shrinkWrap: true, children: [
              for (final c in cats)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(children: [
                    Expanded(
                      child: TextField(
                        controller: ctl[c],
                        enabled: active[c]!,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(labelText: c, suffixText: '€ / Monat', isDense: true),
                      ),
                    ),
                    Tooltip(
                      message: 'Budget für diese Kategorie an/aus',
                      child: Switch(value: active[c]!, onChanged: (v) => setS(() => active[c] = v)),
                    ),
                  ]),
                ),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Abbrechen')),
          FilledButton(
            onPressed: () async {
              for (final c in cats) {
                final v = double.tryParse(ctl[c]!.text.trim().replaceAll(',', '.'));
                final old = budgets[c];
                if ((old?.$1 ?? 0) != (v ?? 0) || (old != null && old.$2 != active[c])) {
                  await repo.setBudget(c, v, active: active[c]!);
                }
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
    for (final c in ctl.values) {
      c.dispose();
    }
  }

  Future<void> _editFix(BuildContext context, List<FixDef> defs) async {
    final repo = Services.of(context).repo;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Fixkosten bearbeiten'),
        content: SizedBox(
          width: 460,
          child: StreamBuilder<List<Entry>>(
            stream: repo.watchFixCosts(),
            builder: (context, snap) {
              final list = FinanzenRepo.fixDefs(snap.data ?? const [])
                ..sort((a, b) => '${a.category}${a.sub}'.compareTo('${b.category}${b.sub}'));
              if (list.isEmpty) return const Text('Noch keine Fixkosten.');
              return ListView(shrinkWrap: true, children: [
                Text(
                    'Ausgeschaltete Zeilen zählen nicht als Fixkosten (Liste, Summe und Quote). Mit einem Zeitraum zählt die Zeile nur für Buchungen in dieser Zeit, z. B. bei einem befristeten Kredit.',
                    style: TextStyle(color: AppColors.textDim, fontSize: 12)),
                const SizedBox(height: 8),
                for (final d in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(children: [
                      Switch(value: d.active, onChanged: (v) => repo.updateFix(d, active: v, from: d.from, to: d.to)),
                      Expanded(
                        child: InkWell(
                          onTap: () => _fixPeriod(ctx, d),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('${d.category}${d.sub.isEmpty ? '' : ' · ${d.sub}'}',
                                style: TextStyle(color: d.active ? null : AppColors.textDim)),
                            Text(
                                d.from == null && d.to == null
                                    ? 'unbefristet (antippen für Zeitraum)'
                                    : '${d.from == null ? 'seit Beginn' : 'ab ${dateFmt.format(DateTime.parse(d.from!))}'} '
                                        '${d.to == null ? 'ohne Ende' : 'bis ${dateFmt.format(DateTime.parse(d.to!))}'}',
                                style: TextStyle(color: AppColors.textDim, fontSize: 12)),
                          ]),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Aus der Liste entfernen',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          if (await confirm(ctx, 'Diese Zeile aus der Fixkostenliste entfernen? Die Buchungen bleiben.', ok: 'Entfernen')) {
                            if (ctx.mounted) await mitRueckgaengig(ctx, 'Zeile entfernt.', () => repo.removeFix(d.id));
                          }
                        },
                      ),
                    ]),
                  ),
              ]);
            },
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fertig'))],
      ),
    );
  }

  Future<void> _fixPeriod(BuildContext context, FixDef d) async {
    final repo = Services.of(context).repo;
    String? from = d.from, to = d.to;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text('Zeitraum: ${d.category}${d.sub.isEmpty ? '' : ' · ${d.sub}'}'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            DateField(label: 'Von (leer: seit Beginn)', value: from, onChanged: (v) => setS(() => from = v)),
            const SizedBox(height: 8),
            DateField(label: 'Bis (leer: ohne Ende)', value: to, onChanged: (v) => setS(() => to = v)),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Abbrechen')),
            FilledButton(
              onPressed: () async {
                await repo.updateFix(d, active: d.active, from: from, to: to);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Speichern'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addFix(BuildContext context, List<Booking> all) async {
    final repo = Services.of(context).repo;
    final pairs = {
      for (final b in all)
        if (b.kind == kindExpense && b.source != sourceRideBookAfter2024) '${catOf(b)}|${subOf(b)}'
    }.toList()
      ..sort();
    String? pick;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Fixkosten ergänzen'),
          content: DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: pick,
            decoration: const InputDecoration(labelText: 'Kategorie · Unterkategorie'),
            items: [for (final p in pairs) DropdownMenuItem(value: p, child: Text(p.replaceFirst('|', ' · '), overflow: TextOverflow.ellipsis))],
            onChanged: (v) => setS(() => pick = v),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Abbrechen')),
            FilledButton(
              onPressed: () async {
                if (pick == null) return;
                final i = pick!.indexOf('|');
                await repo.addFixCost(pick!.substring(0, i), pick!.substring(i + 1));
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Hinzufügen'),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ Datenprüfung

class CheckPage extends StatelessWidget {
  const CheckPage({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return _bookingsBuilder((context, all) => StreamBuilder<List<Entry>>(
        stream: repo.watchDismissed(),
        builder: (context, ds) => StreamBuilder<List<Choice>>(
          stream: repo.watchChoices('konto'),
          builder: (context, cs) {
            final known = {for (final c in cs.data ?? const <Choice>[]) c.label};
            final dismissedRows = [
              for (final e in ds.data ?? const <Entry>[])
                if (PlausiRepo.keysOf([e]).any((k) => k.startsWith('fin|'))) e
            ];
            final checks = runChecks(all, known, DateTime.now(), dismissed: PlausiRepo.keysOf(dismissedRows));
            final problems = checks.where((c) => !c.info && c.count > 0).length;
            return ListView(padding: const EdgeInsets.all(12), children: [
              AmpelChip(problems == 0 ? 'Alles in Ordnung' : '$problems Prüfungen mit Befund',
                  level: problems == 0 ? 0 : 2),
              const SizedBox(height: 8),
              for (final c in checks) _CheckTile(c, today: DateTime.now()),
              const SizedBox(height: 8),
              HiddenFindings(rows: dismissedRows, onChanged: () {}),
              const SizedBox(height: 40),
            ]);
          },
        )));
  }
}

class _CheckTile extends StatelessWidget {
  const _CheckTile(this.check, {required this.today});
  final FinCheck check;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final c = check;
    final icon = c.info
        ? Icon(Icons.info_outline, color: AppColors.textDim)
        : c.ok
            ? Icon(Icons.check_circle, color: _green)
            : Icon(c.level == 2 ? Icons.error : Icons.warning_amber, color: c.level == 2 ? _red : Colors.orange.shade800);
    final title = Text(c.info ? c.title : '${c.title}: ${c.ok ? 'in Ordnung' : c.count}');
    if (c.items.isEmpty) {
      return Card(child: ListTile(leading: icon, title: title));
    }
    return Card(
      child: ExpansionTile(
        leading: icon,
        title: title,
        children: [
          if (c.explain != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Align(alignment: Alignment.centerLeft, child: Text(c.explain!, style: TextStyle(color: AppColors.textDim, fontSize: 12.5))),
            ),
          for (final b in c.items.take(50))
            Row(children: [
              Expanded(child: BookingTile(booking: b, today: today)),
              if (c.dismissable)
                IconButton(
                  tooltip: c.explain != null ? 'Als erledigt markieren' : 'Kein Plausifehler',
                  icon: Icon(c.explain != null ? Icons.task_alt : Icons.visibility_off_outlined),
                  onPressed: () => Services.of(context)
                      .repo
                      .dismissFinding(FinCheck.keyOf(c.title, b), '${c.title}: ${b.date ?? b.year} ${b.category ?? ''} ${b.amount.toStringAsFixed(2)} €'),
                ),
            ]),
          if (c.items.length > 50)
            Padding(padding: const EdgeInsets.all(8), child: Text('… und ${c.items.length - 50} weitere')),
        ],
      ),
    );
  }
}
