import 'dart:io';
import 'dart:ui' show Size;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/kalender_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/features/kalender/ebenen.dart';
import 'package:eigene_app/logic/kalender/recurrence.dart';
import 'package:eigene_app/logic/kalender/termin.dart';
import 'package:eigene_app/main.dart';
import 'package:flutter/widgets.dart' show SizedBox;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Scrollable;
import 'package:intl/date_symbol_data_local.dart';

// Alle Daten in diesen Tests sind erfunden.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('Ebenen: speichern und lesen', () {
    final e = Ebenen.alle.toggled(Ebene.reiten).toggled(Ebene.fristen);
    expect(e.on(Ebene.reiten), isFalse);
    expect(e.on(Ebene.termine), isTrue);
    final back = Ebenen.parse(e.encode());
    expect(back.hidden, {Ebene.reiten, Ebene.fristen});
    expect(back.toggled(Ebene.reiten).on(Ebene.reiten), isTrue);
    expect(Ebenen.parse(null).hidden, isEmpty);
    expect(Ebenen.parse('quatsch,sport').hidden, {Ebene.sport});
  });

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Woche, Tag, Jahr und Ebenen bei ${size.width.toInt()} Breite', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('r3nk_v218_ui');
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      await tester.runAsync(() async {
        db = AppDatabase.file(File('${dir.path}/db.sqlite'));
        repo = await Repo.open(db);
        await repo.saveTermin(Termin(
            id: '',
            title: 'Probe heute',
            start: today.add(const Duration(hours: 10)),
            end: today.add(const Duration(hours: 11, minutes: 30)),
            categoryId: 'kat-privat'));
        await repo.saveTermin(Termin(
            id: '',
            title: 'Parallel heute',
            start: today.add(const Duration(hours: 10, minutes: 30)),
            end: today.add(const Duration(hours: 12))));
        await repo.saveTermin(Termin(
            id: '',
            title: 'Ganztag heute',
            start: today,
            end: today,
            allDay: true,
            recurrence: const Recurrence(freq: RecurrenceFreq.weekly)));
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

      await settle();
      if (size.width < 800) {
        await tester.tap(find.text('Mehr'));
        await settle();
      }
      await tester.tap(find.text('Kalender').last);
      await settle();

      // Monat: Balken mit Titel. Ist die Tageszelle zu niedrig (je nach Monat 5 oder 6 Wochenzeilen),
      // steht dort nur der ganztägige Termin und „+2“ für die beiden anderen.
      bool imMonat() => find.text('Probe heute').evaluate().length == 1 || find.text('+2').evaluate().isNotEmpty;
      expect(imMonat(), isTrue);
      expect(find.text('Ganztag heute'), findsWidgets); // wöchentliche Serie: mehrere Tage

      // Woche: Block im Raster, ganztägiger Termin in der Kopfzeile
      await tester.tap(find.text('Woche'));
      await settle();
      expect(find.textContaining('KW '), findsWidgets);
      expect(find.text('Probe heute'), findsOneWidget);
      expect(find.text('Parallel heute'), findsOneWidget); // nebeneinander, nicht verdeckt
      expect(find.text('Ganztag heute'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Tag: mit Uhrzeit
      await tester.tap(find.text('Tag'));
      await settle();
      expect(find.text('Probe heute'), findsOneWidget);
      expect(find.text('10:00–11:30'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Ein Tipp auf den Block öffnet den Termin
      await tester.tap(find.text('Probe heute'));
      await settle();
      expect(find.text('Termin bearbeiten'), findsOneWidget);
      await tester.tap(find.text('Abbrechen'));
      await settle();

      // Jahr
      await tester.tap(find.text('Jahr'));
      await settle();
      expect(find.text('Januar'), findsOneWidget);
      expect(find.text('Dezember', skipOffstage: false), findsWidgets);
      expect(tester.takeException(), isNull);

      // Ebenen: Termine ausblenden, im Monat verschwinden die Balken
      await tester.tap(find.text('Monat'));
      await settle();
      expect(imMonat(), isTrue);
      await tester.scrollUntilVisible(find.text('Ebenen'), 300, scrollable: find.byType(Scrollable).first);
      await settle();
      await tester.tap(find.text('Ebenen'));
      await settle();
      await tester.tap(find.text('Termine').last);
      await settle();
      await tester.tap(find.text('Fertig'));
      await settle();
      expect(find.text('Probe heute'), findsNothing);
      expect(find.text('+2'), findsNothing);
      expect(find.text('Ebenen (1 aus)'), findsOneWidget);
      final saved = await tester.runAsync(() => repo.localValue(Ebenen.key));
      expect(saved, 'termine');
      expect(tester.takeException(), isNull);
    });
  }
}
