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
  });
  final String id, name;
  final bool dark;
  final Color cream, creamDark, card, border, petrol, petrolDark, railDim, input, inputText;
  final Color green, greenText, yellow, yellowText, orange, orangeText, red, redText;
  final Color text, textDim, positive;
  final Color dienstFrueh, dienstSpaet, dienstNacht, dienstUrlaub, dienstSonst;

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
  static Palette byId(String? id) => all.firstWhere((p) => p.id == id, orElse: () => standard);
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
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: p.dark ? Brightness.dark : Brightness.light,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.cream,
    canvasColor: p.cream,
    fontFamily: 'Arial',
    appBarTheme: AppBarTheme(backgroundColor: p.petrolDark, foregroundColor: Colors.white, elevation: 0),
    cardTheme: CardThemeData(
      color: p.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: p.border)),
    ),
    dialogTheme: DialogThemeData(backgroundColor: p.card),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: p.cream),
    dataTableTheme: DataTableThemeData(dividerThickness: 0.6),
    outlinedButtonTheme: OutlinedButtonThemeData(style: outlined),
    textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: p.petrol)),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.petrol,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.input,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: p.border)),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: p.petrolDark,
      selectedIconTheme: const IconThemeData(color: Colors.white),
      unselectedIconTheme: IconThemeData(color: p.railDim),
      selectedLabelTextStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      unselectedLabelTextStyle: TextStyle(color: p.railDim),
      indicatorColor: p.petrol,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: p.creamDark,
      indicatorColor: p.petrol.withValues(alpha: 0.25),
    ),
    dividerColor: p.border,
  );
}

/// Eingabetext in blauer Schrift auf gelbem Grund, wie in Excel.
TextStyle get inputTextStyle => TextStyle(color: AppColors.inputText);


/// Wählt das Farbschema: eines der festen Schemen oder „System folgen“.
class ThemeController extends ChangeNotifier {
  ThemeController({String? mode, Brightness systemBrightness = Brightness.light})
      : _mode = mode ?? 'standard',
        _system = systemBrightness {
    _apply();
  }

  String _mode;
  Brightness _system;

  static const systemId = 'system';

  /// 'standard', 'kuehl', 'dunkel', 'schwarz' oder 'system'.
  String get mode => _mode;

  Palette get palette {
    if (_mode == systemId) {
      return _system == Brightness.dark ? Palette.dunkel : Palette.standard;
    }
    return Palette.byId(_mode);
  }

  void _apply() => AppColors.use(palette);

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
