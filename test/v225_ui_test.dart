import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/features/phone_card.dart';
import 'package:eigene_app/logic/erinnerung.dart';
import 'package:eigene_app/logic/phone_sync.dart';
import 'package:eigene_app/platform/phone_bridge.dart';
import 'package:eigene_app/ui/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// Alle Daten in diesen Tests sind erfunden.

class _Bridge extends PhoneBridge {
  _Bridge({this.erlaubt = true});
  final bool erlaubt;
  int syncs = 0;
  int tests = 0;
  List<Erinnerung>? letzte;
  @override
  bool get available => true;
  @override
  Future<bool> requestNotifications() async => erlaubt;
  @override
  Future<void> sync({List<Erinnerung>? reminders, Map<String, List<String>>? widget, Map<String, Object?>? overview, Map<String, String>? format, bool privat = false}) async {
    syncs++;
    letzte = reminders;
  }

  @override
  Future<void> test() async => tests++;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final erlaubt in [true, false]) {
    testWidgets('Karte Erinnerungen und Widget, Erlaubnis=$erlaubt', (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('r3nk_v225_ui');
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

      Future<void> bis(bool Function() ok) async {
        for (var i = 0; i < 40 && !ok(); i++) {
          await settle();
        }
      }

      final bridge = _Bridge(erlaubt: erlaubt);
      await tester.pumpWidget(Services(
        repo: repo,
        backup: BackupService(db, File('${dir.path}/db.sqlite')),
        child: MaterialApp(home: Scaffold(body: SingleChildScrollView(child: PhoneCard(bridge: bridge)))),
      ));
      await settle();
      expect(find.text('Erinnerungen als Benachrichtigung'), findsOneWidget);
      expect(find.text('Vor Terminen mit Uhrzeit'), findsNothing);

      await tester.tap(find.text('Erinnerungen als Benachrichtigung'));
      await settle();
      if (erlaubt) {
        expect(find.text('Vor Terminen mit Uhrzeit'), findsOneWidget);
        await bis(() => bridge.syncs > 0);
        expect(await tester.runAsync(() => repo.localValue(kErinnerungen)), '1');
        expect(bridge.syncs, greaterThan(0));
        expect(bridge.letzte, isNotNull);
        // Seit 2.50 ist die Karte länger (Sperrbildschirm-Schutz): erst in den sichtbaren Bereich scrollen.
        await tester.ensureVisible(find.text('Inhalte im Handy-Widget'));
        await tester.pump();
        await tester.tap(find.text('Inhalte im Handy-Widget'));
        final n = bridge.syncs;
        await bis(() => bridge.syncs > n);
        expect(await tester.runAsync(() => repo.localValue(kWidgetInhalt)), '1');
        final m = bridge.syncs;
        await tester.ensureVisible(find.text('Erinnerungen als Benachrichtigung'));
        await tester.pump();
        await tester.tap(find.text('Erinnerungen als Benachrichtigung'));
        await bis(() => bridge.syncs > m);
        expect(await tester.runAsync(() => repo.localValue(kErinnerungen)), '0');
        expect(bridge.letzte ?? const <Erinnerung>[], isEmpty);
      } else {
        expect(find.textContaining('Ohne Erlaubnis'), findsOneWidget);
        expect(await tester.runAsync(() => repo.localValue(kErinnerungen)), isNull);
      }
      // Die Karte ist seit 2.30 länger (Darstellung der Widgets), der Knopf liegt dann unter dem Rand.
      await tester.ensureVisible(find.text('Test-Erinnerung in 10 Sekunden'));
      await tester.pump();
      await tester.tap(find.text('Test-Erinnerung in 10 Sekunden'));
      await settle();
      expect(bridge.tests, erlaubt ? 1 : 0);
      expect(tester.takeException(), isNull);
    });
  }
}
