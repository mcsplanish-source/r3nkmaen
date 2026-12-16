import 'dart:convert';

import 'package:drift/drift.dart';

import '../logic/finance.dart';
import 'closing.dart';
import 'db.dart';
import 'entry_specs.dart';
import 'finance_repo.dart';
import 'repo.dart';
import 'reiten_repo.dart';

/// Präfix der Unterkategorie-Listen der Finanzen („finUnter:Kategorie“).
const finUnterPrefix = 'finUnter:';

/// Kategorie einer Unterkategorie-Liste oder null.
String? finUnterCategory(String listKey) =>
    listKey.startsWith(finUnterPrefix) ? listKey.substring(finUnterPrefix.length) : null;

/// Ein Feld, das einen Begriff einer Auswahlliste als Text speichert.
class ListUse {
  const ListUse(this.table, this.column, {this.where, this.args = const []});
  final String table, column;
  final String? where;
  final List<Object> args;
}

/// Ein JSON-Feld in Einträgen (Tabelle entries) einer Art, das einen Begriff speichert.
class _JsonUse {
  const _JsonUse(this.type, this.key, {this.onlyIf});
  final String type, key;
  /// Nur Einträge, bei denen das JSON-Feld (Schlüssel) diesen Wert hat.
  final (String, String)? onlyIf;
}

/// Pflege der Auswahllisten: Umbenennen und Zusammenführen ziehen in alle bisherigen
/// Einträge mit, Löschen nimmt einen Begriff nur aus der Auswahl (oder hängt die Einträge um).
extension AuswahlPflege on Repo {
  /// Tabellenfelder, die Begriffe der Liste [listKey] speichern.
  List<ListUse> listUses(String listKey) {
    final cat = finUnterCategory(listKey);
    if (cat != null) return [ListUse('bookings', 'subcategory', where: 'category = ?', args: [cat])];
    return [for (final (t, c) in Repo.cascade[listKey] ?? const <(String, String)>[]) ListUse(t, c)];
  }

  List<_JsonUse> _jsonUses(String listKey) {
    final cat = finUnterCategory(listKey);
    if (cat != null) {
      return [
        _JsonUse(recurringType, 'sub', onlyIf: ('category', cat)),
      ];
    }
    return [
      for (final spec in entrySpecs)
        for (final f in spec.fields)
          if (f.kind == FieldKind.choice && f.listKey == listKey) _JsonUse(spec.type, f.key),
      if (listKey == 'konto') ...[
        const _JsonUse(recurringType, 'account'),
        const _JsonUse(recurringType, 'toAccount'),
      ],
      if (listKey == 'finKategorie') const _JsonUse(recurringType, 'category'),
    ];
  }

  /// Wie oft jeder Begriff in bisherigen Einträgen vorkommt (auch Begriffe, die nicht
  /// mehr in der Liste stehen).
  Future<Map<String, int>> usedValues(String listKey) async {
    final out = <String, int>{};
    for (final u in listUses(listKey)) {
      final rows = await db.customSelect(
        'SELECT ${u.column} AS v, COUNT(*) AS n FROM ${u.table} '
        "WHERE deleted = 0 AND ${u.column} IS NOT NULL AND ${u.column} <> ''"
        '${u.where == null ? '' : ' AND (${u.where})'} GROUP BY ${u.column}',
        variables: [for (final a in u.args) Variable(a)],
      ).get();
      for (final r in rows) {
        final v = r.read<String>('v');
        out[v] = (out[v] ?? 0) + r.read<int>('n');
      }
    }
    for (final e in await _jsonRows(listKey)) {
      out[e.$3] = (out[e.$3] ?? 0) + 1;
    }
    final cat = finUnterCategory(listKey);
    if (listKey == 'finKategorie' || cat != null) {
      for (final e in await _entriesOf([budgetType, fixType])) {
        final v = cat == null ? e.title : (e.title == cat ? ((jsonDecode(e.data) as Map)['sub'] ?? '').toString() : '');
        if (v.isNotEmpty) out[v] = (out[v] ?? 0) + 1;
      }
    }
    return out;
  }

