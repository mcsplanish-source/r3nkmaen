import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/reiten_repo.dart';
import '../../data/sport_repo.dart';
import '../../data/vorlagen_repo.dart';
import '../vorlagen.dart';
import '../../logic/sport.dart';
import '../../logic/sport_filter.dart';
import '../../logic/sport_sortierung.dart';
import '../finanzen/fin_widgets.dart' show FilterDrop, monthNames;
import '../../logic/strength.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../reiten/forms.dart';
import 'exercise_page.dart';
import 'sport_widgets.dart';
import '../../ui/rueckgaengig.dart';

double? _num(String s) => s.trim().isEmpty ? null : double.tryParse(s.trim().replaceAll(',', '.'));
int? _int(String s) => s.trim().isEmpty ? null : int.tryParse(s.trim());
String _txt(num? n) => n == null ? '' : n.toString().replaceAll('.', ',');

const _defaultKinds = ['lockerer Dauerlauf', 'Dauerlauf', 'Intervalllauf', 'Langlauf', 'Schwellenlauf', 'Tempolauf', 'Regenerationslauf', 'Wettkampf', 'Wettkampf Testlauf'];

// ============================================================================ Laufen

/// [copy]: [r] dient nur als Vorlage (Einheit, Strecke, Schuhe, Uhr); neuer Eintrag mit Datum heute,
/// Dauer, Puls, Anstrengung, Wetter und Bemerkung bleiben leer.
Future<void> editRun(BuildContext context, SportRun? r, List<SportRun> all, {String? date, bool plan = false, bool copy = false}) async {
  final repo = Services.of(context).repo;
  String? dt = copy ? isoDate(DateTime.now()) : (r?.date ?? date ?? isoDate(DateTime.now()));
  var st = r?.state ?? (plan ? 'geplant' : 'erledigt');
  final kind = TextEditingController(text: r?.kind ?? '');
  final km = TextEditingController(text: _txt(r?.km));
  final dur = TextEditingController(text: copy || r?.seconds == null ? '' : durText(r!.seconds!));
  final hr = TextEditingController(text: copy ? '' : r?.pulseAvg?.toString() ?? '');
  final hrMax = TextEditingController(text: copy ? '' : r?.pulseMax?.toString() ?? '');
  final effort = TextEditingController(text: copy ? '' : r?.effort?.toString() ?? '');
  final weather = TextEditingController(text: copy ? '' : r?.weather ?? '');
  final shoes = TextEditingController(text: r?.shoes ?? (all.isEmpty ? '' : all.first.shoes ?? ''));
  final watch = TextEditingController(text: r?.watch ?? (all.isEmpty ? '' : all.first.watch ?? ''));
  final note = TextEditingController(text: copy ? '' : r?.note ?? '');
  final kinds = {...topValues(all.map((e) => e.kind)), ..._defaultKinds}.toList();
  await showForm(
    context,
    copy ? 'Lauf kopieren' : r == null ? (plan ? 'Lauf planen' : 'Lauf eintragen') : (r.state == 'geplant' ? 'Geplanten Lauf bearbeiten' : 'Lauf bearbeiten'),
    (setS) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ZustandWahl(value: st, onChanged: (v) => setS(() => st = v)),
      const SizedBox(height: 10),
      DateField(label: 'Datum', value: dt, onChanged: (d) => setS(() => dt = d ?? dt)),
      const SizedBox(height: 10),
      SuggestField(controller: kind, label: 'Einheit', options: kinds),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: TextBox(km, 'Strecke (km)', number: true)),
        const SizedBox(width: 10),
        Expanded(child: TextBox(dur, 'Dauer (h:mm:ss)')),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: TextBox(hr, 'Ø HF', number: true)),
        const SizedBox(width: 10),
        Expanded(child: TextBox(hrMax, 'HF max.', number: true)),
      ]),
      const SizedBox(height: 10),
      TextBox(effort, 'Anstrengung 1–10 (ohne Puls für die Belastung)', number: true),
      const SizedBox(height: 10),
      SuggestField(controller: shoes, label: 'Schuhe', options: topValues(all.map((e) => e.shoes))),
      const SizedBox(height: 10),
      TextBox(weather, 'Wetter'),
      const SizedBox(height: 10),
      SuggestField(controller: watch, label: 'Uhr', options: topValues(all.map((e) => e.watch))),
      const SizedBox(height: 10),
      TextBox(note, 'Bemerkung', lines: 2),
    ]),
    save: () async {
      final s = parseDur(dur.text);
      if (dt == null) return 'Bitte ein Datum wählen.';
      if (dur.text.trim().isNotEmpty && s == null) return 'Dauer bitte als h:mm:ss, z. B. 0:54:45.';
      final eff = _int(effort.text);
      if (effort.text.trim().isNotEmpty && (eff == null || eff < 1 || eff > 10)) return 'Anstrengung bitte als Zahl von 1 bis 10.';
      await repo.saveRun(
        id: copy ? null : r?.id,
        data: SportRunsCompanion(
          date: Value(dt!), state: Value(st), kind: Value(nullIfEmpty(kind.text)), km: Value(_num(km.text)), seconds: Value(s),
          pulseAvg: Value(_int(hr.text)), pulseMax: Value(_int(hrMax.text)), effort: Value(_int(effort.text)), weather: Value(nullIfEmpty(weather.text)),
          shoes: Value(nullIfEmpty(shoes.text)), watch: Value(nullIfEmpty(watch.text)), note: Value(nullIfEmpty(note.text)),
        ),
      );
      return null;
    },
    delete: r == null || copy ? null : () => repo.softDelete(repo.db.sportRuns, r.id),
    rueckgaengig: copy ? 'Kopie gespeichert.' : null,
    onCopy: r == null || copy ? null : () => editRun(context, r, all, copy: true),
  );
  for (final c in [kind, km, dur, hr, hrMax, effort, weather, shoes, watch, note]) {
    c.dispose();
  }
}

