import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/reiten_repo.dart';
import '../../data/repo.dart';
import '../../logic/hlc.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../export/report_doc.dart';
import '../../export/save.dart';
import '../../ui/widgets.dart';
import '../reiten/forms.dart';

const notizType = 'notiz';

const _noteColors = <Color?>[
  null,
  Color(0x55E57373),
  Color(0x55FFB74D),
  Color(0x55FFF176),
  Color(0x5581C784),
  Color(0x5564B5F6),
  Color(0x55BA68C8),
];

/// Sortierung der Notizübersicht.
enum NoteSort {
  geaendert('Zuletzt geändert'),
  erstellt('Erstellt am (neueste zuerst)'),
  name('Name A bis Z'),
  eigene('Eigene Reihenfolge');

  const NoteSort(this.label);
  final String label;

  static NoteSort parse(String? s) => NoteSort.values.firstWhere((e) => e.name == s, orElse: () => NoteSort.geaendert);
}

const noteSortStdKey = 'notizen_sort_std';
const noteViewKey = 'notizen_ansicht';

String _fold(String s) => s
    .toLowerCase()
    .replaceAll('ä', 'a')
    .replaceAll('ö', 'o')
    .replaceAll('ü', 'u')
    .replaceAll('ß', 'ss');

/// Sortiert Notizen; Angeheftete stehen immer oben.
void sortNotes(List<(Entry, NoteData)> l, NoteSort sort) {
  l.sort((a, b) {
    if (a.$2.pinned != b.$2.pinned) return a.$2.pinned ? -1 : 1;
    int byChanged() => b.$1.updatedAt.compareTo(a.$1.updatedAt);
    switch (sort) {
      case NoteSort.geaendert:
        return byChanged();
      case NoteSort.erstellt:
        final c = b.$1.createdAt.compareTo(a.$1.createdAt);
        return c != 0 ? c : byChanged();
      case NoteSort.name:
        final ta = a.$1.title.trim(), tb = b.$1.title.trim();
        if (ta.isEmpty != tb.isEmpty) return ta.isEmpty ? 1 : -1;
        final c = _fold(ta).compareTo(_fold(tb));
        return c != 0 ? c : byChanged();
      case NoteSort.eigene:
        final c = a.$2.order.compareTo(b.$2.order);
        return c != 0 ? c : byChanged();
    }
  });
}

/// Verschiebt in [shown] (bereits sortiert) das Element [from] an die Stelle [to]
/// und liefert die Einträge, deren Platz sich dadurch ändert.
List<(Entry, NoteData)> reorderNotes(List<(Entry, NoteData)> shown, int from, int to) {
  final l = [...shown];
  l.insert(to, l.removeAt(from));
  final changed = <(Entry, NoteData)>[];
  for (var i = 0; i < l.length; i++) {
    if (l[i].$2.order != i) {
      l[i].$2.order = i;
      changed.add(l[i]);
    }
  }
  return changed;
}

/// Ein Eintrag der Rubrik Notizen: Notiz oder Checkliste.
class NoteData {
  NoteData({
    this.list = false,
    this.text = '',
    List<NoteItem>? items,
    this.color = 0,
    this.pinned = false,
    this.archived = false,
    this.order = 0,
  }) : items = items ?? [];

  bool list;
  String text;
  List<NoteItem> items;
  int color;
  bool pinned, archived;

  /// Platz in der eigenen Reihenfolge (kleiner = weiter vorn).
  int order;

