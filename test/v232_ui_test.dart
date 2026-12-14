import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/features/arbeit/leave_tab.dart';
import 'package:eigene_app/ui/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

// Alle Daten in diesen Tests sind erfunden.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Stunden abzüglich Monatssoll bei ${size.width.toInt()} Breite: Karte und Abgleich', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('r3nk_v232_ui');
      await tester.runAsync(() async {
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

      await tester.pumpWidget(
        Services(
          repo: repo,
          backup: BackupService(db, File('${dir.path}/db.sqlite')),
          child: const MaterialApp(home: Scaffold(body: WorkLeaveTab())),
        ),
      );
      await warteAuf(find.text('Urlaubsplanung'));
      await tester.scrollUntilVisible(find.text('Mit Zeitnachweis abgleichen'), 300, scrollable: find.byType(Scrollable).first);
      await settle();
      expect(find.text('Konten im IST-Zustand'), findsOneWidget);
      expect(find.text('Keine Korrekturen eingetragen.'), findsOneWidget);

      expect(find.text('Stunden abzgl. Monatssoll'), findsOneWidget);
      expect(find.textContaining('schon am Monatsersten abgezogen ist'), findsOneWidget);

      await tippe(find.text('Mit Zeitnachweis abgleichen'));
      expect(find.textContaining('Abzüglich Monatssoll (volles Soll schon am Monatsersten abgezogen)'), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, 'Stand laut Zeitnachweis (hh:mm, z. B. -12:30)'), '1:00');
      await settle();
      expect(find.textContaining('Differenz (Zeitnachweis − Programm)'), findsOneWidget);
      expect(find.textContaining('Differenz zum Stand abzüglich Monatssoll'), findsOneWidget);

      // Bei anderen Konten gibt es den Vergleichswert nicht
      await tippe(find.text('Stundenkonto').last);
      await tippe(find.text('AZV').last);
      expect(find.textContaining('Differenz zum Stand abzüglich Monatssoll'), findsNothing);
      await tippe(find.text('Schließen'));
    });
  }
}
