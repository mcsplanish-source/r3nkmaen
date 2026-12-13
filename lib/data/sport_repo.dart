import 'package:drift/drift.dart';

import 'db.dart';
import 'reiten_repo.dart';
import 'repo.dart';

/// Lese- und Schreibzugriffe für den Bereich Sport.
extension SportRepo on Repo {
  /// Zählende Einheiten (Zustand „erledigt“). Alle Statistiken, Bestzeiten und der Export lesen nur diese.
  static const zaehlt = 'erledigt';

  Stream<List<SportRun>> watchRuns() => (db.select(db.sportRuns)
        ..where((t) => t.deleted.equals(false) & t.state.equals(zaehlt))
        ..orderBy([(t) => OrderingTerm.desc(t.date)]))
      .watch();

  Stream<List<SportSet>> watchSets() => (db.select(db.sportSets)
        ..where((t) => t.deleted.equals(false) & t.state.equals(zaehlt))
        ..orderBy([(t) => OrderingTerm.desc(t.date), (t) => OrderingTerm.asc(t.ord)]))
      .watch();

  Stream<List<SportOtherData>> watchOtherSport() => (db.select(db.sportOther)
        ..where((t) => t.deleted.equals(false) & t.state.equals(zaehlt))
        ..orderBy([(t) => OrderingTerm.desc(t.date)]))
      .watch();

  /// Mit geplanten und ausgefallenen Einheiten, nur für die Listen.
  Stream<List<SportRun>> watchRunsAll() => (db.select(db.sportRuns)
        ..where((t) => t.deleted.equals(false))
        ..orderBy([(t) => OrderingTerm.desc(t.date)]))
      .watch();

  Stream<List<SportSet>> watchSetsAll() => (db.select(db.sportSets)
        ..where((t) => t.deleted.equals(false))
        ..orderBy([(t) => OrderingTerm.desc(t.date), (t) => OrderingTerm.asc(t.ord)]))
      .watch();

  Stream<List<SportOtherData>> watchOtherSportAll() => (db.select(db.sportOther)
        ..where((t) => t.deleted.equals(false))
        ..orderBy([(t) => OrderingTerm.desc(t.date)]))
      .watch();

  /// Alle Leistungswerte, neueste zuerst.
  Stream<List<SportMetric>> watchMetrics() => (db.select(db.sportMetrics)
        ..where((t) => t.deleted.equals(false))
        ..orderBy([(t) => OrderingTerm.desc(t.date), (t) => OrderingTerm.desc(t.updatedAt)]))
      .watch();

  Future<String> saveMetric({String? id, required SportMetricsCompanion data}) async {
    final s = await stamp();
    if (id == null) {
      final nid = newId();
      await db.into(db.sportMetrics).insert(data.copyWith(
          id: Value(nid), updatedAt: Value(s), updatedBy: Value(deviceId), createdAt: Value(s)));
      return nid;
    }
    await (db.update(db.sportMetrics)..where((t) => t.id.equals(id)))
        .write(data.copyWith(updatedAt: Value(s), updatedBy: Value(deviceId)));
    return id;
  }

  /// Dauer, Durchschnittspuls und Anstrengung eines Krafttages: wird auf allen Sätzen des Tages gespeichert.
  Future<void> setDayInfo(String date, {int? seconds, int? pulse, int? effort}) async {
    final rows = await (db.select(db.sportSets)..where((t) => t.date.equals(date) & t.deleted.equals(false))).get();
    final s = await stamp();
    for (final r in rows) {
      await (db.update(db.sportSets)..where((t) => t.id.equals(r.id))).write(SportSetsCompanion(
          seconds: Value(seconds), pulseAvg: Value(pulse), effort: Value(effort), updatedAt: Value(s), updatedBy: Value(deviceId)));
    }
  }

  /// Zustand aller Sätze eines Tages setzen (Krafttraining planen, erledigt melden).
  Future<void> setSetsState(String date, String state) async {
    final rows = await (db.select(db.sportSets)..where((t) => t.date.equals(date) & t.deleted.equals(false))).get();
    final s = await stamp();
    for (final r in rows) {
      if (r.state == state) continue;
      await (db.update(db.sportSets)..where((t) => t.id.equals(r.id)))
          .write(SportSetsCompanion(state: Value(state), updatedAt: Value(s), updatedBy: Value(deviceId)));
    }
  }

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
