// ignore_for_file: prefer_initializing_formals
import 'package:material_ui/material_ui.dart';

/// Eine Farbpalette (Farbschema) der App.
class Palette {
  const Palette({
    required this.id,
    required this.name,
    required this.dark,
    required this.cream,
    required this.creamDark,
    required this.card,
    required this.border,
    required this.petrol,
    required this.petrolDark,
    required this.railDim,
    required this.input,
    required this.inputText,
    required this.green,
    required this.greenText,
    required this.yellow,
    required this.yellowText,
    required this.orange,
    required this.orangeText,
    required this.red,
    required this.redText,
    required this.text,
    required this.textDim,
    required this.positive,
    required this.dienstFrueh,
    required this.dienstSpaet,
    required this.dienstNacht,
    required this.dienstUrlaub,
    required this.dienstSonst,
    this.wolke = false,
  });
  final String id, name;
  final bool dark;
  final Color cream, creamDark, card, border, petrol, petrolDark, railDim, input, inputText;
  final Color green, greenText, yellow, yellowText, orange, orangeText, red, redText;
  final Color text, textDim, positive;
  final Color dienstFrueh, dienstSpaet, dienstNacht, dienstUrlaub, dienstSonst;

  /// Wolken-Schemen: nur hier erscheinen auf Wunsch die Figuren aus den Bildern.
  final bool wolke;

  /// Wie bisher: Cremeweiß und Petrol (Standard).
  static const standard = Palette(
    id: 'standard', name: 'Standard (hell, creme)', dark: false,
    cream: Color(0xFFFBF7EE), creamDark: Color(0xFFF1EBDC), card: Colors.white, border: Color(0xFFD9D2BF),
    petrol: Color(0xFF1B6B73), petrolDark: Color(0xFF24364B), railDim: Color(0xFFB7C4CF),
    input: Color(0xFFFFF4C2), inputText: Color(0xFF1F3FBF),
    green: Color(0xFFE2EFDA), greenText: Color(0xFF375623), yellow: Color(0xFFFFEB9C), yellowText: Color(0xFF9C5700),
    orange: Color(0xFFF8CBAD), orangeText: Color(0xFF843C0C), red: Color(0xFFFFC7CE), redText: Color(0xFF9C0006),
    text: Color(0xFF1E2A33), textDim: Color(0xFF5E6A73), positive: Color(0xFF2E7D32),
    dienstFrueh: Color(0xFFFFF2B8), dienstSpaet: Color(0xFFFBD5B0), dienstNacht: Color(0xFFC9D6F2),
    dienstUrlaub: Color(0xFFCDE8C4), dienstSonst: Color(0xFFE6E0F0),
  );

  /// Zweites helles Schema: kühles Blaugrau.
  static const kuehl = Palette(
    id: 'kuehl', name: 'Hell-Kühl (hell, blaugrau)', dark: false,
    cream: Color(0xFFF1F4F9), creamDark: Color(0xFFE3E9F2), card: Colors.white, border: Color(0xFFC9D3E0),
    petrol: Color(0xFF2557A7), petrolDark: Color(0xFF1B2B45), railDim: Color(0xFFB4C2D6),
    input: Color(0xFFE6EEFB), inputText: Color(0xFF16399B),
    green: Color(0xFFDDF0E3), greenText: Color(0xFF1E5B34), yellow: Color(0xFFFFF0B8), yellowText: Color(0xFF8A5A00),
    orange: Color(0xFFFAD9C3), orangeText: Color(0xFF7C3410), red: Color(0xFFFBD0D6), redText: Color(0xFF9B1020),
    text: Color(0xFF18222F), textDim: Color(0xFF5A6778), positive: Color(0xFF237A3B),
    dienstFrueh: Color(0xFFFFF0B8), dienstSpaet: Color(0xFFFAD9C3), dienstNacht: Color(0xFFCAD8F3),
    dienstUrlaub: Color(0xFFD4EBD2), dienstSonst: Color(0xFFE3DEF1),
  );

