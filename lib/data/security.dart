import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

/// Kleine Kryptohelfer für Passwortschutz und Datenbankschlüssel.
///
/// Aufbau: Die Datenbank wird mit einem zufälligen Hauptschlüssel (256 Bit)
/// verschlüsselt. Der Hauptschlüssel selbst ist doppelt zugänglich:
///  * über das Passwort (PBKDF2-HMAC-SHA256, Datei `schutz.json`),
///  * über den Wiederherstellungsschlüssel (= der Hauptschlüssel, zum Aufschreiben).
class Security {
  /// Wiederholungen der Passwort-Ableitung. In Tests niedriger setzen.
  static int iterations = 150000;

  static final _rnd = Random.secure();

  static Uint8List randomBytes(int n) =>
      Uint8List.fromList(List<int>.generate(n, (_) => _rnd.nextInt(256)));

  static String hex(List<int> b) => b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

  static Uint8List fromHex(String s) {
    final out = Uint8List(s.length ~/ 2);
    for (var i = 0; i < out.length; i++) {
      out[i] = int.parse(s.substring(i * 2, i * 2 + 2), radix: 16);
    }
    return out;
  }

  static bool sameBytes(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var d = 0;
    for (var i = 0; i < a.length; i++) {
      d |= a[i] ^ b[i];
    }
    return d == 0;
  }

  /// Wiederherstellungsschlüssel zum Aufschreiben: 8 Gruppen zu je 8 Zeichen.
  static String recoveryText(Uint8List master) {
    final h = hex(master).toUpperCase();
    return [for (var i = 0; i < 64; i += 8) h.substring(i, i + 8)].join('-');
  }

  /// Liest einen eingegebenen Wiederherstellungsschlüssel (Striche, Leerzeichen
  /// und Groß-/Kleinschreibung egal). Null, wenn er nicht passt.
  static Uint8List? parseRecovery(String text) {
    final h = text.replaceAll(RegExp(r'[\s\-]'), '').toLowerCase();
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(h)) return null;
    return fromHex(h);
  }

  static Uint8List pbkdf2(List<int> password, List<int> salt, int iter) {
    final mac = Hmac(sha256, password);
    var u = mac.convert([...salt, 0, 0, 0, 1]).bytes;
    final t = List<int>.from(u);
    for (var i = 1; i < iter; i++) {
      u = mac.convert(u).bytes;
      for (var j = 0; j < t.length; j++) {
        t[j] ^= u[j];
      }
    }
    return Uint8List.fromList(t);
  }

  static Future<Uint8List> _derive(String password, Uint8List salt, int iter) {
    final pw = utf8.encode(password);
    return Isolate.run(() => pbkdf2(pw, salt, iter));
  }

  static Future<Uint8List> deriveAsync(String password, Uint8List salt, int iter) => _derive(password, salt, iter);

  static (Uint8List pad, Uint8List mac) _subkeys(Uint8List dk) => (
        Uint8List.fromList(Hmac(sha256, dk).convert(utf8.encode('pad')).bytes),
        Uint8List.fromList(Hmac(sha256, dk).convert(utf8.encode('mac')).bytes),
      );

  /// Verpackt den Hauptschlüssel mit dem Passwort (für die Datei `schutz.json`).
  static Future<Map<String, Object?>> wrap(Uint8List master, String password, {Map<String, Object?>? keep}) async {
    final salt = randomBytes(16);
    final iter = iterations;
    final (pad, mac) = _subkeys(await _derive(password, salt, iter));
    final wrapped = Uint8List(32);
    for (var i = 0; i < 32; i++) {
      wrapped[i] = master[i] ^ pad[i];
    }
    return {
      ...?keep,
      'v': 1,
      'salt': hex(salt),
      'iter': iter,
      'wrapped': hex(wrapped),
      'check': hex(Hmac(sha256, mac).convert(master).bytes),
    };
  }

  /// Hauptschlüssel zurückgewinnen; null bei falschem Passwort.
  static Future<Uint8List?> unwrap(Map<String, Object?> file, String password) async {
    final (pad, mac) = _subkeys(await _derive(
        password, fromHex(file['salt']! as String), file['iter']! as int));
    final wrapped = fromHex(file['wrapped']! as String);
    final master = Uint8List(32);
    for (var i = 0; i < 32; i++) {
      master[i] = wrapped[i] ^ pad[i];
    }
    final check = Hmac(sha256, mac).convert(master).bytes;
    return sameBytes(check, fromHex(file['check']! as String)) ? master : null;
  }

  /// SQL zum Setzen des Schlüssels (roher 256-Bit-Schlüssel, keine weitere Ableitung).
  static String keyPragma(Uint8List key, {String name = 'key'}) => 'PRAGMA $name = "x\'${hex(key)}\'"';

  /// Lässt sich die Datei mit diesem Schlüssel (null = ohne) als Datenbank lesen?
  static bool canOpen(String path, Uint8List? key) {
    if (!File(path).existsSync()) return false;
    sql.Database? d;
    try {
      d = sql.sqlite3.open(path, mode: sql.OpenMode.readOnly);
      if (key != null) d.execute(keyPragma(key));
      d.select('SELECT count(*) FROM sqlite_master');
      return true;
    } catch (_) {
      return false;
    } finally {
      d?.close();
    }
  }

  /// Stellt eine (geschlossene) Datenbankdatei auf einen anderen Schlüssel um.
  /// [from] / [to] null = unverschlüsselt.
  static void rekeyFile(String path, {Uint8List? from, Uint8List? to}) {
    final d = sql.sqlite3.open(path);
    try {
      if (from != null) d.execute(keyPragma(from));
      d.select('SELECT count(*) FROM sqlite_master');
      d.execute(to == null ? "PRAGMA rekey = ''" : keyPragma(to, name: 'rekey'));
    } finally {
      d.close();
    }
  }
}

