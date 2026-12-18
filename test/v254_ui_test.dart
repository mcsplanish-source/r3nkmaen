// 2.54.0: Reiter anordnen in Finanzen, Arbeit, Sport, Haushalt, Reiten. Alle Daten sind erfunden.
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/main.dart';
import 'package:eigene_app/ui/shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'reiten_ui_test.dart' show settle;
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
    final dir = Directory.systemTemp.createTempSync('eigene_app_v254');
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
    await settle(tester);
    return repo;
  }

  List<String> reiterNamen(WidgetTester tester) => [
        for (final t in tester.widgetList<Tab>(find.descendant(of: find.byType(TabBar).first, matching: find.byType(Tab), skipOffstage: false)))
          t.text!
      ];

  Future<void> zuAnordnen(WidgetTester tester) async {
    final t = find.descendant(of: find.byType(TabBar).first, matching: find.text('Reiter anordnen'));
    await tester.ensureVisible(t);
    await tester.pump();
    await tester.tap(t);
    await settle(tester);
  }

  const bereiche = {
    5: ['Sport', 'Übersicht', 'Laufen', 'Kraft', 'Anderer Sport', 'Leistungen', 'Bestleistungen', 'Jahr', 'Vergleich'],
    6: ['Finanzen', 'Übersicht', 'Buchungen', 'Jahresbericht', 'Verlauf', 'Vergleich', 'Budget', 'Sparziele', 'Konten', 'Prüfung'],
    7: ['Arbeit', 'Heute', 'Kalender', 'Urlaub & Konten', 'Auswertung', 'Dienste & Einstellungen'],
    8: ['Haushalt', 'PKW', 'Arzt & Versicherung', 'Aufgaben'],
    1: ['Reiten', 'Tagebuch', 'Pferde', 'Kalender', 'Turniere', 'Wissen', 'Auswertung', 'Jahr'],
  };

  for (final size in [const Size(390, 844), const Size(1400, 900)]) {
    final w = size.width.toInt();

    testWidgets('Alle fünf Rubriken $w: Standardreihenfolge, am Ende „Reiter anordnen“, Bereich lässt sich öffnen', (tester) async {
      await pumpApp(tester, size);
      for (final e in bereiche.entries) {
        Shell.navigate!(e.key);
        await settle(tester);
        expect(reiterNamen(tester), [...e.value.skip(1), 'Reiter anordnen'], reason: e.value.first);
        await zuAnordnen(tester);
        expect(find.text('Zurücksetzen'), findsOneWidget);
        expect(find.byType(Switch), findsNWidgets(e.value.length - 1), reason: e.value.first);
        expect(abgeschnitteneTexte(tester, mitHerkunft: true), isEmpty, reason: e.value.first);
      }
    });

    testWidgets('Sport $w: verschieben, ausblenden, bleibt nach Neustart erhalten, Zurücksetzen', (tester) async {
      final repo = await pumpApp(tester, size);
      Shell.navigate!(5);
      await settle(tester);
      await zuAnordnen(tester);
      // „Jahr“ nach vorn (war Platz 7)
      for (var i = 0; i < 6; i++) {
        await tester.ensureVisible(find.byKey(const ValueKey('reiter-hoch-jahr')));
        await tester.tap(find.byKey(const ValueKey('reiter-hoch-jahr')));
        await settle(tester);
      }
      expect(reiterNamen(tester), ['Jahr', 'Übersicht', 'Laufen', 'Kraft', 'Anderer Sport', 'Leistungen', 'Bestleistungen', 'Vergleich', 'Reiter anordnen']);
      // „Kraft“ ausblenden
      await tester.ensureVisible(find.byKey(const ValueKey('reiter-zeigen-kraft')));
      await tester.tap(find.byKey(const ValueKey('reiter-zeigen-kraft')));
      await settle(tester);
      expect(reiterNamen(tester), ['Jahr', 'Übersicht', 'Laufen', 'Anderer Sport', 'Leistungen', 'Bestleistungen', 'Vergleich', 'Reiter anordnen']);
      expect(find.text('Zurücksetzen'), findsOneWidget, reason: 'Anordnen-Bereich bleibt offen');
      final gespeichert = await tester.runAsync(() => repo.localValue('reiter:sport'));
      expect(gespeichert, isNotEmpty);

      // Rubrik verlassen und wiederkommen: Reihenfolge gilt weiter
      Shell.navigate!(7);
      await settle(tester);
      Shell.navigate!(5);
      await settle(tester);
      expect(reiterNamen(tester).first, 'Jahr');
      expect(reiterNamen(tester), isNot(contains('Kraft')));

      // Zurücksetzen
      await zuAnordnen(tester);
      await tester.ensureVisible(find.byKey(const ValueKey('reiter-zuruecksetzen')));
      await tester.tap(find.byKey(const ValueKey('reiter-zuruecksetzen')));
      await settle(tester);
      expect(reiterNamen(tester), ['Übersicht', 'Laufen', 'Kraft', 'Anderer Sport', 'Leistungen', 'Bestleistungen', 'Jahr', 'Vergleich', 'Reiter anordnen']);
      expect(await tester.runAsync(() => repo.localValue('reiter:sport')), isEmpty);
    });

    testWidgets('Finanzen $w: gespeicherte Reihenfolge und Ausblenden werden beim Start gelesen', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('eigene_app_v254b');
      await tester.runAsync(() async {
        db = AppDatabase.file(File('${dir.path}/db.sqlite'));
        repo = await Repo.open(db);
        await repo.setLocalValue('reiter:finanzen', 'konten,uebersicht,buchungen,jahresbericht,verlauf,vergleich,budget,sparziele,pruefung|verlauf');
      });
      await tester.pumpWidget(EigeneApp(repo: repo, backup: BackupService(db, File('${dir.path}/db.sqlite'))));
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(milliseconds: 50));
        await tester.runAsync(() => db.close());
        await tester.pump(const Duration(milliseconds: 50));
      });
      await settle(tester);
      Shell.navigate!(6);
      await settle(tester);
      expect(reiterNamen(tester),
          ['Konten', 'Übersicht', 'Buchungen', 'Jahresbericht', 'Vergleich', 'Budget', 'Sparziele', 'Prüfung', 'Reiter anordnen']);
    });
  }
}
