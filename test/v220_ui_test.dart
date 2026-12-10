import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/kalender_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/features/kalender/uebernahme_page.dart';
import 'package:eigene_app/ui/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'support/kal3nder_fixture.dart';

// Alle Daten in diesen Tests sind erfunden.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Übernahme bei ${size.width.toInt()} Breite: falsches Passwort, dann richtiges, übernehmen', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      late Kal3nderFixture fx;
      final dir = Directory.systemTemp.createTempSync('r3nk_v220_ui');
      await tester.runAsync(() async {
        fx = await Kal3nderFixture.bauen();
        db = AppDatabase.file(File('${dir.path}/db.sqlite'));
        repo = await Repo.open(db);
      });
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(milliseconds: 50));
        await tester.runAsync(() => db.close());
        await tester.pump(const Duration(milliseconds: 50));
      });
      Future<void> settle() async {
        for (var i = 0; i < 3; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
          await tester.pump(const Duration(milliseconds: 300));
        }
      }

      Future<void> warteAuf(Finder f) async {
        for (var i = 0; i < 40 && f.evaluate().isEmpty; i++) {
          await settle();
        }
      }

      await tester.pumpWidget(Services(
        repo: repo,
        backup: BackupService(db, File('${dir.path}/db.sqlite')),
        child: MaterialApp(home: UebernahmePage(picker: () async => Uint8List.fromList(fx.bytes))),
      ));
      await settle();
      await tester.tap(find.text('Sicherung wählen (.skbak)'));
      await settle();
      expect(find.text('Kal3nder-Passwort'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'falsch');
      await tester.tap(find.text('Sicherung öffnen'));
      await warteAuf(find.text('Das Passwort stimmt nicht.'));
      expect(find.text('Das Passwort stimmt nicht.'), findsOneWidget);

      await tester.enterText(find.byType(TextField), Kal3nderFixture.passwort);
      await tester.tap(find.text('Sicherung öffnen'));
      await warteAuf(find.textContaining('3 Termine (davon 1 Serien)'));
      expect(find.textContaining('3 Termine (davon 1 Serien) und 2 Kategorien gefunden.'), findsOneWidget);
      expect(find.textContaining('1 Abweichungen vom Rhythmus'), findsOneWidget);
      expect(find.text('Das Passwort stimmt nicht.'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('3 Termine übernehmen'));
      await warteAuf(find.text('Übernahme fertig'));
      expect(find.text('Übernahme fertig'), findsOneWidget);
      expect(find.textContaining('3 neu'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await settle();
      final saved = await tester.runAsync(() => repo.termine());
      expect(saved!.map((t) => t.title).toSet(), {'Probe', 'Wochentreff', 'Ausflug'});
      expect(tester.takeException(), isNull);
    });
  }
}