  factory NoteData.parse(String json) {
    try {
      final m = jsonDecode(json) as Map;
      return NoteData(
        list: m['kind'] == 'list',
        text: (m['text'] as String?) ?? '',
        items: [
          for (final i in (m['items'] as List? ?? const []))
            NoteItem((i as Map)['t'] as String? ?? '', i['d'] == true)
        ],
        color: ((m['color'] as num?)?.toInt() ?? 0).clamp(0, _noteColors.length - 1),
        pinned: m['pinned'] == true,
        archived: m['archived'] == true,
        order: (m['order'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      return NoteData();
    }
  }

  String encode() => jsonEncode({
        'kind': list ? 'list' : 'note',
        'text': text,
        'items': [for (final i in items) {'t': i.text, 'd': i.done}],
        'color': color,
        'pinned': pinned,
        'archived': archived,
        'order': order,
      });

  int get doneCount => items.where((i) => i.done).length;
}

class NoteItem {
  NoteItem(this.text, [this.done = false]);
  String text;
  bool done;
}

/// Rubrik Notizen: freie Notizen und Checklisten, ohne Bezug zu anderen Bereichen.
class NotizenPage extends StatefulWidget {
  const NotizenPage({super.key});
  @override
  State<NotizenPage> createState() => _NotizenPageState();
}

class _NotizenPageState extends State<NotizenPage> {
  String filter = 'alle';
  String query = '';
  NoteSort sort = NoteSort.geaendert;
  NoteSort sortStd = NoteSort.geaendert;
  bool tiles = false;

  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final repo = Services.of(context).repo;
    repo.localValue(noteSortStdKey).then((v) {
      if (mounted && v != null) setState(() => sort = sortStd = NoteSort.parse(v));
    });
    repo.localValue(noteViewKey).then((v) {
      if (mounted) setState(() => tiles = v == 'kacheln');
    });
  }

  Future<void> _reorder(Repo repo, List<(Entry, NoteData)> shown, int from, int to) async {
    if (from == to) return;
    for (final p in reorderNotes(shown, from, to)) {
      await repo.saveEntry(id: p.$1.id, type: notizType, title: p.$1.title, data: p.$2.encode());
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: PopupMenuButton<bool>(
        tooltip: 'Neu',
        onSelected: (list) => _open(context, null, NoteData(list: list)),
        itemBuilder: (_) => const [
          PopupMenuItem(value: false, child: Text('Neue Notiz')),
          PopupMenuItem(value: true, child: Text('Neue Checkliste')),
        ],
        child: IgnorePointer(
          child: FloatingActionButton.extended(
            onPressed: () {},
            backgroundColor: AppColors.petrol,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text('Neu'),
          ),
        ),
      ),
      body: StreamBuilder<List<Entry>>(
        stream: repo.watchEntries(notizType),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final all = [for (final e in snap.data!) (e, NoteData.parse(e.data))];
          final q = query.trim().toLowerCase();
          final shown = [
            for (final p in all)
              if ((filter == 'archiv') == p.$2.archived)
                if (filter != 'notizen' || !p.$2.list)
                  if (filter != 'listen' || p.$2.list)
                    if (q.isEmpty ||
                        p.$1.title.toLowerCase().contains(q) ||
                        p.$2.text.toLowerCase().contains(q) ||
                        p.$2.items.any((i) => i.text.toLowerCase().contains(q)))
                      p
          ];
          sortNotes(shown, sort);
          final canDrag = sort == NoteSort.eigene && q.isEmpty;
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: TextField(
                decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Suchen', isDense: true),
                onChanged: (v) => setState(() => query = v),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Wrap(spacing: 6, children: [
                for (final f in const [
                  ('alle', 'Alle'),
                  ('notizen', 'Notizen'),
                  ('listen', 'Checklisten'),
                  ('archiv', 'Archiv'),
                ])
                  ChoiceChip(label: Text(f.$2), selected: filter == f.$1, onSelected: (_) => setState(() => filter = f.$1)),
                PopupMenuButton<String>(
                  tooltip: 'Sortieren',
                  onSelected: (v) {
                    if (v == 'std') {
                      repo.setLocalValue(noteSortStdKey, sort.name);
                      setState(() => sortStd = sort);
                      toast(context, 'Standard: ${sort.label}');
                    } else {
                      setState(() => sort = NoteSort.parse(v));
                    }
                  },
                  itemBuilder: (_) => [
                    for (final o in NoteSort.values)
                      CheckedPopupMenuItem(
                          value: o.name,
                          checked: sort == o,
                          child: Text(o == sortStd ? '${o.label} (Standard)' : o.label)),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                        value: 'std', enabled: sort != sortStd, child: const Text('Diese Sortierung als Standard merken')),
                  ],
                  child: IgnorePointer(
                    child: ActionChip(avatar: const Icon(Icons.sort, size: 18), label: Text(sort.label), onPressed: () {}),
                  ),
                ),
                ActionChip(
                  tooltip: tiles ? 'Als Liste anzeigen' : 'Als Kacheln anzeigen',
                  avatar: Icon(tiles ? Icons.view_list : Icons.grid_view, size: 18),
                  label: Text(tiles ? 'Liste' : 'Kacheln'),
                  onPressed: () {
                    setState(() => tiles = !tiles);
                    repo.setLocalValue(noteViewKey, tiles ? 'kacheln' : 'liste');
                  },
                ),
                ActionChip(
                  avatar: const Icon(Icons.picture_as_pdf, size: 18),
                  label: const Text('Als PDF'),
                  onPressed: () => printNotes(context, [for (final p in shown) (p.$1.title, p.$2)]),
                ),
              ]),
            ),
            Expanded(
              child: shown.isEmpty
                  ? Center(
                      child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                          all.isEmpty ? 'Noch keine Einträge. Über „Neu“ legen Sie eine Notiz oder Checkliste an.' : 'Nichts gefunden.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textDim)),
                    ))
                  : tiles
                      ? LayoutBuilder(builder: (context, c) {
                          final cols = c.maxWidth < 600 ? 3 : (c.maxWidth / 170).floor().clamp(3, 8);
                          return GridView.builder(
                            padding: const EdgeInsets.fromLTRB(8, 8, 8, 96),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols, mainAxisSpacing: 6, crossAxisSpacing: 6, childAspectRatio: 1),
                            itemCount: shown.length,
                            itemBuilder: (context, i) {
                              final p = shown[i];
                              final tile = _NoteTile(entry: p.$1, data: p.$2, onTap: () => _open(context, p.$1, p.$2));
                              if (!canDrag) return tile;
                              return DragTarget<int>(
                                onAcceptWithDetails: (d) => _reorder(repo, shown, d.data, i),
                                builder: (context, cand, _) => LongPressDraggable<int>(
                                  data: i,
                                  feedback: SizedBox(
                                      width: 110, height: 110, child: Opacity(opacity: 0.85, child: tile)),
                                  childWhenDragging: Opacity(opacity: 0.3, child: tile),
                                  child: cand.isNotEmpty
                                      ? DecoratedBox(
                                          decoration: BoxDecoration(
                                              border: Border.all(color: AppColors.petrol, width: 2),
                                              borderRadius: BorderRadius.circular(12)),
                                          child: tile)
                                      : tile,
                                ),
                              );
                            },
                          );
                        })
                      : canDrag
                          ? ReorderableListView.builder(
                              padding: const EdgeInsets.fromLTRB(8, 8, 8, 96),
                              itemCount: shown.length,
                              onReorderItem: (a, b) => _reorder(repo, shown, a, b),
                              itemBuilder: (context, i) => KeyedSubtree(
                                  key: ValueKey(shown[i].$1.id),
                                  child: _NoteCard(
                                      entry: shown[i].$1, data: shown[i].$2, onTap: () => _open(context, shown[i].$1, shown[i].$2))),
                            )
                          : ListView(padding: const EdgeInsets.fromLTRB(8, 8, 8, 96), children: [
                              for (final p in shown) _NoteCard(entry: p.$1, data: p.$2, onTap: () => _open(context, p.$1, p.$2)),
                            ]),
            ),
          ]);
        },
      ),
    );
  }

  void _open(BuildContext context, Entry? e, NoteData d) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => NoteEditPage(entry: e, data: d)));
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.entry, required this.data, required this.onTap});
  final Entry entry;
  final NoteData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = _noteColors[data.color];
    final preview = data.list
        ? [for (final i in data.items.where((i) => !i.done).take(3)) '☐ ${i.text}'].join('\n')
        : data.text;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(data.list ? Icons.checklist : Icons.sticky_note_2_outlined, size: 18, color: AppColors.petrol),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(entry.title.isEmpty ? '(ohne Titel)' : entry.title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), overflow: TextOverflow.ellipsis)),
              if (data.pinned) const Icon(Icons.push_pin, size: 16),
              if (data.list) Text('${data.doneCount} von ${data.items.length}', style: TextStyle(color: AppColors.textDim)),
            ]),
            if (preview.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(preview, maxLines: 4, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.textDim)),
              ),
            if (data.list && data.items.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: LinearProgressIndicator(value: data.doneCount / data.items.length),
              ),
            Align(
              alignment: Alignment.centerRight,
              child: Text(_de(DateTime.fromMillisecondsSinceEpoch(HybridClock.physicalOf(entry.updatedAt)).toIso8601String().substring(0, 10)),
                  style: TextStyle(fontSize: 11, color: AppColors.textDim)),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Quadratische Kachel für die Kachelansicht.
class _NoteTile extends StatelessWidget {
  const _NoteTile({required this.entry, required this.data, required this.onTap});
  final Entry entry;
  final NoteData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final preview = data.list
        ? '${data.doneCount} von ${data.items.length}'
        : data.text.trim();
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(color: _noteColors[data.color], borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.all(8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(data.list ? Icons.checklist : Icons.sticky_note_2_outlined, size: 16, color: AppColors.petrol),
              const Spacer(),
              if (data.pinned) const Icon(Icons.push_pin, size: 14),
            ]),
            const SizedBox(height: 2),
            Text(entry.title.isEmpty ? '(ohne Titel)' : entry.title,
                maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            if (preview.isNotEmpty)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(preview, overflow: TextOverflow.fade, style: TextStyle(fontSize: 11, color: AppColors.textDim)),
                ),
              )
            else
              const Spacer(),
            if (data.list && data.items.isNotEmpty) LinearProgressIndicator(value: data.doneCount / data.items.length),
          ]),
        ),
      ),
    );
  }
}

