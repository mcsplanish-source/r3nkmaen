import 'package:material_ui/material_ui.dart';

import '../ui/theme.dart';
import 'aussehen_card.dart';
import 'form_card.dart';
import 'schrift_card.dart';
import 'home_layout_card.dart';
import 'nav_layout_card.dart';
import '../ui/figuren.dart';

/// Eigener Bereich direkt nach den Einstellungen: alles zu Aussehen und Anordnung.
/// Hier stehen Farbschema, Startseite und Navigation; die Einstellungen bleiben dadurch kürzer.
class DesignPage extends StatelessWidget {
  const DesignPage({super.key, this.eigeneSeite = false});

  /// Wahr, wenn die Seite per Navigator geöffnet wurde (mit eigener Kopfleiste).
  final bool eigeneSeite;

  @override
  Widget build(BuildContext context) {
    final body = ListView(
      padding: const EdgeInsets.all(12),
      children: [
        FigurBanner(Figur.start),
        const SizedBox(height: 12),
        const FormCard(),
        const SizedBox(height: 12),
        const SchriftCard(),
        const SizedBox(height: 12),
        const AussehenCard(),
        const SizedBox(height: 12),
        const HomeLayoutCard(),
        const SizedBox(height: 12),
        const NavLayoutCard(),
      ],
    );
    if (!eigeneSeite) return body;
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(title: const Text('Design')),
      body: body,
    );
  }
}
