import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'security.dart';
import 'sync.dart';

/// Abgleich im WLAN (Heimnetz). Ein Gerät „bietet an“ (Server), das andere sucht
/// und gleicht ab (Client). Gekoppelt wird einmalig mit einem 6-stelligen Code;
/// danach erkennen sich die Geräte an einem gemeinsamen Schlüssel.
/// Die Verbindung bleibt im lokalen Netz. Die Daten werden mit dem Schlüssel
/// beglaubigt (gegen Fremde im Netz), aber nicht verschlüsselt.
const lanPort = 48731;
const lanDiscoveryPort = 48732;
const _searchMagic = 'EIGENE-APP-SUCHE';

class LanDevice {
  LanDevice({required this.id, required this.name, required this.host, required this.port});
  final String id;
  final String name;
  final String host;
  final int port;
}

class LanException implements Exception {
  const LanException(this.message, {this.needsPairing = false});
  final String message;
  final bool needsPairing;
  @override
  String toString() => message;
}

String _hex(List<int> b) => b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
String _mac(List<int> key, String text) => _hex(Hmac(sha256, key).convert(utf8.encode(text)).bytes);
String _bodyAuth(List<int> key, int time, List<int> body) =>
    _mac(key, '$time.${sha256.convert(body).toString()}');
String _random(int n) {
  final r = Random.secure();
  return base64Url.encode(List<int>.generate(n, (_) => r.nextInt(256)));
}

bool _same(String a, String b) {
  if (a.length != b.length) return false;
  var d = 0;
  for (var i = 0; i < a.length; i++) {
    d |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
  }
  return d == 0;
}

/// Eigene IPv4-Adressen im Netz (für die Anzeige).
Future<List<String>> localAddresses() async {
  final out = <String>[];
  try {
    for (final i in await NetworkInterface.list(type: InternetAddressType.IPv4)) {
      for (final a in i.addresses) {
        if (!a.isLoopback) out.add(a.address);
      }
    }
  } catch (_) {}
  return out;
}

// ===================================================================== Anbieter

class LanSyncServer {
  LanSyncServer(this.sync, {this.beforeApply});
  final SyncService sync;

  /// Wird vor dem Übernehmen aufgerufen (Sicherung anlegen).
  final Future<void> Function()? beforeApply;

  HttpServer? _http;
  RawDatagramSocket? _udp;
  String? _code;
  DateTime? _codeUntil;
  int _failures = 0;
  bool _busy = false;
  final _events = StreamController<String>.broadcast();

  /// Meldungen für die Anzeige („Abgleich mit … abgeschlossen“).
  Stream<String> get events => _events.stream;
  bool get running => _http != null;
  int get port => _http?.port ?? 0;
  String? get code => _code;

  String newCode() {
    _code = (100000 + Random.secure().nextInt(900000)).toString();
    _codeUntil = DateTime.now().add(const Duration(minutes: 10));
    _failures = 0;
    return _code!;
  }

  Future<void> start({int port = lanPort, int discoveryPort = lanDiscoveryPort}) async {
    if (_http != null) return;
    _http = await HttpServer.bind(InternetAddress.anyIPv4, port);
    _http!.listen(_handle, onError: (_) {});
    try {
      _udp = await RawDatagramSocket.bind(InternetAddress.anyIPv4, discoveryPort, reuseAddress: true);
      _udp!.listen((e) async {
        if (e != RawSocketEvent.read) return;
        final d = _udp?.receive();
        if (d == null || utf8.decode(d.data, allowMalformed: true) != _searchMagic) return;
        _udp?.send(utf8.encode(jsonEncode(await _hello())), d.address, d.port);
      });
    } catch (_) {
      // Suche nicht möglich (Port belegt): Verbindung per Adresse geht trotzdem.
      _udp = null;
    }
  }

  Future<void> stop() async {
    final h = _http, u = _udp;
    _http = null;
    _udp = null;
    _code = null;
    u?.close();
    await h?.close(force: true);
  }