String _de(String iso) {
  final p = iso.split('-');
  return p.length == 3 ? '${p[2]}.${p[1]}.${p[0]}' : iso;
}

/// Eine Notiz oder Checkliste anlegen und bearbeiten. Gespeichert wird beim Verlassen.
class NoteEditPage extends StatefulWidget {
  const NoteEditPage({super.key, required this.entry, required this.data});
  final Entry? entry;
  final NoteData data;
  @override
  State<NoteEditPage> createState() => _NoteEditPageState();
}

class _Row {
  _Row(String t, this.done) : c = TextEditingController(text: t);
  final TextEditingController c;
  final key = UniqueKey();
  bool done;
}

class _NoteEditPageState extends State<NoteEditPage> {
  late final NoteData d = widget.data;
  late final title = TextEditingController(text: widget.entry?.title ?? '');
  late final text = TextEditingController(text: d.text);
  late final rows = [for (final i in d.items) _Row(i.text, i.done)];
  late String? id = widget.entry?.id;
  bool deleted = false;

  @override
  void dispose() {
    title.dispose();
    text.dispose();
    for (final r in rows) {
      r.c.dispose();
    }
    super.dispose();
  }

  void _collect() {
    d.text = text.text;
    d.items = [
      for (final r in rows)
        if (r.c.text.trim().isNotEmpty) NoteItem(r.c.text.trim(), r.done)
    ];
  }

