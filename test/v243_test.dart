import 'dart:io';

import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/features/form_card.dart';
import 'package:eigene_app/logic/nav_layout.dart';
import 'package:eigene_app/ui/services.dart';
import 'package:eigene_app/ui/widgets.dart';
import 'package:eigene_app/ui/figuren.dart';
import 'package:eigene_app/ui/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// 2.43.0: Bereich „Design“, Wolken-Schemen mit Figuren, Form Klassisch/Rund. Alle Daten sind erfunden.

double kontrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('Wolken-Schemen: eindeutig, lesbar, Theme baubar', () {
    final ids = Palette.alle.map((p) => p.id).toList();
    expect(ids.toSet().length, ids.length);
    expect(Palette.wolken, hasLength(7));
    for (final p in Palette.wolken) {
      expect(p.wolke, true);
      expect(Palette.byId(p.id).id, p.id);
      expect(buildTheme(p).brightness, p.dark ? Brightness.dark : Brightness.light);
      expect(kontrast(p.text, p.cream), greaterThanOrEqualTo(4.5), reason: '${p.id}: Text');
      expect(kontrast(p.text, p.card), greaterThanOrEqualTo(4.5), reason: '${p.id}: Text auf Karte');
      expect(kontrast(p.textDim, p.cream), greaterThanOrEqualTo(3.0), reason: '${p.id}: gedämpfter Text');
      expect(kontrast(Colors.white, p.petrolDark), greaterThanOrEqualTo(4.5), reason: '${p.id}: Titelleiste');
      expect(kontrast(p.petrol, p.card), greaterThanOrEqualTo(3.0), reason: '${p.id}: Knöpfe');
      expect(kontrast(Colors.white, p.petrol), greaterThanOrEqualTo(3.0), reason: '${p.id}: weiße Schrift auf Knopf');
      expect(kontrast(p.railDim, p.petrolDark), greaterThanOrEqualTo(3.0), reason: '${p.id}: Seitenmenü');
      expect(kontrast(p.inputText, p.input), greaterThanOrEqualTo(4.5), reason: '${p.id}: Eingabefeld');
    }
    // Alte Schemen bleiben unverändert und ohne Figuren.
    for (final p in [...Palette.all, ...Palette.kal3nder]) {
      expect(p.wolke, false);
    }
    expect(Palette.standard.petrol, const Color(0xFF1B6B73));
  });

  test('Figuren: nur im Wolken-Schema und nur wenn nicht abgeschaltet', () {
    final c = ThemeController(mode: 'standard');
    expect(AppStil.figurenSichtbar, false);
    c.setMode('w-hell');
    expect(AppStil.figurenSichtbar, true);
    c.setFiguren(false);
    expect(AppStil.figurenSichtbar, false);
    c.setFiguren(true);
    c.setMode('dunkel');
    expect(AppStil.figurenSichtbar, false);
    c.dispose();
    ThemeController(mode: 'standard').dispose();
  });

  test('Figuren-Dateien liegen im Programm und sind angemeldet', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final f in Figur.values) {
      expect(File(f.asset).existsSync(), true, reason: f.asset);
      expect(pubspec.contains(f.asset), true, reason: '${f.asset} fehlt in pubspec.yaml');
    }
  });

  test('Navigation: „Design“ kommt bei alter Ordnung direkt hinter Einstellungen', () {
    expect(NavLayout.count, 13);
    expect(NavLayout.standardOrder.indexOf(12), NavLayout.standardOrder.indexOf(4) + 1);
    final alt = NavLayout.parse('0,6,7,5,1,2,3,11,8,9,4,10');
    expect(alt.order.indexOf(12), alt.order.indexOf(4) + 1);
    expect(alt.order.toSet(), {for (var i = 0; i < 13; i++) i});
  });

  testWidgets('Figur wird im Wolken-Schema gebaut, sonst nichts', (tester) async {
    final c = ThemeController(mode: 'w-hell');
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: FigurBild(Figur.baer))));
    expect(find.byType(Image), findsOneWidget);
    c.setMode('standard');
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: FigurBild(Figur.baer, key: ValueKey('x')))));
    expect(find.byType(Image), findsNothing);
    c.dispose();
  });

  test('Form: Klassisch bleibt wie bisher, Rund rundet Karten, Knöpfe und Eingaben', () {
    final c = ThemeController(mode: 'standard');
    expect(AppStil.rund, false);
    var t = buildTheme();
    expect((t.cardTheme.shape as RoundedRectangleBorder).borderRadius, BorderRadius.circular(10));
    expect(t.appBarTheme.shape, isNull);
    c.setRund(true);
    expect(AppStil.rund, true);
    t = buildTheme();
    expect((t.cardTheme.shape as RoundedRectangleBorder).borderRadius, BorderRadius.circular(22));
    expect(t.appBarTheme.shape, isNotNull);
    expect(t.filledButtonTheme.style!.shape!.resolve({}), isA<RoundedRectangleBorder>());
    // Farben bleiben bei jeder Form gleich.
    expect(t.colorScheme.primary, Palette.standard.petrol);
    c.setRund(false);
    expect(AppStil.rund, false);
    c.dispose();
  });

  testWidgets('Form-Schalter wechselt Klassisch und Rund und die Karte folgt', (tester) async {
    final dir = Directory.systemTemp.createTempSync('r3nk_v243');
    late Repo repo;
    late AppDatabase db;
    await tester.runAsync(() async {
      db = AppDatabase.file(File('${dir.path}/db.sqlite'));
      repo = await Repo.open(db);
    });
    final c = ThemeController(mode: 'w-hell');
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(() => db.close());
      await tester.pump(const Duration(milliseconds: 50));
      c.dispose();
    });
    await tester.pumpWidget(ListenableBuilder(
      listenable: c,
      builder: (_, _) => Services(
        repo: repo,
        backup: BackupService(db, File('${dir.path}/db.sqlite')),
        theme: c,
        child: MaterialApp(theme: buildTheme(), home: const Scaffold(body: SingleChildScrollView(child: FormCard()))),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(SectionCard), findsOneWidget);
    expect(c.rund, false);
    await tester.tap(find.text('Rund'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(c.rund, true);
    expect(AppStil.rund, true);
    await tester.tap(find.text('Klassisch'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(c.rund, false);
  });
}
