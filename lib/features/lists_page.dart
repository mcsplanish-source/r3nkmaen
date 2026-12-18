import 'package:material_ui/material_ui.dart';

import '../data/auswahl_pflege.dart';
import '../data/db.dart';
import '../data/defaults.dart';
import '../ui/services.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'reiten/forms.dart';

/// Listen, die in der App nicht mehr verwendet werden (bleiben in der Datenbank, stehen aber
/// nicht mehr in der Übersicht).
const retiredLists = {'thema', 'ausgabeKategorie'};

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
                'Neue Begriffe stehen sofort überall zur Auswahl. Umbenennen ändert den Namen auch in allen '
                'bisherigen Einträgen. Löschen nimmt einen Begriff nur aus der Auswahl, alte Einträge behalten ihn.'),
          ),
          for (final def in defaultLists.where((d) => !retiredLists.contains(d.key)))
            Card(
              child: ListTile(
                title: Text(def.title),
                subtitle: abgeleiteteListen.contains(def.key) ? const Text('Aus Ihren Einträgen, zum Umbenennen und Zusammenführen') : null,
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

/// Eine Liste bearbeiten: hinzufügen, umbenennen, zusammenführen, sortieren, ausblenden, löschen.
class ChoiceListPage extends StatefulWidget {
  const ChoiceListPage({super.key, required this.def});
  final ListDef def;

  @override
  State<ChoiceListPage> createState() => _ChoiceListPageState();
}

class _ChoiceListPageState extends State<ChoiceListPage> {
  Future<Map<String, int>>? _uses;

  String get _key => widget.def.key;
  bool get _isCategory => _key == 'finKategorie';
  String? get _subOf => finUnterCategory(_key);

  /// Liste ohne eigene Einträge: ergibt sich nur aus den bisherigen Einträgen (Übungen, Sportarten).
  bool get _derived => abgeleiteteListen.contains(_key);

  void _reload() {
    if (!mounted) return;
    final next = Services.of(context).repo.usedValues(_key);
    setState(() {
      _uses = next;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _uses ??= Services.of(context).repo.usedValues(_key);
  }

  void _show(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  /// Fragt bei Einträgen vor dem Abschlusstag nach. null: abgebrochen.
  Future<bool?> _askClosed(int locked) async {
    if (locked == 0) return false;
    final ok = await confirm(
        context,
        '$locked Einträge liegen vor dem Abschlusstag. Sollen sie den neuen Namen trotzdem bekommen? '
        'Beträge und Daten bleiben unverändert.',
        ok: 'Mitändern');
    return ok ? true : null;
  }

  /// Benennt [from] in allen Einträgen um (Listeneintrag [c] oder nur alter Begriff).
  Future<void> _rename(Choice? c, String from, Map<String, int> uses, List<Choice> items) async {
    final repo = Services.of(context).repo;
    final backup = Services.of(context).backup;
    final text = await _askText(context, 'Umbenennen', from,
        hint: (uses[from] ?? 0) > 0 ? 'Der neue Name gilt auch in ${uses[from]} bisherigen Einträgen.' : null);
    if (text == null || text == from || !mounted) return;
    if ((items.any((x) => x.id != c?.id && x.label == text) || (uses.containsKey(text) && text != from)) &&
        !await confirm(context, '„$text“ gibt es schon. „$from“ damit zusammenführen? '
            'Alle Einträge mit „$from“ heißen dann „$text“.', ok: 'Zusammenführen')) {
      return;
    }
    final closed = await _askClosed(await repo.lockedUses(_key, from));
    if (closed == null) return;
    try {
      // Sammel-Umbenennen im Sport: vorher sichern, wie vor dem Einlesen von Dateien.
      if (_derived) await backup.create('vor-umbenennen');
      if (c != null) {
        await repo.updateChoice(c.id, label: text, includeClosed: closed);
      } else {
        await repo.renameInRecords(_key, from, text, includeClosed: closed);
      }
    } on StateError catch (e) {
      _show(e.message);
    }
    _reload();
  }

  Future<void> _delete(Choice c, Map<String, int> uses, List<Choice> items) async {
    final repo = Services.of(context).repo;
    final n = uses[c.label] ?? 0;
    final others = [for (final x in items) if (x.id != c.id) x.label];
    final choice = await showDialog<String>(
      context: context,
      builder: (d) => SimpleDialog(
        title: Text('„${c.label}“ löschen'),
        children: [
          if (n > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text('„${c.label}“ steht in $n bisherigen Einträgen.'),
            ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(d, ''),
            child: const Text('Nur aus der Auswahl entfernen (bisherige Einträge behalten den Namen)'),
          ),
          if (n > 0 && others.isNotEmpty)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(d, '>'),
              child: const Text('Löschen und bisherige Einträge auf einen anderen Begriff umhängen …'),
            ),
          SimpleDialogOption(onPressed: () => Navigator.pop(d), child: const Text('Abbrechen')),
        ],
      ),
    );
    if (choice == null || !mounted) return;
    if (choice.isEmpty) {
      await repo.deleteChoiceTo(c.id);
      _reload();
      return;
    }
    final target = await _pick(context, 'Umhängen auf', others);
    if (target == null || !mounted) return;
    final closed = await _askClosed(await repo.lockedUses(_key, c.label));
    if (closed == null) return;
    try {
      await repo.deleteChoiceTo(c.id, moveTo: target, includeClosed: closed);
    } on StateError catch (e) {
      _show(e.message);
    }
    _reload();
  }

  Future<void> _moveSub(String sub) async {
    final repo = Services.of(context).repo;
    final from = _subOf!;
    final cats = [for (final l in await repo.choiceLabels('finKategorie')) if (l != from) l];
    if (!mounted) return;
    if (cats.isEmpty) return _show('Es gibt keine andere Kategorie.');
    final to = await _pick(context, '„$sub“ verschieben nach', cats);
    if (to == null || !mounted) return;
    final closed = await _askClosed(await repo.lockedSubUses(from, sub));
    if (closed == null) return;
    try {
      await repo.moveSubcategory(from, sub, to, includeClosed: closed);
      _show('„$sub“ steht jetzt unter „$to“.');
    } on StateError catch (e) {
      _show(e.message);
    }
    _reload();
  }

  void _openSubs(String category) => Navigator.of(context)
      .push(MaterialPageRoute<void>(
          builder: (_) => ChoiceListPage(def: ListDef('$finUnterPrefix$category', 'Unterkategorien: $category', const []))))
      .then((_) => _reload());

  Widget _menu(Choice c, Map<String, int> uses, List<Choice> items) => PopupMenuButton<String>(
        tooltip: 'Mehr',
        onSelected: (v) {
          switch (v) {
            case 'rename':
              _rename(c, c.label, uses, items);
            case 'delete':
              _delete(c, uses, items);
            case 'subs':
              _openSubs(c.label);
            case 'move':
              _moveSub(c.label);
          }
        },
        itemBuilder: (_) => [
          const PopupMenuItem(value: 'rename', child: Text('Umbenennen / zusammenführen')),
          if (_isCategory) const PopupMenuItem(value: 'subs', child: Text('Unterkategorien')),
          if (_subOf != null) const PopupMenuItem(value: 'move', child: Text('In andere Kategorie verschieben')),
          const PopupMenuItem(value: 'delete', child: Text('Löschen …')),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return Scaffold(
      appBar: AppBar(title: Text(widget.def.title)),
      floatingActionButton: _derived
          ? null
          : FloatingActionButton.extended(
        backgroundColor: AppColors.petrol,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Neuer Eintrag'),
        onPressed: () async {
          final text = await _askText(context, 'Neuer Eintrag', '');
          if (text != null) await repo.addChoice(_key, text);
        },
      ),
      body: StreamBuilder<List<Choice>>(
        stream: repo.watchChoices(_key),
        builder: (context, snap) => FutureBuilder<Map<String, int>>(
          future: _uses,
          builder: (context, usesSnap) {
            final items = snap.data ?? const <Choice>[];
            final uses = usesSnap.data ?? const <String, int>{};
            final inList = {for (final c in items) c.label};
            final orphans = (uses.keys.where((v) => !inList.contains(v)).toList()..sort());
            if (items.isEmpty && orphans.isEmpty) {
              return EmptyNote(_derived
                  ? 'Noch keine Einträge. Die Liste füllt sich aus Ihrem Krafttraining bzw. Anderem Sport.'
                  : 'Noch keine Einträge. Unten rechts hinzufügen.');
            }
            return ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
              itemCount: items.length,
              onReorderItem: (oldI, newI) {
                final list = [...items];
                list.insert(newI, list.removeAt(oldI));
                repo.reorderChoices(list.map((e) => e.id).toList());
              },
              footer: orphans.isEmpty
                  ? null
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 16, 4, 4),
                          child: Text(_derived ? 'Namen in Ihren Einträgen' : 'Nur in bisherigen Einträgen (nicht in der Auswahl)',
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                        ),
                        for (final v in orphans)
                          Card(
                            child: ListTile(
                              title: Text(v, style: TextStyle(color: AppColors.textDim)),
                              subtitle: Text(_count(uses[v] ?? 0)),
                              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                                IconButton(
                                  tooltip: 'Umbenennen / zusammenführen',
                                  icon: const Icon(Icons.edit),
                                  onPressed: () => _rename(null, v, uses, items),
                                ),
                                if (!_derived)
                                IconButton(
                                  tooltip: 'Wieder in die Auswahl aufnehmen',
                                  icon: const Icon(Icons.playlist_add),
                                  onPressed: () async {
                                    await repo.addChoice(_key, v);
                                    _reload();
                                  },
                                ),
                              ]),
                            ),
                          ),
                      ],
                    ),
              itemBuilder: (context, i) {
                final c = items[i];
                final n = uses[c.label] ?? 0;
                return Card(
                  key: ValueKey(c.id),
                  child: ListTile(
                    title: Text(c.label, style: TextStyle(color: c.hidden ? AppColors.textDim : null)),
                    subtitle: Text([if (c.hidden) 'ausgeblendet', _count(n)].join(' · ')),
                    onTap: _isCategory ? () => _openSubs(c.label) : null,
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
                          onPressed: () => _rename(c, c.label, uses, items),
                        ),
                        _menu(c, uses, items),
                        ReorderableDragStartListener(
                          index: i,
                          child: const Padding(
                            padding: EdgeInsets.all(8),
                            child: Icon(Icons.drag_handle),
                          ),
                        ),
                      ],
                    ),
                    onLongPress: () => _delete(c, uses, items),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

String _count(int n) => switch (n) {
      0 => 'noch nicht verwendet',
      1 => 'in 1 Eintrag',
      _ => 'in $n Einträgen',
    };

Future<String?> _pick(BuildContext context, String title, List<String> options) => showDialog<String>(
      context: context,
      builder: (d) => SimpleDialog(
        title: Text(title),
        children: [
          for (final o in options) SimpleDialogOption(onPressed: () => Navigator.pop(d, o), child: Text(o)),
          SimpleDialogOption(onPressed: () => Navigator.pop(d), child: const Text('Abbrechen')),
        ],
      ),
    );

Future<String?> _askText(BuildContext context, String title, String initial, {String? hint}) {
  final ctrl = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: ctrl,
            autofocus: true,
            style: inputTextStyle,
            onSubmitted: (v) => Navigator.pop(c, v.trim().isEmpty ? null : v.trim()),
          ),
          if (hint != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(hint, style: TextStyle(fontSize: 12, color: AppColors.textDim)),
            ),
        ],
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
