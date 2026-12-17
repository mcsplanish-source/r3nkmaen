import 'dart:io';
import 'dart:ui' show Size;

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/finance_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/main.dart';
import 'package:flutter/widgets.dart' show EditableText, SizedBox;
import 'package:flutter/widgets.dart' show ListView, Scrollable;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show TabBar;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Finanzen bei ${size.width.toInt()} Breite: alle Reiter ohne Layoutfehler', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('eigene_app_fin');
      final now = DateTime.now();
      final iso = '${now.year}-${now.month.toString().padLeft(2, '0')}-01';
      await tester.runAsync(() async {
        db = AppDatabase.file(File('${dir.path}/db.sqlite'));
        repo = await Repo.open(db);
        await repo.addChoice('konto', 'Girokonto');
        await repo.addChoice('konto', 'Tagesgeld');
        await repo.addChoice('finKategorie', '🏠 Aufenhalt');
        Future<void> add(String kind, double amt, {String? cat, String? note, String? to}) =>
            repo.saveBooking(
                data: BookingsCompanion(
                    date: Value(iso), year: Value(now.year), account: const Value('Girokonto'),
                    category: Value(cat), note: Value(note), amount: Value(amt), kind: Value(kind),
                    toAccount: Value(to)));
        await add('Einkommen', 3000, cat: '💰 Einkommen', note: 'Gehalt');
        await add('Ausgabe', 800, cat: '🏠 Aufenhalt', note: 'Miete');
        await add('Transfer', 500, to: 'Tagesgeld');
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
      await tester.ensureVisible(find.text('Finanzen').last);
      await tester.pump();
      await tester.tap(find.text('Finanzen').last);
      await settle();
      expect(find.text('Einnahmen'), findsWidgets);
      expect(find.textContaining('3.000,00 €'), findsWidgets);
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -250));
      await settle();
      expect(find.textContaining('🏠 Aufenhalt'), findsWidgets);
      await tester.scrollUntilVisible(find.textContaining('Verteilung der Ausgaben'), 300, scrollable: find.byType(Scrollable).last);
      expect(find.textContaining('Verteilung der Ausgaben'), findsOneWidget);
      await tester.tap(tab('Buchungen'));
      await settle();
      expect(find.text('Miete'), findsOneWidget);
      await tester.tap(find.text('Miete'));
      await settle();
      expect(find.text('Buchung bearbeiten'), findsOneWidget);
      // Kopieren: neue Buchung mit denselben Werten, Datum heute; Speichern legt eine zweite Miete an.
      await tester.scrollUntilVisible(find.text('Kopieren'), 300, scrollable: find.byType(Scrollable).last);
      await tester.tap(find.text('Kopieren'));
      await settle();
      expect(find.text('Buchung kopieren'), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is EditableText && w.controller.text.startsWith('800')), findsOneWidget);
      // Seit 2.51 steht das Belege-Feld vor den Knöpfen: erst hinscrollen.
      await tester.scrollUntilVisible(find.text('Speichern'), 300, scrollable: find.byType(Scrollable).last);
      await tester.ensureVisible(find.text('Speichern'));
      await tester.pump();
      await tester.tap(find.text('Speichern'));
      // Speichern läuft in echter Zeit: auf das Schließen des Dialogs warten (CI ist manchmal langsam).
      for (var i = 0; i < 20 && find.text('Buchung kopieren').evaluate().isNotEmpty; i++) {
        await settle();
      }
      await settle();
      expect(find.text('Miete'), findsAtLeastNWidgets(2));
      await tester.tap(find.text('Miete').first);
      await settle();
      expect(find.text('Buchung bearbeiten'), findsOneWidget);
      await tester.tap(find.byTooltip('Zurück'));
      await settle();
      Future<void> openTab(String t) async {
        await tester.ensureVisible(tab(t));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(tab(t));
        await settle();
      }

      await openTab('Jahresbericht');
      expect(find.textContaining('Jahresbericht'), findsWidgets);
      expect(find.text('Überschuss'), findsWidgets);
      await tester.scrollUntilVisible(find.textContaining('Einnahmen und Ausgaben je Monat'), 300, scrollable: find.byType(Scrollable).last);
      expect(find.textContaining('Einnahmen und Ausgaben je Monat'), findsOneWidget);
      await openTab('Verlauf');
      expect(find.textContaining('je Monat'), findsWidgets);
      await openTab('Vergleich');
      final liste = find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first;
      expect(find.text('Auf einen Blick'), findsOneWidget);
      expect(find.text('Kennzahlen'), findsOneWidget);
      expect(find.text('Sparquote'), findsWidgets);
      await tester.tap(find.text('Monate'));
      await settle();
      expect(find.text('Einnahmen, Ausgaben, Überschuss'), findsOneWidget);
      await tester.scrollUntilVisible(find.textContaining('Ausgaben je Kategorie'), 300, scrollable: liste);
      expect(find.textContaining('Ausgaben je Kategorie'), findsOneWidget);
      await tester.drag(liste, const Offset(0, 3000));
      await settle();
      await tester.tap(find.text('Jahre'));
      await settle();
      expect(find.textContaining('je Monat'), findsWidgets);
      await openTab('Budget');
      expect(find.textContaining('Budget Soll / Ist'), findsOneWidget);
      expect(find.text('Budgets bearbeiten'), findsOneWidget);
      await openTab('Prüfung');
      expect(find.textContaining('Anzahl Buchungen'), findsOneWidget);
      await openTab('Konten');
      expect(find.text('Girokonto'), findsOneWidget);
      expect(find.textContaining('900,00 €'), findsWidgets); // 3000 - 800 - 800 (Kopie) - 500
      await openTab('Übernahme');
      expect(find.text('Money-Manager-Export einlesen'), findsOneWidget);
      expect(find.textContaining('Einstellungen aus der Auswertung'), findsOneWidget);
    });
  }
}
