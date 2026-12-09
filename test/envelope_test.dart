import 'dart:convert';
import 'dart:typed_data';

import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/security.dart';
import 'package:eigene_app/data/sync.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() => Security.iterations = 300);

  test('Hülle: Passwort und fester Schlüssel, Manipulation wird erkannt', () async {
    final plain = Uint8List.fromList(utf8.encode('Geheime Abgleichdaten ' * 50));
    final sealed = await Envelope.seal(plain, password: 'abc12345');
    expect(Envelope.isSealed(sealed), isTrue);
    expect(utf8.decode(sealed, allowMalformed: true).contains('Geheime'), isFalse);
    expect(await Envelope.open(sealed, password: 'abc12345'), plain);
    expect(await Envelope.open(sealed, password: 'falsch'), isNull);
    final bad = Uint8List.fromList(sealed)..[60] ^= 1;
    expect(await Envelope.open(bad, password: 'abc12345'), isNull);
    final key = Security.randomBytes(32);
    final s2 = await Envelope.seal(plain, rawKey: key);
    expect(await Envelope.open(s2, rawKey: key), plain);
    expect(await Envelope.open(s2, rawKey: Security.randomBytes(32)), isNull);
  });

  test('Abgleich-Datei verschlüsselt zwischen zwei Geräten', () async {
    final a = AppDatabase.memory(), b = AppDatabase.memory();
    final ra = await Repo.open(a), rb = await Repo.open(b);
    await ra.saveTask(title: 'Aus A', area: 'Reiten', priority: 'hoch', status: 'offen');
    final sa = SyncService(ra), sb = SyncService(rb);
    await sa.setSyncPassword('gemeinsam1');
    final f = await sa.createFile();
    final bytes = await sa.encodeSealed(f);
    expect(Envelope.isSealed(bytes), isTrue);
    // B ohne Passwort: wird verlangt
    await expectLater(sb.decodeSealed(bytes), throwsA(isA<SyncPasswordNeeded>()));
    await expectLater(sb.decodeSealed(bytes, password: 'falsch'), throwsA(isA<SyncPasswordNeeded>()));
    final file = await sb.decodeSealed(bytes, password: 'gemeinsam1');
    await sb.apply(file);
    expect((await rb.watchTasks().first).any((t) => t.title == 'Aus A'), isTrue);
    // ohne Passwort erzeugte Datei bleibt lesbar
    await sa.setSyncPassword(null);
    final plain = await sa.encodeSealed(await sa.createFile());
    expect(Envelope.isSealed(plain), isFalse);
    expect((await sb.decodeSealed(plain)).from, ra.deviceId);
    await a.close();
    await b.close();
  });
}
