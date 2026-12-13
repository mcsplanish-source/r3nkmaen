import 'dart:io';
import 'dart:ui' show Size;

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/finance_repo.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/logic/finance.dart';
import 'package:eigene_app/main.dart';
import 'package:flutter/widgets.dart' show SizedBox, Scrollable;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show DropdownMenuItem, DropdownButtonFormField, SwitchListTile, TextField;

import 'reiten_ui_test.dart' show settle, tabText;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<Repo> pumpApp(WidgetTester tester, Size size, Future<void> Function(Repo) seed) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await initializeDateFormatting('de_DE');
    late Repo repo;
    late AppDatabase db;
    final dir = Directory.systemTemp.createTempSync('eigene_app_v212');
    await tester.runAsync(() async {
      db = AppDatabase.file(File('${dir.path}/db.sqlite'));
      repo = await Repo.open(db);
      await seed(repo);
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

  testWidgets('Neue Reitstunde: Nummer +1 vorgeschlagen, Bemerkung und Liste zeigen sie', (tester) async {
    final repo = await pumpApp(tester, const Size(1280, 900), (repo) async {
      final h = await repo.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
      await repo.saveRide(
          data: RidesCompanion(
              date: const Value('2026-11-30'), horseId: Value(h), frame: const Value('Reitstunde'),
              remark: const Value('Reitstunde 57'), lessonNo: const Value(57)));
    });
    await tester.tap(find.text('Reiten').first);
    await settle(tester);
    expect(find.textContaining('Reitstunde 57'), findsOneWidget);
    await tester.tap(find.text('Reiteinheit'));
    await settle(tester);
    await tester.tap(find.byWidgetPredicate((w) => w is DropdownButtonFormField<String> && w.decoration.labelText == 'Pferd'));
    await settle(tester);
    await tester.tap(find.byWidgetPredicate((w) => w is DropdownMenuItem<String> && w.value != null).last);
    await settle(tester);
    expect(find.widgetWithText(TextField, '58'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Speichern'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Speichern'));
    // Das Speichern läuft in echter Zeit: warten, bis das Formular zu ist, und erst dann die Datenbank lesen
    // (sonst fehlt die Reitstunde auf langsamen Rechnern noch, oder das Lesen hängt mitten im Speichern).
    for (var i = 0; i < 40 && find.text('Speichern').evaluate().isNotEmpty; i++) {
      await settle(tester);
    }
    expect(find.text('Speichern'), findsNothing);
    final rides = await tester.runAsync(() => repo.watchRides().first);
    final neu = rides!.firstWhere((r) => r.lessonNo == 58);
    expect(neu.remark, 'Reitstunde 58');
    expect(neu.frame, 'Reitstunde');
  });

  testWidgets('Übernahme-Knopf erscheint und übernimmt Nummern aus Bemerkungen', (tester) async {
    final repo = await pumpApp(tester, const Size(412, 915), (repo) async {
      final h = await repo.saveHorse(data: const HorsesCompanion(name: Value('Testpferd')));
      await repo.saveRide(
          data: RidesCompanion(
              date: const Value('2026-11-30'), horseId: Value(h), frame: const Value('Reitstunde'), remark: const Value('Reitstunde 57')));
    });
    await tester.tap(find.text('Mehr'));
    await settle(tester);
    await tester.tap(find.text('Reiten').last);
    await settle(tester);
    await tester.tap(find.text('Stundennummern übernehmen (1)'));
    await settle(tester);
    await tester.tap(find.text('1 übernehmen'));
    // Das Übernehmen läuft in echter Zeit und auf langsamen Rechnern (GitHub) länger als zwei feste Wartezeiten:
    // so lange warten, bis die Oberfläche es zeigt (der Knopf verschwindet). Die Datenbank wird erst danach gelesen,
    // denn ein Lesen mitten im Speichern ließ den Test gelegentlich bis zur Zeitüberschreitung hängen.
    for (var i = 0; i < 40 && find.text('Stundennummern übernehmen (1)').evaluate().isNotEmpty; i++) {
      await settle(tester);
    }
    expect(find.text('Stundennummern übernehmen (1)'), findsNothing);
    final rides = await tester.runAsync(() => repo.watchRides().first);
    expect(rides!.single.lessonNo, 57);
  });

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Finanzen ${size.width.toInt()}: Schalter auf Übersicht und Konten sind dieselbe Einstellung', (tester) async {
      final repo = await pumpApp(tester, size, (repo) async {
        await repo.saveBooking(data: const BookingsCompanion(date: Value('2026-01-02'), year: Value(2026), amount: Value(5), category: Value('Essen')));
      });
      Future<void> openTab(String t) async {
        await tester.ensureVisible(tabText(t));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(tabText(t));
        await settle(tester);
      }

      await tester.ensureVisible(find.text('Finanzen').last);
      await tester.pump();
      await tester.tap(find.text('Finanzen').last);
      await settle(tester);
      final sw = find.widgetWithText(SwitchListTile, 'Geplante Buchungen mitrechnen');
      await tester.scrollUntilVisible(sw, 200, scrollable: find.byType(Scrollable).last);
      expect(sw, findsOneWidget);
      await tester.tap(sw);
      await settle(tester);
      // Das Speichern läuft in echter Zeit: auf das Ergebnis warten, statt einmal zu prüfen.
      String? planned;
      for (var i = 0; i < 40 && planned != '1'; i++) {
        planned = await tester.runAsync<String?>(() => repo.setting(FinRules.kPlanned));
        if (planned != '1') await settle(tester);
      }
      expect(planned, '1');
      await openTab('Konten');
      expect(tester.widget<SwitchListTile>(find.widgetWithText(SwitchListTile, 'Geplante Buchungen mitrechnen')).value, isTrue);
      await tester.tap(find.widgetWithText(SwitchListTile, 'Geplante Buchungen mitrechnen'));
      await settle(tester);
      await openTab('Übersicht');
      await tester.scrollUntilVisible(sw, 200, scrollable: find.byType(Scrollable).last);
      expect(tester.widget<SwitchListTile>(sw).value, isFalse);
    });
  }
}
