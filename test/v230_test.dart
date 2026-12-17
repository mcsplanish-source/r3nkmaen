import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:eigene_app/data/finance_repo.dart';
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/logic/phone_sync.dart';
import 'package:eigene_app/logic/uebersicht.dart';
import 'package:eigene_app/platform/phone_bridge.dart';
import 'package:flutter_test/flutter_test.dart';

// Alle Daten in diesen Tests sind erfunden.

class _Bridge extends PhoneBridge {
  _Bridge();
  Map<String, Object?>? overview;
  Map<String, String>? format;
  @override
  bool get available => true;
  @override
  Future<void> sync({List<dynamic>? reminders, Map<String, List<String>>? widget, Map<String, Object?>? overview, Map<String, String>? format, bool privat = false}) async {
    this.overview = overview;
    this.format = format;
  }
}

List<String> _titel(Map<String, Object?> p) => [for (final t in p['teile'] as List) (t as Map)['titel'] as String];

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('Reihenfolge: Vorgabe, gespeichert, Unbekanntes fällt weg, Fehlendes hinter seinen Vorgänger', () {
    expect(uebersichtReihenfolge(null), ['heute', 'morgen', 'woche', 'finanzen', 'hinweise']);
    expect(uebersichtReihenfolge('hinweise,heute,finanzen'), ['hinweise', 'heute', 'morgen', 'woche', 'finanzen']);
    expect(uebersichtReihenfolge('quatsch,hinweise,hinweise'), ['hinweise', 'heute', 'morgen', 'woche', 'finanzen']);
  });

  test('Format: unbekannte Werte gelten als Vorgabe', () {
    expect(widgetFormat(), {'schrift': 'normal', 'farbe': 'petrol'});
    expect(widgetFormat(schrift: 'gross', farbe: 'hell'), {'schrift': 'gross', 'farbe': 'hell'});
    expect(widgetFormat(schrift: 'riesig', farbe: 'lila'), {'schrift': 'normal', 'farbe': 'petrol'});
  });

  test('Nutzlast folgt der Reihenfolge und lässt Ausgeschaltetes weg', () {
    final p = uebersichtPayload(
      teile: const UebersichtTeile(heute: true, finanzen: true, hinweise: true, schnell: true),
      heute: const ['Frei'],
      finanzen: const ['Juni'],
      hinweise: const ['Überfällig: X'],
      reihenfolge: const ['hinweise', 'finanzen', 'heute'],
    );
    expect(_titel(p), ['Hinweise', 'Finanzen', 'Heute']);
    final q = uebersichtPayload(
      teile: const UebersichtTeile(heute: false, finanzen: true, hinweise: true, schnell: true),
      heute: const ['Frei'],
      finanzen: const [],
      hinweise: const ['Überfällig: X'],
      reihenfolge: const ['hinweise', 'heute', 'finanzen'],
    );
    expect(_titel(q), ['Hinweise']);
  });

  test('Finanzbeträge: fett, Einnahmen grün, Ausgaben rot, Überschuss nach Vorzeichen', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    Future<void> buche(String date, double amount, String kind) => repo.saveBooking(
        data: BookingsCompanion(
            date: Value(date), year: const Value(2026), amount: Value(amount), kind: Value(kind), category: const Value('X'), account: const Value('Giro')));
    expect(widgetBetrag('5 €', vorzeichen: 1), '«p:5 €»');
    await buche('2026-06-02', 100, 'Einkommen');
    await buche('2026-06-03', 300, 'Ausgabe');
    final minus = widgetFinanzen(await repo.watchAllBookings().first, DateTime(2026, 6, 10));
    expect(minus[0], contains('Einnahmen «p:'));
    expect(minus[1], contains('Ausgaben «m:'));
    expect(minus[1], matches(RegExp(r'Überschuss «m:[^»]*200')));
    await buche('2026-06-04', 400, 'Einkommen');
    final plus = widgetFinanzen(await repo.watchAllBookings().first, DateTime(2026, 6, 10));
    expect(plus[1], matches(RegExp(r'Überschuss «p:[^»]*200')));
    await db.close();
  });

  test('PhoneSync gibt Reihenfolge und Darstellung weiter', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    await repo.saveTask(title: 'Steuer', area: 'Haushalt', priority: 'normal', status: 'offen', dueOn: '2026-06-01');
    final bridge = _Bridge();
    final sync = PhoneSync(repo, bridge: bridge);
    await repo.setLocalValue(kUebersicht, '1');
    await sync.run(now: DateTime(2026, 6, 10, 9));
    expect(_titel(bridge.overview!), ['Heute', 'Hinweise']);
    expect(bridge.format, {'schrift': 'normal', 'farbe': 'petrol'});

    await repo.setLocalValue(kUebersichtReihenfolge, 'hinweise,heute,finanzen');
    await repo.setLocalValue(kWidgetSchrift, 'sehrgross');
    await repo.setLocalValue(kWidgetFarbe, 'durchsichtig');
    await sync.run(now: DateTime(2026, 6, 10, 9));
    expect(_titel(bridge.overview!), ['Hinweise', 'Heute']);
    expect(bridge.format, {'schrift': 'sehrgross', 'farbe': 'durchsichtig'});
    await db.close();
  });
}
