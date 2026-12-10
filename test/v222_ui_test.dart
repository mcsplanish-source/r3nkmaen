import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/kalender_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/export/data_export.dart';
import 'package:eigene_app/features/kalender/druck_page.dart';
import 'package:eigene_app/logic/kalender/termin.dart';
import 'package:eigene_app/ui/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

// Alle Daten in diesen Tests sind erfunden.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Kalender drucken und auswerten bei ${size.width.toInt()} Breite', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('r3nk_v222_ui');
      final year = DateTime.now().year;
      await tester.runAsync(() async {
        db = AppDatabase.file(File('${dir.path}/db.sqlite'));
        repo = await Repo.open(db);
        final kat = await repo.saveCalCategory(name: 'Arztbesuche', color: 0xFF1565C0);
        await repo.saveTermin(Termin(
            id: '', title: 'Kontrolle', start: DateTime(year, 3, 4, 9), end: DateTime(year, 3, 4, 10, 30), categoryId: kat));
      });
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(milliseconds: 50));
        await tester.runAsync(() => db.close());
        await tester.pump(const Duration(milliseconds: 50));
      });
      await tester.pumpWidget(Services(
        repo: repo,
        backup: BackupService(db, File('${dir.path}/db.sqlite')),
        child: const MaterialApp(home: DruckPage()),
      ));
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(find.text('Kalender drucken'), findsOneWidget);
      expect(find.text('PDF erstellen und speichern'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Arztbesuche'), 300, scrollable: find.byType(Scrollable).first);
      expect(find.text('Arztbesuche'), findsOneWidget);
      expect(find.text('1,5'), findsWidgets);
      expect(tester.takeException(), isNull);

      // Excel: Blatt „Termine“ und „Terminkategorien“
      final sheets = await tester.runAsync(() => buildDataSheets(repo));
      final names = sheets!.map((s) => s.name).toList();
      expect(names, containsAll(['Termine', 'Terminkategorien']));
      final blatt = sheets.firstWhere((s) => s.name == 'Termine');
      expect(blatt.rows.single.first, 'Kontrolle');
      expect(blatt.rows.single[4], 'Arztbesuche');
    });
  }
}
