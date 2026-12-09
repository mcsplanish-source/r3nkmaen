import 'package:drift/drift.dart';

import 'db.dart';
import 'reiten_repo.dart';
import 'repo.dart';

/// Lese- und Schreibzugriffe für den Bereich Sport.
extension SportRepo on Repo {
  Stream<List<SportRun>> watchRuns() => (db.select(db.sportRuns)
        ..where((t) => t.deleted.equals(false))
        ..orderBy([(t) => OrderingTerm.desc(t.date)]))
      .watch();

  Stream<List<SportSet>> watchSets() => (db.select(db.sportSets)
        ..where((t) => t.deleted.equals(false))
        ..orderBy([(t) => OrderingTerm.desc(t.date), (t) => OrderingTerm.asc(t.ord)]))
      .watch();

  Stream<List<SportOtherData>> watchOtherSport() => (db.select(db.sportOther)
        ..where((t) => t.deleted.equals(false))
        ..orderBy([(t) => OrderingTerm.desc(t.date)]))
      .watch();

  Future<String> saveRun({String? id, required SportRunsCompanion data}) async {
    final s = await stamp();
    if (id == null) {
      final nid = newId();
      await db.into(db.sportRuns).insert(data.copyWith(
          id: Value(nid), updatedAt: Value(s), updatedBy: Value(deviceId), createdAt: Value(s)));
      return nid;
    }
    await (db.update(db.sportRuns)..where((t) => t.id.equals(id)))
        .write(data.copyWith(updatedAt: Value(s), updatedBy: Value(deviceId)));
    return id;
  }

  Future<String> saveSet({String? id, required SportSetsCompanion data}) async {
    final s = await stamp();
    if (id == null) {
      final nid = newId();
      await db.into(db.sportSets).insert(data.copyWith(
          id: Value(nid), updatedAt: Value(s), updatedBy: Value(deviceId), createdAt: Value(s)));
      return nid;
    }
    await (db.update(db.sportSets)..where((t) => t.id.equals(id)))
        .write(data.copyWith(updatedAt: Value(s), updatedBy: Value(deviceId)));
    return id;
  }

  Future<String> saveOtherSport({String? id, required SportOtherCompanion data}) async {
    final s = await stamp();
    if (id == null) {
      final nid = newId();
      await db.into(db.sportOther).insert(data.copyWith(
          id: Value(nid), updatedAt: Value(s), updatedBy: Value(deviceId), createdAt: Value(s)));
      return nid;
    }
    await (db.update(db.sportOther)..where((t) => t.id.equals(id)))
        .write(data.copyWith(updatedAt: Value(s), updatedBy: Value(deviceId)));
    return id;
  }

  /// Ganzes Krafttraining eines Tages löschen (alle Sätze).
  Future<void> deleteSetsOfDay(String date) async {
    final rows = await (db.select(db.sportSets)..where((t) => t.date.equals(date) & t.deleted.equals(false))).get();
    for (final r in rows) {
      await softDelete(db.sportSets, r.id);
    }
  }
}
