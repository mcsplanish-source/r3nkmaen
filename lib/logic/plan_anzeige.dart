import 'package:flutter/foundation.dart';

/// Wo geplante Sporteinheiten außerhalb des Sports erscheinen. Gilt nur für dieses Gerät, Standard: überall aus.
/// Der Kalender hat seinen eigenen Schalter unter „Ebenen“.
class PlanAnzeige {
  const PlanAnzeige({this.start = false, this.hinweise = false});
  final bool start;
  final bool hinweise;

  static const keyStart = 'sportplan_start';
  static const keyHinweise = 'sportplan_hinweise';
  static final ValueNotifier<PlanAnzeige> current = ValueNotifier(const PlanAnzeige());

  static PlanAnzeige parse(String? start, String? hinweise) => PlanAnzeige(start: start == '1', hinweise: hinweise == '1');

  PlanAnzeige copyWith({bool? start, bool? hinweise}) => PlanAnzeige(start: start ?? this.start, hinweise: hinweise ?? this.hinweise);
}

/// Hinweis für geplante Einheiten, die schon vorbei sind und nicht nachgetragen wurden; `null`, wenn keine.
/// Bewusst nur eine Zeile, damit die Hinweise nicht überladen werden.
({int anzahl, String aeltester})? planOffenHinweis(Iterable<String> daten, String heuteIso) {
  final alt = [for (final d in daten) if (d.compareTo(heuteIso) < 0) d]..sort();
  if (alt.isEmpty) return null;
  return (anzahl: alt.length, aeltester: alt.first);
}