  static const dunkel = Palette(
    id: 'dunkel', name: 'Dunkel (dunkelgrau)', dark: true,
    cream: Color(0xFF1C2126), creamDark: Color(0xFF262D33), card: Color(0xFF262D33), border: Color(0xFF3B454D),
    petrol: Color(0xFF3FA2AB), petrolDark: Color(0xFF14191D), railDim: Color(0xFF8E9AA5),
    input: Color(0xFF303A43), inputText: Color(0xFFA9C0FF),
    green: Color(0xFF223A2A), greenText: Color(0xFFA9D8B0), yellow: Color(0xFF47401F), yellowText: Color(0xFFF1D77A),
    orange: Color(0xFF4A3426), orangeText: Color(0xFFF3B58C), red: Color(0xFF4A2429), redText: Color(0xFFFF9DA7),
    text: Color(0xFFE6E9EC), textDim: Color(0xFFA0ABB5), positive: Color(0xFF7CCB86),
    dienstFrueh: Color(0xFF4C4524), dienstSpaet: Color(0xFF55392A), dienstNacht: Color(0xFF283B5E),
    dienstUrlaub: Color(0xFF28483A), dienstSonst: Color(0xFF3A3452),
  );

  static const schwarz = Palette(
    id: 'schwarz', name: 'Schwarz (OLED, spart Akku)', dark: true,
    cream: Color(0xFF000000), creamDark: Color(0xFF0D0F11), card: Color(0xFF0E1012), border: Color(0xFF2A2F34),
    petrol: Color(0xFF3FA2AB), petrolDark: Color(0xFF000000), railDim: Color(0xFF8E9AA5),
    input: Color(0xFF161B20), inputText: Color(0xFFA9C0FF),
    green: Color(0xFF14291B), greenText: Color(0xFFA9D8B0), yellow: Color(0xFF332E14), yellowText: Color(0xFFF1D77A),
    orange: Color(0xFF35241A), orangeText: Color(0xFFF3B58C), red: Color(0xFF35181C), redText: Color(0xFFFF9DA7),
    text: Color(0xFFE6E9EC), textDim: Color(0xFF9AA5AF), positive: Color(0xFF7CCB86),
    dienstFrueh: Color(0xFF3A3519), dienstSpaet: Color(0xFF402B1F), dienstNacht: Color(0xFF1D2C47),
    dienstUrlaub: Color(0xFF1E3629), dienstSonst: Color(0xFF2B2640),
  );

  static const all = [standard, kuehl, dunkel, schwarz];

  /// Wolken-Schemen nach den Bildern mit Mädchen, Wolkenmännchen, Bär und Pferd (Kennung „w-…“).
  /// Hintergründe wie der Himmel auf den Bildern, Knöpfe und Kopfleiste etwas kräftiger, damit Schrift lesbar bleibt.
  static const wolkeHell = Palette(
    id: 'w-hell', name: 'Wolke (hell, Himmelblau und Lavendel)', dark: false, wolke: true,
    cream: Color(0xFFF2F1FA), creamDark: Color(0xFFE3E2F3), card: Color(0xFFFFFDFA), border: Color(0xFFD5D3EA),
    petrol: Color(0xFF5D6CB0), petrolDark: Color(0xFF454E82), railDim: Color(0xFFC5CAEA),
    input: Color(0xFFFFF3D9), inputText: Color(0xFF2F3E9A),
    green: Color(0xFFE2EFDA), greenText: Color(0xFF375623), yellow: Color(0xFFFFEB9C), yellowText: Color(0xFF9C5700),
    orange: Color(0xFFF8CBAD), orangeText: Color(0xFF843C0C), red: Color(0xFFFFC7CE), redText: Color(0xFF9C0006),
    text: Color(0xFF2D3047), textDim: Color(0xFF6A6D89), positive: Color(0xFF2E7D32),
    dienstFrueh: Color(0xFFF6E6A6), dienstSpaet: Color(0xFFF5D8D0), dienstNacht: Color(0xFFC6D4F0),
    dienstUrlaub: Color(0xFFCDE8C4), dienstSonst: Color(0xFFD9D4EC),
  );

  static const wolkeDunkel = Palette(
    id: 'w-dunkel', name: 'Wolke (dunkel, Nachthimmel)', dark: true, wolke: true,
    cream: Color(0xFF1D1F33), creamDark: Color(0xFF272A42), card: Color(0xFF2A2D47), border: Color(0xFF3E4262),
    petrol: Color(0xFF6875BE), petrolDark: Color(0xFF14162A), railDim: Color(0xFFA9ABC8),
    input: Color(0xFF33365A), inputText: Color(0xFFC9D4FF),
    green: Color(0xFF223A2A), greenText: Color(0xFFA9D8B0), yellow: Color(0xFF47401F), yellowText: Color(0xFFF1D77A),
    orange: Color(0xFF4A3426), orangeText: Color(0xFFF3B58C), red: Color(0xFF4A2429), redText: Color(0xFFFF9DA7),
    text: Color(0xFFECEAF6), textDim: Color(0xFFA9ABC8), positive: Color(0xFF7CCB86),
    dienstFrueh: Color(0xFF4C4524), dienstSpaet: Color(0xFF55392A), dienstNacht: Color(0xFF283B5E),
    dienstUrlaub: Color(0xFF28483A), dienstSonst: Color(0xFF3A3452),
  );

