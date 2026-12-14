import 'dart:convert';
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
    testWidgets('Konten bei ${size.width.toInt()} Breite: abgleichen, korrigieren, stornieren', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('r3nk_v231_ui');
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

      await tester.pumpWidget(Services(
        repo: repo,
        backup: BackupService(db, File('${dir.path}/db.sqlite')),
        child: const MaterialApp(home: Scaffold(body: WorkLeaveTab())),
      ));
      await warteAuf(find.text('Urlaubsplanung'));
      await tester.scrollUntilVisible(find.text('Mit Zeitnachweis abgleichen'), 300, scrollable: find.byType(Scrollable).first);
      await settle();
      expect(find.text('Konten im IST-Zustand'), findsOneWidget);
      expect(find.text('Keine Korrekturen eingetragen.'), findsOneWidget);

      // Abgleich: Wert eintragen, Differenz erscheint
      await tippe(find.text('Mit Zeitnachweis abgleichen'));
      await tester.enterText(find.widgetWithText(TextField, 'Stand laut Zeitnachweis (hh:mm, z. B. -12:30)'), '9999:00');
      await settle();
      expect(find.textContaining('Differenz (Zeitnachweis − Programm)'), findsOneWidget);
      expect(find.textContaining('Große Abweichung'), findsOneWidget);
      await tippe(find.text('Differenz als Korrektur buchen'));
      expect(find.text('Korrektur eintragen'), findsWidgets);
      expect(find.text('Trotzdem speichern'), findsOneWidget);
      await tippe(find.text('Abbrechen'));

      // Korrektur von Hand
      await tippe(find.widgetWithText(OutlinedButton, 'Korrektur eintragen'));
      await tester.enterText(find.widgetWithText(TextField, 'Korrektur (hh:mm, mit - für Abzug)'), '1:30');
      await settle();
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Speichern')).onPressed, isNull); // Bemerkung fehlt
      await tester.enterText(find.widgetWithText(TextField, 'Bemerkung (Pflicht, z. B. „laut Zeitnachweis 11/2026“)'), 'Testkorrektur');
      await settle();
      await tippe(find.widgetWithText(FilledButton, 'Speichern'));
      await warteAuf(find.text('Gilt ab (Datum)'), weg: true);
      await warteAuf(find.text('Testkorrektur', findRichText: true).hitTestable());
      var rows = (await tester.runAsync(() => db.select(db.entries).get()))!.where((e) => e.type == 'kontokorrektur').toList();
      expect(rows.single.title, 'Testkorrektur');
      expect((jsonDecode(rows.single.data) as Map)['min'], 90);
      expect(find.textContaining('Testkorrektur'), findsOneWidget);

      // Stornieren mit Grund. Erst warten, bis die Liste die neue Korrektur zeigt: auf langsamen Rechnern (CI)
      // kann der Text oben noch aus dem gerade schließenden Dialog stammen.
      await warteAuf(find.text('Gilt ab (Datum)'), weg: true);
      await warteAuf(find.byTooltip('Stornieren'));
      expect(find.byTooltip('Stornieren'), findsOneWidget);
      await tippe(find.byTooltip('Stornieren'));
      await tester.enterText(find.widgetWithText(TextField, 'Grund für das Storno (Pflicht)'), 'Testgrund');
      await settle();
      await tippe(find.widgetWithText(FilledButton, 'Stornieren'));
      await warteAuf(find.text('Korrektur stornieren'), weg: true);
      await warteAuf(find.byTooltip('Stornieren'), weg: true);
      rows = (await tester.runAsync(() => db.select(db.entries).get()))!.where((e) => e.type == 'kontokorrektur').toList();
      expect(((jsonDecode(rows.single.data) as Map)['storno'] as Map)['grund'], 'Testgrund');
      expect(rows.single.deleted, isFalse);
      expect(find.textContaining('Testgrund'), findsOneWidget);
    });
  }
}
