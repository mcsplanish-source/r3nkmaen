import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Size;

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/finance_repo.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sparziel_repo.dart';
import 'package:eigene_app/features/reiten/pferdebild.dart';
import 'package:eigene_app/features/rueckblick_page.dart';
import 'package:eigene_app/logic/finance.dart';
import 'package:eigene_app/logic/sparziel.dart';
import 'package:eigene_app/main.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'reiten_ui_test.dart' show settle, tabText;
import 'v240_test.dart' show testFoto;

// Alle Daten in diesen Tests sind erfunden.

String _iso(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Uint8List foto;
  setUpAll(() => foto = testFoto(w: 800, h: 600));
  tearDown(() => bildAuswahlFuerTests = null);

  Future<Repo> pumpApp(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await initializeDateFormatting('de_DE');
    late Repo repo;
    late AppDatabase db;
    final dir = Directory.systemTemp.createTempSync('eigene_app_v250');
    await tester.runAsync(() async {
      db = AppDatabase.file(File('${dir.path}/db.sqlite'));
      repo = await Repo.open(db);
      final heute = DateTime.now();
      final hid = await repo.saveHorse(data: const HorsesCompanion(name: Value('Testpferd mit sehr langem Namen')));
      await repo.saveRide(data: RidesCompanion(date: Value(_iso(heute)), horseId: Value(hid), minutes: const Value(45)));
      await repo.saveBooking(
          data: BookingsCompanion(date: Value(_iso(heute)), year: Value(heute.year), amount: const Value(1234567.89), kind: const Value(kindIncome), account: const Value('Giro'), category: const Value('Gehalt')));
      await repo.saveBooking(
          data: BookingsCompanion(date: Value(_iso(heute)), year: Value(heute.year), amount: const Value(42.5), account: const Value('Giro'), category: const Value('Lebensmittel und Haushaltswaren')));
      await repo.saveSparziel(Sparziel(
          id: '', name: 'Urlaub am Meer mit langem Namen', betrag: 1500, ziel: _iso(DateTime(heute.year + 1, 6, 1)), start: _iso(DateTime(heute.year, heute.month, 1))));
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

  Future<void> warteAuf(WidgetTester tester, Finder f) async {
    for (var i = 0; i < 40 && f.evaluate().isEmpty; i++) {
      await settle(tester);
    }
    expect(f, findsWidgets);
  }

  /// Kein Text in [bereich] ist abgeschnitten oder mit „…“ gekürzt.
  void nichtsAbgeschnitten(WidgetTester tester, Finder bereich) {
    for (final e in find.descendant(of: bereich, matching: find.byType(RichText)).evaluate()) {
      final p = e.renderObject! as RenderParagraph;
      expect(p.didExceedMaxLines, isFalse, reason: 'abgeschnitten: ${p.text.toPlainText()}');
    }
  }

  Future<void> zuFinanzen(WidgetTester tester, Size size) async {
    await tester.ensureVisible(find.text('Finanzen').last);
    await tester.pump();
    await tester.tap(find.text('Finanzen').last);
    await settle(tester);
  }

  Future<void> reiter(WidgetTester tester, String name) async {
    await tester.ensureVisible(tabText(name));
    await tester.pump();
    await tester.tap(tabText(name));
    await settle(tester);
  }

  for (final size in [const Size(390, 844), const Size(1400, 900)]) {
    final w = size.width.toInt();

    testWidgets('Rückblick $w: Kacheln vollständig, Woche und Monat, blättern', (tester) async {
      await pumpApp(tester, size);
      // Startseite: Karte „Rückblick“ (am Handy weiter unten)
      final karte = find.text('Ganzer Rückblick');
      await tester.scrollUntilVisible(karte, 300, scrollable: find.byType(Scrollable).last);
      await settle(tester);
      nichtsAbgeschnitten(tester, find.byType(RueckblickKarte));
      await tester.tap(karte);
      await settle(tester);
      expect(find.byType(RueckblickAnsicht), findsOneWidget);
      for (final k in ['rb-finanzen', 'rb-sport', 'rb-reiten', 'rb-arbeit']) {
        expect(find.byKey(ValueKey(k)), findsOneWidget);
        nichtsAbgeschnitten(tester, find.byKey(ValueKey(k)));
      }
      final spalten = RbKacheln.spalten(size.width - 24);
      expect(spalten, w < 600 ? 2 : 4);
      // Am PC stehen alle vier Kacheln in einer Reihe, am Handy zwei je Reihe.
      final y = [for (final k in ['rb-finanzen', 'rb-sport', 'rb-reiten', 'rb-arbeit']) tester.getTopLeft(find.byKey(ValueKey(k))).dy];
      expect(y.toSet().length, w < 600 ? 2 : 1);
      expect(find.text('+1.234.525,39 €'), findsWidgets);
      expect(find.textContaining('Testpferd mit sehr langem Namen: 1 ×'), findsOneWidget);
      final liste = find.descendant(of: find.byType(RueckblickAnsicht), matching: find.byType(Scrollable)).first;
      await tester.scrollUntilVisible(find.textContaining('Urlaub am Meer'), 300, scrollable: liste);
      nichtsAbgeschnitten(tester, find.byType(RueckblickAnsicht));
      await tester.drag(liste, const Offset(0, 3000));
      await settle(tester);

      final label = tester.widget<Text>(find.byKey(const ValueKey('rb-zeitraum'))).data!;
      expect(label, startsWith('KW '));
      await tester.tap(find.byTooltip('Woche davor'));
      await settle(tester);
      expect(tester.widget<Text>(find.byKey(const ValueKey('rb-zeitraum'))).data, isNot(label));
      expect(find.text('Diese Woche'), findsOneWidget);
      await tester.tap(find.text('Diese Woche'));
      await settle(tester);
      await tester.tap(find.text('Monat'));
      await settle(tester);
      expect(tester.widget<Text>(find.byKey(const ValueKey('rb-zeitraum'))).data, isNot(startsWith('KW')));
      for (final k in ['rb-finanzen', 'rb-sport', 'rb-reiten', 'rb-arbeit']) {
        nichtsAbgeschnitten(tester, find.byKey(ValueKey(k)));
      }
      // „Zu den Sparzielen“ springt nach Finanzen → Sparziele
      final zu = find.text('Zu den Sparzielen');
      await tester.scrollUntilVisible(zu, 300, scrollable: liste);
      await tester.ensureVisible(zu);
      await tester.pump();
      await tester.tap(zu);
      await settle(tester);
      await settle(tester);
      // Finanzen → Sparziele ist offen: Karte mit Quelle und Knopf zum Anlegen
      expect(find.textContaining('Überschuss seit'), findsWidgets);
      expect(find.text('Sparziel'), findsOneWidget);
    });

    testWidgets('Sparziel $w: anlegen über den Dialog, Karte vollständig', (tester) async {
      final repo = await pumpApp(tester, size);
      await zuFinanzen(tester, size);
      await reiter(tester, 'Sparziele');
      expect(find.textContaining('Urlaub am Meer'), findsOneWidget);
      await tester.tap(find.text('Sparziel'));
      await settle(tester);
      await tester.enterText(find.widgetWithText(TextField, 'Name (z. B. Urlaub, Sattel, Rücklage)'), 'Sattel');
      await tester.enterText(find.widgetWithText(TextField, 'Zielbetrag in €'), '800');
      await tester.tap(find.text('Speichern'));
      await settle(tester);
      expect(find.text('Bitte ein Zieldatum wählen.'), findsOneWidget);
      expect(await tester.runAsync(() => repo.watchSparziele().first), hasLength(1));
      await tester.tap(find.text('Zieldatum'));
      await settle(tester);
      // nächster Monat, Tag 15
      await tester.tap(find.byTooltip('Nächster Monat'));
      await settle(tester);
      await tester.tap(find.text('15'));
      await tester.tap(find.text('OK'));
      await settle(tester);
      expect(find.textContaining('Zieldatum: '), findsOneWidget);
      await tester.tap(find.text('Speichern'));
      for (var i = 0; i < 40 && find.text('Neues Sparziel').evaluate().isNotEmpty; i++) {
        await settle(tester);
      }
      expect(find.text('Neues Sparziel'), findsNothing, reason: 'Dialog geschlossen');
      await warteAuf(tester, find.text('Sattel'));
      final l = await tester.runAsync(() => repo.watchSparziele().first);
      expect(l!.map((z) => z.name), contains('Sattel'));
      for (final e in find.byType(Card).evaluate()) {
        nichtsAbgeschnitten(tester, find.byWidget(e.widget));
      }
    });

    testWidgets('Belege $w: hinzufügen, speichern, Büroklammer, groß ansehen, entfernen', (tester) async {
      final repo = await pumpApp(tester, size);
      bildAuswahlFuerTests = (q) async => foto;
      await zuFinanzen(tester, size);
      await reiter(tester, 'Buchungen');
      expect(find.byIcon(Icons.attach_file), findsNothing);
      expect(find.text('Mit Beleg'), findsNothing);
      await tester.tap(find.textContaining('Lebensmittel und Haushaltswaren').first);
      await settle(tester);
      final formular = find.byType(Scrollable).last;
      await tester.scrollUntilVisible(find.text('Beleg hinzufügen'), 300, scrollable: formular);
      expect(find.text('Beleg fotografieren'), findsNothing, reason: 'Kamera nur am Handy');
      await tester.tap(find.text('Beleg hinzufügen'));
      await warteAuf(tester, find.byKey(const ValueKey('beleg-0')));
      await tester.tap(find.text('Beleg hinzufügen'));
      await warteAuf(tester, find.byKey(const ValueKey('beleg-1')));
      await tester.tap(find.text('Beleg hinzufügen'));
      await warteAuf(tester, find.byKey(const ValueKey('beleg-2')));
      expect(find.text('Beleg hinzufügen'), findsNothing, reason: 'höchstens drei');
      expect(find.text('Belege (3 von 3)'), findsOneWidget);
      // Groß ansehen und blättern
      await tester.tap(find.byKey(const ValueKey('beleg-1')));
      await settle(tester);
      expect(find.text('Beleg 2 von 3'), findsOneWidget);
      await tester.tap(find.byTooltip('Nächster Beleg'));
      await settle(tester);
      expect(find.text('Beleg 3 von 3'), findsOneWidget);
      await tester.tap(find.byTooltip('Schließen').evaluate().isNotEmpty ? find.byTooltip('Schließen') : find.byTooltip('Zurück'));
      await settle(tester);
      await tester.tap(find.byTooltip('Beleg 3 entfernen'));
      await settle(tester);
      expect(find.text('Belege (2 von 3)'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Speichern'), 300, scrollable: find.byType(Scrollable).last);
      await tester.tap(find.text('Speichern'));
      await warteAuf(tester, find.byIcon(Icons.attach_file));
      final counts = await tester.runAsync(() => repo.watchReceiptCounts().first);
      expect(counts!.values.single, 2);
      expect(find.text('Mit Beleg'), findsOneWidget);
      await tester.tap(find.text('Mit Beleg'));
      await settle(tester);
      expect(find.textContaining('Gehalt'), findsNothing, reason: 'Filter zeigt nur Buchungen mit Beleg');
      // wieder öffnen: zwei Belege geladen
      await tester.tap(find.textContaining('Lebensmittel und Haushaltswaren').first);
      await warteAuf(tester, find.text('Belege (2 von 3)'));
    });
  }
}