class RunsTab extends StatefulWidget {
  const RunsTab({super.key});
  @override
  State<RunsTab> createState() => _RunsTabState();
}

class _RunsTabState extends State<RunsTab> {
  static SportFilter _kept = const SportFilter();
  static LaufSortierung? _sortKept;
  SportFilter f = _kept;
  LaufSortierung sort = _sortKept ?? LaufSortierung.datumNeu;
  bool _sortGeladen = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sortGeladen) return;
    _sortGeladen = true;
    Services.of(context).repo.setting(laufSortierungKey).then((v) {
      if (mounted && v != null) setState(() => sort = _sortKept = LaufSortierung.vonKey(v));
    });
  }

  Future<void> _sortieren(LaufSortierung s) async {
    setState(() => sort = _sortKept = s);
    await Services.of(context).repo.setSetting(laufSortierungKey, s.key);
  }
  final kmFrom = TextEditingController(text: _txt(_kept.kmFrom));
  final kmTo = TextEditingController(text: _txt(_kept.kmTo));

  void _set(SportFilter v) => setState(() => f = _kept = v);

  @override
  void dispose() {
    kmFrom.dispose();
    kmTo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return StreamBuilder<List<SportRun>>(
      stream: repo.watchRunsAll(),
      builder: (context, snap) {
        final every = snap.data ?? const <SportRun>[];
        final runs = [for (final r in every) if (r.state == 'erledigt') r]; // nur diese zählen und dienen als Vorbelegung
        final kinds = {for (final r in runs) if ((r.kind ?? '').trim().isNotEmpty) r.kind!.trim()}.toList()..sort();
        final list = sortiereLaeufe(every.where(f.run), sort);
        final zaehlend = list.where((r) => r.state == 'erledigt').toList();
        final geplant = list.where((r) => r.state == 'geplant').length;
        final km = zaehlend.fold<double>(0, (a, r) => a + (r.km ?? 0));
        final secs = zaehlend.fold<int>(0, (a, r) => a + (r.seconds ?? 0));
        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: PlanFabs(
            label: 'Lauf',
            onAdd: () => editRun(context, null, runs),
            onPlan: () => editRun(context, null, runs, plan: true),
          ),
          body: every.isEmpty
              ? const EmptyNote('Noch keine Läufe. Mit „Lauf“ den ersten eintragen oder unter Einstellungen → Datenübernahme aus Excel einlesen.')
              : Column(children: [
                  SportFilterBar(
                    filter: f,
                    dates: every.map((r) => r.date),
                    onChanged: _set,
                    onReset: () {
                      kmFrom.clear();
                      kmTo.clear();
                      _set(const SportFilter());
                    },
                    sortierung: SportSortKnopf<LaufSortierung>(
                        key: const ValueKey('lauf-sortierung'), wert: sort, alle: LaufSortierung.values, onSelected: _sortieren),
                    count: '${zaehlend.length} Läufe · ${fmtNum(km, digits: 1)} km${secs > 0 ? ' · ${durText(secs)}' : ''}${geplant > 0 ? ' · $geplant geplant' : ''}',
                    extra: [
                      _ZustandFilter(f.state, (v) => _set(f.copyWith(state: () => v))),
                      FilterDrop<String>(label: 'Einheit', value: f.kind, items: kinds, show: (v) => v, width: 190,
                          onChanged: (v) => _set(f.copyWith(kind: () => v))),
                      SchriftBreite(
                        width: 95,
                        child: TextField(
                          controller: kmFrom,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'km von', isDense: true),
                          onChanged: (v) => _set(f.copyWith(kmFrom: () => _num(v))),
                        ),
                      ),
                      SchriftBreite(
                        width: 95,
                        child: TextField(
                          controller: kmTo,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'km bis', isDense: true),
                          onChanged: (v) => _set(f.copyWith(kmTo: () => _num(v))),
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: list.isEmpty
                        ? const EmptyNote('Keine Läufe zu diesem Filter.')
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(8, 0, 8, 88),
                            itemCount: list.length,
                            itemBuilder: (context, i) {
                              final r = list[i];
                              final pace = (r.km ?? 0) > 0 && (r.seconds ?? 0) > 0 ? paceText(r.seconds! / r.km!) : null;
                              return Card(
                                color: r.state == 'erledigt' ? null : Colors.black.withValues(alpha: 0.04),
                                child: ListTile(
                                  onTap: () => editRun(context, r, runs),
                                  title: Row(children: [
                                    ZustandMarke(r.state),
                                    Expanded(child: Text('${dateFmt.format(DateTime.parse(r.date))} · ${r.kind ?? 'Lauf'}')),
                                  ]),
                                  subtitle: Text([
                                    if (r.km != null) '${fmtNum(r.km, digits: 2)} km',
                                    if (r.seconds != null) durText(r.seconds!),
                                    ?pace,
                                    if (r.pulseAvg != null) 'Ø ${r.pulseAvg} HF',
                                    if (r.pulseMax != null && (sort == LaufSortierung.hfMaxHoch || sort == LaufSortierung.hfMaxNiedrig))
                                      'max. ${r.pulseMax} HF',
                                    if (r.effort != null && (sort == LaufSortierung.anstrengungHoch || sort == LaufSortierung.anstrengungNiedrig))
                                      'Anstrengung ${r.effort}',
                                    if ((r.shoes ?? '').isNotEmpty) r.shoes!,
                                  ].join(' · ')),
                                ),
                              );
                            },
                          ),
                  ),
                ]),
        );
      },
    );
  }
}

