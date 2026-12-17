import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/entry_specs.dart';
import '../../data/reiten_repo.dart';
import '../../ui/services.dart';
import '../../ui/figuren.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import 'forms.dart';
import 'rides_page.dart';
import '../../ui/rueckgaengig.dart';

/// Wissen: Lektionen, Seitengänge, Grundsätze, Bücher, Links, Turnierorte, Stallungen, Checklisten.
class WissenPage extends StatelessWidget {
  const WissenPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        for (final s in entrySpecs)
          Card(
            child: ListTile(
              leading: Icon(Icons.menu_book_outlined, color: AppColors.petrol),
              title: Text(s.title),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute<void>(builder: (_) => EntryListPage(spec: s))),
            ),
          ),
        Card(
          child: ListTile(
            leading: Icon(Icons.checklist, color: AppColors.petrol),
            title: const Text('Checklisten'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => const ChecklistsPage())),
          ),
        ),
      ],
    );
  }
}

Map<String, dynamic> decodeData(String s) {
  try {
    final v = jsonDecode(s);
    return v is Map<String, dynamic> ? v : {};
  } catch (_) {
    return {};
  }
}

/// Liste einer Wissensart.
class EntryListPage extends StatefulWidget {
  const EntryListPage({super.key, required this.spec});
  final EntrySpec spec;
  @override
  State<EntryListPage> createState() => _EntryListPageState();
}

