import 'changelog.dart';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../logic/hlc.dart';
import '../logic/recurrence.dart';
import 'auswahl_pflege.dart';
import 'db.dart';
import 'defaults.dart';
import 'kalender_repo.dart';

/// Zentrale Stelle für alle Schreibzugriffe. Jede Änderung bekommt hier
/// Zeitstempel und Gerät, Löschen markiert nur. So kann der Abgleich später
/// (Etappe 3) genau die Änderungen seit dem letzten Mal austauschen.
class Repo {
  Repo._(this.db, this.clock, this.deviceId);

  final AppDatabase db;
  final HybridClock clock;
  final String deviceId;
  static const _uuid = Uuid();

  static Future<Repo> open(AppDatabase db) async {
    var device = await _meta(db, 'deviceId');
    if (device == null) {
      device = _uuid.v4();
      await _setMeta(db, 'deviceId', device);
    }
    final last = int.tryParse(await _meta(db, 'lastStamp') ?? '') ?? 0;
    final repo = Repo._(db, HybridClock(last: last), device);
    // Die Grunddaten beim ersten Start gehören nicht ins Änderungsprotokoll.
    final before = await db.customSelect('SELECT IFNULL(MAX(id), 0) AS m FROM change_log').getSingle();
    await repo._seedIfEmpty();
    await db.customStatement('DELETE FROM change_log WHERE id > ?', [before.read<int>('m')]);
    await ChangeLogService(repo).prune();
    return repo;
  }

