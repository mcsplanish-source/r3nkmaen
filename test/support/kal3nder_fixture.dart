import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:sqlite3/sqlite3.dart';

/// Baut eine Kal3nder-Sicherung (.skbak) mit erfundenen Daten für Tests.
/// Aufbau wie in Kal3nder: Kennung, Länge der Schlüsseldatei, Schlüsseldatei (JSON), verschlüsselte Datenbank.
class Kal3nderFixture {
  Kal3nderFixture(this.bytes, this.dataKey);
  final Uint8List bytes;
  final Uint8List dataKey;

  static const passwort = 'Testpasswort-123';
  static const wiederherstellung = 'ABCDE-FGHJK-LMNPQ-RSTUV';

  static Future<Map<String, Object?>> _wrap(Uint8List dataKey, String secret) async {
    final rnd = Random(7);
    final salt = Uint8List.fromList(List.generate(16, (_) => rnd.nextInt(256)));
    // Wenig Speicher, damit der Test schnell ist; die Werte stehen in der Datei und werden beim Lesen benutzt.
    final kek = await Argon2id(parallelism: 1, memory: 64, iterations: 1, hashLength: 32)
        .deriveKey(secretKey: SecretKey(utf8.encode(secret)), nonce: salt);
    final box = await AesGcm.with256bits().encrypt(dataKey, secretKey: kek);
    return {
      'kdf': 'argon2id',
      'memoryKiB': 64,
      'iterations': 1,
      'parallelism': 1,
      'salt': base64Encode(salt),
      'nonce': base64Encode(box.nonce),
      'cipherText': base64Encode(box.cipherText),
      'mac': base64Encode(box.mac.bytes),
    };
  }

  static Future<Kal3nderFixture> bauen({bool mitGeloeschtem = true}) async {
    final dataKey = Uint8List.fromList(List.generate(32, (i) => (i * 7 + 3) % 256));
    final dir = Directory.systemTemp.createTempSync('kal_fixture');
    final file = File('${dir.path}/k.db');
    final db = sqlite3.open(file.path);
    final hex = dataKey.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    db.execute("PRAGMA hexkey = '$hex';");
    db.execute('''
      CREATE TABLE categories (id TEXT PRIMARY KEY, name TEXT NOT NULL, color INTEGER NOT NULL,
        in_stats INTEGER NOT NULL DEFAULT 1, sort INTEGER NOT NULL DEFAULT 0, updated_at INTEGER NOT NULL, deleted INTEGER NOT NULL DEFAULT 0);
      CREATE TABLE appointments (id TEXT PRIMARY KEY, title TEXT NOT NULL, start_at TEXT NOT NULL, end_at TEXT NOT NULL,
        all_day INTEGER NOT NULL DEFAULT 0, category_id TEXT, location TEXT NOT NULL DEFAULT '', note TEXT NOT NULL DEFAULT '',
        recurrence TEXT, exdates TEXT, updated_at INTEGER NOT NULL, deleted INTEGER NOT NULL DEFAULT 0);
      CREATE TABLE shift_exceptions (id TEXT PRIMARY KEY, day TEXT NOT NULL, updated_at INTEGER NOT NULL, deleted INTEGER NOT NULL DEFAULT 0);
      CREATE TABLE vacation_plans (id TEXT PRIMARY KEY, from_day TEXT NOT NULL, to_day TEXT NOT NULL, updated_at INTEGER NOT NULL, deleted INTEGER NOT NULL DEFAULT 0);
      CREATE TABLE time_entries (id TEXT PRIMARY KEY, day TEXT NOT NULL, updated_at INTEGER NOT NULL, deleted INTEGER NOT NULL DEFAULT 0);
      CREATE TABLE day_rules (id TEXT PRIMARY KEY, updated_at INTEGER NOT NULL, deleted INTEGER NOT NULL DEFAULT 0);
      INSERT INTO categories VALUES ('c-priv', 'Privat', ${0xFF43A047}, 1, 0, 5, 0);
      INSERT INTO categories VALUES ('c-neu', 'Garten', ${0xFF7CB342}, 0, 1, 5, 0);
      INSERT INTO categories VALUES ('c-weg', 'Alt', ${0xFF757575}, 1, 2, 5, 1);
      INSERT INTO appointments VALUES ('a-1', 'Probe', '2027-03-12T09:30:00.000', '2027-03-12T10:30:00.000', 0, 'c-priv', 'Raum 1', 'Notiz', NULL, NULL, 5, 0);
      INSERT INTO appointments VALUES ('a-2', 'Wochentreff', '2027-03-01T18:00:00.000', '2027-03-01T19:00:00.000', 0, 'c-neu', '', '',
        '{"freq":"weekly","interval":1,"weekdays":[],"until":"2027-03-29"}', '["2027-03-08"]', 5, 0);
      INSERT INTO appointments VALUES ('a-3', 'Ausflug', '2027-03-20T00:00:00.000', '2027-03-22T00:00:00.000', 1, NULL, '', '', NULL, NULL, 5, 0);
      INSERT INTO shift_exceptions VALUES ('s-1', '2027-03-05', 5, 0);
      INSERT INTO vacation_plans VALUES ('v-1', '2027-07-01', '2027-07-14', 5, 0);
      INSERT INTO time_entries VALUES ('t-1', '2027-03-05', 5, 0);
      INSERT INTO time_entries VALUES ('t-2', '2027-03-06', 5, 0);
    ''');
    if (mitGeloeschtem) {
      db.execute("INSERT INTO appointments VALUES ('a-x', 'Gelöscht', '2027-04-01T10:00:00.000', '2027-04-01T11:00:00.000', 0, NULL, '', '', NULL, NULL, 5, 1);");
    }
    db.close();
    final dbBytes = file.readAsBytesSync();
    dir.deleteSync(recursive: true);
    final keyJson = utf8.encode(jsonEncode({
      'format': 'schichtkalender-key',
      'version': 1,
      'password': await _wrap(dataKey, passwort),
      'recovery': await _wrap(dataKey, wiederherstellung.replaceAll('-', '')),
    }));
    final out = BytesBuilder(copy: false)
      ..add(utf8.encode('SKBAK1\n'))
      ..add((ByteData(4)..setUint32(0, keyJson.length)).buffer.asUint8List())
      ..add(keyJson)
      ..add(dbBytes);
    return Kal3nderFixture(out.toBytes(), dataKey);
  }
}
