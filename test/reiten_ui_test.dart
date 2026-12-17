import 'dart:io';
import 'dart:ui' show Size;

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/main.dart';
import 'package:flutter/widgets.dart' show SizedBox, Scrollable;
import 'package:material_ui/material_ui.dart' show TextField;
import 'package:material_ui/material_ui.dart' show TabBar;
import 'package:eigene_app/features/sport/sportjahr_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<Repo> pumpApp(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await initializeDateFormatting('de_DE');
    late Repo repo;
    late AppDatabase db;
    final dir = Directory.systemTemp.createTempSync('eigene_app_reiten');
    await tester.runAsync(() async {
      db = AppDatabase.file(File('${dir.path}/db.sqlite'));
      repo = await Repo.open(db);
      final hid = await repo.saveHorse(
          data: HorsesCompanion(name: const Value('Testpferd'), status: const Value('fest betreut')));
      final today = DateTime.now();
      final iso = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      await repo.saveRide(
          data: RidesCompanion(
              date: Value(iso), horseId: Value(hid), kind: const Value('Dressur'), minutes: const Value(45),
              focus: const Value('Schenkelweichen'), nextFocus: const Value('Mehr Raum geben')));
      await repo.saveHealth(horseId: hid, kind: 'Hufschmied', lastOn: '2020-01-01', intervalWeeks: 8);
      await repo.saveEntry(type: 'lektion', title: 'Schulterherein', data: '{"sitz":"gerade"}');
      await repo.saveEntry(
          type: 'checkliste', title: 'Turnier',
          data: '{"groups":[{"title":"Pferd","items":["Trense","Sattel"]}],"done":[]}');
    });
    await tester.pumpWidget(EigeneApp(
        repo: repo, backup: BackupService(db, File('${dir.path}/db.sqlite'))));
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(() => db.close());
      await tester.pump(const Duration(milliseconds: 50));
    });
    await settle(tester);
    return repo;
  }

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Reiten bei ${size.width.toInt()} Breite: alle Reiter ohne Layoutfehler', (tester) async {
      await pumpApp(tester, size);
      // Hinweis auf Startseite: Hufschmied überfällig
      expect(find.textContaining('Hufschmied'), findsWidgets);
      if (size.width < 800) {
        await tester.tap(find.text('Mehr'));
        await settle(tester);
      }
      await tester.tap(find.text('Reiten').last);
      await settle(tester);
      expect(find.textContaining('Schenkelweichen'), findsOneWidget);

      await tester.tap(tabText('Pferde'));
      await settle(tester);
      expect(find.text('Testpferd'), findsOneWidget);
      await tester.tap(find.text('Testpferd'));
      await settle(tester);
      expect(find.text('Stammdaten'), findsOneWidget);
      // Die Maske zeigt die gespeicherten Stammdaten (nicht leer) und nimmt einen Zuchtnamen an
      expect(find.widgetWithText(TextField, 'Testpferd'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Vollständiger Zuchtname'), findsOneWidget);
      await tester.tap(find.text('Gesundheit'));
      await settle(tester);
      expect(find.text('Hufschmied'), findsOneWidget);
      await tester.tap(find.text('Einheiten'));
      await settle(tester);
      expect(find.textContaining('1 Einheiten'), findsOneWidget);
      await tester.tap(find.byTooltip('Zurück'));
      await settle(tester);

      for (final tab in ['Kalender', 'Turniere', 'Wissen', 'Auswertung', 'Jahr']) {
        await tester.tap(tabText(tab));
        await settle(tester);
      }
      expect(find.byType(SportJahrTab), findsOneWidget);
      expect(find.text('Übernahme', skipOffstage: false), findsNothing);
      await tester.ensureVisible(tabText('Wissen'));
      await tester.pump();
      await tester.tap(tabText('Wissen'));
      await settle(tester);
      await tester.tap(find.text('Lektionen & Übungen'));
      await settle(tester);
      expect(find.text('Schulterherein'), findsOneWidget);
      await tester.tap(find.text('Schulterherein'));
      await settle(tester);
      expect(find.text('Takt'), findsOneWidget);
    });
  }

  testWidgets('Einheit bearbeiten: Fokus der letzten Einheit wird gezeigt, Speichern ändert', (tester) async {
    final repo = await pumpApp(tester, const Size(412, 915));
    await tester.tap(find.text('Mehr'));
    await settle(tester);
    await tester.tap(find.text('Reiten').last);
    await settle(tester);
    await tester.tap(find.textContaining('Schenkelweichen'));
    await settle(tester);
    expect(find.text('Einheit bearbeiten'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Speichern'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Speichern'));
    // Speichern läuft in echter Zeit: erst warten, bis die Maske geschlossen ist, und erst dann die Datenbank lesen
    // (ein Lesen mitten im Speichern ließ den Test gelegentlich hängen).
    for (var i = 0; i < 40 && find.text('Einheit bearbeiten').evaluate().isNotEmpty; i++) {
      await settle(tester);
    }
    expect(find.text('Einheit bearbeiten'), findsNothing);
    final rides = await tester.runAsync(() => repo.watchRides().first);
    expect(rides!.length, 1);
  });
}

Finder tabText(String t) => find.descendant(of: find.byType(TabBar).first, matching: find.text(t));

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
    await tester.pump(const Duration(milliseconds: 300));
  }
}