  static Future<String?> _meta(AppDatabase db, String key) async {
    final row = await (db.select(
      db.localMeta,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  static Future<void> _setMeta(AppDatabase db, String key, String value) => db
      .into(db.localMeta)
      .insertOnConflictUpdate(
        LocalMetaCompanion.insert(key: key, value: value),
      );

  /// Nur auf diesem Gerät gespeicherte Werte (z. B. Farbschema), nicht synchronisiert.
  Future<String?> localValue(String key) => _meta(db, 'local:$key');
  Future<void> setLocalValue(String key, String value) =>
      _setMeta(db, 'local:$key', value);

  /// Neuer Zeitstempel für eine Änderung (wird gespeichert).
  Future<int> stamp() => _stamp();

  Future<int> _stamp() async {
    final s = clock.next();
    await _setMeta(db, 'lastStamp', '$s');
    return s;
  }

  String newId() => _uuid.v4();

  /// Der Gerätename gehört zu diesem Gerät und wird je Gerät getrennt gespeichert.
  String get deviceNameKey => 'geraetename:$deviceId';

  /// Für Massenänderungen (Datenübernahme): Zeitstempel ohne Speichern,
  /// danach einmal [persistClock] aufrufen.
  int stampFast() => clock.next();
  Future<void> persistClock() => _setMeta(db, 'lastStamp', '${clock.last}');

  // ---------------------------------------------------------------- Einstellungen

  Stream<Map<String, String>> watchSettings() =>
      (db.select(db.appSettings)..where((t) => t.deleted.equals(false)))
          .watch()
          .map((rows) => {for (final r in rows) r.id: r.value});

  Future<String?> setting(String key) async {
    final row =
        await (db.select(db.appSettings)
              ..where((t) => t.id.equals(key) & t.deleted.equals(false)))
            .getSingleOrNull();
    return row?.value;
  }

  Future<void> setSetting(String key, String value) async {
    final s = await _stamp();
    final existing = await (db.select(
      db.appSettings,
    )..where((t) => t.id.equals(key))).getSingleOrNull();
    await db
        .into(db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion(
            id: Value(key),
            value: Value(value),
            updatedAt: Value(s),
            updatedBy: Value(deviceId),
            deleted: const Value(false),
            createdAt: Value(existing?.createdAt ?? s),
          ),
        );
  }

  // ---------------------------------------------------------------- Auswahllisten

  Stream<List<Choice>> watchChoices(String listKey, {bool withHidden = true}) {
    final q = db.select(db.choices)
      ..where((t) => t.listKey.equals(listKey) & t.deleted.equals(false))
      ..orderBy([
        (t) => OrderingTerm.asc(t.sortOrder),
        (t) => OrderingTerm.asc(t.label),
      ]);
    return q.watch().map(
      (rows) => withHidden ? rows : rows.where((r) => !r.hidden).toList(),
    );
  }

  Future<List<String>> choiceLabels(String listKey) async {
    final rows =
        await (db.select(db.choices)
              ..where(
                (t) =>
                    t.listKey.equals(listKey) &
                    t.deleted.equals(false) &
                    t.hidden.equals(false),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
            .get();
    return rows.map((r) => r.label).toList();
  }

  Future<void> addChoice(String listKey, String label) async {
    final text = label.trim();
    if (text.isEmpty) return;
    final existing = await (db.select(
      db.choices,
    )..where((t) => t.listKey.equals(listKey) & t.deleted.equals(false))).get();
    if (existing.any((c) => c.label.toLowerCase() == text.toLowerCase())) {
      return;
    }
    final next = existing.isEmpty
        ? 0
        : existing.map((c) => c.sortOrder).reduce((a, b) => a > b ? a : b) + 1;
    final s = await _stamp();
    // Feste Kennung je Liste und Begriff: Zwei Geräte, die dieselbe Standardliste
    // anlegen, erzeugen so beim Abgleich keine Doppelungen.
    var cid = 'choice:$listKey:${text.toLowerCase()}';
    final clash = await (db.select(
      db.choices,
    )..where((t) => t.id.equals(cid))).getSingleOrNull();
    if (clash != null) cid = newId();
    await db
        .into(db.choices)
        .insert(
          ChoicesCompanion.insert(
            id: cid,
            updatedAt: s,
            updatedBy: deviceId,
            createdAt: s,
            listKey: listKey,
            label: text,
            sortOrder: Value(next),
          ),
        );
  }

  /// Welche Felder einen Auswahlbegriff als Text speichern. Beim Umbenennen
  /// wird der Begriff überall mit geändert (siehe auswahl_pflege.dart, dort auch
  /// Einträge mit JSON-Feldern, Unterkategorien und Kontoeinstellungen).
  static const cascade = <String, List<(String, String)>>{
    'art': [('rides', 'kind')],
    'rahmen': [('rides', 'frame')],
    'trainer': [('rides', 'trainer')],
    'ort': [('rides', 'place')],
    'intensitaet': [('rides', 'intensity')],
    'wetter': [('rides', 'weather')],
    'taetigkeit': [('horse_days', 'activity')],
    'personen': [('horse_days', 'who'), ('rides', 'rider')],
    'abschnitt': [('ride_details', 'section')],
    'bereichUebung': [('ride_details', 'area')],
    'pferdeStatus': [('horses', 'status')],
    'geschlecht': [('horses', 'sex')],
    'ausbildungsstand': [('horses', 'level')],
    'termin': [('horse_health', 'kind')],
    'prioritaet': [('tasks', 'priority')],
    'aufgabenStatus': [('tasks', 'status')],
    'konto': [('bookings', 'account'), ('bookings', 'to_account')],
    'finKategorie': [('bookings', 'category')],
    'sportUebung': [('sport_sets', 'exercise')],
    'sportart': [('sport_other', 'sport')],
  };

  /// Textfeld in allen Zeilen ändern (mit Zeitstempel für den Abgleich).
  /// [where] grenzt zusätzlich ein (SQL mit ?-Platzhaltern für [args]).
  Future<void> renameValue(
    String table,
    String column,
    String from,
    String to, {
    String? where,
    List<Object> args = const [],
  }) async {
    final s = await _stamp();
    final info = db.allTables.firstWhere((t) => t.actualTableName == table);
    // Unveränderte Regelbuchungen bleiben „unverändert“ (sonst behandelt die App sie
    // wie von Hand bearbeitet und ersetzt sie bei einer geänderten Vorlage nicht mehr).
    final keepRec = table == 'bookings'
        ? ", created_at = CASE WHEN source = 'wiederkehrend' AND created_at = updated_at THEN ? ELSE created_at END"
        : '';
    await db.customUpdate(
      'UPDATE $table SET $column = ?, updated_at = ?, updated_by = ?$keepRec '
      'WHERE $column = ? AND deleted = 0${where == null ? '' : ' AND ($where)'}',
      variables: [
        Variable(to),
        Variable(s),
        Variable(deviceId),
        if (keepRec.isNotEmpty) Variable(s),
        Variable(from),
        for (final a in args) Variable(a),
      ],
      updates: {info},
      updateKind: UpdateKind.update,
    );
  }

  /// Eintrag einer Auswahlliste ändern. Ein neuer Name zieht in alle bisherigen
  /// Einträge mit (siehe [AuswahlPflege.renameChoice]); liegen davon welche vor dem
  /// Abschlusstag, nur mit [includeClosed].
  Future<void> updateChoice(
    String id, {
    String? label,
    bool? hidden,
    int? sortOrder,
    bool includeClosed = false,
  }) async {
    if (label != null && label.trim().isNotEmpty) {
      await renameChoice(id, label, includeClosed: includeClosed);
    }
    if (hidden == null && sortOrder == null) return;
    final s = await _stamp();
    await (db.update(db.choices)..where((t) => t.id.equals(id))).write(
      ChoicesCompanion(
        hidden: hidden == null ? const Value.absent() : Value(hidden),
        sortOrder: sortOrder == null ? const Value.absent() : Value(sortOrder),
        updatedAt: Value(s),
        updatedBy: Value(deviceId),
      ),
    );
  }

  Future<void> deleteChoice(String id) async {
    final s = await _stamp();
    await (db.update(db.choices)..where((t) => t.id.equals(id))).write(
      ChoicesCompanion(
        deleted: const Value(true),
        updatedAt: Value(s),
        updatedBy: Value(deviceId),
      ),
    );
  }

  /// Neue Reihenfolge einer Liste speichern (Ids in Wunschreihenfolge).
  Future<void> reorderChoices(List<String> idsInOrder) async {
    for (var i = 0; i < idsInOrder.length; i++) {
      await updateChoice(idsInOrder[i], sortOrder: i);
    }
  }

  // ---------------------------------------------------------------- Aufgaben

  Stream<List<Task>> watchTasks() =>
      (db.select(db.tasks)
            ..where((t) => t.deleted.equals(false))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .watch();

  Future<void> saveTask({
    String? id,
    required String title,
    required String area,
    required String priority,
    required String status,
    String? horse,
    String? dueOn,
    String? note,
    String? repeat,
    int? dueDay,
    int? startMonth,
    String? reminder,
    String? doneOnKeep,
  }) async {
    final s = await _stamp();
    final doneOn = status == 'erledigt' ? _today() : doneOnKeep;
    if (id == null) {
      await db
          .into(db.tasks)
          .insert(
            TasksCompanion.insert(
              id: newId(),
              updatedAt: s,
              updatedBy: deviceId,
              createdAt: s,
              title: title.trim(),
              area: Value(area),
              horse: Value(horse),
              priority: Value(priority),
              status: Value(status),
              dueOn: Value(dueOn),
              doneOn: Value(doneOn),
              note: Value(note),
              repeat: Value(repeat),
              dueDay: Value(dueDay),
              startMonth: Value(startMonth),
              reminder: Value(reminder == null || reminder.isEmpty ? null : reminder),
            ),
          );
    } else {
      await (db.update(db.tasks)..where((t) => t.id.equals(id))).write(
        TasksCompanion(
          title: Value(title.trim()),
          area: Value(area),
          horse: Value(horse),
          priority: Value(priority),
          status: Value(status),
          dueOn: Value(dueOn),
          doneOn: Value(doneOn),
          note: Value(note),
          repeat: Value(repeat),
          dueDay: Value(dueDay),
          startMonth: Value(startMonth),
          reminder: Value(reminder == null || reminder.isEmpty ? null : reminder),
          updatedAt: Value(s),
          updatedBy: Value(deviceId),
        ),
      );
    }
  }

  Future<void> setTaskDone(Task task, bool done) {
    final rep = task.repeat;
    if (done && rep != null && rep.isNotEmpty) {
      // Wiederkehrende Aufgabe: bleibt offen, die nächste Frist wird direkt gesetzt.
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final from = parseIsoDate(task.dueOn) ?? today;
      final next = nextDue(from, rep, day: task.dueDay, after: today);
      return saveTask(
        id: task.id,
        title: task.title,
        area: task.area,
        priority: task.priority,
        status: 'offen',
        horse: task.horse,
        dueOn: isoOfDate(next),
        note: task.note,
        repeat: rep,
        dueDay: task.dueDay,
        startMonth: task.startMonth,
        reminder: task.reminder,
        doneOnKeep: _today(),
      );
    }
    return saveTask(
      id: task.id,
      title: task.title,
      area: task.area,
      priority: task.priority,
      status: done ? 'erledigt' : 'offen',
      horse: task.horse,
      dueOn: task.dueOn,
      note: task.note,
      repeat: task.repeat,
      dueDay: task.dueDay,
      startMonth: task.startMonth,
      reminder: task.reminder,
    );
  }

  static DateTime? parseIsoDate(String? s) =>
      s == null || s.length < 10 ? null : DateTime.tryParse(s.substring(0, 10));
  static String isoOfDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> deleteTask(String id) async {
    final s = await _stamp();
    await (db.update(db.tasks)..where((t) => t.id.equals(id))).write(
      TasksCompanion(
        deleted: const Value(true),
        updatedAt: Value(s),
        updatedBy: Value(deviceId),
      ),
    );
  }

  static String _today() {
    final n = DateTime.now();
    return '${n.year.toString().padLeft(4, '0')}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }

  // ---------------------------------------------------------------- Ersteinrichtung

  /// Vorbelegung für „Reiter“ bzw. „Wer“: der erste Eintrag der Liste „Personen“.
  Future<String?> defaultPerson() async {
    final l = await choiceLabels('personen');
    return l.isEmpty ? null : l.first;
  }

  Future<void> _seedIfEmpty() async {
    final count =
        await (db.selectOnly(db.choices)..addColumns([db.choices.id.count()]))
            .map((r) => r.read(db.choices.id.count()) ?? 0)
            .getSingle();
    if (count == 0) {
      for (final def in defaultLists) {
        for (final v in def.values) {
          await addChoice(def.key, v);
        }
      }
    }
    await seedCalCategories();
    if (await setting('name') == null) await setSetting('name', '');
    if (await setting(deviceNameKey) == null) {
      await setSetting(deviceNameKey, Platform.isAndroid ? 'Handy' : 'PC');
    }
  }
}
