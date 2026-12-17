import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'theme.dart';

final dateFmt = DateFormat('dd.MM.yyyy', 'de_DE');
final longDateFmt = DateFormat('EEEE, d. MMMM yyyy', 'de_DE');

String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime? parseIso(String? s) => s == null || s.isEmpty ? null : DateTime.tryParse(s);

/// Karte mit Titelleiste für die Startseite und Einstellungen.
class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.title, required this.child, this.accent});
  final String title;
  final Widget child;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final rund = AppStil.rund;
    final farbe = accent ?? AppColors.petrol;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (rund)
            // Rund: weiche Titelzeile in der Farbe der Karte, ohne harten Balken.
            Container(
              color: farbe.withValues(alpha: AppColors.current.dark ? 0.22 : 0.12),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Text(title, style: TextStyle(color: AppColors.current.dark ? AppColors.text : farbe, fontWeight: FontWeight.bold, fontSize: 15)),
            )
          else
            Container(
              color: farbe,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          Padding(padding: EdgeInsets.all(rund ? 18 : 14), child: child),
        ],
      ),
    );
  }
}

/// Ampel-Hinweis (grün, gelb, orange, rot) wie in den Excel-Mappen.
class AmpelChip extends StatelessWidget {
  const AmpelChip(this.text, {super.key, this.level = 0});
  final String text;
  final int level; // 0 grün, 1 gelb, 2 orange, 3 rot

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (level) {
      0 => (AppColors.green, AppColors.greenText),
      1 => (AppColors.yellow, AppColors.yellowText),
      2 => (AppColors.orange, AppColors.orangeText),
      _ => (AppColors.red, AppColors.redText),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

/// Seite für Bereiche, die in einer späteren Etappe gebaut werden.
class ComingSoonPage extends StatelessWidget {
  const ComingSoonPage({super.key, required this.title, required this.etappe, required this.icon, this.text});
  final String title;
  final String etappe;
  final IconData icon;
  final String? text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.textDim),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('kommt in $etappe',
                style: TextStyle(color: AppColors.textDim, fontSize: 16)),
            if (text != null) ...[
              const SizedBox(height: 12),
              Text(text!, textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    );
  }
}

/// Ja/Nein-Abfrage. Löschabfragen (Knopf „Löschen“ oder „Entfernen“) sehen überall gleich aus:
/// Titel „Wirklich löschen?“, Knopf in Warnfarbe.
Future<bool> confirm(BuildContext context, String question, {String ok = 'Ja'}) async {
  final del = ok == 'Löschen' || ok == 'Entfernen';
  final r = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: del ? Text(ok == 'Löschen' ? 'Wirklich löschen?' : 'Wirklich entfernen?') : null,
      content: Text(question),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Abbrechen')),
        FilledButton(
          style: del ? FilledButton.styleFrom(backgroundColor: AppColors.redText, foregroundColor: Colors.white) : null,
          onPressed: () => Navigator.pop(c, true),
          child: Text(ok),
        ),
      ],
    ),
  );
  return r ?? false;
}

/// Sicherheitsabfrage vor dem Löschen. [was] z. B. „Diese Buchung“; [detail] ersetzt den Standardtext.
Future<bool> confirmDelete(BuildContext context, String was, {String? detail}) =>
    confirm(context, detail ?? '$was wirklich löschen?', ok: 'Löschen');

void toast(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Gibt einem Auswahlfeld (Dropdown) mindestens [minWidth], lässt es aber so breit werden,
/// wie sein längster Eintrag braucht. So werden Jahreszahlen, Monate und Namen nicht
/// abgeschnitten, auch nicht bei größerer Schrift (Windows-Textgröße, Einstellung Schriftgröße).
/// Mehr Platz als vorhanden nimmt es nie: dann kürzt der Eintrag mit „…“.
class PassendeBreite extends StatelessWidget {
  const PassendeBreite({super.key, required this.minWidth, this.maxWidth = double.infinity, required this.child});
  final double minWidth;
  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scale = maxWidth.isFinite ? MediaQuery.textScalerOf(context).scale(1) : 1.0;
    // ConstrainedBox bleibt in den Grenzen des Elternteils: auf schmalen Bildschirmen nie breiter als die Zeile.
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: minWidth, maxWidth: maxWidth * scale),
      child: IntrinsicWidth(child: child),
    );
  }
}

/// Feste Breite, die mit der Schriftgröße wächst (für Eingabefelder mit Beschriftung wie „km von“).
/// Bei Schrift ×1,0 genau [width]; nie breiter als die Zeile.
class SchriftBreite extends StatelessWidget {
  const SchriftBreite({super.key, required this.width, required this.child});
  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    return ConstrainedBox(
      constraints: BoxConstraints.tightFor(width: width * scale),
      child: child,
    );
  }
}