  Future<Map<String, Object?>> _hello() async => {
        'app': 'eigene-app',
        'id': sync.repo.deviceId,
        'name': await sync.deviceName(),
        'port': port,
      };

  Future<void> _reply(HttpRequest r, int status, Object body, {Map<String, String>? headers}) async {
    r.response.statusCode = status;
    headers?.forEach(r.response.headers.set);
    if (body is Uint8List) {
      r.response.headers.contentType = ContentType.binary;
      r.response.add(body);
    } else {
      r.response.headers.contentType = ContentType.json;
      r.response.write(jsonEncode(body));
    }
    await r.response.close();
  }

  Future<List<int>> _read(HttpRequest r) async {
    final b = BytesBuilder(copy: false);
    await for (final c in r) {
      b.add(c);
      if (b.length > 200 * 1024 * 1024) throw const LanException('zu groß');
    }
    return b.takeBytes();
  }

  Future<void> _handle(HttpRequest r) async {
    try {
      final path = r.uri.path;
      if (r.method == 'GET' && path == '/hello') {
        await _reply(r, 200, await _hello());
        return;
      }
      if (r.method == 'POST' && path == '/pair') {
        await _pair(r);
      } else if (r.method == 'POST' && path == '/sync') {
        await _sync(r);
      } else {
        await _reply(r, 404, {'error': 'unbekannt'});
      }
    } catch (e) {
      try {
        await _reply(r, 500, {'error': '$e'});
      } catch (_) {}
    }
  }

  Future<void> _pair(HttpRequest r) async {
    final j = jsonDecode(utf8.decode(await _read(r))) as Map<String, dynamic>;
    final code = _code;
    if (code == null || (_codeUntil != null && DateTime.now().isAfter(_codeUntil!)) || _failures >= 5) {
      return _reply(r, 403, {'error': 'Kein gültiger Code. Am anbietenden Gerät einen neuen Code anzeigen.'});
    }
    final id = j['id'] as String, cn = j['cn'] as String;
    final expected = _mac(utf8.encode(code), 'c|$cn|$id');
    if (!_same(expected, (j['proof'] ?? '').toString())) {
      _failures++;
      return _reply(r, 403, {'error': 'Der Code stimmt nicht.'});
    }
    final sn = _random(16);
    final secret = base64.encode(Hmac(sha256, utf8.encode(code)).convert(utf8.encode('k|$cn|$sn')).bytes);
    await sync.storePairKey(id, secret);
    _failures = 0;
    _code = null; // jeder Code gilt nur einmal
    _events.add('Gekoppelt mit „${j['name']}“.');
    await _reply(r, 200, {
      'sn': sn,
      'name': await sync.deviceName(),
      'id': sync.repo.deviceId,
      'proof': _mac(utf8.encode(code), 's|$cn|$sn'),
    });
  }

  Future<void> _sync(HttpRequest r) async {
    final id = r.headers.value('x-id') ?? '';
    final time = int.tryParse(r.headers.value('x-time') ?? '') ?? 0;
    final auth = r.headers.value('x-auth') ?? '';
    final body = await _read(r);
    final key = await sync.pairKey(id);
    if (key == null) {
      return _reply(r, 401, {'error': 'nicht gekoppelt'});
    }
    if (await sync.codeRequired(id)) {
      return _reply(r, 401, {'error': 'Code erforderlich'});
    }
    final secret = base64.decode(key);
    if ((DateTime.now().millisecondsSinceEpoch - time).abs() > 5 * 60 * 1000 ||
        !_same(_bodyAuth(secret, time, body), auth)) {
      return _reply(r, 401, {'error': 'nicht gekoppelt'});
    }
    if (_busy) return _reply(r, 409, {'error': 'Es läuft schon ein Abgleich.'});
    _busy = true;
    try {
      final file = await sync.decodeSealed(Uint8List.fromList(body), rawKey: secret);
      if (file.from != id) {
        await _reply(r, 400, {'error': 'Gerätekennung passt nicht.'});
        return;
      }
      await beforeApply?.call();
      final res = await sync.apply(file);
      final out = await sync.createFile(peerId: file.from);
      final bytes = await Envelope.seal(await sync.encode(out, peerId: file.from), rawKey: secret);
      final t = DateTime.now().millisecondsSinceEpoch;
      _events.add('Abgleich mit „${file.fromName}“: ${res.added} neu, ${res.changed} geändert'
          '${res.conflicts > 0 ? ', ${res.conflicts} Konflikte' : ''}.');
      await _reply(r, 200, bytes, headers: {'x-time': '$t', 'x-auth': _bodyAuth(secret, t, bytes)});
    } on SyncException catch (e) {
      await _reply(r, 400, {'error': e.message});
    } finally {
      _busy = false;
    }
  }
}

