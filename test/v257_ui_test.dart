// 2.57.0: Jahresrückblick, Knopf „Als PDF“, Reiter Bestleistungen im Sport. Alle Daten sind erfunden.
import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sport_repo.dart';
import 'package:eigene_app/features/rueckblick_page.dart';
import 'package:eigene_app/features/sport/bestleistungen_page.dart';
import 'package:eigene_app/logic/rueckblick.dart' show RbArt;
import 'package:eigene_app/main.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'reiten_ui_test.dart' show settle, tabText;

String _iso(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final heute = DateTime.now();
  final jetztJahr = heute.year;

  Future<Repo> pumpApp(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await initializeDateFormatting('de_DE');
    late Repo repo;
    late AppDatabase db;
    final dir = Directory.systemTemp.createTempSync('eigene_app_v257');
    await tester.runAsync(() async {
      db = AppDatabase.file(File('${dir.path}/db.sqlite'));
      repo = await Repo.open(db);
      // Vorjahr: 10 km in 51:40; dieses Jahr am 1. Januar schneller (neue Bestleistung)
      await repo.saveRun(data: SportRunsCompanion(date: Value('${jetztJahr - 1}-05-01'), km: const Value(10), seconds: const Value(3100)));
      await repo.saveRun(data: SportRunsCompanion(date: Value('$jetztJahr-01-01'), km: const Value(10), seconds: const Value(3000)));
      await repo.saveRun(data: SportRunsCompanion(date: Value('${jetztJahr - 1}-06-01'), km: const Value(21.2), seconds: const Value(7300)));
      for (final (d, kg, reps) in [('${jetztJahr - 1}-02-03', 100.0, 5), ('${jetztJahr - 1}-02-10', 107.5, 3)]) {
        await repo.saveSet(data: SportSetsCompanion(
            date: Value(d), exercise: const Value('Kreuzheben mit sehr langem Namen'), kg: Value(kg), reps: Value(reps), ord: const Value(1), setNo: const Value(1)));
      }
      await repo.saveOtherSport(data: SportOtherCompanion(date: Value(_iso(heute)), sport: const Value('Radfahren'), km: const Value(42), seconds: const Value(5400)));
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

  void nichtsAbgeschnitten(WidgetTester tester, Finder bereich) {
    for (final e in find.descendant(of: bereich, matching: find.byType(RichText)).evaluate()) {
      final p = e.renderObject! as RenderParagraph;
      expect(p.didExceedMaxLines, isFalse, reason: 'abgeschnitten: ${p.text.toPlainText()}');
    }
  }

  Finder art(String t) => find.descendant(of: find.byType(SegmentedButton<RbArt>), matching: find.text(t));

  String zeitraum(WidgetTester tester) => tester.widget<Text>(find.byKey(const ValueKey('rb-zeitraum'))).data!;

  for (final size in [const Size(390, 844), const Size(1400, 900)]) {
    final w = size.width.toInt();

    testWidgets('Jahresrückblick $w: Kacheln, Monate, neue Bestleistung, PDF-Knopf, blättern', (tester) async {
      await pumpApp(tester, size);
      final karte = find.text('Ganzer Rückblick');
      await tester.scrollUntilVisible(karte, 300, scrollable: find.byType(Scrollable).last);
      await settle(tester);
      await tester.tap(karte);
      await settle(tester);
      expect(art('Jahr'), findsOneWidget);
      expect(find.byKey(const ValueKey('rb-pdf')), findsOneWidget);
      await tester.tap(art('Jahr'));
      await settle(tester);
      expect(zeitraum(tester), 'Jahr $jetztJahr');
      for (final k in ['rb-finanzen', 'rb-sport', 'rb-reiten', 'rb-arbeit']) {
        expect(find.byKey(ValueKey(k)), findsOneWidget);
        nichtsAbgeschnitten(tester, find.byKey(ValueKey(k)));
      }
      expect(find.textContaining('Vorjahr: '), findsWidgets);
      expect(find.textContaining('Dieses Jahr bisher'), findsOneWidget);
      final liste = find.descendant(of: find.byType(RueckblickAnsicht), matching: find.byType(Scrollable)).first;
      await tester.scrollUntilVisible(find.byKey(const ValueKey('rb-bestleistungen')), 300, scrollable: liste);
      await settle(tester);
      expect(find.byKey(const ValueKey('rb-monate')), findsOneWidget);
      expect(find.text('Jan.'), findsOneWidget);
      expect(find.textContaining('Laufen · 10 km'), findsOneWidget);
      expect(find.textContaining('0:50:00 am 1.1.$jetztJahr · vorher 0:51:40'), findsOneWidget);
      nichtsAbgeschnitten(tester, find.byType(RueckblickAnsicht));
      // Ein Tipp öffnet den Lauf
      await tester.tap(find.textContaining('Laufen · 10 km'));
      await settle(tester);
      expect(find.text('Lauf bearbeiten'), findsOneWidget);
      await tester.tap(find.text('Abbrechen'));
      await settle(tester);

      await tester.drag(liste, const Offset(0, 3000));
      await settle(tester);
      await tester.tap(find.byTooltip('Jahr davor'));
      await settle(tester);
      expect(zeitraum(tester), 'Jahr ${jetztJahr - 1}');
      expect(find.text('Dieses Jahr'), findsOneWidget);
      expect(find.byKey(const ValueKey('rb-bestleistungen')), findsNothing, reason: 'im Vorjahr gab es nichts davor');
      await tester.tap(art('Monat'));
      await settle(tester);
      expect(zeitraum(tester), 'Januar ${jetztJahr - 1}');
      expect(find.byKey(const ValueKey('rb-monate')), findsNothing);
      await tester.tap(art('Jahr'));
      await settle(tester);
      await tester.tap(find.text('Dieses Jahr'));
      await settle(tester);
      expect(zeitraum(tester), 'Jahr $jetztJahr');
      nichtsAbgeschnitten(tester, find.byType(RueckblickAnsicht));
    });

    testWidgets('Bestleistungen $w: Reiter, Strecken, Rekorde, Kraft, anderer Sport, Jahr wählen, Eintrag öffnen', (tester) async {
      await pumpApp(tester, size);
      await tester.tap(size.width < 800 ? find.text('Sport').last : find.text('Sport').first);
      await settle(tester);
      await tester.ensureVisible(tabText('Bestleistungen'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(tabText('Bestleistungen'));
      await settle(tester);
      expect(find.byType(BestleistungenTab), findsOneWidget);
      expect(find.byKey(const ValueKey('bl-strecken')), findsOneWidget);
      expect(find.text('10 km'), findsOneWidget);
      expect(find.text('Halbmarathon'), findsOneWidget);
      expect(find.text('0:50:00'), findsOneWidget);
      expect(find.textContaining('2. 0:51:40'), findsWidgets);
      nichtsAbgeschnitten(tester, find.byType(BestleistungenTab));

      final liste = find.descendant(of: find.byType(BestleistungenTab), matching: find.byType(Scrollable)).first;
      final kraft = find.text('Kreuzheben mit sehr langem Namen');
      await tester.scrollUntilVisible(kraft, 300, scrollable: liste);
      await settle(tester);
      expect(find.textContaining('Schwerstes Gewicht: 107,5 kg'), findsOneWidget);
      await tester.tap(kraft);
      await settle(tester);
      expect(find.text('Geschätztes Maximum (1 Wdh.)'), findsOneWidget);
      expect(find.text('118,3 kg'), findsOneWidget);
      nichtsAbgeschnitten(tester, find.byType(BestleistungenTab));
      await tester.scrollUntilVisible(find.text('Radfahren'), 300, scrollable: liste);
      await settle(tester);
      expect(find.textContaining('Längste Strecke: 42 km'), findsOneWidget);

      // Nur das laufende Jahr: keine Kraft, 10 km nur ein Platz
      await tester.drag(liste, const Offset(0, 5000));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('bl-jahr')));
      await settle(tester);
      await tester.tap(find.text('$jetztJahr').last);
      await settle(tester);
      expect(find.byKey(const ValueKey('bl-kraft')), findsNothing);
      expect(find.textContaining('2. 0:51:40'), findsNothing);
      expect(find.text('Halbmarathon'), findsNothing);

      // Ein Tipp öffnet den Lauf
      await tester.tap(find.text('0:50:00').first);
      await settle(tester);
      expect(find.text('Lauf bearbeiten'), findsOneWidget);
      await tester.tap(find.text('Abbrechen'));
      await settle(tester);
    });
  }
}
