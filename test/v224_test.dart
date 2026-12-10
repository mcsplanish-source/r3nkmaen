import 'package:eigene_app/ui/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double kontrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  test('Kal3nder-Farbschemen: eindeutige Kennungen, Theme baubar, lesbar', () {
    final ids = Palette.alle.map((p) => p.id).toList();
    expect(ids.toSet().length, ids.length);
    expect(Palette.kal3nder, hasLength(11));
    for (final p in Palette.kal3nder) {
      expect(Palette.byId(p.id).id, p.id);
      expect(buildTheme(p).brightness, p.dark ? Brightness.dark : Brightness.light);
      // Schrift auf Hintergrund und auf Karten, weiße Schrift auf der Titelleiste, Knöpfe auf Karten
      expect(kontrast(p.text, p.cream), greaterThanOrEqualTo(4.5), reason: '${p.id}: Text auf Hintergrund');
      expect(kontrast(p.text, p.card), greaterThanOrEqualTo(4.5), reason: '${p.id}: Text auf Karte');
      expect(kontrast(p.textDim, p.cream), greaterThanOrEqualTo(3.0), reason: '${p.id}: gedämpfter Text');
      expect(kontrast(Colors.white, p.petrolDark), greaterThanOrEqualTo(4.5), reason: '${p.id}: Titelleiste');
      expect(kontrast(p.petrol, p.card), greaterThanOrEqualTo(3.0), reason: '${p.id}: Knöpfe');
      expect(kontrast(Colors.white, p.petrol), greaterThanOrEqualTo(3.0), reason: '${p.id}: weiße Schrift auf Knopf');
      expect(kontrast(p.railDim, p.petrolDark), greaterThanOrEqualTo(3.0), reason: '${p.id}: Seitenmenü');
    }
    expect(Palette.byId('gibt-es-nicht').id, 'standard');
  });
}