  static const wolkeGold = Palette(
    id: 'w-gold', name: 'Wolke (hell, Gold und Abendlicht)', dark: false, wolke: true,
    cream: Color(0xFFFBF1DC), creamDark: Color(0xFFF0E0BE), card: Color(0xFFFFFAF0), border: Color(0xFFE2CFA6),
    petrol: Color(0xFF9A6A2E), petrolDark: Color(0xFF5A3F1E), railDim: Color(0xFFE5CFA3),
    input: Color(0xFFFFF8E6), inputText: Color(0xFF2F3E9A),
    green: Color(0xFFE2EFDA), greenText: Color(0xFF375623), yellow: Color(0xFFFFEB9C), yellowText: Color(0xFF9C5700),
    orange: Color(0xFFF8CBAD), orangeText: Color(0xFF843C0C), red: Color(0xFFFFC7CE), redText: Color(0xFF9C0006),
    text: Color(0xFF3A2C1A), textDim: Color(0xFF75654F), positive: Color(0xFF2E7D32),
    dienstFrueh: Color(0xFFFFF2B8), dienstSpaet: Color(0xFFFBD5B0), dienstNacht: Color(0xFFC9D6F2),
    dienstUrlaub: Color(0xFFCDE8C4), dienstSonst: Color(0xFFE6E0F0),
  );


  /// Weitere Wolken-Schemen (ab 2.50.0), ebenfalls nach den Bildern:
  /// Morgenrot (rosa Wolken mit dem Bären), Pferd (Lavendel und Fuchsbraun),
  /// Abendrot (dunkel, Dämmerung) und Mondgold (dunkel, goldene Monde).
  static const wolkeMorgenrot = Palette(
    id: 'w-morgenrot', name: 'Wolke (hell, Morgenrot und Rosa)', dark: false, wolke: true,
    cream: Color(0xFFF8EEF0), creamDark: Color(0xFFEEDDE3), card: Color(0xFFFFFBFA), border: Color(0xFFE4CDD5),
    petrol: Color(0xFFA4587A), petrolDark: Color(0xFF6B3A55), railDim: Color(0xFFE9CCDA),
    input: Color(0xFFFFF1E6), inputText: Color(0xFF2F3E9A),
    green: Color(0xFFE2EFDA), greenText: Color(0xFF375623), yellow: Color(0xFFFFEB9C), yellowText: Color(0xFF9C5700),
    orange: Color(0xFFF8CBAD), orangeText: Color(0xFF843C0C), red: Color(0xFFFFC7CE), redText: Color(0xFF9C0006),
    text: Color(0xFF3A2B35), textDim: Color(0xFF7A6070), positive: Color(0xFF2E7D32),
    dienstFrueh: Color(0xFFF6E6A6), dienstSpaet: Color(0xFFF5D8D0), dienstNacht: Color(0xFFC6D4F0),
    dienstUrlaub: Color(0xFFCDE8C4), dienstSonst: Color(0xFFE6D6EA),
  );

  static const wolkePferd = Palette(
    id: 'w-pferd', name: 'Wolke (hell, Lavendel und Fuchsbraun)', dark: false, wolke: true,
    cream: Color(0xFFF4F0F7), creamDark: Color(0xFFE7E0EE), card: Color(0xFFFFFCF8), border: Color(0xFFDCD2E4),
    petrol: Color(0xFF9C5A2B), petrolDark: Color(0xFF54466E), railDim: Color(0xFFD7CDE8),
    input: Color(0xFFFFF3D9), inputText: Color(0xFF2F3E9A),
    green: Color(0xFFE2EFDA), greenText: Color(0xFF375623), yellow: Color(0xFFFFEB9C), yellowText: Color(0xFF9C5700),
    orange: Color(0xFFF8CBAD), orangeText: Color(0xFF843C0C), red: Color(0xFFFFC7CE), redText: Color(0xFF9C0006),
    text: Color(0xFF33293A), textDim: Color(0xFF6E6478), positive: Color(0xFF2E7D32),
    dienstFrueh: Color(0xFFF6E6A6), dienstSpaet: Color(0xFFF5D8D0), dienstNacht: Color(0xFFC6D4F0),
    dienstUrlaub: Color(0xFFCDE8C4), dienstSonst: Color(0xFFD9D4EC),
  );

