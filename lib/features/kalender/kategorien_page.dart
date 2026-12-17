import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/kalender_repo.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../reiten/forms.dart';
import '../../ui/rueckgaengig.dart';

/// Terminkategorien: Name und Farbe, anlegen, ändern, löschen.
class KategorienPage extends StatelessWidget {
  const KategorienPage({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return Scaffold(
      appBar: AppBar(title: const Text('Terminkategorien')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => editKategorie(context),
        icon: const Icon(Icons.add),
        label: const Text('Kategorie'),
      ),
      body: StreamBuilder<List<CalCategory>>(
        stream: repo.watchCalCategories(),
        builder: (context, snap) {
          final cats = snap.data ?? const <CalCategory>[];
          if (cats.isEmpty) return const EmptyNote('Noch keine Kategorien.');
          return ListView(padding: const EdgeInsets.fromLTRB(12, 12, 12, 90), children: [
            for (final k in cats)
              Card(
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: Color(k.color), radius: 12),
                  title: Text(k.name),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => editKategorie(context, k),
                ),
              ),
            const SizedBox(height: 8),
            Text('Gelöschte Kategorien: Ihre Termine bleiben erhalten und erscheinen grau.',
                style: TextStyle(fontSize: 12, color: AppColors.textDim)),
          ]);
        },
      ),
    );
  }
}

Future<void> editKategorie(BuildContext context, [CalCategory? k]) async {
  final repo = Services.of(context).repo;
  final name = TextEditingController(text: k?.name ?? '');
  var color = k?.color ?? categoryPalette.first;
  await showDialog<void>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setS) => AlertDialog(
        title: Text(k == null ? 'Neue Kategorie' : 'Kategorie bearbeiten'),
        content: SizedBox(
          width: 360,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            TextField(controller: name, autofocus: k == null, style: inputTextStyle, decoration: const InputDecoration(labelText: 'Name')),
            const SizedBox(height: 12),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final p in categoryPalette)
                InkWell(
                  onTap: () => setS(() => color = p),
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Color(p),
                      shape: BoxShape.circle,
                      border: Border.all(color: p == color ? AppColors.text : Colors.transparent, width: 3),
                    ),
                  ),
                ),
            ]),
          ]),
        ),
        actions: [
          if (k != null)
            TextButton(
              onPressed: () async {
                if (!await confirm(c, 'Kategorie „${k.name}“ löschen? Die Termine bleiben erhalten.', ok: 'Löschen')) return;
                if (c.mounted) await mitRueckgaengig(c, 'Kategorie gelöscht.', () => repo.deleteCalCategory(k.id));
                if (c.mounted) Navigator.pop(c);
              },
              child: Text('Löschen', style: TextStyle(color: AppColors.redText)),
            ),
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
          FilledButton(
            onPressed: () async {
              if (name.text.trim().isEmpty) return;
              await repo.saveCalCategory(id: k?.id, name: name.text, color: color, inStats: k?.inStats ?? true);
              if (c.mounted) Navigator.pop(c);
            },
            child: const Text('Speichern'),
          ),
        ],
      ),
    ),
  );
}
