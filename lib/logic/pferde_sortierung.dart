/// Reihenfolge der Pferdeliste (Reiten → Pferde, ab 2.41).
///
/// Favoriten stehen immer oben, darunter gilt die gewählte Sortierung; innerhalb
/// der Favoriten gilt dieselbe Sortierung. Ehemalige Pferde werden mitsortiert,
/// nicht ans Ende gestellt. Die laufende Nummer ist die Stelle in der fertigen
/// Liste und wird bei jedem Anzeigen neu vergeben, also nicht gespeichert.
library;

enum PferdeSortierung {
  name('name', 'Name A–Z'),
  ersterRittAlt('erster-alt', 'Erster Ritt, älteste zuerst'),
  ersterRittNeu('erster-neu', 'Erster Ritt, neueste zuerst'),
  zuletzt('zuletzt', 'Zuletzt geritten'),
  anzahl('anzahl', 'Anzahl Ritte');

  const PferdeSortierung(this.key, this.label);
  final String key;
  final String label;

  static PferdeSortierung vonKey(String? key) =>
      values.where((s) => s.key == key).firstOrNull ?? PferdeSortierung.name;
}

/// Einstellungsschlüssel für die gemerkte Sortierung.
const pferdeSortierungKey = 'pferde.sortierung';

/// Kennzahlen der Ritte eines Pferdes (aus den erfassten Reiteinheiten).
class RittInfo {
  const RittInfo({this.erster, this.letzter, this.anzahl = 0});
  final String? erster; // JJJJ-MM-TT
  final String? letzter; // JJJJ-MM-TT
  final int anzahl;
}

/// Datum des ersten Reitens: das frühere von „Erstmals geritten“ im Steckbrief
/// und dem ältesten erfassten Ritt. So zählt auch ein Pferd, dessen frühe Ritte
/// nicht erfasst sind, und eines, bei dem das Feld leer blieb.
String? ersterRitt(String? since, RittInfo? info) {
  final s = (since ?? '').trim().isEmpty ? null : since!.trim();
  final r = info?.erster;
  if (s == null) return r;
  if (r == null) return s;
  return s.compareTo(r) <= 0 ? s : r;
}

/// Sortiert [pferde]. [name], [since] und [favorit] lesen die Felder eines Eintrags,
/// [info] liefert die Ritt-Kennzahlen je Kennung [id]. Fehlt ein Datum, steht das Pferd
/// in seiner Gruppe hinten; bei Gleichstand entscheidet der Name.
List<T> sortierePferde<T>(
  Iterable<T> pferde, {
  required PferdeSortierung nach,
  required String Function(T) id,
  required String Function(T) name,
  required String? Function(T) since,
  required bool Function(T) favorit,
  required Map<String, RittInfo> info,
}) {
  int nachName(T a, T b) {
    final c = name(a).toLowerCase().compareTo(name(b).toLowerCase());
    return c != 0 ? c : id(a).compareTo(id(b));
  }

  // Leere Werte immer nach hinten, sonst auf- oder absteigend.
  int datum(String? x, String? y, {required bool absteigend}) {
    if (x == null && y == null) return 0;
    if (x == null) return 1;
    if (y == null) return -1;
    return absteigend ? y.compareTo(x) : x.compareTo(y);
  }

  int vergleiche(T a, T b) {
    final fa = favorit(a), fb = favorit(b);
    if (fa != fb) return fa ? -1 : 1;
    final ia = info[id(a)], ib = info[id(b)];
    final c = switch (nach) {
      PferdeSortierung.name => 0,
      PferdeSortierung.ersterRittAlt =>
        datum(ersterRitt(since(a), ia), ersterRitt(since(b), ib), absteigend: false),
      PferdeSortierung.ersterRittNeu =>
        datum(ersterRitt(since(a), ia), ersterRitt(since(b), ib), absteigend: true),
      PferdeSortierung.zuletzt => datum(ia?.letzter, ib?.letzter, absteigend: true),
      PferdeSortierung.anzahl => (ib?.anzahl ?? 0).compareTo(ia?.anzahl ?? 0),
    };
    return c != 0 ? c : nachName(a, b);
  }

  return pferde.toList()..sort(vergleiche);
}
