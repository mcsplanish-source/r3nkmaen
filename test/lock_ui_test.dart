import 'dart:io';
import 'dart:ui' show Size;

import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/protection.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/security.dart';
import 'package:eigene_app/features/lock_screen.dart';
import 'package:eigene_app/ui/theme.dart';
import 'package:flutter/widgets.dart' show Text, SizedBox;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp, Scaffold, TextField;

void main() {
  setUpAll(() => Security.iterations = 300);

  testWidgets('Sperrbildschirm: falsches Passwort, richtiges Passwort, Sperre über der App', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final dir = Directory.systemTemp.createTempSync('lockui');
    late Protection prot;
    late AppDatabase db;
    await tester.runAsync(() async {
      db = AppDatabase.file(File('${dir.path}/db.sqlite'));
      await Repo.open(db);
      prot = await Protection.load(dir, phone: true);
      await prot.enable(db, 'geheimes-passwort');
      prot.lock();
    });
    AppColors.use(Palette.standard);
    await tester.pumpWidget(MaterialApp(
      home: LockGate(
        protection: prot,
        dbFile: File('${dir.path}/db.sqlite'),
        child: const Scaffold(body: Text('Inhalt der App')),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Bitte entsperren'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'falsch');
    await tester.tap(find.text('Entsperren'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Das Passwort stimmt nicht.'), findsOneWidget);
    expect(prot.locked, isTrue);

    await tester.enterText(find.byType(TextField), 'geheimes-passwort');
    await tester.tap(find.text('Entsperren'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Bitte entsperren'), findsNothing);
    expect(prot.locked, isFalse);
    expect(find.text('Inhalt der App'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() => db.close());
  });
}
