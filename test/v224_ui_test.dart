import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/closing.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/finance_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/features/monatsabschluss_page.dart';
import 'package:eigene_app/ui/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

// Alle Daten in diesen Tests sind erfunden.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('Monatsende', () {
    expect(monatsEnde(2026, 2), '2026-02-28');
    expect(monatsEnde(2028, 2), '2028-02-29');
    expect(monatsEnde(2026, 12), '2026-12-31');
  });

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Monatsabschluss bei ${size.width.toInt()} Breite: Sicherung und Sperre', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('r3nk_v224_ui');
      await tester.runAsync(() async {
        db = AppDatabase.file(File('${dir.path}/db.sqlite'));
        repo = await Repo.open(db);
        await repo.addChoice('konto', 'Girokonto');
        await repo.saveBooking(
            data: BookingsCompanion(
                date: Value('${DateTime.now().year - 1}-03-02'),
                year: Value(DateTime.now().year - 1),
                account: const Value('Girokonto'),
                category: const Value('Essen'),
                amount: const Value(12),
                kind: const Value('Ausgabe')));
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

      await tester.pumpWidget(Services(
        repo: repo,
        backup: BackupService(db, File('${dir.path}/db.sqlite')),
        child: const MaterialApp(home: MonatsabschlussPage()),
      ));
      await warteAuf(find.text('1. Konten abgleichen'));
      expect(find.text('1. Konten abgleichen'), findsOneWidget);
      expect(find.text('Girokonto'), findsOneWidget);

      await tester.scrollUntilVisible(find.text('Sicherung jetzt anlegen'), 300, scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('Sicherung jetzt anlegen'));
      await warteAuf(find.textContaining('Sicherung angelegt'));
      expect(find.textContaining('Sicherung angelegt'), findsOneWidget);

      await tester.scrollUntilVisible(find.textContaining('sperren'), 300, scrollable: find.byType(Scrollable).first);
      await tester.tap(find.textContaining('sperren').last);
      await settle();
      await tester.tap(find.text('Sperren'));
      await warteAuf(find.text('Dieser Monat ist schon gesperrt.', skipOffstage: false));
      expect(find.text('Dieser Monat ist schon gesperrt.', skipOffstage: false), findsOneWidget);
      expect(await tester.runAsync<String?>(() => repo.closingDate()), isNotNull);
      expect(tester.takeException(), isNull);
    });
  }
}
