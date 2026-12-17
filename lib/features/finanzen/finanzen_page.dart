import 'package:material_ui/material_ui.dart';

import 'accounts_page.dart';
import 'bookings_page.dart';
import 'mm_import_page.dart';
import '../../ui/theme.dart';
import 'overview_page.dart';
import 'report_pages.dart';
import 'vergleich_page.dart';

/// Bereich Finanzen mit Reitern.
class FinanzenPage extends StatelessWidget {
  const FinanzenPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 9,
      child: Column(
        children: [
          Material(
            color: AppColors.card,
            child: const TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: [
                Tab(text: 'Übersicht'),
                Tab(text: 'Buchungen'),
                Tab(text: 'Jahresbericht'),
                Tab(text: 'Verlauf'),
                Tab(text: 'Vergleich'),
                Tab(text: 'Budget'),
                Tab(text: 'Konten'),
                Tab(text: 'Prüfung'),
                Tab(text: 'Übernahme'),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(
              physics: NeverScrollableScrollPhysics(),
              children: [
                FinOverviewPage(),
                BookingsPage(),
                YearReportPage(),
                TrendPage(),
                FinVergleichPage(),
                BudgetPage(),
                AccountsPage(),
                CheckPage(),
                FinImportPage(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
