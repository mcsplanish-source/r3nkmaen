import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/logic/search.dart';
import 'package:flutter_test/flutter_test.dart';

// 2.44.0: Die Suche findet auch Pferde-Gesundheit, Pferdekalender, Tagesnotizen, Reitdetails, Checklisten
// und weitere Pferde- und Reitfelder. Alle Daten sind erfunden.

void main() {
  test('Zusätzliche Bereiche gehören zu Reiten und werden gefunden', () {
    const docs = [
      SearchDoc('Pferde-Gesundheit', 'Luna · Wurmkur', 'zuletzt 01.05.2026', 'horse_open', 'h1', 'Wurmkur Paste'),
      SearchDoc('Pferdekalender', 'Luna · Longieren', '02.05.2026', 'horse_open', 'h1', 'Longieren Anna'),
      SearchDoc('Tagesnotizen', '03.05.2026', 'Hufschmied kommt', 'cal_day', 'c1', 'Hufschmied kommt'),
      SearchDoc('Checklisten', 'Turnier Packliste', 'Checkliste (Reiten)', 'checkliste', 'k1', 'Turnier Packliste Trense'),
    ];
    List<SearchHit> run(String q) => searchAll(q,
        bookings: const [], horses: const [], tasks: const [], sets: const [], rides: const [], extra: docs);
    expect(run('wurmkur').single.area, 'Reiten');
    expect(run('longieren').single.group, 'Pferdekalender');
    expect(run('hufschmied').single.area, 'Reiten');
    expect(run('trense').single.table, 'checkliste');
    expect(run('03.05.2026').single.group, 'Tagesnotizen');
  });
}