  static const wolkeAbend = Palette(
    id: 'w-abend', name: 'Wolke (dunkel, Abendrot)', dark: true, wolke: true,
    cream: Color(0xFF2A2234), creamDark: Color(0xFF352B40), card: Color(0xFF3A2F46), border: Color(0xFF54475F),
    petrol: Color(0xFFB5698C), petrolDark: Color(0xFF17121F), railDim: Color(0xFFC9B3C6),
    input: Color(0xFF47394F), inputText: Color(0xFFFFD9C2),
    green: Color(0xFF223A2A), greenText: Color(0xFFA9D8B0), yellow: Color(0xFF47401F), yellowText: Color(0xFFF1D77A),
    orange: Color(0xFF4A3426), orangeText: Color(0xFFF3B58C), red: Color(0xFF4A2429), redText: Color(0xFFFF9DA7),
    text: Color(0xFFF3E9EF), textDim: Color(0xFFC4B2C0), positive: Color(0xFF7CCB86),
    dienstFrueh: Color(0xFF4C4524), dienstSpaet: Color(0xFF55392A), dienstNacht: Color(0xFF283B5E),
    dienstUrlaub: Color(0xFF28483A), dienstSonst: Color(0xFF4A3552),
  );

  static const wolkeMond = Palette(
    id: 'w-mond', name: 'Wolke (dunkel, Mondgold)', dark: true, wolke: true,
    cream: Color(0xFF241E16), creamDark: Color(0xFF2E261B), card: Color(0xFF332A1E), border: Color(0xFF5A4C36),
    petrol: Color(0xFFB07A2E), petrolDark: Color(0xFF15110B), railDim: Color(0xFFCDB78F),
    input: Color(0xFF3F3424), inputText: Color(0xFFF6E6A6),
    green: Color(0xFF223A2A), greenText: Color(0xFFA9D8B0), yellow: Color(0xFF47401F), yellowText: Color(0xFFF1D77A),
    orange: Color(0xFF4A3426), orangeText: Color(0xFFF3B58C), red: Color(0xFF4A2429), redText: Color(0xFFFF9DA7),
    text: Color(0xFFF4EAD6), textDim: Color(0xFFC8B898), positive: Color(0xFF7CCB86),
    dienstFrueh: Color(0xFF4C4524), dienstSpaet: Color(0xFF55392A), dienstNacht: Color(0xFF283B5E),
    dienstUrlaub: Color(0xFF28483A), dienstSonst: Color(0xFF3A3452),
  );

  static const wolken = [wolkeHell, wolkeMorgenrot, wolkePferd, wolkeGold, wolkeDunkel, wolkeAbend, wolkeMond];


  /// Farbschemen aus Kal3nder (Kennung „k-…“): aus einer Grundfarbe berechnet, siehe [fromSeed].
  static final kal3nder = <Palette>[
    fromSeed('k-hell', 'Kal3nder: Hell (grün-türkis)', const Color(0xFF00796B), Brightness.light),
    fromSeed('k-blau', 'Kal3nder: Blau', const Color(0xFF1565C0), Brightness.light),
    fromSeed('k-sand', 'Kal3nder: Sand', const Color(0xFFB08D57), Brightness.light),
    fromSeed('k-rose', 'Kal3nder: Rose', const Color(0xFFC2185B), Brightness.light),
    fromSeed('k-sand-petrol', 'Kal3nder: Sand-Petrol (warm)', const Color(0xFF0F5C63), Brightness.light, warm: true),
    fromSeed('k-kontrast-hell', 'Kal3nder: Kontrast hell', const Color(0xFF00796B), Brightness.light, highContrast: true),
    fromSeed('k-dunkel', 'Kal3nder: Dunkel', const Color(0xFF00796B), Brightness.dark),
    fromSeed('k-wald', 'Kal3nder: Wald', const Color(0xFF2E7D32), Brightness.dark),
    fromSeed('k-violett', 'Kal3nder: Violett', const Color(0xFF7E57C2), Brightness.dark),
    fromSeed('k-nacht', 'Kal3nder: Nacht (OLED)', const Color(0xFF00796B), Brightness.dark, amoled: true),
    fromSeed('k-kontrast-dunkel', 'Kal3nder: Kontrast dunkel', const Color(0xFF00796B), Brightness.dark, highContrast: true),
  ];

