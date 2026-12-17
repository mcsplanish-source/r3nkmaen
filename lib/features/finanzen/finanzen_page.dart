import 'package:material_ui/material_ui.dart';

import 'accounts_page.dart';
import 'bookings_page.dart';
import '../../ui/ordered_tabs.dart';
import 'overview_page.dart';
import 'report_pages.dart';
import 'sparziele_page.dart';
import 'vergleich_page.dart';

/// Bereich Finanzen mit Reitern. Die Übernahme (FinImportPage) steht seit 2.53.0 unter Einstellungen → Datenübernahme.
class FinanzenPage extends StatefulWidget {
  const FinanzenPage({super.key});

  /// Reiter „Budget“ (Budgets, Regelbuchungen, Fixkosten).
  static const budgetTab = 5;

  /// Reiter „Sparziele“ (ab 2.50).
  static const sparzieleTab = 6;

  /// Wunsch von außen (z. B. Suche), einen Reiter zu öffnen (Nummer in der Standardreihenfolge);
  /// wird nach dem Wechsel zurückgesetzt. Ausgeblendete Reiter werden nicht geöffnet.
  static final tab = ValueNotifier<int?>(null);

  static const _ids = ['uebersicht', 'buchungen', 'jahresbericht', 'verlauf', 'vergleich', 'budget', 'sparziele', 'konten', 'pruefung'];

  @override
  State<FinanzenPage> createState() => _FinanzenPageState();
}

class _FinanzenPageState extends State<FinanzenPage> {
  final ValueNotifier<String?> _wish = ValueNotifier(null);

  @override
  void initState() {
    super.initState();
    FinanzenPage.tab.addListener(_von);
    _von();
  }

  void _von() {
    final t = FinanzenPage.tab.value;
    if (t == null) return;
    FinanzenPage.tab.value = null;
    if (t >= 0 && t < FinanzenPage._ids.length) _wish.value = FinanzenPage._ids[t];
  }

  @override
  void dispose() {
    FinanzenPage.tab.removeListener(_von);
    _wish.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OrderedTabs(area: 'finanzen', wish: _wish, specs: const [
      TabSpec('uebersicht', 'Übersicht', FinOverviewPage()),
      TabSpec('buchungen', 'Buchungen', BookingsPage()),
      TabSpec('jahresbericht', 'Jahresbericht', YearReportPage()),
      TabSpec('verlauf', 'Verlauf', TrendPage()),
      TabSpec('vergleich', 'Vergleich', FinVergleichPage()),
      TabSpec('budget', 'Budget', BudgetPage()),
      TabSpec('sparziele', 'Sparziele', SparzielePage()),
      TabSpec('konten', 'Konten', AccountsPage()),
      TabSpec('pruefung', 'Prüfung', CheckPage()),
    ]);
  }
}
