import 'package:material_ui/material_ui.dart';

import '../features/finanzen/finanzen_page.dart';
import '../features/arbeit/arbeit_page.dart';
import '../features/auswertungen/auswertungen_page.dart';
import '../features/gesamtkalender_page.dart';
import '../features/sport/sport_page.dart';
import '../features/haushalt/haushalt_page.dart';
import '../features/home_page.dart';
import '../features/reiten/reiten_page.dart';
import '../features/design_page.dart';
import '../features/settings_page.dart';
import '../features/tasks_page.dart';
import '../features/hilfe_page.dart';
import '../features/search_page.dart';
import '../features/notizen/notizen_page.dart';
import '../data/write_guard.dart';
import '../logic/finance.dart';
import '../logic/nav_layout.dart';
import 'figuren.dart';
import 'horseshoe.dart';
import 'services.dart';
import 'theme.dart';

class _Dest {
  const _Dest(this.label, this.icon);
  final String label;
  final Widget icon;
}

/// Navigation: am PC eine Leiste links, am Handy eine Leiste unten.
class Shell extends StatefulWidget {
  const Shell({super.key});

  /// Die zuletzt gezeigte Seite (bleibt beim Wechsel des Farbschemas erhalten).
  static int lastIndex = 0;

  /// Springt zu einer Rubrik (z. B. aus der Datenprüfung); null, wenn die Shell nicht läuft.
  static void Function(int)? navigate;

  /// Platz des Bereichs „Design“ in der Navigation.
  static const designIndex = 12;

  static String destLabel(int i) => _ShellState.dests[i].label;
  static Widget destIcon(int i) => _ShellState.dests[i].icon;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _index = Shell.lastIndex;
  int get index => _index;
  set index(int v) {
    _index = v;
    Shell.lastIndex = v;
  }

  // Reihenfolge wie in der Navigation am PC.
  static final dests = <_Dest>[
    _Dest('Start', Icon(Icons.home_outlined)), // 0
    _Dest('Reiten', HorseshoeIcon()), // 1
    _Dest('Kalender', Icon(Icons.calendar_month_outlined)), // 2
    _Dest('Aufgaben', Icon(Icons.checklist)), // 3
    _Dest('Einstellungen', Icon(Icons.settings_outlined)), // 4
    _Dest('Sport', Icon(Icons.directions_run)), // 5
    _Dest('Finanzen', Icon(Icons.euro)), // 6
    _Dest('Arbeit', Icon(Icons.work_outline)), // 7
    _Dest('Haushalt', Icon(Icons.home_repair_service_outlined)), // 8
    _Dest('Auswertungen', Icon(Icons.assessment_outlined)), // 9
    _Dest('Hilfe', Icon(Icons.help_outline)), // 10
    _Dest('Notizen', Icon(Icons.sticky_note_2_outlined)), // 11
    _Dest('Design', Icon(Icons.palette_outlined)), // 12
  ];

  // Handy: vier Plätze unten, der Rest im Menü „Mehr“. Reihenfolge und Belegung stellt man in den
  // Einstellungen ein (NavLayout); am PC gilt dieselbe Reihenfolge im Seitenmenü.
  static List<int> get menuOrder => NavLayout.current.value.order;

  static List<int> get phoneMain => NavLayout.current.value.unten;

  @override
  void initState() {
    super.initState();
    Shell.navigate = (v) {
      if (mounted) setState(() => index = v);
    };
    NavLayout.current.addListener(_onNav);
  }

  void _onNav() {
    if (mounted) setState(() {});
  }

