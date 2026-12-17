import 'dart:convert';

import '../data/repo.dart';
import 'erinnerung.dart';
import 'phone_sync.dart';

/// Erinnerungen am PC: Es gibt keine Hintergrunddienste, deshalb meldet sich die App,
/// solange sie läuft. Wurde sie zwischendurch geschlossen, holt sie Erinnerungen der letzten
/// [nachholen] Stunden beim Start nach. Alles bleibt in der verschlüsselten Datenbank.
class PcErinnerung {
  PcErinnerung(this.sync);
  final PhoneSync sync;
  Repo get repo => sync.repo;

  static const nachholen = Duration(hours: 12);
  static const schlummerZeit = Duration(minutes: 10);
  static const _behalten = Duration(days: 3);

  final _verschoben = <String, (DateTime, Erinnerung)>{};

  static String kennung(Erinnerung e) => '${e.key}@${e.at.millisecondsSinceEpoch}';

  Map<String, int> _gezeigt(String? json) {
    if (json == null || json.isEmpty) return {};
    try {
      final m = jsonDecode(json) as Map<String, dynamic>;
      return {for (final e in m.entries) e.key: (e.value as num).toInt()};
    } catch (_) {
      return {};
    }
  }

  /// Merkt den Zeitpunkt des Einschaltens, damit nur Neues gemeldet wird und nichts von früher.
  Future<void> eingeschaltet({DateTime? now}) =>
      repo.setLocalValue(kErinnerungAb, '${(now ?? DateTime.now()).millisecondsSinceEpoch}');

  /// Die jetzt fälligen Erinnerungen; sie gelten damit als gezeigt. Leer, wenn Erinnerungen aus sind.
  Future<List<Erinnerung>> faellig({DateTime? now}) async {
    final t = now ?? DateTime.now();
    final ab = DateTime.fromMillisecondsSinceEpoch(int.tryParse(await repo.localValue(kErinnerungAb) ?? '') ?? 0);
    var seit = t.subtract(nachholen);
    if (ab.isAfter(seit)) seit = ab;
    final plan = await sync.plane(now: t, seit: seit);
    if (plan == null) return [];
    final gezeigt = _gezeigt(await repo.localValue(kErinnerungGezeigt));
    final out = <Erinnerung>[
      for (final e in plan)
        if (!e.at.isAfter(t) && !gezeigt.containsKey(kennung(e))) e,
    ];
    final nochmal = [
      for (final k in _verschoben.keys.toList())
        if (!_verschoben[k]!.$1.isAfter(t)) k,
    ];
    for (final k in nochmal) {
      out.add(_verschoben.remove(k)!.$2);
    }
    if (out.isEmpty) return out;
    for (final e in out) {
      gezeigt[kennung(e)] = e.at.millisecondsSinceEpoch;
    }
    final grenze = t.subtract(_behalten).millisecondsSinceEpoch;
    gezeigt.removeWhere((_, v) => v < grenze);
    await repo.setLocalValue(kErinnerungGezeigt, jsonEncode(gezeigt));
    out.sort((a, b) => a.at.compareTo(b.at));
    return out;
  }

  /// „In 10 Minuten erneut“ bzw. „In 1 Stunde erneut“ ([dauer]).
  void schlummern(List<Erinnerung> l, {DateTime? now, Duration dauer = schlummerZeit}) {
    final wann = (now ?? DateTime.now()).add(dauer);
    for (final e in l) {
      _verschoben[kennung(e)] = (wann, e);
    }
  }
}
