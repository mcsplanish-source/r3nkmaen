import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/vorlagen_repo.dart';
import '../ui/services.dart';
import '../ui/widgets.dart';
import 'arbeit/work_widgets.dart' show askFields;
import '../ui/rueckgaengig.dart';

/// Fragt nach dem Namen einer neuen Vorlage.
Future<String?> askTemplateName(BuildContext context, String suggestion) async {
  final r = await askFields(context, 'Als Vorlage speichern', [('Name der Vorlage', suggestion)]);
  final n = r?.first.trim() ?? '';
  return n.isEmpty ? null : n;
}

/// Liste der Vorlagen eines Typs zum Auswählen; mit Papierkorb zum Löschen.
Future<Entry?> pickTemplate(BuildContext context, String type) async {
  final repo = Services.of(context).repo;
  return showDialog<Entry>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Aus Vorlage'),
      content: SizedBox(
        width: 420,
        child: StreamBuilder<List<Entry>>(
          stream: repo.watchTemplates(type),
          builder: (c, snap) {
            final list = snap.data ?? const <Entry>[];
            if (list.isEmpty) {
              return const Text('Noch keine Vorlagen. Speichern Sie zuerst einen Eintrag „Als Vorlage“.');
            }
            return ListView(shrinkWrap: true, children: [
              for (final e in list)
                ListTile(
                  title: Text(e.title),
                  onTap: () => Navigator.pop(ctx, e),
                  trailing: IconButton(
                    tooltip: 'Vorlage löschen',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      if (await confirm(ctx, 'Vorlage „${e.title}“ löschen? Bereits angelegte Einträge bleiben.', ok: 'Löschen')) {
                        if (ctx.mounted) await mitRueckgaengig(ctx, 'Vorlage gelöscht.', () => repo.deleteTemplate(e.id));
                      }
                    },
                  ),
                ),
            ]);
          },
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Schließen'))],
    ),
  );
}