  Future<void> _save(Services s) async {
    if (deleted) return;
    _collect();
    final empty = title.text.trim().isEmpty && d.text.trim().isEmpty && d.items.isEmpty;
    if (empty && id == null) return;
    await s.repo.saveEntry(id: id, type: notizType, title: title.text.trim(), data: d.encode());
  }

  @override
  Widget build(BuildContext context) {
    final s = Services.of(context);
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _save(s);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(d.list ? 'Checkliste' : 'Notiz'),
          actions: [
            IconButton(
              tooltip: d.pinned ? 'Nicht mehr anheften' : 'Anheften',
              icon: Icon(d.pinned ? Icons.push_pin : Icons.push_pin_outlined),
              onPressed: () => setState(() => d.pinned = !d.pinned),
            ),
            PopupMenuButton<String>(
              onSelected: (v) async {
                final nav = Navigator.of(context);
                if (v == 'archiv') {
                  d.archived = !d.archived;
                  nav.pop();
                } else if (v == 'pdf') {
                  _collect();
                  await printNotes(context, [(title.text.trim(), d)]);
                } else if (v == 'reset') {
                  setState(() {
                    for (final r in rows) {
                      r.done = false;
                    }
                  });
                } else if (v == 'hide') {
                  setState(() => rows.removeWhere((r) => r.done));
                } else if (v == 'del') {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (c) => AlertDialog(
                      title: const Text('Eintrag löschen?'),
                      content: const Text('Der Eintrag wird auch auf den anderen Geräten gelöscht.'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Abbrechen')),
                        FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Löschen')),
                      ],
                    ),
                  );
                  if (ok == true) {
                    deleted = true;
                    if (id != null) await s.repo.softDelete(s.repo.db.entries, id!);
                    nav.pop();
                  }
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'pdf', child: Text('Als PDF speichern')),
                PopupMenuItem(value: 'archiv', child: Text(d.archived ? 'Aus dem Archiv holen' : 'Archivieren')),
                if (d.list) const PopupMenuItem(value: 'reset', child: Text('Alle Haken entfernen')),
                if (d.list) const PopupMenuItem(value: 'hide', child: Text('Erledigte entfernen')),
                if (id != null) const PopupMenuItem(value: 'del', child: Text('Löschen')),
              ],
            ),
          ],
        ),
        body: ListView(padding: const EdgeInsets.all(12), children: [
          TextBox(title, 'Titel', autofocus: widget.entry == null),
          const SizedBox(height: 10),
          Wrap(spacing: 8, children: [
            for (var i = 0; i < _noteColors.length; i++)
              GestureDetector(
                onTap: () => setState(() => d.color = i),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: _noteColors[i] ?? AppColors.card,
                    shape: BoxShape.circle,
                    border: Border.all(color: d.color == i ? AppColors.petrol : AppColors.border, width: d.color == i ? 3 : 1),
                  ),
                ),
              ),
          ]),
          const SizedBox(height: 10),
          if (!d.list)
            TextBox(text, 'Text', lines: 14)
          else ...[
            ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: true,
              onReorderItem: (a, b) => setState(() => rows.insert(b, rows.removeAt(a))),
              children: [
                for (final r in rows)
                  Row(key: r.key, children: [
                    Checkbox(value: r.done, onChanged: (v) => setState(() => r.done = v ?? false)),
                    Expanded(
                      child: TextField(
                        controller: r.c,
                        style: TextStyle(decoration: r.done ? TextDecoration.lineThrough : null),
                        decoration: const InputDecoration(isDense: true, hintText: 'Punkt'),
                      ),
                    ),
                    IconButton(
                        tooltip: 'Punkt löschen',
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => rows.remove(r))),
                    const SizedBox(width: 28),
                  ]),
              ],
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => setState(() => rows.add(_Row('', false))),
                icon: const Icon(Icons.add),
                label: const Text('Punkt hinzufügen'),
              ),
            ),
          ],
        ]),
      ),
    );
  }
}


