import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/reiten_repo.dart';
import '../../data/vorlagen_repo.dart';
import '../../logic/lessons.dart';
import '../vorlagen.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import 'forms.dart';
import '../../ui/rueckgaengig.dart';

Future<void> openRide(BuildContext context, {Ride? ride, String? horseId, String? date, Map<String, dynamic>? template, Ride? copyOf}) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => RideEditPage(ride: ride, horseId: horseId, date: date, template: template, copyOf: copyOf)));

/// Reittagebuch: alle Einheiten mit Filtern.
class RidesPage extends StatefulWidget {
  const RidesPage({super.key});
  @override
  State<RidesPage> createState() => _RidesPageState();
}

/// Einstellung: Einheiten, deren unklare Stundennummer der Nutzer ausgeblendet hat.
const lessonDoubtsHiddenKey = 'stundenUnklarAus';

class _RidesPageState extends State<RidesPage> {
  Set<String> hiddenDoubts = {};
  bool hiddenLoaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (hiddenLoaded) return;
    hiddenLoaded = true;
    Services.of(context).repo.setting(lessonDoubtsHiddenKey).then((v) {
      if (mounted) setState(() => hiddenDoubts = {...?v?.split(',').where((x) => x.isNotEmpty)});
    });
  }

  int? year;
  String? horseId;
  String? kind;
  String search = '';
  int shown = 100;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'ride',
        onPressed: () => openRide(context),
        icon: const Icon(Icons.add),
        label: const Text('Reiteinheit'),
      ),
      body: StreamBuilder<List<Horse>>(
        stream: repo.watchHorses(),
        builder: (context, hs) {
          final horses = hs.data ?? const <Horse>[];
          final names = {for (final h in horses) h.id: h.name};
          return StreamBuilder<List<Ride>>(
            stream: repo.watchRides(),
            builder: (context, snap) {
              final all = snap.data ?? const <Ride>[];
              final years = {for (final r in all) int.tryParse(r.date.substring(0, 4)) ?? 0}.toList()
                ..sort((a, b) => b.compareTo(a));
              final kinds = {for (final r in all) if ((r.kind ?? '').isNotEmpty) r.kind!}.toList()..sort();
              final list = all.where((r) {
                if (year != null && !r.date.startsWith('$year')) return false;
                if (horseId != null && r.horseId != horseId) return false;
                if (kind != null && r.kind != kind) return false;
                if (search.isNotEmpty) {
                  final hay = '${names[r.horseId]} ${r.focus} ${r.remark} ${r.trainer} ${r.nextFocus}'.toLowerCase();
                  if (!hay.contains(search.toLowerCase())) return false;
                }
                return true;
              }).toList();
              final minutes = list.fold<int>(0, (s, r) => s + (r.minutes ?? 0));
              final takeover = planLessonTakeover(all);
              final openDoubts = takeover.doubts.where((d) => !hiddenDoubts.contains(d.ride.id)).length;
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          icon: const Icon(Icons.bookmarks_outlined),
                          label: const Text('Aus Vorlage'),
                          onPressed: () async {
                            final e = await pickTemplate(context, vorlageReit);
                            if (e == null || !context.mounted) return;
                            openRide(context, template: jsonDecode(e.data) as Map<String, dynamic>);
                          },
                        ),
                        if (takeover.assign.isNotEmpty || openDoubts > 0)
                          FilledButton.tonalIcon(
                            icon: const Icon(Icons.format_list_numbered),
                            label: Text(takeover.assign.isNotEmpty
                                ? 'Stundennummern übernehmen (${takeover.assign.length})'
                                : 'Unklare Stundennummern ($openDoubts)'),
                            onPressed: () => _lessonTakeover(takeover, names),
                          ),
                        _drop<int>('Jahr', year, years, (v) => setState(() { year = v; shown = 100; }), (v) => '$v'),
                        _drop<String>('Pferd', horseId, [for (final h in horses) h.id],
                            (v) => setState(() { horseId = v; shown = 100; }), (v) => names[v] ?? '?'),
                        _drop<String>('Art', kind, kinds, (v) => setState(() { kind = v; shown = 100; }), (v) => v),
                        SchriftBreite(
                          width: 180,
                          child: TextField(
                            decoration: const InputDecoration(
                                labelText: 'Suchen', prefixIcon: Icon(Icons.search), isDense: true),
                            onChanged: (v) => setState(() => search = v),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text('${list.length} Einheiten · ${fmtNum(minutes / 60)} Stunden',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                  Expanded(
                    child: list.isEmpty
                        ? const EmptyNote('Keine Einheiten gefunden.')
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 90),
                            itemCount: list.length > shown ? shown + 1 : list.length,
                            itemBuilder: (c, i) {
                              if (i >= shown) {
                                return TextButton(
                                    onPressed: () => setState(() => shown += 200),
                                    child: Text('Weitere anzeigen (${list.length - shown} übrig)'));
                              }
                              final r = list[i];
                              return RideTile(ride: r, horseName: names[r.horseId] ?? '?');
                            },
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  /// Einmalige Übernahme der Reit-/Longenstunden-Nummern aus den Bemerkungen.
  Future<void> _lessonTakeover(LessonTakeover plan, Map<String, String> names) async {
    final repo = Services.of(context).repo;
    final riding = plan.assign.length;
    final go = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Stundennummern aus den Bemerkungen'),
        content: SizedBox(
          width: 560,
          child: ListView(shrinkWrap: true, children: [
            Text(riding == 0
                ? 'Alle eindeutigen Nummern sind übernommen.'
                : '$riding Einheiten haben in der Bemerkung genau eine passende Nummer, z. B. „Reitstunde 57“. '
                    'Die Nummer wird in das neue Feld übernommen. Die Bemerkung und alles andere bleiben unverändert.'),
            if (plan.doubts.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Nicht eindeutig (${plan.doubts.length}), wird nicht übernommen. Antippen öffnet die Einheit, '
                  'dort lässt sich die Nummer von Hand eintragen:',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              for (final d in plan.doubts)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text('${dateFmt.format(parseIso(d.ride.date) ?? DateTime.now())} · ${names[d.ride.horseId] ?? '?'}'),
                  subtitle: Text('${d.reason}\nBemerkung: ${d.ride.remark ?? ''}', maxLines: 3, overflow: TextOverflow.ellipsis),
                  onTap: () => Navigator.pop(c, 'open:${d.ride.id}'),
                ),
            ],
          ]),
        ),
        actions: [
          if (plan.doubts.isNotEmpty)
            TextButton(onPressed: () => Navigator.pop(c, 'hide'), child: const Text('Unklare ausblenden')),
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Schließen')),
          if (riding > 0) FilledButton(onPressed: () => Navigator.pop(c, 'apply'), child: Text('$riding übernehmen')),
        ],
      ),
    );
    if (!mounted || go == null) return;
    if (go == 'apply') {
      final n = await repo.applyLessonNos(plan.assign);
      if (mounted) toast(context, '$n Stundennummern übernommen.');
    } else if (go == 'hide') {
      final ids = {...hiddenDoubts, for (final d in plan.doubts) d.ride.id};
      await repo.setSetting(lessonDoubtsHiddenKey, (ids.toList()..sort()).join(','));
      setState(() => hiddenDoubts = ids);
    } else if (go.startsWith('open:')) {
      final r = plan.doubts.firstWhere((d) => d.ride.id == go.substring(5)).ride;
      await openRide(context, ride: r);
    }
  }

  Widget _drop<T>(String label, T? value, List<T> items, ValueChanged<T?> on, String Function(T) show) {
    return PassendeBreite(
      minWidth: 170,
      child: DropdownButtonFormField<T>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label, isDense: true),
        items: [
          DropdownMenuItem<T>(value: null, child: Text('alle')),
          for (final i in items) DropdownMenuItem(value: i, child: Text(show(i), overflow: TextOverflow.ellipsis)),
        ],
        onChanged: on,
      ),
    );
  }
}

