// 2.54.0: Vorgaben der Arbeit verlieren gegen echte Daten, Excel „Arbeitstage“ mit Plan-Dienst,
// Reiter-Reihenfolge. Alle Daten sind erfunden.
import 'package:drift/drift.dart' show Variable, driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/sync.dart';
import 'package:eigene_app/data/work_repo.dart';
import 'package:eigene_app/export/data_export.dart';
import 'package:eigene_app/logic/tab_layout.dart';
import 'package:eigene_app/logic/work.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  group('Vorgaben der Arbeit gewinnen nie gegen echte Daten', () {
    late AppDatabase da, dbb;
    late Repo a, b;
    setUp(() async {
      da = AppDatabase.memory();
      dbb = AppDatabase.memory();
      a = await Repo.open(da);
      b = await Repo.open(dbb);
    });
    tearDown(() async {
      await da.close();
      await dbb.close();
    });

    Future<int> stampOf(AppDatabase d, String id) async =>
        (await d.customSelect('SELECT updated_at AS u FROM entries WHERE id = ?', variables: [Variable(id)]).getSingle()).read<int>('u');

    test('seedWork legt alle Vorgaben mit Zeit 0 an', () async {
      await a.seedWork();
      await a.ensureWorkDefaults();
      final rows = await da.customSelect("SELECT id, updated_at AS u FROM entries WHERE id LIKE 'wk-%' OR id LIKE 'ft-%'").get();
      expect(rows.length, greaterThan(10));
      for (final r in rows) {
        expect(r.read<int>('u'), 0, reason: r.read<String>('id'));
      }
    });

    test('Frisches Gerät (später eingerichtet) übernimmt echte Werte ohne Konflikt', () async {
      await a.seedWork();
      await a.putEntry('wk-einst', einstType, 'Einstellungen', {'tagessoll': 462, 'refYear': defaultRefYear, 'refDay': defaultRefDay});
      await a.putEntry('wk-dienst-Frei', dienstType, 'Frei', {'kind': 'frei', 'min': 0, 'order': 0});
      await Future<void>.delayed(const Duration(milliseconds: 5));
      // Gerät B ist frisch: Arbeit wird geöffnet, bevor die Datei eingelesen wird.
      await b.seedWork();
      expect(await stampOf(dbb, 'wk-einst'), 0);
      final sa = SyncService(a), sb = SyncService(b);
      final f = await sa.createFile();
      final read = sb.decode(await sa.encode(f));
      final r = await sb.apply(read);
      expect(r.conflicts, 0);
      final einst = await b.entryData('wk-einst');
      expect(einst['tagessoll'], 462);
      expect((await b.entryData('wk-dienst-Frei'))['kind'], 'frei');
    });
  });

  group('Excel „Arbeitstage“', () {
    test('Dienst laut Plan für jeden Tag des Jahres, Änderungen daneben', () async {
      final db = AppDatabase.memory();
      final repo = await Repo.open(db);
      addTearDown(db.close);
      await repo.seedWork();
      await repo.saveWorkDay('2026-03-05', change: 'Urlaub', note: 'Test');
      final entries = await repo.watchWorkEntries().first;
      final days = await repo.watchWorkDays().first;
      final s = arbeitstageSheet(entries, days, year: 2026);
      expect(s.name, 'Arbeitstage');
      expect(s.header[1], 'Dienst laut Plan');
      expect(s.rows.length, 365);
      final cfg = buildWorkConfig(entries);
      for (final r in s.rows) {
        final d = r[0] as DateTime;
        expect(r[1], calcDay(cfg, d, null).plan.dienst, reason: '$d');
        expect(r[1], isNotNull);
      }
      final tag = s.rows.firstWhere((r) => (r[0] as DateTime) == DateTime(2026, 3, 5));
      expect(tag[2], 'Urlaub');
      expect(tag[6], 'Test');
      final frei = s.rows.firstWhere((r) => (r[0] as DateTime) == DateTime(2026, 3, 6));
      expect(frei[2], isNull);
    });

    test('Ohne Jahr: ab 1. Januar des laufenden Jahres bis Jahresende; früherer geänderter Tag zählt mit', () async {
      final db = AppDatabase.memory();
      final repo = await Repo.open(db);
      addTearDown(db.close);
      await repo.seedWork();
      await repo.saveWorkDay('2025-12-30', change: 'Frei');
      final s = arbeitstageSheet(await repo.watchWorkEntries().first, await repo.watchWorkDays().first, now: DateTime(2026, 6, 1));
      expect(s.rows.first[0], DateTime(2025, 12, 30));
      expect(s.rows.last[0], DateTime(2026, 12, 31));
      expect(s.rows.length, 2 + 365);
    });

    test('Arbeit nie geöffnet: nur geänderte Tage, ohne Plan', () async {
      final db = AppDatabase.memory();
      final repo = await Repo.open(db);
      addTearDown(db.close);
      await repo.saveWorkDay('2026-03-05', change: 'Urlaub');
      final s = arbeitstageSheet(await repo.watchWorkEntries().first, await repo.watchWorkDays().first, year: 2026);
      expect(s.rows.length, 1);
      expect(s.rows.single[1], isNull);
    });

    test('buildDataSheets enthält das neue Blatt', () async {
      final db = AppDatabase.memory();
      final repo = await Repo.open(db);
      addTearDown(db.close);
      await repo.seedWork();
      final sheets = await buildDataSheets(repo, year: 2026);
      expect(sheets.firstWhere((s) => s.name == 'Arbeitstage').rows.length, 365);
    });
  });

  group('TabLayout', () {
    const ids = ['a', 'b', 'c', 'd'];
    test('ohne Speicherung gilt der Standard', () {
      expect(TabLayout.parse(null, ids).visible, ids);
      expect(TabLayout.parse('', ids).visible, ids);
    });
    test('verschieben, ausblenden, Speichern und Lesen', () {
      var l = TabLayout.standard(ids).moved('c', -2).withShown('d', false);
      expect(l.visible, ['c', 'a', 'b']);
      final back = TabLayout.parse(l.encode(), ids);
      expect(back.visible, ['c', 'a', 'b']);
      expect(back.hidden, {'d'});
      expect(back.sameAs(ids), isFalse);
      l = TabLayout.standard(ids);
      expect(l.sameAs(ids), isTrue);
    });
    test('neue Reiter kommen hinten dran, unbekannte entfallen, nie alle ausgeblendet', () {
      final l = TabLayout.parse('c,x,a|zz', ['a', 'b', 'c', 'd']);
      expect(l.order, ['c', 'a', 'b', 'd']);
      expect(TabLayout.parse('a,b,c,d|a,b,c,d', ids).visible, ids);
      var one = TabLayout.standard(['a', 'b']).withShown('a', false);
      one = one.withShown('b', false);
      expect(one.visible, ['b']);
    });
  });
}
