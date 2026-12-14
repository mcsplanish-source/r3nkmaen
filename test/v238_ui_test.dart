import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/features/kalender/termin_edit.dart';
import 'package:eigene_app/logic/kalender/termin.dart';
import 'package:eigene_app/features/tasks_page.dart';
import 'package:eigene_app/data/kalender_repo.dart';
import 'package:eigene_app/ui/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

// Alle Daten in diesen Tests sind erfunden.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Erinnerung je Aufgabe und Termin bei ${size.width.toInt()} Breite', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('r3nk_v238_ui');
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
          child: MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (c) => Column(children: [
                  TextButton(onPressed: () => editTask(c), child: const Text('Aufgabe neu')),
                  TextButton(onPressed: () => editTermin(c), child: const Text('Termin neu')),
                ]),
              ),
            ),
          ),
        ),
      );
      await settle();

      // Aufgabe: 2 Tage vorher um 18:00
      await tippe(find.text('Aufgabe neu'));
      await warteAuf(find.text('Neue Aufgabe'));
      await tester.enterText(find.widgetWithText(TextField, 'Aufgabe'), 'Steuer');
      expect(find.text('Standard laut Einstellungen'), findsOneWidget);
      expect(find.text('Eine Zeit vor dem Beginn'), findsNothing); // Aufgaben haben keinen Beginn
      await tippe(find.text('Standard laut Einstellungen'));
      await tippe(find.text('Am Tag oder Tage vorher, um …').last);
      expect(find.byKey(const ValueKey('erinnerung-tage')), findsOneWidget);
      await tippe(find.byKey(const ValueKey('erinnerung-tage')));
      await tippe(find.text('2 Tage vorher').last);
      expect(find.text('08:00 Uhr'), findsOneWidget);
      await tippe(find.text('Speichern'));
      await warteAuf(find.text('Neue Aufgabe'), weg: true);
      var tasks = <dynamic>[];
      await tester.runAsync(() async => tasks = await repo.watchTasks().first);
      expect(tasks.single.title, 'Steuer');
      expect(tasks.single.reminder, 't:2:480');

      // Termin: 1 Stunde vor dem Beginn; ganztägig fällt die Wahl zurück auf Standard
      await tippe(find.text('Termin neu'));
      await warteAuf(find.text('Neuer Termin'));
      await tester.enterText(find.byKey(const ValueKey('termin-titel')), 'Zahnarzt');
      await tippe(find.text('Standard laut Einstellungen'));
      await tippe(find.text('Eine Zeit vor dem Beginn').last);
      expect(find.text('30 Min. vorher'), findsOneWidget);
      await tippe(find.byKey(const ValueKey('erinnerung-minuten')));
      await tippe(find.text('1 Std. vorher').last);
      await tippe(find.text('Speichern'));
      await warteAuf(find.text('Neuer Termin'), weg: true);
      var termine = <Termin>[];
      await tester.runAsync(() async => termine = await repo.termine());
      expect(termine.single.title, 'Zahnarzt');
      expect(termine.single.reminder, 'v:60');

      // Termin ganztägig machen: „Zeit vor dem Beginn“ gibt es dann nicht mehr
      await tippe(find.text('Termin neu'));
      await warteAuf(find.text('Neuer Termin'));
      await tester.enterText(find.byKey(const ValueKey('termin-titel')), 'Urlaub');
      await tippe(find.text('Ganztägig'));
      await tippe(find.text('Standard laut Einstellungen'));
      expect(find.text('Eine Zeit vor dem Beginn'), findsNothing);
      await tippe(find.text('Keine Erinnerung').last);
      await tippe(find.text('Speichern'));
      await warteAuf(find.text('Neuer Termin'), weg: true);
      await tester.runAsync(() async => termine = await repo.termine());
      expect(termine.firstWhere((t) => t.title == 'Urlaub').reminder, 'aus');
      expect(tester.takeException(), isNull);
    });
  }
}
