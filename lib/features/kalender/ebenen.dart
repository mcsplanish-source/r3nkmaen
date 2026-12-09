import 'package:material_ui/material_ui.dart';

/// Ebenen des Kalenders. Jede kann ein- oder ausgeblendet werden (gilt für alle Ansichten).
enum Ebene {
  dienst('Dienst', Color(0xFF00796B)),
  termine('Termine', Color(0xFF5E35B1)),
  reiten('Reiten / Pferd', Color(0xFF8B5A2B)),
  sport('Sport', Color(0xFF1F5FBF)),
  aufgaben('Aufgaben', Color(0xFFD9822B)),
  fristen('Fristen (TÜV)', Color(0xFF8E3FA8));

  const Ebene(this.label, this.color);
  final String label;
  final Color color;
}

/// Sichtbare Ebenen, nur für dieses Gerät gemerkt (wie die Startseite).
class Ebenen {
  const Ebenen(this.hidden);
  final Set<Ebene> hidden;

  static const key = 'kalenderEbenen';
  static const alle = Ebenen({});

  bool on(Ebene e) => !hidden.contains(e);

  Ebenen toggled(Ebene e) => Ebenen(hidden.contains(e) ? ({...hidden}..remove(e)) : {...hidden, e});

  /// „reiten,sport“ = diese sind ausgeblendet.
  String encode() => hidden.map((e) => e.name).join(',');

  static Ebenen parse(String? s) {
    if (s == null || s.isEmpty) return alle;
    return Ebenen({
      for (final p in s.split(','))
        for (final e in Ebene.values)
          if (e.name == p) e,
    });
  }
}
