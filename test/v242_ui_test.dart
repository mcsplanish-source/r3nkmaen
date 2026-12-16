import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/finance_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/features/lists_page.dart';
import 'package:eigene_app/ui/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

// 2.42.0: Unterkategorie in den Auswahllisten umbenennen. Alle Daten sind erfunden.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Unterkategorie umbenennen bei ${size.width.toInt()} Breite', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('r3nk_v242_ui');
      await tester.runAsync(() async {
        db = AppDatabase.file(File('${dir.path}/db.sqlite'));
        repo = await Repo.open(db);
        await repo.addChoice('finKategorie', 'Pferd');
        await repo.addChoice('finUnter:Pferd', 'Heu');
        for (final d in ['2024-01-05', '2025-02-05']) {
          await repo.saveBooking(
              data: BookingsCompanion(
                  date: Value(d), year: Value(int.parse(d.substring(0, 4))), account: const Value('Giro'),
                  category: const Value('Pferd'), subcategory: const Value('Heu'), amount: const Value(20)));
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

      Future<void> warteAuf(Finder f, {bool weg = false}) async {
        for (var i = 0; i < 40 && f.evaluate().isEmpty != weg; i++) {
          await settle();
        }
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
      expect(find.text('Ausgaben-Kategorie'), findsNothing);
      await tester.scrollUntilVisible(find.text('Kategorien (Finanzen)'), 300);
      await tippe(find.text('Kategorien (Finanzen)'));
      await warteAuf(find.text('in 2 Einträgen'));
      expect(find.text('in 2 Einträgen'), findsOneWidget);

      await tippe(find.text('Pferd'));
      await warteAuf(find.text('Unterkategorien: Pferd'));
      await warteAuf(find.text('in 2 Einträgen'));
      await tippe(find.byTooltip('Umbenennen'));
      await warteAuf(find.text('Der neue Name gilt auch in 2 bisherigen Einträgen.'));
      expect(find.text('Der neue Name gilt auch in 2 bisherigen Einträgen.'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Raufutter');
      await tippe(find.text('OK'));
      await warteAuf(find.text('Raufutter'));
      await warteAuf(find.text('Umbenennen'), weg: true);

      final b = await tester.runAsync(() => repo.watchAllBookings().first);
      expect(b!.map((x) => x.subcategory).toSet(), {'Raufutter'});
      expect(find.text('Raufutter'), findsOneWidget);
    });
  }
}
