import 'package:drift/drift.dart';

import 'dart:convert';

import '../logic/pferde_sortierung.dart';
import 'closing.dart';
import 'db.dart';
import 'repo.dart';

/// Lese- und Schreibzugriffe für den Bereich Reiten.
extension ReitenRepo on Repo {
  // ------------------------------------------------------------------ allgemein

  Future<void> softDelete(TableInfo table, String id) async {
    final s = await stamp();
    await db.customUpdate(
      'UPDATE ${table.actualTableName} SET deleted = 1, updated_at = ?, updated_by = ? WHERE id = ?',
      variables: [Variable(s), Variable(deviceId), Variable(id)],
      updates: {table},
      updateKind: UpdateKind.update,
    );
  }

  // ------------------------------------------------------------------ Pferdebilder

  /// Kennung der Bildzeile eines Pferdes (fest, damit Geräte beim Abgleich dieselbe Zeile treffen).
  static String photoId(String horseId) => 'foto-$horseId';

  /// Alle vorhandenen Pferdebilder: Pferdekennung → JPEG-Bytes.
  Stream<Map<String, Uint8List>> watchHorsePhotos() => (db.select(db.horsePhotos)
        ..where((t) => t.deleted.equals(false)))
      .watch()
      .map((rows) => {
            for (final r in rows)
              if (r.image.isNotEmpty) r.horseId: base64Decode(r.image),
          });

  Future<Uint8List?> horsePhoto(String horseId) async {
    final r = await (db.select(db.horsePhotos)
          ..where((t) => t.id.equals(photoId(horseId)) & t.deleted.equals(false)))
        .getSingleOrNull();
    return r == null || r.image.isEmpty ? null : base64Decode(r.image);
  }

