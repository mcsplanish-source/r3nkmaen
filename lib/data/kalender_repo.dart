import 'package:drift/drift.dart';

import '../logic/kalender/series.dart';
import '../logic/kalender/termin.dart';
import 'db.dart';
import 'repo.dart';

/// Vorgegebene Terminkategorien (aus Kal3nder). Feste Kennungen, damit zwei Geräte,
/// die unabhängig voneinander starten, nach dem Abgleich keine doppelten Kategorien haben.
const defaultCalCategories = [
  ('kat-privat', 'Privat', 0xFF43A047),
  ('kat-gesundheit', 'Arzt / Gesundheit', 0xFFE53935),
  ('kat-familie', 'Familie', 0xFFEC407A),
  ('kat-fortbildung', 'Lehrgang / Fortbildung', 0xFF8E24AA),
  ('kat-urlaub', 'Urlaub', 0xFF00ACC1),
  ('kat-sonstiges', 'Sonstiges', 0xFF757575),
];

/// 24 gut unterscheidbare Farben für Kategorien (aus Kal3nder).
const List<int> categoryPalette = [
  0xFFE53935, 0xFFD81B60, 0xFF8E24AA, 0xFF5E35B1,
  0xFF3949AB, 0xFF1E88E5, 0xFF039BE5, 0xFF00ACC1,
  0xFF00897B, 0xFF43A047, 0xFF7CB342, 0xFFC0CA33,
  0xFFFDD835, 0xFFFFB300, 0xFFFB8C00, 0xFFF4511E,
  0xFF6D4C41, 0xFF757575, 0xFF546E7A, 0xFF26A69A,
  0xFFAB47BC, 0xFFEC407A, 0xFF9CCC65, 0xFF29B6F6,
];

/// Farbe für Termine ohne (oder mit gelöschter) Kategorie.
const int noCategoryColor = 0xFF546E7A;

/// Lese- und Schreibzugriffe für Termine und Terminkategorien.
extension KalenderRepo on Repo {
  // ------------------------------------------------------------------ Kategorien

