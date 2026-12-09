import 'package:material_ui/material_ui.dart';

import '../data/kalender_repo.dart';
import '../data/sport_repo.dart';
import '../data/work_repo.dart';
import '../ui/services.dart';
import 'arbeit/calendar_tab.dart';
import 'arbeit/work_scope.dart';
import 'finanzen/bookings_page.dart';
import 'kalender/termin_edit.dart';
import 'reiten/horses_page.dart';
import 'reiten/rides_page.dart';
import 'sport/sport_lists.dart';
import 'tasks_page.dart';

/// Öffnet den Eintrag [rowId] der Tabelle [table] zum Bearbeiten.
/// Liefert false, wenn es den Eintrag nicht (mehr) gibt oder er sich nicht einzeln öffnen lässt.
Future<bool> openEntry(BuildContext context, String table, String rowId) async {
  final repo = Services.of(context).repo;
  final db = repo.db;
  switch (table) {
    case 'rides':
      final r = await (db.select(db.rides)..where((t) => t.id.equals(rowId))).getSingleOrNull();
      if (r == null || !context.mounted) return false;
      await openRide(context, ride: r);
    case 'bookings':
      final b = await (db.select(db.bookings)..where((t) => t.id.equals(rowId))).getSingleOrNull();
      if (b == null || !context.mounted) return false;
      await openBooking(context, booking: b);
    case 'tasks':
      final t = await (db.select(db.tasks)..where((x) => x.id.equals(rowId))).getSingleOrNull();
      if (t == null || !context.mounted) return false;
      await editTask(context, task: t);
    case 'horse_weights':
      final w = await (db.select(db.horseWeights)..where((x) => x.id.equals(rowId))).getSingleOrNull();
      if (w == null || !context.mounted) return false;
      final h = await (db.select(db.horses)..where((x) => x.id.equals(w.horseId))).getSingleOrNull();
      if (h == null || !context.mounted) return false;
      await openHorse(context, h);
    case 'work_days':
      final w = await (db.select(db.workDays)..where((x) => x.id.equals(rowId))).getSingleOrNull();
      final day = w == null ? null : DateTime.tryParse(w.date);
      if (day == null || !context.mounted) return false;
      final entries = await repo.watchWorkEntries().first;
      final days = await repo.watchWorkDays().first;
      final n = DateTime.now();
      final data = WorkData(buildWorkConfig(entries), dayEntriesOf(days), DateTime(n.year, n.month, n.day), entries);
      if (!context.mounted) return false;
      await editWorkDay(context, data, day);
    case 'sport_runs':
      final r = await (db.select(db.sportRuns)..where((x) => x.id.equals(rowId))).getSingleOrNull();
      if (r == null || !context.mounted) return false;
      final all = await repo.watchRuns().first;
      if (!context.mounted) return false;
      await editRun(context, r, all);
    case 'sport_other':
      final r = await (db.select(db.sportOther)..where((x) => x.id.equals(rowId))).getSingleOrNull();
      if (r == null || !context.mounted) return false;
      final all = await repo.watchOtherSport().first;
      if (!context.mounted) return false;
      await editOther(context, r, all);
    case 'sport_sets':
      final r = await (db.select(db.sportSets)..where((x) => x.id.equals(rowId))).getSingleOrNull();
      if (r == null || !context.mounted) return false;
      openKraftDay(context, r.date);
    case 'horse_open':
      final h = await (db.select(db.horses)..where((x) => x.id.equals(rowId))).getSingleOrNull();
      if (h == null || !context.mounted) return false;
      await openHorse(context, h);
    case 'appointments':
      final t = await repo.termin(rowId);
      if (t == null || !context.mounted) return false;
      await editTermin(context, termin: t);
    default:
      return false;
  }
  return true;
}
