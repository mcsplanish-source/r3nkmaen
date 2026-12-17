import 'dart:io';
import 'dart:ui' show Offset, Size;

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sport_repo.dart';
import 'package:eigene_app/main.dart';
import 'package:flutter/widgets.dart' show SizedBox;
import 'package:flutter/widgets.dart' show ListView, Scrollable;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show BackButton, TabBar;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Sport und Gesamtkalender bei ${size.width.toInt()} Breite ohne Layoutfehler', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('eigene_app_sport_ui');
      final now = DateTime.now();
      String iso(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      await tester.runAsync(() async {
        db = AppDatabase.file(File('${dir.path}/db.sqlite'));
        repo = await Repo.open(db);
        final d = iso(DateTime(now.year, now.month, 2));
        await repo.saveRun(
            data: SportRunsCompanion(
                date: Value(d), kind: const Value('Dauerlauf'), km: const Value(8.2), seconds: const Value(3000),
                pulseAvg: const Value(140), shoes: const Value('Schuh A')));
        await repo.saveSet(
            data: SportSetsCompanion(
                date: Value(d), exercise: const Value('Kreuzheben'), kg: const Value(64), reps: const Value(20), setNo: const Value(1), ord: const Value(1)));
        await repo.saveOtherSport(data: SportOtherCompanion(date: Value(d), sport: const Value('Radfahren'), km: const Value(20)));
      });
      await tester.pumpWidget(EigeneApp(repo: repo, backup: BackupService(db, File('${dir.path}/db.sqlite'))));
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

      Finder tab(String t) => find.descendant(of: find.byType(TabBar).first, matching: find.text(t));
      await settle();
      // Gesamtkalender
      if (size.width < 800) {
        await tester.tap(find.text('Mehr'));
        await settle();
      }
      await tester.tap(find.text('Kalender').last);
      await settle();
      expect(find.text('Reiten / Pferd', skipOffstage: false), findsOneWidget); // Legende steht unter dem Raster
      await tester.tap(find.text('2').first);
      await settle();
      expect(find.text('Dienst ändern'), findsOneWidget);
      expect(find.textContaining('Krafttraining: 1 Sätze'), findsOneWidget);
      await tester.tap(find.text('Dienst ändern'));
      await settle();
      await tester.tap(find.text('Abbrechen'));
      await settle();
      await tester.tapAt(const Offset(5, 5)); // Tagesfenster schließen
      await settle();
      // Sport
      await tester.tap(size.width < 800 ? find.text('Sport').last : find.text('Sport').first);
      await settle();
      expect(find.text('Einheiten gesamt'), findsOneWidget);
      Future<void> openTab(String t) async {
        await tester.ensureVisible(tab(t));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(tab(t));
        await settle();
      }

      await openTab('Vergleich');
      final liste = find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first;
      expect(find.text('Auf einen Blick'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Laufkilometer'), 300, scrollable: liste);
      expect(find.text('Laufkilometer'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Alle Jahre'), 300, scrollable: liste);
      expect(find.text('Alle Jahre'), findsOneWidget);
      await tester.drag(liste, const Offset(0, 3000));
      await settle();
      await tester.tap(find.text('Monate'));
      await settle();
      await tester.scrollUntilVisible(find.text('Einheiten nach Art'), 300, scrollable: liste);
      expect(find.text('Einheiten nach Art'), findsOneWidget);
      await tester.drag(liste, const Offset(0, 3000));
      await settle();
      await tester.tap(find.text('Jahre'));
      await settle();
      await tester.scrollUntilVisible(find.text('Einheiten je Monat'), 300, scrollable: liste);
      expect(find.text('Einheiten je Monat'), findsOneWidget);
      await openTab('Laufen');
      expect(find.textContaining('Dauerlauf'), findsWidgets);
      await tester.tap(find.textContaining('Dauerlauf').first);
      await settle();
      expect(find.text('Lauf bearbeiten'), findsOneWidget);
      await tester.tap(find.text('Abbrechen'));
      await settle();
      await openTab('Kraft');
      await tester.tap(find.textContaining('1 Sätze').first);
      await settle();
      expect(find.textContaining('Kreuzheben'), findsWidgets);
      await tester.tap(find.text('Satz'));
      await settle();
      expect(find.text('Satz eintragen'), findsOneWidget);
      await tester.tap(find.text('Abbrechen'));
      await settle();
      await tester.tap(find.byType(BackButton));
      await settle();
      await openTab('Anderer Sport');
      expect(find.textContaining('Radfahren'), findsWidgets);
      // Seit 2.53.0 steht die Übernahme unter Einstellungen → Datenübernahme.
      expect(find.text('Übernahme', skipOffstage: false), findsNothing);
    });
  }
}
