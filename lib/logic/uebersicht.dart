import '../data/db.dart';
import '../features/finanzen/fin_widgets.dart' show fmtEur, monthNames;
import '../features/tasks_page.dart' show taskUrgency;
import '../ui/widgets.dart' show parseIso;
import 'dates.dart';
import 'finance.dart';

/// Schlüssel der Einstellungen für das Übersichts-Widget (gelten nur auf diesem Gerät).
const kUebersicht = 'uebersicht_widget';
const kUebersichtHeute = 'uebersicht_heute';
const kUebersichtFinanzen = 'uebersicht_finanzen';
const kUebersichtHinweise = 'uebersicht_hinweise';
const kUebersichtSchnell = 'uebersicht_schnell';

/// Welche Teile das Übersichts-Widget zeigt.
class UebersichtTeile {
  const UebersichtTeile({this.heute = true, this.finanzen = false, this.hinweise = true, this.schnell = true});
  final bool heute, finanzen, hinweise, schnell;

  /// Ohne gespeicherten Wert gilt die Vorgabe: Finanzen aus, alles andere an.
  static UebersichtTeile aus(String? Function(String key) wert) => UebersichtTeile(
        heute: wert(kUebersichtHeute) != '0',
        finanzen: wert(kUebersichtFinanzen) == '1',
        hinweise: wert(kUebersichtHinweise) != '0',
        schnell: wert(kUebersichtSchnell) != '0',
      );
}

/// Zeilen für „Finanzen“ im Widget: Einnahmen, Ausgaben und Überschuss des laufenden Monats.
List<String> widgetFinanzen(Iterable<Booking> buchungen, DateTime heute) {
  final alle = buchungen.toList();
  if (alle.isEmpty) return const [];
  final s = summarize(alle, FinFilter(year: heute.year, month: heute.month), heute);
  return [
    '${monthNames[heute.month - 1]}: Einnahmen ${fmtEur(s.income)}',
    'Ausgaben ${fmtEur(s.expenses)} · Überschuss ${fmtEur(s.surplus, sign: true)}',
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

/// Was an das Widget geht: je Teil eine Liste Zeilen (nur eingeschaltete Teile) und ob Schnellknöpfe erscheinen.
Map<String, Object?> uebersichtPayload({
  required UebersichtTeile teile,
  required List<String> heute,
  required List<String> finanzen,
  required List<String> hinweise,
}) =>
    {
      'abschnitte': {
        if (teile.heute) 'Heute': heute,
        if (teile.finanzen && finanzen.isNotEmpty) 'Finanzen': finanzen,
        if (teile.hinweise && hinweise.isNotEmpty) 'Hinweise': hinweise,
      },
      'schnell': teile.schnell,
    };
