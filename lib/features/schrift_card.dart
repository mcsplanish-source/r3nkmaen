import 'package:material_ui/material_ui.dart';

import '../ui/services.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

/// Design: Schriftgröße der ganzen App (ab 2.50.0), nur dieses Gerät.
/// Wirkt zusätzlich zur Schriftgröße, die am Handy oder unter Windows eingestellt ist.
class SchriftCard extends StatelessWidget {
  const SchriftCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Services.of(context).theme;
    if (theme == null) return const SizedBox.shrink();
    return SectionCard(
      title: 'Schriftgröße',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final (f, name) in AppStil.schriftStufen)
              ChoiceChip(
                key: ValueKey('schrift-$f'),
                label: Text(name, style: TextStyle(fontSize: 14 * f / AppStil.schrift)),
                selected: theme.schrift == f,
                onSelected: (_) => theme.setSchrift(f),
              ),
          ]),
          const SizedBox(height: 8),
          Text(
            'Gilt für die ganze App auf diesem Gerät, zusätzlich zur Schriftgröße von Handy oder Windows. '
            'Auswahlfelder und Kacheln wachsen mit. Das Widget auf dem Startbildschirm des Handys hat eine eigene Schriftgröße unter Einstellungen → Erinnerungen und Widget.',
            style: TextStyle(color: AppColors.textDim),
          ),
        ],
      ),
    );
  }
}