  /// Setzt oder ersetzt das Bild eines Pferdes ([jpeg] ist bereits verkleinert).
  Future<void> setHorsePhoto(String horseId, Uint8List jpeg) async {
    final s = await stamp();
    final id = photoId(horseId);
    final data = base64Encode(jpeg);
    final old = await (db.select(db.horsePhotos)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (old == null) {
      await db.into(db.horsePhotos).insert(HorsePhotosCompanion.insert(
          id: id, updatedAt: s, updatedBy: deviceId, createdAt: s, horseId: horseId, image: data));
    } else {
      await (db.update(db.horsePhotos)..where((t) => t.id.equals(id))).write(HorsePhotosCompanion(
          image: Value(data), deleted: const Value(false), updatedAt: Value(s), updatedBy: Value(deviceId)));
    }
  }

  /// Entfernt das Bild (nur markiert, damit das Löschen auch beim Abgleich ankommt).
  Future<void> removeHorsePhoto(String horseId) async {
    final id = photoId(horseId);
    final old = await (db.select(db.horsePhotos)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (old == null || old.deleted) return;
    final s = await stamp();
    await (db.update(db.horsePhotos)..where((t) => t.id.equals(id))).write(HorsePhotosCompanion(
        image: const Value(''), deleted: const Value(true), updatedAt: Value(s), updatedBy: Value(deviceId)));
  }

  // ------------------------------------------------------------------ Pferde

  Stream<List<Horse>> watchHorses() => (db.select(db.horses)
        ..where((t) => t.deleted.equals(false))
        ..orderBy([(t) => OrderingTerm.asc(t.name)]))
      .watch();

  Future<List<Horse>> horses() => (db.select(db.horses)
        ..where((t) => t.deleted.equals(false))
        ..orderBy([(t) => OrderingTerm.asc(t.name)]))
      .get();

  /// Erster und letzter Ritt sowie Anzahl Ritte je Pferd, aus den erfassten Einheiten.
  /// Aktualisiert sich bei jeder Änderung an den Einheiten.
  Stream<Map<String, RittInfo>> watchRittInfo() => db
      .customSelect(
        'SELECT horse_id, MIN(date) AS erster, MAX(date) AS letzter, COUNT(*) AS anzahl '
        'FROM rides WHERE deleted = 0 GROUP BY horse_id',
        readsFrom: {db.rides},
      )
      .watch()
      .map((rows) => {
            for (final r in rows)
              r.read<String>('horse_id'): RittInfo(
                erster: r.readNullable<String>('erster'),
                letzter: r.readNullable<String>('letzter'),
                anzahl: r.read<int>('anzahl'),
              ),
          });

  /// Heftet ein Pferd als Favorit oben an die Liste oder löst es wieder.
  Future<void> setHorseFavorite(String id, bool favorit) async {
    final s = await stamp();
    await (db.update(db.horses)..where((t) => t.id.equals(id))).write(HorsesCompanion(
        favorite: Value(favorit), updatedAt: Value(s), updatedBy: Value(deviceId)));
  }

  Future<String> saveHorse({String? id, required HorsesCompanion data}) async {
    final s = await stamp();
    if (id == null) {
      final newId = this.newId();
      await db.into(db.horses).insert(data.copyWith(
            id: Value(newId),
            updatedAt: Value(s),
            updatedBy: Value(deviceId),
            createdAt: Value(s),
          ));
      return newId;
    }
    // Umbenennen: Einheiten, Pferdekalender, Turniere und Buchungen hängen über die Kennung
    // am Pferd und zeigen den neuen Namen sofort. Wo der Name als Text steht (Aufgaben,
    // Feld „Pferd“ bei Grundsätzen & Tipps), wird er mitgezogen; der Rest bleibt unverändert.
    if (data.name.present) {
      final old = await (db.select(db.horses)..where((t) => t.id.equals(id))).getSingleOrNull();
      if (old != null && old.name != data.name.value) {
        await renameHorseText(old.name, data.name.value);
      }
    }
    await (db.update(db.horses)..where((t) => t.id.equals(id))).write(
      data.copyWith(updatedAt: Value(s), updatedBy: Value(deviceId)),
    );
    return id;
  }

  /// Ersetzt den Pferdenamen in allen Einträgen, die ihn als Text führen.
  Future<void> renameHorseText(String from, String to) async {
    if (from.trim().isEmpty || to.trim().isEmpty) return;
    await renameValue('tasks', 'horse', from, to);
    final rows = await (db.select(db.entries)..where((t) => t.deleted.equals(false))).get();
    for (final e in rows) {
      Map<String, dynamic> m;
      try {
        final d = jsonDecode(e.data);
        if (d is! Map<String, dynamic>) continue;
        m = d;
      } catch (_) {
        continue;
      }
      if (m['pferd'] is String && (m['pferd'] as String).trim() == from.trim()) {
        m['pferd'] = to;
        final s = await stamp();
        await (db.update(db.entries)..where((t) => t.id.equals(e.id))).write(
            EntriesCompanion(data: Value(jsonEncode(m)), updatedAt: Value(s), updatedBy: Value(deviceId)));
      }
    }
  }

  /// Trägt die erkannten Stundennummern ein (Übernahme aus den Bemerkungen).
  /// Ändert nur die Nummer; Datum, Bemerkung und alles andere bleiben, deshalb auch
  /// vor dem Abschlusstag erlaubt.
  Future<int> applyLessonNos(Map<String, int> assign) async {
    if (assign.isEmpty) return 0;
    var n = 0;
    await withLockBypass(() => db.transaction(() async {
          for (final e in assign.entries) {
            final s = await stamp();
            n += await (db.update(db.rides)..where((t) => t.id.equals(e.key) & t.lessonNo.isNull())).write(
                RidesCompanion(lessonNo: Value(e.value), updatedAt: Value(s), updatedBy: Value(deviceId)));
          }
        }));
    return n;
  }

  Stream<List<HorseHealthData>> watchHealth(String horseId) => (db.select(db.horseHealth)
        ..where((t) => t.horseId.equals(horseId) & t.deleted.equals(false))
        ..orderBy([(t) => OrderingTerm.asc(t.kind)]))
      .watch();

  Stream<List<HorseHealthData>> watchAllHealth() =>
      (db.select(db.horseHealth)..where((t) => t.deleted.equals(false))).watch();

  Future<void> saveHealth({
    String? id,
    required String horseId,
    required String kind,
    String? lastOn,
    int? intervalWeeks,
    String? note,
  }) async {
    final s = await stamp();
    if (id == null) {
      await db.into(db.horseHealth).insert(HorseHealthCompanion.insert(
            id: newId(), updatedAt: s, updatedBy: deviceId, createdAt: s,
            horseId: horseId, kind: kind, lastOn: Value(lastOn),
            intervalWeeks: Value(intervalWeeks), note: Value(note)));
    } else {
      await (db.update(db.horseHealth)..where((t) => t.id.equals(id))).write(
          HorseHealthCompanion(
              kind: Value(kind), lastOn: Value(lastOn), intervalWeeks: Value(intervalWeeks),
              note: Value(note), updatedAt: Value(s), updatedBy: Value(deviceId)));
    }
  }

  Stream<List<HorseWeight>> watchWeights(String horseId) => (db.select(db.horseWeights)
        ..where((t) => t.horseId.equals(horseId) & t.deleted.equals(false))
        ..orderBy([(t) => OrderingTerm.desc(t.on)]))
      .watch();

  Future<void> saveWeight({String? id, required String horseId, required String on, required double kg}) async {
    final s = await stamp();
    if (id == null) {
      await db.into(db.horseWeights).insert(HorseWeightsCompanion.insert(
          id: newId(), updatedAt: s, updatedBy: deviceId, createdAt: s,
          horseId: horseId, on: on, kg: kg));
    } else {
      await (db.update(db.horseWeights)..where((t) => t.id.equals(id))).write(
          HorseWeightsCompanion(on: Value(on), kg: Value(kg), updatedAt: Value(s), updatedBy: Value(deviceId)));
    }
  }

  // ------------------------------------------------------------------ Einheiten

  Stream<List<Ride>> watchRides() => (db.select(db.rides)
        ..where((t) => t.deleted.equals(false))
        ..orderBy([(t) => OrderingTerm.desc(t.date), (t) => OrderingTerm.desc(t.createdAt)]))
      .watch();

  Future<Ride?> lastRideOf(String horseId, {String? before, String? exceptId}) async {
    final q = db.select(db.rides)
      ..where((t) {
        var c = t.horseId.equals(horseId) & t.deleted.equals(false);
        if (before != null) c = c & t.date.isSmallerOrEqualValue(before);
        if (exceptId != null) c = c & t.id.equals(exceptId).not();
        return c;
      })
      ..orderBy([(t) => OrderingTerm.desc(t.date), (t) => OrderingTerm.desc(t.createdAt)])
      ..limit(1);
    return q.getSingleOrNull();
  }

  Future<String> saveRide({String? id, required RidesCompanion data}) async {
    final s = await stamp();
    if (id == null) {
      final nid = newId();
      await db.into(db.rides).insert(data.copyWith(
          id: Value(nid), updatedAt: Value(s), updatedBy: Value(deviceId), createdAt: Value(s)));
      return nid;
    }
    await (db.update(db.rides)..where((t) => t.id.equals(id)))
        .write(data.copyWith(updatedAt: Value(s), updatedBy: Value(deviceId)));
    return id;
  }

  Stream<List<RideDetail>> watchDetails(String rideId) => (db.select(db.rideDetails)
        ..where((t) => t.rideId.equals(rideId) & t.deleted.equals(false))
        ..orderBy([(t) => OrderingTerm.asc(t.orderNo), (t) => OrderingTerm.asc(t.createdAt)]))
      .watch();

  Stream<List<RideDetail>> watchAllDetails() =>
      (db.select(db.rideDetails)..where((t) => t.deleted.equals(false))).watch();

  Future<void> saveDetail({String? id, required String rideId, required RideDetailsCompanion data}) async {
    final s = await stamp();
    if (id == null) {
      await db.into(db.rideDetails).insert(data.copyWith(
          id: Value(newId()), rideId: Value(rideId), updatedAt: Value(s),
          updatedBy: Value(deviceId), createdAt: Value(s)));
    } else {
      await (db.update(db.rideDetails)..where((t) => t.id.equals(id)))
          .write(data.copyWith(updatedAt: Value(s), updatedBy: Value(deviceId)));
    }
  }

  // ------------------------------------------------------------------ Pferdekalender

  Stream<List<HorseDay>> watchHorseDays(String from, String to) => (db.select(db.horseDays)
        ..where((t) => t.deleted.equals(false) & t.date.isBiggerOrEqualValue(from) & t.date.isSmallerOrEqualValue(to)))
      .watch();

  Stream<List<CalendarDay>> watchCalendarNotes(String from, String to) => (db.select(db.calendarDays)
        ..where((t) => t.deleted.equals(false) & t.date.isBiggerOrEqualValue(from) & t.date.isSmallerOrEqualValue(to)))
      .watch();

  /// Eintrag für Tag und Pferd speichern; leer = löschen.
  Future<void> saveHorseDay({
    required String date,
    required String horseId,
    String? activity,
    String? who,
    String? note,
  }) async {
    final existing = await (db.select(db.horseDays)
          ..where((t) => t.date.equals(date) & t.horseId.equals(horseId) & t.deleted.equals(false)))
        .get();
    final empty = (activity ?? '').isEmpty && (who ?? '').isEmpty && (note ?? '').isEmpty;
    if (empty) {
      for (final e in existing) {
        await softDelete(db.horseDays, e.id);
      }
      return;
    }
    final s = await stamp();
    if (existing.isEmpty) {
      await db.into(db.horseDays).insert(HorseDaysCompanion.insert(
          id: newId(), updatedAt: s, updatedBy: deviceId, createdAt: s,
          date: date, horseId: horseId, activity: Value(activity),
          who: Value(who), note: Value(note)));
    } else {
      await (db.update(db.horseDays)..where((t) => t.id.equals(existing.first.id))).write(
          HorseDaysCompanion(activity: Value(activity), who: Value(who), note: Value(note),
              updatedAt: Value(s), updatedBy: Value(deviceId)));
    }
  }

  Future<void> saveDayNote(String date, String? note) async {
    final existing = await (db.select(db.calendarDays)
          ..where((t) => t.date.equals(date) & t.deleted.equals(false)))
        .get();
    if ((note ?? '').trim().isEmpty) {
      for (final e in existing) {
        await softDelete(db.calendarDays, e.id);
      }
      return;
    }
    final s = await stamp();
    if (existing.isEmpty) {
      await db.into(db.calendarDays).insert(CalendarDaysCompanion.insert(
          id: newId(), updatedAt: s, updatedBy: deviceId, createdAt: s,
          date: date, note: Value(note)));
    } else {
      await (db.update(db.calendarDays)..where((t) => t.id.equals(existing.first.id)))
          .write(CalendarDaysCompanion(note: Value(note), updatedAt: Value(s), updatedBy: Value(deviceId)));
    }
  }

  // ------------------------------------------------------------------ Wissen und Listen

  Stream<List<Entry>> watchEntries(String type) => (db.select(db.entries)
        ..where((t) => t.type.equals(type) & t.deleted.equals(false))
        ..orderBy([(t) => OrderingTerm.asc(t.title)]))
      .watch();

  Future<void> saveEntry({String? id, required String type, required String title, required String data, bool flag = false}) async {
    final s = await stamp();
    if (id == null) {
      await db.into(db.entries).insert(EntriesCompanion.insert(
          id: newId(), updatedAt: s, updatedBy: deviceId, createdAt: s,
          type: type, title: title, data: Value(data), flag: Value(flag)));
    } else {
      await (db.update(db.entries)..where((t) => t.id.equals(id))).write(EntriesCompanion(
          title: Value(title), data: Value(data), flag: Value(flag),
          updatedAt: Value(s), updatedBy: Value(deviceId)));
    }
  }

  // ------------------------------------------------------------------ Buchungen (Pferdekosten)

  Stream<List<Booking>> watchHorseBookings() => (db.select(db.bookings)
        ..where((t) => t.deleted.equals(false) & t.horseId.isNotNull()))
      .watch();
}
