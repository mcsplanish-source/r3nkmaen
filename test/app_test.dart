import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/main.dart';
import 'dart:ui' show Size;

import 'package:material_ui/material_ui.dart' show BackButton, ListView, Scrollable, TextField;
import 'package:flutter/widgets.dart' show SizedBox;
import 'package:eigene_app/ui/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<void> pumpApp(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await initializeDateFormatting('de_DE');
    late Repo repo;
    late AppDatabase db;
    final dir = Directory.systemTemp.createTempSync('eigene_app_ui');
    await tester.runAsync(() async {
      db = AppDatabase.file(File('${dir.path}/db.sqlite'));
      repo = await Repo.open(db);
      await repo.saveTask(
          title: 'Impfung Testpferd prüfen', area: 'Reiten', priority: 'hoch',
          status: 'offen', dueOn: '2020-01-01');
    });
    await tester.pumpWidget(EigeneApp(
        repo: repo, backup: BackupService(db, File('${dir.path}/db.sqlite'))));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump(const Duration(milliseconds: 300));
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(() => db.close());
      await tester.pump(const Duration(milliseconds: 50));
    });
  }

  testWidgets('Handy: Startseite, Aufgaben, Mehr-Menü ohne Layoutfehler', (tester) async {
    await pumpApp(tester, const Size(412, 915));
    expect(find.text('Heute'), findsOneWidget);
    expect(find.text('Hinweise'), findsOneWidget);
    expect(find.text('überfällig'), findsOneWidget);
    await tester.tap(find.text('Mehr'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Aufgaben').last);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Impfung Testpferd prüfen'), findsOneWidget);
    await tester.tap(find.text('Mehr'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Einstellungen'), findsOneWidget);
    await tester.tap(find.text('Einstellungen'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Grundeinstellungen'), findsOneWidget);
  });

  testWidgets('PC: Navigationsleiste und Startseite ohne Layoutfehler', (tester) async {
    await pumpApp(tester, const Size(1366, 768));
    expect(find.text('Reiten'), findsWidgets);
    expect(find.text('Heute'), findsOneWidget);
    await tester.tap(find.text('Arbeit').first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Urlaub & Konten'), findsOneWidget);
  });

  Future<void> settle(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('PC: Hilfe steht am Ende nach Einstellungen, Hilfe lässt sich durchsuchen', (tester) async {
    await pumpApp(tester, const Size(1366, 768));
    final einst = tester.getTopLeft(find.text('Einstellungen').first);
    final hilfe = tester.getTopLeft(find.text('Hilfe').first);
    final ausw = tester.getTopLeft(find.text('Auswertungen').first);
    expect(hilfe.dy > einst.dy && einst.dy > ausw.dy, true);
    // alle Einträge beginnen links an derselben Stelle
    expect(einst.dx, ausw.dx);
    await tester.tap(find.text('Hilfe').first);
    await settle(tester);
    expect(find.text('Erste Schritte'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Hufschmied');
    await settle(tester);
    expect(find.text('Reiten'), findsWidgets);
    expect(find.text('Erste Schritte'), findsNothing);
  });

  testWidgets('Farbschema wechseln: Dunkel, dann zurück auf Standard', (tester) async {
    await pumpApp(tester, const Size(1366, 768));
    await tester.tap(find.text('Einstellungen').first);
    await settle(tester);
    expect(find.text('Aussehen'), findsOneWidget);
    await tester.tap(find.text('Dunkel (dunkelgrau)'));
    await settle(tester);
    expect(AppColors.current.dark, true);
    // Seite bleibt auf Einstellungen
    expect(find.text('Aussehen'), findsOneWidget);
    await tester.tap(find.text('Standard (hell, creme)'));
    await settle(tester);
    expect(AppColors.current.id, 'standard');
  });

  testWidgets('Einstellungen öffnet Datenprüfung und Änderungsprotokoll', (tester) async {
    await pumpApp(tester, const Size(1366, 768));
    await tester.tap(find.text('Einstellungen').first);
    await settle(tester);
    await tester.scrollUntilVisible(find.text('Datenprüfung'), 300, scrollable: find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first);
    await tester.ensureVisible(find.text('Datenprüfung'));
    await tester.pump();
    await tester.tap(find.text('Datenprüfung'));
    await settle(tester);
    await settle(tester);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await settle(tester);
    await settle(tester);
    expect(find.textContaining('Aufgabe lange überfällig'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await tester.scrollUntilVisible(find.text('Änderungsprotokoll'), 300, scrollable: find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first);
    await tester.ensureVisible(find.text('Änderungsprotokoll'));
    await tester.pump();
    await tester.tap(find.text('Änderungsprotokoll'));
    await settle(tester);
    expect(find.text('Alle Bereiche'), findsOneWidget);
  });

  testWidgets('Datenprüfung: „Kein Plausifehler“ bietet Sprung und Ausblenden an', (tester) async {
    await pumpApp(tester, const Size(1366, 768));
    await tester.tap(find.text('Einstellungen').first);
    await settle(tester);
    await tester.scrollUntilVisible(find.text('Datenprüfung'), 300, scrollable: find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first);
    await tester.ensureVisible(find.text('Datenprüfung'));
    await tester.pump();
    await tester.tap(find.text('Datenprüfung'));
    await settle(tester);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await settle(tester);
    await settle(tester);
    expect(find.textContaining('Aufgabe lange überfällig'), findsOneWidget);
    expect(find.byTooltip('Kein Plausifehler'), findsWidgets);
    expect(find.text('Antippen zum Ändern'), findsWidgets);
  });

  testWidgets('Handy: Datum einer bestehenden Aufgabe lässt sich ändern', (tester) async {
    await pumpApp(tester, const Size(412, 915));
    await tester.tap(find.text('Mehr'));
    await settle(tester);
    await tester.tap(find.text('Aufgaben').last);
    await settle(tester);
    await tester.tap(find.text('Impfung Testpferd prüfen'));
    await settle(tester);
    await settle(tester);
    expect(find.textContaining('Fällig am 01.01.2020'), findsOneWidget);
    await tester.tap(find.textContaining('Fällig am 01.01.2020'));
    await settle(tester);
    await tester.tap(find.text('15'));
    await tester.pump();
    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(find.textContaining('Fällig am 15.01.2020'), findsOneWidget);
  });

  testWidgets('Startseite zeigt Dienst, nächste Termine und Buchungs-Shortcut', (tester) async {
    await pumpApp(tester, const Size(1366, 900));
    await settle(tester);
    expect(find.textContaining('Dienst:'), findsOneWidget);
    expect(find.text('Nächste Termine'), findsOneWidget);
    expect(find.text('＋ Buchung'), findsOneWidget);
  });

  testWidgets('Arbeit: neuen Rhythmus ab Stichtag anlegen', (tester) async {
    await pumpApp(tester, const Size(1366, 900));
    await tester.tap(find.text('Arbeit').first);
    await settle(tester);
    await tester.tap(find.text('Dienste & Einstellungen'));
    await settle(tester);
    await settle(tester);
    final list = find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('Neuer Rhythmus'), 300, scrollable: list);
    await tester.ensureVisible(find.text('Neuer Rhythmus'));
    await tester.pump();
    await tester.tap(find.text('Neuer Rhythmus'));
    await settle(tester);
    expect(find.text('Die 21 Tage des Rhythmus'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Speichern'), 400,
        scrollable: find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first);
    await tester.ensureVisible(find.text('Speichern'));
    await tester.pump();
    await tester.tap(find.text('Speichern'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await settle(tester);
    await settle(tester);
    expect(find.textContaining('21 Tage'), findsOneWidget);
  });
}
