import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/backup.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/features/arbeit/calendar_tab.dart';
import 'package:eigene_app/ui/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

// Alle Daten in diesen Tests sind erfunden.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  for (final size in [const Size(412, 915), const Size(1280, 800)]) {
    testWidgets('Arbeitskalender bei ${size.width.toInt()} Breite: Überstunden aus dem Vormonat und Knopf Heute', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await initializeDateFormatting('de_DE');
      late Repo repo;
      late AppDatabase db;
      final dir = Directory.systemTemp.createTempSync('r3nk_v233_ui');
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

      Future<void> warteAuf(Finder f, {bool weg = false}) async {
        for (var i = 0; i < 40 && f.evaluate().isEmpty != weg; i++) {
          await settle();
        }
      }

      Future<void> tippe(Finder f) async {
        await tester.ensureVisible(f);
        await settle();
        await tester.tap(f);
        await settle();
      }

      await tester.pumpWidget(
        Services(
          repo: repo,
          backup: BackupService(db, File('${dir.path}/db.sqlite')),
          child: const MaterialApp(home: Scaffold(body: WorkCalendarTab())),
        ),
      );
      await warteAuf(find.text('Zeitraum'));
      const namen = ['Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember'];
      final n = DateTime.now();
      final heute = DateTime(n.year, n.month, n.day);
      String vormonat(DateTime m) {
        final v = DateTime(m.year, m.month, 0);
        return '${namen[v.month - 1]}${v.year != m.year ? ' ${v.year}' : ''}';
      }

      // Feld steht oben, mit Vormonat und Vorzeichen (neue Datenbank: Stand 0:00 oder mit Vorzeichen)
      final feld = find.textContaining('Überstunden aus ${vormonat(heute)}: ');
      expect(feld, findsOneWidget);
      expect((tester.widget<Text>(feld).data ?? ''), matches(RegExp(r'^Überstunden aus .+: (0:00|[+-]\d+:\d\d)$')));
      expect(tester.getTopLeft(feld).dy, lessThan(tester.getTopLeft(find.text('${heute.day}.${heute.month}.')).dy));

      // 2.36.0: Tagesaktuelles Stundenkonto statt „Monatsbeginn nach vollem Soll“
      final konto = find.textContaining('Tagesaktuelles Stundenkonto: ');
      expect(konto, findsOneWidget);
      expect((tester.widget<Text>(konto).data ?? ''), matches(RegExp(r'^Tagesaktuelles Stundenkonto: (0:00|[+-]\d+:\d\d)$')));
      expect(find.textContaining('Monatsbeginn nach vollem Soll'), findsNothing);

      // Beim Blättern wandert es mit
      await tippe(find.byTooltip('Nächster Monat'));
      final naechster = DateTime(heute.year, heute.month + 1);
      expect(find.textContaining('Überstunden aus ${vormonat(naechster)}: '), findsOneWidget);
      expect(find.textContaining('Überstunden aus ${vormonat(heute)}: '), findsNothing);
      expect(find.textContaining('Tagesaktuelles Stundenkonto (Monat noch nicht begonnen): '), findsOneWidget);

      bool heuteSichtbar() {
        final f = find.text('${heute.day}.${heute.month}.');
        if (f.evaluate().isEmpty) return false;
        final view = tester.getRect(find.byType(SingleChildScrollView));
        final r = tester.getRect(f);
        return r.top >= view.top && r.bottom <= view.bottom;
      }

      // Heute aus einem anderen Monat: zurück zum aktuellen Monat, heutiger Tag sichtbar
      await tippe(find.text('Heute'));
      await settle();
      expect(find.textContaining('Überstunden aus ${vormonat(heute)}: '), findsOneWidget);
      expect(heuteSichtbar(), isTrue);

      // Heute im aktuellen Monat, Liste weggescrollt: springt wieder zum heutigen Tag
      await tester.drag(find.byType(SingleChildScrollView), Offset(0, heute.day > 15 ? 3000 : -3000));
      await settle();
      await tippe(find.text('Heute'));
      await settle();
      expect(heuteSichtbar(), isTrue);
    });
  }
}
