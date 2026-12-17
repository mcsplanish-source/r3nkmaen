import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Die Figuren aus den Bildern (Ausschnitte, die Originale bleiben unverändert).
/// Sie erscheinen nur im Wolken-Schema und nur, wenn sie in „Design“ nicht abgeschaltet sind.
enum Figur {
  /// Mädchen und Wolkenmännchen auf der Wolkenschaukel (Startseite).
  schaukel('assets/figuren/schaukel.webp', 720 / 364, Alignment(0, 0.38)),

  /// Mädchen und Wolkenmännchen im goldenen Abendlicht (Wolke Gold).
  abend('assets/figuren/abend.webp', 640 / 375, Alignment(0, 0.0)),

  /// Bär mit Mond (leere Listen).
  baer('assets/figuren/baer.webp', 360 / 322, Alignment.center),

  /// Mädchen, Wolkenmännchen und Pferd (Sperrbildschirm, Reiten).
  pferd('assets/figuren/pferd.webp', 560 / 531, Alignment.center);

  const Figur(this.asset, this.verhaeltnis, this.ausrichtung);
  final String asset;

  /// Welcher Teil bleibt im Banner sichtbar, wenn das Bild beschnitten wird.
  final Alignment ausrichtung;

  /// Breite durch Höhe.
  final double verhaeltnis;

  /// Bild der Startseite: in den goldenen Schemen das Abendlicht, im Lavendel-Schema das Pferd, sonst die Schaukel.
  static Figur get start => switch (AppColors.current.id) {
        'w-gold' || 'w-mond' => abend,
        'w-pferd' => pferd,
        _ => schaukel,
      };
}

/// Zeigt eine Figur mit weichen Ecken; ohne Wolken-Schema oder bei abgeschalteten Figuren nichts.
class FigurBild extends StatelessWidget {
  const FigurBild(this.figur, {super.key, this.hoehe = 120, this.radius = 20});
  final Figur figur;
  final double hoehe;
  final double radius;

  @override
  Widget build(BuildContext context) {
    if (!AppStil.figurenSichtbar) return const SizedBox.shrink();
    return Semantics(
      image: true,
      label: 'Illustration',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(figur.asset, height: hoehe, width: hoehe * figur.verhaeltnis, fit: BoxFit.cover, color: _abdunkeln(), colorBlendMode: BlendMode.modulate, excludeFromSemantics: true),
      ),
    );
  }
}

/// Breite Figur als Kopfbild einer Seite. Die Breite ist begrenzt (am PC nicht über [maxBreite]),
/// die Höhe folgt der Breite (Seitenverhältnis [verhaeltnis], höchstens [maxHoehe]); so bleiben die
/// Figuren am Handy wie am PC ganz im Bild und werden nicht stark vergrößert.
class FigurBanner extends StatelessWidget {
  const FigurBanner(this.figur, {super.key, this.verhaeltnis = 2.2, this.maxHoehe = 230, this.maxBreite = 480, this.radius = 20});
  final Figur figur;

  /// Breite durch Höhe des Ausschnitts.
  final double verhaeltnis;
  final double maxHoehe;
  final double maxBreite;
  final double radius;

  /// Größe des Kopfbilds bei verfügbarer Breite [verfuegbar]: (Breite, Höhe).
  static (double, double) groesse(double verfuegbar, {double verhaeltnis = 2.2, double maxHoehe = 230, double maxBreite = 480}) {
    final b = verfuegbar < maxBreite ? verfuegbar : maxBreite;
    final h = b / verhaeltnis;
    return (b, h < maxHoehe ? h : maxHoehe);
  }

  @override
  Widget build(BuildContext context) {
    if (!AppStil.figurenSichtbar) return const SizedBox.shrink();
    return LayoutBuilder(builder: (context, box) {
      final (b, h) = groesse(box.hasBoundedWidth ? box.maxWidth : maxBreite, verhaeltnis: verhaeltnis, maxHoehe: maxHoehe, maxBreite: maxBreite);
      return Center(
        child: Semantics(
          image: true,
          label: 'Illustration',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: SizedBox(
              width: b,
              height: h,
              child: Image.asset(figur.asset, fit: BoxFit.cover, alignment: figur.ausrichtung, color: _abdunkeln(), colorBlendMode: BlendMode.modulate, excludeFromSemantics: true),
            ),
          ),
        ),
      );
    });
  }
}

/// Im dunklen Wolken-Schema leicht abgedunkelt, damit die hellen Bilder nicht blenden.
Color? _abdunkeln() => AppColors.current.dark ? const Color(0xFFC4C4D0) : null;
