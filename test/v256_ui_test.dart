// 2.56.0: Sortieren in Laufen, Kraft und Anderer Sport, zusammen mit dem Filter. Alle Daten sind erfunden.
import 'dart:io';
import 'dart:ui' show Size;

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sport_repo.dart';
import 'package:eigene_app/logic/sport_sortierung.dart';
import 'package:eigene_app/main.dart';
import 'package:flutter/widgets.dart' show SizedBox, ValueKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show CheckedPopupMenuItem, TextField;

import 'reiten_ui_test.dart' show settle, tabText;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<Repo> pumpApp(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await initializeDateFormatting('de_DE');
    late Repo repo;
    late AppDatabase db;
    final dir = Directory.systemTemp.createTempSync('eigene_app_v256');
    await tester.runAsync(() async {
      db = AppDatabase.file(File('${dir.path}/db.sqlite'));
      repo = await Repo.open(db);
      for (final (d, kind, km, sec, hr) in const [
        ('2026-03-02', 'Dauerlauf', 10.0, 3300, 152), // 5:30
        ('2026-03-09', 'Tempolauf', 8.0, 2240, 168), // 4:40
        ('2026-03-16', 'Dauerlauf', 12.0, 3480, 145), // 4:50
      ]) {
        await repo.saveRun(
            data: SportRunsCompanion(
                date: Value(d), kind: Value(kind), km: Value(km), seconds: Value(sec), pulseAvg: Value(hr), state: const Value('erledigt')));
      }
      for (final (d, kg) in const [('2026-02-03', 90.0), ('2026-02-10', 110.0), ('2026-02-17', 70.0)]) {
        await repo.saveSet(data: SportSetsCompanion(
            date: Value(d), exercise: const Value('Kniebeuge'), kg: Value(kg), reps: const Value(5), ord: const Value(1), setNo: const Value(1)));
      }
      for (final (d, sport, sec) in const [('2026-04-01', 'Schwimmen', 2700), ('2026-04-05', 'Radfahren', 7200)]) {
        await repo.saveOtherSport(data: SportOtherCompanion(date: Value(d), sport: Value(sport), seconds: Value(sec)));
      }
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

  Future<void> oeffne(WidgetTester tester, String reiter) async {
    await tester.ensureVisible(tabText(reiter));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(tabText(reiter));
    await settle(tester);
  }

  /// Reihenfolge der Texte [t] von oben nach unten.
  List<String> reihenfolge(WidgetTester tester, List<String> t) {
    double y(String x) => tester.getTopLeft(find.textContaining(x).first).dy;
    return [...t]..sort((a, b) => y(a).compareTo(y(b)));
  }

  Future<void> waehle<T>(WidgetTester tester, String key, String label) async {
    await tester.tap(find.byKey(ValueKey(key)));
    await settle(tester);
    // Das Menü öffnet bei der gewählten Zeile; Zeilen davor liegen ggf. außerhalb.
    final zeile = find.widgetWithText(CheckedPopupMenuItem<T>, label);
    await tester.ensureVisible(zeile);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(zeile);
    await settle(tester);
  }

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Sport ${size.width.toInt()}: Sortieren in Laufen, Kraft, Anderer Sport, gemerkt', (tester) async {
      final repo = await pumpApp(tester, size);
      await tester.tap(size.width < 800 ? find.text('Sport').last : find.text('Sport').first);
      await settle(tester);

      await oeffne(tester, 'Laufen');
      // Die Wahl gilt in der laufenden App weiter; daher hier ausdrücklich setzen.
      await waehle<LaufSortierung>(tester, 'lauf-sortierung', LaufSortierung.datumNeu.label);
      expect(reihenfolge(tester, ['16.03.2026', '09.03.2026', '02.03.2026']), ['16.03.2026', '09.03.2026', '02.03.2026']);

      await waehle<LaufSortierung>(tester, 'lauf-sortierung', 'Pace, schnellste zuerst');
      expect(reihenfolge(tester, ['16.03.2026', '09.03.2026', '02.03.2026']), ['09.03.2026', '16.03.2026', '02.03.2026']);
      String? gemerkt;
      await tester.runAsync(() async => gemerkt = await repo.setting(laufSortierungKey));
      expect(gemerkt, LaufSortierung.paceSchnell.key);

      await waehle<LaufSortierung>(tester, 'lauf-sortierung', 'Ø HF, niedrigste zuerst');
      expect(reihenfolge(tester, ['16.03.2026', '09.03.2026', '02.03.2026']), ['16.03.2026', '02.03.2026', '09.03.2026']);

      await oeffne(tester, 'Kraft');
      await waehle<KraftSortierung>(tester, 'kraft-sortierung', 'Gewicht, schwerstes zuerst');
      expect(reihenfolge(tester, ['03.02.2026', '10.02.2026', '17.02.2026']), ['10.02.2026', '03.02.2026', '17.02.2026']);
      expect(find.textContaining('schwerster Satz 110'), findsOneWidget);

      await oeffne(tester, 'Anderer Sport');
      await waehle<AndereSortierung>(tester, 'andere-sortierung', 'Dauer, kürzeste zuerst');
      expect(reihenfolge(tester, ['Radfahren', 'Schwimmen']), ['Schwimmen', 'Radfahren']);

      // Zurück zu Laufen: Sortierung bleibt, Filter dazu
      await oeffne(tester, 'Laufen');
      expect(find.text(LaufSortierung.hfNiedrig.label), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, 'km von'), '9');
      await settle(tester);
      expect(find.textContaining('09.03.2026'), findsNothing);
      expect(reihenfolge(tester, ['16.03.2026', '02.03.2026']), ['16.03.2026', '02.03.2026']);
      await tester.tap(find.text('Filter zurücksetzen'));
      await settle(tester);
      expect(find.text(LaufSortierung.hfNiedrig.label), findsOneWidget);
    });
  }
}
