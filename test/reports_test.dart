import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sport_repo.dart';
import 'package:eigene_app/data/work_repo.dart';
import 'package:eigene_app/export/pdf_out.dart';
import 'package:eigene_app/export/report_doc.dart';
import 'package:eigene_app/export/xlsx_out.dart';
import 'package:eigene_app/import/sport_import.dart';
import 'package:eigene_app/import/work_import.dart';
import 'package:eigene_app/import/xlsx_reader.dart';
import 'package:eigene_app/logic/reports.dart';
import 'package:eigene_app/logic/sport.dart';
import 'package:eigene_app/logic/work.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/haushalt_fixture.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final regular = File('assets/fonts/Roboto-Regular.ttf').readAsBytesSync();
  final bold = File('assets/fonts/Roboto-Bold.ttf').readAsBytesSync();

  test('Excel-Ausgabe lässt sich wieder einlesen, PDF ist gültig', () async {
    const doc = ReportDoc(
      title: 'Test Äöü €',
      fileBase: 'x',
      blocks: [
        ReportBlock(heading: 'Kopf', lines: ['Zeile 1']),
        ReportBlock(
          table: ReportTable(
            columns: ['A', 'B'],
            rows: [
              ['Ärger & <Co>', '12,5'],
              ['zwei', '7:20'],
            ],
            fills: [
              [0xFFFFF2B8, null],
              [null, null],
            ],
            boldLast: true,
          ),
        ),
      ],
    );
    final x = buildXlsx(doc);
    final sh = XlsxBook.open(x).sheet('Test Äöü €')!;
    expect(sh.text(1, 1), 'Test Äöü €');
    expect(sh.text(4, 1), 'Zeile 1');
    expect(sh.text(7, 1), 'Ärger & <Co>');
    expect(sh.number(7, 2), 12.5);
    expect(sh.text(8, 2), '7:20');
    final pdf = await buildPdf(doc, regular, bold);
    expect(String.fromCharCodes(pdf.take(5)), '%PDF-');
    expect(pdf.length, greaterThan(1500));
    File('${Directory.systemTemp.path}/eigene_test.xlsx').writeAsBytesSync(x);
  });

  test('Vorjahresvergleich: Änderung, Prozent, Bewertung', () {
    final rows = compareRows({'work.ist': 110, 'fin.expenses': 100, 'cat:Haushalt': 50}, {'work.ist': 100, 'fin.expenses': 80},
        {'cat:Haushalt': 40});
    final ist = rows.firstWhere((r) => r.def.key == 'work.ist');
    expect(ist.change, 10);
    expect(ist.percent, closeTo(0.1, 1e-9));
    expect(ist.verdict, 0); // neutral
    final exp = rows.firstWhere((r) => r.def.key == 'fin.expenses');
    expect(exp.verdict, -1); // mehr Ausgaben = ungünstig
    final cat = rows.firstWhere((r) => r.def.key == 'cat:Haushalt');
    expect(cat.manual, isTrue);
    expect(cat.before, 40);
    final soll = rows.firstWhere((r) => r.def.key == 'work.soll');
    expect(soll.now, isNull);
    expect(cmpFormat(CmpKind.eur, 1234.5), '1.234,50 €');
    expect(cmpFormat(CmpKind.pct, 0.104), '10,4 %');
    final doc = compareDoc(2026, rows);
    expect(doc.blocks.first.heading, 'Arbeitszeit');
  });

  test('Monatsdruck Mai 2026, Jahresübersicht und Vorjahreswerte (erfundene Daten)', () async {
    final dir = Directory.systemTemp.createTempSync('eigene_app_rep');
    final db = AppDatabase.file(File('${dir.path}/db.sqlite'));
    final repo = await Repo.open(db);
    final bytes = arbeitSportFixture();
    await WorkImporter.run(repo, bytes);
    await SportImporter.run(repo, bytes);
    final cfg = buildWorkConfig(await repo.watchWorkEntries().first);
    final calc = WorkCalc(cfg, dayEntriesOf(await repo.watchWorkDays().first));
    final y = calc.year(2026);
    final m = y.months[4];

    final may = monthReport(y, cfg, 5);
    final s = may.blocks[1].table!.rows;
    expect(m.sollDays, 18); // Mai 2026: 21 Werktage ohne 1.5., Himmelfahrt, Pfingstmontag
    expect(s[0][1], '144:00');
    expect(s[1][1], hhmm(m.ist));
    expect(s[2][1], hhmm(m.ist - m.soll, sign: true));
    expect(s[3][1], hhmm(m.konto, sign: true));
    expect(m.urlaub, greaterThan(0));
    expect(s[4][1], hhmm(m.urlaub)); // zwei Urlaubstage
    expect([s[0][3], s[1][3], s[2][3]],
        ['${m.counts['Frühdienst'] ?? 0}', '${m.counts['Spätdienst'] ?? 0}', '${m.counts['Nachtdienst'] ?? 0}']);
    final days = may.blocks[0].table!.rows;
    expect(days, hasLength(31));
    expect(days[0].sublist(0, 4), ['01.05.2026', 'Fr', '18', 'Tag der Arbeit']);
    expect(days[10][4], 'Dienstsport');
    expect(days[10][6], 'Dienstsport');
    expect(days[17][4], 'Urlaub');

    final year = yearReport(y, cfg, withSport: true);
    final t = year.blocks[0].table!;
    expect(t.columns.length, 36);
    expect(t.rows, hasLength(31));
    expect(t.rows[0].sublist(0, 3), ['1 Do', 'N', '8:20']); // Neujahr: Nachtdienst laut Anker der Testmappe
    expect(t.rows[30].sublist(3, 6), ['', '', '']); // 31. Februar gibt es nicht
    final x = buildXlsx(year);
    expect(x.length, greaterThan(2000));
    final pdf = await buildPdf(year, regular, bold);
    expect(String.fromCharCodes(pdf.take(5)), '%PDF-');

    final sport = computeSport(2026,
        runs: await repo.watchRuns().first, sets: await repo.watchSets().first, others: [], rides: []);
    final now = {...workFigures(y), ...sportFigures(sport)};
    expect(now['work.soll'], y.sollTotal);
    expect(now['work.ist'], y.istTotal);
    expect(now['work.konto'], y.kontoEnd);
    expect(now['work.urlaub'], y.urlaubTaken);
    expect(now['work.urlaubStand'], y.urlaubIst.last.total);
    expect(now['sport.runs'], 3);
    expect(now['sport.km'], closeTo(27.5, 0.001));
    expect(now['sport.kraftDays'], 3);
    expect(now['sport.units'], 6); // ohne „Anderer Sport“
    expect(now['sport.days'], 4);

    final next = calc.year(2027);
    final jw = yearChangeDoc(2026, y, next, cfg, List.filled(yearChangeSteps.length, false), balances: {'Bar': 12.5});
    expect(jw.blocks.length, 5);
    expect(jw.blocks[0].table!.rows[1][1], hhmm(y.kontoEnd, sign: true)); // Anfangsbestand 2027 = Konto Jahresende 2026
    expect(jw.blocks[0].table!.rows[2][1], 'Frühdienst 1 (Tag 1)'); // Anker der Testmappe: 2027 beginnt mit Tag 1
    final ui = y.urlaubIst.last;
    expect(jw.blocks[1].table!.rows[0][1], hhmm(ui.standRest + ui.standJahr));
    expect(jw.blocks[1].table!.rows[1][1], hhmm(ui.standZusVJ + ui.standZus));
    expect(next.values.startMin, y.kontoEnd);
    await db.close();
  });
}
