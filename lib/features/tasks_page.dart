import '../logic/erinnerung_wahl.dart';
import 'erinnerung_feld.dart';
import '../logic/dates.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/defaults.dart';
import '../logic/recurrence.dart';
import '../ui/services.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import '../ui/rueckgaengig.dart';

/// Gemeinsame Aufgabenliste mit Filter nach Bereich und Status.
class TasksPage extends StatefulWidget {
  const TasksPage({super.key, this.initialArea});
  final String? initialArea;

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  String? area; // null = alle
  String statusFilter = 'offen'; // offen | erledigt | alle

  @override
  void initState() {
    super.initState();
    area = widget.initialArea;
  }

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => editTask(context),
        icon: const Icon(Icons.add),
        label: const Text('Aufgabe'),
        backgroundColor: AppColors.petrol,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Task>>(
        stream: repo.watchTasks(),
        builder: (context, snap) {
          final all = snap.data ?? const <Task>[];
          var tasks = all.where((t) => area == null || t.area == area).toList();
          tasks = tasks.where((t) {
            if (statusFilter == 'offen') return t.status != 'erledigt';
            if (statusFilter == 'erledigt') return t.status == 'erledigt';
            return true;
          }).toList()
            ..sort(_compare);
          final now = DateTime.now();
          final monthPrefix = '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}';
          final nOverdue = all.where((t) => taskUrgency(t, now) == 3).length;
          final nSoon = all.where((t) => taskUrgency(t, now) == 1).length;
          final nDone = all.where((t) => (t.doneOn ?? '').startsWith(monthPrefix)).length;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: Wrap(spacing: 8, runSpacing: 4, children: [
                  AmpelChip('Überfällig $nOverdue', level: nOverdue > 0 ? 3 : 0),
                  AmpelChip('Bald fällig $nSoon', level: nSoon > 0 ? 1 : 0),
                  AmpelChip('Erledigt diesen Monat $nDone', level: 0),
                  AmpelChip('Gesamt ${all.length}', level: 0),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final a in [null, ...bereiche])
                      ChoiceChip(
                        label: Text(a ?? 'Alle Bereiche'),
                        selected: area == a,
                        onSelected: (_) => setState(() => area = a),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Wrap(
                  spacing: 8,
                  children: [
                    for (final s in const ['offen', 'erledigt', 'alle'])
                      FilterChip(
                        label: Text(s == 'alle' ? 'Alle' : s[0].toUpperCase() + s.substring(1)),
                        selected: statusFilter == s,
                        onSelected: (_) => setState(() => statusFilter = s),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: tasks.isEmpty
                    ? const Center(child: Text('Keine Aufgaben in dieser Auswahl.'))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
                        itemCount: tasks.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, i) => _TaskTile(task: tasks[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  static int _prio(String p) => switch (p) { 'hoch' => 0, 'mittel' => 1, _ => 2 };

  static int _compare(Task a, Task b) {
    final da = a.dueOn ?? '9999-99-99', db = b.dueOn ?? '9999-99-99';
    final c = da.compareTo(db);
    if (c != 0) return c;
    final p = _prio(a.priority).compareTo(_prio(b.priority));
    return p != 0 ? p : b.createdAt.compareTo(a.createdAt);
  }
}

/// 0 = ok, 1 = bald fällig, 3 = überfällig
int taskUrgency(Task t, DateTime today) {
  if (t.status == 'erledigt') return 0;
  final due = parseIso(t.dueOn);
  if (due == null) return 0;
  final days = daysBetween(today, due);
  if (days < 0) return 3;
  if (days <= 7) return 1;
  return 0;
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.task});
  final Task task;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    final urgency = taskUrgency(task, DateTime.now());
    final done = task.status == 'erledigt';
    return Card(
      child: ListTile(
        leading: Checkbox(
          value: done,
          onChanged: (v) => repo.setTaskDone(task, v ?? false),
        ),
        title: Text(task.title,
            style: TextStyle(decoration: done ? TextDecoration.lineThrough : null)),
        subtitle: Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(task.area),
            if (task.horse != null && task.horse!.isNotEmpty) Text('· ${task.horse}'),
            if (task.repeat != null && task.repeat!.isNotEmpty) Text('⟳ ${task.repeat}'),
            if (task.dueOn != null)
              AmpelChip(
                'fällig ${dateFmt.format(parseIso(task.dueOn)!)}',
                level: urgency == 3 ? 3 : (urgency == 1 ? 1 : 0),
              ),
            if (task.priority == 'hoch') const AmpelChip('hoch', level: 2),
          ],
        ),
        onTap: () => editTask(context, task: task),
      ),
    );
  }
}

/// Dialog zum Anlegen und Bearbeiten einer Aufgabe.
///
/// [copy]: [task] dient nur als Vorlage; neue, offene Aufgabe (Fälligkeit heute, falls die Vorlage eine hatte).
Future<void> editTask(BuildContext context, {Task? task, String? area, bool copy = false}) async {
  final repo = Services.of(context).repo;
  final prios = await repo.choiceLabels('prioritaet');
  final stati = await repo.choiceLabels('aufgabenStatus');
  if (!context.mounted) return;
  final title = TextEditingController(text: task?.title ?? '');
  final note = TextEditingController(text: task?.note ?? '');
  var selArea = task?.area ?? area ?? 'Allgemein';
  var prio = task?.priority ?? 'mittel';
  var status = copy ? 'offen' : (task?.status ?? 'offen');
  DateTime? due = copy ? (task?.dueOn == null ? null : parseIso(isoDate(DateTime.now()))) : parseIso(task?.dueOn);
  String repeat = task?.repeat ?? 'einmalig';
  var erinnerung = ErinnerungWahl.parse(task?.reminder);

  await showDialog<void>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setS) => AlertDialog(
        title: Text(task == null ? 'Neue Aufgabe' : (copy ? 'Aufgabe kopieren' : 'Aufgabe bearbeiten')),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: title,
                  autofocus: task == null,
                  style: inputTextStyle,
                  decoration: const InputDecoration(labelText: 'Aufgabe'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: selArea,
                  decoration: const InputDecoration(labelText: 'Bereich'),
                  items: [for (final b in bereiche) DropdownMenuItem(value: b, child: Text(b))],
                  onChanged: (v) => setS(() => selArea = v ?? selArea),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: prios.contains(prio) ? prio : null,
                  decoration: const InputDecoration(labelText: 'Priorität'),
                  items: [for (final b in prios) DropdownMenuItem(value: b, child: Text(b))],
                  onChanged: (v) => setS(() => prio = v ?? prio),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: stati.contains(status) ? status : null,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: [for (final b in stati) DropdownMenuItem(value: b, child: Text(b))],
                  onChanged: (v) => setS(() => status = v ?? status),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.event),
                        label: Text(due == null ? 'Fällig am …' : 'Fällig am ${dateFmt.format(due!)}'),
                        onPressed: () async {
                          final d = await showDatePicker(
                            context: c,
                            initialDate: due ?? DateTime.now(),
                            firstDate: DateTime(2018),
                            lastDate: DateTime(2060),
                          );
                          if (d != null) setS(() => due = d);
                        },
                      ),
                    ),
                    if (due != null)
                      IconButton(
                        tooltip: 'Datum entfernen',
                        icon: const Icon(Icons.clear),
                        onPressed: () => setS(() => due = null),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: repeat,
                  decoration: const InputDecoration(labelText: 'Turnus'),
                  items: [for (final b in ['einmalig', ...repeatMonths.keys]) DropdownMenuItem(value: b, child: Text(b))],
                  onChanged: (v) => setS(() => repeat = v ?? repeat),
                ),
                if (repeat != 'einmalig' && due == null)
                  Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text('Bitte oben die erste Frist setzen.', style: TextStyle(fontSize: 12, color: AppColors.textDim)),
                  ),
                const SizedBox(height: 12),
                ErinnerungFeld(
                  wert: erinnerung,
                  vorBeginn: false,
                  hinweis: due == null && erinnerung is! ErinnerungStandard ? 'Die Erinnerung gilt erst, wenn eine Frist gesetzt ist.' : null,
                  onChanged: (v) => setS(() => erinnerung = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: note,
                  maxLines: 3,
                  style: inputTextStyle,
                  decoration: const InputDecoration(labelText: 'Bemerkung'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          if (task != null && !copy)
            TextButton(
              onPressed: () {
                Navigator.pop(c);
                editTask(context, task: task, copy: true);
              },
              child: const Text('Kopieren'),
            ),
          if (task != null && !copy)
            TextButton(
              onPressed: () async {
                if (await confirm(c, 'Aufgabe wirklich löschen?', ok: 'Löschen')) {
                  if (c.mounted) await mitRueckgaengig(c, 'Aufgabe gelöscht.', () => repo.deleteTask(task.id));
                  if (c.mounted) Navigator.pop(c);
                }
              },
              child: Text('Löschen', style: TextStyle(color: AppColors.redText)),
            ),
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
          FilledButton(
            onPressed: () async {
              if (title.text.trim().isEmpty) return;
              final punkt = copy ? await RueckgaengigPunkt.setzen(c) : null;
              await repo.saveTask(
                id: copy ? null : task?.id,
                title: title.text,
                area: selArea,
                priority: prio,
                status: status,
                horse: task?.horse,
                dueOn: due == null ? null : isoDate(due!),
                note: note.text.trim().isEmpty ? null : note.text.trim(),
                repeat: repeat == 'einmalig' ? null : repeat,
                dueDay: repeat == 'einmalig' ? null : due?.day,
                startMonth: task?.startMonth,
                reminder: erinnerung.encoded,
                doneOnKeep: copy ? null : task?.doneOn,
              );
              if (c.mounted) Navigator.pop(c);
              await punkt?.anbieten('Kopie gespeichert.');
            },
            child: const Text('Speichern'),
          ),
        ],
      ),
    ),
  );
}
