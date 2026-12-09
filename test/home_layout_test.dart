import 'package:eigene_app/logic/home_layout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Startseite: speichern, lesen, ordnen', () {
    var l = HomeLayout.standard.toggled(HomeCard.hinweise).moved(HomeCard.finanzen, -5);
    expect(l.order.first, HomeCard.finanzen);
    expect(l.visible.contains(HomeCard.hinweise), isFalse);
    final back = HomeLayout.parse(l.encode());
    expect(back.order, l.order);
    expect(back.hidden, {HomeCard.hinweise});
    // Unbekanntes wird ignoriert, Fehlendes ergänzt
    final odd = HomeLayout.parse('x,-zuletzt,heute');
    expect(odd.order.length, HomeCard.values.length);
    expect(odd.hidden, {HomeCard.zuletzt});
    expect(HomeLayout.parse(null).order, HomeCard.values);
  });
}
