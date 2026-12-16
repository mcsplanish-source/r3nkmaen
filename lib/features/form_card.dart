import 'package:material_ui/material_ui.dart';

import '../ui/services.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

/// Design: Form der Oberfläche, „Klassisch“ (wie bisher) oder „Rund“ (große Rundungen, mehr Luft).
/// Gilt für alle Farbschemen und nur für dieses Gerät.
class FormCard extends StatelessWidget {
  const FormCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Services.of(context).theme;
    if (theme == null) return const SizedBox.shrink();
    return SectionCard(
      title: 'Form',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<bool>(
            key: const ValueKey('form'),
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: false, label: Text('Klassisch'), icon: Icon(Icons.crop_square)),
              ButtonSegment(value: true, label: Text('Rund'), icon: Icon(Icons.circle_outlined)),
            ],
            selected: {theme.rund},
            onSelectionChanged: (v) => theme.setRund(v.first),
          ),
          const SizedBox(height: 8),
          Text(
            'Klassisch: wie bisher, eckiger mit farbigen Titelbalken. Rund: größere Rundungen, weiche Titelzeilen und mehr Luft. '
            'Alle Farbschemen und Daten bleiben unverändert.',
            style: TextStyle(color: AppColors.textDim),
          ),
        ],
      ),
    );
  }
}
