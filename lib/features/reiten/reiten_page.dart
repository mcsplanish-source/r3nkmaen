import 'package:material_ui/material_ui.dart';

import 'calendar_page.dart';
import 'horses_page.dart';
import 'import_page.dart';
import 'rides_page.dart';
import '../../ui/theme.dart';
import 'stats_page.dart';
import 'wissen_page.dart';

/// Bereich Reiten mit Reitern: Tagebuch, Pferde, Kalender, Turniere, Wissen, Auswertung, Übernahme.
class ReitenPage extends StatelessWidget {
  const ReitenPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 7,
      child: Column(
        children: [
          Material(
            color: AppColors.card,
            child: const TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: [
                Tab(text: 'Tagebuch'),
                Tab(text: 'Pferde'),
                Tab(text: 'Kalender'),
                Tab(text: 'Turniere'),
                Tab(text: 'Wissen'),
                Tab(text: 'Auswertung'),
                Tab(text: 'Übernahme'),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(
              physics: NeverScrollableScrollPhysics(),
              children: [
                RidesPage(),
                HorsesPage(),
                HorseCalendarPage(),
                TournamentsPage(),
                WissenPage(),
                ReitenStatsPage(),
                ReitenImportPage(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
