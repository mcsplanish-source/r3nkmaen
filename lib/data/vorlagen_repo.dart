import 'dart:convert';

import 'package:drift/drift.dart';

import 'db.dart';
import 'reiten_repo.dart';
import 'repo.dart';
import 'sport_repo.dart';

const vorlageKraft = 'vorlage_kraft';
const vorlageReit = 'vorlage_reit';

/// Vorlagen für Krafttage und Reiteinheiten. Sie liegen als Einträge in der Datenbank
/// und werden beim Geräteabgleich mit übertragen.
extension VorlagenRepo on Repo {
  Stream<List<Entry>> watchTemplates(String type) => watchEntries(type);

  Future<void> deleteTemplate(String id) => softDelete(db.entries, id);

  /// Krafttag als Vorlage: Übungen, Reihenfolge, Sätze und Wiederholungen, ohne Gewichte.
  Future<void> saveKraftTemplate(String name, List<SportSet> day) {
    final sorted = [...day]
      ..sort((a, b) => ((a.ord ?? 0) * 1000 + (a.setNo ?? 0)).compareTo((b.ord ?? 0) * 1000 + (b.setNo ?? 0)));
    return saveEntry(type: vorlageKraft, title: name, data: jsonEncode({
      'sets': [
        for (final s in sorted)
          {
            'ord': s.ord, 'exercise': s.exercise, 'device': s.device, 'variant': s.variant, 'side': s.side,
            'setNo': s.setNo, 'reps': s.reps, 'art': s.art, 'goal': s.goal,
          }
      ]
    }));
  }

  /// Das zuletzt benutzte Gewicht einer Übung (an diesem Gerät, sonst ohne Geräteangabe).
  Future<double?> lastKgOf(String exercise, String? device) async {
    final rows = await (db.select(db.sportSets)
          ..where((t) => t.deleted.equals(false) & t.state.equals('erledigt') & t.exercise.equals(exercise) & t.kg.isNotNull())
          ..orderBy([(t) => OrderingTerm.desc(t.date), (t) => OrderingTerm.desc(t.ord), (t) => OrderingTerm.desc(t.setNo)]))
        .get();
    if (rows.isEmpty) return null;
    final same = rows.where((r) => (r.device ?? '') == (device ?? '')).firstOrNull;
    return (same ?? rows.first).kg;
  }

  /// Legt aus der Vorlage die Sätze für [date] an, mit den zuletzt benutzten Gewichten.
  /// Gibt die Zahl der angelegten Sätze zurück.
  Future<int> applyKraftTemplate(String date, String data, {String state = 'erledigt'}) async {
    final sets = ((jsonDecode(data) as Map)['sets'] as List?) ?? const [];
    final existing = await (db.select(db.sportSets)..where((t) => t.deleted.equals(false) & t.date.equals(date))).get();
    final offset = existing.fold<int>(0, (m, s) => (s.ord ?? 0) > m ? (s.ord ?? 0) : m);
    final kgCache = <String, double?>{};
    var n = 0;
    for (final raw in sets) {
      final s = raw as Map;
      final ex = s['exercise'] as String;
      final dev = s['device'] as String?;
      final kg = kgCache.containsKey('$ex|$dev') ? kgCache['$ex|$dev'] : (kgCache['$ex|$dev'] = await lastKgOf(ex, dev));
      await saveSet(
          data: SportSetsCompanion(
        date: Value(date),
        state: Value(state),
        ord: Value(((s['ord'] as int?) ?? 1) + offset),
        exercise: Value(ex),
        device: Value(dev),
        variant: Value(s['variant'] as String?),
        side: Value(s['side'] as String?),
        setNo: Value(s['setNo'] as int?),
        reps: Value(s['reps'] as int?),
        art: Value(s['art'] as String?),
        goal: Value(s['goal'] as String?),
        kg: Value(kg),
      ));
      n++;
    }
    return n;
  }
}
