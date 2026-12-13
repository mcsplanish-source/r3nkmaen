import 'dart:io';
import 'dart:ui' show Offset, Size;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/kalender_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/logic/kalender/recurrence.dart';
import 'package:eigene_app/logic/kalender/termin.dart';
import 'package:eigene_app/main.dart';
import 'package:flutter/widgets.dart' show SizedBox, ValueKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Scrollable;
import 'package:intl/date_symbol_data_local.dart';

// Alle Daten in diesen Tests sind erfunden.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Termine in Start und Kalender bei ${size.width.toInt()} Breite', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('r3nk_v217_ui');
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      await tester.runAsync(() async {
        db = AppDatabase.file(File('${dir.path}/db.sqlite'));
        repo = await Repo.open(db);
        await repo.saveTermin(Termin(
            id: '',
            title: 'Probetermin heute',
            start: today.add(const Duration(hours: 23, minutes: 30)),
            end: today.add(const Duration(hours: 23, minutes: 45)),
            categoryId: 'kat-privat'));
        await repo.saveTermin(Termin(
            id: '',
            title: 'Serie am Zweiten',
            start: DateTime(now.year, now.month, 2, 18),
            end: DateTime(now.year, now.month, 2, 19),
            location: 'Halle',
            recurrence: const Recurrence(freq: RecurrenceFreq.monthly)));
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

      /// Speichern läuft im Test in echter Zeit: warten, bis der Dialog zu ist.
      Future<void> settleUntilGone(String title) async {
        for (var i = 0; i < 20 && find.text(title).evaluate().isNotEmpty; i++) {
          await settle();
        }
        expect(find.text(title), findsNothing);
      }

      await settle();
      // Startseite: unter „Nächste Termine“ mit Uhrzeit
      expect(find.textContaining('23:30–23:45 Probetermin heute'), findsWidgets);
      expect(find.text('＋ Termin'), findsOneWidget);

      // Kalender
      if (size.width < 800) {
        await tester.tap(find.text('Mehr'));
        await settle();
      }
      await tester.tap(find.text('Kalender').last);
      await settle();
      expect(find.text('Kategorien', skipOffstage: false), findsOneWidget);
      expect(find.text('Termine:', skipOffstage: false), findsOneWidget); // Legende der Kategorien (unter dem Raster)
      await tester.tap(find.text('2').first);
      await settle();
      expect(find.text('Serie am Zweiten'), findsWidgets); // Balken im Monat und Zeile im Tagesblatt
      expect(find.text('18:00–19:00 · Halle · Serie'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Serientermin öffnen, nur diesen ändern
      await tester.tap(find.text('Serie am Zweiten').last);
      await settle();
      expect(find.text('Termin bearbeiten'), findsOneWidget);
      expect(find.textContaining('Serie: monatlich am 2.'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('termin-titel')), 'Einmal anders');
      await tester.tap(find.text('Speichern'));
      await settle();
      expect(find.text('Nur dieser Termin'), findsOneWidget);
      await tester.tap(find.text('Nur dieser Termin'));
      await settle();
      await settleUntilGone('Termin bearbeiten');
      await tester.tap(find.text('2').first);
      await settle();
      expect(find.text('Einmal anders'), findsWidgets);
      expect(find.text('Serie am Zweiten'), findsNothing);
      await tester.tapAt(const Offset(5, 5)); // Tagesblatt schließen
      await settle();

      // Neuer Termin über den Knopf über dem Monat
      await tester.scrollUntilVisible(find.text('Neu'), 300, scrollable: find.byType(Scrollable).first);
      await settle();
      await tester.tap(find.text('Neu'));
      await settle();
      await tester.tap(find.text('Termin').last);
      await settle();
      expect(find.text('Neuer Termin'), findsOneWidget);
      await tester.tap(find.text('Speichern'));
      await settle();
      expect(find.text('Bitte einen Titel eingeben.'), findsOneWidget);
      // Uhrzeit tippen: „1430“ wird 14:30, das Ende rückt auf 15:30
      await tester.enterText(find.byKey(const ValueKey('termin-bis')), '0900');
      await tester.enterText(find.byKey(const ValueKey('termin-von')), '1430');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await settle();
      expect(find.text('14:30'), findsOneWidget);
      expect(find.text('15:30'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('termin-bis')), '99');
      await tester.tap(find.text('Speichern'));
      await settle();
      expect(find.textContaining('Uhrzeit als Stunden:Minuten'), findsOneWidget);
      await tester.enterText(find.byKey(const ValueKey('termin-bis')), '16');
      await settle();
      await tester.enterText(find.byKey(const ValueKey('termin-titel')), 'Neu angelegt');
      await tester.tap(find.text('Speichern'));
      await settle();
      await settleUntilGone('Neuer Termin');
      // Die Zelle von heute kann nach dem Scrollen unter der Titelleiste liegen (z. B. an einem Sonntag): in die Mitte holen
      await tester.ensureVisible(find.text('${today.day}').first);
      await tester.pump();
      await tester.tap(find.text('${today.day}').first);
      await settle();
      expect(find.text('Neu angelegt'), findsWidgets);
      await tester.tapAt(const Offset(5, 5));
      await settle();
      expect(tester.takeException(), isNull);

      // Kategorien-Seite
      await tester.scrollUntilVisible(find.text('Kategorien'), 300, scrollable: find.byType(Scrollable).first);
      await settle();
      await tester.tap(find.text('Kategorien'));
      await settle();
      expect(find.text('Terminkategorien'), findsOneWidget);
      expect(find.text('Lehrgang / Fortbildung'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
