import 'dart:io';
import 'dart:ui' show Size;

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/finance_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/main.dart';
import 'package:flutter/widgets.dart' show SizedBox;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show AlertDialog, TabBar;

// 2.47.0: Mehrfachauswahl in der Buchungsliste und die einheitliche Löschabfrage. Erfundene Daten.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('Buchungen auswählen und löschen: erst Abfrage, Abbrechen ändert nichts', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await initializeDateFormatting('de_DE');
    late Repo repo;
    late AppDatabase db;
    final dir = Directory.systemTemp.createTempSync('eigene_app_v246');
    final now = DateTime.now();
    final iso = '${now.year}-${now.month.toString().padLeft(2, '0')}-01';
    await tester.runAsync(() async {
      db = AppDatabase.file(File('${dir.path}/db.sqlite'));
      repo = await Repo.open(db);
      await repo.addChoice('konto', 'Girokonto');
      await repo.addChoice('finKategorie', '🏠 Wohnen');
      for (final (note, amt) in [('Miete', 800.0), ('Strom', 90.0), ('Gehalt', 3000.0)]) {
        await repo.saveBooking(
            data: BookingsCompanion(
                date: Value(iso), year: Value(now.year), account: const Value('Girokonto'),
                category: const Value('🏠 Wohnen'), note: Value(note), amount: Value(amt),
                kind: Value(note == 'Gehalt' ? 'Einkommen' : 'Ausgabe')));
      }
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
    await tester.ensureVisible(find.text('Finanzen').last);
    await tester.pump();
    await tester.tap(find.text('Finanzen').last);
    await settle();
    final tab = find.descendant(of: find.byType(TabBar).first, matching: find.text('Buchungen'));
    await tester.tap(tab);
    await settle();
    expect(find.text('Miete'), findsOneWidget);
    await tester.tap(find.text('Auswählen'));
    await settle();
    expect(find.text('0 gewählt'), findsOneWidget);
    await tester.tap(find.text('Miete'));
    await tester.tap(find.text('Strom'));
    await settle();
    expect(find.text('2 gewählt'), findsOneWidget);
    // Löschen: Abfrage, Abbrechen
    await tester.tap(find.text('Löschen'));
    await settle();
    expect(find.text('Wirklich löschen?'), findsOneWidget);
    await tester.tap(find.text('Abbrechen'));
    await settle();
    expect(find.text('Miete'), findsOneWidget);
    expect(find.text('2 gewählt'), findsOneWidget);
    // Löschen: bestätigen
    await tester.tap(find.text('Löschen'));
    await settle();
    await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Löschen')));
    for (var i = 0; i < 20 && (find.text('Miete').evaluate().isNotEmpty || find.text('Strom').evaluate().isNotEmpty); i++) {
      await settle();
    }
    expect(find.text('Miete'), findsNothing);
    expect(find.text('Strom'), findsNothing);
    expect(find.text('Gehalt'), findsOneWidget);
    expect(find.text('Auswählen'), findsOneWidget);
  });
}
