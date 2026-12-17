import 'dart:io';
import 'dart:ui' show Size;

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sport_repo.dart';
import 'package:eigene_app/data/work_repo.dart';
import 'package:eigene_app/features/rueckblick_page.dart';
import 'package:eigene_app/main.dart';
import 'package:flutter/widgets.dart' show Scrollable, SizedBox;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show ListView, Switch, TabBar;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Auswertungen bei ${size.width.toInt()} Breite: alle Reiter ohne Layoutfehler', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('eigene_app_ausw');
      final now = DateTime.now();
      String iso(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      await tester.runAsync(() async {
        db = AppDatabase.file(File('${dir.path}/db.sqlite'));
        repo = await Repo.open(db);
        await repo.seedWork();
        await repo.putEntry('wk-jahr-2026', jahrType, '2026', {'startMin': 600, 'restVJ': 6000, 'jahr': 14400, 'stichMonat': 10});
        await repo.saveWorkDay(iso(DateTime(now.year, now.month, 2)), change: 'Urlaub', note: 'Test');
        await repo.saveRun(data: SportRunsCompanion(date: Value(iso(DateTime(now.year, now.month, 3))), km: const Value(8)));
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
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
          await tester.pump(const Duration(milliseconds: 300));
        }
      }

      Finder tab(String t) => find.descendant(of: find.byType(TabBar).first, matching: find.text(t));
      await settle();
      if (size.width < 800) {
        await tester.tap(find.text('Mehr'));
        await settle();
      }
      await tester.tap(find.text('Auswertungen').last);
      await settle();
      await settle();
      // Erster Reiter ist seit 2.50 der Rückblick; der Monatsdruck folgt.
      expect(find.byType(RueckblickAnsicht), findsOneWidget);
      await tester.ensureVisible(tab('Monatsdruck'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(tab('Monatsdruck'));
      await settle();
      await settle();
      expect(find.textContaining('Monatsansicht'), findsOneWidget);
      expect(find.text('PDF speichern'), findsOneWidget);
      expect(find.text('Excel speichern'), findsOneWidget);
      Future<void> openTab(String t) async {
        await tester.ensureVisible(tab(t));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(tab(t));
        await settle();
        await settle();
      }

      await openTab('Jahresübersicht');
      expect(find.textContaining('Jahresübersicht ${now.year}'), findsOneWidget);
      await tester.tap(find.byType(Switch));
      await settle();
      expect(await tester.runAsync(() => repo.setting('jahresuebersichtSport')), '1');
      await openTab('Vorjahresvergleich');
      expect(find.text('Arbeitszeit'), findsOneWidget);
      await openTab('Jahreswechsel');
      await tester.scrollUntilVisible(find.textContaining('Datensicherung anlegen'), 300, scrollable: find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first);
      await tester.ensureVisible(find.textContaining('Datensicherung anlegen'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.textContaining('Datensicherung anlegen'));
      await settle();
      final es = await tester.runAsync(() => db.select(db.entries).get());
      expect(es!.where((e) => e.type == 'jwcheck'), hasLength(1));
      await openTab('Jahresmappe');
      expect(find.textContaining('Jahresmappe ${now.year}'), findsWidgets);
    });
  }
}
