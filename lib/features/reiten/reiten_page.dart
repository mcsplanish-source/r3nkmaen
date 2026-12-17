import 'package:material_ui/material_ui.dart';

import 'calendar_page.dart';
import 'horses_page.dart';
import 'rides_page.dart';
import '../../logic/sportjahr.dart';
import '../../ui/theme.dart';
import '../sport/sportjahr_page.dart';
import 'stats_page.dart';
import 'wissen_page.dart';

/// Bereich Reiten mit Reitern: Tagebuch, Pferde, Kalender, Turniere, Wissen, Auswertung, Jahr.
/// Die Excel-Übernahme steht seit 2.53.0 unter Einstellungen → Datenübernahme.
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
                Tab(text: 'Jahr'),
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
                SportJahrTab(startArt: SjArt.reiten),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