  /// Legt die Vorgabe-Kategorien an, wenn die Tabelle ganz leer ist (auch keine gelöschten).
  /// Zeitstempel 1: jede echte Änderung auf einem anderen Gerät gewinnt beim Abgleich.
  Future<void> seedCalCategories() async {
    final n = await db.customSelect('SELECT COUNT(*) AS n FROM cal_categories').getSingle();
    if (n.read<int>('n') > 0) return;
    for (var i = 0; i < defaultCalCategories.length; i++) {
      final (id, name, color) = defaultCalCategories[i];
      await db.into(db.calCategories).insert(
            CalCategoriesCompanion.insert(
              id: id,
              name: name,
              color: color,
              sortOrder: Value(i),
              updatedAt: 1,
              updatedBy: 'vorgabe',
              createdAt: 1,
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
  }

  Stream<List<CalCategory>> watchCalCategories() => (db.select(db.calCategories)
        ..where((t) => t.deleted.equals(false))
        ..orderBy([(t) => OrderingTerm.asc(t.sortOrder), (t) => OrderingTerm.asc(t.name)]))
      .watch();

  Future<List<CalCategory>> calCategories() => (db.select(db.calCategories)
        ..where((t) => t.deleted.equals(false))
        ..orderBy([(t) => OrderingTerm.asc(t.sortOrder), (t) => OrderingTerm.asc(t.name)]))
      .get();

  Future<String> saveCalCategory({String? id, required String name, required int color, bool inStats = true, int? sortOrder}) async {
    final s = await stamp();
    final text = name.trim();
    if (id == null) {
      final nid = newId();
      final max = await db.customSelect('SELECT IFNULL(MAX(sort_order), -1) AS m FROM cal_categories').getSingle();
      await db.into(db.calCategories).insert(CalCategoriesCompanion.insert(
            id: nid,
            name: text,
            color: color,
            inStats: Value(inStats),
            sortOrder: Value(sortOrder ?? max.read<int>('m') + 1),
            updatedAt: s,
            updatedBy: deviceId,
            createdAt: s,
          ));
      return nid;
    }
    await (db.update(db.calCategories)..where((t) => t.id.equals(id))).write(CalCategoriesCompanion(
      name: Value(text),
      color: Value(color),
      inStats: Value(inStats),
      sortOrder: sortOrder == null ? const Value.absent() : Value(sortOrder),
      updatedAt: Value(s),
      updatedBy: Value(deviceId),
    ));
    return id;
  }

  /// Löscht (markiert) eine Kategorie. Ihre Termine bleiben und erscheinen ohne Kategorie.
  Future<void> deleteCalCategory(String id) async {
    final s = await stamp();
    await (db.update(db.calCategories)..where((t) => t.id.equals(id)))
        .write(CalCategoriesCompanion(deleted: const Value(true), updatedAt: Value(s), updatedBy: Value(deviceId)));
  }

  // ------------------------------------------------------------------ Termine

  static Termin _fromRow(Appointment r) => Termin(
        id: r.id,
        title: r.title,
        start: Termin.parseStamp(r.startAt),
        end: Termin.parseStamp(r.endAt),
        allDay: r.allDay,
        categoryId: r.categoryId,
        location: r.location ?? '',
        note: r.note ?? '',
        recurrence: Termin.recurrenceFrom(r.recurrence),
        exdates: Termin.exdatesFrom(r.exdates),
      );

  /// Alle Termine und Serien (nicht aufgelöst).
  Stream<List<Termin>> watchTermine() => (db.select(db.appointments)
        ..where((t) => t.deleted.equals(false))
        ..orderBy([(t) => OrderingTerm.asc(t.startAt)]))
      .watch()
      .map((rows) => [for (final r in rows) _fromRow(r)]);

  Future<List<Termin>> termine() async => [
        for (final r in await (db.select(db.appointments)
              ..where((t) => t.deleted.equals(false))
              ..orderBy([(t) => OrderingTerm.asc(t.startAt)]))
            .get())
          _fromRow(r)
      ];

  Future<Termin?> termin(String id) async {
    final r = await (db.select(db.appointments)..where((t) => t.id.equals(id) & t.deleted.equals(false))).getSingleOrNull();
    return r == null ? null : _fromRow(r);
  }

  /// Speichert einen Termin (neu oder geändert). Leere Kennung = neuer Termin.
  Future<String> saveTermin(Termin t) async {
    final s = await stamp();
    final id = t.id.isEmpty ? newId() : t.id;
    final existing = await (db.select(db.appointments)..where((x) => x.id.equals(id))).getSingleOrNull();
    await db.into(db.appointments).insertOnConflictUpdate(AppointmentsCompanion(
          id: Value(id),
          title: Value(t.title.trim()),
          startAt: Value(Termin.stamp(t.start)),
          endAt: Value(Termin.stamp(t.end)),
          allDay: Value(t.allDay),
          categoryId: Value(t.categoryId),
          location: Value(t.location.trim().isEmpty ? null : t.location.trim()),
          note: Value(t.note.trim().isEmpty ? null : t.note.trim()),
          recurrence: Value(Termin.recurrenceJson(t.recurrence)),
          exdates: Value(Termin.exdatesJson(t)),
          deleted: const Value(false),
          updatedAt: Value(s),
          updatedBy: Value(deviceId),
          createdAt: Value(existing?.createdAt ?? s),
        ));
    return id;
  }

  Future<void> deleteTermin(String id) async {
    final s = await stamp();
    await (db.update(db.appointments)..where((t) => t.id.equals(id)))
        .write(AppointmentsCompanion(deleted: const Value(true), updatedAt: Value(s), updatedBy: Value(deviceId)));
  }

  /// Führt eine Serienänderung (siehe [editInSeries], [deleteInSeries]) in einem Schritt aus.
  Future<void> applySeriesChange(SeriesChange c) => db.transaction(() async {
        for (final t in c.save) {
          await saveTermin(t);
        }
        for (final t in c.delete) {
          await deleteTermin(t.id);
        }
      });
}