/// Auswahl „Zustand“ (alle, erledigt, geplant, ausgefallen) in den Filterleisten.
class _ZustandFilter extends StatelessWidget {
  const _ZustandFilter(this.value, this.onChanged);
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) => FilterDrop<String>(
      label: 'Zustand', value: value, items: zustandNamen.keys.toList(), show: (v) => zustandNamen[v]!, width: 150, onChanged: onChanged);
}

/// Filterleiste der Sportlisten: Jahr, Monat, dazu je Bereich weitere Felder ([extra]).
class SportFilterBar extends StatelessWidget {
  const SportFilterBar({
    super.key,
    required this.filter,
    required this.dates,
    required this.onChanged,
    required this.onReset,
    required this.count,
    this.extra = const [],
    this.sortierung,
  });
  final SportFilter filter;
  final Iterable<String> dates;
  final ValueChanged<SportFilter> onChanged;
  final VoidCallback onReset;
  final String count;
  final List<Widget> extra;

  /// Auswahl der Reihenfolge (ab 2.56.0), steht vor der Anzahl.
  final Widget? sortierung;

  @override
  Widget build(BuildContext context) {
    final years = {for (final d in dates) if (d.length >= 4) int.tryParse(d.substring(0, 4))}.whereType<int>().toList()
      ..sort((a, b) => b.compareTo(a));
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          FilterDrop<int>(label: 'Jahr', value: filter.year, items: years, show: (v) => '$v', width: 105,
              onChanged: (v) => onChanged(filter.copyWith(year: () => v))),
          FilterDrop<int>(label: 'Monat', value: filter.month, items: List.generate(12, (i) => i + 1),
              show: (v) => monthNames[v - 1], width: 145, onChanged: (v) => onChanged(filter.copyWith(month: () => v))),
          ...extra,
          if (!filter.isEmpty)
            TextButton.icon(onPressed: onReset, icon: const Icon(Icons.filter_alt_off_outlined), label: const Text('Filter zurücksetzen')),
        ]),
        const SizedBox(height: 6),
        Wrap(spacing: 12, runSpacing: 2, crossAxisAlignment: WrapCrossAlignment.center, children: [
          ?sortierung,
          Text(count, style: const TextStyle(fontWeight: FontWeight.w600)),
        ]),
      ]),
    );
  }
}

/// Knopf „Sortieren“ der Sportlisten (ab 2.56.0), wie in der Pferdeliste.
class SportSortKnopf<T extends SportSortierungWahl> extends StatelessWidget {
  const SportSortKnopf({super.key, required this.wert, required this.alle, required this.onSelected});
  final T wert;
  final List<T> alle;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => PopupMenuButton<T>(
        tooltip: 'Sortieren',
        initialValue: wert,
        onSelected: onSelected,
        itemBuilder: (_) => [
          for (final s in alle) CheckedPopupMenuItem(value: s, checked: s == wert, child: Text(s.label)),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.sort, size: 20),
            const SizedBox(width: 6),
            Flexible(child: Text(wert.label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600))),
            const Icon(Icons.arrow_drop_down),
          ]),
        ),
      );
}

/// Zusatzangaben zum gewählten Sortierwert, damit die Reihenfolge nachvollziehbar ist.
List<String> _andereInfo(SportOtherData r, AndereSortierung s) {
  final p = paceVon(r.km, r.seconds);
  return [
    if (p != null && (s == AndereSortierung.tempoSchnell || s == AndereSortierung.tempoLangsam))
      '${fmtNum(3600 / p, digits: 1)} km/h',
    if (r.pulseAvg != null && (s == AndereSortierung.hfNiedrig || s == AndereSortierung.hfHoch)) 'Ø ${r.pulseAvg} HF',
    if (r.pulseMax != null && s == AndereSortierung.hfMaxHoch) 'max. ${r.pulseMax} HF',
    if (r.effort != null && s == AndereSortierung.anstrengungHoch) 'Anstrengung ${r.effort}',
  ];
}

String _kraftInfo(StrengthDay d, KraftSortierung s, bool mitUebung) {
  final k = KraftTagWerte(d);
  final teil = switch (s) {
    KraftSortierung.gewichtHoch || KraftSortierung.gewichtNiedrig =>
      k.maxKg == null ? null : 'schwerster Satz ${fmtNum(k.maxKg, digits: 2)} kg',
    KraftSortierung.wdhHoch || KraftSortierung.wdhNiedrig => k.maxWdh == null ? null : 'meiste Wdh. ${k.maxWdh}',
    KraftSortierung.volumenHoch || KraftSortierung.volumenNiedrig =>
      mitUebung ? 'Volumen der Übung ${fmtNum(k.volumen, digits: 0)} kg' : null,
    KraftSortierung.dauerLang || KraftSortierung.dauerKurz => k.sekunden == null ? null : 'Dauer ${durText(k.sekunden!)}',
    KraftSortierung.hfNiedrig || KraftSortierung.hfHoch => k.hf == null ? null : 'Ø ${k.hf} HF',
    KraftSortierung.anstrengungHoch => k.anstrengung == null ? null : 'Anstrengung ${k.anstrengung}',
    _ => null,
  };
  return teil == null ? '' : ' · $teil';
}

