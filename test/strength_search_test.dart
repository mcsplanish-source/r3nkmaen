import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/logic/search.dart';
import 'package:eigene_app/logic/strength.dart';
import 'package:flutter_test/flutter_test.dart';

SportSet set(String d, String ex, double kg, int reps, {String? id}) => SportSet(
    id: id ?? '$d$ex$kg$reps', updatedAt: 1, updatedBy: 'x', deleted: false, createdAt: 1, origin: '', state: 'erledigt', date: d, exercise: ex, kg: kg, reps: reps);

void main() {
  test('Geschätztes Maximum und Verlauf je Übung', () {
    expect(estimatedMax(100, 1), 100);
    expect(estimatedMax(60, 10), closeTo(80, 0.001));
    expect(estimatedMax(null, 5), isNull);
    expect(estimatedMax(50, 0), isNull);
    final all = [
      set('2026-01-01', 'Bankdrücken', 60, 10),
      set('2026-01-01', 'Bankdrücken', 70, 5),
      set('2026-01-08', 'Bankdrücken', 75, 5),
      set('2026-01-08', 'Kniebeuge', 100, 5),
    ];
    final st = exerciseStats(all, 'Bankdrücken');
    expect(st.days.length, 2);
    expect(st.days.first.volume, 60 * 10 + 70 * 5);
    expect(st.bestKg, 75);
    expect(st.bestKgDate, '2026-01-08');
    expect(bestKgBefore(all, 'Bankdrücken'), 75);
    expect(bestKgBefore(all, 'Bankdrücken', exceptId: all[2].id), 70);
    expect(bestKgBefore(all, 'Unbekannt'), 0);
  });

  test('Suche findet Übungen und gruppiert sie', () {
    final hits = searchAll('bank',
        bookings: const [], horses: const [], tasks: const [], rides: const [],
        sets: [set('2026-01-01', 'Bankdrücken', 60, 10), set('2026-01-08', 'Bankdrücken', 70, 5)]);
    expect(hits.length, 1);
    expect(hits.single.group, 'Übungen');
    expect(hits.single.table, 'exercise');
    expect(searchAll('  ', bookings: const [], horses: const [], tasks: const [], sets: const [], rides: const []), isEmpty);
  });

  test('Datum und Betrag werden erkannt', () {
    expect(dateNeedle('12.03.2026'), '2026-03-12');
    expect(dateNeedle('3.4.'), '-04-03');
    expect(dateNeedle('März 2026'), '2026-03');
    expect(dateNeedle('03.2026'), '2026-03');
    expect(dateNeedle('Hufschmied'), isNull);
    expect(dateNeedle('45,90'), isNull);
    expect(amountQuery('45,90'), 45.9);
    expect(amountQuery('45.9'), 45.9);
    expect(amountQuery('45'), isNull);
    expect(amountQuery('abc'), isNull);
  });

  test('Weitere Bereiche über SearchDoc, mit Datum und Betrag', () {
    List<SearchHit> run(String q) => searchAll(q,
        bookings: const [], horses: const [], tasks: const [], sets: const [], rides: const [],
        extra: const [
          SearchDoc('Notizen', 'Einkauf', 'Checkliste', 'notiz', 'n1', 'Einkauf Milch Brot'),
          SearchDoc('Läufe', 'Dauerlauf', '05.03.2026', 'sport_runs', 'r1', 'Dauerlauf Regen', date: '2026-03-05'),
          SearchDoc('Arzt & Versicherung', 'Zahnarzt', '', 'haushalt', 'm1', 'Zahnarzt', amount: 123.45),
        ]);
    expect(run('brot').single.area, 'Notizen');
    expect(run('05.03.2026').single.group, 'Läufe');
    expect(run('März 2026').single.id, 'r1');
    expect(run('123,45').single.area, 'Haushalt');
    expect(run('gibtesnicht'), isEmpty);
  });
}
