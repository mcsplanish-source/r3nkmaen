import 'dart:io';
import 'dart:ui' show Size;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/reiten_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/features/notizen/notizen_page.dart';
import 'package:eigene_app/main.dart';
import 'package:flutter/widgets.dart' show SizedBox;
import 'package:material_ui/material_ui.dart' show BackButton, TextField;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('NoteData: Checkliste hin und zurück', () {
    final d = NoteData(list: true, items: [NoteItem('Milch', true), NoteItem('Brot')], color: 3, pinned: true);
    final r = NoteData.parse(d.encode());
    expect(r.list, true);
    expect(r.items.length, 2);
    expect(r.doneCount, 1);
    expect(r.color, 3);
    expect(r.pinned, true);
    expect(NoteData.parse('kaputt').items, isEmpty);
  });

  Entry mk(String id, String title, int created, int updated) => Entry(
      id: id, updatedAt: updated, updatedBy: 'x', deleted: false, createdAt: created, origin: null, type: notizType, title: title, data: '{}', flag: false);

  test('Notizen sortieren: Datum, Name, eigene Reihenfolge, Angeheftete oben', () {
    final l = [
      (mk('a', 'Zebra', 3, 10), NoteData(order: 2)),
      (mk('b', 'äpfel', 1, 30), NoteData(order: 0)),
      (mk('c', 'Mango', 2, 20), NoteData(order: 1)),
      (mk('d', '', 4, 5), NoteData(order: 3, pinned: true)),
    ];
    List<String> ids(NoteSort s) {
      sortNotes(l, s);
      return [for (final p in l) p.$1.id];
    }

    expect(ids(NoteSort.geaendert), ['d', 'b', 'c', 'a']);
    expect(ids(NoteSort.erstellt), ['d', 'a', 'c', 'b']);
    expect(ids(NoteSort.name), ['d', 'b', 'c', 'a']);
    expect(ids(NoteSort.eigene), ['d', 'b', 'c', 'a']);
    // Reihenfolge ändern: Zebra (Platz 3 in der Anzeige) nach vorn
    sortNotes(l, NoteSort.eigene);
    final changed = reorderNotes(l, 3, 1);
    expect({for (final p in changed) p.$1.id}, {'d', 'a', 'b', 'c'});
    expect(NoteData.parse(l.firstWhere((p) => p.$1.id == 'a').$2.encode()).order, 1);
    expect(NoteSort.parse('quatsch'), NoteSort.geaendert);
  });

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Notizen bei ${size.width.toInt()} Breite: Liste, Suche, Bearbeiten', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('eigene_app_notiz');
      await tester.runAsync(() async {
        db = AppDatabase.file(File('${dir.path}/db.sqlite'));
        repo = await Repo.open(db);
        await repo.saveEntry(
            type: notizType, title: 'Einkauf', data: NoteData(list: true, items: [NoteItem('Milch', true), NoteItem('Brot')]).encode());
        await repo.saveEntry(type: notizType, title: 'Idee', data: NoteData(text: 'Etwas Wichtiges').encode());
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
      await tester.tap(find.text('Notizen').last);
      await settle();
      expect(find.text('Einkauf'), findsOneWidget);
      expect(find.text('1 von 2'), findsOneWidget);
      expect(find.text('Idee'), findsOneWidget);
      await tester.tap(find.text('Kacheln'));
      await settle();
      expect(find.text('Liste'), findsOneWidget);
      expect(find.text('Einkauf'), findsOneWidget);
      expect(find.text('1 von 2'), findsOneWidget);
      await tester.tap(find.text('Liste'));
      await settle();
      expect(find.text('Kacheln'), findsOneWidget);
      await tester.tap(find.text('Einkauf'));
      await settle();
      expect(find.text('Checkliste'), findsOneWidget);
      expect(find.text('Punkt hinzufügen'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await settle();
      expect(find.text('Idee'), findsOneWidget);
      // Suche von jeder Seite: findet Punkte der Checkliste
      await tester.tap(find.byTooltip('Suchen'));
      for (var i = 0; i < 4; i++) {
        await settle();
      }
      await tester.enterText(find.byType(TextField).last, 'Brot');
      // Die Suche liest ihre Daten in echter Zeit: auf das Ergebnis warten, nicht raten.
      for (var i = 0; i < 40 && find.textContaining('Notizen (').evaluate().length < 2; i++) {
        await settle();
      }
      expect(find.textContaining('Notizen ('), findsNWidgets(2));
      expect(find.text('Einkauf'), findsOneWidget);
    });
  }
}