// ============================================================================ Anderer Sport

/// [copy]: wie bei [editRun]; Sportart, Strecke und Kosten werden übernommen.
Future<void> editOther(BuildContext context, SportOtherData? r, List<SportOtherData> all, {String? date, bool plan = false, bool copy = false}) async {
  final repo = Services.of(context).repo;
  String? dt = copy ? isoDate(DateTime.now()) : (r?.date ?? date ?? isoDate(DateTime.now()));
  var st = r?.state ?? (plan ? 'geplant' : 'erledigt');
  final sport = TextEditingController(text: r?.sport ?? '');
  final km = TextEditingController(text: _txt(r?.km));
  final dur = TextEditingController(text: copy || r?.seconds == null ? '' : durText(r!.seconds!));
  final hr = TextEditingController(text: copy ? '' : r?.pulseAvg?.toString() ?? '');
  final hrMax = TextEditingController(text: copy ? '' : r?.pulseMax?.toString() ?? '');
  final effort = TextEditingController(text: copy ? '' : r?.effort?.toString() ?? '');
  final weather = TextEditingController(text: copy ? '' : r?.weather ?? '');
  final cost = TextEditingController(text: _txt(r?.cost));
  final note = TextEditingController(text: copy ? '' : r?.note ?? '');
  await showForm(
    context,
    copy ? 'Sport kopieren' : r == null ? (plan ? 'Sport planen' : 'Sport eintragen') : (r.state == 'geplant' ? 'Geplanten Sport bearbeiten' : 'Sport bearbeiten'),
    (setS) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ZustandWahl(value: st, onChanged: (v) => setS(() => st = v)),
      const SizedBox(height: 10),
      DateField(label: 'Datum', value: dt, onChanged: (d) => setS(() => dt = d ?? dt)),
      const SizedBox(height: 10),
      SuggestField(
          controller: sport,
          label: 'Sportart',
          options: {...topValues(all.map((e) => e.sport)), 'Radfahren', 'Schwimmen', 'Wandern'}.toList()),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: TextBox(km, 'Strecke (km)', number: true)),
        const SizedBox(width: 10),
        Expanded(child: TextBox(dur, 'Dauer (h:mm:ss)')),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: TextBox(hr, 'Ø HF', number: true)),
        const SizedBox(width: 10),
        Expanded(child: TextBox(hrMax, 'HF max.', number: true)),
      ]),
      const SizedBox(height: 10),
      TextBox(effort, 'Anstrengung 1–10 (ohne Puls für die Belastung)', number: true),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: TextBox(cost, 'Kosten (€)', number: true)),
        const SizedBox(width: 10),
        Expanded(child: TextBox(weather, 'Wetter')),
      ]),
      const SizedBox(height: 10),
      TextBox(note, 'Bemerkung', lines: 2),
    ]),
    save: () async {
      final s = parseDur(dur.text);
      if (dt == null || sport.text.trim().isEmpty) return 'Bitte Datum und Sportart angeben.';
      if (dur.text.trim().isNotEmpty && s == null) return 'Dauer bitte als h:mm:ss, z. B. 1:15:00.';
      final eff = _int(effort.text);
      if (effort.text.trim().isNotEmpty && (eff == null || eff < 1 || eff > 10)) return 'Anstrengung bitte als Zahl von 1 bis 10.';
      await repo.saveOtherSport(
        id: copy ? null : r?.id,
        data: SportOtherCompanion(
          date: Value(dt!), state: Value(st), sport: Value(sport.text.trim()), km: Value(_num(km.text)), seconds: Value(s),
          pulseAvg: Value(_int(hr.text)), pulseMax: Value(_int(hrMax.text)), effort: Value(_int(effort.text)), cost: Value(_num(cost.text)),
          weather: Value(nullIfEmpty(weather.text)), note: Value(nullIfEmpty(note.text)),
        ),
      );
      return null;
    },
    delete: r == null || copy ? null : () => repo.softDelete(repo.db.sportOther, r.id),
    rueckgaengig: copy ? 'Kopie gespeichert.' : null,
    onCopy: r == null || copy ? null : () => editOther(context, r, all, copy: true),
  );
  for (final c in [sport, km, dur, hr, hrMax, effort, weather, cost, note]) {
    c.dispose();
  }
}

class OtherSportTab extends StatefulWidget {
  const OtherSportTab({super.key});
  @override
  State<OtherSportTab> createState() => _OtherSportTabState();
}