class RideTile extends StatelessWidget {
  const RideTile({super.key, required this.ride, required this.horseName, this.showHorse = true});
  final Ride ride;
  final String horseName;
  final bool showHorse;

  @override
  Widget build(BuildContext context) {
    final r = ride;
    final d = parseIso(r.date);
    return Card(
      child: ListTile(
        title: Text('${d == null ? r.date : dateFmt.format(d)}${showHorse ? ' · $horseName' : ''}'
            '${r.lessonNo != null && lessonKindOf(r.frame) != null ? ' · ${lessonLabel(lessonKindOf(r.frame)!, r.lessonNo!)}' : ''}'),
        subtitle: Text([
          if ((r.kind ?? '').isNotEmpty) r.kind!,
          if (r.minutes != null) '${r.minutes} Min.',
          if ((r.focus ?? '').isNotEmpty) r.focus!,
          if ((r.exam ?? '').isNotEmpty) 'Turnier: ${r.exam}',
        ].join(' · ')),
        trailing: (r.placing ?? '').isNotEmpty ? AmpelChip(r.placing!, level: 0) : null,
        onTap: () => openRide(context, ride: r),
      ),
    );
  }
}

class HorseRidesTab extends StatelessWidget {
  const HorseRidesTab({super.key, required this.horse});
  final Horse horse;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
          heroTag: 'horseRide',
          onPressed: () => openRide(context, horseId: horse.id),
          icon: const Icon(Icons.add),
          label: const Text('Einheit')),
      body: StreamBuilder<List<Ride>>(
        stream: repo.watchRides(),
        builder: (context, snap) {
          final list = (snap.data ?? const <Ride>[]).where((r) => r.horseId == horse.id).toList();
          if (list.isEmpty) return const EmptyNote('Mit diesem Pferd gibt es noch keine Einheiten.');
          final minutes = list.fold<int>(0, (s, r) => s + (r.minutes ?? 0));
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('${list.length} Einheiten · ${fmtNum(minutes / 60)} Stunden · '
                    'zuletzt ${dateFmt.format(parseIso(list.first.date) ?? DateTime.now())}',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
              for (final r in list.take(200)) RideTile(ride: r, horseName: horse.name, showHorse: false),
            ],
          );
        },
      ),
    );
  }
}

