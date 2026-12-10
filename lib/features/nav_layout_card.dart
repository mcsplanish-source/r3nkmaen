import 'package:material_ui/material_ui.dart';

import '../logic/nav_layout.dart';
import '../ui/services.dart';
import '../ui/shell.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

/// Einstellungen: Reihenfolge der Rubriken, die vier unteren Plätze am Handy und das Menü „Mehr“ (nur dieses Gerät).
class NavLayoutCard extends StatelessWidget {
  const NavLayoutCard({super.key});

  Future<void> _set(BuildContext context, NavLayout l) async {
    NavLayout.current.value = l;
    await Services.of(context).repo.setLocalValue(NavLayout.key, l.encode());
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Navigation',
      child: ValueListenableBuilder<NavLayout>(
        valueListenable: NavLayout.current,
        builder: (context, l, _) {
          Widget zeile(int dest) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: IconTheme(data: IconThemeData(color: AppColors.petrol), child: Shell.destIcon(dest)),
                title: Text(Shell.destLabel(dest)),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  IconButton(
                    tooltip: 'Nach oben',
                    icon: const Icon(Icons.arrow_upward),
                    onPressed: dest == l.order.first ? null : () => _set(context, l.moved(dest, -1)),
                  ),
                  IconButton(
                    tooltip: 'Nach unten',
                    icon: const Icon(Icons.arrow_downward),
                    onPressed: dest == l.order.last ? null : () => _set(context, l.moved(dest, 1)),
                  ),
                ]),
              );
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Text('Ordnen Sie die Rubriken mit den Pfeilen. Am Handy stehen die ersten vier unten in der Leiste, '
                'alle weiteren im Menü „Mehr“; am PC gilt dieselbe Reihenfolge im Seitenmenü. Das gilt nur für dieses Gerät.'),
            const SizedBox(height: 8),
            Text('Untere Leiste am Handy', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.petrol)),
            for (final d in l.unten) zeile(d),
            const Divider(),
            Text('Menü „Mehr“', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.petrol)),
            for (final d in l.mehr) zeile(d),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(onPressed: () => _set(context, NavLayout.standard), child: const Text('Zurücksetzen')),
            ),
          ]);
        },
      ),
    );
  }
}