class _EntryListPageState extends State<EntryListPage> {
  String search = '';

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    final spec = widget.spec;
    return Scaffold(
      appBar: AppBar(title: Text(spec.title)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => editEntry(context, spec, null),
        icon: const Icon(Icons.add),
        label: Text(spec.singular),
      ),
      body: StreamBuilder<List<Entry>>(
        stream: repo.watchEntries(spec.type),
        builder: (context, snap) {
          final all = snap.data ?? const <Entry>[];
          return StreamBuilder<List<RideDetail>>(
            stream: spec.type == 'lektion' ? repo.watchAllDetails() : const Stream.empty(),
            builder: (context, ds) {
              return StreamBuilder<List<Ride>>(
                stream: spec.type == 'turnierort' ? repo.watchRides() : const Stream.empty(),
                builder: (context, rs) {
                  final list = all
                      .where((e) => search.isEmpty || '${e.title} ${e.data}'.toLowerCase().contains(search.toLowerCase()))
                      .toList();
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                        child: TextField(
                          decoration: const InputDecoration(labelText: 'Suchen', prefixIcon: Icon(Icons.search)),
                          onChanged: (v) => setState(() => search = v),
                        ),
                      ),
                      Expanded(
                        child: list.isEmpty
                            ? EmptyNote('Noch keine Einträge. Mit „+ ${spec.singular}“ anlegen.', figur: Figur.pferd)
                            : ListView.builder(
                                padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
                                itemCount: list.length,
                                itemBuilder: (c, i) {
                                  final e = list[i];
                                  return Card(
                                    child: ListTile(
                                      leading: e.flag ? Icon(Icons.star, color: AppColors.petrol) : null,
                                      title: Text(e.title),
                                      subtitle: _subtitle(spec, e, ds.data, rs.data),
                                      onTap: () => editEntry(context, spec, e),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget? _subtitle(EntrySpec spec, Entry e, List<RideDetail>? details, List<Ride>? rides) {
    final d = decodeData(e.data);
    final parts = <String>[];
    if (spec.type == 'lektion') {
      final uses = (details ?? const <RideDetail>[])
          .where((x) => (x.exercise ?? '').toLowerCase() == e.title.toLowerCase())
          .toList();
      if (uses.isNotEmpty) {
        final q = uses.where((x) => x.quality != null).toList();
        parts.add('${uses.length} Einsätze');
        if (q.isNotEmpty) {
          parts.add('Ø Qualität ${fmtNum(q.fold<int>(0, (s, x) => s + x.quality!) / q.length)}');
        }
      }
    } else if (spec.type == 'turnierort') {
      final here = (rides ?? const <Ride>[]).where((r) => r.tournamentPlace == e.title).toList();
      if (here.isNotEmpty) {
        parts.add('${here.length} Teilnahmen, zuletzt ${dateFmt.format(parseIso(here.first.date) ?? DateTime.now())}');
      }
      if ((d['wiederHin'] ?? '').toString().isNotEmpty) parts.add('Wieder hin: ${d['wiederHin']}');
    } else {
      for (final f in spec.fields.take(3)) {
        final v = (d[f.key] ?? '').toString();
        if (v.isNotEmpty && f.kind != FieldKind.stars && f.kind != FieldKind.long) parts.add(v);
      }
    }
    return parts.isEmpty ? null : Text(parts.join(' · '));
  }
}

Future<void> editEntry(BuildContext context, EntrySpec spec, Entry? e) {
  return Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => EntryEditPage(spec: spec, entry: e)));
}

class EntryEditPage extends StatefulWidget {
  const EntryEditPage({super.key, required this.spec, this.entry});
  final EntrySpec spec;
  final Entry? entry;
  @override
  State<EntryEditPage> createState() => _EntryEditPageState();
}

class _EntryEditPageState extends State<EntryEditPage> {
  late final TextEditingController title;
  final ctrl = <String, TextEditingController>{};
  final vals = <String, dynamic>{};
  bool flag = false;

  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    title = TextEditingController(text: e?.title ?? '');
    final d = decodeData(e?.data ?? '{}');
    flag = e?.flag ?? false;
    for (final f in widget.spec.fields) {
      vals[f.key] = d[f.key];
      if (f.kind == FieldKind.text || f.kind == FieldKind.long || f.kind == FieldKind.number || f.kind == FieldKind.link) {
        ctrl[f.key] = TextEditingController(text: (d[f.key] ?? '').toString());
      }
    }
  }

  @override
  void dispose() {
    title.dispose();
    for (final c in ctrl.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (title.text.trim().isEmpty) {
      toast(context, 'Bitte „${widget.spec.titleLabel}“ ausfüllen.');
      return;
    }
    final data = <String, dynamic>{};
    for (final f in widget.spec.fields) {
      final dynamic v = ctrl.containsKey(f.key) ? ctrl[f.key]!.text.trim() : vals[f.key];
      if (v != null && v.toString().isNotEmpty) data[f.key] = v;
    }
    await Services.of(context).repo.saveEntry(
        id: widget.entry?.id, type: widget.spec.type, title: title.text.trim(),
        data: jsonEncode(data), flag: flag);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final repo = Services.of(context).repo;
    if (!await confirm(context, 'Diesen Eintrag wirklich löschen?', ok: 'Löschen')) return;
    if (!mounted) return;
    await mitRueckgaengig(context, 'Eintrag gelöscht.', () => repo.softDelete(repo.db.entries, widget.entry!.id));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final spec = widget.spec;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.entry == null ? 'Neu: ${spec.singular}' : spec.singular),
        actions: [
          if (widget.entry != null)
            IconButton(icon: const Icon(Icons.delete_outline), tooltip: 'Löschen', onPressed: _delete),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Padding(padding: const EdgeInsets.only(bottom: 12), child: TextBox(title, spec.titleLabel, autofocus: widget.entry == null)),
          if (spec.flagLabel != null)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(spec.flagLabel!),
              value: flag,
              onChanged: (v) => setState(() => flag = v ?? false),
            ),
          for (final f in spec.fields)
            Padding(padding: const EdgeInsets.only(bottom: 12), child: _field(f)),
          Row(children: [
            FilledButton.icon(onPressed: _save, icon: const Icon(Icons.check), label: const Text('Speichern')),
            const SizedBox(width: 12),
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
          ]),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _field(EntryField f) {
    switch (f.kind) {
      case FieldKind.stars:
        return StarsRow(
            label: f.label,
            value: vals[f.key] as int?,
            onChanged: (v) => setState(() => vals[f.key] = v));
      case FieldKind.date:
        return DateField(
            label: f.label,
            value: vals[f.key] as String?,
            onChanged: (v) => setState(() => vals[f.key] = v));
      case FieldKind.choice:
        return ChoiceField(
            label: f.label,
            listKey: f.listKey!,
            value: vals[f.key] as String?,
            onChanged: (v) => setState(() => vals[f.key] = v));
      case FieldKind.long:
        return TextBox(ctrl[f.key]!, f.label, lines: 3);
      case FieldKind.number:
        return TextBox(ctrl[f.key]!, f.label, number: true);
      default:
        return TextBox(ctrl[f.key]!, f.label);
    }
  }
}

// ------------------------------------------------------------------ Checklisten

class ChecklistsPage extends StatelessWidget {
  const ChecklistsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return Scaffold(
      appBar: AppBar(title: const Text('Checklisten')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ChecklistEditPage())),
        icon: const Icon(Icons.add),
        label: const Text('Checkliste'),
      ),
      body: StreamBuilder<List<Entry>>(
        stream: repo.watchEntries(checklistType),
        builder: (context, snap) {
          final list = snap.data ?? const <Entry>[];
          if (list.isEmpty) return const EmptyNote('Noch keine Checklisten.', figur: Figur.pferd);
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              for (final e in list)
                Card(
                  child: ListTile(
                    title: Text(e.title),
                    subtitle: Text(_progress(e)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context)
                        .push(MaterialPageRoute<void>(builder: (_) => ChecklistViewPage(entryId: e.id))),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  String _progress(Entry e) {
    final d = decodeData(e.data);
    final total = _groups(d).fold<int>(0, (s, g) => s + g.$2.length);
    final done = (d['done'] as List?)?.length ?? 0;
    return '$done von $total erledigt';
  }
}

List<(String, List<String>)> _groups(Map<String, dynamic> d) {
  final g = d['groups'];
  if (g is! List) return [];
  return [
    for (final x in g)
      if (x is Map)
        ((x['title'] ?? '').toString(), [for (final i in (x['items'] as List? ?? const [])) i.toString()])
  ];
}

/// Eine Checkliste abhaken; „Zurücksetzen“ löscht alle Haken.
class ChecklistViewPage extends StatelessWidget {
  const ChecklistViewPage({super.key, required this.entryId});
  final String entryId;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return StreamBuilder<List<Entry>>(
      stream: repo.watchEntries(checklistType),
      builder: (context, snap) {
        final e = (snap.data ?? const <Entry>[]).where((x) => x.id == entryId).firstOrNull;
        if (e == null) return Scaffold(appBar: AppBar(), body: const SizedBox());
        final d = decodeData(e.data);
        final done = {for (final x in (d['done'] as List? ?? const [])) x.toString()};
        Future<void> store(Set<String> s) =>
            repo.saveEntry(id: e.id, type: e.type, title: e.title, data: jsonEncode({...d, 'done': s.toList()}), flag: e.flag);
        return Scaffold(
          appBar: AppBar(
            title: Text(e.title),
            actions: [
              TextButton(
                  onPressed: () => store({}),
                  child: const Text('Zurücksetzen', style: TextStyle(color: Colors.white))),
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Bearbeiten',
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => ChecklistEditPage(entry: e))),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              for (final g in _groups(d)) ...[
                if (g.$1.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
                    child: Text(g.$1, style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.petrol)),
                  ),
                for (final item in g.$2)
                  CheckboxListTile(
                    dense: true,
                    value: done.contains('${g.$1}|$item'),
                    title: Text(item),
                    onChanged: (v) {
                      final s = {...done};
                      v == true ? s.add('${g.$1}|$item') : s.remove('${g.$1}|$item');
                      store(s);
                    },
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Bearbeiten als Text: Zeilen mit „# “ sind Überschriften, alle anderen Zeilen Punkte.
class ChecklistEditPage extends StatefulWidget {
  const ChecklistEditPage({super.key, this.entry});
  final Entry? entry;
  @override
  State<ChecklistEditPage> createState() => _ChecklistEditPageState();
}

class _ChecklistEditPageState extends State<ChecklistEditPage> {
  late final TextEditingController title, body;

  @override
  void initState() {
    super.initState();
    title = TextEditingController(text: widget.entry?.title ?? '');
    final lines = <String>[];
    for (final g in _groups(decodeData(widget.entry?.data ?? '{}'))) {
      if (g.$1.isNotEmpty) lines.add('# ${g.$1}');
      lines.addAll(g.$2);
    }
    body = TextEditingController(text: lines.join('\n'));
  }

  @override
  void dispose() {
    title.dispose();
    body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (title.text.trim().isEmpty) {
      toast(context, 'Bitte einen Namen eingeben.');
      return;
    }
    final groups = <Map<String, dynamic>>[];
    var cur = <String, dynamic>{'title': '', 'items': <String>[]};
    for (final raw in body.text.split('\n')) {
      final l = raw.trim();
      if (l.isEmpty) continue;
      if (l.startsWith('#')) {
        if ((cur['items'] as List).isNotEmpty || (cur['title'] as String).isNotEmpty) groups.add(cur);
        cur = {'title': l.substring(1).trim(), 'items': <String>[]};
      } else {
        (cur['items'] as List<String>).add(l);
      }
    }
    if ((cur['items'] as List).isNotEmpty || (cur['title'] as String).isNotEmpty) groups.add(cur);
    final old = decodeData(widget.entry?.data ?? '{}');
    await Services.of(context).repo.saveEntry(
        id: widget.entry?.id, type: checklistType, title: title.text.trim(),
        data: jsonEncode({'groups': groups, 'done': old['done'] ?? []}));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.entry == null ? 'Neue Checkliste' : 'Checkliste bearbeiten')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          TextBox(title, 'Name', autofocus: widget.entry == null),
          const SizedBox(height: 12),
          Text('Ein Punkt pro Zeile. Eine Zeile mit „# “ davor beginnt eine neue Gruppe.',
              style: TextStyle(color: AppColors.textDim)),
          const SizedBox(height: 8),
          TextBox(body, 'Punkte', lines: 14),
          const SizedBox(height: 12),
          Row(children: [
            FilledButton.icon(onPressed: _save, icon: const Icon(Icons.check), label: const Text('Speichern')),
            const SizedBox(width: 12),
            if (widget.entry != null)
              TextButton(
                  onPressed: () async {
                    final repo = Services.of(context).repo;
                    final nav = Navigator.of(context);
                    if (!await confirm(context, 'Checkliste wirklich löschen?', ok: 'Löschen')) return;
                    if (context.mounted) await mitRueckgaengig(context, 'Checkliste gelöscht.', () => repo.softDelete(repo.db.entries, widget.entry!.id));
                    if (mounted) {
                      nav
                        ..pop()
                        ..pop();
                    }
                  },
                  child: Text('Löschen', style: TextStyle(color: AppColors.redText))),
          ]),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ Turniere

/// Alle Turnier-Einheiten (Rahmen „Turnier“ oder Prüfung/Ort eingetragen).
class TournamentsPage extends StatelessWidget {
  const TournamentsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return StreamBuilder<List<Horse>>(
      stream: repo.watchHorses(),
      builder: (context, hs) {
        final names = {for (final h in hs.data ?? const <Horse>[]) h.id: h.name};
        return StreamBuilder<List<Ride>>(
          stream: repo.watchRides(),
          builder: (context, snap) {
            final list = (snap.data ?? const <Ride>[])
                .where((r) => r.frame == 'Turnier' || (r.exam ?? '').isNotEmpty || (r.tournamentPlace ?? '').isNotEmpty)
                .toList();
            if (list.isEmpty) return const EmptyNote('Noch keine Turniere. Einheiten mit Rahmen „Turnier“ erscheinen hier.', figur: Figur.pferd);
            final grades = list.where((r) => r.grade != null).toList();
            final placed = list.where((r) => r.placeNo != null && r.placeNo! <= 3).length;
            return ListView(
              padding: const EdgeInsets.all(12),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Wrap(spacing: 8, runSpacing: 6, children: [
                    AmpelChip('${list.length} Starts'),
                    AmpelChip('$placed Platzierungen 1–3'),
                    if (grades.isNotEmpty)
                      AmpelChip('Ø Note ${fmtNum(grades.fold<double>(0, (s, r) => s + r.grade!) / grades.length, digits: 2)}'),
                  ]),
                ),
                for (final r in list)
                  Card(
                    child: ListTile(
                      title: Text('${dateFmt.format(parseIso(r.date) ?? DateTime.now())} · ${names[r.horseId] ?? '?'}'),
                      subtitle: Text([
                        if ((r.tournamentPlace ?? '').isNotEmpty) r.tournamentPlace!,
                        if ((r.exam ?? '').isNotEmpty) r.exam!,
                        if ((r.tournamentClass ?? '').isNotEmpty) r.tournamentClass!,
                        if (r.grade != null) 'Note ${fmtNum(r.grade, digits: 2)}',
                      ].join(' · ')),
                      trailing: (r.placing ?? '').isNotEmpty ? AmpelChip(r.placing!) : null,
                      onTap: () => openRide(context, ride: r),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}
