import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/finance_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/features/phone_card.dart';
import 'package:eigene_app/logic/erinnerung.dart';
import 'package:eigene_app/logic/phone_sync.dart';
import 'package:eigene_app/main.dart';
import 'package:eigene_app/platform/phone_bridge.dart';
import 'package:eigene_app/ui/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

// 2.50.0: Rückgängig-Leiste, „Zuletzt und häufig“ im Buchungsformular, Sperrbildschirm-Schutz.
// Geprüft am Handy (390 Punkte breit) und am PC (1400 Punkte). Alle Daten sind erfunden.

class _Bridge extends PhoneBridge {
  bool? privat;
  @override
  bool get available => true;
  @override
  Future<bool> requestNotifications() async => true;
  @override
  Future<void> sync({List<Erinnerung>? reminders, Map<String, List<String>>? widget, Map<String, Object?>? overview, Map<String, String>? format, bool privat = false}) async {
    this.privat = privat;
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final breite in [390.0, 1400.0]) {
    testWidgets('Buchungen: Vorschläge, Löschen und Rückgängig bei Breite $breite', (tester) async {
      tester.view.physicalSize = Size(breite, breite < 500 ? 844 : 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('eigene_app_v250');
      final now = DateTime.now();
      final iso = '${now.year}-${now.month.toString().padLeft(2, '0')}-01';
      await tester.runAsync(() async {
        db = AppDatabase.file(File('${dir.path}/db.sqlite'));
        repo = await Repo.open(db);
        await repo.addChoice('konto', 'Girokonto');
        await repo.addChoice('finKategorie', '🏠 Wohnen');
        await repo.addChoice('finKategorie', '🚗 Auto und Mobilität mit langem Namen');
        for (final (note, cat, sub, amt) in [
          ('Miete', '🏠 Wohnen', 'Kaltmiete', 800.0),
          ('Strom', '🏠 Wohnen', 'Strom und Gas beim Versorger', 90.0),
          ('Tanken', '🚗 Auto und Mobilität mit langem Namen', 'Kraftstoff', 60.0),
        ]) {
          await repo.saveBooking(
              data: BookingsCompanion(
                  date: Value(iso), year: Value(now.year), account: const Value('Girokonto'),
                  category: Value(cat), subcategory: Value(sub), note: Value(note), amount: Value(amt), kind: const Value('Ausgabe')));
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

      Future<void> bis(bool Function() ok) async {
        for (var i = 0; i < 30 && !ok(); i++) {
          await settle();
        }
      }

      await settle();
      await tester.ensureVisible(find.text('Finanzen').last);
      await tester.pump();
      await tester.tap(find.text('Finanzen').last);
      await settle();
      await tester.tap(find.descendant(of: find.byType(TabBar).first, matching: find.text('Buchungen')));
      await settle();
      expect(find.text('Miete'), findsOneWidget);

      // Neue Buchung: Vorschläge über der Kategorie, Tipp setzt Kategorie und Unterkategorie.
      await tester.tap(find.byType(FloatingActionButton).first);
      await bis(() => find.text('Zuletzt und häufig').evaluate().isNotEmpty);
      expect(find.text('Zuletzt und häufig'), findsOneWidget);
      final chip = find.byKey(const ValueKey('vorschlag:🚗 Auto und Mobilität mit langem Namen › Kraftstoff'));
      expect(chip, findsOneWidget);
      // Der Knopf bleibt in der Breite des Formulars (lange Namen enden mit „…“).
      expect(tester.getRect(chip).right, lessThanOrEqualTo(breite));
      await tester.tap(chip);
      await settle();
      expect(find.text('Kraftstoff'), findsWidgets);
      Navigator.of(tester.element(find.text('Zuletzt und häufig'))).pop();
      await settle();

      // Einzelne Buchung löschen, dann rückgängig.
      await tester.tap(find.text('Miete'));
      await settle();
      await tester.tap(find.byTooltip('Löschen'));
      await settle();
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Löschen')));
      await bis(() => find.text('Buchung gelöscht.').evaluate().isNotEmpty);
      expect(find.text('Buchung gelöscht.'), findsOneWidget);
      expect(find.text('Miete'), findsNothing);
      // Am PC eine schmale Leiste in der Mitte, am Handy über die Breite.
      final text = tester.getRect(find.text('Buchung gelöscht.'));
      final knopf = tester.getRect(find.text('Rückgängig'));
      expect(knopf.right, lessThanOrEqualTo(breite));
      if (breite > 700) {
        expect(text.left, greaterThanOrEqualTo((breite - 560) / 2));
        expect(knopf.right, lessThanOrEqualTo((breite + 560) / 2));
      }
      await tester.tap(find.text('Rückgängig'));
      await bis(() => find.text('Miete').evaluate().isNotEmpty);
      expect(find.text('Miete'), findsOneWidget);
      expect(find.text('Rückgängig gemacht.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await settle();

      // Mehrere Buchungen umkategorisieren wäre ein Dialog; hier: mehrere löschen und zurückholen.
      await tester.tap(find.text('Auswählen'));
      await settle();
      await tester.tap(find.text('Miete'));
      await tester.tap(find.text('Strom'));
      await settle();
      await tester.tap(find.text('Löschen'));
      await settle();
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Löschen')));
      await bis(() => find.text('2 Buchungen gelöscht.').evaluate().isNotEmpty);
      expect(find.text('Strom'), findsNothing);
      await tester.tap(find.text('Rückgängig'));
      await bis(() => find.text('Strom').evaluate().isNotEmpty);
      expect(find.text('Miete'), findsOneWidget);
      expect(find.text('Strom'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await settle();
    });

    testWidgets('Erinnerungen: Sperrbildschirm-Schutz und Schlummer-Hinweis bei Breite $breite', (tester) async {
      tester.view.physicalSize = Size(breite, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('r3nk_v250_ui');
      await tester.runAsync(() async {
        db = AppDatabase.file(File('${dir.path}/db.sqlite'));
        repo = await Repo.open(db);
        await repo.setLocalValue(kErinnerungen, '1');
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

      final bridge = _Bridge();
      await tester.pumpWidget(Services(
        repo: repo,
        backup: BackupService(db, File('${dir.path}/db.sqlite')),
        child: MaterialApp(home: Scaffold(body: SingleChildScrollView(child: PhoneCard(bridge: bridge)))),
      ));
      await settle();
      expect(find.text('Inhalt auf dem Sperrbildschirm verbergen'), findsOneWidget);
      expect(find.textContaining('10 Min. später'), findsOneWidget);
      final schalter = find.byKey(const ValueKey('sperrschutz'));
      await tester.ensureVisible(schalter);
      await tester.tap(schalter);
      for (var i = 0; i < 20 && bridge.privat != true; i++) {
        await settle();
      }
      expect(bridge.privat, isTrue);
      expect(await tester.runAsync(() => repo.localValue(kErinnerungPrivat)), '1');
    });
  }
}
