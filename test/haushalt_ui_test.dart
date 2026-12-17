import 'dart:io';
import 'dart:ui' show Offset, Size;

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/haushalt_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/main.dart';
import 'package:flutter/widgets.dart' show Scrollable, SizedBox;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart' show TabBar;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Haushalt bei ${size.width.toInt()} Breite: alle Reiter ohne Layoutfehler', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('eigene_app_hh');
      final now = DateTime.now();
      final soon = now.add(const Duration(days: 10));
      String iso(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      await tester.runAsync(() async {
        db = AppDatabase.file(File('${dir.path}/db.sqlite'));
        repo = await Repo.open(db);
        final vid = await repo.saveVehicle(
            data: VehiclesCompanion(
                name: const Value('Testwagen Kombi'), boughtOn: Value(iso(DateTime(now.year - 2, 1, 15))),
                priceNoInterest: const Value(10000), kmAtPurchase: const Value(50000), tuvDue: Value(iso(soon))));
        await repo.saveCarItem(
            data: CarItemsCompanion(
                vehicleId: Value(vid), kind: const Value('kraftstoff'), date: Value(iso(now)),
                category: const Value('Benzin'), amount: const Value(55.5)));
        await repo.saveCarItem(
            data: CarItemsCompanion(
                vehicleId: Value(vid), kind: const Value('km'), date: Value(iso(now)),
                category: const Value('Monatsstand'), km: const Value(55000)));
        await repo.saveMedBill(
            data: MedBillsCompanion(
                title: const Value('Zahnarzt Test'), amount: const Value(200),
                billDate: Value(iso(DateTime(now.year - 1, now.month, 1))), paidOn: Value(iso(DateTime(now.year - 1, now.month, 5)))));
      });
      await tester.pumpWidget(EigeneApp(repo: repo, backup: BackupService(db, File('${dir.path}/db.sqlite'))));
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

      Finder tab(String t) => find.descendant(of: find.byType(TabBar).first, matching: find.text(t));
      await settle();
      // Startseite zeigt den TÜV-Hinweis
      expect(find.textContaining('TÜV / HU fällig in'), findsOneWidget);
      if (size.width < 800) {
        await tester.tap(find.text('Mehr'));
        await settle();
      }
      await tester.ensureVisible(find.text('Haushalt').last);
      await tester.pump();
      await tester.tap(find.text('Haushalt').last);
      await settle();
      expect(find.text('Testwagen Kombi'), findsWidgets);
      expect(find.text('Gesamtausgaben'), findsOneWidget);
      expect(find.text('Kosten pro Jahr'), findsOneWidget);
      Future<void> openTab(String t) async {
        await tester.ensureVisible(tab(t));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(tab(t));
        await settle();
      }

      await openTab('Arzt & Versicherung');
      await tester.scrollUntilVisible(find.text('Zahnarzt Test'), 300, scrollable: find.byType(Scrollable).last);
      expect(find.text('Zahnarzt Test'), findsOneWidget);
      expect(find.text('Noch nicht beantragt'), findsWidgets);
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -200));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Zahnarzt Test'));
      await settle();
      expect(find.text('Rechnung bearbeiten'), findsOneWidget);
      await tester.tap(find.text('Abbrechen'));
      await settle();
      await openTab('Aufgaben');
      expect(find.textContaining('Erledigt diesen Monat'), findsOneWidget);
      // Seit 2.53.0 steht die Übernahme unter Einstellungen → Datenübernahme.
      expect(find.text('Übernahme', skipOffstage: false), findsNothing);
    });
  }
}
