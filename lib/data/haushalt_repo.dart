import 'package:drift/drift.dart';

import 'db.dart';
import 'reiten_repo.dart';
import 'repo.dart';

/// Lese- und Schreibzugriffe für den Bereich Haushalt (PKW, Arzt & Versicherung).
extension HaushaltRepo on Repo {
  // ------------------------------------------------------------------ Fahrzeuge

  Stream<List<Vehicle>> watchVehicles() => (db.select(db.vehicles)
        ..where((t) => t.deleted.equals(false))
        ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
      .watch();

  Future<String> saveVehicle({String? id, required VehiclesCompanion data}) async {
    final s = await stamp();
    if (id == null) {
      final nid = newId();
      await db.into(db.vehicles).insert(data.copyWith(
          id: Value(nid), updatedAt: Value(s), updatedBy: Value(deviceId), createdAt: Value(s)));
      return nid;
    }
    await (db.update(db.vehicles)..where((t) => t.id.equals(id)))
        .write(data.copyWith(updatedAt: Value(s), updatedBy: Value(deviceId)));
    return id;
  }

  Future<void> deleteVehicle(String id) async {
    for (final i in await (db.select(db.carItems)..where((t) => t.vehicleId.equals(id) & t.deleted.equals(false))).get()) {
      await softDelete(db.carItems, i.id);
    }
    await softDelete(db.vehicles, id);
  }

  // ------------------------------------------------------------------ Kosten und Kilometer

  Stream<List<CarItem>> watchCarItems(String vehicleId) => (db.select(db.carItems)
        ..where((t) => t.deleted.equals(false) & t.vehicleId.equals(vehicleId))
        ..orderBy([(t) => OrderingTerm.desc(t.date)]))
      .watch();

  Future<String> saveCarItem({String? id, required CarItemsCompanion data}) async {
    final s = await stamp();
    if (id == null) {
      final nid = newId();
      await db.into(db.carItems).insert(data.copyWith(
          id: Value(nid), updatedAt: Value(s), updatedBy: Value(deviceId), createdAt: Value(s)));
      return nid;
    }
    await (db.update(db.carItems)..where((t) => t.id.equals(id)))
        .write(data.copyWith(updatedAt: Value(s), updatedBy: Value(deviceId)));
    return id;
  }

  // ------------------------------------------------------------------ Arztrechnungen

  Stream<List<MedBill>> watchMedBills() => (db.select(db.medBills)
        ..where((t) => t.deleted.equals(false))
        ..orderBy([(t) => OrderingTerm.desc(t.billDate)]))
      .watch();

  Future<String> saveMedBill({String? id, required MedBillsCompanion data}) async {
    final s = await stamp();
    if (id == null) {
      final nid = newId();
      await db.into(db.medBills).insert(data.copyWith(
          id: Value(nid), updatedAt: Value(s), updatedBy: Value(deviceId), createdAt: Value(s)));
      return nid;
    }
    await (db.update(db.medBills)..where((t) => t.id.equals(id)))
        .write(data.copyWith(updatedAt: Value(s), updatedBy: Value(deviceId)));
    return id;
  }
}
