import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/finance_repo.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/logic/phone_sync.dart';
import 'package:eigene_app/logic/uebersicht.dart';
import 'package:eigene_app/platform/phone_bridge.dart';
import 'package:flutter_test/flutter_test.dart';

// Alle Daten in diesen Tests sind erfunden.

class _Bridge extends PhoneBridge {
  _Bridge();
  Map<String, Object?>? overview;
  Map<String, List<String>>? widget;
  int calls = 0;
  @override
  bool get available => true;
  @override
  Future<void> sync({List<dynamic>? reminders, Map<String, List<String>>? widget, Map<String, Object?>? overview, Map<String, String>? format, bool privat = false}) async {
    calls++;
    this.widget = widget;
    this.overview = overview;
  }
}

/// Teile der Nutzlast als Titel → Zeilen, in der Reihenfolge des Widgets.
Map<String, List> _abschnitte(Map<String, Object?> p) => {
      for (final t in p['teile'] as List) (t as Map)['titel'] as String: t['zeilen'] as List,
    };

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final jetzt = DateTime(2026, 6, 10, 9, 0);

  test('Teile: Finanzen sind ohne Einstellung aus, alles andere an', () {
    final t = UebersichtTeile.aus((k) => null);
    expect(t.heute, isTrue);
    expect(t.hinweise, isTrue);
    expect(t.schnell, isTrue);
    expect(t.finanzen, isFalse);
    final x = UebersichtTeile.aus((k) => k == kUebersichtFinanzen ? '1' : (k == kUebersichtHeute ? '0' : null));
    expect(x.finanzen, isTrue);
    expect(x.heute, isFalse);
  });

  test('Nutzlast enthält nur eingeschaltete Teile', () {
    final p = uebersichtPayload(
      teile: const UebersichtTeile(heute: true, finanzen: false, hinweise: true, schnell: false),
      heute: const ['Frei'],
      finanzen: const ['Juni: Einnahmen 1 €'],
      hinweise: const [],
    );
    expect(_abschnitte(p).keys, ['Heute']);
    expect(p['schnell'], false);
  });

  test('PhoneSync: Übersicht aus = nichts, an = Heute und Hinweise, Finanzen erst auf Wunsch', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await repo.saveTask(title: 'Steuer', area: 'Haushalt', priority: 'normal', status: 'offen', dueOn: '2026-06-01');
    await repo.saveBooking(
        data: const BookingsCompanion(
            date: Value('2026-06-03'), year: Value(2026), amount: Value(2000), kind: Value('income'), category: Value('Gehalt'), account: Value('Giro')));
    final bridge = _Bridge();
    final sync = PhoneSync(repo, bridge: bridge);

    await sync.run(now: jetzt);
    expect(bridge.overview, isNull);

    await repo.setLocalValue(kUebersicht, '1');
    await sync.run(now: jetzt);
    final a = _abschnitte(bridge.overview!);
    expect(a.keys, containsAll(['Heute', 'Hinweise']));
    expect(a.containsKey('Finanzen'), isFalse);
    expect((a['Hinweise'] as List).single, 'Überfällig: Steuer');
    expect(bridge.widget, isNull); // das Widget „Heute“ bleibt aus

    await repo.setLocalValue(kUebersichtFinanzen, '1');
    await sync.run(now: jetzt);
    final f = (_abschnitte(bridge.overview!))['Finanzen'] as List;
    expect(f.first, startsWith('Juni: Einnahmen'));
    expect(f.join(' '), contains('2.000'));

    await repo.setLocalValue(kUebersichtHinweise, '0');
    await repo.setLocalValue(kUebersichtSchnell, '0');
    await sync.run(now: jetzt);
    expect((_abschnitte(bridge.overview!)).containsKey('Hinweise'), isFalse);
    expect(bridge.overview!['schnell'], false);
    await db.close();
  });
}
