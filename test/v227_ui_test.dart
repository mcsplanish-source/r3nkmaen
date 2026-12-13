import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sport_repo.dart';
import 'package:eigene_app/features/sport/leistungen_page.dart';
import 'package:eigene_app/features/sport/sport_lists.dart';
import 'package:eigene_app/logic/leistung.dart';
import 'package:eigene_app/ui/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

// Alle Daten in diesen Tests sind erfunden.

String iso(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Repo repo;
  late AppDatabase db;
  late Directory dir;

  Future<void> start(WidgetTester tester) async {
    await initializeDateFormatting('de_DE');
    tester.view.physicalSize = const Size(700, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    dir = Directory.systemTemp.createTempSync('r3nk_v227_ui');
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
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> bis(WidgetTester tester, bool Function() ok) async {
    for (var i = 0; i < 40 && !ok(); i++) {
      await settle(tester);
    }
  }

  Widget app(Widget body) => Services(
        repo: repo,
        backup: BackupService(db, File('${dir.path}/db.sqlite')),
        child: MaterialApp(home: Scaffold(body: body)),
      );

  testWidgets('Karte Trainingsbelastung zeigt Verhältnis, Form und Zonenverteilung', (tester) async {
    await start(tester);
    final gestern = iso(DateTime.now().subtract(const Duration(days: 1)));
    await tester.runAsync(() async {
      Future<void> w(String kind, double v, [String src = 'Eigene']) =>
          repo.saveMetric(data: SportMetricsCompanion(date: const Value('2026-01-01'), kind: Value(kind), value: Value(v), source: Value(src)));
      await w(kRuhepuls, 50);
      await w(kHfmax, 190, 'Test');
      await repo.saveRun(data: SportRunsCompanion(date: Value(gestern), km: const Value(10), seconds: const Value(3600), pulseAvg: const Value(150)));
      await repo.saveOtherSport(data: SportOtherCompanion(date: Value(gestern), sport: const Value('Radfahren'), seconds: const Value(1800), effort: const Value(4)));
    });
    await tester.pumpWidget(app(const LeistungenTab()));
    await settle(tester);
    await settle(tester);
    await tester.scrollUntilVisible(find.text('Trainingsbelastung'), 300, scrollable: find.byType(Scrollable).first);
    await bis(tester, () => find.text('Letzte 7 Tage').evaluate().isNotEmpty);
    await tester.scrollUntilVisible(find.text('Letzte 7 Tage'), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('Letzte 7 Tage'), findsOneWidget);
    expect(find.text('Akut : Chronisch'), findsOneWidget);
    expect(find.textContaining('Zeit je Zone'), findsOneWidget);
    expect(find.textContaining('Z3 Tempo'), findsWidgets); // Zonenkarte und Zonenverteilung
    expect(find.textContaining('So wird gerechnet'), findsWidgets);
    final ex = tester.takeException();
    expect(ex, isNull, reason: '$ex');
  });

  testWidgets('Lauf: Feld Anstrengung ist da, Speichern ohne Wert klappt', (tester) async {
    await start(tester);
    await tester.pumpWidget(app(const RunsTab()));
    await settle(tester);
    await tester.tap(find.text('Lauf'));
    await settle(tester);
    final feld = find.byWidgetPredicate((w) => w is TextField && (w.decoration?.labelText ?? '').startsWith('Anstrengung'));
    await tester.ensureVisible(feld);
    expect(feld, findsOneWidget);
    await tester.tap(find.text('Speichern'));
    await bis(tester, () => find.textContaining('1 Läufe').evaluate().isNotEmpty);
    expect(find.textContaining('1 Läufe'), findsOneWidget);
  });
}
