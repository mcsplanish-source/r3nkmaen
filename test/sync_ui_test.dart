import 'dart:io';
import 'dart:ui' show Size;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/main.dart';
import 'package:flutter/widgets.dart' show SizedBox, Scrollable;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Abgleich-Seite und Konfliktliste öffnen ohne Fehler', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await initializeDateFormatting('de_DE');
    late Repo repo;
    late AppDatabase db;
    final dir = Directory.systemTemp.createTempSync('eigene_app_sync');
    await tester.runAsync(() async {
      db = AppDatabase.file(File('${dir.path}/db.sqlite'));
      repo = await Repo.open(db);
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

    await settle();
    await tester.tap(find.text('Mehr'));
    await settle();
    await tester.tap(find.text('Einstellungen'));
    await settle();
    await tester.scrollUntilVisible(find.text('Abgleich öffnen'), 300, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.text('Abgleich öffnen'));
    await settle();
    await tester.tap(find.text('Abgleich öffnen'));
    await settle();
    expect(find.text('Abgleich-Datei erstellen'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Konfliktliste'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Konfliktliste'));
    await settle();
    expect(find.textContaining('Keine offenen Konflikte'), findsOneWidget);
  });
}
