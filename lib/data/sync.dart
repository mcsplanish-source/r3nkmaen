import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';

import 'db.dart';
import 'security.dart';
import 'closing.dart';
import 'repo.dart';

/// Abgleich zwischen Geräten über eine Datei (später auch über WLAN).
///
/// Jede abgleichbare Zeile trägt Kennung, Änderungszeitpunkt und Gerät. Eine Datei
/// enthält die Zeilen, die das andere Gerät noch nicht kennt. Beim Einlesen gewinnt
/// die neuere Änderung; wurde dieselbe Zeile auf beiden Geräten unabhängig geändert,
/// wird die unterlegene Fassung in der Konfliktliste aufgehoben.
class SyncService {
  SyncService(this.repo);
  final Repo repo;
  AppDatabase get db => repo.db;

  static const formatName = 'eigene-app-abgleich';
  static const formatVersion = 1;
  static const fileExtension = 'eigenabgleich';

  /// Tabellen, die abgeglichen werden, mit Anzeigenamen.
  static const tableLabels = <String, String>{
    'app_settings': 'Einstellungen',
    'choices': 'Auswahllisten',
    'tasks': 'Aufgaben',
    'horses': 'Pferde',
    'horse_photos': 'Pferdebilder',
    'horse_health': 'Gesundheitstermine',
    'horse_weights': 'Gewichte',
    'rides': 'Reiteinheiten',
    'ride_details': 'Trainingsdetails',
    'horse_days': 'Pferdekalender',
    'calendar_days': 'Tagesnotizen',
    'entries': 'Wissen und Checklisten',
    'bookings': 'Buchungen',
    'booking_receipts': 'Beleg-Fotos',
    'vehicles': 'Fahrzeuge',
    'car_items': 'Fahrzeugkosten',
    'med_bills': 'Arztrechnungen',
    'work_days': 'Arbeitstage',
    'sport_runs': 'Läufe',
    'sport_sets': 'Kraftsätze',
    'sport_other': 'Anderer Sport',
    'sport_metrics': 'Leistungswerte',
    'appointments': 'Termine',
    'cal_categories': 'Terminkategorien',
  };
  static const _syncCols = {
    'id',
    'updated_at',
    'updated_by',
    'deleted',
    'created_at',
    'origin',
  };

  // ------------------------------------------------------------------ Gerätedaten

  Future<String?> _meta(String key) async => (await (db.select(
    db.localMeta,
  )..where((t) => t.key.equals(key))).getSingleOrNull())?.value;

  Future<void> _setMeta(String key, String value) => db
      .into(db.localMeta)
      .insertOnConflictUpdate(
        LocalMetaCompanion.insert(key: key, value: value),
      );

