// 2.53.0: Reiter „Jahr“ in Sport und Reiten, Datenübernahme in den Einstellungen. Alle Daten sind erfunden.
import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sport_repo.dart';
import 'package:eigene_app/features/datenuebernahme_page.dart';
import 'package:eigene_app/features/reiten/rides_page.dart';
import 'package:eigene_app/features/rueckblick_page.dart' show RbKachel;
import 'package:eigene_app/features/settings_page.dart';
import 'package:eigene_app/features/sport/sportjahr_page.dart';
import 'package:eigene_app/main.dart';
import 'package:eigene_app/ui/shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'reiten_ui_test.dart' show settle, tabText;
import 'support/passt_check.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(ladeEchteSchriften);

  Future<Repo> pumpApp(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await initializeDateFormatting('de_DE');
    late Repo repo;
    late AppDatabase db;
    final dir = Directory.systemTemp.createTempSync('eigene_app_v253');
    await tester.runAsync(() async {
      db = AppDatabase.file(File('${dir.path}/db.sqlite'));
      repo = await Repo.open(db);
      final j = DateTime.now().year;
      await repo.saveRun(data: SportRunsCompanion(date: Value('$j-01-02'), km: const Value(8.4), seconds: const Value(2700), kind: const Value('Dauerlauf')));
      await repo.saveRun(data: SportRunsCompanion(date: Value('$j-01-03'), km: const Value(12), seconds: const Value(5600)));
      final hid = await repo.saveHorse(data: const HorsesCompanion(name: Value('Fuchsstute Bella')));
      await repo.saveRide(data: RidesCompanion(date: Value('$j-01-03'), horseId: Value(hid), minutes: const Value(45)));
      await repo.saveRide(data: RidesCompanion(date: Value('$j-01-04'), horseId: Value(hid), minutes: const Value(60)));
    });
    await tester.pumpWidget(EigeneApp(repo: repo, backup: BackupService(db, File('${dir.path}/db.sqlite'))));
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(() => db.close());
      await tester.pump(const Duration(milliseconds: 50));
    });
    await settle(tester);
    return repo;
  }

  Future<void> reiter(WidgetTester tester, String name) async {
    await tester.ensureVisible(tabText(name));
    await tester.pump();
    await tester.tap(tabText(name));
    await settle(tester);
  }

  for (final size in [const Size(390, 844), const Size(1400, 900)]) {
    final w = size.width.toInt();
    final j = DateTime.now().year;

    testWidgets('Sport → Jahr $w: Kästchen, Kennzahlen, Tippen öffnet', (tester) async {
      await pumpApp(tester, size);
      Shell.navigate!(5);
      await settle(tester);
      expect(find.text('Übernahme'), findsNothing);
      await reiter(tester, 'Jahr');
      expect(find.byType(SportJahrTab), findsOneWidget);
      expect(find.text('Sportjahr $j'), findsOneWidget);
      final erster = find.byKey(ValueKey('sj-$j-01-01'));
      final juli = find.byKey(ValueKey('sj-$j-07-01'));
      expect(erster, findsOneWidget);
      expect(find.byKey(ValueKey('sj-$j-12-31')), findsOneWidget);
      if (w >= 900) {
        // PC: das ganze Jahr in einer Fläche, Juli rechts vom Januar und ganz sichtbar
        expect(tester.getTopLeft(juli).dx, greaterThan(tester.getTopLeft(erster).dx + 300));
        expect(tester.getRect(find.byKey(ValueKey('sj-$j-12-31'))).right, lessThanOrEqualTo(size.width));
      } else {
        // Handy: Monate untereinander, Juli weiter unten
        expect(tester.getTopLeft(juli).dy, greaterThan(tester.getTopLeft(erster).dy + 200));
        expect(tester.getSize(erster).width, greaterThanOrEqualTo(18), reason: 'groß genug zum Tippen');
        for (final k in ['sj-$j-01-31', 'sj-$j-02-28', 'sj-$j-12-31']) {
          expect(tester.getRect(find.byKey(ValueKey(k))).right, lessThanOrEqualTo(size.width));
        }
      }
      final liste = find.descendant(of: find.byType(SportJahrTab), matching: find.byType(Scrollable)).first;
      await tester.scrollUntilVisible(find.text('Längste Serie'), 300, scrollable: liste);
      await settle(tester);
      expect(find.descendant(of: find.byType(RbKachel), matching: find.text('3 Tage')), findsOneWidget); // 2.1. bis 4.1.
      expect(abgeschnitteneTexte(tester, mitHerkunft: true), isEmpty);
      await tester.drag(liste, const Offset(0, 5000));
      await settle(tester);
      // Art „Laufen“: nur zwei Tage
      await tester.tap(find.widgetWithText(ChoiceChip, 'Laufen'));
      await settle(tester);
      expect(find.text('Laufen $j'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Längste Serie'), 300, scrollable: liste);
      await settle(tester);
      expect(find.descendant(of: find.byType(RbKachel), matching: find.text('2 Tage')), findsOneWidget);
      await tester.drag(liste, const Offset(0, 5000));
      await settle(tester);
      // Ein Lauf an einem Tag: Tippen öffnet den Lauf
      await tester.ensureVisible(find.byKey(ValueKey('sj-$j-01-02')));
      await tester.tap(find.byKey(ValueKey('sj-$j-01-02')));
      await settle(tester);
      expect(find.text('Lauf bearbeiten'), findsOneWidget);
      await tester.tap(find.text('Abbrechen'));
      await settle(tester);
      // Zwei Einheiten am 3.1.: Auswahl, dann Lauf öffnen
      await tester.drag(liste, const Offset(0, 5000));
      await settle(tester);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Alles'));
      await settle(tester);
      await tester.ensureVisible(find.byKey(ValueKey('sj-$j-01-03')));
      await tester.tap(find.byKey(ValueKey('sj-$j-01-03')));
      await settle(tester);
      expect(find.textContaining('2 Einheiten, zusammen'), findsOneWidget);
      expect(find.text('Reiten'), findsWidgets);
      await tester.tap(find.text('Dauerlauf 12 km').evaluate().isEmpty ? find.text('Lauf 12 km') : find.text('Dauerlauf 12 km'));
      await settle(tester);
      expect(find.text('Lauf bearbeiten'), findsOneWidget);
      await tester.tap(find.text('Abbrechen'));
      await settle(tester);
      // Vorjahr: leer
      await tester.drag(liste, const Offset(0, 5000));
      await settle(tester);
      final zurueck = tester.widget<IconButton>(find.ancestor(of: find.byIcon(Icons.chevron_left), matching: find.byType(IconButton)).first);
      expect(zurueck.onPressed, isNull, reason: 'kein Vorjahr ohne Daten');
    });

    testWidgets('Reiten → Jahr $w: startet mit Reiten', (tester) async {
      await pumpApp(tester, size);
      Shell.navigate!(1);
      await settle(tester);
      expect(find.text('Übernahme'), findsNothing);
      await reiter(tester, 'Jahr');
      expect(find.text('Reiten $j'), findsOneWidget);
      final liste = find.descendant(of: find.byType(SportJahrTab), matching: find.byType(Scrollable)).first;
      await tester.scrollUntilVisible(find.text('Längste Serie'), 300, scrollable: liste);
      await settle(tester);
      expect(find.descendant(of: find.byType(RbKachel), matching: find.text('2 Tage')), findsOneWidget);
      await tester.drag(liste, const Offset(0, 5000));
      await settle(tester);
      await tester.ensureVisible(find.byKey(ValueKey('sj-$j-01-04')));
      await tester.tap(find.byKey(ValueKey('sj-$j-01-04')));
      await settle(tester);
      expect(find.byType(RideEditPage), findsOneWidget, reason: 'Reiteinheit offen');
      expect(abgeschnitteneTexte(tester, mitHerkunft: true), isEmpty);
    });

    testWidgets('Einstellungen → Datenübernahme $w: alle Bereiche öffnen', (tester) async {
      await pumpApp(tester, size);
      for (final i in [6, 7, 8]) {
        Shell.navigate!(i);
        await settle(tester);
        expect(find.text('Übernahme'), findsNothing, reason: Shell.destLabel(i));
      }
      Shell.navigate!(4);
      await settle(tester);
      final knopf = find.text('Datenübernahme öffnen');
      await tester.scrollUntilVisible(knopf, 300,
          scrollable: find.descendant(of: find.byType(SettingsPage), matching: find.byType(Scrollable)).first);
      await tester.ensureVisible(knopf);
      await settle(tester);
      await tester.tap(knopf);
      await settle(tester);
      expect(find.byType(DatenuebernahmePage), findsOneWidget);
      expect(find.text('Wofür ist das?'), findsOneWidget);
      const erwartet = {
        'Finanzen': 'Money-Manager-Export einlesen',
        'Arbeit': 'Arbeit aus Excel einlesen',
        'Sport': 'Sport aus Excel einlesen',
        'Reiten': 'Reittagebuch aus Excel übernehmen',
        'Haushalt': 'Haushalt-Excel einlesen',
        'Kalender aus Kal3nder': 'Aus Kal3nder übernehmen',
      };
      expect(uebernahmeBereiche.map((b) => b.titel), erwartet.keys);
      final liste = find.descendant(of: find.byType(DatenuebernahmePage), matching: find.byType(Scrollable)).first;
      for (final e in erwartet.entries) {
        final titel = find.descendant(of: find.byType(DatenuebernahmePage), matching: find.text(e.key));
        await tester.scrollUntilVisible(titel, 300, scrollable: liste);
        await tester.ensureVisible(titel);
        await settle(tester);
        expect(abgeschnitteneTexte(tester, mitHerkunft: true), isEmpty);
        await tester.tap(titel);
        await settle(tester);
        expect(find.text(e.value), findsWidgets, reason: e.key);
        if (e.key == 'Finanzen') {
          expect(find.textContaining('Einstellungen aus der Auswertung'), findsOneWidget);
          await tester.scrollUntilVisible(find.text('Pferd-Zuordnung'), 300, scrollable: find.byType(Scrollable).last);
        }
        await tester.tap(find.byType(BackButton).last);
        await settle(tester);
      }
    });
  }
}
