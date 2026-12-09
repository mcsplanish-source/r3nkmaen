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
import 'kalender/kategorien_page.dart';
import 'kalender/termin_edit.dart';
import 'sport/sport_lists.dart';
import 'sport/sport_overview.dart';

const _weekCol = 26.0;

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

/// Gesamtkalender: Dienst als Hintergrund, Punkte für Termine (Farbe der Kategorie), Reiten,
/// Sport, Aufgaben und Fristen.
class GesamtkalenderPage extends StatefulWidget {
  const GesamtkalenderPage({super.key, required this.goTo});
  final void Function(int index) goTo;
  @override
  State<GesamtkalenderPage> createState() => _GesamtkalenderPageState();
}

class _GesamtkalenderPageState extends State<GesamtkalenderPage> {
  late int year, month;

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    year = n.year;
    month = n.month;
  }

  void _shift(int delta) => setState(() {
        final t = year * 12 + month - 1 + delta;
        year = t ~/ 12;
        month = t % 12 + 1;
      });

  static Color dienstColor(String name) => AppColors.dienst(name) ?? AppColors.card;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    final from = isoOf(DateTime(year, month, 1)), to = isoOf(DateTime(year, month + 1, 0));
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
                    builder: (context, cs) => _body(
                        context,
                        work,
                        sport,
                        ts.data ?? const [],
                        vs.data ?? const [],
                        {for (final h in hs.data ?? const <Horse>[]) h.id: h.name},
                        hd.data ?? const [],
                        termineByDay(tm.data ?? const [], Day(year, month, 1), Day(year, month, Day.daysInMonth(year, month))),
                        {for (final c in cs.data ?? const <CalCategory>[]) c.id: c}),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, WorkData work, SportData sport, List<Task> tasks, List<Vehicle> vehicles,
      Map<String, String> horses, List<HorseDay> horseDays, Map<String, List<Termin>> termine, Map<String, CalCategory> cats) {
    final y = work.year(year);
    final first = DateTime(year, month, 1);
    final days = DateTime(year, month + 1, 0).day;
    final lead = first.weekday - 1;
    final rows = ((lead + days) / 7).ceil();
    final years = [for (var i = 2020; i <= 2035; i++) i];

    final rideDays = <String, List<Ride>>{};
    for (final r in sport.rides) {
      if (!r.date.startsWith('$year-${month.toString().padLeft(2, '0')}')) continue;
      rideDays.putIfAbsent(r.date, () => []).add(r);
    }
    final hdDays = <String, List<HorseDay>>{};
    for (final h in horseDays) {
      if (h.deleted) continue;
      hdDays.putIfAbsent(h.date, () => []).add(h);
    }
    final p = '$year-${month.toString().padLeft(2, '0')}';
    final runDays = <String, List<SportRun>>{};
    for (final r in sport.runs) {
      if (r.date.startsWith(p)) runDays.putIfAbsent(r.date, () => []).add(r);
    }
    final setDays = <String, List<SportSet>>{};
    for (final s in sport.sets) {
      if (s.date.startsWith(p)) setDays.putIfAbsent(s.date, () => []).add(s);
    }
    final otherDays = <String, List<SportOtherData>>{};
    for (final o in sport.others) {
      if (o.date.startsWith(p)) otherDays.putIfAbsent(o.date, () => []).add(o);
    }
    final taskDays = <String, List<Task>>{};
    for (final t in tasks) {
      if (t.status != 'erledigt' && (t.dueOn ?? '').startsWith(p)) taskDays.putIfAbsent(t.dueOn!, () => []).add(t);
    }
    final dateDays = <String, List<String>>{};
    for (final v in vehicles) {
      if ((v.tuvDue ?? '').startsWith(p)) dateDays.putIfAbsent(v.tuvDue!, () => []).add('TÜV/HU fällig: ${v.name}');
    }

    // Die Zellen füllen den Bildschirm besser aus, damit mehrere Termintitel Platz haben.
    final screenH = MediaQuery.of(context).size.height;
    final cellHeight = ((screenH - 340) / rows).clamp(84.0, 150.0);

    Widget cell(int i) {
      final dn = i - lead + 1;
      if (dn < 1 || dn > days) return const Expanded(child: SizedBox());
      final dt = DateTime(year, month, dn);
      final iso = isoOf(dt);
      final d = y.days[daysBetween(DateTime(year, 1, 1), dt)];
      final isToday = dt == work.today;
      final code = work.config.dienst(d.dienst)?.code ?? '';
      final dayTermine = termine[iso] ?? const <Termin>[];
      final dots = <Color>[
        if ((rideDays[iso] ?? const []).isNotEmpty || (hdDays[iso] ?? const []).isNotEmpty) const Color(0xFF8B5A2B),
        if ((runDays[iso] ?? const []).isNotEmpty || (setDays[iso] ?? const []).isNotEmpty || (otherDays[iso] ?? const []).isNotEmpty)
          const Color(0xFF1F5FBF),
        if (d.dienst == 'Dienstsport') const Color(0xFF6B8E23),
        if ((taskDays[iso] ?? const []).isNotEmpty) const Color(0xFFD9822B),
        if ((dateDays[iso] ?? const []).isNotEmpty) const Color(0xFF8E3FA8),
      ];
      return Expanded(
        child: InkWell(
          onTap: () => _openDay(context, work, sport, d, rideDays[iso] ?? const [], hdDays[iso] ?? const [], runDays[iso] ?? const [],
              setDays[iso] ?? const [], otherDays[iso] ?? const [], taskDays[iso] ?? const [], dateDays[iso] ?? const [], horses,
              termine[iso] ?? const [], cats),
          child: Container(
            height: cellHeight,
            margin: const EdgeInsets.all(1.5),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: dienstColor(d.dienst),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: isToday ? AppColors.petrol : AppColors.border, width: isToday ? 2.5 : 1),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('$dn',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: d.holiday != null || dt.weekday == 7 ? AppColors.redText : AppColors.text)),
                const Spacer(),
                Text(code, style: TextStyle(fontSize: 11, color: AppColors.textDim)),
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

    return ListView(padding: const EdgeInsets.all(12), children: [
      Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
        IconButton(tooltip: 'Vorheriger Monat', icon: const Icon(Icons.chevron_left), onPressed: () => _shift(-1)),
        SizedBox(
          width: 130,
          child: DropdownButtonFormField<int>(
            key: ValueKey('gm$month'),
            isExpanded: true,
            initialValue: month,
            decoration: const InputDecoration(isDense: true),
            items: [for (var i = 1; i <= 12; i++) DropdownMenuItem(value: i, child: Text(monthNames[i - 1]))],
            onChanged: (v) => setState(() => month = v ?? month),
          ),
        ),
        SizedBox(
          width: 92,
          child: DropdownButtonFormField<int>(
            key: ValueKey('gy$year'),
            isExpanded: true,
            initialValue: years.contains(year) ? year : null,
            decoration: const InputDecoration(isDense: true),
            items: [for (final i in years) DropdownMenuItem(value: i, child: Text('$i'))],
            onChanged: (v) => setState(() => year = v ?? year),
          ),
        ),
        IconButton(tooltip: 'Nächster Monat', icon: const Icon(Icons.chevron_right), onPressed: () => _shift(1)),
        TextButton(
            onPressed: () => setState(() {
                  year = work.today.year;
                  month = work.today.month;
                }),
            child: const Text('Heute')),
        FilledButton.icon(
            onPressed: () => editTermin(context,
                date: year == work.today.year && month == work.today.month ? work.today : DateTime(year, month, 1)),
            icon: const Icon(Icons.add),
            label: const Text('Termin')),
        TextButton.icon(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const KategorienPage())),
            icon: const Icon(Icons.palette_outlined),
            label: const Text('Kategorien')),
      ]),
      const SizedBox(height: 6),
      Row(children: [
        SizedBox(width: _weekCol, child: Center(child: Text('KW', style: TextStyle(fontSize: 11, color: AppColors.textDim)))),
        for (final w in weekdayShort)
          Expanded(child: Center(child: Text(w, style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textDim)))),
      ]),
      for (var r = 0; r < rows; r++)
        Row(children: [
          SizedBox(
              width: _weekCol,
              child: Center(
                  child: Text('${isoWeek(Day(year, month, (r * 7 - lead + 1).clamp(1, days))).week}',
                      style: TextStyle(fontSize: 11, color: AppColors.textDim)))),
          for (var c = 0; c < 7; c++) cell(r * 7 + c),
        ]),
      const SizedBox(height: 10),
      Wrap(spacing: 14, runSpacing: 6, children: [
        for (final (c, t) in const [
          (Color(0xFF8B5A2B), 'Reiten / Pferd'),
          (Color(0xFF1F5FBF), 'Sport'),
          (Color(0xFF6B8E23), 'Dienstsport'),
          (Color(0xFFD9822B), 'Aufgabe fällig'),
          (Color(0xFF8E3FA8), 'Frist (TÜV)'),
        ])
          Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
            const SizedBox(width: 4),
            Text(t, style: const TextStyle(fontSize: 12)),
          ]),
      ]),
      if (cats.isNotEmpty) ...[
        const SizedBox(height: 6),
        Wrap(spacing: 14, runSpacing: 6, children: [
          Text('Termine:', style: TextStyle(fontSize: 12, color: AppColors.textDim)),
          for (final c in cats.values)
            Row(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: Color(c.color), shape: BoxShape.circle)),
              const SizedBox(width: 4),
              Text(c.name, style: const TextStyle(fontSize: 12)),
            ]),
        ]),
      ],
      const SizedBox(height: 4),
      Text('Hintergrund: Frühdienst gelb, Spätdienst orange, Nachtdienst blau, Urlaub grün. Antippen öffnet den Tag.',
          style: TextStyle(fontSize: 12, color: AppColors.textDim)),
      const SizedBox(height: 40),
    ]);
  }

  void _openDay(BuildContext context, WorkData work, SportData sport, DayCalc d, List<Ride> rides, List<HorseDay> hdays,
      List<SportRun> runs, List<SportSet> sets, List<SportOtherData> others, List<Task> tasks, List<String> dates,
      Map<String, String> horses, List<Termin> termine, Map<String, CalCategory> cats) {
    final iso = isoOf(d.date);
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
