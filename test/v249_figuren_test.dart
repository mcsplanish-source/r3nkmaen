import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:eigene_app/features/reiten/forms.dart';
import 'package:eigene_app/ui/figuren.dart';
import 'package:eigene_app/ui/theme.dart';

void main() {
  test('Kopfbild: am PC begrenzt, am Handy volle Breite, Höhe folgt der Breite', () {
    final handy = FigurBanner.groesse(360);
    expect(handy.$1, 360);
    expect(handy.$2, closeTo(360 / 2.2, 0.01));
    final pc = FigurBanner.groesse(1400);
    expect(pc.$1, 480);
    expect(pc.$2, closeTo(480 / 2.2, 0.01));
    // Seitenverhältnis bleibt in allen Größen im Bereich, in dem die Figuren erkennbar sind.
    for (final w in <double>[300, 360, 600, 900, 1920]) {
      final g = FigurBanner.groesse(w);
      expect(g.$1 / g.$2, inInclusiveRange(2.1, 3.0));
    }
  });

  testWidgets('Kopfbild und leere Liste zeigen die Figur nur im Wolken-Schema', (tester) async {
    final c = ThemeController(mode: 'w-hell');
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Column(children: [FigurBanner(Figur.start), const Expanded(child: EmptyNote('Leer', figur: Figur.pferd))]))));
    expect(find.byType(Image), findsNWidgets(2));
    c.setMode('standard');
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: Column(key: const ValueKey('y'), children: [FigurBanner(Figur.start), const Expanded(child: EmptyNote('Leer'))]))));
    expect(find.byType(Image), findsNothing);
    expect(find.text('Leer'), findsOneWidget);
    c.dispose();
  });
}
