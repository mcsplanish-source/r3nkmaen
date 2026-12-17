import 'dart:convert';

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/entry_specs.dart';
import '../data/finance_repo.dart' show recurringType, fixType, budgetType;
import '../logic/leistung.dart' show arten, kZonen;
import '../logic/recurring.dart' show RecEvery, recEveryLabels;
import 'finanzen/finanzen_page.dart' show FinanzenPage;
import 'sport/leistungen_page.dart' show editMetric, editZonen;
import '../logic/search.dart';
import '../ui/services.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import '../ui/shell.dart';
import 'entry_open.dart';
import 'hilfe_page.dart';
import 'notizen/notizen_page.dart';
import 'reiten/wissen_page.dart' show editEntry, ChecklistViewPage;
import 'reiten/calendar_page.dart';
import 'reiten/forms.dart' show EmptyNote;
import 'sport/exercise_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key, this.initial = ''});
  final String initial;
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final c = TextEditingController(text: widget.initial);
  List<SearchHit> hits = const [];
  bool loaded = false;
  bool withArchive = false;
  String area = 'Alle';
  List<String> recent = [];
  late List<Booking> bookings;
  late List<Horse> horses;
  late List<Task> tasks;
  late List<SportSet> sets;
  late List<Ride> rides;
  late List<Entry> noteEntries, wissen;
  List<SportMetric> metricRows = const [];
  final docs = <SearchDoc>[];

  static String _dmy(String? iso) {
    if (iso == null || iso.length < 10) return iso ?? '';
    return '${iso.substring(8, 10)}.${iso.substring(5, 7)}.${iso.substring(0, 4)}';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!loaded) _load();
  }

  Future<void> _load() async {
    final repo = Services.of(context).repo;
    final db = repo.db;
    bookings = await (db.select(db.bookings)
          ..where((t) => t.deleted.equals(false))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
    horses = await db.select(db.horses).get();
    tasks = await db.select(db.tasks).get();
    sets = await db.select(db.sportSets).get();
    rides = await db.select(db.rides).get();
    noteEntries = await (db.select(db.entries)
          ..where((t) => t.type.equals(notizType))
          ..where((t) => t.deleted.equals(false)))
        .get();
    final types = [for (final x in entrySpecs) x.type];
    wissen = await (db.select(db.entries)
          ..where((t) => t.type.isIn(types))
          ..where((t) => t.deleted.equals(false)))
        .get();
    final runs = await db.select(db.sportRuns).get();
    final others = await db.select(db.sportOther).get();
    final days = await db.select(db.workDays).get();
    final vehicles = await db.select(db.vehicles).get();
    final bills = await db.select(db.medBills).get();
    final carItems = await db.select(db.carItems).get();
    final health = await db.select(db.horseHealth).get();
    final horseDays = await db.select(db.horseDays).get();
    final calDays = await db.select(db.calendarDays).get();
    final details = await db.select(db.rideDetails).get();
    final checklists = await (db.select(db.entries)
          ..where((t) => t.type.equals(checklistType))
          ..where((t) => t.deleted.equals(false)))
        .get();
    final metrics = await db.select(db.sportMetrics).get();
    final finEntries = await (db.select(db.entries)
          ..where((t) => t.type.isIn([recurringType, fixType, budgetType]))
          ..where((t) => t.deleted.equals(false)))
        .get();
    final termine = await (db.select(db.appointments)..where((t) => t.deleted.equals(false))).get();
    final raw = await repo.localValue('suchverlauf');
    recent = raw == null ? [] : (jsonDecode(raw) as List).cast<String>();

    String j(Iterable<Object?> l) => l.where((x) => x != null && '$x'.isNotEmpty).join(' ');
    docs.clear();
    for (final r in runs.where((r) => !r.deleted)) {
      docs.add(SearchDoc('Läufe', '${r.kind ?? 'Lauf'}${r.km == null ? '' : ' · ${r.km} km'}', _dmy(r.date), 'sport_runs', r.id,
          j([r.kind, r.note, r.weather, r.shoes, r.watch]), date: r.date));
    }
    metricRows = metrics.where((m) => !m.deleted).toList();
    for (final m in metricRows) {
      final art = arten[m.kind]?.label ?? m.kind;
      final v = m.value == null ? '' : ' · ${m.value!.toStringAsFixed(m.value! % 1 == 0 ? 0 : 1)} ${arten[m.kind]?.einheit ?? ''}'.trimRight();
      docs.add(SearchDoc('Körperwerte', art, '${_dmy(m.date)}$v', 'sport_metrics', m.id, j([art, m.kind, m.source, m.note]), date: m.date));
    }
    for (final e in finEntries) {
      Map d = const {};
      try {
        d = jsonDecode(e.data) as Map;
      } catch (_) {}
      String eur(Object? x) => x is num ? '${x.toStringAsFixed(2)} €' : '';
      if (e.type == recurringType) {
        final every = RecEvery.values.where((x) => x.name == d['every']).firstOrNull ?? RecEvery.monthly;
        docs.add(SearchDoc('Regelbuchungen', e.title, '${recEveryLabels[every]} · ${eur(d['amount'])}', 'fin_regel', e.id,
            j([e.title, d['note'], d['category'], d['sub'], d['account'], d['toAccount']]),
            amount: d['amount'] is num ? (d['amount'] as num).toDouble() : null));
      } else if (e.type == fixType) {
        final sub = (d['sub'] ?? '').toString();
        docs.add(SearchDoc('Fixkosten', sub.isEmpty ? e.title : '${e.title} · $sub', d['active'] == false ? 'ausgeblendet' : 'Fixkostenliste',
            'fin_regel', e.id, j([e.title, sub])));
      } else {
        docs.add(SearchDoc('Budgets', e.title, 'Monatsbudget ${eur(d['monthly'])}', 'fin_regel', e.id, j([e.title]),
            amount: d['monthly'] is num ? (d['monthly'] as num).toDouble() : null));
      }
    }
    for (final r in others.where((r) => !r.deleted)) {
      docs.add(SearchDoc('Anderer Sport', r.sport, _dmy(r.date), 'sport_other', r.id, j([r.sport, r.note, r.weather, r.watch]),
          date: r.date, amount: r.cost));
    }
    for (final d in days.where((d) => !d.deleted && ((d.note ?? '').isNotEmpty || d.change != null || d.planned != null))) {
      docs.add(SearchDoc('Arbeitstage', '${_dmy(d.date)} · ${d.change ?? (d.planned == null ? 'Eintrag' : 'geplant: ${d.planned}')}',
          d.note ?? '', 'work_days', d.id, j([d.note, d.change, d.planned]), date: d.date));
    }
    for (final t in termine) {
      docs.add(SearchDoc('Termine', t.title, '${_dmy(t.startAt.substring(0, 10))}${(t.location ?? '').isEmpty ? '' : ' · ${t.location}'}',
          'appointments', t.id, j([t.title, t.location, t.note]), date: t.startAt.substring(0, 10)));
    }
    for (final v in vehicles.where((v) => !v.deleted)) {
      docs.add(SearchDoc('Fahrzeug', v.name, v.tuvDue == null ? '' : 'TÜV ${_dmy(v.tuvDue)}', 'haushalt', v.id, j([v.name, v.notes]),
          date: v.tuvDue));
    }
    final vname = {for (final v in vehicles) v.id: v.name};
    for (final it in carItems.where((x) => !x.deleted)) {
      docs.add(SearchDoc('Fahrzeug', '${vname[it.vehicleId] ?? 'Fahrzeug'} · ${it.category ?? it.kind}',
          '${_dmy(it.date)} · ${it.amount.toStringAsFixed(2)} €', 'haushalt', it.id, j([it.category, it.comment, it.kind]),
          date: it.date, amount: it.amount));
    }
    for (final b in bills.where((b) => !b.deleted)) {
      docs.add(SearchDoc('Arzt & Versicherung', b.title, '${_dmy(b.billDate)} · ${b.amount.toStringAsFixed(2)} €', 'haushalt', b.id,
          j([b.title, b.note]), date: b.billDate, amount: b.amount));
    }
    for (final e in wissen) {
      String vals = '';
      try {
        vals = (jsonDecode(e.data) as Map).values.whereType<String>().join(' ');
      } catch (_) {}
      docs.add(SearchDoc('Wissen', e.title, entrySpecs.firstWhere((x) => x.type == e.type).singular, 'wissen:${e.type}', e.id,
          '${e.title} $vals'));
    }
    final hname = {for (final h in horses) h.id: h.name};
    for (final x in health.where((x) => !x.deleted)) {
      docs.add(SearchDoc('Pferde-Gesundheit', '${hname[x.horseId] ?? 'Pferd'} · ${x.kind}',
          x.lastOn == null ? (x.note ?? '') : 'zuletzt ${_dmy(x.lastOn)}', 'horse_open', x.horseId, j([x.kind, x.note]), date: x.lastOn));
    }
    for (final x in horseDays.where((x) => !x.deleted)) {
      docs.add(SearchDoc('Pferdekalender', '${hname[x.horseId] ?? 'Pferd'} · ${x.activity ?? 'Eintrag'}',
          '${_dmy(x.date)}${(x.who ?? '').isEmpty ? '' : ' · ${x.who}'}', 'horse_open', x.horseId, j([x.activity, x.who, x.note, hname[x.horseId]]),
          date: x.date));
    }
    for (final x in calDays.where((x) => !x.deleted && (x.note ?? '').isNotEmpty)) {
      docs.add(SearchDoc('Tagesnotizen', _dmy(x.date), x.note!, 'cal_day', x.id, j([x.note]), date: x.date));
    }
    final rideOf = {for (final r in rides) r.id: r};
    for (final x in details.where((x) => !x.deleted && rideOf[x.rideId]?.deleted == false)) {
      final r = rideOf[x.rideId]!;
      docs.add(SearchDoc('Reiteinheiten', '${hname[r.horseId] ?? 'Pferd'} · ${x.exercise ?? x.section ?? 'Übung'}', _dmy(r.date), 'rides', r.id,
          j([x.section, x.area, x.exercise, x.reps, x.reaction, x.wentWell, x.wasHard, x.nextHint])));
    }
    for (final e in checklists) {
      String vals = '';
      try {
        vals = jsonEncode((jsonDecode(e.data) as Map)['groups']);
      } catch (_) {}
      docs.add(SearchDoc('Checklisten', e.title, 'Checkliste (Reiten)', 'checkliste', e.id, '${e.title} $vals'));
    }
    for (final t in helpTopics) {
      docs.add(SearchDoc('Hilfe', t.title, t.intro, 'help', t.title, '${t.title} ${t.intro} ${t.points.join(' ')}'));
    }
    if (!mounted) return;
    setState(() => loaded = true);
    _search();
  }

  void _search() {
    if (!loaded) return;
    final noteDocs = <SearchDoc>[];
    for (final e in noteEntries) {
      final n = NoteData.parse(e.data);
      if (n.archived && !withArchive) continue;
      noteDocs.add(SearchDoc('Notizen', e.title.isEmpty ? '(ohne Titel)' : e.title,
          n.list ? 'Checkliste · ${n.doneCount} von ${n.items.length}' : 'Notiz${n.archived ? ' · archiviert' : ''}', 'notiz', e.id,
          '${e.title} ${n.text} ${n.items.map((i) => i.text).join(' ')}'));
    }
    setState(() => hits = searchAll(c.text,
        bookings: bookings, horses: horses, tasks: tasks, sets: sets, rides: rides, extra: [...noteDocs, ...docs]));
  }

  Future<void> _remember() async {
    final q = c.text.trim();
    if (q.length < 2) return;
    recent = [q, ...recent.where((x) => x.toLowerCase() != q.toLowerCase())].take(8).toList();
    await Services.of(context).repo.setLocalValue('suchverlauf', jsonEncode(recent));
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  Future<void> _open(SearchHit h) async {
    await _remember();
    if (!mounted) return;
    if (h.table == 'exercise') return openExercise(context, h.id);
    if (h.table == 'horses') {
      final horse = horses.where((x) => x.id == h.id).firstOrNull;
      if (horse != null) await openEntry(context, 'horse_open', horse.id);
      return;
    }
    if (h.table == 'notiz') {
      final e = noteEntries.where((x) => x.id == h.id).firstOrNull;
      if (e != null) {
        await Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => NoteEditPage(entry: e, data: NoteData.parse(e.data))));
      }
      return;
    }
    if (h.table.startsWith('wissen:')) {
      final e = wissen.where((x) => x.id == h.id).firstOrNull;
      final spec = entrySpecs.where((x) => x.type == h.table.substring(7)).firstOrNull;
      if (e != null && spec != null) await editEntry(context, spec, e);
      return;
    }
    if (h.table == 'checkliste') {
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ChecklistViewPage(entryId: h.id)));
      return;
    }
    if (h.table == 'cal_day') {
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const HorseCalendarPage()));
      return;
    }
    if (h.table == 'help') {
      await Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => Scaffold(appBar: AppBar(title: const Text('Hilfe')), body: HilfePage(initialQuery: h.title))));
      return;
    }
    if (h.table == 'sport_metrics') {
      final m = metricRows.where((x) => x.id == h.id).firstOrNull;
      if (m == null) return;
      if (m.kind == kZonen) {
        await editZonen(context, quelle: m.source, bestehend: m);
      } else if (arten.containsKey(m.kind)) {
        await editMetric(context, bestehend: m);
      } else {
        Navigator.of(context).popUntil((r) => r.isFirst);
        Shell.navigate?.call(5);
      }
      return;
    }
    if (h.table == 'fin_regel') {
      Navigator.of(context).popUntil((r) => r.isFirst);
      FinanzenPage.tab.value = FinanzenPage.budgetTab;
      Shell.navigate?.call(6);
      return;
    }
    if (h.table == 'haushalt') {
      Navigator.of(context).popUntil((r) => r.isFirst);
      Shell.navigate?.call(8);
      return;
    }
    await openEntry(context, h.table, h.id);
  }

  @override
  Widget build(BuildContext context) {
    final areaCount = <String, int>{};
    for (final h in hits) {
      areaCount[h.area] = (areaCount[h.area] ?? 0) + 1;
    }
    final shown = area == 'Alle' ? hits : hits.where((h) => h.area == area).toList();
    final groups = <String, List<SearchHit>>{};
    for (final h in shown) {
      groups.putIfAbsent(h.group, () => []).add(h);
    }
    final empty = c.text.trim().isEmpty;
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: c,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          cursorColor: Colors.white,
          // Die Kopfleiste ist dunkel; der helle Eingabegrund des Farbschemas würde weiße Schrift unlesbar machen.
          decoration: const InputDecoration(
              hintText: 'Suchen …',
              hintStyle: TextStyle(color: Color(0xB3FFFFFF)),
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none),
          onChanged: (_) {
            area = 'Alle';
            _search();
          },
          onSubmitted: (_) => _remember(),
        ),
      ),
      body: !loaded
          ? const Center(child: CircularProgressIndicator())
          : empty
              ? ListView(padding: const EdgeInsets.all(12), children: [
                  const EmptyNote('Suche in Buchungen, Notizen, Pferden (auch Gesundheit und Pferdekalender), Reiteinheiten (auch Übungen), Checklisten, Sport (auch Körperwerte), Regelbuchungen, Fixkosten, Budgets, Arbeitstagen, Haushalt, Wissen, Aufgaben und der Hilfe. '
                      'Auch Datum („12.03.2026“, „März 2026“) und Beträge („45,90“) werden gefunden.'),
                  if (recent.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text('Zuletzt gesucht', style: TextStyle(color: AppColors.textDim)),
                    Wrap(spacing: 6, children: [
                      for (final r in recent)
                        ActionChip(
                          label: Text(r),
                          onPressed: () {
                            c.text = r;
                            _search();
                          },
                        ),
                    ]),
                  ],
                ])
              : Column(children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Wrap(spacing: 6, runSpacing: 2, crossAxisAlignment: WrapCrossAlignment.center, children: [
                        ChoiceChip(label: Text('Alle (${hits.length})'), selected: area == 'Alle', onSelected: (_) => setState(() => area = 'Alle')),
                        for (final a in searchAreas)
                          if (areaCount.containsKey(a))
                            ChoiceChip(label: Text('$a (${areaCount[a]})'), selected: area == a, onSelected: (_) => setState(() => area = a)),
                        FilterChip(
                          label: const Text('Archiv einbeziehen'),
                          selected: withArchive,
                          onSelected: (v) {
                            withArchive = v;
                            _search();
                          },
                        ),
                      ]),
                    ),
                  ),
                  Expanded(
                    child: shown.isEmpty
                        ? const EmptyNote('Nichts gefunden.')
                        : ListView(padding: const EdgeInsets.all(12), children: [
                            for (final g in groups.entries) ...[
                              SectionCard(
                                title: '${g.key} (${g.value.length})',
                                child: Column(children: [
                                  for (final h in g.value)
                                    ListTile(
                                      dense: true,
                                      contentPadding: EdgeInsets.zero,
                                      title: Text(h.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                                      subtitle: h.subtitle.isEmpty ? null : Text(h.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                                      trailing: Icon(Icons.chevron_right, color: AppColors.textDim),
                                      onTap: () => _open(h),
                                    ),
                                ]),
                              ),
                              const SizedBox(height: 12),
                            ],
                          ]),
                  ),
                ]),
    );
  }
}
