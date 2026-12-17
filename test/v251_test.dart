import 'dart:io';

import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/features/schrift_card.dart';
import 'package:eigene_app/ui/figuren.dart';
import 'package:eigene_app/ui/services.dart';
import 'package:eigene_app/ui/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double kontrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return ((la > lb ? la : lb) + 0.05) / ((la > lb ? lb : la) + 0.05);
}

void main() {
  test('Neue Wolken-Schemen: Morgenrot, Pferd, Abendrot, Mondgold', () {
    const neu = ['w-morgenrot', 'w-pferd', 'w-abend', 'w-mond'];
    for (final id in neu) {
      final p = Palette.byId(id);
      expect(p.id, id);
      expect(p.wolke, true);
      expect(Palette.wolken.contains(p), true);
    }
    expect(Palette.byId('w-abend').dark, true);
    expect(Palette.byId('w-mond').dark, true);
    expect(Palette.byId('w-morgenrot').dark, false);
    // Die drei ersten Wolken-Schemen bleiben unverändert.
    expect(Palette.wolkeHell.petrol, const Color(0xFF5D6CB0));
    expect(Palette.wolkeGold.petrol, const Color(0xFF9A6A2E));
  });

  test('Schriftgröße: Stufen, nächstliegender Wert, Skalierung', () {
    expect(AppStil.schriftStufe(null), 1.0);
    expect(AppStil.schriftStufe(1.12), 1.15);
    expect(AppStil.schriftStufe(5), 1.3);
    expect(AppStil.schriftStufe(0.1), 0.9);
    final c = ThemeController(schrift: 1.3);
    expect(c.schrift, 1.3);
    expect(AppStil.schrift, 1.3);
    c.setSchrift(1.0);
    expect(AppStil.schrift, 1.0);
    AppStil.schrift = 1.3;
    expect(AppStil.skalierer(TextScaler.noScaling).scale(10), closeTo(13, 0.001));
    // Mit der Schrift des Geräts zusammen, aber begrenzt.
    expect(AppStil.skalierer(const TextScaler.linear(2)).scale(10), closeTo(22, 0.001));
    AppStil.schrift = 1.0;
  });

  test('Startbild je Schema', () {
    AppColors.use(Palette.wolkePferd);
    expect(Figur.start.name, 'pferd');
    AppColors.use(Palette.wolkeMond);
    expect(Figur.start.name, 'abend');
    AppColors.use(Palette.wolkeMorgenrot);
    expect(Figur.start.name, 'schaukel');
    AppColors.use(Palette.standard);
  });

  testWidgets('Schriftgröße: Auswahl wirkt auf den Text darunter', (tester) async {
    final dir = Directory.systemTemp.createTempSync('r3nk_v250');
    late Repo repo;
    late AppDatabase db;
    await tester.runAsync(() async {
      db = AppDatabase.file(File('${dir.path}/db.sqlite'));
      repo = await Repo.open(db);
    });
    final c = ThemeController();
    addTearDown(() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 50));
      await tester.runAsync(() => db.close());
      await tester.pump(const Duration(milliseconds: 50));
      c.dispose();
      AppStil.schrift = 1.0;
    });
    await tester.pumpWidget(ListenableBuilder(
      listenable: c,
      builder: (_, _) => Services(
        repo: repo,
        backup: BackupService(db, File('${dir.path}/db.sqlite')),
        theme: c,
        child: MaterialApp(
          theme: buildTheme(),
          builder: (context, child) => AppStil.mitSchrift(context, child!),
          home: const Scaffold(body: SingleChildScrollView(child: Column(children: [SchriftCard(), Text('Probe', key: ValueKey('probe'))]))),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    final h0 = tester.getSize(find.byKey(const ValueKey('probe'))).height;
    expect(c.schrift, 1.0);
    await tester.tap(find.text('Sehr groß'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(c.schrift, 1.3);
    expect(tester.getSize(find.byKey(const ValueKey('probe'))).height, greaterThan(h0 * 1.2));
    await tester.tap(find.text('Normal'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.getSize(find.byKey(const ValueKey('probe'))).height, closeTo(h0, 0.5));
  });
}
