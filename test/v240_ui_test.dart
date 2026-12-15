import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Size;

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/features/reiten/pferdebild.dart';
import 'package:eigene_app/main.dart';
import 'package:flutter/widgets.dart' show Scrollable, SizedBox, ValueKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show CircleAvatar, TextField;

import 'reiten_ui_test.dart' show settle, tabText;
import 'v240_test.dart' show testFoto;

// Alle Daten in diesen Tests sind erfunden.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Uint8List foto;
  setUpAll(() => foto = testFoto(w: 800, h: 600));
  tearDown(() => bildAuswahlFuerTests = null);

  Future<(Repo, String)> pumpApp(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await initializeDateFormatting('de_DE');
    late Repo repo;
    late AppDatabase db;
    late String hid;
    final dir = Directory.systemTemp.createTempSync('eigene_app_v240');
    await tester.runAsync(() async {
      db = AppDatabase.file(File('${dir.path}/db.sqlite'));
      repo = await Repo.open(db);
      hid = await repo.saveHorse(data: const HorsesCompanion(name: Value('Testpferd'), status: Value('fest betreut')));
    });
    await tester.pumpWidget(EigeneApp(repo: repo, backup: BackupService(db, File('${dir.path}/db.sqlite'))));
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(() => db.close());
      await tester.pump(const Duration(milliseconds: 50));
    });
    await settle(tester);
    return (repo, hid);
  }

  Future<void> zuPferden(WidgetTester tester, Size size) async {
    if (size.width < 800) {
      await tester.tap(find.text('Mehr'));
      await settle(tester);
    }
    await tester.tap(find.text('Reiten').last);
    await settle(tester);
    await tester.tap(tabText('Pferde'));
    await settle(tester);
  }

  /// Wartet, bis [f] erscheint (Speichern läuft in echter Zeit).
  Future<void> warteAuf(WidgetTester tester, Finder f) async {
    for (var i = 0; i < 40 && f.evaluate().isEmpty; i++) {
      await settle(tester);
    }
    expect(f, findsWidgets);
  }

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Bild ${size.width.toInt()}: wählen, in Liste sehen, entfernen', (tester) async {
      final (repo, hid) = await pumpApp(tester, size);
      bildAuswahlFuerTests = (q) async => foto;
      await zuPferden(tester, size);
      final avatar = find.byKey(ValueKey('pferdebild-$hid'));
      expect(avatar, findsOneWidget);
      expect(tester.widget<CircleAvatar>(find.descendant(of: avatar, matching: find.byType(CircleAvatar))).backgroundImage, isNull);

      await tester.tap(find.text('Testpferd'));
      await settle(tester);
      expect(find.text('Bild wählen'), findsOneWidget);
      expect(find.text('Foto aufnehmen'), findsNothing, reason: 'Kamera nur am Handy');
      expect(find.textContaining('Foto reichen Sie später nach'), findsNothing);
      await tester.tap(find.text('Bild wählen'));
      await warteAuf(tester, find.text('Bild ändern'));
      expect(find.text('Bild entfernen'), findsOneWidget);

      final gespeichert = await tester.runAsync(() => repo.horsePhoto(hid));
      final b = img.decodeJpg(gespeichert!)!;
      expect(b.width, 512);
      expect(b.height, 384);

      await tester.tap(find.byTooltip('Zurück'));
      await settle(tester);
      expect(tester.widget<CircleAvatar>(find.descendant(of: avatar, matching: find.byType(CircleAvatar))).backgroundImage, isNotNull);

      await tester.tap(find.text('Testpferd'));
      await settle(tester);
      await tester.tap(find.text('Bild entfernen'));
      await settle(tester);
      await tester.tap(find.text('Entfernen'));
      await warteAuf(tester, find.text('Bild wählen'));
      expect(await tester.runAsync(() => repo.horsePhoto(hid)), isNull);
    });
  }

  testWidgets('Neues Pferd: Bild wird mit „Speichern“ übernommen', (tester) async {
    final (repo, _) = await pumpApp(tester, const Size(1280, 800));
    bildAuswahlFuerTests = (q) async => foto;
    await zuPferden(tester, const Size(1280, 800));
    await tester.tap(find.text('Pferd'));
    await settle(tester);
    await tester.tap(find.text('Bild wählen'));
    await warteAuf(tester, find.text('Bild ändern'));
    expect(await tester.runAsync(() => repo.db.select(repo.db.horsePhotos).get()), isEmpty);
    await tester.enterText(find.widgetWithText(TextField, 'Name (für Zuordnung und Übersichten)'), 'Neupferd');
    final formular = find.descendant(of: find.byKey(const ValueKey('pferd-stammdaten')), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('Speichern'), 300, scrollable: formular);
    await tester.tap(find.text('Speichern'));
    await warteAuf(tester, find.text('Neupferd'));
    final horses = await tester.runAsync(() => repo.horses());
    final neu = horses!.firstWhere((h) => h.name == 'Neupferd');
    expect(await tester.runAsync(() => repo.horsePhoto(neu.id)), isNotNull);
  });

  testWidgets('Keine Bilddatei: Hinweis, nichts gespeichert', (tester) async {
    final (repo, hid) = await pumpApp(tester, const Size(1280, 800));
    bildAuswahlFuerTests = (q) async => Uint8List.fromList([1, 2, 3, 4]);
    await zuPferden(tester, const Size(1280, 800));
    await tester.tap(find.text('Testpferd'));
    await settle(tester);
    await tester.tap(find.text('Bild wählen'));
    await settle(tester);
    expect(find.textContaining('kein lesbares Bild'), findsOneWidget);
    expect(await tester.runAsync(() => repo.horsePhoto(hid)), isNull);
  });
}
