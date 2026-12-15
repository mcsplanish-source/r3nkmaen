import '../data/db.dart';
import '../features/finanzen/fin_widgets.dart' show fmtEur, monthNames;
import '../features/tasks_page.dart' show taskUrgency;
import '../ui/widgets.dart' show parseIso;
import 'dates.dart';
import 'finance.dart';

/// Schlüssel der Einstellungen für das Übersichts-Widget (gelten nur auf diesem Gerät).
const kUebersicht = 'uebersicht_widget';
const kUebersichtHeute = 'uebersicht_heute';
const kUebersichtMorgen = 'uebersicht_morgen';
const kUebersichtWoche = 'uebersicht_woche';
const kUebersichtFinanzen = 'uebersicht_finanzen';
const kUebersichtHinweise = 'uebersicht_hinweise';
const kUebersichtSchnell = 'uebersicht_schnell';
const kUebersichtReihenfolge = 'uebersicht_reihenfolge';

/// Darstellung beider Widgets („Heute“ und „Übersicht“), ebenfalls nur auf diesem Gerät.
const kWidgetSchrift = 'widget_schrift';
const kWidgetFarbe = 'widget_farbe';

/// Schriftgrößen der Widgets: Schlüssel und Anzeige.
const widgetSchriften = {'klein': 'Klein', 'normal': 'Normal', 'gross': 'Groß', 'sehrgross': 'Sehr groß'};

/// Hintergründe der Widgets: Schlüssel und Anzeige.
const widgetFarben = {'petrol': 'Petrol (wie die App)', 'dunkel': 'Dunkel', 'hell': 'Hell', 'durchsichtig': 'Durchsichtig'};

/// Teile der Übersicht, die sich verschieben lassen (die Schnellknöpfe bleiben immer unten).
const uebersichtTeilNamen = {
  'heute': 'Heute',
  'morgen': 'Morgen',
  'woche': 'Nächste 7 Tage',
  'finanzen': 'Finanzen',
  'hinweise': 'Hinweise',
};
const uebersichtStandardReihenfolge = ['heute', 'morgen', 'woche', 'finanzen', 'hinweise'];

/// Teile, deren Zeilen das Handy selbst nach dem Datum auswählt (bleiben so auch nach Mitternacht richtig).
const uebersichtTagesTeile = {'heute', 'morgen', 'woche'};

/// Liest die gespeicherte Reihenfolge („hinweise,heute,finanzen“). Unbekanntes fällt weg.
/// Fehlendes (z. B. später dazugekommene Teile) kommt hinter seinen Vorgänger aus der Vorgabe, sonst ans Ende.
List<String> uebersichtReihenfolge(String? wert) {
  final out = <String>[];
  for (final t in (wert ?? '').split(',')) {
    final k = t.trim();
    if (uebersichtTeilNamen.containsKey(k) && !out.contains(k)) out.add(k);
  }
  for (var i = 0; i < uebersichtStandardReihenfolge.length; i++) {
    final k = uebersichtStandardReihenfolge[i];
    if (out.contains(k)) continue;
    final vor = i == 0 ? -1 : out.indexOf(uebersichtStandardReihenfolge[i - 1]);
    if (vor < 0) {
      out.add(k);
    } else {
      out.insert(vor + 1, k);
    }
  }
  return out;
}

const _wtKurz = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

/// Eine Zeile je Tag für „Nächste 7 Tage“: „Mi 17.12.: Dienst: F · 18:00 Zahnarzt · Aufgabe: Steuer“.
/// Ein Tag, der nur „Frei“ ist, ergibt keine Zeile (`null`); „Frei“ neben Terminen fällt weg.
String? wochenZeile(String iso, List<String> zeilen) {
  final d = parseIso(iso);
  if (d == null) return null;
  final teile = [for (final z in zeilen) if (z != 'Frei') z];
  if (teile.isEmpty) return null;
  final tag = '${_wtKurz[d.weekday - 1]} ${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.';
  return '$tag: ${teile.join(' · ')}';
}

/// Darstellung der Widgets, wie sie ans Handy geht. Unbekannte Werte gelten als Vorgabe.
Map<String, String> widgetFormat({String? schrift, String? farbe}) => {
      'schrift': widgetSchriften.containsKey(schrift) ? schrift! : 'normal',
      'farbe': widgetFarben.containsKey(farbe) ? farbe! : 'petrol',
    };

/// Welche Teile das Übersichts-Widget zeigt.
class UebersichtTeile {
  const UebersichtTeile({
    this.heute = true,
    this.morgen = false,
    this.woche = false,
    this.finanzen = false,
    this.hinweise = true,
    this.schnell = true,
  });
  final bool heute, morgen, woche, finanzen, hinweise, schnell;

  /// Ohne gespeicherten Wert gilt die Vorgabe: Morgen, Nächste 7 Tage und Finanzen aus, alles andere an.
  static UebersichtTeile aus(String? Function(String key) wert) => UebersichtTeile(
        heute: wert(kUebersichtHeute) != '0',
        morgen: wert(kUebersichtMorgen) == '1',
        woche: wert(kUebersichtWoche) == '1',
        finanzen: wert(kUebersichtFinanzen) == '1',
        hinweise: wert(kUebersichtHinweise) != '0',
        schnell: wert(kUebersichtSchnell) != '0',
      );
}

