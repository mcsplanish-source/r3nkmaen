import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/features/phone_card.dart';
import 'package:eigene_app/logic/phone_sync.dart';
import 'package:eigene_app/platform/phone_bridge.dart';
import 'package:eigene_app/ui/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Alle Daten in diesen Tests sind erfunden.

/// Ein PC: kein Handy-Teil, aber Erinnerungen als Fenster.
class _Pc extends PhoneBridge {
  const _Pc();
  @override
  bool get available => false;
  @override
  bool get desktop => true;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  testWidgets('PC: Karte Erinnerungen mit Abend vorher und Ruhezeit, ohne Widget-Teil', (tester) async {
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late Repo repo;
    late AppDatabase db;
    final dir = Directory.systemTemp.createTempSync('r3nk_v235_ui');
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

    await tester.pumpWidget(Services(
      repo: repo,
      backup: BackupService(db, File('${dir.path}/db.sqlite')),
      child: MaterialApp(home: Scaffold(body: SingleChildScrollView(child: const PhoneCard(bridge: _Pc())))),
    ));
    await settle();
    expect(find.text('Erinnerungen als Benachrichtigung'), findsOneWidget);
    expect(find.text('Inhalte im Handy-Widget'), findsNothing);
    expect(find.text('Abend vorher'), findsNothing);

    await tester.tap(find.text('Erinnerungen als Benachrichtigung'));
    await settle();
    expect(await tester.runAsync(() => repo.localValue(kErinnerungen)), '1');
    expect(await tester.runAsync(() => repo.localValue(kErinnerungAb)), isNotNull);
    expect(find.text('Abend vorher'), findsOneWidget);
    expect(find.text('Ruhezeit'), findsOneWidget);

    await tester.tap(find.text('Abend vorher'));
    await settle();
    expect(await tester.runAsync(() => repo.localValue(kErinnerungAbend)), '1');
    // Der Schalter setzt seinen Zustand erst nach dem Speichern: nach dem Lesen neu zeichnen lassen.
    await settle();
    expect(find.text('20:00 Uhr'), findsOneWidget);

    await tester.tap(find.text('Ruhezeit'));
    await settle();
    expect(await tester.runAsync(() => repo.localValue(kErinnerungRuhe)), '1');
    // Der Schalter setzt seinen Zustand erst nach dem Speichern: nach dem Lesen neu zeichnen lassen.
    await settle();
    expect(find.text('22:00'), findsOneWidget);
    expect(find.text('07:00 Uhr'), findsOneWidget);

    // Ausschalten
    await tester.tap(find.text('Abend vorher'));
    await settle();
    expect(await tester.runAsync(() => repo.localValue(kErinnerungAbend)), '0');
    expect(find.text('20:00 Uhr'), findsNothing);

    // Test-Erinnerung zeigt das Fenster
    await tester.ensureVisible(find.text('Test-Erinnerung jetzt zeigen'));
    await tester.tap(find.text('Test-Erinnerung jetzt zeigen'));
    await settle();
    expect(find.text('So sehen Erinnerungen am PC aus.'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await settle();
    expect(find.text('So sehen Erinnerungen am PC aus.'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
