import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/haushalt_repo.dart';
import '../data/kalender_repo.dart';
import '../data/reiten_repo.dart';
import '../logic/dates.dart';
import '../logic/holidays.dart';
import '../logic/kalender/day.dart';
import '../logic/kalender/termin.dart';
import '../logic/work.dart';
import '../ui/services.dart';
import '../ui/theme.dart';
import '../ui/horseshoe.dart';
import '../ui/widgets.dart';
import 'arbeit/calendar_tab.dart';
import 'arbeit/work_scope.dart';
import 'finanzen/fin_widgets.dart';
import 'kalender/ebenen.dart';
import 'kalender/druck_page.dart';
import 'kalender/import_page.dart';
import 'kalender/jahr_view.dart';
import 'kalender/kategorien_page.dart';
import 'kalender/tages_daten.dart';
import 'kalender/termin_edit.dart';
import 'kalender/zeitstrahl.dart';
import 'sport/sport_lists.dart';
import 'sport/sport_overview.dart';
import 'tasks_page.dart';


/// Ansichten des Kalenders.
enum KalenderAnsicht {
  monat('Monat'),
  woche('Woche'),
  tag('Tag'),
  jahr('Jahr');

  const KalenderAnsicht(this.label);
  final String label;
}

/// Ein Termin im Monatsraster: farbiger Balken mit dem Titel.
class _TerminBar extends StatelessWidget {
  const _TerminBar({required this.termin, required this.color});
  final Termin termin;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        height: 12,
        margin: const EdgeInsets.only(top: 1),
        padding: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(2)),
        child: Text(termin.title,
            maxLines: 1,
            overflow: TextOverflow.clip,
            style: TextStyle(fontSize: 9, height: 1.25, color: color.computeLuminance() > 0.5 ? Colors.black87 : Colors.white)),
      );
}

/// Kalender: Monat, Woche, Tag und Jahr. Dienst als Hintergrund bzw. Kopfzeile, Termine als Balken
/// oder Blöcke in der Farbe ihrer Kategorie, dazu Reiten, Sport, Aufgaben und Fristen.
/// Welche Ebenen zu sehen sind, stellt man unter „Ebenen“ ein.
class GesamtkalenderPage extends StatefulWidget {
  const GesamtkalenderPage({super.key, required this.goTo});
  final void Function(int index) goTo;
  @override
  State<GesamtkalenderPage> createState() => _GesamtkalenderPageState();
}

class _GesamtkalenderPageState extends State<GesamtkalenderPage> {
  late DateTime focus;
  KalenderAnsicht ansicht = KalenderAnsicht.monat;
  Ebenen ebenen = Ebenen.alle;
  bool loaded = false;
  bool planAn = false;
  static const planKey = 'kalenderSportPlan';

