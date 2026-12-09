import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/defaults.dart';
import '../ui/services.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

/// Übersicht aller Auswahllisten.
class ListsPage extends StatelessWidget {
  const ListsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Auswahllisten')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('Diese Listen füllen die Auswahlfelder im ganzen Programm. '
                'Neue Begriffe stehen sofort überall zur Auswahl.'),
          ),
          for (final def in defaultLists)
            Card(
              child: ListTile(
                title: Text(def.title),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => ChoiceListPage(def: def)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Eine Liste bearbeiten: hinzufügen, umbenennen, sortieren, ausblenden.
class ChoiceListPage extends StatelessWidget {
  const ChoiceListPage({super.key, required this.def});
  final ListDef def;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return Scaffold(
      appBar: AppBar(title: Text(def.title)),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.petrol,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Neuer Eintrag'),
        onPressed: () async {
          final text = await _askText(context, 'Neuer Eintrag', '');
          if (text != null) await repo.addChoice(def.key, text);
        },
      ),
      body: StreamBuilder<List<Choice>>(
        stream: repo.watchChoices(def.key),
        builder: (context, snap) {
          final items = snap.data ?? const <Choice>[];
          if (items.isEmpty) {
            return const Center(child: Text('Noch keine Einträge. Unten rechts hinzufügen.'));
          }
          return ReorderableListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
            itemCount: items.length,
            onReorderItem: (oldI, newI) {
              final list = [...items];
              list.insert(newI, list.removeAt(oldI));
              repo.reorderChoices(list.map((e) => e.id).toList());
            },
            itemBuilder: (context, i) {
              final c = items[i];
              return Card(
                key: ValueKey(c.id),
                child: ListTile(
                  title: Text(c.label,
                      style: TextStyle(color: c.hidden ? AppColors.textDim : null)),
                  subtitle: c.hidden ? const Text('ausgeblendet') : null,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: c.hidden ? 'Einblenden' : 'Ausblenden',
                        icon: Icon(c.hidden ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => repo.updateChoice(c.id, hidden: !c.hidden),
                      ),
                      IconButton(
                        tooltip: 'Umbenennen',
                        icon: const Icon(Icons.edit),
                        onPressed: () async {
                          final text = await _askText(context, 'Umbenennen', c.label);
                          if (text != null) await repo.updateChoice(c.id, label: text);
                        },
                      ),
                      ReorderableDragStartListener(
                        index: i,
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(Icons.drag_handle),
                        ),
                      ),
                    ],
                  ),
                  onLongPress: () async {
                    if (await confirm(context, '„${c.label}“ aus der Liste löschen?', ok: 'Löschen')) {
                      await repo.deleteChoice(c.id);
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

Future<String?> _askText(BuildContext context, String title, String initial) {
  final ctrl = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        style: inputTextStyle,
        onSubmitted: (v) => Navigator.pop(c, v.trim().isEmpty ? null : v.trim()),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
        FilledButton(
          onPressed: () => Navigator.pop(c, ctrl.text.trim().isEmpty ? null : ctrl.text.trim()),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