class _OtherSportTabState extends State<OtherSportTab> {
  static SportFilter _kept = const SportFilter();
  static AndereSortierung? _sortKept;
  SportFilter f = _kept;
  AndereSortierung sort = _sortKept ?? AndereSortierung.datumNeu;
  bool _sortGeladen = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sortGeladen) return;
    _sortGeladen = true;
    Services.of(context).repo.setting(andereSortierungKey).then((v) {
      if (mounted && v != null) setState(() => sort = _sortKept = AndereSortierung.vonKey(v));
    });
  }

  Future<void> _sortieren(AndereSortierung s) async {
    setState(() => sort = _sortKept = s);
    await Services.of(context).repo.setSetting(andereSortierungKey, s.key);
  }

  void _set(SportFilter v) => setState(() => f = _kept = v);

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return StreamBuilder<List<SportOtherData>>(
      stream: repo.watchOtherSportAll(),
      builder: (context, snap) {
        final every = snap.data ?? const <SportOtherData>[];
        final rows = [for (final r in every) if (r.state == 'erledigt') r];
        final list = sortiereAndere(every.where(f.other), sort);
        final zaehlend = list.where((r) => r.state == 'erledigt').toList();
        final geplant = list.where((r) => r.state == 'geplant').length;
        final km = zaehlend.fold<double>(0, (a, r) => a + (r.km ?? 0));
        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: PlanFabs(
            label: 'Sport',
            onAdd: () => editOther(context, null, rows),
            onPlan: () => editOther(context, null, rows, plan: true),
          ),
          body: every.isEmpty
              ? const EmptyNote('Noch kein anderer Sport eingetragen (Radfahren, Schwimmen …).')
              : Column(children: [
                  SportFilterBar(
                    filter: f,
                    dates: every.map((r) => r.date),
                    onChanged: _set,
                    onReset: () => _set(const SportFilter()),
                    sortierung: SportSortKnopf<AndereSortierung>(
                        key: const ValueKey('andere-sortierung'), wert: sort, alle: AndereSortierung.values, onSelected: _sortieren),
                    count: '${zaehlend.length} Einheiten${km > 0 ? ' · ${fmtNum(km, digits: 1)} km' : ''}${geplant > 0 ? ' · $geplant geplant' : ''}',
                    extra: [_ZustandFilter(f.state, (v) => _set(f.copyWith(state: () => v)))],
                  ),
                  Expanded(
                    child: list.isEmpty
                        ? const EmptyNote('Keine Einheiten zu diesem Filter.')
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(8, 0, 8, 88),
                            itemCount: list.length,
                            itemBuilder: (context, i) {
                              final r = list[i];
                              return Card(
                                color: r.state == 'erledigt' ? null : Colors.black.withValues(alpha: 0.04),
                                child: ListTile(
                                  onTap: () => editOther(context, r, rows),
                                  title: Row(children: [
                                    ZustandMarke(r.state),
                                    Expanded(child: Text('${dateFmt.format(DateTime.parse(r.date))} · ${r.sport}')),
                                  ]),
                                  subtitle: Text([
                                    if (r.km != null) '${fmtNum(r.km, digits: 2)} km',
                                    if (r.seconds != null) durText(r.seconds!),
                                    ..._andereInfo(r, sort),
                                    if (r.cost != null) fmtEuro(r.cost!),
                                  ].join(' · ')),
                                ),
                              );
                            },
                          ),
                  ),
                ]),
        );
      },
    );
  }
}

// ============================================================================ Krafttraining

Future<void> editSet(BuildContext context, SportSet? s, List<SportSet> all, String date,
    {List<SportSet> day = const [], SportSet? copyOf, String zustand = 'erledigt'}) async {
  final repo = Services.of(context).repo;
  final last = s ?? copyOf ?? (day.isEmpty ? null : day.last);
  final ex = TextEditingController(text: s?.exercise ?? last?.exercise ?? '');
  final device = TextEditingController(text: s == null ? (last?.device ?? '') : (s.device ?? ''));
  final goal = TextEditingController(text: s == null ? (last?.goal ?? '') : (s.goal ?? ''));
  final variant = TextEditingController(text: s == null ? (last?.variant ?? '') : (s.variant ?? ''));
  final side = TextEditingController(text: s == null ? (last?.side ?? '') : (s.side ?? ''));
  final setNo = TextEditingController(text: (s?.setNo ?? (copyOf != null ? (copyOf.setNo ?? 1) : (last?.setNo ?? 0) + 1)).toString());
  final nextOrd = day.fold<int>(0, (m, x) => (x.ord ?? 0) > m ? (x.ord ?? 0) : m) + 1;
  final ord = TextEditingController(text: (s?.ord ?? (copyOf != null ? nextOrd : (last?.ord ?? 1))).toString());
  final kg = TextEditingController(text: _txt(s?.kg ?? last?.kg));
  final reps = TextEditingController(text: (s?.reps ?? last?.reps)?.toString() ?? '');
  final art = TextEditingController(text: s?.art ?? copyOf?.art ?? '');
  final note = TextEditingController(text: s?.note ?? '');
  void fromHistory(String name) {
    final h = all.where((x) => x.exercise == name).firstOrNull;
    if (h == null) return;
    device.text = h.device ?? '';
    goal.text = h.goal ?? '';
    variant.text = h.variant ?? '';
    kg.text = _txt(h.kg);
    reps.text = h.reps?.toString() ?? '';
    setNo.text = '1';
    final inDay = day.where((x) => x.exercise == name).toList();
    if (inDay.isNotEmpty) {
      setNo.text = ((inDay.last.setNo ?? inDay.length) + 1).toString();
      ord.text = (inDay.last.ord ?? 1).toString();
    } else {
      ord.text = ((day.isEmpty ? 0 : (day.map((x) => x.ord ?? 0).reduce((a, b) => a > b ? a : b))) + 1).toString();
    }
  }

  final messenger = ScaffoldMessenger.of(context);
  await showForm(
    context,
    s == null ? 'Satz eintragen' : 'Satz bearbeiten',
    (setS) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SuggestField(controller: ex, label: 'Übung', options: topValues(all.map((e) => e.exercise)), onPicked: s == null ? fromHistory : null),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: TextBox(kg, 'Gewicht (kg)', number: true)),
        const SizedBox(width: 10),
        Expanded(child: TextBox(reps, 'Wiederholungen', number: true)),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: TextBox(setNo, 'Satz Nr.', number: true)),
        const SizedBox(width: 10),
        Expanded(child: TextBox(ord, 'Reihenfolge', number: true)),
      ]),
      const SizedBox(height: 10),
      SuggestField(controller: device, label: 'Gerät', options: topValues(all.map((e) => e.device))),
      const SizedBox(height: 10),
      SuggestField(controller: goal, label: 'Trainingsziel', options: topValues(all.map((e) => e.goal))),
      const SizedBox(height: 10),
      SuggestField(controller: variant, label: 'Ausführungsart', options: topValues(all.map((e) => e.variant))),
      const SizedBox(height: 10),
      SuggestField(controller: side, label: 'Seite', options: const ['Links', 'Rechts']),
      const SizedBox(height: 10),
      SuggestField(controller: art, label: 'Art (Dropsatz …)', options: topValues(all.map((e) => e.art))),
      const SizedBox(height: 10),
      TextBox(note, 'Bemerkung'),
    ]),
    save: () async {
      if (ex.text.trim().isEmpty) return 'Bitte eine Übung angeben.';
      if ((kg.text.trim().isNotEmpty && _num(kg.text) == null) || (reps.text.trim().isNotEmpty && _int(reps.text) == null)) {
        return 'Gewicht und Wiederholungen bitte als Zahl eingeben.';
      }
      final priorBest = bestKgBefore(all, ex.text.trim(), exceptId: s?.id);
      final newKg = _num(kg.text), newReps = _int(reps.text);
      if (priorBest > 0 && newKg != null && (newReps ?? 0) >= 1 && newKg > priorBest) {
        messenger.showSnackBar(SnackBar(
            content: Text('Neuer Bestwert bei ${ex.text.trim()}: ${fmtNum(newKg, digits: 2)} kg (bisher ${fmtNum(priorBest, digits: 2)} kg)')));
      }
      await repo.saveSet(
        id: s?.id,
        data: SportSetsCompanion(
          date: Value(date), state: s == null ? Value(zustand) : const Value.absent(),
          exercise: Value(ex.text.trim()), device: Value(nullIfEmpty(device.text)),
          goal: Value(nullIfEmpty(goal.text)), variant: Value(nullIfEmpty(variant.text)), side: Value(nullIfEmpty(side.text)),
          setNo: Value(_int(setNo.text)), ord: Value(_int(ord.text)), kg: Value(_num(kg.text)), reps: Value(_int(reps.text)),
          art: Value(nullIfEmpty(art.text)), note: Value(nullIfEmpty(note.text)),
        ),
      );
      return null;
    },
    delete: s == null ? null : () => repo.softDelete(repo.db.sportSets, s.id),
  );
  for (final c in [ex, device, goal, variant, side, setNo, ord, kg, reps, art, note]) {
    c.dispose();
  }
}

