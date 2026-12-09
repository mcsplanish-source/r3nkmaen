import 'package:eigene_app/logic/holidays.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Ostersonntag', () {
    expect(Holidays.easterSunday(2026), DateTime(2026, 4, 5));
    expect(Holidays.easterSunday(2027), DateTime(2027, 3, 28));
    expect(Holidays.easterSunday(2028), DateTime(2028, 4, 16));
  });

  test('Vorbelegung: bundesweite Feiertage 2026', () {
    final h = Holidays.forYear(2026);
    expect(h.length, 9);
    expect(h[DateTime(2026, 4, 3)], 'Karfreitag');
    expect(h[DateTime(2026, 5, 14)], 'Christi Himmelfahrt');
    expect(h[DateTime(2026, 5, 25)], 'Pfingstmontag');
    expect(h[DateTime(2026, 10, 3)], 'Tag der Deutschen Einheit');
    expect(h[DateTime(2026, 6, 4)], isNull); // Fronleichnam nur als eigener Eintrag
    expect(h[DateTime(2026, 11, 1)], isNull); // Allerheiligen ebenso
    expect(Holidays.nameOf(DateTime(2026, 12, 25, 14, 30)), '1. Weihnachtstag');
    expect(Holidays.nameOf(DateTime(2026, 12, 24)), isNull);
  });
}
