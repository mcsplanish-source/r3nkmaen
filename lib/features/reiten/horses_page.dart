import 'dart:typed_data';

import '../../logic/dates.dart';
import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/reiten_repo.dart';
import '../../logic/pferde_sortierung.dart';
import '../../ui/services.dart';
import '../../ui/figuren.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import 'forms.dart';
import 'pferdebild.dart';
import 'rides_page.dart';
import '../../ui/rueckgaengig.dart';

/// Nächster Termin und Ampelstufe eines Gesundheitseintrags.
({DateTime? due, int level, String text}) healthStatus(HorseHealthData h, DateTime now) {
  final last = parseIso(h.lastOn);
  final weeks = h.intervalWeeks;
  if (last == null || weeks == null || weeks <= 0) {
    return (due: null, level: 1, text: last == null ? 'noch nicht eingetragen' : 'kein Intervall');
  }
  final due = addDays(last, weeks * 7);
  final today = DateTime(now.year, now.month, now.day);
  final days = daysBetween(today, due);
  if (days < 0) return (due: due, level: 3, text: 'überfällig seit ${-days} Tagen');
  if (days <= 14) return (due: due, level: 2, text: 'fällig in $days Tagen');
  if (days <= 30) return (due: due, level: 1, text: 'fällig in $days Tagen');
  return (due: due, level: 0, text: 'fällig am ${dateFmt.format(due)}');
}

/// Liste aller Pferde mit Filter nach Status.
class HorsesPage extends StatefulWidget {
  const HorsesPage({super.key});
  @override
  State<HorsesPage> createState() => _HorsesPageState();
}

class _HorsesPageState extends State<HorsesPage> {
  String search = '';
  bool withFormer = false;
  PferdeSortierung sort = PferdeSortierung.name;
  bool _sortGeladen = false;
  Stream<List<Horse>>? _pferde;
  Stream<Map<String, Uint8List>>? _bilder;
  Stream<Map<String, RittInfo>>? _ritte;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_sortGeladen) return;
    _sortGeladen = true;
    Services.of(context).repo.setting(pferdeSortierungKey).then((v) {
      if (mounted && v != null) setState(() => sort = PferdeSortierung.vonKey(v));
    });
  }

  Future<void> _sortieren(PferdeSortierung s) async {
    setState(() => sort = s);
    await Services.of(context).repo.setSetting(pferdeSortierungKey, s.key);
  }

  /// Zusatzangabe passend zur Sortierung, damit die Reihenfolge nachvollziehbar ist.
  String? _sortInfo(Horse h, RittInfo? r) {
    String d(String? iso) => iso == null ? '' : dateFmt.format(parseIso(iso)!);
    switch (sort) {
      case PferdeSortierung.name:
        return null;
      case PferdeSortierung.ersterRittAlt:
      case PferdeSortierung.ersterRittNeu:
        final e = ersterRitt(h.since, r);
        return e == null ? 'erster Ritt unbekannt' : 'erster Ritt ${d(e)}';
      case PferdeSortierung.zuletzt:
        return r?.letzter == null ? 'noch nicht geritten' : 'zuletzt ${d(r!.letzter)}';
      case PferdeSortierung.anzahl:
        final n = r?.anzahl ?? 0;
        return n == 1 ? '1 Ritt' : '$n Ritte';
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    final bilderStream = _bilder ??= repo.watchHorsePhotos();
    final ritteStream = _ritte ??= repo.watchRittInfo();
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openHorse(context, null),
        icon: const Icon(Icons.add),
        label: const Text('Pferd'),
      ),
      body: StreamBuilder<List<Horse>>(
        stream: _pferde ??= repo.watchHorses(),
        builder: (context, snap) => StreamBuilder<Map<String, RittInfo>>(
          stream: ritteStream,
          builder: (context, rsnap) {
          final all = snap.data ?? const <Horse>[];
          final ritte = rsnap.data ?? const <String, RittInfo>{};
          final list = sortierePferde<Horse>(
            all.where((h) {
              if (!withFormer && h.status == 'ehemalig') return false;
              if (search.isEmpty) return true;
              return h.name.toLowerCase().contains(search.toLowerCase());
            }),
            nach: sort,
            id: (h) => h.id,
            name: (h) => h.name,
            since: (h) => h.since,
            favorit: (h) => h.favorite,
            info: ritte,
          );
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                            labelText: 'Suchen', prefixIcon: Icon(Icons.search)),
                        onChanged: (v) => setState(() => search = v),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('mit ehemaligen'),
                      selected: withFormer,
                      onSelected: (v) => setState(() => withFormer = v),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
                child: Row(
                  children: [
                    Flexible(child: PopupMenuButton<PferdeSortierung>(
                      key: const ValueKey('pferde-sortierung'),
                      tooltip: 'Sortieren',
                      initialValue: sort,
                      onSelected: _sortieren,
                      itemBuilder: (_) => [
                        for (final s in PferdeSortierung.values)
                          CheckedPopupMenuItem(value: s, checked: s == sort, child: Text(s.label)),
                      ],
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.sort, size: 20),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(sort.label,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w600)),
                          ),
                          const Icon(Icons.arrow_drop_down),
                        ]),
                      ),
                    )),
                    const SizedBox(width: 8),
                    Text(list.length == 1 ? '1 Pferd' : '${list.length} Pferde'),
                  ],
                ),
              ),
              Expanded(
                child: list.isEmpty
                    ? const EmptyNote('Noch keine Pferde. Mit „+ Pferd“ anlegen oder die Excel-Datei '
                        'unter Einstellungen → Datenübernahme einlesen.', figur: Figur.pferd)
                    : StreamBuilder<Map<String, Uint8List>>(
                        stream: bilderStream,
                        builder: (context, bsnap) {
                      final bilder = bsnap.data ?? const <String, Uint8List>{};
                      final breite = '${list.length}'.length * 10.0 + 8;
                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 90),
                        itemCount: list.length,
                        itemBuilder: (c, i) {
                          final h = list[i];
                          final info = _sortInfo(h, ritte[h.id]);
                          return Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.only(left: 8, right: 4),
                              leading: Row(mainAxisSize: MainAxisSize.min, children: [
                                SizedBox(
                                  width: breite,
                                  child: Text('${i + 1}',
                                      key: ValueKey('pferdenummer-${h.id}'),
                                      textAlign: TextAlign.right,
                                      style: TextStyle(color: AppColors.textDim, fontWeight: FontWeight.w600)),
                                ),
                                const SizedBox(width: 8),
                                PferdAvatar(key: ValueKey('pferdebild-${h.id}'), bild: bilder[h.id], radius: 24),
                              ]),
                              title: Text(h.name),
                              subtitle: Text([
                                if ((h.status ?? '').isNotEmpty) h.status!,
                                if ((h.place ?? '').isNotEmpty) h.place!,
                                if ((h.level ?? '').isNotEmpty) h.level!,
                                ?info,
                              ].join(' · ')),
                              trailing: FavoritKnopf(horse: h),
                              onTap: () => openHorse(context, h),
                            ),
                          );
                        },
                      );
                        },
                      ),
              ),
            ],
          );
          },
        ),
      ),
    );
  }
}