class KraftTab extends StatefulWidget {
  const KraftTab({super.key});
  @override
  State<KraftTab> createState() => _KraftTabState();
}

class _KraftTabState extends State<KraftTab> {
  static SportFilter _kept = const SportFilter();
  static KraftSortierung? _sortKept;
  SportFilter f = _kept;
  KraftSortierung sort = _sortKept ?? KraftSortierung.datumNeu;
  bool _sortGeladen = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sortGeladen) return;
    _sortGeladen = true;
    Services.of(context).repo.setting(kraftSortierungKey).then((v) {
      if (mounted && v != null) setState(() => sort = _sortKept = KraftSortierung.vonKey(v));
    });
  }

  Future<void> _sortieren(KraftSortierung s) async {
    setState(() => sort = _sortKept = s);
    await Services.of(context).repo.setSetting(kraftSortierungKey, s.key);
  }
  late final ex = TextEditingController(text: _kept.exercise ?? '');

  void _set(SportFilter v) => setState(() => f = _kept = v);

  Future<void> _pickDay(BuildContext context, {required bool plan}) async {
    final d = await showDatePicker(
        context: context, initialDate: DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2060));
    if (d != null && context.mounted) openKraftDay(context, isoDate(d), plan: plan);
  }

  @override
  void initState() {
    super.initState();
    ex.addListener(() {
      if (ex.text != (f.exercise ?? '')) _set(f.copyWith(exercise: () => ex.text.trim().isEmpty ? null : ex.text));
    });
  }

  @override
  void dispose() {
    ex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return StreamBuilder<List<SportSet>>(
      stream: repo.watchSetsAll(),
      builder: (context, snap) {
        final sets = snap.data ?? const <SportSet>[];
        final days = sortiereKrafttage(strengthDays(sets, f), sort);
        final geplantTage = days.where((d) => d.all.any((x) => x.state == 'geplant')).length;
        final withEx = (f.exercise ?? '').trim().isNotEmpty;
        final hits = days.fold<int>(0, (a, d) => a + d.matching.length);
        return Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: PlanFabs(
            label: 'Training',
            onAdd: () => _pickDay(context, plan: false),
            onPlan: () => _pickDay(context, plan: true),
          ),
          body: sets.isEmpty
              ? const EmptyNote('Noch kein Krafttraining. Mit „Training“ einen Tag anlegen oder aus Excel einlesen.')
              : Column(children: [
                  SportFilterBar(
                    filter: f,
                    dates: sets.map((s) => s.date),
                    onChanged: _set,
                    onReset: () {
                      ex.clear();
                      _set(const SportFilter());
                    },
                    count: (withEx
                            ? 'Trainingstage mit „${f.exercise!.trim()}“: ${days.length - geplantTage} · Sätze dieser Übung: $hits'
                            : 'Trainingstage: ${days.length - geplantTage}') +
                        (geplantTage > 0 ? ' · $geplantTage geplant' : ''),
                    sortierung: SportSortKnopf<KraftSortierung>(
                        key: const ValueKey('kraft-sortierung'), wert: sort, alle: KraftSortierung.values, onSelected: _sortieren),
                    extra: [
                      _ZustandFilter(f.state, (v) => _set(f.copyWith(state: () => v))),
                      SizedBox(width: 220, child: SuggestField(controller: ex, label: 'Übung', options: topValues(sets.map((e) => e.exercise)))),
                    ],
                  ),
                  Expanded(
                    child: days.isEmpty
                        ? const EmptyNote('Keine Trainingstage zu diesem Filter.')
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(8, 0, 8, 88),
                            itemCount: days.length,
                            itemBuilder: (context, i) {
                              final d = days[i];
                              final list = d.all;
                              final vol = list.fold<double>(0, (a, s) => a + (s.kg ?? 0) * (s.reps ?? 0));
                              final names = <String>{for (final s in list) s.exercise}.take(3).join(', ');
                              final detail = withEx
                                  ? [
                                      for (final s in d.matching)
                                        '${d.matching.map((x) => x.exercise).toSet().length > 1 ? '${s.exercise} ' : ''}'
                                            'Satz ${s.setNo ?? '–'}: ${fmtNum(s.kg, digits: 2)} kg × ${s.reps ?? '–'}'
                                    ].join('\n')
                                  : names;
                              final tagZustand = list.any((x) => x.state == 'geplant')
                                  ? 'geplant'
                                  : (list.every((x) => x.state == 'ausgefallen') ? 'ausgefallen' : 'erledigt');
                              return Card(
                                color: tagZustand == 'erledigt' ? null : Colors.black.withValues(alpha: 0.04),
                                child: ListTile(
                                  onTap: () => openKraftDay(context, d.date),
                                  title: Row(children: [ZustandMarke(tagZustand), Expanded(child: Text(dateFmt.format(DateTime.parse(d.date))))]),
                                  subtitle: Text('${list.length} Sätze · ${tagZustand == 'erledigt' ? 'Volumen' : 'Soll-Volumen'} ${fmtNum(vol, digits: 0)} kg'
                                      '${_kraftInfo(d, sort, withEx)}\n$detail'),
                                  isThreeLine: true,
                                ),
                              );
                            },
                          ),
                  ),
                ]),
        );
      },
    );
  }
}

