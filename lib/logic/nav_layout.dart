import 'package:flutter/foundation.dart';

/// Reihenfolge der Rubriken in der Navigation. Die ersten [slots] stehen am Handy in der unteren Leiste,
/// der Rest im Menü „Mehr“; am PC gilt dieselbe Reihenfolge im Seitenmenü. Gilt nur für dieses Gerät.
class NavLayout {
  const NavLayout(this.order);
  final List<int> order;

  static const key = 'navordnung';

  /// Plätze in der unteren Leiste am Handy (der fünfte ist „Mehr“).
  static const slots = 4;

  /// Zahl der Rubriken (siehe Shell).
  static const count = 12;

  /// Standard: Start, Finanzen, Arbeit, Sport unten; Einstellungen und Hilfe am Ende.
  static const standardOrder = [0, 6, 7, 5, 1, 2, 3, 11, 8, 9, 4, 10];

  static const standard = NavLayout(standardOrder);
  static final ValueNotifier<NavLayout> current = ValueNotifier(standard);

  List<int> get unten => order.take(slots).toList();
  List<int> get mehr => order.skip(slots).toList();

  String encode() => order.join(',');

  /// Liest „0,6,7,5,…“. Doppelte und ungültige Einträge entfallen, fehlende kommen in Standardreihenfolge hinten dran.
  static NavLayout parse(String? s) {
    if (s == null || s.isEmpty) return standard;
    final order = <int>[];
    for (final p in s.split(',')) {
      final i = int.tryParse(p.trim());
      if (i != null && i >= 0 && i < count && !order.contains(i)) order.add(i);
    }
    for (final i in standardOrder) {
      if (!order.contains(i)) order.add(i);
    }
    return NavLayout(order);
  }

  NavLayout moved(int dest, int delta) {
    final i = order.indexOf(dest), j = i + delta;
    if (i < 0 || j < 0 || j >= order.length) return this;
    final o = [...order];
    o.removeAt(i);
    o.insert(j, dest);
    return NavLayout(o);
  }
}
