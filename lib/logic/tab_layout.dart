/// Reihenfolge und Sichtbarkeit der Reiter einer Rubrik (Finanzen, Arbeit, Sport, Haushalt, Reiten).
/// Gilt nur für dieses Gerät; ohne gespeicherte Einstellung bleibt die Standardreihenfolge.
class TabLayout {
  const TabLayout(this.order, this.hidden);

  /// Alle Reiter-Kennungen in der gewählten Reihenfolge (auch ausgeblendete).
  final List<String> order;
  final Set<String> hidden;

  static String key(String area) => 'reiter:$area';

  static TabLayout standard(List<String> ids) => TabLayout(List.of(ids), const {});

  /// Sichtbare Reiter in der gewählten Reihenfolge.
  List<String> get visible => [for (final i in order) if (!hidden.contains(i)) i];

  /// Format: „a,b,c|c“ (Reihenfolge | ausgeblendet).
  String encode() => '${order.join(',')}|${hidden.join(',')}';

  /// Liest den gespeicherten Text. Unbekannte Kennungen entfallen, neue Reiter kommen hinten dran.
  static TabLayout parse(String? s, List<String> ids) {
    if (s == null || s.isEmpty) return standard(ids);
    final parts = s.split('|');
    final order = <String>[];
    for (final p in parts.first.split(',')) {
      if (ids.contains(p) && !order.contains(p)) order.add(p);
    }
    for (final i in ids) {
      if (!order.contains(i)) order.add(i);
    }
    final hidden = <String>{
      if (parts.length > 1)
        for (final p in parts[1].split(','))
          if (ids.contains(p)) p
    };
    if (hidden.length >= order.length) hidden.clear();
    return TabLayout(order, hidden);
  }

  bool sameAs(List<String> ids) => hidden.isEmpty && order.length == ids.length && [for (var i = 0; i < ids.length; i++) order[i] == ids[i]].every((b) => b);

  TabLayout moved(String id, int delta) {
    final i = order.indexOf(id), j = i + delta;
    if (i < 0 || j < 0 || j >= order.length) return this;
    final o = [...order]
      ..removeAt(i)
      ..insert(j, id);
    return TabLayout(o, hidden);
  }

  /// Blendet einen Reiter ein oder aus; mindestens ein Reiter bleibt sichtbar.
  TabLayout withShown(String id, bool shown) {
    final h = {...hidden};
    if (shown) {
      h.remove(id);
    } else {
      if (visible.length <= 1) return this;
      h.add(id);
    }
    return TabLayout(order, h);
  }
}
