import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/erinnerung.dart';

/// Zeigt fällige Erinnerungen am PC. Ergebnis `true`: in zehn Minuten erneut erinnern.
Future<bool> zeigeErinnerungen(BuildContext context, List<Erinnerung> liste) async {
  try {
    await SystemSound.play(SystemSoundType.alert);
  } catch (_) {}
  if (!context.mounted) return false;
  final r = await showDialog<bool>(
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
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('In 10 Minuten erneut')),
        FilledButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('OK')),
      ],
    ),
  );
  return r ?? false;
}