  /// Wie viele Einträge mit dem Begriff vor dem Abschlusstag liegen (gesperrt).
  Future<int> lockedUses(String listKey, String value) async {
    final closing = await closingDate();
    if (closing == null) return 0;
    var n = 0;
    for (final u in listUses(listKey)) {
      final dateCol = AppDatabase.lockedTables[u.table];
      if (dateCol == null) continue;
      final r = await db.customSelect(
        'SELECT COUNT(*) AS n FROM ${u.table} WHERE deleted = 0 AND ${u.column} = ? '
        'AND "$dateCol" IS NOT NULL AND "$dateCol" <= ?${u.where == null ? '' : ' AND (${u.where})'}',
        variables: [Variable(value), Variable(closing), for (final a in u.args) Variable(a)],
      ).getSingle();
      n += r.read<int>('n');
    }
    return n;
  }

  Future<List<Entry>> _entriesOf(List<String> types) =>
      (db.select(db.entries)..where((t) => t.type.isIn(types) & t.deleted.equals(false))).get();

  /// (Eintrag, JSON-Schlüssel, Wert) aller JSON-Felder, die Begriffe der Liste speichern.
  Future<List<(Entry, String, String)>> _jsonRows(String listKey) async {
    final uses = _jsonUses(listKey);
    if (uses.isEmpty) return const [];
    final out = <(Entry, String, String)>[];
    for (final e in await _entriesOf(uses.map((u) => u.type).toSet().toList())) {
      final Map d;
      try {
        d = jsonDecode(e.data) as Map;
      } catch (_) {
        continue;
      }
      for (final u in uses.where((u) => u.type == e.type)) {
        if (u.onlyIf != null && (d[u.onlyIf!.$1] ?? '').toString() != u.onlyIf!.$2) continue;
        final v = d[u.key];
        if (v is String && v.isNotEmpty) out.add((e, u.key, v));
      }
    }
    return out;
  }

  /// Ersetzt [from] durch [to] in allen bisherigen Einträgen der Liste [listKey]
  /// (Tabellenfelder, Vorlagen, Budgets, Fixkosten, Kontoeinstellungen, Unterkategorien).
  /// Läuft als Ganzes oder gar nicht. Liegen Einträge vor dem Abschlusstag, nur mit
  /// [includeClosed]; sonst StateError, ohne dass etwas geändert wird.
  Future<void> renameInRecords(String listKey, String from, String to, {bool includeClosed = false}) async {
    final next = to.trim();
    if (next.isEmpty || next == from) return;
    final locked = await lockedUses(listKey, from);
    if (locked > 0 && !includeClosed) {
      throw StateError('Abschlusstag: $locked Einträge liegen vor dem Abschlusstag.');
    }
    Future<void> run() => db.transaction(() => _renameInRecords(listKey, from, next));
    await (locked > 0 ? withLockBypass(run) : run());
  }

  Future<void> _renameInRecords(String listKey, String from, String to) async {
    for (final u in listUses(listKey)) {
      await renameValue(u.table, u.column, from, to, where: u.where, args: u.args);
    }
    // JSON-Felder (Wissen, wiederkehrende Buchungen). Eine Vorlage kann mehrere Felder haben.
    final byEntry = <String, (Entry, Map<String, dynamic>)>{};
    for (final (e, key, v) in await _jsonRows(listKey)) {
      if (v != from) continue;
      final cur = byEntry[e.id] ?? (e, Map<String, dynamic>.from(jsonDecode(e.data) as Map));
      cur.$2[key] = to;
      byEntry[e.id] = cur;
    }
    for (final (e, d) in byEntry.values) {
      await saveEntry(id: e.id, type: e.type, title: e.title, data: jsonEncode(d), flag: e.flag);
    }
    final cat = finUnterCategory(listKey);
    if (listKey == 'finKategorie') {
      await _renameCategoryExtras(from, to);
    } else if (cat != null) {
      await _renameFix(cat, from, cat, to);
    } else if (listKey == 'konto') {
      await _renameAccountSettings(from, to);
    }
  }