// ===================================================================== Suchender

class LanSyncOutcome {
  LanSyncOutcome(this.peerName, this.sentRows, this.received);
  final String peerName;
  final int sentRows;
  final SyncResult received;
}

class LanSyncClient {
  LanSyncClient(this.sync, {this.beforeApply});
  final SyncService sync;
  final Future<void> Function()? beforeApply;

  /// Sucht Geräte im Netz, die gerade „anbieten“.
  Future<List<LanDevice>> discover({
    int discoveryPort = lanDiscoveryPort,
    Duration wait = const Duration(seconds: 3),
    List<InternetAddress>? targets,
  }) async {
    final found = <String, LanDevice>{};
    final socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
    socket.broadcastEnabled = true;
    socket.listen((e) {
      if (e != RawSocketEvent.read) return;
      final d = socket.receive();
      if (d == null) return;
      try {
        final j = jsonDecode(utf8.decode(d.data)) as Map<String, dynamic>;
        if (j['app'] != 'eigene-app' || j['id'] == sync.repo.deviceId) return;
        found[j['id'] as String] = LanDevice(
            id: j['id'] as String,
            name: (j['name'] ?? '?').toString(),
            host: d.address.address,
            port: (j['port'] as num).toInt());
      } catch (_) {}
    });
    final to = targets ?? await _broadcastTargets();
    for (var i = 0; i < 2; i++) {
      for (final t in to) {
        try {
          socket.send(utf8.encode(_searchMagic), t, discoveryPort);
        } catch (_) {}
      }
      await Future<void>.delayed(wait ~/ 2);
    }
    socket.close();
    return found.values.toList();
  }

  Future<List<InternetAddress>> _broadcastTargets() async {
    final out = <InternetAddress>[InternetAddress('255.255.255.255')];
    try {
      for (final i in await NetworkInterface.list(type: InternetAddressType.IPv4)) {
        for (final a in i.addresses) {
          if (a.isLoopback) continue;
          final p = a.address.split('.');
          if (p.length == 4) out.add(InternetAddress('${p[0]}.${p[1]}.${p[2]}.255'));
        }
      }
    } catch (_) {}
    return out;
  }

  HttpClient _client() => HttpClient()..connectionTimeout = const Duration(seconds: 6);

  Future<Map<String, dynamic>> _json(HttpClientResponse r) async =>
      jsonDecode(utf8.decode(await _bytes(r))) as Map<String, dynamic>;

  Future<List<int>> _bytes(HttpClientResponse r) async {
    final b = BytesBuilder(copy: false);
    await for (final c in r) {
      b.add(c);
    }
    return b.takeBytes();
  }

  Future<LanDevice> hello(String host, int port) async {
    final c = _client();
    try {
      final req = await c.getUrl(Uri.parse('http://$host:$port/hello'));
      final j = await _json(await req.close());
      if (j['app'] != 'eigene-app') throw const LanException('Das ist kein Gerät mit diesem Programm.');
      return LanDevice(id: j['id'] as String, name: (j['name'] ?? '?').toString(), host: host, port: port);
    } on SocketException {
      throw const LanException('Keine Verbindung. Läuft „Abgleich anbieten“ am anderen Gerät, und sind beide im selben WLAN?');
    } on TimeoutException {
      throw const LanException('Keine Antwort vom anderen Gerät.');
    } finally {
      c.close(force: true);
    }
  }