  int get year => focus.year;
  int get month => focus.month;

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    focus = DateTime(n.year, n.month, n.day);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!loaded) {
      loaded = true;
      Services.of(context).repo.localValue(Ebenen.key).then((v) {
        if (mounted) setState(() => ebenen = Ebenen.parse(v));
      }).catchError((_) {});
      Services.of(context).repo.localValue(planKey).then((v) {
        if (mounted) setState(() => planAn = v == '1');
      }).catchError((_) {});
    }
  }

  void _setPlan(bool an) {
    setState(() => planAn = an);
    Services.of(context).repo.setLocalValue(planKey, an ? '1' : '0').catchError((_) {});
  }

  void _setEbenen(Ebenen e) {
    setState(() => ebenen = e);
    Services.of(context).repo.setLocalValue(Ebenen.key, e.encode()).catchError((_) {});
  }

  void _shift(int dir) => setState(() {
        switch (ansicht) {
          case KalenderAnsicht.monat:
            focus = DateTime(focus.year, focus.month + dir, 1);
          case KalenderAnsicht.woche:
            focus = DateTime(focus.year, focus.month, focus.day + 7 * dir);
          case KalenderAnsicht.tag:
            focus = DateTime(focus.year, focus.month, focus.day + dir);
          case KalenderAnsicht.jahr:
            focus = DateTime(focus.year + dir, focus.month, 1);
        }
      });

  void _heute() => setState(() {
        final n = DateTime.now();
        focus = DateTime(n.year, n.month, n.day);
      });

  void _zeige(KalenderAnsicht a, [DateTime? day]) => setState(() {
        ansicht = a;
        if (day != null) focus = DateTime(day.year, day.month, day.day);
      });

  DateTime get _wochenStart => DateTime(focus.year, focus.month, focus.day - (focus.weekday - 1));

  static Color dienstColor(String name) => AppColors.dienst(name) ?? AppColors.card;

  /// Zeitraum, für den Pferdetage geladen werden.
  (DateTime, DateTime) get _range => switch (ansicht) {
        KalenderAnsicht.monat => (DateTime(year, month, 1), DateTime(year, month + 1, 0)),
        KalenderAnsicht.woche => (_wochenStart, DateTime(_wochenStart.year, _wochenStart.month, _wochenStart.day + 6)),
        KalenderAnsicht.tag => (focus, focus),
        KalenderAnsicht.jahr => (DateTime(year, 1, 1), DateTime(year, 12, 31)),
      };

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    final (rf, rt) = _range;
    final from = isoOfDay(rf), to = isoOfDay(rt);
    return WorkScope(
      builder: (context, work) => SportScope(
        builder: (context, sport) => StreamBuilder<List<Task>>(
          stream: repo.watchTasks(),
          builder: (context, ts) => StreamBuilder<List<Vehicle>>(
            stream: repo.watchVehicles(),
            builder: (context, vs) => StreamBuilder<List<Horse>>(
              stream: repo.watchHorses(),
              builder: (context, hs) => StreamBuilder<List<HorseDay>>(
                stream: repo.watchHorseDays(from, to),
                builder: (context, hd) => StreamBuilder<List<Termin>>(
                  stream: repo.watchTermine(),
                  builder: (context, tm) => StreamBuilder<List<CalCategory>>(
                    stream: repo.watchCalCategories(),
                    builder: (context, cs) {
                      final cats = {for (final c in cs.data ?? const <CalCategory>[]) c.id: c};
                      final daten = TagesDaten(
                        sport: sport,
                        tasks: ts.data ?? const [],
                        vehicles: vs.data ?? const [],
                        horseDays: hd.data ?? const [],
                        horses: {for (final h in hs.data ?? const <Horse>[]) h.id: h.name},
                        termine: termineByDay(tm.data ?? const [], Day.fromDateTime(rf), Day.fromDateTime(rt)),
                        cats: cats,
                        planSichtbar: planAn,
                      );
                      return _body(context, work, sport, daten);
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------ Bedienleiste

  String _wochenTitel() {
    final s = Day.fromDateTime(_wochenStart), e = s.addDays(6);
    return 'KW ${isoWeek(s).week} · ${s.day}.${s.month}. – ${e.day}.${e.month}.${e.year}';
  }

  Widget _leiste(BuildContext context, WorkData work, {bool mitAktionen = true}) {
    final years = [for (var i = 2020; i <= 2035; i++) i];
    Widget titel() {
      switch (ansicht) {
        case KalenderAnsicht.monat:
          return Wrap(spacing: 6, children: [
            PassendeBreite(
              minWidth: 130,
              child: DropdownButtonFormField<int>(
                key: ValueKey('gm$month'),
                isExpanded: true,
                initialValue: month,
                decoration: const InputDecoration(isDense: true),
                items: [for (var i = 1; i <= 12; i++) DropdownMenuItem(value: i, child: Text(monthNames[i - 1]))],
                onChanged: (v) => setState(() => focus = DateTime(year, v ?? month, 1)),
              ),
            ),
            PassendeBreite(
              minWidth: 92,
              child: DropdownButtonFormField<int>(
                key: ValueKey('gy$year'),
                isExpanded: true,
                initialValue: years.contains(year) ? year : null,
                decoration: const InputDecoration(isDense: true),
                items: [for (final i in years) DropdownMenuItem(value: i, child: Text('$i'))],
                onChanged: (v) => setState(() => focus = DateTime(v ?? year, month, 1)),
              ),
            ),
          ]);
        case KalenderAnsicht.woche:
          return Text(_wochenTitel(), style: const TextStyle(fontWeight: FontWeight.bold));
        case KalenderAnsicht.tag:
          return Text(longDateFmt.format(focus), style: const TextStyle(fontWeight: FontWeight.bold));
        case KalenderAnsicht.jahr:
          return PassendeBreite(
            minWidth: 92,
            child: DropdownButtonFormField<int>(
              key: ValueKey('gj$year'),
              isExpanded: true,
              initialValue: years.contains(year) ? year : null,
              decoration: const InputDecoration(isDense: true),
              items: [for (final i in years) DropdownMenuItem(value: i, child: Text('$i'))],
              onChanged: (v) => setState(() => focus = DateTime(v ?? year, 1, 1)),
            ),
          );
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 6, runSpacing: 4, children: [
          for (final a in KalenderAnsicht.values)
            ChoiceChip(label: Text(a.label), selected: ansicht == a, onSelected: (_) => _zeige(a)),
        ]),
        const SizedBox(height: 4),
        Wrap(spacing: 4, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
          IconButton(tooltip: 'Zurück', icon: const Icon(Icons.chevron_left), onPressed: () => _shift(-1)),
          titel(),
          IconButton(tooltip: 'Weiter', icon: const Icon(Icons.chevron_right), onPressed: () => _shift(1)),
          if (mitAktionen) ..._aktionenListe(context, work),
        ]),
      ]),
    );
  }

  /// Heute, Neu, Ebenen, Kategorien, Import, Drucken. Am Handy stehen sie in der Monatsansicht unter der Legende,
  /// damit der Monat gleich auf dem Schirm ist.
  List<Widget> _aktionenListe(BuildContext context, WorkData work) {
    final hidden = ebenen.hidden.length;
    return [
      TextButton(onPressed: _heute, child: const Text('Heute')),
      PopupMenuButton<String>(
            tooltip: 'Neu anlegen',
            onSelected: (v) {
              if (v == 'termin') editTermin(context, date: focus);
              if (v == 'dienst') editWorkDay(context, work, focus);
              if (v == 'aufgabe') editTask(context);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'termin', child: ListTile(leading: Icon(Icons.event), title: Text('Termin'))),
              PopupMenuItem(value: 'dienst', child: ListTile(leading: Icon(Icons.edit_calendar), title: Text('Dienst ändern'))),
              PopupMenuItem(value: 'aufgabe', child: ListTile(leading: Icon(Icons.add_task), title: Text('Aufgabe'))),
            ],
            // Nur Optik; das Antippen übernimmt das Menü.
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(color: AppColors.petrol, borderRadius: BorderRadius.circular(20)),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.add, size: 18, color: Colors.white),
                SizedBox(width: 6),
                Text('Neu', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
          TextButton.icon(
              onPressed: () => _ebenenDialog(context),
              icon: const Icon(Icons.layers_outlined),
              label: Text(hidden == 0 ? 'Ebenen' : 'Ebenen ($hidden aus)')),
          TextButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const KategorienPage())),
              icon: const Icon(Icons.palette_outlined),
              label: const Text('Kategorien')),
          TextButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ImportPage())),
              icon: const Icon(Icons.file_download_outlined),
              label: const Text('Import')),
          TextButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DruckPage())),
              icon: const Icon(Icons.print_outlined),
              label: const Text('Drucken')),
    ];
  }

  Widget _aktionen(BuildContext context, WorkData work) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
        child: Wrap(spacing: 4, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: _aktionenListe(context, work)),
      );

  Future<void> _ebenenDialog(BuildContext context) => showDialog<void>(
        context: context,
        builder: (c) => StatefulBuilder(
          builder: (c, setS) => AlertDialog(
            title: const Text('Ebenen'),
            content: SizedBox(
              width: 320,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
              for (final e in Ebene.values)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: ebenen.on(e),
                  title: Row(children: [
                    Container(width: 12, height: 12, decoration: BoxDecoration(color: e.color, shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Flexible(child: Text(e.label, overflow: TextOverflow.ellipsis)),
                  ]),
                  onChanged: (_) {
                    _setEbenen(ebenen.toggled(e));
                    setS(() {});
                  },
                ),
              const Divider(),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Geplante Sporteinheiten'),
                subtitle: const Text('Dezent, mit „Geplant:“ davor. Standard: aus.'),
                value: planAn,
                onChanged: (v) {
                  _setPlan(v);
                  setS(() {});
                },
              ),
              ]),
            ),
            actions: [
              TextButton(
                  onPressed: () {
                    _setEbenen(Ebenen.alle);
                    setS(() {});
                  },
                  child: const Text('Alle zeigen')),
              FilledButton(onPressed: () => Navigator.pop(c), child: const Text('Fertig')),
            ],
          ),
        ),
      );

  // ------------------------------------------------------------------ Ansichten

  ZeitTag _zeitTag(WorkData work, TagesDaten daten, DateTime dt) {
    final iso = isoOfDay(dt);
    final d = work.day(dt);
    final holiday = Holidays.nameOf(dt) ?? d.holiday;
    return ZeitTag(
      day: Day.fromDateTime(dt),
      dienst: ebenen.on(Ebene.dienst) ? d.dienst : null,
      dienstCode: work.config.dienst(d.dienst)?.code ?? '',
      dienstColor: AppColors.dienst(d.dienst),
      holiday: holiday,
      red: dt.weekday == 7 || holiday != null,
      termine: ebenen.on(Ebene.termine) ? daten.termineAm(iso) : const [],
      chips: daten.chips(iso, ebenen, dienstsport: d.dienst == 'Dienstsport'),
    );
  }

  Widget _body(BuildContext context, WorkData work, SportData sport, TagesDaten daten) {
    final schmal = MediaQuery.of(context).size.width < 800;
    final leiste = _leiste(context, work, mitAktionen: !(schmal && ansicht == KalenderAnsicht.monat));
    final Widget inhalt;
    switch (ansicht) {
      case KalenderAnsicht.monat:
        inhalt = _monat(context, work, sport, daten, leiste);
      case KalenderAnsicht.woche:
        inhalt = Column(children: [
          leiste,
          Expanded(
            child: Zeitstrahl(
              days: [for (var i = 0; i < 7; i++) _zeitTag(work, daten, DateTime(_wochenStart.year, _wochenStart.month, _wochenStart.day + i))],
              cats: daten.cats,
              onDayTap: (d) => _zeige(KalenderAnsicht.tag, DateTime(d.year, d.month, d.day)),
              onTermin: (t) => editTermin(context, termin: t),
              onNew: (at) => editTermin(context, at: at),
            ),
          ),
        ]);
      case KalenderAnsicht.tag:
        inhalt = Column(children: [
          leiste,
          Expanded(
            child: Zeitstrahl(
              days: [_zeitTag(work, daten, focus)],
              cats: daten.cats,
              onDayTap: (d) => _openDay(context, work, sport, work.day(focus), daten),
              onTermin: (t) => editTermin(context, termin: t),
              onNew: (at) => editTermin(context, at: at),
            ),
          ),
        ]);
      case KalenderAnsicht.jahr:
        inhalt = Column(children: [
          leiste,
          Expanded(
            child: JahrAnsicht(
              year: year,
              work: work,
              daten: daten,
              ebenen: ebenen,
              onMonthTap: (m) => _zeige(KalenderAnsicht.monat, DateTime(year, m, 1)),
              onDayTap: (dt) => _openDay(context, work, sport, work.day(dt), daten),
            ),
          ),
        ]);
    }
    // Auf dem Handy wischt man zum nächsten oder vorigen Zeitraum.
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v > 400) _shift(-1);
        if (v < -400) _shift(1);
      },
      child: inhalt,
    );
  }

  Widget _monat(BuildContext context, WorkData work, SportData sport, TagesDaten daten, Widget leiste) {
    final first = DateTime(year, month, 1);
    final days = DateTime(year, month + 1, 0).day;
    final lead = first.weekday - 1;
    final rows = ((lead + days) / 7).ceil();
    final y = work.year(year);
    // Die Zellen füllen den Bildschirm besser aus, damit mehrere Termintitel Platz haben.
    final screenH = MediaQuery.of(context).size.height;
    final cellHeight = ((screenH - 400) / rows).clamp(80.0, 112.0);
    final cats = daten.cats;

    // Die Kalenderwoche steht klein in der Montagskachel (spart eine ganze Spalte Breite).
    Widget kwLabel(int dn) => Text('KW ${isoWeek(Day.fromDateTime(DateTime(year, month, dn))).week}',
        style: TextStyle(fontSize: 9, color: AppColors.textDim));

    Widget cell(int i) {
      final dn = i - lead + 1;
      if (dn < 1 || dn > days) {
        return Expanded(
            child: i % 7 == 0
                ? Padding(padding: const EdgeInsets.fromLTRB(4, 4, 0, 0), child: Align(alignment: Alignment.topLeft, child: kwLabel(dn)))
                : const SizedBox());
      }
      final dt = DateTime(year, month, dn);
      final iso = isoOfDay(dt);
      final d = y.days[daysBetween(DateTime(year, 1, 1), dt)];
      final isToday = dt == work.today;
      final code = work.config.dienst(d.dienst)?.code ?? '';
      final dayTermine = ebenen.on(Ebene.termine) ? daten.termineAm(iso) : const <Termin>[];
      final dots = daten.dots(iso, ebenen, dienstsport: d.dienst == 'Dienstsport');
      final dienstAn = ebenen.on(Ebene.dienst);
      return Expanded(
        child: InkWell(
          onTap: () => _openDay(context, work, sport, d, daten),
          child: Container(
            height: cellHeight,
            margin: const EdgeInsets.all(1.5),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: dienstAn ? dienstColor(d.dienst) : AppColors.card,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: isToday ? AppColors.petrol : AppColors.border, width: isToday ? 2.5 : 1),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (dt.weekday == 1) kwLabel(dn),
              Row(children: [
                Text('$dn',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: d.holiday != null || dt.weekday == 7 ? AppColors.redText : AppColors.text)),
                const Spacer(),
                if (dienstAn) Text(code, style: TextStyle(fontSize: 11, color: AppColors.textDim)),
              ]),
              // Termine als farbige Balken mit Titel (wie in Kal3nder); was nicht passt, wird mit „+n“ gezählt.
              Expanded(
                child: LayoutBuilder(builder: (context, box) {
                  final slots = ((box.maxHeight - (dots.isEmpty ? 0 : 11)) / 13).floor().clamp(0, 6);
                  final shown = dayTermine.length > slots ? dayTermine.take((slots - 1).clamp(0, 6)).toList() : dayTermine;
                  final more = dayTermine.length - shown.length;
                  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    const SizedBox(height: 2),
                    for (final t in shown) _TerminBar(termin: t, color: terminColor(t, cats)),
                    if (more > 0) Text('+$more', style: TextStyle(fontSize: 9, color: AppColors.textDim)),
                    const Spacer(),
                    if (dots.isNotEmpty)
                      Wrap(spacing: 3, runSpacing: 3, children: [
                        for (final c in dots) Container(width: 8, height: 8, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
                      ]),
                  ]);
                }),
              ),
            ]),
          ),
        ),
      );
    }

    return ListView(padding: const EdgeInsets.fromLTRB(0, 0, 4, 0), children: [
      leiste,
      const SizedBox(height: 6),
      Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Column(children: [
          Row(children: [
            for (final w in weekdayShort)
              Expanded(child: Center(child: Text(w, style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDim)))),
          ]),
          for (var r = 0; r < rows; r++)
            Row(children: [
              for (var c = 0; c < 7; c++) cell(r * 7 + c),
            ]),
        ]),
      ),
      const SizedBox(height: 10),
      Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Wrap(spacing: 14, runSpacing: 6, children: [
          for (final (c, t) in const [
            (Color(0xFF8B5A2B), 'Reiten / Pferd'),
            (Color(0xFF1F5FBF), 'Sport'),
            (Color(0xFFD9822B), 'Aufgabe fällig'),
            (Color(0xFF8E3FA8), 'Frist (TÜV)'),
          ])
            Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
              const SizedBox(width: 4),
              Text(t, style: const TextStyle(fontSize: 12)),
            ]),
        ]),
      ),
      if (cats.isNotEmpty) ...[
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Wrap(spacing: 14, runSpacing: 6, children: [
            Text('Termine:', style: TextStyle(fontSize: 12, color: AppColors.textDim)),
            for (final c in cats.values)
              Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 10, height: 10, decoration: BoxDecoration(color: Color(c.color), shape: BoxShape.circle)),
                const SizedBox(width: 4),
                Text(c.name, style: const TextStyle(fontSize: 12)),
              ]),
          ]),
        ),
      ],
      const SizedBox(height: 4),
      Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Text('Hintergrund: Frühdienst gelb, Spätdienst orange, Nachtdienst blau, Urlaub grün. Antippen öffnet den Tag.',
            style: TextStyle(fontSize: 12, color: AppColors.textDim)),
      ),
      if (MediaQuery.of(context).size.width < 800) _aktionen(context, work),
      const SizedBox(height: 40),
    ]);
  }

  void _openDay(BuildContext context, WorkData work, SportData sport, DayCalc d, TagesDaten daten) {
    final iso = isoOfDay(d.date);
    final rides = daten.ridesAm(iso), hdays = daten.hdaysAm(iso), runs = daten.runsAm(iso);
    final sets = daten.setsAm(iso), others = daten.othersAm(iso), tasks = daten.tasksAm(iso);
    final dates = daten.fristenAm(iso), horses = daten.horses, termine = daten.termineAm(iso), cats = daten.cats;
    final day = Day.fromDateTime(d.date);
    final holiday = Holidays.nameOf(d.date) ?? d.holiday;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(longDateFmt.format(d.date), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            if (holiday != null) Text(holiday, style: TextStyle(color: AppColors.redText)),
            const SizedBox(height: 10),
            const Text('Termine', style: TextStyle(fontWeight: FontWeight.bold)),
            if (termine.isEmpty) const Text('Keine Termine.'),
            for (final t in termine)
              TerminTile(
                termin: t,
                cats: cats,
                on: day,
                onTap: () {
                  Navigator.pop(sheet);
                  editTermin(context, termin: t);
                },
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                  onPressed: () {
                    Navigator.pop(sheet);
                    editTermin(context, date: d.date);
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Termin')),
            ),
            const Text('Dienst', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('${d.dienst} · Ist ${hhmm(d.ist)} · Soll ${hhmm(d.soll)}'),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                  onPressed: () {
                    Navigator.pop(sheet);
                    editWorkDay(context, work, d.date);
                  },
                  icon: const Icon(Icons.edit_calendar),
                  label: const Text('Dienst ändern')),
            ),
            if (rides.isNotEmpty || hdays.isNotEmpty) ...[
              const Text('Reiten / Pferde', style: TextStyle(fontWeight: FontWeight.bold)),
              for (final r in rides)
                Text('• ${horses[r.horseId] ?? 'Pferd'}: ${r.kind ?? 'Reiteinheit'}${r.minutes == null ? '' : ' (${r.minutes} min)'}'),
              for (final h in hdays) Text('• ${horses[h.horseId] ?? 'Pferd'}: ${h.activity ?? ''}${(h.who ?? '').isEmpty ? '' : ' (${h.who})'}'),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                    onPressed: () {
                      Navigator.pop(sheet);
                      widget.goTo(1);
                    },
                    icon: const HorseshoeIcon(),
                    label: const Text('Zum Reiten')),
              ),
            ],
            const Text('Sport', style: TextStyle(fontWeight: FontWeight.bold)),
            if (runs.isEmpty && sets.isEmpty && others.isEmpty && d.dienst != 'Dienstsport') const Text('Nichts eingetragen.'),
            if (d.dienst == 'Dienstsport') const Text('• Dienstsport (laut Arbeitskalender)'),
            for (final r in runs)
              Text('• ${r.kind ?? 'Lauf'}: ${r.km ?? '–'} km${r.seconds == null ? '' : ', ${_dur(r.seconds!)}'}'),
            if (sets.isNotEmpty)
              Text('• Krafttraining: ${sets.length} Sätze (${{for (final s in sets) s.exercise}.take(3).join(', ')})'),
            for (final o in others) Text('• ${o.sport}${o.km == null ? '' : ', ${o.km} km'}'),
            Wrap(spacing: 8, children: [
              TextButton.icon(
                  onPressed: () {
                    Navigator.pop(sheet);
                    editRun(context, null, sport.runs, date: iso);
                  },
                  icon: const Icon(Icons.directions_run),
                  label: const Text('Lauf')),
              TextButton.icon(
                  onPressed: () {
                    Navigator.pop(sheet);
                    openKraftDay(context, iso);
                  },
                  icon: const Icon(Icons.fitness_center),
                  label: const Text('Kraft')),
              TextButton.icon(
                  onPressed: () {
                    Navigator.pop(sheet);
                    editOther(context, null, sport.others, date: iso);
                  },
                  icon: const Icon(Icons.sports),
                  label: const Text('Anderer Sport')),
            ]),
            if (tasks.isNotEmpty || dates.isNotEmpty) ...[
              const Text('Fristen und Termine', style: TextStyle(fontWeight: FontWeight.bold)),
              for (final t in tasks) Text('• Aufgabe: ${t.title}'),
              for (final t in dates) Text('• $t'),
            ],
          ]),
        ),
      ),
    );
  }

  static String _dur(int s) => '${s ~/ 3600}:${((s % 3600) ~/ 60).toString().padLeft(2, '0')} h';
}
