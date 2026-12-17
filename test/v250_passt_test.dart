// 2.50.0: Durchgang über die ganze App. Jeder Bereich und jeder Reiter wird bei PC- und Handybreite und mit
// größerer Schrift geöffnet; kurze Texte (Zahlen, Monate, Chips, Tabellenzellen) dürfen nicht abgeschnitten
// oder mitten im Wort umbrochen werden. Gemessen mit Arial-gleicher Schrift (Liberation Sans).
import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/finance_repo.dart';
import 'package:eigene_app/data/sport_repo.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/main.dart';
import 'package:eigene_app/ui/shell.dart';
import 'package:eigene_app/ui/theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'support/passt_check.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(ladeEchteSchriften);
  // PC (1400 px) und Handy (390 px), Schrift normal und groß; mit AUDIT="a390:1.6" lassen sich weitere Fälle prüfen.
  final fallArg = Platform.environment['AUDIT'] ?? 'w1400:1.0,a390:1.0,a390:1.3,w1400:1.3';
  for (final fall in fallArg.split(',')) {
    final p = fall.split(':');
    final pf = p[0].startsWith('w') ? TargetPlatform.windows : TargetPlatform.android;
    final breite = double.parse(p[0].substring(1));
    final scale = double.parse(p[1]);
    testWidgets('Alle Bereiche und Reiter: nichts abgeschnitten ($fall)', (tester) async {
      debugDefaultTargetPlatformOverride = pf;
      tester.view.physicalSize = Size(breite, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      AppStil.schrift = scale;
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('audit');
      final now = DateTime.now();
      String iso(int m, int d) => '${now.year}-${m.toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';
      await tester.runAsync(() async {
        db = AppDatabase.file(File('${dir.path}/db.sqlite'));
        repo = await Repo.open(db);
        await repo.addChoice('konto', 'Girokonto');
        await repo.addChoice('konto', 'Tagesgeld');
        await repo.addChoice('finKategorie', '🏠 Aufenthalt');
        for (var m = 1; m <= now.month; m++) {
          await repo.saveBooking(data: BookingsCompanion(date: Value(iso(m, 1)), year: Value(now.year), account: const Value('Girokonto'), category: const Value('💰 Einkommen'), note: const Value('Gehalt'), amount: const Value(3456.78), kind: const Value('Einkommen')));
          await repo.saveBooking(data: BookingsCompanion(date: Value(iso(m, 3)), year: Value(now.year), account: const Value('Girokonto'), category: const Value('🏠 Aufenthalt'), note: const Value('Miete'), amount: const Value(1234.56), kind: const Value('Ausgabe')));
          await repo.saveRun(data: SportRunsCompanion(date: Value(iso(m, 5)), km: const Value(10.5), seconds: const Value(3725)));
        }
        await repo.saveBooking(data: BookingsCompanion(date: Value('${now.year - 1}-03-01'), year: Value(now.year - 1), account: const Value('Girokonto'), category: const Value('🏠 Aufenthalt'), note: const Value('Miete'), amount: const Value(1100), kind: const Value('Ausgabe')));
        await repo.saveHorse(data: const HorsesCompanion(name: Value('Fuchsstute Bella')));
      });
      await tester.pumpWidget(EigeneApp(repo: repo, backup: BackupService(db, File('${dir.path}/db.sqlite')), initialSchrift: scale));
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(milliseconds: 50));
        await tester.runAsync(() => db.close());
        await tester.pump(const Duration(milliseconds: 50));
        debugDefaultTargetPlatformOverride = null;
        AppStil.schrift = 1.0;
      });
      Future<void> settle() async {
        for (var i = 0; i < 3; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
          await tester.pump(const Duration(milliseconds: 300));
        }
      }

      final funde = <String, Set<String>>{};
      final fehler = <String>[];
      void pruefe(String wo) {
        final e = tester.takeException();
        if (e != null) fehler.add('$wo: ${e.toString().split('\n').first}');
        final t = abgeschnitteneTexte(tester, mitHerkunft: true);
        if (t.isNotEmpty) funde.putIfAbsent(wo, () => {}).addAll(t);
      }

      await settle();
      for (var i = 0; i <= 12; i++) {
        Shell.navigate!(i);
        await settle();
        final name = Shell.destLabel(i);
        pruefe(name);
        final bars = find.byType(TabBar);
        if (bars.evaluate().isEmpty) continue;
        final tb = tester.widget<TabBar>(bars.first);
        for (var t = 0; t < tb.tabs.length; t++) {
          final tabs = find.descendant(of: find.byType(TabBar).first, matching: find.byType(Tab));
          if (t >= tabs.evaluate().length) break;
          await tester.ensureVisible(tabs.at(t));
          await tester.tap(tabs.at(t), warnIfMissed: false);
          await settle();
          final tab = tester.widget<Tab>(tabs.at(t));
          pruefe('$name/${tab.text ?? t}');
        }
      }
      // Kalenderzellen am Handy kürzen Feiertagsnamen bewusst mit „…“ (Tippen öffnet den Tag).
      for (final k in funde.keys.toList()) {
        funde[k]!.removeWhere((t) => t.contains('Weihnachtstag'));
        if (funde[k]!.isEmpty) funde.remove(k);
      }
      expect(fehler, isEmpty);
      expect(funde, isEmpty, reason: funde.entries.map((e) => '${e.key}: ${e.value.join(' | ')}').join('\n'));
    });
  }
}