  /// Kategorie umbenannt: Budgets, Fixkosten und die Liste ihrer Unterkategorien ziehen mit.
  Future<void> _renameCategoryExtras(String from, String to) async {
    final budgets = await (db.select(db.entries)
          ..where((t) => t.type.equals(budgetType) & t.deleted.equals(false) & t.title.isIn([from, to])))
        .get();
    final hasTarget = budgets.any((b) => b.title == to);
    for (final b in budgets.where((b) => b.title == from)) {
      // Hat das Ziel schon ein Budget, gilt dieses weiter.
      if (hasTarget) {
        await softDelete(db.entries, b.id);
      } else {
        await saveEntry(id: b.id, type: b.type, title: to, data: b.data, flag: b.flag);
      }
    }
    for (final f in await _fixRows(from)) {
      await _renameFix(from, ((jsonDecode(f.data) as Map)['sub'] ?? '').toString(), to, null);
    }
    await _moveSubList(from, to);
  }

  Future<List<Entry>> _fixRows(String category) => (db.select(db.entries)
        ..where((t) => t.type.equals(fixType) & t.deleted.equals(false) & t.title.equals(category)))
      .get();

  /// Fixkostenzeile (Kategorie, Unterkategorie) auf neue Werte setzen; gibt es das Ziel schon,
  /// fällt die alte Zeile weg. [toSub] null: Unterkategorie bleibt.
  Future<void> _renameFix(String cat, String sub, String toCat, String? toSub) async {
    final target = toSub ?? sub;
    final existing = await _fixRows(toCat);
    for (final f in await _fixRows(cat)) {
      final d = Map<String, dynamic>.from(jsonDecode(f.data) as Map);
      if ((d['sub'] ?? '').toString() != sub) continue;
      if (existing.any((x) => x.id != f.id && ((jsonDecode(x.data) as Map)['sub'] ?? '').toString() == target)) {
        await softDelete(db.entries, f.id);
      } else {
        d['sub'] = target;
        await saveEntry(id: f.id, type: fixType, title: toCat, data: jsonEncode(d), flag: f.flag);
      }
    }
  }

  /// Die Unterkategorie-Liste einer Kategorie zieht zur neuen Kategorie (gleiche Namen werden zusammengeführt).
  Future<void> _moveSubList(String from, String to) async {
    final subs = await (db.select(db.choices)
          ..where((t) => t.listKey.equals('$finUnterPrefix$from') & t.deleted.equals(false)))
        .get();
    final have = {for (final c in await _choicesOf('$finUnterPrefix$to')) c.label.toLowerCase()};
    for (final c in subs) {
      final s = await stamp();
      final dup = have.contains(c.label.toLowerCase());
      await (db.update(db.choices)..where((t) => t.id.equals(c.id))).write(ChoicesCompanion(
          listKey: dup ? const Value.absent() : Value('$finUnterPrefix$to'),
          deleted: dup ? const Value(true) : const Value.absent(),
          updatedAt: Value(s), updatedBy: Value(deviceId)));
      have.add(c.label.toLowerCase());
    }
  }

  Future<List<Choice>> _choicesOf(String listKey) =>
      (db.select(db.choices)..where((t) => t.listKey.equals(listKey) & t.deleted.equals(false))).get();

  /// Konto umbenannt: Startsaldo, Abstimmung und „ausgenommen“ ziehen mit. Beim Zusammenführen
  /// mit einem bestehenden Konto werden die Startsalden addiert, sonst gilt das Zielkonto.
  Future<void> _renameAccountSettings(String from, String to) async {
    final set = {
      for (final r in await (db.select(db.appSettings)..where((t) => t.deleted.equals(false))).get()) r.id: r.value
    };
    final merge = (await _choicesOf('konto')).any((c) => c.label == to);
    final sb = double.tryParse(set['startsaldo:$from'] ?? '');
    if (sb != null && sb != 0) {
      final cur = merge ? (double.tryParse(set['startsaldo:$to'] ?? '') ?? 0) : 0;
      await setSetting('startsaldo:$to', (cur + sb).toString());
      await setSetting('startsaldo:$from', '0');
    }
    final ab = set[FinRules.kReconciled(from)];
    if (ab != null && ab.isNotEmpty) {
      if (!merge) await setSetting(FinRules.kReconciled(to), ab);
      await setSetting(FinRules.kReconciled(from), '');
    }
    if (set[FinRules.kExcluded(from)] == '1') {
      if (!merge) await setSetting(FinRules.kExcluded(to), '1');
      await setSetting(FinRules.kExcluded(from), '0');
    }
  }

