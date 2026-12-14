import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/features/arbeit/calendar_tab.dart';
import 'package:eigene_app/logic/kalender_kopf.dart';
import 'package:eigene_app/ui/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

// Alle Daten in diesen Tests sind erfunden.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Arbeitskalender bei ${size.width.toInt()} Breite: angezeigte Zeiten einstellen', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('r3nk_v237_ui');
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
      Future<void> settle() async {
        for (var i = 0; i < 3; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
          await tester.pump(const Duration(milliseconds: 300));
        }
      }

      Future<void> warteAuf(Finder f, {bool weg = false}) async {
        for (var i = 0; i < 40 && f.evaluate().isEmpty != weg; i++) {
          await settle();
        }
      }

      Future<void> tippe(Finder f) async {
        await tester.ensureVisible(f);
        await settle();
        await tester.tap(f);
        await settle();
      }

      Widget app() => Services(
            repo: repo,
            backup: BackupService(db, File('${dir.path}/db.sqlite')),
            child: const MaterialApp(home: Scaffold(body: WorkCalendarTab())),
          );
      await tester.pumpWidget(app());
      await warteAuf(find.text('Zeitraum'));
      final n = DateTime.now();
      final heute = DateTime(n.year, n.month, n.day);
      final tagFinder = find.text('${heute.day}.${heute.month}.');

      // Standard: alles sichtbar
      expect(find.textContaining('Überstunden aus '), findsOneWidget);
      expect(find.textContaining('Konto Monatsende '), findsOneWidget);
      expect(find.text('Zeiten'), findsOneWidget);
      expect(find.textContaining(RegExp(r'^Ist \d+:\d\d$')), findsWidgets);
      expect(find.textContaining(RegExp(r'^Soll \d+:\d\d$')).evaluate().length, greaterThan(1));

      // Konto Monatsende im Kopf und Soll je Tag ausblenden
      await tippe(find.text('Zeiten'));
      await warteAuf(find.text('Angezeigte Zeiten'));
      await tippe(find.widgetWithText(CheckboxListTile, 'Konto Monatsende'));
      await tippe(find.widgetWithText(CheckboxListTile, 'Soll je Tag'));
      await tippe(find.text('Fertig'));
      await warteAuf(find.text('Angezeigte Zeiten'), weg: true);
      expect(find.textContaining('Konto Monatsende '), findsNothing);
      expect(find.textContaining('Überstunden aus '), findsOneWidget);
      expect(find.text('Zeiten (2 aus)'), findsOneWidget);
      expect(tagFinder, findsOneWidget);
      // Tageszeilen ohne Soll, Ist bleibt
      // nur noch das Monatssoll oben
      expect(find.textContaining(RegExp(r'^Soll \d+:\d\d$')), findsOneWidget);
      expect(find.textContaining(RegExp(r'^Ist \d+:\d\d$')), findsWidgets);

      // Auf dem Gerät gemerkt
      String? gemerkt;
      await tester.runAsync(() async => gemerkt = await repo.localValue(KopfFelder.key));
      expect(KopfFelder.parse(gemerkt).hidden, {KopfFeld.kontoEnde, KopfFeld.tagSoll});

      // Neu aufgebaut: Einstellung bleibt
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(app());
      await warteAuf(find.text('Zeiten (2 aus)'));
      expect(find.textContaining('Konto Monatsende '), findsNothing);

      // Alle zeigen
      await tippe(find.text('Zeiten (2 aus)'));
      await warteAuf(find.text('Angezeigte Zeiten'));
      await tippe(find.text('Alle zeigen'));
      await tippe(find.text('Fertig'));
      await warteAuf(find.text('Angezeigte Zeiten'), weg: true);
      expect(find.text('Zeiten'), findsOneWidget);
      expect(find.textContaining('Konto Monatsende '), findsOneWidget);
    });
  }

  test('KopfFelder: speichern und lesen', () {
    expect(KopfFelder.parse(null).hidden, isEmpty);
    expect(KopfFelder.parse('').hidden, isEmpty);
    final f = KopfFelder.alle.toggled(KopfFeld.ist).toggled(KopfFeld.uebertrag);
    expect(f.encode(), 'uebertrag,ist');
    expect(KopfFelder.parse(f.encode()).hidden, f.hidden);
    expect(KopfFelder.parse('ist,gibtsnicht').hidden, {KopfFeld.ist});
    expect(f.toggled(KopfFeld.ist).hidden, {KopfFeld.uebertrag});
    expect(KopfFeld.values.where((x) => !x.imKopf), [KopfFeld.tagIst, KopfFeld.tagSoll]);
  });
}
