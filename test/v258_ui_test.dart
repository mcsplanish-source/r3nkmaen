// 2.58.0: Übungen und Sportarten in den Auswahllisten umbenennen. Alle Daten sind erfunden.
import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sport_repo.dart';
import 'package:eigene_app/features/lists_page.dart';
import 'package:eigene_app/ui/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Übung umbenennen und zusammenführen bei ${size.width.toInt()} Breite', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('r3nk_v258_ui');
      await tester.runAsync(() async {
        db = AppDatabase.file(File('${dir.path}/db.sqlite'));
        repo = await Repo.open(db);
        for (final (d, ex) in [('2026-01-05', 'Kniebeuge'), ('2026-01-12', 'Kniebeuge'), ('2026-01-19', 'Kniebeugen')]) {
          await repo.saveSet(data: SportSetsCompanion(date: Value(d), exercise: Value(ex), kg: const Value(80), reps: const Value(5)));
        }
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
        expect(f, findsWidgets);
      }

      Future<void> tippe(Finder f) async {
        await tester.ensureVisible(f);
        await settle();
        await tester.tap(f);
        await settle();
      }

      await tester.pumpWidget(Services(
        repo: repo,
        backup: BackupService(db, File('${dir.path}/db.sqlite')),
        child: const MaterialApp(home: ListsPage()),
      ));
      await settle();
      await tester.scrollUntilVisible(find.text('Übungen (Krafttraining)'), 300);
      await tester.scrollUntilVisible(find.text('Sportarten (Anderer Sport)'), 300);
      await tester.scrollUntilVisible(find.text('Übungen (Krafttraining)'), -300);
      await tippe(find.text('Übungen (Krafttraining)'));
      await warteAuf(find.text('Namen in Ihren Einträgen'));
      expect(find.text('in 2 Einträgen'), findsOneWidget);
      expect(find.text('Neuer Eintrag'), findsNothing);
      expect(find.byTooltip('Wieder in die Auswahl aufnehmen'), findsNothing);

      await tippe(find.byTooltip('Umbenennen / zusammenführen').first);
      await warteAuf(find.textContaining('Der neue Name gilt auch in'));
      await tester.enterText(find.byType(TextField), 'Kniebeugen');
      await tippe(find.text('OK'));
      // Name gibt es schon: Rückfrage zum Zusammenführen
      await warteAuf(find.text('Zusammenführen'));
      await tippe(find.text('Zusammenführen'));
      await warteAuf(find.text('in 3 Einträgen'));
      final s = await tester.runAsync(() => repo.watchSetsAll().first);
      expect(s!.map((x) => x.exercise).toSet(), {'Kniebeugen'});
    });
  }
}
