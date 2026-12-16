import 'dart:io';
import 'dart:ui' show Size;

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/logic/pferde_sortierung.dart';
import 'package:eigene_app/main.dart';
import 'package:flutter/widgets.dart' show Navigator, SizedBox, Text, ValueKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show CheckedPopupMenuItem;

import 'reiten_ui_test.dart' show settle, tabText;

// Alle Pferde und Daten in diesen Tests sind erfunden.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<(Repo, Map<String, String>)> pumpApp(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await initializeDateFormatting('de_DE');
    late Repo repo;
    late AppDatabase db;
    final ids = <String, String>{};
    final dir = Directory.systemTemp.createTempSync('eigene_app_v241');
    await tester.runAsync(() async {
      db = AppDatabase.file(File('${dir.path}/db.sqlite'));
      repo = await Repo.open(db);
      for (final (name, status, since) in const [
        ('Cora', 'fest betreut', '2019-04-01'),
        ('Anton', 'ehemalig', '2015-01-01'),
        ('Bella', 'fest betreut', null),
      ]) {
        ids[name] = await repo.saveHorse(
            data: HorsesCompanion(name: Value(name), status: Value(status), since: Value(since)));
      }
      for (final d in ['2022-01-01', '2026-12-01', '2026-12-02']) {
        await repo.saveRide(data: RidesCompanion(date: Value(d), horseId: Value(ids['Bella']!)));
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
    return (repo, ids);
  }

  Future<void> zuPferden(WidgetTester tester, Size size) async {
    if (size.width < 800) {
      await tester.tap(find.text('Mehr'));
      await settle(tester);
    }
    await tester.tap(find.text('Reiten').last);
    await settle(tester);
    await tester.tap(tabText('Pferde'));
    await settle(tester);
  }

  String? nummer(WidgetTester tester, String id) {
    final f = find.byKey(ValueKey('pferdenummer-$id'));
    return f.evaluate().isEmpty ? null : tester.widget<Text>(f).data;
  }

  /// Wartet, bis die Nummer von [id] [soll] ist (Speichern läuft in echter Zeit).
  Future<void> warteNummer(WidgetTester tester, String id, String? soll) async {
    for (var i = 0; i < 40 && nummer(tester, id) != soll; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await settle(tester);
    }
    expect(nummer(tester, id), soll);
  }

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Pferdeliste ${size.width.toInt()}: Nummern, Sortierung, Favorit, ehemalige',
        (tester) async {
      final (repo, ids) = await pumpApp(tester, size);
      await zuPferden(tester, size);

      // Name A–Z, ohne ehemalige
      expect(find.text('Name A–Z'), findsOneWidget);
      expect(nummer(tester, ids['Bella']!), '1');
      expect(nummer(tester, ids['Cora']!), '2');
      expect(nummer(tester, ids['Anton']!), isNull);

      // mit ehemaligen: Anton wird mitsortiert, nicht ans Ende gestellt
      await tester.tap(find.text('mit ehemaligen'));
      await settle(tester);
      expect([for (final n in ['Anton', 'Bella', 'Cora']) nummer(tester, ids[n]!)], ['1', '2', '3']);
      expect(find.text('3 Pferde'), findsOneWidget);

      // Erster Ritt, älteste zuerst: Anton 2015, Cora 2019, Bella 2022 (aus den Ritten)
      await tester.tap(find.byKey(const ValueKey('pferde-sortierung')));
      await settle(tester);
      await tester.tap(find.widgetWithText(CheckedPopupMenuItem<PferdeSortierung>, 'Erster Ritt, älteste zuerst'));
      await warteNummer(tester, ids['Bella']!, '3');
      expect(nummer(tester, ids['Anton']!), '1');
      expect(nummer(tester, ids['Cora']!), '2');
      expect(find.textContaining('erster Ritt 01.01.2022'), findsOneWidget);
      String? gemerkt;
      await tester.runAsync(() async => gemerkt = await repo.setting(pferdeSortierungKey));
      expect(gemerkt, PferdeSortierung.ersterRittAlt.key);

      // Stern: Bella nach oben, die anderen rücken nach
      await tester.tap(find.byKey(ValueKey('favorit-${ids['Bella']!}')));
      await warteNummer(tester, ids['Bella']!, '1');
      expect(nummer(tester, ids['Anton']!), '2');
      expect(nummer(tester, ids['Cora']!), '3');

      // Löschen: Nummern schließen die Lücke
      await tester.runAsync(() => repo.softDelete(repo.db.horses, ids['Anton']!));
      await warteNummer(tester, ids['Cora']!, '2');
      expect(find.text('2 Pferde'), findsOneWidget);
    });
  }

  testWidgets('Gemerkte Sortierung gilt beim nächsten Öffnen; Stern im Steckbrief', (tester) async {
    const size = Size(1280, 800);
    final (repo, ids) = await pumpApp(tester, size);
    await tester.runAsync(() => repo.setSetting(pferdeSortierungKey, PferdeSortierung.anzahl.key));
    await zuPferden(tester, size);
    await warteNummer(tester, ids['Bella']!, '1');
    expect(find.text('Anzahl Ritte'), findsOneWidget);
    expect(find.textContaining('3 Ritte'), findsOneWidget);

    await tester.tap(find.text('Cora'));
    await settle(tester);
    await tester.tap(find.byKey(ValueKey('favorit-${ids['Cora']!}')).last);
    for (var i = 0; i < 40; i++) {
      var fav = false;
      await tester.runAsync(() async => fav = (await repo.horses()).firstWhere((h) => h.name == 'Cora').favorite);
      if (fav) break;
      await settle(tester);
    }
    Navigator.of(tester.element(find.text('Stammdaten'))).pop();
    await settle(tester);
    await warteNummer(tester, ids['Cora']!, '1');
    expect(nummer(tester, ids['Bella']!), '2');
  });
}