/// Stern zum An- und Abheften eines Pferdes; Favoriten stehen oben in der Liste.
class FavoritKnopf extends StatelessWidget {
  const FavoritKnopf({super.key, required this.horse, this.color});
  final Horse horse;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final fav = horse.favorite;
    return IconButton(
      key: ValueKey('favorit-${horse.id}'),
      tooltip: fav ? 'Nicht mehr oben anheften' : 'Als Favorit oben anheften',
      icon: Icon(fav ? Icons.star : Icons.star_border,
          color: fav ? const Color(0xFFF2B01E) : color),
      onPressed: () => Services.of(context).repo.setHorseFavorite(horse.id, !fav),
    );
  }
}

Future<void> openHorse(BuildContext context, Horse? h) => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => HorsePage(horseId: h?.id)),
    );

/// Steckbrief eines Pferdes: Stammdaten, Gesundheit, Gewicht, Einheiten, Auswertung.
class HorsePage extends StatefulWidget {
  const HorsePage({super.key, this.horseId});
  final String? horseId;
  @override
  State<HorsePage> createState() => _HorsePageState();
}

class _HorsePageState extends State<HorsePage> {
  String? id;
  @override
  void initState() {
    super.initState();
    id = widget.horseId;
  }

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return StreamBuilder<List<Horse>>(
      stream: repo.watchHorses(),
      builder: (context, snap) {
        // Erst wenn die Pferde geladen sind, sonst bliebe die Maske leer.
        if (id != null && !snap.hasData) {
          return Scaffold(appBar: AppBar(title: const Text('Pferd')), body: const Center(child: CircularProgressIndicator()));
        }
        final horse = id == null
            ? null
            : (snap.data ?? const <Horse>[]).where((h) => h.id == id).firstOrNull;
        return DefaultTabController(
          length: 4,
          child: Scaffold(
            appBar: AppBar(
              title: Text(horse?.name ?? 'Neues Pferd'),
              actions: [if (horse != null) FavoritKnopf(horse: horse, color: Colors.white)],
              bottom: const TabBar(
                labelColor: Colors.white,
                unselectedLabelColor: Color(0xB3FFFFFF),
                indicatorColor: Colors.white,
                tabs: [
                  Tab(text: 'Stammdaten'),
                  Tab(text: 'Gesundheit'),
                  Tab(text: 'Gewicht'),
                  Tab(text: 'Einheiten'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _HorseForm(key: ValueKey(horse?.id), horse: horse, onSaved: (nid) => setState(() => id = nid)),
                horse == null ? const EmptyNote('Bitte zuerst die Stammdaten speichern.', figur: Figur.pferd) : HealthTab(horse: horse),
                horse == null ? const EmptyNote('Bitte zuerst die Stammdaten speichern.', figur: Figur.pferd) : WeightTab(horse: horse),
                horse == null ? const EmptyNote('Bitte zuerst die Stammdaten speichern.', figur: Figur.pferd) : HorseRidesTab(horse: horse),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HorseForm extends StatefulWidget {
  const _HorseForm({super.key, required this.horse, required this.onSaved});
  final Horse? horse;
  final ValueChanged<String> onSaved;
  @override
  State<_HorseForm> createState() => _HorseFormState();
}

class _HorseFormState extends State<_HorseForm> {
  late final Map<String, TextEditingController> c;
  String? status, sex, level, since;
  Uint8List? _neuBild; // neues Pferd: Bild wird mit „Speichern“ übernommen
  Stream<Map<String, Uint8List>>? _bilder;
  static const textFields = {
    'name': 'Name (für Zuordnung und Übersichten)',
    'breedingName': 'Vollständiger Zuchtname',
    'place': 'Ort / Stall',
    'breed': 'Rasse / Farbe',
    'birthYear': 'Geburtsjahr',
    'owner': 'Besitzer',
    'father': 'Vater',
    'mother': 'Mutter',
    'chip': 'Chipnummer',
    'passport': 'Equidenpass',
    'stable': 'Stallbesitzer / Kontakt',
    'vet': 'Tierarzt',
    'farrier': 'Hufschmied',
    'insurance': 'Versicherung',
    'emergency': 'Notfallkontakt',
    'quirks': 'Eigenarten & Hinweise',
    'goals': 'Ziele',
  };
  static const longFields = {'quirks', 'goals'};

  @override
  void initState() {
    super.initState();
    final h = widget.horse;
    final v = <String, String?>{
      'name': h?.name, 'breedingName': h?.breedingName, 'place': h?.place, 'breed': h?.breed,
      'birthYear': h?.birthYear?.toString(), 'owner': h?.owner, 'father': h?.father,
      'mother': h?.mother, 'chip': h?.chip, 'passport': h?.passport, 'stable': h?.stable,
      'vet': h?.vet, 'farrier': h?.farrier, 'insurance': h?.insurance,
      'emergency': h?.emergency, 'quirks': h?.quirks, 'goals': h?.goals,
    };
    c = {for (final k in textFields.keys) k: TextEditingController(text: v[k] ?? '')};
    status = h?.status ?? 'fest betreut';
    sex = h?.sex;
    level = h?.level;
    since = h?.since;
  }

  @override
  void dispose() {
    for (final x in c.values) {
      x.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (c['name']!.text.trim().isEmpty) {
      toast(context, 'Bitte einen Namen eingeben.');
      return;
    }
    final repo = Services.of(context).repo;
    String? t(String k) => nullIfEmpty(c[k]!.text);
    final data = HorsesCompanion(
      name: Value(c['name']!.text.trim()),
      breedingName: Value(t('breedingName')),
      status: Value(status),
      since: Value(since),
      place: Value(t('place')),
      breed: Value(t('breed')),
      sex: Value(sex),
      birthYear: Value(int.tryParse(c['birthYear']!.text.trim())),
      owner: Value(t('owner')),
      level: Value(level),
      quirks: Value(t('quirks')),
      father: Value(t('father')),
      mother: Value(t('mother')),
      chip: Value(t('chip')),
      passport: Value(t('passport')),
      stable: Value(t('stable')),
      vet: Value(t('vet')),
      farrier: Value(t('farrier')),
      insurance: Value(t('insurance')),
      emergency: Value(t('emergency')),
      goals: Value(t('goals')),
    );
    final id = await repo.saveHorse(id: widget.horse?.id, data: data);
    final neu = _neuBild;
    if (widget.horse == null && neu != null) await repo.setHorsePhoto(id, neu);
    if (!mounted) return;
    widget.onSaved(id);
    toast(context, 'Gespeichert.');
  }

  Future<void> _delete() async {
    final h = widget.horse;
    if (h == null) return;
    final repo = Services.of(context).repo;
    if (!await confirm(context, '„${h.name}“ wirklich löschen? Die Einheiten bleiben erhalten.',
        ok: 'Löschen')) {
      return;
    }
    if (mounted) await mitRueckgaengig(context, 'Pferd gelöscht.', () => repo.softDelete(repo.db.horses, h.id));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    Widget f(String k) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextBox(c[k]!, textFields[k]!,
              lines: longFields.contains(k) ? 3 : 1, number: k == 'birthYear'),
        );
    return ListView(
      key: const ValueKey('pferd-stammdaten'),
      padding: const EdgeInsets.all(14),
      children: [
        _bildFeld(),
        f('name'),
        f('breedingName'),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ChoiceField(
              label: 'Status', listKey: 'pferdeStatus', value: status,
              allowEmpty: false, onChanged: (v) => setState(() => status = v)),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: DateField(
              label: 'Erstmals geritten', value: since, onChanged: (v) => setState(() => since = v)),
        ),
        f('place'),
        f('breed'),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ChoiceField(
              label: 'Geschlecht', listKey: 'geschlecht', value: sex,
              onChanged: (v) => setState(() => sex = v)),
        ),
        f('birthYear'),
        f('owner'),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ChoiceField(
              label: 'Ausbildungsstand', listKey: 'ausbildungsstand', value: level,
              onChanged: (v) => setState(() => level = v)),
        ),
        for (final k in ['father', 'mother', 'chip', 'passport', 'stable', 'vet', 'farrier',
          'insurance', 'emergency', 'quirks', 'goals'])
          f(k),
        Row(
          children: [
            FilledButton.icon(
                onPressed: _save, icon: const Icon(Icons.check), label: const Text('Speichern')),
            const SizedBox(width: 12),
            if (widget.horse != null)
              TextButton(
                  onPressed: _delete,
                  child: Text('Pferd löschen', style: TextStyle(color: AppColors.redText))),
          ],
        ),
      ],
    );
  }

  /// Bild des Pferdes. Bei einem gespeicherten Pferd gilt ein neues Bild sofort,
  /// bei einem neuen Pferd erst mit „Speichern“.
  Widget _bildFeld() {
    final h = widget.horse;
    if (h == null) {
      return PferdebildFeld(
        bild: _neuBild,
        onNeu: (b) => setState(() => _neuBild = b),
        onEntfernen: () => setState(() => _neuBild = null),
      );
    }
    final repo = Services.of(context).repo;
    return StreamBuilder<Map<String, Uint8List>>(
      stream: _bilder ??= repo.watchHorsePhotos(),
      builder: (_, snap) => PferdebildFeld(
        bild: snap.data?[h.id],
        onNeu: (b) async {
          await repo.setHorsePhoto(h.id, b);
          if (mounted) toast(context, 'Bild gespeichert.');
        },
        onEntfernen: () async {
          if (!await confirm(context, 'Bild von „${h.name}“ entfernen?', ok: 'Entfernen')) return;
          await repo.removeHorsePhoto(h.id);
        },
      ),
    );
  }
}

// ------------------------------------------------------------------ Gesundheit

class HealthTab extends StatelessWidget {
  const HealthTab({super.key, required this.horse});
  final Horse horse;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
          heroTag: 'health',
          onPressed: () => _edit(context, null),
          icon: const Icon(Icons.add),
          label: const Text('Termin')),
      body: StreamBuilder<List<HorseHealthData>>(
        stream: repo.watchHealth(horse.id),
        builder: (context, snap) {
          final rows = snap.data ?? const <HorseHealthData>[];
          if (rows.isEmpty) return const EmptyNote('Noch keine Gesundheitstermine.', figur: Figur.pferd);
          final now = DateTime.now();
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
            children: [
              for (final h in rows)
                Card(
                  child: ListTile(
                    title: Text(h.kind),
                    subtitle: Text([
                      if (h.lastOn != null) 'zuletzt ${dateFmt.format(parseIso(h.lastOn)!)}',
                      if (h.intervalWeeks != null) 'alle ${h.intervalWeeks} Wochen',
                      if ((h.note ?? '').isNotEmpty) h.note!,
                    ].join(' · ')),
                    trailing: Builder(builder: (_) {
                      final s = healthStatus(h, now);
                      return AmpelChip(s.text, level: s.level);
                    }),
                    onTap: () => _edit(context, h),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _edit(BuildContext context, HorseHealthData? h) async {
    final repo = Services.of(context).repo;
    String? kind = h?.kind;
    String? last = h?.lastOn;
    final weeks = TextEditingController(text: h?.intervalWeeks?.toString() ?? '');
    final note = TextEditingController(text: h?.note ?? '');
    await showDialog<void>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setS) => AlertDialog(
          title: Text(h == null ? 'Neuer Termin' : 'Termin bearbeiten'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              ChoiceField(
                  label: 'Art', listKey: 'termin', value: kind,
                  allowEmpty: false, onChanged: (v) => setS(() => kind = v)),
              const SizedBox(height: 12),
              DateField(label: 'Zuletzt', value: last, onChanged: (v) => setS(() => last = v)),
              const SizedBox(height: 12),
              TextBox(weeks, 'Intervall in Wochen', number: true),
              const SizedBox(height: 12),
              TextBox(note, 'Bemerkung'),
            ]),
          ),
          actions: [
            if (h != null)
              TextButton(
                  onPressed: () async {
                    if (!await confirmDelete(c, 'Diesen Eintrag')) return;
                    if (c.mounted) await mitRueckgaengig(c, 'Eintrag gelöscht.', () => repo.softDelete(repo.db.horseHealth, h.id));
                    if (c.mounted) Navigator.pop(c);
                  },
                  child: Text('Löschen', style: TextStyle(color: AppColors.redText))),
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
            FilledButton(
                onPressed: () async {
                  if (kind == null) return;
                  await repo.saveHealth(
                      id: h?.id, horseId: horse.id, kind: kind!, lastOn: last,
                      intervalWeeks: int.tryParse(weeks.text.trim()), note: nullIfEmpty(note.text));
                  if (c.mounted) Navigator.pop(c);
                },
                child: const Text('Speichern')),
          ],
        ),
      ),
    );
    weeks.dispose();
    note.dispose();
  }
}

// ------------------------------------------------------------------ Gewicht

class WeightTab extends StatelessWidget {
  const WeightTab({super.key, required this.horse});
  final Horse horse;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
          heroTag: 'weight',
          onPressed: () => _edit(context, null),
          icon: const Icon(Icons.add),
          label: const Text('Gewicht')),
      body: StreamBuilder<List<HorseWeight>>(
        stream: repo.watchWeights(horse.id),
        builder: (context, snap) {
          final rows = snap.data ?? const <HorseWeight>[];
          if (rows.isEmpty) return const EmptyNote('Noch keine Gewichte.', figur: Figur.pferd);
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
            children: [
              if (rows.length > 1)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                      'Verlauf: ${fmtNum(rows.last.kg)} kg → ${fmtNum(rows.first.kg)} kg '
                      '(${rows.first.kg - rows.last.kg >= 0 ? '+' : ''}${fmtNum(rows.first.kg - rows.last.kg)} kg)',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
              for (final w in rows)
                Card(
                  child: ListTile(
                    title: Text('${fmtNum(w.kg)} kg'),
                    subtitle: Text(dateFmt.format(parseIso(w.on) ?? DateTime.now())),
                    onTap: () => _edit(context, w),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _edit(BuildContext context, HorseWeight? w) async {
    final repo = Services.of(context).repo;
    String? on = w?.on ?? isoDate(DateTime.now());
    final kg = TextEditingController(text: w == null ? '' : fmtNum(w.kg));
    await showDialog<void>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setS) => AlertDialog(
          title: Text(w == null ? 'Neues Gewicht' : 'Gewicht bearbeiten'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            DateField(label: 'Datum', value: on, onChanged: (v) => setS(() => on = v)),
            const SizedBox(height: 12),
            TextBox(kg, 'Gewicht in kg', number: true, autofocus: true),
          ]),
          actions: [
            if (w != null)
              TextButton(
                  onPressed: () async {
                    if (!await confirmDelete(c, 'Diese Gewichtsangabe')) return;
                    if (c.mounted) await mitRueckgaengig(c, 'Gewicht gelöscht.', () => repo.softDelete(repo.db.horseWeights, w.id));
                    if (c.mounted) Navigator.pop(c);
                  },
                  child: Text('Löschen', style: TextStyle(color: AppColors.redText))),
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
            FilledButton(
                onPressed: () async {
                  final v = parseNum(kg.text);
                  if (v == null || on == null) return;
                  await repo.saveWeight(id: w?.id, horseId: horse.id, on: on!, kg: v);
                  if (c.mounted) Navigator.pop(c);
                },
                child: const Text('Speichern')),
          ],
        ),
      ),
    );
    kg.dispose();
  }
}