  static List<Palette> get alle => [...all, ...wolken, ...kal3nder];

  static Palette byId(String? id) => alle.firstWhere((p) => p.id == id, orElse: () => standard);

  /// Berechnet ein Schema wie in Kal3nder aus einer Grundfarbe (Material-Farbschema).
  /// Die Statusfarben (grün, gelb, orange, rot) und die Dienstfarben bleiben die der hellen
  /// oder dunklen Grundpalette, damit Ampeln und Dienste überall gleich lesbar sind.
  static Palette fromSeed(String id, String name, Color seed, Brightness brightness,
      {bool amoled = false, bool highContrast = false, bool warm = false}) {
    final dark = brightness == Brightness.dark;
    var cs = ColorScheme.fromSeed(seedColor: seed, brightness: brightness, contrastLevel: highContrast ? 1.0 : 0.0);
    if (warm) {
      cs = cs.copyWith(
        primary: const Color(0xFF0F5C63),
        surface: const Color(0xFFFAF3E6),
        onSurface: const Color(0xFF2B2418),
        onSurfaceVariant: const Color(0xFF5E5545),
        surfaceContainerLowest: const Color(0xFFFFFBF3),
        surfaceContainerHigh: const Color(0xFFEBE1CB),
        outlineVariant: const Color(0xFFD8CCB2),
      );
    }
    final base = dark ? dunkel : standard;
    final hsl = HSLColor.fromColor(cs.primary);
    final Color cream = amoled ? Colors.black : cs.surface;
    final Color creamDark = amoled ? const Color(0xFF111111) : cs.surfaceContainerHigh;
    final Color card = amoled ? const Color(0xFF0A0A0A) : (dark ? cs.surfaceContainerLow : cs.surfaceContainerLowest);
    // Hauptfarbe für Knöpfe mit weißer Schrift: In dunklen Schemen ist die Material-Primärfarbe sehr hell,
    // sie wird auf eine mittlere Helligkeit gesetzt, damit weiße Schrift lesbar bleibt.
    Color petrol = cs.primary;
    if (dark) {
      // Ausgleich: weiße Schrift auf Knöpfen und die Hauptfarbe selbst auf dunklen Karten sollen beide lesbar sein.
      var best = -1.0;
      for (var l = 0.30; l <= 0.70; l += 0.02) {
        final c = hsl.withLightness(l).toColor();
        final m = [_kontrast(Colors.white, c), _kontrast(c, card)].reduce((x, y) => x < y ? x : y);
        if (m > best) {
          best = m;
          petrol = c;
        }
      }
    }
    final Color petrolDark = dark
        ? (amoled ? Colors.black : Color.lerp(cs.surfaceContainerLowest, Colors.black, 0.3)!)
        : hsl.withLightness((hsl.lightness * 0.55).clamp(0.12, 0.3)).toColor();
    return Palette(
      id: id, name: name, dark: dark,
      cream: cream, creamDark: creamDark, card: card, border: cs.outlineVariant,
      petrol: petrol, petrolDark: petrolDark,
      railDim: Color.lerp(Colors.white, petrolDark, 0.3)!,
      input: base.input, inputText: base.inputText,
      green: base.green, greenText: base.greenText, yellow: base.yellow, yellowText: base.yellowText,
      orange: base.orange, orangeText: base.orangeText, red: base.red, redText: base.redText,
      text: cs.onSurface, textDim: cs.onSurfaceVariant, positive: base.positive,
      dienstFrueh: base.dienstFrueh, dienstSpaet: base.dienstSpaet, dienstNacht: base.dienstNacht,
      dienstUrlaub: base.dienstUrlaub, dienstSonst: base.dienstSonst,
    );
  }
}

double _kontrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return ((la > lb ? la : lb) + 0.05) / ((la > lb ? lb : la) + 0.05);
}

/// Darstellung unabhängig vom Farbschema: Figuren aus den Bildern (nur in Wolken-Schemen) ein/aus.
/// Wird vom [ThemeController] gesetzt.
class AppStil {
  AppStil._();
  static bool figuren = true;

