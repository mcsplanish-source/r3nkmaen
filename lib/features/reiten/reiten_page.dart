import 'package:material_ui/material_ui.dart';

import 'calendar_page.dart';
import 'horses_page.dart';
import 'rides_page.dart';
import '../../logic/sportjahr.dart';
import '../../ui/ordered_tabs.dart';
import '../sport/sportjahr_page.dart';
import 'stats_page.dart';
import 'wissen_page.dart';

/// Bereich Reiten: Tagebuch, Pferde, Kalender, Turniere, Wissen, Auswertung, Jahr (Reihenfolge einstellbar).
/// Die Excel-Übernahme steht seit 2.53.0 unter Einstellungen → Datenübernahme.
class ReitenPage extends StatelessWidget {
  const ReitenPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const OrderedTabs(area: 'reiten', specs: [
      TabSpec('tagebuch', 'Tagebuch', RidesPage()),
      TabSpec('pferde', 'Pferde', HorsesPage()),
      TabSpec('kalender', 'Kalender', HorseCalendarPage()),
      TabSpec('turniere', 'Turniere', TournamentsPage()),
      TabSpec('wissen', 'Wissen', WissenPage()),
      TabSpec('auswertung', 'Auswertung', ReitenStatsPage()),
      TabSpec('jahr', 'Jahr', SportJahrTab(startArt: SjArt.reiten)),
    ]);
  }
}
