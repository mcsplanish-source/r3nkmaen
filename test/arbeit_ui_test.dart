import 'dart:io';
import 'dart:ui' show Size;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/work_repo.dart';
import 'package:eigene_app/main.dart';
import 'package:flutter/widgets.dart' show Scrollable, SizedBox;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show TabBar;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Arbeit bei ${size.width.toInt()} Breite: alle Reiter ohne Layoutfehler', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('eigene_app_arbeit');
      final now = DateTime.now();
      String iso(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      await tester.runAsync(() async {
        db = AppDatabase.file(File('${dir.path}/db.sqlite'));
        repo = await Repo.open(db);
        await repo.seedWork();
        await repo.putEntry('wk-jahr-2026', jahrType, '2026', {'startMin': 600, 'restVJ': 6000, 'jahr': 14400, 'stichMonat': 10});
        await repo.saveWorkDay(iso(DateTime(now.year, now.month, 2)), change: 'Urlaub', note: 'Test');
        await repo.saveWorkDay(iso(DateTime(now.year, now.month, 3)), planned: 'Urlaub');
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
      await tester.ensureVisible(find.text('Arbeit').last);
      await tester.pump();
      await tester.tap(find.text('Arbeit').last);
      await settle();
      expect(find.textContaining('Stundenkonto heute'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Nächste 7 Tage'), 300, scrollable: find.byType(Scrollable).last);
      expect(find.text('Nächste 7 Tage'), findsOneWidget);
      Future<void> openTab(String t) async {
        await tester.ensureVisible(tab(t));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(tab(t));
        await settle();
      }

      await openTab('Kalender');
      expect(find.text('Zeitraum'), findsOneWidget);
      // Tippen: Schnellwahl der Dienste
      await tester.tap(find.textContaining('KW').first);
      await settle();
      expect(find.text('Tauschen / kopieren'), findsOneWidget);
      expect(find.text('Weitere Angaben'), findsOneWidget);
      await tester.tapAt(const Offset(5, 5));
      await settle();
      // Lange drücken: Mehrfachauswahl
      await tester.longPress(find.textContaining('KW').at(1));
      await settle();
      expect(find.text('1 Tag gewählt'), findsOneWidget);
      await tester.tap(find.byTooltip('Auswahl beenden'));
      await settle();
      expect(find.text('1 Tag gewählt'), findsNothing);
      // Zeitraum: Wochentage und Vorschau
      await tester.tap(find.text('Zeitraum'));
      await settle();
      expect(find.textContaining('geändert.'), findsOneWidget);
      expect(find.text('Zurück auf Plan'), findsOneWidget);
      await tester.tap(find.text('Abbrechen'));
      await settle();
      await openTab('Urlaub & Konten');
      expect(find.text('Urlaubskonto je Monat', skipOffstage: false), findsOneWidget);
      await openTab('Auswertung');
      expect(find.textContaining('Monatsübersicht'), findsOneWidget);
      await openTab('Dienste & Einstellungen');
      expect(find.text('Werte je Jahr'), findsOneWidget);
      // Seit 2.53.0 steht die Übernahme unter Einstellungen → Datenübernahme.
      expect(find.text('Übernahme', skipOffstage: false), findsNothing);
    });
  }
}
