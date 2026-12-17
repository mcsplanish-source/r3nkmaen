import 'package:eigene_app/features/finanzen/fin_widgets.dart';
import 'package:eigene_app/logic/vergleich.dart';
import 'package:eigene_app/ui/theme.dart';
import 'package:eigene_app/ui/vergleich_widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/passt_check.dart';

/// 2.49.1: Jahreszahlen und Monate in den Auswahlfeldern (Vergleich A/B u. a.) wurden am PC
/// abgeschnitten, sobald die Schrift etwas größer war (Windows-Textgröße). Die Felder wachsen jetzt mit.
void main() {
  setUpAll(ladeEchteSchriften);

  Future<void> zeige(WidgetTester tester, Widget kind, {required double breite, required double scale}) async {
    tester.view.physicalSize = Size(breite, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(Palette.standard),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Scaffold(body: SingleChildScrollView(child: kind)),
    ));
    await tester.pump();
  }

  final faelle = [
    (TargetPlatform.windows, 1400.0),
    (TargetPlatform.android, 390.0),
  ];

  for (final (pf, breite) in faelle) {
    for (final scale in [1.0, 1.3, 1.6]) {
      testWidgets('Vergleich A/B: Jahr und Monat ganz sichtbar ($pf, $breite px, Schrift ×$scale)', (tester) async {
        debugDefaultTargetPlatformOverride = pf;
        try {
          await zeige(
            tester,
            VergleichKopf(
              monate: true,
              a: const Zeitraum(2026, 9),
              b: const Zeitraum(2025, 11),
              jahre: const [2026, 2025, 2024, 2023],
              onModus: (_) {},
              onA: (_) {},
              onB: (_) {},
              extra: [
                FilterDrop<String>(label: 'Konto', value: 'Girokonto', items: const ['Girokonto', 'Tagesgeld'], show: (v) => v, width: 170, onChanged: (_) {}),
              ],
            ),
            breite: breite,
            scale: scale,
          );
          expect(tester.takeException(), isNull);
          expect(abgeschnitteneTexte(tester), isEmpty);
          expect(find.text('2026'), findsWidgets);
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      });
    }
  }

  testWidgets('Auswahlfeld wird nie breiter als die Zeile (schmales Handy)', (tester) async {
    await zeige(
      tester,
      SizedBox(
        width: 200,
        child: FilterDrop<String>(
          label: 'Konto',
          value: 'Ein sehr langer Kontoname für das Gemeinschaftskonto',
          items: const ['Ein sehr langer Kontoname für das Gemeinschaftskonto'],
          show: (v) => v,
          width: 150,
          onChanged: (_) {},
        ),
      ),
      breite: 390,
      scale: 1.0,
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(DropdownButtonFormField<String>)).width, lessThanOrEqualTo(200));
  });
}