/// Betrag im Widget hervorheben: fett, grün (`p`), rot (`m`) oder nur fett (`n`).
/// Das Handy wandelt «p:…» in fette, farbige Schrift um und entfernt die Zeichen.
String widgetBetrag(String text, {required int vorzeichen}) => '«${vorzeichen > 0 ? 'p' : (vorzeichen < 0 ? 'm' : 'n')}:$text»';

/// Zeilen für „Finanzen“ im Widget: Einnahmen (grün), Ausgaben (rot) und Überschuss (grün im Plus, rot im Minus).
List<String> widgetFinanzen(Iterable<Booking> buchungen, DateTime heute) {
  final alle = buchungen.toList();
  if (alle.isEmpty) return const [];
  final s = summarize(alle, FinFilter(year: heute.year, month: heute.month), heute);
  final ein = widgetBetrag(fmtEur(s.income), vorzeichen: s.income > 0 ? 1 : 0);
  final aus = widgetBetrag(fmtEur(s.expenses), vorzeichen: s.expenses > 0 ? -1 : 0);
  final ueber = widgetBetrag(fmtEur(s.surplus, sign: true), vorzeichen: (s.surplus * 100).round().sign);
  return [
    '${monthNames[heute.month - 1]}: Einnahmen $ein',
    'Ausgaben $aus · Überschuss $ueber',
  ];
}

/// Zeilen für „Hinweise“: überfällige und bald fällige Aufgaben, TÜV/HU in den nächsten 30 Tagen.
List<String> widgetHinweise(Iterable<Task> tasks, Iterable<Vehicle> fahrzeuge, DateTime heute, {int max = 4}) {
  final out = <String>[];
  final offen = tasks.where((t) => !t.deleted && t.status != 'erledigt').toList();
  for (final t in offen) {
    if (taskUrgency(t, heute) == 3) out.add('Überfällig: ${t.title}');
  }
  for (final t in offen) {
    if (taskUrgency(t, heute) == 1) out.add('Bald fällig: ${t.title}');
  }
  for (final v in fahrzeuge) {
    final d = parseIso(v.tuvDue);
    if (v.deleted || d == null) continue;
    final tage = daysBetween(heute, d);
    if (tage <= 30) out.add(tage < 0 ? 'TÜV/HU überfällig: ${v.name}' : 'TÜV/HU in $tage Tagen: ${v.name}');
  }
  if (out.length > max) {
    final rest = out.length - (max - 1);
    return [...out.take(max - 1), '… und $rest weitere'];
  }
  return out;
}

/// Was an das Widget geht: die eingeschalteten Teile in der gewählten Reihenfolge
/// (als Liste, damit die Reihenfolge auf dem Weg zum Handy erhalten bleibt) und ob Schnellknöpfe erscheinen.
///
/// [tage] sind die Zeilen je Tag (ISO-Datum, ab heute). Für Heute, Morgen und Nächste 7 Tage gehen sie
/// je Tag mit (`tage` in der Nutzlast, mit Kurzzeile für die Woche); das Handy wählt nach seinem Datum aus,
/// damit das Widget auch nach Mitternacht ohne Öffnen der App stimmt. `zeilen` ist der Stand beim Abgleich.
Map<String, Object?> uebersichtPayload({
  required UebersichtTeile teile,
  required List<String> heute,
  required List<String> finanzen,
  required List<String> hinweise,
  List<String> reihenfolge = uebersichtStandardReihenfolge,
  Map<String, List<String>> tage = const {},
}) {
  final tagListe = tage.keys.toList()..sort();
  List<String> tagZeilen(int i) => i < tagListe.length ? tage[tagListe[i]]! : const [];
  // Die nächsten 7 Tage ab morgen; steht „Morgen“ schon eigens im Widget, beginnt die Liste übermorgen.
  final ab = teile.morgen ? 2 : 1;
  final woche = [for (var i = ab; i <= 7 && i < tagListe.length; i++) wochenZeile(tagListe[i], tage[tagListe[i]]!)]
      .whereType<String>()
      .toList();
  final inhalt = {
    'heute': teile.heute ? heute : null,
    'morgen': teile.morgen ? tagZeilen(1) : null,
    'woche': teile.woche ? woche : null,
    'finanzen': teile.finanzen && finanzen.isNotEmpty ? finanzen : null,
    'hinweise': teile.hinweise && hinweise.isNotEmpty ? hinweise : null,
  };
  final brauchtTage = teile.heute || teile.morgen || teile.woche;
  return {
    'teile': [
      for (final k in uebersichtReihenfolge(reihenfolge.join(',')))
        if (inhalt[k] != null)
          {
            'titel': uebersichtTeilNamen[k],
            'zeilen': inhalt[k],
            if (uebersichtTagesTeile.contains(k)) 'tag': k,
          },
    ],
    'schnell': teile.schnell,
    'wocheAb': ab,
    if (brauchtTage && tage.isNotEmpty)
      'tage': {
        for (final iso in tagListe) iso: {'zeilen': tage[iso], 'kurz': wochenZeile(iso, tage[iso]!)},
      },
  };
}