  bool _navLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_navLoaded) {
      _navLoaded = true;
      Services.of(context).repo.localValue(NavLayout.key).then((v) {
        NavLayout.current.value = NavLayout.parse(v);
      }).catchError((_) {});
    }
  }

  @override
  void dispose() {
    NavLayout.current.removeListener(_onNav);
    Shell.navigate = null;
    super.dispose();
  }

  Widget page(int i) => Column(children: [
        ValueListenableBuilder<bool>(
          valueListenable: writeProtected,
          builder: (context, on, _) => on
              ? Material(
                  color: AppColors.yellowText.withValues(alpha: 0.18),
                  child: ListTile(
                    dense: true,
                    leading: const Icon(Icons.lock_outline),
                    title: const Text('Schreibschutz ist an: Änderungen sind gesperrt.'),
                    trailing: TextButton(
                      onPressed: () => Services.of(context).repo.setWriteProtect(false),
                      child: const Text('Aufheben'),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        Expanded(child: _FinRulesScope(child: _page(i))),
      ]);

  Widget _page(int i) {
    switch (i) {
      case 0:
        return HomePage(goTo: (v) => setState(() => index = v));
      case 1:
        return const ReitenPage();
      case 2:
        return GesamtkalenderPage(goTo: (v) => setState(() => index = v));
      case 3:
        return const TasksPage();
      case 4:
        return const SettingsPage();
      case 5:
        return const SportPage();
      case 6:
        return const FinanzenPage();
      case 7:
        return const ArbeitPage();
      case 9:
        return const AuswertungenPage();
      case 10:
        return const HilfePage();
      case 11:
        return const NotizenPage();
      case 12:
        return const DesignPage();
      default:
        return const HaushaltPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 800;
    final title = dests[index].label;
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            _SideMenu(
              selected: index,
              onSelect: (i) => setState(() => index = i),
            ),
            Expanded(
              child: Column(
                children: [
                  _Header(title),
                  Expanded(child: page(index)),
                ],
              ),
            ),
          ],
        ),
      );
    }
    final main = phoneMain;
    final bottomIndex = main.contains(index) ? main.indexOf(index) : 4;
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: [
        IconButton(
          tooltip: 'Suchen',
          icon: const Icon(Icons.search),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SearchPage())),
        ),
      ]),
      body: page(index),
      bottomNavigationBar: NavigationBar(
        selectedIndex: bottomIndex,
        onDestinationSelected: (i) {
          if (i < NavLayout.slots) {
            setState(() => index = main[i]);
          } else {
            _openMore();
          }
        },
        destinations: [
          for (final i in main)
            NavigationDestination(icon: dests[i].icon, label: dests[i].label),
          const NavigationDestination(icon: Icon(Icons.menu), label: 'Mehr'),
        ],
      ),
    );
  }

  void _openMore() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cream,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
         child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final i in NavLayout.current.value.mehr)
              ListTile(
                leading: IconTheme(
                  data: IconThemeData(color: AppColors.petrol),
                  child: dests[i].icon,
                ),
                title: Text(dests[i].label),
                onTap: () {
                  Navigator.pop(c);
                  setState(() => index = i);
                },
              ),
          ],
        ),
       ),
      ),
    );
  }
}

/// Seitenmenü am PC: alle Einträge linksbündig, Einstellungen zuletzt.
class _SideMenu extends StatelessWidget {
  const _SideMenu({required this.selected, required this.onSelect});
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    // Breite wächst mit der Schriftgröße, damit „Auswertungen“ und „Einstellungen“ ganz lesbar bleiben.
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    return Container(
      width: 190 + (scale - 1) * 130,
      color: AppColors.petrolDark,
      child: SafeArea(
        right: false,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          children: [
            for (final i in _ShellState.menuOrder)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Material(
                  color: i == selected ? AppColors.petrol : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppStil.radius(8, 20)),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppStil.radius(8, 20)),
                    onTap: () => onSelect(i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                      child: IconTheme(
                        data: IconThemeData(
                          color: i == selected ? Colors.white : AppColors.railDim,
                          size: 22,
                        ),
                        child: Row(
                          children: [
                            _ShellState.dests[i].icon,
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _ShellState.dests[i].label,
                                style: TextStyle(
                                  color: i == selected ? Colors.white : AppColors.railDim,
                                  fontWeight: i == selected ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (AppStil.figurenSichtbar)
              const Padding(padding: EdgeInsets.only(top: 16), child: Center(child: FigurBild(Figur.baer, hoehe: 90, radius: 24))),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.petrolDark,
        borderRadius: AppStil.rund ? const BorderRadius.vertical(bottom: Radius.circular(20)) : null,
      ),
      padding: const EdgeInsets.only(left: 20, right: 8, top: 4, bottom: 4),
      child: Row(children: [
        Expanded(
            child: Text(title,
                style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold))),
        IconButton(
          tooltip: 'Suchen',
          icon: const Icon(Icons.search, color: Colors.white),
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SearchPage())),
        ),
      ]),
    );
  }
}


/// Lädt die Finanz-Rechenregeln (geplante Buchungen, ausgenommene Konten, Budget an/aus)
/// aus den Einstellungen und baut die Seite neu auf, wenn sie sich ändern.
class _FinRulesScope extends StatelessWidget {
  const _FinRulesScope({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Map<String, String>>(
      stream: Services.of(context).repo.watchSettings(),
      builder: (context, snap) {
        if (snap.hasData) FinRules.apply(snap.data!);
        final sig = '${FinRules.includePlanned}|${FinRules.budgetOn}|${(FinRules.excludedAccounts.toList()..sort()).join(',')}';
        return KeyedSubtree(key: ValueKey(sig), child: child);
      },
    );
  }
}
