import 'dart:convert';

import '../features/arbeit/work_scope.dart';
import 'work.dart';

/// Art des Eintrags in der Tabelle „Einträge“ (nicht Teil der Arbeits-Einstellungen).
const urlaubsplanType = 'urlaubplan';

const planGeplant = 'geplant';
const planGenommen = 'genommen';

/// Ein benannter Urlaubsplan: Zeitraum, Art und die Tage, die er eingetragen hat.
class UrlaubsPlan {
  const UrlaubsPlan({
    required this.id,
    required this.name,
    required this.from,
    required this.to,
    required this.art,
    required this.days,
    this.status = planGeplant,
  });

  final String id;
  final String name;
  final String from, to; // JJJJ-MM-TT
  final String art; // Dienstart des Urlaubs, z. B. „Urlaub“
  final List<String> days;
  final String status;

  bool get genommen => status == planGenommen;

  UrlaubsPlan copyWith({String? status}) =>
      UrlaubsPlan(id: id, name: name, from: from, to: to, art: art, days: days, status: status ?? this.status);

  String toJson() => jsonEncode({'from': from, 'to': to, 'art': art, 'days': days, 'status': status});

  static UrlaubsPlan? parse(String id, String name, String json) {
    try {
      final m = jsonDecode(json) as Map;
      return UrlaubsPlan(
        id: id,
        name: name,
        from: '${m['from']}',
        to: '${m['to']}',
        art: '${m['art']}',
        days: [for (final d in (m['days'] as List)) '$d'],
        status: m['status'] == planGenommen ? planGenommen : planGeplant,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Wirkung auf ein Jahr: Stand PLAN des Kontos und Verfall, vorher und nachher.
class PlanJahr {
  const PlanJahr(this.year, this.kontoName, this.standVorher, this.standNachher, this.verfallVorher, this.verfallNachher, this.minuten, this.ueberzogenMonat);
  final int year;
  final String kontoName;
  final int standVorher, standNachher, verfallVorher, verfallNachher;

  /// Stunden (Minuten) nach Dienstplan, die der Plan in diesem Jahr bucht.
  final int minuten;

  /// Erster Monat (1–12), in dem der Urlaub überzogen wäre, sonst null.
  final int? ueberzogenMonat;
}

class PlanVorschau {
  const PlanVorschau(this.tage, this.belegt, this.jahre);

  /// Tage, die der Plan eintragen würde.
  final List<String> tage;

  /// Tage, die schon geplant oder anders belegt sind („keine Doppelplanung“).
  final List<String> belegt;
  final List<PlanJahr> jahre;

  int get minuten => jahre.fold(0, (a, j) => a + j.minuten);
  bool get ueberzogen => jahre.any((j) => j.ueberzogenMonat != null);
}

/// Arbeitstage des Zeitraums: nur gewählte Wochentage, auf Wunsch ohne freie Tage (Soll 0).
List<String> planTage(WorkData data, DateTime from, DateTime to, Set<int> weekdays, bool skipFree) => [
      for (var d = from; !d.isAfter(to); d = DateTime(d.year, d.month, d.day + 1))
        if (weekdays.contains(d.weekday) && !(skipFree && data.day(d).soll == 0)) isoOfDay(d)
    ];

/// Was wäre, wenn: rechnet das Konto mit und ohne den Plan und meldet Stunden, Stand PLAN und Verfall.
/// Tage, an denen schon etwas geplant ist (auch von einem anderen Plan), landen in [PlanVorschau.belegt].
PlanVorschau planVorschau(WorkData data, List<String> tage, String art, {Set<String> eigene = const {}}) {
  final belegt = [
    for (final d in tage)
      if (!eigene.contains(d) && (data.entries[d]?.planned != null)) d
  ];
  final entries = {...data.entries};
  for (final d in tage) {
    final e = entries[d];
    entries[d] = DayEntry(d, change: e?.change, planned: art, hours: e?.hours, night: e?.night, note: e?.note);
  }
  final after = WorkData(data.config, entries, data.today, data.raw);
  final konto = data.config.dienst(art)?.account ?? 'Urlaub';
  final years = {for (final d in tage) int.parse(d.substring(0, 4))}.toList()..sort();
  final jahre = <PlanJahr>[];
  for (final y in years) {
    final b = data.year(y), a = after.year(y);
    int stand(YearResult r) => konto == 'Urlaub' ? r.urlaubPlan.last.total : (r.accounts[konto]?.standPlan ?? 0);
    int verfall(YearResult r) => konto == 'Urlaub' ? r.urlaubPlan.fold(0, (s, m) => s + m.verfall) : 0;
    final over = konto == 'Urlaub' ? a.urlaubPlan.indexWhere((u) => u.over > 0) : -1;
    final minuten = [for (final d in tage) if (d.startsWith('$y')) after.day(DateTime.parse(d)).plannedMin].fold(0, (s, m) => s + m);
    jahre.add(PlanJahr(y, konto, stand(b), stand(a), verfall(b), verfall(a), minuten, over >= 0 ? over + 1 : null));
  }
  return PlanVorschau(tage, belegt, jahre);
}
