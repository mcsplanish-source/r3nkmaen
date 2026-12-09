import 'dart:convert';

import 'package:drift/drift.dart';

import 'db.dart';
import 'repo.dart';
import 'sync.dart';

/// Änderungsprotokoll: wer hat was wann geändert (nur auf diesem Gerät, 180 Tage).
class ChangeLogService {
  ChangeLogService(this.repo);
  final Repo repo;
  AppDatabase get db => repo.db;

  static const keepDays = 180;

  /// Fachliche Namen der Tabellen.
  static String tableLabel(String t) => SyncService.tableLabels[t] ?? t;

  static String actionLabel(String a) => switch (a) {
        'neu' => 'Angelegt',
        'geloescht' => 'Gelöscht',
        _ => 'Geändert',
      };

  /// Löscht Protokolleinträge, die älter als 180 Tage sind.
  Future<int> prune({DateTime? now}) {
    final cutoff = (now ?? DateTime.now()).subtract(const Duration(days: keepDays)).millisecondsSinceEpoch;
    return (db.delete(db.changeLog)..where((t) => t.at.isSmallerThanValue(cutoff))).go();
  }

  Stream<List<ChangeLogData>> watch({String? table, int limit = 400}) {
    final q = db.select(db.changeLog)
      ..orderBy([(t) => OrderingTerm.desc(t.id)])
      ..limit(limit);
    if (table != null) q.where((t) => t.tbl.equals(table));
    return q.watch();
  }

  static Map<String, Object?> _decode(String? json) =>
      json == null ? const {} : (jsonDecode(json) as Map).cast<String, Object?>();

  static const _hidden = {'id', 'updated_at', 'updated_by', 'created_at', 'origin', 'deleted'};

  /// Kurze Beschreibung der betroffenen Zeile, z. B. Datum und Name.
  static String subject(ChangeLogData e) {
    final row = _decode(e.after ?? e.before);
    final parts = <String>[];
    for (final k in const ['title', 'name', 'date', 'description', 'text', 'key']) {
      final v = row[k];
      if (v != null && '$v'.trim().isNotEmpty) parts.add(k == 'date' ? _date(v) : '$v');
      if (parts.length == 2) break;
    }
    return parts.join(' · ');
  }

  static String _date(Object? v) {
    final s = '$v';
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch(s);
    if (m != null) return '${m[3]}.${m[2]}.${m[1]}';
    final n = int.tryParse(s);
    if (n != null && n > 100000000000) {
      final d = DateTime.fromMillisecondsSinceEpoch(n);
      return '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
    }
    return s;
  }

  /// Geänderte Felder: Name, alt, neu.
  static List<({String field, String before, String after})> diff(ChangeLogData e) {
    final b = _decode(e.before), a = _decode(e.after);
    final keys = {...b.keys, ...a.keys}.where((k) => !_hidden.contains(k));
    final out = <({String field, String before, String after})>[];
    for (final k in keys) {
      if (e.action != 'neu' && b[k] == a[k]) continue;
      if (e.action == 'neu' && (a[k] == null || '${a[k]}'.isEmpty)) continue;
      out.add((field: k, before: '${b[k] ?? '–'}', after: '${a[k] ?? '–'}'));
    }
    return out;
  }

  /// Gerätename zur Kennung (eigenes Gerät: „dieses Gerät“).
  String who(String deviceId) => deviceId == repo.deviceId ? 'dieses Gerät' : 'Gerät ${deviceId.substring(0, deviceId.length < 8 ? deviceId.length : 8)}';

  /// Stellt den Stand vor der Änderung wieder her (bei „Angelegt“: löscht die Zeile).
  /// Das ist selbst eine neue Änderung und wird mit abgeglichen und protokolliert.
  Future<void> restore(ChangeLogData e) async {
    final stamp = await repo.stamp();
    if (!SyncService.tableLabels.containsKey(e.tbl)) return;
    if (e.action == 'neu') {
      await db.customUpdate(
        'UPDATE ${e.tbl} SET deleted = 1, updated_at = ?, updated_by = ? WHERE id = ?',
        variables: [Variable<int>(stamp), Variable<String>(repo.deviceId), Variable<String>(e.rowId)],
        updates: {_table(e.tbl)},
      );
      return;
    }
    final before = _decode(e.before);
    const skip = {'id', 'updated_at', 'updated_by', 'created_at', 'origin'};
    final cols = before.keys.where((k) => !skip.contains(k)).toList();
    if (cols.isEmpty) return;
    await db.customUpdate(
      'UPDATE ${e.tbl} SET ${cols.map((c) => '"$c" = ?').join(', ')}, updated_at = ?, updated_by = ? WHERE id = ?',
      variables: [
        for (final c in cols) _variable(before[c]),
        Variable<int>(stamp),
        Variable<String>(repo.deviceId),
        Variable<String>(e.rowId),
      ],
      updates: {_table(e.tbl)},
    );
  }

  TableInfo _table(String name) => db.allTables.firstWhere((t) => t.actualTableName == name);

  static Variable _variable(Object? v) {
    if (v == null) return const Variable<Object>(null);
    if (v is int) return Variable<int>(v);
    if (v is double) return Variable<double>(v);
    if (v is bool) return Variable<int>(v ? 1 : 0);
    return Variable<String>('$v');
  }
}
