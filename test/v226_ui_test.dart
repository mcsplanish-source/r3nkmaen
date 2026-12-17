import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sport_repo.dart';
import 'package:eigene_app/features/sport/leistungen_page.dart';
import 'package:eigene_app/features/sport/sport_lists.dart';
import 'package:eigene_app/logic/leistung.dart';
import 'package:eigene_app/ui/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

// Alle Daten in diesen Tests sind erfunden.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Repo repo;
  late AppDatabase db;
  late Directory dir;

  Future<void> start(WidgetTester tester, Widget body) async {
    await initializeDateFormatting('de_DE');
    tester.view.physicalSize = const Size(700, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    dir = Directory.systemTemp.createTempSync('r3nk_v226_ui');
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
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> bis(WidgetTester tester, bool Function() ok) async {
    for (var i = 0; i < 40 && !ok(); i++) {
      await settle(tester);
    }
  }

  Widget app(Widget body) => Services(
        repo: repo,
        backup: BackupService(db, File('${dir.path}/db.sqlite')),
        child: MaterialApp(home: Scaffold(body: body)),
      );

  testWidgets('Lauf planen: erscheint als GEPLANT, zählt nicht, lässt sich löschen', (tester) async {
    await start(tester, const SizedBox());
    await tester.pumpWidget(app(const RunsTab()));
    await settle(tester);
    await tester.tap(find.text('Planen'));
    await settle(tester);
    expect(find.text('Lauf planen'), findsOneWidget);
    expect(find.textContaining('zählt nicht in Statistik'), findsOneWidget);
    await tester.tap(find.text('Speichern'));
    await bis(tester, () => find.text('GEPLANT').evaluate().isNotEmpty);
    expect(find.text('GEPLANT'), findsOneWidget);
    expect(find.textContaining('0 Läufe'), findsOneWidget); // zählende Läufe
    expect(find.textContaining('1 geplant'), findsOneWidget);

    // Antippen, auf „Erledigt“ stellen würde zählen; hier löschen
    await tester.tap(find.text('GEPLANT'));
    await settle(tester);
    expect(find.text('Geplanten Lauf bearbeiten'), findsOneWidget);
    await tester.tap(find.text('Löschen'));
    await settle(tester);
    expect(find.text('Wirklich löschen?'), findsOneWidget);
    await tester.tap(find.descendant(of: find.widgetWithText(AlertDialog, 'Wirklich löschen?'), matching: find.text('Löschen')));
    await bis(tester, () => find.text('GEPLANT').evaluate().isEmpty);
    expect(find.text('GEPLANT'), findsNothing);
  });

  testWidgets('Geplanten Lauf als erledigt eintragen: zählt danach', (tester) async {
    await start(tester, const SizedBox());
    await tester.runAsync(() => repo.saveRun(
        data: const SportRunsCompanion(date: Value('2026-12-20'), km: Value(10), seconds: Value(3000), state: Value('geplant'), kind: Value('Dauerlauf'))));
    await tester.pumpWidget(app(const RunsTab()));
    await bis(tester, () => find.text('GEPLANT').evaluate().isNotEmpty);
    await tester.tap(find.text('GEPLANT'));
    await settle(tester);
    await tester.tap(find.text('Erledigt'));
    await settle(tester);
    await tester.tap(find.text('Speichern'));
    await bis(tester, () => find.text('GEPLANT').evaluate().isEmpty);
    expect(find.textContaining('1 Läufe'), findsOneWidget);
  });

  testWidgets('Leistungen: vier Zonenspalten, gültige markiert, Verlauf mit Vorher-nachher', (tester) async {
    await start(tester, const SizedBox());
    await tester.runAsync(() async {
      await repo.setSetting(Profil.keyGeburt, '1985-06-15');
      await repo.setSetting(Profil.keyGeschlecht, 'm');
      await repo.setSetting(Profil.keyGroesse, '180');
      Future<void> w(String kind, String date, double v, [String src = 'Eigene']) =>
          repo.saveMetric(data: SportMetricsCompanion(date: Value(date), kind: Value(kind), value: Value(v), source: Value(src)));
      await w(kGewicht, '2026-01-10', 82);
      await w(kGewicht, '2026-11-10', 78.5);
      await w(kRuhepuls, '2026-11-10', 50);
      await w(kHfmax, '2026-11-01', 190, 'Test');
      await w(kLthr, '2026-11-12', 160, 'Test');
      await w(kLt1, '2026-10-01', 140, 'Labor');
      await w(kLt2, '2026-10-01', 165, 'Labor');
    });
    await tester.pumpWidget(app(const LeistungenTab()));
    await bis(tester, () => find.text('Labor ✓').evaluate().isNotEmpty);
    expect(find.text('Berechnet'), findsOneWidget);
    expect(find.text('Test'), findsWidgets);
    expect(find.text('Labor ✓'), findsOneWidget);
    expect(find.text('Frei'), findsOneWidget);
    expect(find.textContaining('41 Jahre (geboren'), findsOneWidget);
    expect(find.textContaining('78,5 kg'), findsWidgets);
    expect(find.textContaining('So wird gerechnet'), findsWidgets); // Zonen und Belastung
    // Abweichung Labor gegen berechnet wird benannt
    expect(find.textContaining('laut Labor'), findsWidgets);
    await tester.scrollUntilVisible(find.textContaining('82,0 kg → 78,5 kg'), 400, scrollable: find.byType(Scrollable).first);
    expect(find.textContaining('82,0 kg → 78,5 kg'), findsOneWidget);
  });
}