  /// Form „Rund“ (große Rundungen, mehr Luft, weiche Titelzeilen) statt „Klassisch“. Gilt für alle Farbschemen.
  static bool rund = false;

  /// Rundung: erster Wert klassisch, zweiter rund.
  static double radius(double klassisch, double rundWert) => rund ? rundWert : klassisch;

  /// Schriftgröße der ganzen App als Faktor zur Schrift des Geräts (ab 2.50.0), siehe [schriftStufen].
  static double schrift = 1.0;

  /// Wählbare Stufen der Schriftgröße mit Namen.
  static const schriftStufen = <(double, String)>[(0.9, 'Klein'), (1.0, 'Normal'), (1.15, 'Groß'), (1.3, 'Sehr groß')];

  /// Nächstgelegene erlaubte Stufe (auch für alte oder fremde gespeicherte Werte).
  static double schriftStufe(double? v) {
    if (v == null || v.isNaN) return 1.0;
    var best = 1.0;
    for (final (f, _) in schriftStufen) {
      if ((f - v).abs() < (best - v).abs()) best = f;
    }
    return best;
  }

  /// Gerätschrift mal gewählte Schriftgröße, begrenzt, damit nichts unbedienbar wird.
  static TextScaler skalierer(TextScaler geraet) {
    final f = (geraet.scale(14) / 14 * schrift).clamp(0.8, 2.2);
    return TextScaler.linear(f);
  }

  /// Wendet die gewählte Schriftgröße auf alles darunter an (für MaterialApp.builder).
  static Widget mitSchrift(BuildContext context, Widget child) {
    if (schrift == 1.0) return child;
    final mq = MediaQuery.of(context);
    return MediaQuery(data: mq.copyWith(textScaler: skalierer(mq.textScaler)), child: child);
  }

  /// Figuren erscheinen nur im Wolken-Schema und nur, wenn sie nicht abgeschaltet sind.
  static bool get figurenSichtbar => figuren && AppColors.current.wolke;
}

/// Die aktuell benutzten Farben. Alle Bildschirme lesen sie hier; ein Wechsel des
/// Farbschemas baut die Oberfläche neu auf.
class AppColors {
  AppColors._();
  static Palette _p = Palette.standard;
  static Palette get current => _p;
  static void use(Palette p) => _p = p;

  static Color get cream => _p.cream;
  static Color get creamDark => _p.creamDark;
  static Color get card => _p.card;
  static Color get border => _p.border;
  static Color get petrol => _p.petrol;
  static Color get petrolDark => _p.petrolDark;
  static Color get railDim => _p.railDim;
  static Color get input => _p.input; // Eingabefelder (gelb)
  static Color get inputText => _p.inputText; // blaue Schrift
  static Color get green => _p.green;
  static Color get greenText => _p.greenText;
  static Color get yellow => _p.yellow;
  static Color get yellowText => _p.yellowText;
  static Color get orange => _p.orange;
  static Color get orangeText => _p.orangeText;
  static Color get red => _p.red;
  static Color get redText => _p.redText;
  static Color get text => _p.text;
  static Color get textDim => _p.textDim;
  static Color get positive => _p.positive;

  /// Hintergrund für einen Dienst im Kalender; null = keiner (Frei).
  static Color? dienst(String name) {
    if (name.startsWith('Frühdienst')) return _p.dienstFrueh;
    if (name.startsWith('Spätdienst')) return _p.dienstSpaet;
    if (name.startsWith('Nachtdienst')) return _p.dienstNacht;
    if (name == 'Urlaub') return _p.dienstUrlaub;
    if (name == 'Frei') return null;
    return _p.dienstSonst;
  }
}

