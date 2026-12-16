import 'package:material_ui/material_ui.dart';

import '../ui/services.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

/// Design: Farbschema wählen (nur dieses Gerät).
class AussehenCard extends StatelessWidget {
  const AussehenCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Services.of(context).theme;
    if (theme == null) return const SizedBox.shrink();
    return SectionCard(
      title: 'Aussehen',
      child: RadioGroup<String>(
        groupValue: theme.mode,
        onChanged: (v) {
          if (v != null) theme.setMode(v);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final p in Palette.all)
              RadioListTile<String>(
                dense: true,
                contentPadding: EdgeInsets.zero,
                value: p.id,
                title: Text(p.name),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 2),
              child: Text('Wolken-Schemen (nach den Bildern)', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.petrol)),
            ),
            for (final p in Palette.wolken)
              RadioListTile<String>(
                dense: true,
                contentPadding: EdgeInsets.zero,
                value: p.id,
                title: Text(p.name),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 2),
              child: Text('Farbschemen aus Kal3nder', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.petrol)),
            ),
            for (final p in Palette.kal3nder)
              RadioListTile<String>(
                dense: true,
                contentPadding: EdgeInsets.zero,
                value: p.id,
                title: Text(p.name),
              ),
            const RadioListTile<String>(
              dense: true,
              contentPadding: EdgeInsets.zero,
              value: ThemeController.systemId,
              title: Text('System folgen (Dunkel, wenn das Gerät dunkel ist)'),
            ),
            Text('Das Schwarz-Schema spart bei OLED-Handys Akku.', style: TextStyle(color: AppColors.textDim)),
            const Divider(),
            SwitchListTile(
              key: const ValueKey('figuren'),
              contentPadding: EdgeInsets.zero,
              title: const Text('Figuren aus den Bildern zeigen'),
              subtitle: const Text('Mädchen, Wolkenmännchen, Bär und Pferd auf der Startseite, in leeren Listen und auf dem Sperrbildschirm. Nur in den Wolken-Schemen.'),
              value: theme.figuren,
              onChanged: theme.setFiguren,
            ),
          ],
        ),
      ),
    );
  }
}