// ------------------------------------------------------------------ Einheit bearbeiten

class _Det {
  _Det({this.id, this.section, this.area, this.exercise, this.minutes, this.reps, this.quality,
      this.difficulty, this.reaction, this.wentWell, this.wasHard, this.nextHint});
  String? id, section, area, exercise, reps, reaction, wentWell, wasHard, nextHint;
  int? minutes, quality, difficulty;
}

class RideEditPage extends StatefulWidget {
  const RideEditPage({super.key, this.ride, this.horseId, this.date, this.template, this.copyOf});
  final Ride? ride;

  /// Kopie: Pferd, Art, Ort, Dauer, Schwerpunkt, Übungen usw. werden übernommen, Datum ist heute;
  /// Bewertungen, Bemerkung und Turnierergebnis bleiben leer.
  final Ride? copyOf;

  /// Vorbelegung aus einer Vorlage: horseId, kind, minutes, focus.
  final Map<String, dynamic>? template;
  final String? horseId;
  final String? date;
  @override
  State<RideEditPage> createState() => _RideEditPageState();
}

class _RideEditPageState extends State<RideEditPage> {
  late String date;
  String? horseId, rider, kind, frame, trainer, place, intensity, weather, tPlace;
  int? rSeat, rLoose, rThrough, rSatisfied;
  final t = <String, TextEditingController>{};
  static const keys = ['minutes', 'cost', 'focus', 'remark', 'feeling', 'nextFocus', 'exam', 'tClass',
    'placing', 'placeNo', 'fieldSize', 'grade', 'pulseAvg', 'pulseMax'];
  List<_Det> details = [];
  final removed = <String>[];
  bool loaded = false;
  String? lastHint;
  List<Horse> horses = [];
  List<Ride> allRides = [];
  bool ridesLoaded = false;
  final lessonC = TextEditingController();
  String? _lastSuggested, _autoRemark;