ThemeData buildTheme([Palette? palette]) {
  final p = palette ?? AppColors.current;
  final scheme = p.dark
      ? ColorScheme.dark(
          primary: p.petrol,
          onPrimary: Colors.white,
          secondary: p.petrol,
          surface: p.cream,
          onSurface: p.text,
          error: p.redText,
        )
      : ColorScheme.light(
          primary: p.petrol,
          onPrimary: Colors.white,
          secondary: p.petrolDark,
          surface: p.cream,
          onSurface: p.text,
          error: p.redText,
        );
  final outlined = OutlinedButton.styleFrom(
    foregroundColor: p.petrol,
    side: BorderSide(color: p.petrol, width: 1.4),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppStil.radius(8, 24))),
    padding: EdgeInsets.symmetric(horizontal: AppStil.rund ? 20 : 16, vertical: AppStil.rund ? 14 : 12),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: p.dark ? Brightness.dark : Brightness.light,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.cream,
    canvasColor: p.cream,
    fontFamily: 'Arial',
    appBarTheme: AppBarTheme(
      backgroundColor: p.petrolDark,
      foregroundColor: Colors.white,
      elevation: 0,
      shape: AppStil.rund
          ? const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)))
          : null,
    ),
    cardTheme: CardThemeData(
      color: p.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppStil.radius(10, 22)),
        side: BorderSide(color: AppStil.rund ? p.border.withValues(alpha: 0.7) : p.border),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.card,
      shape: AppStil.rund ? RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)) : null,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.cream,
      shape: AppStil.rund
          ? const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28)))
          : null,
    ),
    dataTableTheme: DataTableThemeData(dividerThickness: 0.6),
    outlinedButtonTheme: OutlinedButtonThemeData(style: outlined),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: p.petrol)),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.petrol,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppStil.radius(8, 24))),
        padding: EdgeInsets.symmetric(horizontal: AppStil.rund ? 22 : 16, vertical: AppStil.rund ? 14 : 12),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.input,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppStil.radius(8, 16)), borderSide: BorderSide(color: p.border)),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: p.petrolDark,
      selectedIconTheme: const IconThemeData(color: Colors.white),
      unselectedIconTheme: IconThemeData(color: p.railDim),
      selectedLabelTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      unselectedLabelTextStyle: TextStyle(color: p.railDim),
      indicatorColor: p.petrol,
      indicatorShape: AppStil.rund ? const StadiumBorder() : null,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.creamDark,
      indicatorColor: p.petrol.withValues(alpha: 0.25),
      indicatorShape: AppStil.rund ? const StadiumBorder() : null,
      height: AppStil.rund ? 74 : null,
    ),
    dividerColor: p.border,
  );
}

/// Eingabetext in blauer Schrift auf gelbem Grund, wie in Excel.
TextStyle get inputTextStyle => TextStyle(color: AppColors.inputText);


/// Wählt das Farbschema: eines der festen Schemen oder „System folgen“.
class ThemeController extends ChangeNotifier {
  ThemeController(
      {String? mode, Brightness systemBrightness = Brightness.light, bool figuren = true, bool rund = false, double schrift = 1.0})
      : _mode = mode ?? 'standard',
        _system = systemBrightness,
        _figuren = figuren,
        _rund = rund,
        _schrift = AppStil.schriftStufe(schrift) {
    _apply();
  }

  String _mode;
  Brightness _system;
  bool _figuren;
  bool _rund;
  double _schrift;

  /// Schriftgröße als Faktor (0,9 Klein bis 1,3 Sehr groß), nur dieses Gerät.
  double get schrift => _schrift;

  void setSchrift(double f) {
    final v = AppStil.schriftStufe(f);
    if (v == _schrift) return;
    _schrift = v;
    _apply();
    notifyListeners();
  }

  /// Form „Rund“ statt „Klassisch“.
  bool get rund => _rund;

  void setRund(bool an) {
    if (an == _rund) return;
    _rund = an;
    _apply();
    notifyListeners();
  }

  /// Figuren aus den Bildern im Wolken-Schema zeigen.
  bool get figuren => _figuren;

  void setFiguren(bool an) {
    if (an == _figuren) return;
    _figuren = an;
    _apply();
    notifyListeners();
  }

  static const systemId = 'system';

  /// 'standard', 'kuehl', 'dunkel', 'schwarz' oder 'system'.
  String get mode => _mode;

  Palette get palette {
    if (_mode == systemId) {
      return _system == Brightness.dark ? Palette.dunkel : Palette.standard;
    }
    return Palette.byId(_mode);
  }

  void _apply() {
    AppColors.use(palette);
    AppStil.figuren = _figuren;
    AppStil.rund = _rund;
    AppStil.schrift = _schrift;
  }

  void setMode(String m) {
    if (m == _mode) return;
    _mode = m;
    _apply();
    notifyListeners();
  }

  void setSystemBrightness(Brightness b) {
    if (b == _system) return;
    _system = b;
    if (_mode == systemId) {
      _apply();
      notifyListeners();
    }
  }
}