void openKraftDay(BuildContext context, String date, {bool plan = false}) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (c) => KraftDayPage(date: date, plan: plan)));
}

class KraftDayPage extends StatelessWidget {
  const KraftDayPage({super.key, required this.date, this.plan = false});
  final String date;

  /// Ein neuer, noch leerer Tag wird als Plan angelegt.
  final bool plan;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return StreamBuilder<List<SportSet>>(
      stream: repo.watchSetsAll(),
      builder: (context, snap) {
        final every = snap.data ?? const <SportSet>[];
        final all = [for (final s in every) if (s.state == 'erledigt') s]; // Vorbelegung und Bestwerte nur aus erledigten Sätzen
        final day = every.where((s) => s.date == date).toList()
          ..sort((a, b) => ((a.ord ?? 0) * 1000 + (a.setNo ?? 0)).compareTo((b.ord ?? 0) * 1000 + (b.setNo ?? 0)));
        final dayState = day.any((s) => s.state == 'geplant')
            ? 'geplant'
            : (day.isEmpty ? (plan ? 'geplant' : 'erledigt') : (day.every((s) => s.state == 'ausgefallen') ? 'ausgefallen' : 'erledigt'));
        final vol = day.fold<double>(0, (a, s) => a + (s.kg ?? 0) * (s.reps ?? 0));
        return Scaffold(
          appBar: AppBar(title: Text('${dayState == 'geplant' ? 'Geplantes Krafttraining' : 'Krafttraining'} ${dateFmt.format(DateTime.parse(date))}'), actions: [
            if (day.isNotEmpty)
              IconButton(
                tooltip: 'Als Vorlage speichern',
                icon: const Icon(Icons.bookmark_add_outlined),
                onPressed: () async {
                  final name = await askTemplateName(context, '${day.map((s) => s.exercise).toSet().take(2).join(', ')} …');
                  if (name == null) return;
                  await repo.saveKraftTemplate(name, day);
                  if (context.mounted) toast(context, 'Vorlage „$name“ gespeichert.');
                },
              ),
            IconButton(
              tooltip: 'Aus Vorlage',
              icon: const Icon(Icons.bookmarks_outlined),
              onPressed: () async {
                final t = await pickTemplate(context, vorlageKraft);
                if (t == null) return;
                final n = await repo.applyKraftTemplate(date, t.data, state: dayState == 'ausgefallen' ? 'erledigt' : dayState);
                if (context.mounted) toast(context, '$n Sätze aus „${t.title}“ angelegt, mit den zuletzt benutzten Gewichten.');
              },
            ),
          ]),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => editSet(context, null, all, date, day: day, zustand: dayState == 'ausgefallen' ? 'erledigt' : dayState),
            icon: const Icon(Icons.add),
            label: const Text('Satz'),
            backgroundColor: AppColors.petrol,
            foregroundColor: Colors.white,
          ),
          body: ListView(padding: const EdgeInsets.fromLTRB(8, 8, 8, 88), children: [
            if (dayState != 'erledigt')
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [ZustandMarke(dayState), Expanded(child: Text(dayState == 'geplant' ? 'Dieser Tag ist nur geplant und zählt noch nicht.' : 'Dieser Tag ist ausgefallen und zählt nicht.', style: const TextStyle(fontWeight: FontWeight.w600)))]),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      if (day.isNotEmpty)
                        FilledButton.icon(
                          onPressed: () async {
                            await repo.setSetsState(date, 'erledigt');
                            if (context.mounted) toast(context, 'Als erledigt eingetragen. Gewichte und Wiederholungen bitte prüfen und anpassen.');
                          },
                          icon: const Icon(Icons.check),
                          label: const Text('Als erledigt eintragen'),
                        ),
                      if (day.isNotEmpty && dayState == 'geplant')
                        OutlinedButton(onPressed: () => repo.setSetsState(date, 'ausgefallen'), child: const Text('Ausgefallen')),
                      if (dayState == 'ausgefallen')
                        OutlinedButton(onPressed: () => repo.setSetsState(date, 'geplant'), child: const Text('Wieder planen')),
                    ]),
                  ]),
                ),
              ),
            if (day.isNotEmpty)
              Card(
                child: ListTile(
                  dense: true,
                  leading: const Icon(Icons.timer_outlined),
                  title: Text(_tagesInfoText(day)),
                  subtitle: const Text('Dauer, Anstrengung und Puls fließen in die Trainingsbelastung ein.'),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => editKraftDayInfo(context, date, day),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text('${day.length} Sätze · ${dayState == 'erledigt' ? 'Volumen' : 'Soll-Volumen'} ${fmtNum(vol, digits: 0)} kg', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            for (final s in day)
              Card(
                child: ListTile(
                  dense: true,
                  onTap: () => editSet(context, s, all, date, day: day),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(
                      tooltip: 'Verlauf der Übung',
                      icon: const Icon(Icons.show_chart),
                      onPressed: () => openExercise(context, s.exercise),
                    ),
                    IconButton(
                      tooltip: 'Satz kopieren',
                      icon: const Icon(Icons.copy_outlined),
                      onPressed: () => editSet(context, null, all, date, day: day, copyOf: s),
                    ),
                  ]),
                  title: Text('${s.ord ?? ''}. ${s.exercise}${(s.device ?? '').isEmpty ? '' : ' (${s.device!.trim()})'}'),
                  subtitle: Text([
                    'Satz ${s.setNo ?? '–'}: ${fmtNum(s.kg, digits: 2)} kg × ${s.reps ?? '–'}',
                    if ((s.side ?? '').isNotEmpty) s.side!,
                    if ((s.art ?? '').isNotEmpty) s.art!,
                    if ((s.note ?? '').isNotEmpty) s.note!,
                  ].join(' · ')),
                ),
              ),
            if (day.isEmpty) const EmptyNote('Noch keine Sätze an diesem Tag.'),
            if (day.isNotEmpty)
              TextButton.icon(
                onPressed: () async {
                  if (await confirm(context, 'Alle ${day.length} Sätze dieses Tages löschen?', ok: 'Löschen')) {
                    if (context.mounted) await mitRueckgaengig(context, 'Sätze gelöscht.', () => repo.deleteSetsOfDay(date));
                    if (context.mounted) Navigator.pop(context);
                  }
                },
                icon: const Icon(Icons.delete_outline),
                label: const Text('Ganzen Tag löschen'),
              ),
          ]),
        );
      },
    );
  }
}


