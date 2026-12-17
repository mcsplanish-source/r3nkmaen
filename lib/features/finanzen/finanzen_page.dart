import 'package:material_ui/material_ui.dart';

import 'accounts_page.dart';
import 'bookings_page.dart';
import 'mm_import_page.dart';
import '../../ui/theme.dart';
import 'overview_page.dart';
import 'report_pages.dart';
import 'sparziele_page.dart';
import 'vergleich_page.dart';

/// Bereich Finanzen mit Reitern.
class FinanzenPage extends StatefulWidget {
  const FinanzenPage({super.key});

  /// Reiter „Budget“ (Budgets, Regelbuchungen, Fixkosten).
  static const budgetTab = 5;

  /// Reiter „Sparziele“ (ab 2.50).
  static const sparzieleTab = 6;

  /// Wunsch von außen (z. B. Suche), einen Reiter zu öffnen; wird nach dem Wechsel zurückgesetzt.
  static final tab = ValueNotifier<int?>(null);

  @override
  State<FinanzenPage> createState() => _FinanzenPageState();
}

class _FinanzenPageState extends State<FinanzenPage> with SingleTickerProviderStateMixin {
  late final TabController _tc = TabController(length: 10, vsync: this, initialIndex: FinanzenPage.tab.value ?? 0);

  @override
  void initState() {
    super.initState();
    _tc; // vor dem Zurücksetzen des Wunsches anlegen
    FinanzenPage.tab.addListener(_wish);
    _wish();
  }

  void _wish() {
    final t = FinanzenPage.tab.value;
    if (t == null) return;
    FinanzenPage.tab.value = null;
    if (t >= 0 && t < _tc.length) _tc.animateTo(t);
  }

  @override
  void dispose() {
    FinanzenPage.tab.removeListener(_wish);
    _tc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
        children: [
          Material(
            color: AppColors.card,
            child: TabBar(
              controller: _tc,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: [
                Tab(text: 'Übersicht'),
                Tab(text: 'Buchungen'),
                Tab(text: 'Jahresbericht'),
                Tab(text: 'Verlauf'),
                Tab(text: 'Vergleich'),
                Tab(text: 'Budget'),
                Tab(text: 'Sparziele'),
                Tab(text: 'Konten'),
                Tab(text: 'Prüfung'),
                Tab(text: 'Übernahme'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tc,
              physics: const NeverScrollableScrollPhysics(),
              children: const [
                FinOverviewPage(),
                BookingsPage(),
                YearReportPage(),
                TrendPage(),
                FinVergleichPage(),
                BudgetPage(),
                SparzielePage(),
                AccountsPage(),
                CheckPage(),
                FinImportPage(),
              ],
            ),
          ),
        ],
    );
  }
}
