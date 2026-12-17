import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/erinnerung.dart';

/// Zeigt fällige Erinnerungen am PC. Ergebnis: nach dieser Zeit erneut erinnern (Schlummern),
/// `null` bei „OK“.
Future<Duration?> zeigeErinnerungen(BuildContext context, List<Erinnerung> liste) async {
  try {
    await SystemSound.play(SystemSoundType.alert);
  } catch (_) {}
  if (!context.mounted) return null;
  return showDialog<Duration>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.notifications_active_outlined),
      title: Text(liste.length == 1 ? 'Erinnerung' : '${liste.length} Erinnerungen'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final e in liste)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(e.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                    if (e.text.isNotEmpty) Text(e.text),
                  ]),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, const Duration(minutes: 10)), child: const Text('In 10 Minuten erneut')),
        TextButton(onPressed: () => Navigator.pop(ctx, const Duration(hours: 1)), child: const Text('In 1 Stunde erneut')),
        FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
      ],
    ),
  );
}
