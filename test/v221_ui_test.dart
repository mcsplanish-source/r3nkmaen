import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/finance_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/features/finanzen/accounts_page.dart';
import 'package:eigene_app/ui/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

// Alle Daten in diesen Tests sind erfunden.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Konten bei ${size.width.toInt()} Breite: Kredit eingeben, Löschen mit und ohne Buchungen', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('r3nk_v221_ui');
      await tester.runAsync(() async {
        db = AppDatabase.file(File('${dir.path}/db.sqlite'));
        repo = await Repo.open(db);
        await repo.addChoice('konto', 'Girokonto');
        await repo.addChoice('konto', 'Kreditkonto');
        await repo.saveBooking(
            data: const BookingsCompanion(
                date: Value('2026-01-02'), year: Value(2026), account: Value('Girokonto'), category: Value('Essen'), amount: Value(5), kind: Value('Ausgabe')));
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
        child: const MaterialApp(home: Scaffold(body: AccountsPage())),
      ));
      await settle();
      expect(find.text('Girokonto'), findsOneWidget);

      // Kredit: Die Tastatur muss ein Minuszeichen anbieten, und der Betrag lässt sich speichern.
      await tester.tap(find.text('Kreditkonto'));
      await settle();
      final startFeld = find.widgetWithText(TextField, 'Kontostand vor der ersten Buchung (€)');
      final keyboard = tester.widget<TextField>(startFeld).keyboardType;
      expect(keyboard.signed, isTrue);
      await tester.enterText(startFeld, '-5000');
      await tester.tap(find.text('Speichern'));
      await warteAuf(find.textContaining('−5.000,00'));
      expect(find.textContaining('im Minus (Kredit)'), findsWidgets);

      // Konto mit Buchungen: Löschen wird abgelehnt, mit verständlicher Erklärung im Dialog.
      await tester.tap(find.text('Girokonto'));
      await settle();
      await tester.ensureVisible(find.text('Konto löschen'));
      await settle();
      await tester.tap(find.text('Konto löschen'));
      await settle();
      await tester.tap(find.text('Löschen'));
      await warteAuf(find.textContaining('kann nicht gelöscht werden'));
      expect(find.textContaining('kann nicht gelöscht werden'), findsOneWidget);
      expect(find.text('Girokonto'), findsWidgets);
      await tester.tap(find.text('Abbrechen'));
      await settle();

      // Konto ohne Buchungen lässt sich löschen.
      await tester.tap(find.text('Kreditkonto'));
      await settle();
      await tester.ensureVisible(find.text('Konto löschen'));
      await settle();
      await tester.tap(find.text('Konto löschen'));
      await settle();
      await tester.tap(find.text('Löschen'));
      await warteAuf(find.text('Kreditkonto'), weg: true);
      expect(find.text('Kreditkonto'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
