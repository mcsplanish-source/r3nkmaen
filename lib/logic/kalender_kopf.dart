/// Welche Zeiten der Arbeitskalender zeigt: Felder über dem Monat und Werte je Tag.
/// Jedes Feld lässt sich ein- oder ausblenden, nur für dieses Gerät gemerkt.
enum KopfFeld {
  uebertrag('Überstunden aus dem Vormonat', 'Stundenkonto am Ende des Vormonats'),
  soll('Soll', 'Monatssoll laut Dienstplan'),
  ist('Ist', 'Geleistete Stunden im Monat'),
  mehrMinder('Mehr/Minder', 'Ist minus Soll im Monat'),
  kontoEnde('Konto Monatsende', 'Stundenkonto am Ende des Monats'),
  beginnNachSoll('Monatsbeginn nach vollem Soll', 'Stand, wenn das ganze Monatssoll am Ersten abgezogen ist'),
  kappung('Verfall Kappung', 'Nur sichtbar, wenn im Monat Stunden verfallen'),
  tagIst('Ist je Tag', 'Rechts in jeder Tageszeile'),
  tagSoll('Soll je Tag', 'Rechts in jeder Tageszeile, unter dem Ist');

  const KopfFeld(this.label, this.hinweis);
  final String label, hinweis;

  /// Felder über dem Monat (die übrigen stehen in den Tageszeilen).
  bool get imKopf => this != tagIst && this != tagSoll;
}

/// Ausgeblendete Felder. Standard: alles sichtbar.
class KopfFelder {
  const KopfFelder(this.hidden);
  final Set<KopfFeld> hidden;

  static const key = 'arbeitKalenderZeiten';
  static const alle = KopfFelder({});

  bool on(KopfFeld f) => !hidden.contains(f);

  int get ausCount => hidden.length;

  KopfFelder toggled(KopfFeld f) => KopfFelder(hidden.contains(f) ? ({...hidden}..remove(f)) : {...hidden, f});

  /// „soll,ist“ = diese sind ausgeblendet. Unbekannte Namen werden übergangen.
  String encode() => [for (final f in KopfFeld.values) if (hidden.contains(f)) f.name].join(',');

  static KopfFelder parse(String? s) {
    if (s == null || s.isEmpty) return alle;
    return KopfFelder({
      for (final p in s.split(','))
        for (final f in KopfFeld.values)
          if (f.name == p.trim()) f,
    });
  }
}