  Future<String> deviceName() async {
    final set = await repo.setting(repo.deviceNameKey);
    if (set != null && set.trim().isNotEmpty) {
      return '${set.trim()} ${repo.deviceId.substring(0, 4)}';
    }
    return '${Platform.isWindows
            ? 'PC'
            : Platform.isAndroid
            ? 'Handy'
            : Platform.operatingSystem} '
        '${repo.deviceId.substring(0, 4)}';
  }

  /// Bekannte andere Geräte mit Zeitpunkt des letzten Abgleichs.
  Future<List<SyncPeer>> peers() async {
    final rows = await (db.select(
      db.localMeta,
    )..where((t) => t.key.like('peer:%'))).get();
    final out = <SyncPeer>[];
    for (final r in rows) {
      try {
        final m = jsonDecode(r.value) as Map<String, dynamic>;
        out.add(
          SyncPeer(
            id: r.key.substring(5),
            name: (m['name'] ?? '?').toString(),
            have: {
              for (final e in (m['have'] as Map? ?? {}).entries)
                e.key.toString(): (e.value as num).toInt(),
            },
            lastReceived: m['lastReceived'] as int?,
            lastSent: m['lastSent'] as int?,
          ),
        );
      } catch (_) {}
    }
    out.sort((a, b) => (b.lastReceived ?? 0).compareTo(a.lastReceived ?? 0));
    return out;
  }

  /// Zeitpunkt (ms) des letzten Abgleichs mit irgendeinem Gerät, null = noch nie.
  Future<int?> lastSyncMs() async {
    final p = await peers();
    final times = [
      for (final x in p) ...[x.lastReceived, x.lastSent],
    ].whereType<int>();
    return times.isEmpty ? null : times.reduce((a, b) => a > b ? a : b);
  }

  /// Was dieses Gerät je Ursprungsgerät schon kennt (höchster Änderungszeitpunkt).
  Future<Map<String, int>> have() async {
    final h = <String, int>{};
    for (final t in tableLabels.keys) {
      final rows = await db
          .customSelect(
            'SELECT updated_by AS d, MAX(updated_at) AS m FROM $t GROUP BY updated_by',
          )
          .get();
      for (final r in rows) {
        final d = r.read<String>('d');
        final m = r.read<int>('m');
        if (m > (h[d] ?? 0)) h[d] = m;
      }
    }
    final seen = await (db.select(
      db.localMeta,
    )..where((t) => t.key.like('seen:%'))).get();
    for (final s in seen) {
      final d = s.key.substring(5);
      final m = int.tryParse(s.value) ?? 0;
      if (m > (h[d] ?? 0)) h[d] = m;
    }
    return h;
  }

  // ------------------------------------------------------------------ Kopplung (WLAN)

  /// Gemeinsamer Schlüssel mit einem gekoppelten Gerät (Base64) oder null.
  Future<String?> pairKey(String peerId) => _meta('pairkey:$peerId');

  Future<void> storePairKey(String peerId, String key) async {
    await _setMeta('pairkey:$peerId', key);
    await _setMeta('pairauth:$peerId', '${DateTime.now().millisecondsSinceEpoch}');
  }

  /// Nach so langer Pause im WLAN-Abgleich wird der angezeigte Code neu abgefragt.
  static const codeValidity = Duration(minutes: 30);

  /// Muss für den Abgleich mit [peerId] wieder der Code eingegeben werden?
  /// Maßgeblich ist der spätere Zeitpunkt von letzter Kopplung und letztem Abgleich.
  Future<bool> codeRequired(String peerId, {DateTime? now}) async {
    var last = int.tryParse(await _meta('pairauth:$peerId') ?? '') ?? 0;
    for (final p in await peers()) {
      if (p.id != peerId) continue;
      for (final t in [p.lastReceived, p.lastSent]) {
        if (t != null && t > last) last = t;
      }
    }
    final n = (now ?? DateTime.now()).millisecondsSinceEpoch;
    return n - last > codeValidity.inMilliseconds;
  }

  Future<void> forgetPair(String peerId) =>
      (db.delete(db.localMeta)..where((t) => t.key.equals('pairkey:$peerId'))).go();

  // ------------------------------------------------------------------ Datei erstellen

  /// Datei mit allen Änderungen, die [peerId] noch nicht kennt. Ohne Angabe
  /// (oder bei unbekanntem Gerät) kommt der gesamte Datenbestand hinein.
  Future<SyncFile> createFile({String? peerId}) async {
    final peers = await this.peers();
    final peer = peerId == null
        ? null
        : peers.where((p) => p.id == peerId).firstOrNull;
    final known = peer?.have ?? const <String, int>{};
    final tables = <String, List<Map<String, Object?>>>{};
    var count = 0;
    for (final t in tableLabels.keys) {
      final rows = await db.customSelect('SELECT * FROM $t').get();
      final list = <Map<String, Object?>>[];
      for (final r in rows) {
        final d = Map<String, Object?>.from(r.data);
        final by = d['updated_by'] as String;
        final at = d['updated_at'] as int;
        if (at > (known[by] ?? 0)) list.add(d);
      }
      if (list.isNotEmpty) tables[t] = list;
      count += list.length;
    }
    final file = SyncFile(
      from: repo.deviceId,
      fromName: await deviceName(),
      createdAt: DateTime.now().millisecondsSinceEpoch,
      schema: db.schemaVersion,
      have: await have(),
      tables: tables,
      rowCount: count,
    );
    return file;
  }

  /// Gepackte Bytes der Datei; merkt sich, dass für [peerId] erstellt wurde.
  Future<Uint8List> encode(SyncFile f, {String? peerId}) async {
    if (peerId != null) {
      final p = (await peers()).where((x) => x.id == peerId).firstOrNull;
      if (p != null) await _storePeer(p.id, p.name, p.have, sentNow: true);
    }
    return Uint8List.fromList(gzip.encode(utf8.encode(jsonEncode(f.toJson()))));
  }

  // ------------------------------------------------------------------ Abgleich-Passwort

  Future<String?> syncPassword() => _meta('sync:password');
  Future<void> setSyncPassword(String? pw) => pw == null
      ? (db.delete(db.localMeta)..where((t) => t.key.equals('sync:password'))).go()
      : _setMeta('sync:password', pw);

  /// Datei für den USB-Stick: mit Abgleich-Passwort verschlüsselt (wenn eines gesetzt ist).
  Future<Uint8List> encodeSealed(SyncFile f, {String? peerId}) async {
    final plain = await encode(f, peerId: peerId);
    final pw = await syncPassword();
    return pw == null ? plain : Envelope.seal(plain, password: pw);
  }

  /// Liest eine Datei (verschlüsselt oder nicht). [password] überschreibt das gespeicherte.
  /// Wirft [SyncPasswordNeeded], wenn die Datei verschlüsselt ist und kein passendes Passwort vorliegt.
  Future<SyncFile> decodeSealed(Uint8List bytes, {String? password, Uint8List? rawKey}) async {
    if (!Envelope.isSealed(bytes)) return decode(bytes);
    final pw = password ?? await syncPassword();
    final plain = await Envelope.open(bytes, password: rawKey == null ? pw : null, rawKey: rawKey);
    if (plain == null) throw SyncPasswordNeeded(wrong: pw != null || rawKey != null);
    return decode(plain);
  }

  String suggestedFileName(SyncFile f) {
    final t = DateTime.fromMillisecondsSinceEpoch(f.createdAt);
    String two(int x) => x.toString().padLeft(2, '0');
    return 'Abgleich-${f.fromName.replaceAll(' ', '-')}-${t.year}-${two(t.month)}-${two(t.day)}_${two(t.hour)}${two(t.minute)}.$fileExtension';
  }

  // ------------------------------------------------------------------ Datei lesen

  /// Liest und prüft eine Datei. Wirft [SyncException] bei Fehlern.
  SyncFile decode(Uint8List bytes) {
    try {
      final text = utf8.decode(gzip.decode(bytes));
      final j = jsonDecode(text) as Map<String, dynamic>;
      if (j['format'] != formatName) {
        throw const SyncException(
          'Das ist keine Abgleich-Datei dieses Programms.',
        );
      }
      if ((j['version'] as int) > formatVersion ||
          (j['schema'] as int) > db.schemaVersion) {
        throw const SyncException(
          'Die Datei stammt von einer neueren Programmversion. '
          'Bitte zuerst dieses Gerät auf die neueste Version bringen.',
        );
      }
      return SyncFile.fromJson(j);
    } on SyncException {
      rethrow;
    } catch (_) {
      throw const SyncException(
        'Die Datei ist beschädigt oder keine Abgleich-Datei.',
      );
    }
  }

  /// Prüft, was passieren würde, ohne etwas zu ändern.
  Future<SyncResult> preview(SyncFile f) => _process(f, apply: false);

  /// Übernimmt die Änderungen.
  Future<SyncResult> apply(SyncFile f) => _process(f, apply: true);

  Future<SyncResult> _process(SyncFile f, {required bool apply}) async {
    if (f.from == repo.deviceId) {
      throw const SyncException('Diese Datei stammt von diesem Gerät selbst.');
    }
    final result = SyncResult(peerName: f.fromName);
    final ours = await have();
    final maxSeen = <String, int>{};
    var maxStamp = 0;

    Future<void> run() async {
      for (final entry in f.tables.entries) {
        final t = entry.key;
        if (!tableLabels.containsKey(t)) continue;
        final cols = (await db.customSelect('PRAGMA table_info($t)').get())
            .map((r) => r.read<String>('name'))
            .toSet();
        final counts = result.byTable.putIfAbsent(t, SyncCount.new);
        for (final r in entry.value) {
          final rid = r['id'] as String;
          final ru = r['updated_at'] as int;
          final rb = r['updated_by'] as String;
          if (ru > (maxSeen[rb] ?? 0)) maxSeen[rb] = ru;
          if (ru > maxStamp) maxStamp = ru;
          final lrows = await db
              .customSelect(
                'SELECT * FROM $t WHERE id = ?',
                variables: [Variable<String>(rid)],
              )
              .get();
          if (lrows.isEmpty) {
            counts.added++;
            if (apply) await _write(t, cols, r);
            continue;
          }
          final l = lrows.first.data;
          final lu = l['updated_at'] as int;
          final lb = l['updated_by'] as String;
          if (lu == ru && lb == rb) {
            counts.same++;
            continue;
          }
          final remoteWins = ru > lu || (ru == lu && rb.compareTo(lb) > 0);
          final differs = _differs(l, r);
          if (remoteWins) {
            final localKnownToSender = (f.have[lb] ?? 0) >= lu;
            if (!localKnownToSender && differs) {
              counts.conflicts++;
              if (apply) await _storeConflict(t, rid, l);
            }
            counts.changed++;
            if (apply) await _write(t, cols, r);
          } else {
            final remoteKnownToUs = (ours[rb] ?? 0) >= ru;
            if (!remoteKnownToUs && differs) {
              counts.conflicts++;
              if (apply) await _storeConflict(t, rid, r);
            } else {
              counts.same++;
            }
            counts.kept++;
          }
        }
      }
    }

    if (apply) {
      await db.transaction(run);
      repo.clock.observe(maxStamp);
      await repo.persistClock();
      for (final e in maxSeen.entries) {
        final cur = int.tryParse(await _meta('seen:${e.key}') ?? '') ?? 0;
        if (e.value > cur) await _setMeta('seen:${e.key}', '${e.value}');
      }
      await _storePeer(f.from, f.fromName, f.have, receivedNow: true);
    } else {
      await run();
    }
    return result;
  }

  bool _differs(Map<String, Object?> a, Map<String, Object?> b) {
    for (final k in a.keys) {
      if (_syncCols.contains(k)) continue;
      if (!b.containsKey(k)) continue;
      final x = a[k], y = b[k];
      if (x == y) continue;
      if (x is num && y is num && x == y) continue;
      return true;
    }
    return false;
  }

  Future<void> _write(
    String t,
    Set<String> cols,
    Map<String, Object?> r,
  ) async {
    final use = [
      for (final k in r.keys)
        if (cols.contains(k)) k,
    ];
    final table = db.allTables.firstWhere((x) => x.actualTableName == t);
    await repo.withLockBypass(() => db.customInsert(
          'INSERT OR REPLACE INTO $t (${use.map((k) => '"$k"').join(', ')}) VALUES (${List.filled(use.length, '?').join(', ')})',
          variables: [for (final k in use) Variable<Object>(r[k])],
          updates: {table},
        ));
  }

  Future<void> _storeConflict(
    String t,
    String rowId,
    Map<String, Object?> loser,
  ) async {
    final stamp = loser['updated_at'] as int;
    final by = loser['updated_by'] as String;
    final dup =
        await (db.select(db.conflicts)..where(
              (c) =>
                  c.tbl.equals(t) &
                  c.rowId.equals(rowId) &
                  c.loserStamp.equals(stamp) &
                  c.loserBy.equals(by),
            ))
            .get();
    if (dup.isNotEmpty) return;
    await db
        .into(db.conflicts)
        .insert(
          ConflictsCompanion.insert(
            tbl: t,
            rowId: rowId,
            loser: jsonEncode(loser),
            loserStamp: stamp,
            loserBy: by,
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
  }

  Future<void> _storePeer(
    String id,
    String name,
    Map<String, int> haveMap, {
    bool receivedNow = false,
    bool sentNow = false,
  }) async {
    final old = (await peers()).where((p) => p.id == id).firstOrNull;
    final now = DateTime.now().millisecondsSinceEpoch;
    await _setMeta(
      'peer:$id',
      jsonEncode({
        'name': name,
        'have': haveMap,
        'lastReceived': receivedNow ? now : old?.lastReceived,
        'lastSent': sentNow ? now : old?.lastSent,
      }),
    );
  }

  // ------------------------------------------------------------------ Konfliktliste

  Stream<List<Conflict>> watchConflicts() =>
      (db.select(db.conflicts)
            ..where((c) => c.resolved.equals(false))
            ..orderBy([(c) => OrderingTerm.desc(c.createdAt)]))
          .watch();

  /// Aktuelle Fassung der Zeile (Karte) oder null.
  Future<Map<String, Object?>?> currentRow(Conflict c) async {
    final r = await db
        .customSelect(
          'SELECT * FROM ${c.tbl} WHERE id = ?',
          variables: [Variable<String>(c.rowId)],
        )
        .get();
    return r.isEmpty ? null : r.first.data;
  }

  /// Älteres/unterlegenes Fassung wieder gültig machen (als neue Änderung dieses Geräts).
  Future<void> restore(Conflict c) async {
    final loser = jsonDecode(c.loser) as Map<String, dynamic>;
    final stamp = await repo.stamp();
    final cols = (await db.customSelect('PRAGMA table_info(${c.tbl})').get())
        .map((r) => r.read<String>('name'))
        .toSet();
    final row = <String, Object?>{
      ...loser,
      'updated_at': stamp,
      'updated_by': repo.deviceId,
    };
    await _write(c.tbl, cols, row);
    await (db.update(db.conflicts)..where((x) => x.id.equals(c.id))).write(
      const ConflictsCompanion(resolved: Value(true)),
    );
  }

  Future<void> dismiss(Conflict c) =>
      (db.update(db.conflicts)..where((x) => x.id.equals(c.id))).write(
        const ConflictsCompanion(resolved: Value(true)),
      );

  /// Spalten, die sich zwischen aktueller und anderer Fassung unterscheiden.
  static List<(String, Object?, Object?)> diff(
    Map<String, Object?>? current,
    Map<String, Object?> other,
  ) {
    final out = <(String, Object?, Object?)>[];
    for (final k in other.keys) {
      if (_syncCols.contains(k)) {
        if (k != 'deleted') continue;
      }
      final a = current?[k], b = other[k];
      if (a != b) out.add((k, a, b));
    }
    return out;
  }
}

/// Die Datei ist verschlüsselt, und das Abgleich-Passwort fehlt oder passt nicht.
class SyncPasswordNeeded extends SyncException {
  const SyncPasswordNeeded({this.wrong = false})
      : super(wrong
            ? 'Das Abgleich-Passwort passt nicht zu dieser Datei.'
            : 'Diese Datei ist verschlüsselt. Bitte das Abgleich-Passwort eingeben.');
  final bool wrong;
}

class SyncException implements Exception {
  const SyncException(this.message);
  final String message;
  @override
  String toString() => message;
}

class SyncPeer {
  SyncPeer({
    required this.id,
    required this.name,
    required this.have,
    this.lastReceived,
    this.lastSent,
  });
  final String id;
  final String name;
  final Map<String, int> have;
  final int? lastReceived;
  final int? lastSent;
}

class SyncCount {
  int added = 0, changed = 0, kept = 0, same = 0, conflicts = 0;
}

class SyncResult {
  SyncResult({required this.peerName});
  final String peerName;
  final byTable = <String, SyncCount>{};
  int get added => byTable.values.fold(0, (s, c) => s + c.added);
  int get changed => byTable.values.fold(0, (s, c) => s + c.changed);
  int get conflicts => byTable.values.fold(0, (s, c) => s + c.conflicts);
  int get same => byTable.values.fold(0, (s, c) => s + c.same);
  bool get nothingToDo => added == 0 && changed == 0 && conflicts == 0;
}

class SyncFile {
  SyncFile({
    required this.from,
    required this.fromName,
    required this.createdAt,
    required this.schema,
    required this.have,
    required this.tables,
    this.rowCount = 0,
  });
  final String from;
  final String fromName;
  final int createdAt;
  final int schema;
  final Map<String, int> have;
  final Map<String, List<Map<String, Object?>>> tables;
  final int rowCount;

  Map<String, Object?> toJson() => {
    'format': SyncService.formatName,
    'version': SyncService.formatVersion,
    'schema': schema,
    'from': from,
    'fromName': fromName,
    'createdAt': createdAt,
    'have': have,
    'tables': tables,
  };

  factory SyncFile.fromJson(Map<String, dynamic> j) {
    final tables = <String, List<Map<String, Object?>>>{};
    var n = 0;
    for (final e in (j['tables'] as Map<String, dynamic>).entries) {
      final list = [
        for (final r in e.value as List) Map<String, Object?>.from(r as Map),
      ];
      tables[e.key] = list;
      n += list.length;
    }
    return SyncFile(
      from: j['from'] as String,
      fromName: (j['fromName'] ?? '?').toString(),
      createdAt: j['createdAt'] as int,
      schema: j['schema'] as int,
      have: {
        for (final e in (j['have'] as Map).entries)
          e.key.toString(): (e.value as num).toInt(),
      },
      tables: tables,
      rowCount: n,
    );
  }
}
