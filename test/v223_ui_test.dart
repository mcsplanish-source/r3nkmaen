import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/features/arbeit/leave_tab.dart';
import 'package:eigene_app/features/nav_layout_card.dart';
import 'package:eigene_app/logic/nav_layout.dart';
import 'package:eigene_app/ui/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

// Alle Daten in diesen Tests sind erfunden.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Urlaubsplanung bei ${size.width.toInt()} Breite: planen, als genommen eintragen, löschen', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('r3nk_v223_ui');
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

      await tester.pumpWidget(Services(
        repo: repo,
        backup: BackupService(db, File('${dir.path}/db.sqlite')),
        child: const MaterialApp(home: Scaffold(body: WorkLeaveTab())),
      ));
      await warteAuf(find.text('Urlaubsplanung'));
      expect(find.text('Urlaubsplanung'), findsOneWidget);
      expect(find.text('Noch keine Urlaubspläne.'), findsOneWidget);

      await tester.ensureVisible(find.text('Neue Planung'));
      await settle();
      await tester.tap(find.text('Neue Planung'));
      await settle();
      expect(find.text('Vorschau'), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, 'Name (z. B. Sommerurlaub)'), 'Testurlaub');
      await tester.ensureVisible(find.text('Freie Tage auslassen'));
      await settle();
      await tester.tap(find.text('Freie Tage auslassen')); // auch freie Tage, damit der Test nicht vom Datum abhängt
      await settle();
      await tester.tap(find.text('Planen'));
      await warteAuf(find.text('Als genommen eintragen'));
      expect(find.text('Als genommen eintragen'), findsOneWidget);
      final rows = (await tester.runAsync(() => db.select(db.entries).get()))!.where((e) => e.type == 'urlaubplan' && !e.deleted);
      expect(rows.single.title, 'Testurlaub');

      await tester.ensureVisible(find.text('Als genommen eintragen'));
      await settle();
      await tester.tap(find.text('Als genommen eintragen'));
      await settle();
      await tester.tap(find.text('Eintragen'));
      await warteAuf(find.text('genommen'));
      expect(find.text('genommen'), findsOneWidget);

      await tester.ensureVisible(find.text('Plan entfernen'));
      await settle();
      await tester.tap(find.text('Plan entfernen'));
      await settle();
      await tester.tap(find.text('Löschen'));
      await warteAuf(find.text('Plan entfernen'), weg: true);
      expect(find.text('Plan entfernen'), findsNothing);
      expect(find.text('Noch keine Urlaubspläne.', skipOffstage: false), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Navigation einstellen: Platz unten tauschen und speichern', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late Repo repo;
    late AppDatabase db;
    final dir = Directory.systemTemp.createTempSync('r3nk_v223_nav');
    await tester.runAsync(() async {
      db = AppDatabase.file(File('${dir.path}/db.sqlite'));
      repo = await Repo.open(db);
    });
    addTearDown(() async {
      NavLayout.current.value = NavLayout.standard;
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(() => db.close());
      await tester.pump(const Duration(milliseconds: 50));
    });
    await tester.pumpWidget(Services(
      repo: repo,
      backup: BackupService(db, File('${dir.path}/db.sqlite')),
      child: const MaterialApp(home: Scaffold(body: SingleChildScrollView(child: NavLayoutCard()))),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    expect(NavLayout.current.value.unten, [0, 6, 7, 5]);
    // Sport (vierter Platz) einen Platz nach unten: wandert ins Menü „Mehr“, Reiten rückt nach oben.
    final down = find.byTooltip('Nach unten');
    await tester.tap(down.at(3));
    await tester.pump(const Duration(milliseconds: 300));
    expect(NavLayout.current.value.unten, [0, 6, 7, 1]);
    String? saved;
    for (var i = 0; i < 40 && saved == null; i++) {
      saved = await tester.runAsync<String?>(() => repo.localValue(NavLayout.key));
      if (saved == null) await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    }
    expect(saved, NavLayout.current.value.encode());
    expect(tester.takeException(), isNull);
  });
}