int? _ersterWert(List<SportSet> day, int? Function(SportSet) f) {
  for (final s in day) {
    final v = f(s);
    if (v != null) return v;
  }
  return null;
}

String _tagesInfoText(List<SportSet> day) {
  final sec = _ersterWert(day, (s) => s.seconds);
  final hr = _ersterWert(day, (s) => s.pulseAvg);
  final eff = _ersterWert(day, (s) => s.effort);
  if (sec == null && hr == null && eff == null) return 'Dauer des Trainings eintragen';
  return [
    'Dauer ${sec == null ? '–' : durText(sec)}',
    if (eff != null) 'Anstrengung $eff',
    if (hr != null) 'Ø HF $hr',
  ].join(' · ');
}

/// Dauer, Anstrengung (1–10) und optional Durchschnittspuls für den ganzen Krafttag.
Future<void> editKraftDayInfo(BuildContext context, String date, List<SportSet> day) async {
  final repo = Services.of(context).repo;
  final sec = _ersterWert(day, (s) => s.seconds);
  final dur = TextEditingController(text: sec == null ? '' : durText(sec));
  final eff = TextEditingController(text: _ersterWert(day, (s) => s.effort)?.toString() ?? '');
  final hr = TextEditingController(text: _ersterWert(day, (s) => s.pulseAvg)?.toString() ?? '');
  await showForm(
    context,
    'Dauer des Trainings',
    (setS) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextBox(dur, 'Dauer (h:mm:ss, z. B. 1:05:00)'),
      const SizedBox(height: 10),
      TextBox(eff, 'Anstrengung 1–10', number: true),
      const SizedBox(height: 10),
      TextBox(hr, 'Ø HF (optional)', number: true),
    ]),
    save: () async {
      final s = parseDur(dur.text);
      if (dur.text.trim().isNotEmpty && (s == null || s <= 0)) return 'Dauer bitte als h:mm:ss, z. B. 1:05:00.';
      final e = _int(eff.text);
      if (eff.text.trim().isNotEmpty && (e == null || e < 1 || e > 10)) return 'Anstrengung bitte als Zahl von 1 bis 10.';
      final h = _int(hr.text);
      if (hr.text.trim().isNotEmpty && (h == null || h < 30 || h > 230)) return 'Puls bitte als Zahl, z. B. 120.';
      await repo.setDayInfo(date, seconds: s, pulse: h, effort: e);
      return null;
    },
  );
  for (final c in [dur, eff, hr]) {
    c.dispose();
  }
}