/// Baut die Druckfassung für eine oder mehrere Notizen.
ReportDoc notesDoc(List<(String, NoteData)> notes, {String? title}) {
  final blocks = <ReportBlock>[];
  for (final n in notes) {
    final d = n.$2;
    final lines = d.list
        ? [for (final i in d.items) '${i.done ? '[x]' : '[  ]'}  ${i.text}']
        : d.text.split('\n');
    blocks.add(ReportBlock(heading: (n.$1.isEmpty ? '(ohne Titel)' : n.$1) + (d.list ? '  (${d.doneCount} von ${d.items.length} erledigt)' : ''), lines: lines));
  }
  final t = title ?? (notes.length == 1 ? (notes.first.$1.isEmpty ? 'Notiz' : notes.first.$1) : 'Notizen');
  return ReportDoc(title: t, fileBase: 'Notizen', blocks: blocks, subtitle: 'R3nkMän · ${notes.length == 1 ? 'Einzelner Eintrag' : '${notes.length} Einträge'}');
}

Future<void> printNotes(BuildContext context, List<(String, NoteData)> notes) async {
  if (notes.isEmpty) {
    toast(context, 'Es gibt nichts zu drucken.');
    return;
  }
  final path = await exportDoc(notesDoc(notes), ExportFormat.pdf);
  if (path != null && context.mounted) toast(context, 'PDF gespeichert.');
}
