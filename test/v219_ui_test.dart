import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/kalender_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/features/kalender/import_page.dart';
import 'package:eigene_app/ui/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

// Alle Daten in diesen Tests sind erfunden.

const _ics = '''BEGIN:VCALENDAR
X-WR-CALNAME:Testkalender
BEGIN:VEVENT
UID:a-1
SUMMARY:Probe Eins
DTSTART:20270312T093000
DTEND:20270312T103000
END:VEVENT
BEGIN:VEVENT
UID:a-2
SUMMARY:Probe Zwei
DTSTART:20270313T093000
DTEND:20270313T103000
END:VEVENT
END:VCALENDAR
''';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Import-Seite bei ${size.width.toInt()} Breite: Datei lesen, importieren', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('r3nk_v219_ui');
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
        child: MaterialApp(home: ImportPage(picker: () async => Uint8List.fromList(utf8.encode(_ics)))),
      ));
      await settle();
      expect(find.text('2 Termine importieren'), findsNothing);

      await tester.tap(find.text('Datei wählen (.ics oder .zip)'));
      await settle();
      expect(find.text('Testkalender'), findsOneWidget);
      expect(find.text('2 Termine importieren'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('2 Termine importieren'));
      // Die Datenbank arbeitet in echter Zeit: auf das Ergebnis warten, nicht raten.
      for (var i = 0; i < 40 && find.text('Import fertig').evaluate().isEmpty; i++) {
        await settle();
      }
      expect(find.text('Import fertig'), findsOneWidget);
      expect(find.textContaining('2 neu'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await settle();
      final saved = await tester.runAsync(() => repo.termine());
      expect(saved!.map((t) => t.title), ['Probe Eins', 'Probe Zwei']);
      expect(tester.takeException(), isNull);
    });
  }
}
