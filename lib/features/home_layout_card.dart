import 'package:material_ui/material_ui.dart';

import '../logic/home_layout.dart';
import '../logic/plan_anzeige.dart';
import '../ui/services.dart';
import '../ui/widgets.dart';

/// Einstellungen: Karten der Startseite ein-/ausschalten und ordnen (nur dieses Gerät).
class HomeLayoutCard extends StatefulWidget {
  const HomeLayoutCard({super.key});

  @override
  State<HomeLayoutCard> createState() => _HomeLayoutCardState();
}

class _HomeLayoutCardState extends State<HomeLayoutCard> {
  Future<void> _set(HomeLayout l) async {
    HomeLayout.current.value = l;
    await Services.of(context).repo.setLocalValue(HomeLayout.key, l.encode());
  }

  Future<void> _setPlan(PlanAnzeige p, String key, bool an) async {
    PlanAnzeige.current.value = p;
    await Services.of(context).repo.setLocalValue(key, an ? '1' : '0');
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Startseite',
      child: ValueListenableBuilder<HomeLayout>(
        valueListenable: HomeLayout.current,
        builder: (context, l, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Schalten Sie Karten der Startseite ein oder aus und ordnen Sie sie mit den Pfeilen. '
                'Das gilt nur für dieses Gerät. Suche und Sicherungs-Erinnerung bleiben immer sichtbar.'),
            for (final c in l.order)
              Row(children: [
                Expanded(
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(c.label),
                    value: !l.hidden.contains(c),
                    onChanged: (_) => _set(l.toggled(c)),
                  ),
                ),
                IconButton(
                  tooltip: 'Nach oben',
                  icon: const Icon(Icons.arrow_upward),
                  onPressed: c == l.order.first ? null : () => _set(l.moved(c, -1)),
                ),
                IconButton(
                  tooltip: 'Nach unten',
                  icon: const Icon(Icons.arrow_downward),
                  onPressed: c == l.order.last ? null : () => _set(l.moved(c, 1)),
                ),
              ]),
            const Divider(),
            const Text('Geplante Sporteinheiten (zurückhaltend, Standard: aus)', style: TextStyle(fontWeight: FontWeight.w600)),
            ValueListenableBuilder<PlanAnzeige>(
              valueListenable: PlanAnzeige.current,
              builder: (context, p, _) => Column(children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('In „Heute“ und den nächsten Tagen'),
                  value: p.start,
                  onChanged: (v) => _setPlan(p.copyWith(start: v), PlanAnzeige.keyStart, v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('In den Hinweisen (vergangene, nicht nachgetragene)'),
                  value: p.hinweise,
                  onChanged: (v) => _setPlan(p.copyWith(hinweise: v), PlanAnzeige.keyHinweise, v),
                ),
              ]),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(onPressed: () => _set(HomeLayout.standard), child: const Text('Zurücksetzen')),
            ),
          ],
        ),
      ),
    );
  }
}
