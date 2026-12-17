import 'package:flutter/foundation.dart';

/// Die Karten der Startseite in Standardreihenfolge.
enum HomeCard {
  heute('Heute'),
  woche('Die nächsten 7 Tage'),
  hinweise('Hinweise'),
  zuletzt('Zuletzt'),
  schnell('Schnell'),
  finanzen('Finanzen'),
  rueckblick('Rückblick');

  const HomeCard(this.label);
  final String label;
}

/// Reihenfolge und Sichtbarkeit der Startkarten. Gilt nur für dieses Gerät.
class HomeLayout {
  const HomeLayout(this.order, this.hidden);
  final List<HomeCard> order;
  final Set<HomeCard> hidden;

  static const key = 'startseite';
  static final standard = HomeLayout(HomeCard.values, const {});
  static final ValueNotifier<HomeLayout> current = ValueNotifier(standard);

  List<HomeCard> get visible => [for (final c in order) if (!hidden.contains(c)) c];

  /// Gespeichert als „heute,woche,-hinweise,…“, ein „-“ davor heißt ausgeblendet.
  String encode() => order.map((c) => '${hidden.contains(c) ? '-' : ''}${c.name}').join(',');

  static HomeLayout parse(String? s) {
    if (s == null || s.isEmpty) return standard;
    final order = <HomeCard>[];
    final hidden = <HomeCard>{};
    for (final part in s.split(',')) {
      final off = part.startsWith('-');
      final name = off ? part.substring(1) : part;
      final c = HomeCard.values.where((e) => e.name == name).firstOrNull;
      if (c == null || order.contains(c)) continue;
      order.add(c);
      if (off) hidden.add(c);
    }
    for (final c in HomeCard.values) {
      if (!order.contains(c)) order.add(c);
    }
    return HomeLayout(order, hidden);
  }

  HomeLayout toggled(HomeCard c) =>
      HomeLayout(order, hidden.contains(c) ? ({...hidden}..remove(c)) : {...hidden, c});

  HomeLayout moved(HomeCard c, int delta) {
    final i = order.indexOf(c), j = i + delta;
    if (i < 0 || j < 0 || j >= order.length) return this;
    final o = [...order];
    o.removeAt(i);
    o.insert(j, c);
    return HomeLayout(o, hidden);
  }
}