  /// Einmalige Kopplung mit dem Code, den das anbietende Gerät anzeigt.
  Future<void> pair(LanDevice dev, String code) async {
    final cn = _random(16);
    final me = sync.repo.deviceId;
    final c = _client();
    try {
      final req = await c.postUrl(Uri.parse('http://${dev.host}:${dev.port}/pair'));
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode({
        'id': me,
        'name': await sync.deviceName(),
        'cn': cn,
        'proof': _mac(utf8.encode(code.trim()), 'c|$cn|$me'),
      }));
      final res = await req.close();
      final j = await _json(res);
      if (res.statusCode != 200) throw LanException((j['error'] ?? 'Kopplung abgelehnt').toString());
      final sn = j['sn'] as String;
      if (!_same(_mac(utf8.encode(code.trim()), 's|$cn|$sn'), (j['proof'] ?? '').toString())) {
        throw const LanException('Das andere Gerät hat sich nicht ausgewiesen. Kopplung abgebrochen.');
      }
      final secret =
          base64.encode(Hmac(sha256, utf8.encode(code.trim())).convert(utf8.encode('k|$cn|$sn')).bytes);
      await sync.storePairKey(dev.id, secret);
    } on SocketException {
      throw const LanException('Keine Verbindung zum anderen Gerät.');
    } finally {
      c.close(force: true);
    }
  }

  /// Gleicht mit einem gekoppelten Gerät ab: eigene Änderungen senden, seine empfangen.
  Future<LanSyncOutcome> syncWith(LanDevice dev) async {
    final key = await sync.pairKey(dev.id);
    if (key == null) throw const LanException('Noch nicht gekoppelt.', needsPairing: true);
    if (await sync.codeRequired(dev.id)) {
      throw const LanException('Der letzte Abgleich ist länger als 30 Minuten her. Bitte den Code eingeben.', needsPairing: true);
    }
    final secret = base64.decode(key);
    await beforeApply?.call();
    final mine = await sync.createFile(peerId: dev.id);
    final body = await Envelope.seal(await sync.encode(mine, peerId: dev.id), rawKey: secret);
    final t = DateTime.now().millisecondsSinceEpoch;
    final c = _client();
    try {
      final req = await c.postUrl(Uri.parse('http://${dev.host}:${dev.port}/sync'));
      req.headers
        ..set('x-id', sync.repo.deviceId)
        ..set('x-time', '$t')
        ..set('x-auth', _bodyAuth(secret, t, body));
      req.add(body);
      final res = await req.close();
      final bytes = await _bytes(res);
      if (res.statusCode == 401) {
        await sync.forgetPair(dev.id);
        throw const LanException('Die Kopplung gilt nicht mehr. Bitte neu koppeln.', needsPairing: true);
      }
      if (res.statusCode != 200) {
        String msg = 'Abgleich fehlgeschlagen';
        try {
          msg = (jsonDecode(utf8.decode(bytes)) as Map)['error'].toString();
        } catch (_) {}
        throw LanException(msg);
      }
      final rt = int.tryParse(res.headers.value('x-time') ?? '') ?? 0;
      if (!_same(_bodyAuth(secret, rt, bytes), res.headers.value('x-auth') ?? '')) {
        throw const LanException('Die Antwort konnte nicht bestätigt werden.');
      }
      final file = await sync.decodeSealed(Uint8List.fromList(bytes), rawKey: secret);
      final result = await sync.apply(file);
      return LanSyncOutcome(file.fromName, mine.rowCount, result);
    } on SocketException {
      throw const LanException('Die Verbindung wurde unterbrochen.');
    } finally {
      c.close(force: true);
    }
  }
}