  /// Eintrag der Auswahlliste umbenennen. Alle bisherigen Einträge ziehen mit. Gibt es den
  /// neuen Namen in der Liste schon, werden beide zusammengeführt.
  Future<void> renameChoice(String id, String label, {bool includeClosed = false}) async {
    final old = await (db.select(db.choices)..where((t) => t.id.equals(id))).getSingleOrNull();
    final next = label.trim();
    if (old == null || next.isEmpty || next == old.label) return;
    final same = (await _choicesOf(old.listKey)).where((c) => c.id != id && c.label == next);
    await renameInRecords(old.listKey, old.label, next, includeClosed: includeClosed);
    final s = await stamp();
    await (db.update(db.choices)..where((t) => t.id.equals(id))).write(ChoicesCompanion(
        label: same.isEmpty ? Value(next) : const Value.absent(),
        deleted: same.isEmpty ? const Value.absent() : const Value(true),
        updatedAt: Value(s), updatedBy: Value(deviceId)));
  }

  /// Eintrag löschen. Ohne [moveTo] verschwindet er nur aus der Auswahl; bisherige Einträge
  /// behalten ihren Namen. Mit [moveTo] bekommen alle bisherigen Einträge diesen Namen.
  Future<void> deleteChoiceTo(String id, {String? moveTo, bool includeClosed = false}) async {
    final c = await (db.select(db.choices)..where((t) => t.id.equals(id))).getSingleOrNull();
    if (c == null) return;
    if (moveTo != null && moveTo.trim().isNotEmpty && moveTo.trim() != c.label) {
      await renameInRecords(c.listKey, c.label, moveTo.trim(), includeClosed: includeClosed);
      if (!(await _choicesOf(c.listKey)).any((x) => x.label == moveTo.trim())) {
        await addChoice(c.listKey, moveTo.trim());
      }
    }
    await deleteChoice(id);
  }

  /// Wie viele Einträge vor dem Abschlusstag betrifft das Verschieben einer Unterkategorie?
  Future<int> lockedSubUses(String category, String sub) => lockedUses('$finUnterPrefix$category', sub);

  /// Unterkategorie [sub] von [fromCat] in die Kategorie [toCat] verschieben (als [toSub],
  /// sonst gleicher Name): Buchungen, wiederkehrende Buchungen und Fixkosten ziehen mit.
  Future<void> moveSubcategory(String fromCat, String sub, String toCat, {String? toSub, bool includeClosed = false}) async {
    final target = (toSub ?? sub).trim();
    if (target.isEmpty || (fromCat == toCat && target == sub)) return;
    final locked = await lockedSubUses(fromCat, sub);
    if (locked > 0 && !includeClosed) {
      throw StateError('Abschlusstag: $locked Einträge liegen vor dem Abschlusstag.');
    }
    Future<void> run() => db.transaction(() async {
          final s = await stamp();
          await db.customUpdate(
            'UPDATE bookings SET category = ?, subcategory = ?, updated_at = ?, updated_by = ?, '
            "created_at = CASE WHEN source = 'wiederkehrend' AND created_at = updated_at THEN ? ELSE created_at END "
            'WHERE deleted = 0 AND category = ? AND subcategory = ?',
            variables: [Variable(toCat), Variable(target), Variable(s), Variable(deviceId), Variable(s), Variable(fromCat), Variable(sub)],
            updates: {db.bookings},
            updateKind: UpdateKind.update,
          );
          for (final e in await _entriesOf([recurringType])) {
            final d = Map<String, dynamic>.from(jsonDecode(e.data) as Map);
            if (d['category'] != fromCat || d['sub'] != sub) continue;
            d['category'] = toCat;
            d['sub'] = target;
            await saveEntry(id: e.id, type: e.type, title: e.title, data: jsonEncode(d), flag: e.flag);
          }
          await _renameFix(fromCat, sub, toCat, target);
          await addChoice('$finUnterPrefix$toCat', target);
          for (final c in (await _choicesOf('$finUnterPrefix$fromCat')).where((c) => c.label == sub)) {
            await deleteChoice(c.id);
          }
        });
    await (locked > 0 ? withLockBypass(run) : run());
  }
}
