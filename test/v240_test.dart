import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/security.dart';
import 'package:eigene_app/data/sync.dart';
import 'package:eigene_app/logic/conflict_text.dart';
import 'package:eigene_app/logic/pferdebild.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'migration_test.dart' show dropLogTriggers;

// Alle Bilder in diesen Tests sind erzeugt; GPS-Werte sind erfunden.

/// Erzeugt ein Testfoto [w] × [h] mit GPS-Angabe, Kameramodell und Ausrichtung.
Uint8List testFoto({int w = 1600, int h = 1200, int orientation = 1}) {
  final bild = img.Image(width: w, height: h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      bild.setPixelRgb(x, y, x * 255 ~/ w, y * 255 ~/ h, 120);
    }
  }
  bild.exif.imageIfd['Model'] = 'Testkamera';
  bild.exif.imageIfd.orientation = orientation;
  bild.exif.gpsIfd.gpsLatitudeRef = 'N';
  bild.exif.gpsIfd.gpsLatitude = 52.52;
  return Uint8List.fromList(img.encodeJpg(bild, quality: 95));
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('Bild verkleinern', () {
    test('Längste Seite 512, JPEG, ohne GPS und Kameradaten', () {
      final roh = testFoto();
      final roheExif = img.decodeJpgExif(roh)!;
      expect(roheExif.gpsIfd.gpsLatitude, closeTo(52.52, 0.01), reason: 'Testfoto hat GPS');
      final klein = pferdebildVerkleinern(roh)!;
      final b = img.decodeJpg(klein)!;
      expect(b.width, 512);
      expect(b.height, 384);
      expect(klein.length, lessThan(80 * 1024));
      expect(klein.length, lessThan(roh.length));
      final exif = img.decodeJpgExif(klein);
      expect(exif == null || exif.isEmpty, isTrue, reason: 'keine Metadaten mehr');
      expect(latin1.decode(klein, allowInvalid: true).contains('Testkamera'), isFalse);
    });

    test('Hochformat laut Kamera wird gedreht gespeichert', () {
      final klein = pferdebildVerkleinern(testFoto(orientation: 6))!;
      final b = img.decodeJpg(klein)!;
      expect(b.width, 384);
      expect(b.height, 512);
    });

    test('Kleine Bilder bleiben so groß, PNG mit Transparenz wird JPEG', () {
      final png = img.Image(width: 200, height: 100, numChannels: 4);
      final klein = pferdebildVerkleinern(Uint8List.fromList(img.encodePng(png)))!;
      final b = img.decodeJpg(klein)!;
      expect(b.width, 200);
      expect(b.height, 100);
    });

    test('Keine Bilddatei: null', () {
      expect(pferdebildVerkleinern(Uint8List.fromList(utf8.encode('kein Bild'))), isNull);
      expect(pferdebildVerkleinern(Uint8List(0)), isNull);
    });
  });

  group('Pferdebild in der Datenbank', () {
    late AppDatabase db;
    late Repo repo;
    setUp(() async {
      db = AppDatabase.memory();
      repo = await Repo.open(db);
    });
    tearDown(() => db.close());

    test('setzen, ersetzen, entfernen; nicht im Änderungsprotokoll', () async {
      final hid = await repo.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
      expect(await repo.horsePhoto(hid), isNull);
      final eins = pferdebildVerkleinern(testFoto())!;
      await repo.setHorsePhoto(hid, eins);
      expect(await repo.horsePhoto(hid), eins);
      expect((await repo.watchHorsePhotos().first).keys, [hid]);

      final zwei = pferdebildVerkleinern(testFoto(w: 800, h: 800))!;
      await repo.setHorsePhoto(hid, zwei);
      expect(await repo.horsePhoto(hid), zwei);
      expect(await db.select(db.horsePhotos).get(), hasLength(1), reason: 'eine Zeile je Pferd');

      await repo.removeHorsePhoto(hid);
      expect(await repo.horsePhoto(hid), isNull);
      expect(await repo.watchHorsePhotos().first, isEmpty);
      final row = (await db.select(db.horsePhotos).get()).single;
      expect(row.deleted, isTrue);
      expect(row.image, isEmpty, reason: 'Platz wird frei');

      // Wieder setzen holt die Zeile zurück
      await repo.setHorsePhoto(hid, eins);
      expect(await repo.horsePhoto(hid), eins);

      final log = await (db.select(db.changeLog)..where((t) => t.tbl.equals('horse_photos'))).get();
      expect(log, isEmpty);
    });

    test('Konfliktliste zeigt „Bild (x KB)“ statt des Inhalts', () {
      expect(conflictFieldLabel('image'), 'Bild');
      expect(conflictValue('image', base64Encode(Uint8List(30 * 1024))), 'Bild (30 KB)');
    });
  });

  group('Abgleich', () {
    late AppDatabase da, dbb;
    late Repo a, b;
    late SyncService sa, sb;
    setUp(() async {
      da = AppDatabase.memory();
      dbb = AppDatabase.memory();
      a = await Repo.open(da);
      b = await Repo.open(dbb);
      sa = SyncService(a);
      sb = SyncService(b);
    });
    tearDown(() async {
      await da.close();
      await dbb.close();
    });

    Future<SyncResult> send(SyncService from, SyncService to) async {
      final peer = to.repo.deviceId;
      final f = await from.createFile(peerId: peer);
      final bytes = await from.encode(f, peerId: peer);
      return to.apply(to.decode(bytes));
    }

    Future<void> tick() => Future<void>.delayed(const Duration(milliseconds: 4));

    test('Bild kommt an, wird nur bei Änderung erneut gesendet, Entfernen kommt an', () async {
      final hid = await a.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
      final foto = pferdebildVerkleinern(testFoto())!;
      await a.setHorsePhoto(hid, foto);
      var r = await send(sa, sb);
      expect(r.byTable['horse_photos']!.added, 1);
      expect(await b.horsePhoto(hid), foto);
      await send(sb, sa);

      // Nichts geändert: das Bild steht nicht noch einmal in der Datei
      var f = await sa.createFile(peerId: b.deviceId);
      expect(f.tables.containsKey('horse_photos'), isFalse);

      await tick();
      final neu = pferdebildVerkleinern(testFoto(w: 900, h: 600))!;
      await b.setHorsePhoto(hid, neu);
      f = await sb.createFile(peerId: a.deviceId);
      expect(f.tables['horse_photos'], hasLength(1));
      r = await send(sb, sa);
      expect(r.byTable['horse_photos']!.changed, 1);
      expect(await a.horsePhoto(hid), neu);

      await tick();
      await a.removeHorsePhoto(hid);
      await send(sa, sb);
      expect(await b.horsePhoto(hid), isNull);
    });

    test('Beide Geräte setzen ein Bild: eine Zeile, neueres gewinnt', () async {
      final hid = await a.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
      await send(sa, sb);
      await a.setHorsePhoto(hid, pferdebildVerkleinern(testFoto(w: 700, h: 700))!);
      await tick();
      final spaeter = pferdebildVerkleinern(testFoto(w: 600, h: 900))!;
      await b.setHorsePhoto(hid, spaeter);
      await send(sa, sb);
      await send(sb, sa);
      expect(await a.horsePhoto(hid), spaeter);
      expect(await b.horsePhoto(hid), spaeter);
      expect(await da.select(da.horsePhotos).get(), hasLength(1));
    });
  });

  test('Bild liegt verschlüsselt in der Datenbankdatei', () async {
    final dir = Directory.systemTemp.createTempSync('eigene_app_bild');
    final file = File('${dir.path}/db.sqlite');
    final key = Security.randomBytes(32);
    final db = AppDatabase.file(file, key: key);
    final repo = await Repo.open(db);
    final hid = await repo.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
    final foto = pferdebildVerkleinern(testFoto())!;
    await repo.setHorsePhoto(hid, foto);
    await db.close();
    final roh = latin1.decode(file.readAsBytesSync());
    final probe = base64Encode(foto).substring(100, 160);
    expect(roh.contains(probe), isFalse);
    expect(roh.contains('Testpferd'), isFalse);
    // und mit Schlüssel wieder lesbar
    final db2 = AppDatabase.file(file, key: key);
    final repo2 = await Repo.open(db2);
    expect(await repo2.horsePhoto(hid), foto);
    await db2.close();
  });

  test('Datenbank der Version 14 wird gehoben (Pferdebilder ab 15), Pferde bleiben', () async {
    final dir = Directory.systemTemp.createTempSync('eigene_app_mig15');
    final file = File('${dir.path}/db.sqlite');
    var db = AppDatabase.file(file);
    var repo = await Repo.open(db);
    final hid = await repo.saveHorse(data: const HorsesCompanion(name: Value('Bleibt')));
    await dropLogTriggers(db);
    await db.customStatement('DROP TABLE horse_photos');
    await db.customStatement('PRAGMA user_version = 14');
    await db.close();
    db = AppDatabase.file(file);
    repo = await Repo.open(db);
    expect((await repo.horses()).single.name, 'Bleibt');
    expect(await repo.horsePhoto(hid), isNull);
    await repo.setHorsePhoto(hid, pferdebildVerkleinern(testFoto(w: 300, h: 200))!);
    expect(await repo.horsePhoto(hid), isNotNull);
    expect(await db.customSelect('PRAGMA user_version').getSingle().then((r) => r.read<int>('user_version')), AppDatabase.currentSchema);
    await db.close();
  });
}
