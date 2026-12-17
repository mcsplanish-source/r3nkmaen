import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/reiten_repo.dart';
import '../../logic/holidays.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/horseshoe.dart';
import '../../ui/widgets.dart';
import 'forms.dart';
import 'rides_page.dart';
import '../../ui/rueckgaengig.dart';

/// Pferdekalender: Monatsansicht, wer hat sich um welches Pferd gekümmert.
class HorseCalendarPage extends StatefulWidget {
  const HorseCalendarPage({super.key});
  @override
  State<HorseCalendarPage> createState() => _HorseCalendarPageState();
}

class _HorseCalendarPageState extends State<HorseCalendarPage> {
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);

  static const weekdays = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    final first = month;
    final last = DateTime(month.year, month.month + 1, 0);
    final from = isoDate(first), to = isoDate(last);
    return StreamBuilder<List<Horse>>(
      stream: repo.watchHorses(),
      builder: (context, hs) {
        final names = {for (final h in hs.data ?? const <Horse>[]) h.id: h.name};
        return StreamBuilder<List<HorseDay>>(
          stream: repo.watchHorseDays(from, to),
          builder: (context, ds) {
            final days = ds.data ?? const <HorseDay>[];
            return StreamBuilder<List<CalendarDay>>(
              stream: repo.watchCalendarNotes(from, to),
              builder: (context, ns) {
                final notes = {for (final n in ns.data ?? const <CalendarDay>[]) n.date: n.note ?? ''};
                return StreamBuilder<List<Ride>>(
                  stream: repo.watchRides(),
                  builder: (context, rs) {
                    final rideDays = <String, int>{};
                    for (final r in rs.data ?? const <Ride>[]) {
                      if (r.date.compareTo(from) >= 0 && r.date.compareTo(to) <= 0) {
                        rideDays[r.date] = (rideDays[r.date] ?? 0) + 1;
                      }
                    }
                    return _body(context, names, days, notes, rideDays);
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _body(BuildContext context, Map<String, String> names, List<HorseDay> days,
      Map<String, String> notes, Map<String, int> rideDays) {
    final byDate = <String, List<HorseDay>>{};
    for (final d in days) {
      byDate.putIfAbsent(d.date, () => []).add(d);
    }
    final offset = (month.weekday - 1);
    final count = DateTime(month.year, month.month + 1, 0).day;
    final cells = offset + count;
    final rows = (cells / 7).ceil();
    // Betreuung je Person im Monat
    final perPerson = <String, int>{};
    for (final d in days) {
      final w = (d.who ?? '').isEmpty ? 'ohne Angabe' : d.who!;
      perPerson[w] = (perPerson[w] ?? 0) + 1;
    }
    final monthName = '${_monthNames[month.month - 1]} ${month.year}';
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: Row(
            children: [
              IconButton(
                  onPressed: () => setState(() => month = DateTime(month.year, month.month - 1)),
                  icon: const Icon(Icons.chevron_left)),
              Expanded(
                  child: Center(
                      child: Text(monthName,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)))),
              TextButton(
                  onPressed: () => setState(() =>
                      month = DateTime(DateTime.now().year, DateTime.now().month)),
                  child: const Text('Heute')),
              IconButton(
                  onPressed: () => setState(() => month = DateTime(month.year, month.month + 1)),
                  icon: const Icon(Icons.chevron_right)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(children: [
            for (final w in weekdays)
              Expanded(child: Center(child: Text(w, style: const TextStyle(fontWeight: FontWeight.w600)))),
          ]),
        ),
        Expanded(
          child: LayoutBuilder(builder: (context, box) {
            final cellH = ((box.maxHeight - 90) / rows).clamp(48.0, 120.0);
            return ListView(
              padding: const EdgeInsets.all(8),
              children: [
                for (var r = 0; r < rows; r++)
                  Row(children: [
                    for (var c = 0; c < 7; c++)
                      Expanded(child: _cell(context, r * 7 + c - offset + 1, count, cellH, byDate, notes, rideDays, names)),
                  ]),
                const SizedBox(height: 12),
                if (perPerson.isNotEmpty)
                  SectionCard(
                    title: 'Betreuung im Monat (Pferdetage)',
                    child: Wrap(spacing: 8, runSpacing: 6, children: [
                      for (final e in perPerson.entries) AmpelChip('${e.key}: ${e.value}', level: 0),
                    ]),
                  ),
              ],
            );
          }),
        ),
      ],
    );
  }

  Widget _cell(BuildContext context, int day, int count, double h, Map<String, List<HorseDay>> byDate,
      Map<String, String> notes, Map<String, int> rideDays, Map<String, String> names) {
    if (day < 1 || day > count) return SizedBox(height: h);
    final d = DateTime(month.year, month.month, day);
    final key = isoDate(d);
    final entries = byDate[key] ?? const <HorseDay>[];
    final holiday = Holidays.nameOf(d);
    final isToday = isoDate(DateTime.now()) == key;
    final weekend = d.weekday >= 6;
    return InkWell(
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => DayPage(date: key))),
      child: Container(
        height: h,
        margin: const EdgeInsets.all(1.5),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: holiday != null ? AppColors.green : (weekend ? AppColors.creamDark : AppColors.card),
          border: Border.all(color: isToday ? AppColors.petrol : AppColors.border, width: isToday ? 2 : 1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Text('$day', style: TextStyle(fontWeight: FontWeight.bold, color: isToday ? AppColors.petrol : null)),
              const Spacer(),
              if ((notes[key] ?? '').isNotEmpty) const Icon(Icons.sticky_note_2_outlined, size: 13),
              if ((rideDays[key] ?? 0) > 0) HorseshoeIcon(size: 13, color: AppColors.petrol),
            ]),
            if (holiday != null)
              Text(holiday, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: AppColors.greenText)),
            if (entries.isNotEmpty)
              Expanded(
                child: ClipRect(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final e in entries.take(h > 80 ? 4 : 2))
                        Text(names[e.horseId] ?? '?',
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11)),
                      if (entries.length > (h > 80 ? 4 : 2))
                        Text('+${entries.length - (h > 80 ? 4 : 2)}', style: TextStyle(fontSize: 11, color: AppColors.textDim)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static const _monthNames = [
    'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August',
    'September', 'Oktober', 'November', 'Dezember'
  ];
}

/// Ein Tag: Notiz, Pferde mit Tätigkeit und Person, Reiteinheiten.
class DayPage extends StatelessWidget {
  const DayPage({super.key, required this.date});
  final String date;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    final d = parseIso(date) ?? DateTime.now();
    final holiday = Holidays.nameOf(d);
    return Scaffold(
      appBar: AppBar(title: Text(longDateFmt.format(d))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editEntry(context, null),
        icon: const Icon(Icons.add),
        label: const Text('Pferd eintragen'),
      ),
      body: StreamBuilder<List<Horse>>(
        stream: repo.watchHorses(),
        builder: (context, hs) {
          final names = {for (final h in hs.data ?? const <Horse>[]) h.id: h.name};
          return StreamBuilder<List<HorseDay>>(
            stream: repo.watchHorseDays(date, date),
            builder: (context, ds) {
              final entries = ds.data ?? const <HorseDay>[];
              return StreamBuilder<List<Ride>>(
                stream: repo.watchRides(),
                builder: (context, rs) {
                  final rides = (rs.data ?? const <Ride>[]).where((r) => r.date == date).toList();
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
                    children: [
                      if (holiday != null) Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Align(alignment: Alignment.centerLeft, child: AmpelChip('Feiertag: $holiday')),
                      ),
                      _NoteField(date: date),
                      const SizedBox(height: 12),
                      const Text('Pferde', style: TextStyle(fontWeight: FontWeight.bold)),
                      if (entries.isEmpty)
                        Padding(padding: EdgeInsets.all(8), child: Text('Noch kein Pferd eingetragen.', style: TextStyle(color: AppColors.textDim))),
                      for (final e in entries)
                        Card(
                          child: ListTile(
                            title: Text(names[e.horseId] ?? '?'),
                            subtitle: Text([
                              if ((e.activity ?? '').isNotEmpty) e.activity!,
                              if ((e.who ?? '').isNotEmpty) e.who!,
                              if ((e.note ?? '').isNotEmpty) e.note!,
                            ].join(' · ')),
                            onTap: () => _editEntry(context, e),
                          ),
                        ),
                      const SizedBox(height: 12),
                      const Text('Reiteinheiten (Tagebuch)', style: TextStyle(fontWeight: FontWeight.bold)),
                      if (rides.isEmpty)
                        Padding(padding: EdgeInsets.all(8), child: Text('Keine Einheit an diesem Tag.', style: TextStyle(color: AppColors.textDim))),
                      for (final r in rides) RideTile(ride: r, horseName: names[r.horseId] ?? '?'),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                          onPressed: () => openRide(context, date: date),
                          icon: const Icon(Icons.add),
                          label: const Text('Reiteinheit für diesen Tag')),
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

  Future<void> _editEntry(BuildContext context, HorseDay? e) async {
    final repo = Services.of(context).repo;
    final horses = await repo.horses();
    final person = await repo.defaultPerson();
    if (!context.mounted) return;
    String? horseId = e?.horseId;
    String? activity = e?.activity;
    String? who = e?.who ?? person;
    final note = TextEditingController(text: e?.note ?? '');
    await showDialog<void>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setS) => AlertDialog(
          title: Text(e == null ? 'Pferd eintragen' : 'Eintrag bearbeiten'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<String>(
                initialValue: horses.any((h) => h.id == horseId) ? horseId : null,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Pferd'),
                items: [for (final h in horses) DropdownMenuItem(value: h.id, child: Text(h.name))],
                onChanged: e == null ? (v) => setS(() => horseId = v) : null,
              ),
              const SizedBox(height: 10),
              ChoiceField(label: 'Tätigkeit', listKey: 'taetigkeit', value: activity, onChanged: (v) => setS(() => activity = v)),
              const SizedBox(height: 10),
              ChoiceField(label: 'Wer', listKey: 'personen', value: who, onChanged: (v) => setS(() => who = v)),
              const SizedBox(height: 10),
              TextBox(note, 'Bemerkung'),
            ]),
          ),
          actions: [
            if (e != null)
              TextButton(
                  onPressed: () async {
                    if (!await confirmDelete(c, 'Diesen Eintrag')) return;
                    if (c.mounted) await mitRueckgaengig(c, 'Eintrag gelöscht.', () => repo.saveHorseDay(date: date, horseId: e.horseId));
                    if (c.mounted) Navigator.pop(c);
                  },
                  child: Text('Löschen', style: TextStyle(color: AppColors.redText))),
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
            FilledButton(
                onPressed: () async {
                  if (horseId == null) return;
                  await repo.saveHorseDay(
                      date: date, horseId: horseId!, activity: activity, who: who, note: nullIfEmpty(note.text));
                  if (c.mounted) Navigator.pop(c);
                },
                child: const Text('Speichern')),
          ],
        ),
      ),
    );
    note.dispose();
  }
}

class _NoteField extends StatefulWidget {
  const _NoteField({required this.date});
  final String date;
  @override
  State<_NoteField> createState() => _NoteFieldState();
}

class _NoteFieldState extends State<_NoteField> {
  final ctrl = TextEditingController();
  bool loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (loaded) return;
    loaded = true;
    final repo = Services.of(context).repo;
    repo.watchCalendarNotes(widget.date, widget.date).first.then((rows) {
      if (mounted && rows.isNotEmpty) ctrl.text = rows.first.note ?? '';
    });
  }

  @override
  void dispose() {
    ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return TextField(
      controller: ctrl,
      minLines: 1,
      maxLines: 4,
      style: inputTextStyle,
      decoration: const InputDecoration(labelText: 'Notiz zum Tag'),
      onSubmitted: (v) => repo.saveDayNote(widget.date, v),
      onTapOutside: (_) => repo.saveDayNote(widget.date, ctrl.text),
    );
  }
}