  Ride? get ride => widget.ride;

  @override
  void initState() {
    super.initState();
    final r = ride;
    date = r?.date ?? widget.date ?? isoDate(DateTime.now());
    horseId = r?.horseId ?? widget.horseId;
    rider = r?.rider;
    kind = r?.kind;
    frame = r?.frame;
    trainer = r?.trainer;
    place = r?.place;
    intensity = r?.intensity;
    weather = r?.weather;
    tPlace = r?.tournamentPlace;
    rSeat = r?.rateSeat;
    rLoose = r?.rateLoose;
    rThrough = r?.rateThrough;
    rSatisfied = r?.rateSatisfied;
    final v = <String, String?>{
      'minutes': r?.minutes?.toString(), 'cost': r?.cost == null ? null : fmtNum(r!.cost, digits: 2),
      'focus': r?.focus, 'remark': r?.remark, 'feeling': r?.feeling, 'nextFocus': r?.nextFocus,
      'exam': r?.exam, 'tClass': r?.tournamentClass, 'placing': r?.placing,
      'placeNo': r?.placeNo?.toString(), 'fieldSize': r?.fieldSize?.toString(),
      'grade': r?.grade == null ? null : fmtNum(r!.grade, digits: 2),
      'pulseAvg': r?.pulseAvg?.toString(), 'pulseMax': r?.pulseMax?.toString(),
    };
    for (final k in keys) {
      t[k] = TextEditingController(text: v[k] ?? '');
    }
    lessonC.text = r?.lessonNo?.toString() ?? '';
    final c = widget.copyOf;
    if (r == null && c != null) {
      horseId = c.horseId;
      rider = c.rider;
      kind = c.kind;
      frame = c.frame;
      trainer = c.trainer;
      place = c.place;
      intensity = c.intensity;
      t['minutes']!.text = c.minutes?.toString() ?? '';
      t['cost']!.text = c.cost == null ? '' : fmtNum(c.cost!, digits: 2);
      t['focus']!.text = c.focus ?? '';
    }
    final tpl = widget.template;
    if (r == null && tpl != null) {
      horseId = tpl['horseId'] as String? ?? horseId;
      kind = tpl['kind'] as String? ?? kind;
      if (tpl['minutes'] != null) t['minutes']!.text = '${tpl['minutes']}';
      t['focus']!.text = tpl['focus'] as String? ?? '';
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (loaded) return;
    loaded = true;
    final repo = Services.of(context).repo;
    repo.horses().then((h) {
      if (mounted) setState(() => horses = h);
    });
    if (ride == null && rider == null) {
      repo.defaultPerson().then((p) {
        if (mounted && rider == null) setState(() => rider = p);
      });
    }
    repo.watchRides().first.then((rows) {
      if (!mounted) return;
      setState(() {
        allRides = rows;
        ridesLoaded = true;
        // Bestehende Einheit: nichts vorschlagen, nur bei neuen oder beim Wechsel des Rahmens.
        if (ride == null) _suggestLesson();
      });
    });
    if (ride != null) {
      repo.watchDetails(ride!.id).first.then((rows) {
        if (!mounted) return;
        setState(() => details = [
              for (final d in rows)
                _Det(id: d.id, section: d.section, area: d.area, exercise: d.exercise, minutes: d.minutes,
                    reps: d.reps, quality: d.quality, difficulty: d.difficulty, reaction: d.reaction,
                    wentWell: d.wentWell, wasHard: d.wasHard, nextHint: d.nextHint),
            ]);
      });
    } else if (widget.copyOf != null) {
      repo.watchDetails(widget.copyOf!.id).first.then((rows) {
        if (!mounted) return;
        setState(() => details = [
              for (final d in rows)
                _Det(section: d.section, area: d.area, exercise: d.exercise, minutes: d.minutes,
                    reps: d.reps, difficulty: d.difficulty),
            ]);
      });
      if (horseId != null) _horseChosen(horseId!);
    } else if (horseId != null) {
      _horseChosen(horseId!);
    }
  }

  @override
  void dispose() {
    lessonC.dispose();
    for (final c in t.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// Beim Wählen eines Pferdes: letzte Einheit zeigen und Vorgaben übernehmen.
  Future<void> _horseChosen(String id) async {
    final repo = Services.of(context).repo;
    final last = await repo.lastRideOf(id, before: date);
    if (!mounted) return;
    setState(() {
      horseId = id;
      lastHint = last?.nextFocus;
      if (ride == null && last != null) {
        kind ??= last.kind;
        frame ??= last.frame;
        trainer ??= last.trainer;
        place ??= last.place;
        if (t['minutes']!.text.isEmpty && last.minutes != null) t['minutes']!.text = '${last.minutes}';
      }
      if (ride == null) _suggestLesson();
    });
  }

  /// Reit-/Longenstunde: nächste Nummer vorschlagen, solange keine eigene eingetragen ist.
  void _suggestLesson() {
    final kind = lessonKindOf(frame);
    if (kind == null || !ridesLoaded) {
      _syncRemark();
      return;
    }
    final cur = lessonC.text.trim();
    if (cur.isEmpty || cur == _lastSuggested) {
      final n = '${nextLessonNo(allRides, kind, exceptId: ride?.id)}';
      lessonC.text = n;
      _lastSuggested = n;
    }
    _syncRemark();
  }

  /// Neue Einheit: „Reitstunde 58“ in die Bemerkung, sofern dort nichts Eigenes steht.
  void _syncRemark() {
    if (ride != null) return;
    final rc = t['remark']!;
    final kind = lessonKindOf(frame);
    final n = int.tryParse(lessonC.text.trim());
    final own = rc.text.trim().isNotEmpty && rc.text != _autoRemark;
    if (own) return;
    if (kind == null || n == null) {
      if (_autoRemark != null && rc.text == _autoRemark) rc.text = '';
      _autoRemark = null;
      return;
    }
    rc.text = _autoRemark = lessonLabel(kind, n);
  }

  Future<void> _saveTemplate() async {
    final repo = Services.of(context).repo;
    final horse = horses.where((h) => h.id == horseId).firstOrNull;
    final name = await askTemplateName(context, '${horse?.name ?? ''} ${kind ?? ''}'.trim());
    if (name == null) return;
    await repo.saveEntry(type: vorlageReit, title: name, data: jsonEncode({
      'horseId': horseId,
      'kind': kind,
      'minutes': int.tryParse(t['minutes']!.text.trim()),
      'focus': nullIfEmpty(t['focus']!.text),
    }));
    if (mounted) toast(context, 'Vorlage „$name“ gespeichert.');
  }

  Future<void> _save() async {
    if (horseId == null) {
      toast(context, 'Bitte ein Pferd wählen.');
      return;
    }
    final repo = Services.of(context).repo;
    String? tx(String k) => nullIfEmpty(t[k]!.text);
    int? iv(String k) => int.tryParse(t[k]!.text.trim());
    final data = RidesCompanion(
      date: Value(date),
      horseId: Value(horseId!),
      rider: Value(rider),
      kind: Value(kind),
      frame: Value(frame),
      trainer: Value(trainer),
      place: Value(place),
      minutes: Value(iv('minutes')),
      cost: Value(parseNum(t['cost']!.text)),
      intensity: Value(intensity),
      focus: Value(tx('focus')),
      rateSeat: Value(rSeat),
      rateLoose: Value(rLoose),
      rateThrough: Value(rThrough),
      rateSatisfied: Value(rSatisfied),
      weather: Value(weather),
      remark: Value(tx('remark')),
      feeling: Value(tx('feeling')),
      nextFocus: Value(tx('nextFocus')),
      tournamentPlace: Value(tPlace),
      exam: Value(tx('exam')),
      tournamentClass: Value(tx('tClass')),
      placing: Value(tx('placing')),
      placeNo: Value(iv('placeNo')),
      fieldSize: Value(iv('fieldSize')),
      grade: Value(parseNum(t['grade']!.text)),
      pulseAvg: Value(iv('pulseAvg')),
      pulseMax: Value(iv('pulseMax')),
      lessonNo: Value(lessonKindOf(frame) == null ? null : int.tryParse(lessonC.text.trim())),
    );
    final punkt = widget.copyOf != null ? await RueckgaengigPunkt.setzen(context) : null;
    final id = await repo.saveRide(id: ride?.id, data: data);
    for (final r in removed) {
      await repo.softDelete(repo.db.rideDetails, r);
    }
    for (var i = 0; i < details.length; i++) {
      final d = details[i];
      await repo.saveDetail(
        id: d.id,
        rideId: id,
        data: RideDetailsCompanion(
          orderNo: Value(i),
          section: Value(d.section),
          area: Value(d.area),
          exercise: Value(d.exercise),
          minutes: Value(d.minutes),
          reps: Value(d.reps),
          quality: Value(d.quality),
          difficulty: Value(d.difficulty),
          reaction: Value(d.reaction),
          wentWell: Value(d.wentWell),
          wasHard: Value(d.wasHard),
          nextHint: Value(d.nextHint),
        ),
      );
    }
    if (mounted) Navigator.pop(context);
    await punkt?.anbieten('Kopie gespeichert.');
  }

  Future<void> _delete() async {
    final repo = Services.of(context).repo;
    if (!await confirm(context, 'Diese Einheit wirklich löschen?', ok: 'Löschen')) return;
    if (!mounted) return;
    await mitRueckgaengig(context, 'Einheit gelöscht.', () => repo.softDelete(repo.db.rides, ride!.id));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isTournament = frame == 'Turnier' ||
        (ride?.exam ?? '').isNotEmpty ||
        (tPlace ?? '').isNotEmpty;
    Widget gap(Widget w) => Padding(padding: const EdgeInsets.only(bottom: 12), child: w);
    return Scaffold(
      appBar: AppBar(
        title: Text(ride == null ? (widget.copyOf == null ? 'Neue Reiteinheit' : 'Einheit kopieren') : 'Einheit bearbeiten'),
        actions: [
          if (horseId != null)
            IconButton(
              tooltip: 'Als Vorlage speichern',
              icon: const Icon(Icons.bookmark_add_outlined),
              onPressed: _saveTemplate,
            ),
          if (ride != null)
            IconButton(tooltip: 'Löschen', icon: const Icon(Icons.delete_outline), onPressed: _delete),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          gap(DateField(label: 'Datum', value: date, onChanged: (v) {
            if (v != null) setState(() => date = v);
          })),
          gap(DropdownButtonFormField<String>(
            initialValue: horses.any((h) => h.id == horseId) ? horseId : null,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Pferd'),
            items: [for (final h in horses) DropdownMenuItem(value: h.id, child: Text(h.name))],
            onChanged: (v) {
              if (v != null) _horseChosen(v);
            },
          )),
          if (lastHint != null && lastHint!.isNotEmpty)
            gap(Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: AppColors.yellow, borderRadius: BorderRadius.circular(8)),
              child: Text('Fokus fürs nächste Mal (letzte Einheit): $lastHint',
                  style: TextStyle(color: AppColors.yellowText)),
            )),
          gap(ChoiceField(label: 'Reiter', listKey: 'personen', value: rider, onChanged: (v) => setState(() => rider = v))),
          gap(ChoiceField(label: 'Art', listKey: 'art', value: kind, onChanged: (v) => setState(() => kind = v))),
          gap(ChoiceField(label: 'Rahmen', listKey: 'rahmen', value: frame, onChanged: (v) => setState(() {
                frame = v;
                _suggestLesson();
              }))),
          if (lessonKindOf(frame) != null)
            gap(TextBox(lessonC, 'Nr. der ${lessonKindOf(frame)}', number: true,
                onChanged: (_) => setState(_syncRemark))),
          gap(ChoiceField(label: 'Trainer', listKey: 'trainer', value: trainer, onChanged: (v) => setState(() => trainer = v))),
          gap(ChoiceField(label: 'Ort / Stall', listKey: 'ort', value: place, onChanged: (v) => setState(() => place = v))),
          gap(Row(children: [
            Expanded(child: TextBox(t['minutes']!, 'Dauer (Minuten)', number: true)),
            const SizedBox(width: 12),
            Expanded(child: TextBox(t['cost']!, 'Kosten (€)', number: true)),
          ])),
          gap(ChoiceField(label: 'Intensität', listKey: 'intensitaet', value: intensity, onChanged: (v) => setState(() => intensity = v))),
          gap(TextBox(t['focus']!, 'Schwerpunkt')),
          const Padding(padding: EdgeInsets.only(top: 4, bottom: 4), child: Text('Bewertung', style: TextStyle(fontWeight: FontWeight.bold))),
          StarsRow(label: 'Sitz', value: rSeat, onChanged: (v) => setState(() => rSeat = v)),
          StarsRow(label: 'Losgelassenheit', value: rLoose, onChanged: (v) => setState(() => rLoose = v)),
          StarsRow(label: 'Durchlässigkeit', value: rThrough, onChanged: (v) => setState(() => rThrough = v)),
          StarsRow(label: 'Zufriedenheit', value: rSatisfied, onChanged: (v) => setState(() => rSatisfied = v)),
          const SizedBox(height: 12),
          gap(ChoiceField(label: 'Wetter', listKey: 'wetter', value: weather, onChanged: (v) => setState(() => weather = v))),
          gap(TextBox(t['remark']!, 'Bemerkung', lines: 3)),
          gap(TextBox(t['feeling']!, 'Gefühl / Eindruck', lines: 2)),
          gap(TextBox(t['nextFocus']!, 'Fokus fürs nächste Mal', lines: 2)),
          if (isTournament) ...[
            const Divider(),
            const Text('Turnier', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            gap(StreamBuilder<List<Entry>>(
              stream: Services.of(context).repo.watchEntries('turnierort'),
              builder: (c, s) {
                final names = [for (final e in s.data ?? const <Entry>[]) e.title];
                if (tPlace != null && !names.contains(tPlace)) names.add(tPlace!);
                return DropdownButtonFormField<String>(
                  initialValue: tPlace,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Turnierort'),
                  items: [
                    const DropdownMenuItem<String>(value: '', child: Text('–')),
                    for (final n in names) DropdownMenuItem(value: n, child: Text(n)),
                  ],
                  onChanged: (v) => setState(() => tPlace = (v ?? '').isEmpty ? null : v),
                );
              },
            )),
            gap(TextBox(t['exam']!, 'Prüfung')),
            gap(TextBox(t['tClass']!, 'Klasse')),
            gap(Row(children: [
              Expanded(child: TextBox(t['placing']!, 'Platzierung')),
              const SizedBox(width: 12),
              Expanded(child: TextBox(t['placeNo']!, 'Platz Nr.', number: true)),
            ])),
            gap(Row(children: [
              Expanded(child: TextBox(t['fieldSize']!, 'Starter', number: true)),
              const SizedBox(width: 12),
              Expanded(child: TextBox(t['grade']!, 'Note', number: true)),
            ])),
            gap(Row(children: [
              Expanded(child: TextBox(t['pulseAvg']!, 'Puls Ø', number: true)),
              const SizedBox(width: 12),
              Expanded(child: TextBox(t['pulseMax']!, 'Puls max', number: true)),
            ])),
          ],
          const Divider(),
          Row(
            children: [
              const Expanded(child: Text('Trainingsdetails', style: TextStyle(fontWeight: FontWeight.bold))),
              OutlinedButton.icon(
                  onPressed: () => _editDetail(null),
                  icon: const Icon(Icons.add),
                  label: const Text('Übung')),
            ],
          ),
          if (details.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text('Einzelne Übungen dieser Einheit (optional).', style: TextStyle(color: AppColors.textDim)),
            ),
          for (var i = 0; i < details.length; i++)
            Card(
              child: ListTile(
                title: Text([
                  if ((details[i].section ?? '').isNotEmpty) details[i].section!,
                  if ((details[i].exercise ?? '').isNotEmpty) details[i].exercise!,
                ].join(' – ')),
                subtitle: Text([
                  if ((details[i].area ?? '').isNotEmpty) details[i].area!,
                  if (details[i].minutes != null) '${details[i].minutes} Min.',
                  if (details[i].quality != null) 'Qualität ${details[i].quality}',
                ].join(' · ')),
                onTap: () => _editDetail(i),
              ),
            ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton.icon(onPressed: _save, icon: const Icon(Icons.check), label: const Text('Speichern')),
              if (ride != null)
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
                      builder: (_) => RideEditPage(copyOf: ride, date: isoDate(DateTime.now())))),
                  icon: const Icon(Icons.copy_outlined),
                  label: const Text('Kopieren'),
                ),
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
            ],
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Future<void> _editDetail(int? index) async {
    final d = index == null ? _Det() : details[index];
    String? section = d.section, area = d.area;
    int? quality = d.quality, difficulty = d.difficulty;
    final exercise = TextEditingController(text: d.exercise ?? '');
    final minutes = TextEditingController(text: d.minutes?.toString() ?? '');
    final reps = TextEditingController(text: d.reps ?? '');
    final reaction = TextEditingController(text: d.reaction ?? '');
    final well = TextEditingController(text: d.wentWell ?? '');
    final hard = TextEditingController(text: d.wasHard ?? '');
    final hint = TextEditingController(text: d.nextHint ?? '');
    await showDialog<void>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setS) => AlertDialog(
          title: Text(index == null ? 'Neue Übung' : 'Übung bearbeiten'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                ChoiceField(label: 'Abschnitt', listKey: 'abschnitt', value: section, onChanged: (v) => setS(() => section = v)),
                const SizedBox(height: 10),
                ChoiceField(label: 'Bereich', listKey: 'bereichUebung', value: area, onChanged: (v) => setS(() => area = v)),
                const SizedBox(height: 10),
                TextBox(exercise, 'Übung'),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: TextBox(minutes, 'Minuten', number: true)),
                  const SizedBox(width: 10),
                  Expanded(child: TextBox(reps, 'Wiederholungen')),
                ]),
                const SizedBox(height: 6),
                StarsRow(label: 'Qualität', value: quality, onChanged: (v) => setS(() => quality = v)),
                StarsRow(label: 'Schwierigkeit', value: difficulty, onChanged: (v) => setS(() => difficulty = v)),
                const SizedBox(height: 6),
                TextBox(reaction, 'Reaktion des Pferdes'),
                const SizedBox(height: 10),
                TextBox(well, 'Was gut klappte'),
                const SizedBox(height: 10),
                TextBox(hard, 'Was schwerfiel'),
                const SizedBox(height: 10),
                TextBox(hint, 'Hinweis fürs nächste Mal'),
              ]),
            ),
          ),
          actions: [
            if (index != null)
              TextButton(
                  onPressed: () async {
                    if (!await confirmDelete(c, 'Diese Übung')) return;
                    setState(() {
                      final x = details.removeAt(index);
                      if (x.id != null) removed.add(x.id!);
                    });
                    if (c.mounted) Navigator.pop(c);
                  },
                  child: Text('Löschen', style: TextStyle(color: AppColors.redText))),
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
            FilledButton(
                onPressed: () {
                  d
                    ..section = section
                    ..area = area
                    ..exercise = nullIfEmpty(exercise.text)
                    ..minutes = int.tryParse(minutes.text.trim())
                    ..reps = nullIfEmpty(reps.text)
                    ..quality = quality
                    ..difficulty = difficulty
                    ..reaction = nullIfEmpty(reaction.text)
                    ..wentWell = nullIfEmpty(well.text)
                    ..wasHard = nullIfEmpty(hard.text)
                    ..nextHint = nullIfEmpty(hint.text);
                  setState(() {
                    if (index == null) details.add(d);
                  });
                  Navigator.pop(c);
                },
                child: const Text('Übernehmen')),
          ],
        ),
      ),
    );
    for (final x in [exercise, minutes, reps, reaction, well, hard, hint]) {
      x.dispose();
    }
  }
}