/// Verschlüsselte Hülle für Abgleich-Dateien: Verschlüsseln-dann-Prüfen
/// (HMAC-SHA256 im Zählermodus als Strom-Verschlüsselung, HMAC über alles).
///
/// Aufbau: "EAENC1" | Art (1 = Passwort, 2 = fester Schlüssel) | Salt (16) |
/// Nonce (16) | Chiffretext | Prüfwert (32).
class Envelope {
  static const _magic = [0x45, 0x41, 0x45, 0x4e, 0x43, 0x31];
  static const _passwordMode = 1, _rawMode = 2;

  static bool isSealed(List<int> data) {
    if (data.length < _magic.length) return false;
    for (var i = 0; i < _magic.length; i++) {
      if (data[i] != _magic[i]) return false;
    }
    return true;
  }

  static Future<Uint8List> _base(Uint8List salt, {String? password, Uint8List? rawKey}) {
    if (rawKey != null) return Future.value(rawKey);
    return Security.deriveAsync(password!, salt, Security.iterations);
  }

  static Uint8List _stream(Uint8List encKey, Uint8List nonce, int length) {
    final out = Uint8List(length);
    final mac = Hmac(sha256, encKey);
    var pos = 0, counter = 0;
    while (pos < length) {
      final block = mac.convert([...nonce, counter >> 24 & 255, counter >> 16 & 255, counter >> 8 & 255, counter & 255]).bytes;
      for (var i = 0; i < block.length && pos < length; i++) {
        out[pos++] = block[i];
      }
      counter++;
    }
    return out;
  }

  static (Uint8List, Uint8List) _keys(Uint8List base) => (
        Uint8List.fromList(Hmac(sha256, base).convert(utf8.encode('enc')).bytes),
        Uint8List.fromList(Hmac(sha256, base).convert(utf8.encode('mac')).bytes),
      );

  static Future<Uint8List> seal(Uint8List plain, {String? password, Uint8List? rawKey}) async {
    assert((password == null) != (rawKey == null));
    final salt = Security.randomBytes(16), nonce = Security.randomBytes(16);
    final (enc, mac) = _keys(await _base(salt, password: password, rawKey: rawKey));
    final ks = _stream(enc, nonce, plain.length);
    final cipher = Uint8List(plain.length);
    for (var i = 0; i < plain.length; i++) {
      cipher[i] = plain[i] ^ ks[i];
    }
    final head = [..._magic, rawKey != null ? _rawMode : _passwordMode, ...salt, ...nonce];
    final tag = Hmac(sha256, mac).convert([...head, ...cipher]).bytes;
    return Uint8List.fromList([...head, ...cipher, ...tag]);
  }

  /// Entschlüsselt; null bei falschem Passwort/Schlüssel oder veränderter Datei.
  static Future<Uint8List?> open(Uint8List data, {String? password, Uint8List? rawKey}) async {
    const headLen = 6 + 1 + 16 + 16;
    if (!isSealed(data) || data.length < headLen + 32) return null;
    final mode = data[6];
    if (mode == _rawMode ? rawKey == null : password == null) return null;
    final salt = Uint8List.fromList(data.sublist(7, 23));
    final nonce = Uint8List.fromList(data.sublist(23, 39));
    final (enc, mac) = _keys(await _base(salt, password: mode == _passwordMode ? password : null, rawKey: mode == _rawMode ? rawKey : null));
    final cipher = data.sublist(headLen, data.length - 32);
    final tag = Hmac(sha256, mac).convert(data.sublist(0, data.length - 32)).bytes;
    if (!Security.sameBytes(tag, data.sublist(data.length - 32))) return null;
    final ks = _stream(enc, nonce, cipher.length);
    final plain = Uint8List(cipher.length);
    for (var i = 0; i < cipher.length; i++) {
      plain[i] = cipher[i] ^ ks[i];
    }
    return plain;
  }
}
