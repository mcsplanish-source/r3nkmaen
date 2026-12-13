import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../logic/kalender/termin.dart';
import '../sport/sport_overview.dart';
import 'ebenen.dart';

/// Ein Eintrag für die Tagesleiste der Wochen- und Tagesansicht.
class TagesChip {
  const TagesChip(this.text, this.color);
  final String text;
  final Color color;
}

/// Alles, was an einem Tag außer dem Dienst ansteht, nach Tag (ISO-Datum) geordnet.
/// Wird für Monat, Woche, Tag und Jahr gleich aufgebaut.
class TagesDaten {
  TagesDaten({
    required SportData sport,
    required List<Task> tasks,
    required List<Vehicle> vehicles,
    required List<HorseDay> horseDays,
    required this.horses,
    required this.termine,
    required this.cats,
    this.planSichtbar = false,
  }) {
    for (final x in sport.plan) {
      plan.putIfAbsent(x.date, () => []).add(x.text);
    }
    for (final r in sport.rides) {
      rides.putIfAbsent(r.date, () => []).add(r);
    }
    for (final h in horseDays) {
      if (!h.deleted) hdays.putIfAbsent(h.date, () => []).add(h);
    }
    for (final r in sport.runs) {
      runs.putIfAbsent(r.date, () => []).add(r);
    }
    for (final s in sport.sets) {
      sets.putIfAbsent(s.date, () => []).add(s);
    }
    for (final o in sport.others) {
      others.putIfAbsent(o.date, () => []).add(o);
    }
    for (final t in tasks) {
      if (t.status != 'erledigt' && t.dueOn != null && t.dueOn!.isNotEmpty) {
        tasksDue.putIfAbsent(t.dueOn!, () => []).add(t);
      }
    }
    for (final v in vehicles) {
      final d = v.tuvDue;
      if (d != null && d.isNotEmpty) fristen.putIfAbsent(d, () => []).add('TÜV/HU fällig: ${v.name}');
    }
  }

  /// Geplante Sporteinheiten zeigen (Standard aus, einstellbar unter „Ebenen“).
  final bool planSichtbar;
  final plan = <String, List<String>>{};
  final Map<String, String> horses;
  final Map<String, List<Termin>> termine;
  final Map<String, CalCategory> cats;
  final rides = <String, List<Ride>>{};
  final hdays = <String, List<HorseDay>>{};
  final runs = <String, List<SportRun>>{};
  final sets = <String, List<SportSet>>{};
  final others = <String, List<SportOtherData>>{};
  final tasksDue = <String, List<Task>>{};
  final fristen = <String, List<String>>{};

  List<Termin> termineAm(String iso) => termine[iso] ?? const [];
  List<Ride> ridesAm(String iso) => rides[iso] ?? const [];
  List<HorseDay> hdaysAm(String iso) => hdays[iso] ?? const [];
  List<SportRun> runsAm(String iso) => runs[iso] ?? const [];
  List<SportSet> setsAm(String iso) => sets[iso] ?? const [];
  List<SportOtherData> othersAm(String iso) => others[iso] ?? const [];
  List<Task> tasksAm(String iso) => tasksDue[iso] ?? const [];
  List<String> fristenAm(String iso) => fristen[iso] ?? const [];

  bool hasReiten(String iso) => ridesAm(iso).isNotEmpty || hdaysAm(iso).isNotEmpty;
  bool hasSport(String iso, {bool dienstsport = false}) =>
      dienstsport || runsAm(iso).isNotEmpty || setsAm(iso).isNotEmpty || othersAm(iso).isNotEmpty;

  /// Punkte im Monatsraster (Termine stehen dort als Balken).
  List<Color> dots(String iso, Ebenen e, {bool dienstsport = false}) => [
        if (e.on(Ebene.reiten) && hasReiten(iso)) Ebene.reiten.color,
        if (e.on(Ebene.sport) && hasSport(iso, dienstsport: dienstsport)) Ebene.sport.color,
        if (planSichtbar && plan.containsKey(iso)) Ebene.sport.color.withValues(alpha: 0.35),
        if (e.on(Ebene.aufgaben) && tasksAm(iso).isNotEmpty) Ebene.aufgaben.color,
        if (e.on(Ebene.fristen) && fristenAm(iso).isNotEmpty) Ebene.fristen.color,
      ];

  /// Zeilen für die Tagesleiste (Woche/Tag): alles außer Dienst und Terminen mit Uhrzeit.
  List<TagesChip> chips(String iso, Ebenen e, {bool dienstsport = false}) => [
        if (e.on(Ebene.reiten))
          for (final r in ridesAm(iso))
            TagesChip('Reiten: ${horses[r.horseId] ?? 'Pferd'}${r.minutes == null ? '' : ' (${r.minutes} min)'}', Ebene.reiten.color),
        if (e.on(Ebene.reiten))
          for (final h in hdaysAm(iso)) TagesChip('Pferd: ${horses[h.horseId] ?? 'Pferd'}', Ebene.reiten.color),
        if (e.on(Ebene.sport) && dienstsport) TagesChip('Dienstsport', Ebene.sport.color),
        if (e.on(Ebene.sport))
          for (final r in runsAm(iso)) TagesChip('${r.kind ?? 'Lauf'}${r.km == null ? '' : ' ${r.km} km'}', Ebene.sport.color),
        if (e.on(Ebene.sport) && setsAm(iso).isNotEmpty) TagesChip('Krafttraining', Ebene.sport.color),
        if (e.on(Ebene.sport))
          for (final o in othersAm(iso)) TagesChip(o.sport, Ebene.sport.color),
        if (planSichtbar)
          for (final t in plan[iso] ?? const <String>[]) TagesChip('Geplant: $t', Ebene.sport.color.withValues(alpha: 0.45)),
        if (e.on(Ebene.aufgaben))
          for (final t in tasksAm(iso)) TagesChip('Aufgabe: ${t.title}', Ebene.aufgaben.color),
        if (e.on(Ebene.fristen))
          for (final f in fristenAm(iso)) TagesChip(f, Ebene.fristen.color),
      ];
}
