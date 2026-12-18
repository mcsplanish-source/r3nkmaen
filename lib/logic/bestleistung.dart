import '../data/db.dart';
import 'dates.dart';
import 'leistung.dart' show bestzeitStrecken;
import 'sport.dart' show durText, paceText;

/// Persönliche Bestleistungen im Sport (ab 2.57): Laufen je Strecke und als Rekorde, Kraft je Übung,
/// anderer Sport je Sportart. Reine Rechnung ohne Oberfläche, damit sie sich mit Beispielen prüfen lässt.
///
/// Es zählen nur erledigte, nicht gelöschte Einheiten. Bei Gleichstand gilt der frühere Tag
/// (wer eine Leistung zuerst geschafft hat, hält den Rekord).

/// Ein Wert einer Rangliste mit Datum und Verweis auf den Eintrag.
class RekordWert {
  const RekordWert({required this.zahl, required this.wert, required this.datum, this.detail, this.table, this.rowId, this.quelle});

  /// Vergleichszahl (Sekunden, Kilometer, Kilogramm …).
  final double zahl;

  /// Fertiger Anzeigetext, z. B. „0:47:12“ oder „82,5 kg“.
  final String wert;

  /// Tag (JJJJ-MM-TT), an dem die Leistung erreicht wurde.
  final String datum;

  /// Zusatz, z. B. „10,2 km in 0:48:10, anteilig gerechnet“.
  final String? detail;

  /// Tabelle und Zeile des Eintrags (zum Öffnen); null, wenn es keinen einzelnen Eintrag gibt.
  final String? table, rowId;

  /// „Wettkampf“ / „Training“ bei von Hand eingetragenen Bestzeiten, sonst null.
  final String? quelle;
}

/// Eine Bestleistung mit bis zu drei Plätzen (bester zuerst).
class Rekord {
  const Rekord({required this.bereich, required this.gruppe, required this.titel, required this.plaetze});

  /// 'laufen', 'kraft' oder 'anderer'.
  final String bereich;

  /// Überschrift der Gruppe: „Strecken“, „Rekorde“, Name der Übung oder Sportart.
  final String gruppe;

  /// z. B. „10 km“, „Schwerstes Gewicht“.
  final String titel;
  final List<RekordWert> plaetze;
  RekordWert get beste => plaetze.first;

  /// Eindeutige Kennung (Bereich, Gruppe, Titel), um Stände zu vergleichen.
  String get kennung => '$bereich|${gruppe.toLowerCase()}|$titel';
}

/// Alle Bestleistungen, nach Bereichen.
class Bestleistungen {
  Bestleistungen(this.laufStrecken, this.laufRekorde, this.kraft, this.anderer);

  /// Bestzeiten je Strecke (nur Strecken mit Wert).
  final List<Rekord> laufStrecken;

  /// Längster Lauf, längste Dauer, schnellstes Tempo, meiste Kilometer je Woche/Monat/Jahr.
  final List<Rekord> laufRekorde;

  /// Übung → Rekorde (Übungen alphabetisch).
  final Map<String, List<Rekord>> kraft;

  /// Sportart → Rekorde (alphabetisch).
  final Map<String, List<Rekord>> anderer;

  List<Rekord> get alle => [...laufStrecken, ...laufRekorde, for (final l in kraft.values) ...l, for (final l in anderer.values) ...l];
  bool get leer => alle.isEmpty;
}

/// Strecken der Sammlung: Name → Meter. Ein Lauf zählt ab der Streckenlänge bis 3 % darüber,
/// die Zeit wird anteilig auf die Strecke gerechnet (wie die Trainings-Bestzeit in Leistungen).
const rekordStrecken = <String, double>{
  '3 km': 3000,
  '5 km': 5000,
  '10 km': 10000,
  '15 km': 15000,
  'Halbmarathon': 21097.5,
  'Marathon': 42195,
};

/// Eingetragene Bestzeiten (Leistungen) gehören zu diesen Strecken der Sammlung.
const _metrikZuStrecke = <String, String>{
  'bestzeit_5': '5 km',
  'bestzeit_10': '10 km',
  'bestzeit_21': 'Halbmarathon',
  'bestzeit_42': 'Marathon',
};

/// Mindestlänge eines Laufs für „schnellstes Tempo“ (kurze Läufe verfälschen den Rekord).
const tempoAbKm = 3.0;

String _zahl(double v, [int d = 1]) {
  final t = v.toStringAsFixed(d);
  final s = d > 0 && t.endsWith('0' * d) ? v.toStringAsFixed(0) : t;
  return s.replaceAll('.', ',');
}

String _km(double km) {
  var t = km.toStringAsFixed(km >= 100 ? 0 : 2);
  if (t.contains('.')) t = t.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  return '${t.replaceAll('.', ',')} km';
}
String _kg(double kg) => '${_zahl(kg, 1)} kg';

String _iso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

const _monate = ['Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember'];

/// Bis zu drei beste Werte: [hoeherBesser] bestimmt die Richtung, bei Gleichstand der frühere Tag.
List<RekordWert> _rang(List<RekordWert> l, {required bool hoeherBesser}) {
  l.sort((a, b) {
    final c = hoeherBesser ? b.zahl.compareTo(a.zahl) : a.zahl.compareTo(b.zahl);
    return c != 0 ? c : a.datum.compareTo(b.datum);
  });
  return l.take(3).toList();
}

/// Rechnet alle Bestleistungen aus. Gezählt werden Einheiten von [von] bis [bis] (je einschließlich,
/// JJJJ-MM-TT; null = ohne Grenze). [metriken]: von Hand eingetragene Bestzeiten aus Leistungen.
Bestleistungen bestleistungen({
  required Iterable<SportRun> runs,
  required Iterable<SportSet> sets,
  required Iterable<SportOtherData> others,
  Iterable<SportMetric> metriken = const [],
  String? von,
  String? bis,
}) {
  bool drin(String d) => (von == null || d.compareTo(von) >= 0) && (bis == null || d.compareTo(bis) <= 0);
  final laeufe = [for (final r in runs) if (!r.deleted && r.state == 'erledigt' && drin(r.date)) r];

  // ---------------------------------------------------------------- Laufen je Strecke
  final strecken = <Rekord>[];
  for (final e in rekordStrecken.entries) {
    final km = e.value / 1000;
    final l = <RekordWert>[];
    for (final r in laeufe) {
      final k = r.km, s = r.seconds;
      if (k == null || s == null || s <= 0 || k < km || k > km * 1.03) continue;
      final t = s * km / k;
      l.add(RekordWert(
        zahl: t,
        wert: durText(t.round()),
        datum: r.date,
        detail: k == km ? paceText(t / km) : '${_km(k)} in ${durText(s)}, anteilig · ${paceText(t / km)}',
        table: 'sport_runs',
        rowId: r.id,
      ));
    }
    for (final m in metriken) {
      if (m.deleted || _metrikZuStrecke[m.kind] != e.key || m.value == null || m.value! <= 0 || !drin(m.date)) continue;
      l.add(RekordWert(
        zahl: m.value!,
        wert: durText(m.value!.round()),
        datum: m.date,
        detail: '${m.source}, eingetragen · ${paceText(m.value! / (bestzeitStrecken[m.kind]! / 1000))}',
        quelle: m.source,
      ));
    }
    if (l.isNotEmpty) strecken.add(Rekord(bereich: 'laufen', gruppe: 'Strecken', titel: e.key, plaetze: _rang(l, hoeherBesser: false)));
  }

  // ---------------------------------------------------------------- Laufen: Rekorde
  final rekorde = <Rekord>[];
  void lauf(String titel, List<RekordWert> l, {bool hoeherBesser = true}) {
    if (l.isNotEmpty) rekorde.add(Rekord(bereich: 'laufen', gruppe: 'Rekorde', titel: titel, plaetze: _rang(l, hoeherBesser: hoeherBesser)));
  }

  RekordWert laufWert(SportRun r, double zahl, String wert, String? detail) =>
      RekordWert(zahl: zahl, wert: wert, datum: r.date, detail: detail, table: 'sport_runs', rowId: r.id);
  lauf('Längster Lauf', [
    for (final r in laeufe)
      if ((r.km ?? 0) > 0) laufWert(r, r.km!, _km(r.km!), r.seconds == null || r.seconds! <= 0 ? null : 'in ${durText(r.seconds!)}')
  ]);
  lauf('Längste Laufzeit', [
    for (final r in laeufe)
      if ((r.seconds ?? 0) > 0) laufWert(r, r.seconds!.toDouble(), durText(r.seconds!), (r.km ?? 0) > 0 ? _km(r.km!) : null)
  ]);
  lauf(
      'Schnellstes Tempo (ab ${_zahl(tempoAbKm, 0)} km)',
      [
        for (final r in laeufe)
          if ((r.km ?? 0) >= tempoAbKm && (r.seconds ?? 0) > 0) laufWert(r, r.seconds! / r.km!, paceText(r.seconds! / r.km!), '${_km(r.km!)} in ${durText(r.seconds!)}')
      ],
      hoeherBesser: false);

  // Summen je Woche, Monat, Jahr; Datum ist der letzte Lauf des Zeitraums (da war die Summe erreicht).
  void summe(String titel, String Function(DateTime) schluessel, String Function(DateTime) name) {
    final km = <String, double>{}, n = <String, int>{}, letzter = <String, String>{}, namen = <String, String>{};
    for (final r in laeufe) {
      final d = DateTime.tryParse(r.date);
      if (d == null || (r.km ?? 0) <= 0) continue;
      final k = schluessel(d);
      km[k] = (km[k] ?? 0) + r.km!;
      n[k] = (n[k] ?? 0) + 1;
      if ((letzter[k] ?? '').compareTo(r.date) < 0) letzter[k] = r.date;
      namen[k] = name(d);
    }
    lauf(titel, [
      for (final k in km.keys)
        RekordWert(zahl: km[k]!, wert: _km(km[k]!), datum: letzter[k]!, detail: '${namen[k]} · ${n[k]} ${n[k] == 1 ? 'Lauf' : 'Läufe'}')
    ]);
  }

  summe('Meiste Kilometer in einer Woche', (d) {
    final mo = addDays(d, 1 - d.weekday);
    return _iso(mo);
  }, (d) {
    final mo = addDays(d, 1 - d.weekday);
    return 'KW ${isoWeekOf(mo)}/${addDays(mo, 3).year}';
  });
  summe('Meiste Kilometer in einem Monat', (d) => '${d.year}-${d.month}', (d) => '${_monate[d.month - 1]} ${d.year}');
  summe('Meiste Kilometer in einem Jahr', (d) => '${d.year}', (d) => '${d.year}');

  // ---------------------------------------------------------------- Kraft je Übung
  final kraft = <String, List<Rekord>>{};
  final proUebung = <String, List<SportSet>>{};
  final namen = <String, String>{};
  for (final s in sets) {
    if (s.deleted || s.state != 'erledigt' || !drin(s.date)) continue;
    final n = s.exercise.trim();
    if (n.isEmpty) continue;
    final k = n.toLowerCase();
    namen.putIfAbsent(k, () => n);
    (proUebung[k] ??= []).add(s);
  }
  for (final k in proUebung.keys) {
    final l = proUebung[k]!;
    final out = <Rekord>[];
    void add(String titel, List<RekordWert> w) {
      if (w.isNotEmpty) out.add(Rekord(bereich: 'kraft', gruppe: namen[k]!, titel: titel, plaetze: _rang(w, hoeherBesser: true)));
    }

    String? zusatz(SportSet s) {
      final t = [s.variant, s.device, s.side].where((x) => x != null && x.trim().isNotEmpty).join(', ');
      return t.isEmpty ? null : t;
    }

    RekordWert satz(SportSet s, double zahl, String wert, String detail) {
      final z = zusatz(s);
      return RekordWert(zahl: zahl, wert: wert, datum: s.date, detail: z == null ? detail : '$detail · $z', table: 'sport_sets', rowId: s.id);
    }

    // Schwerstes Gewicht; bei gleichem Gewicht zählt der Satz mit mehr Wiederholungen.
    add('Schwerstes Gewicht', [
      for (final s in l)
        if ((s.kg ?? 0) > 0) satz(s, s.kg! + (s.reps ?? 0) / 10000, _kg(s.kg!), s.reps == null ? 'ohne Wdh.-Angabe' : '× ${s.reps} Wdh.')
    ]);
    add('Meiste Wiederholungen in einem Satz', [
      for (final s in l)
        if ((s.reps ?? 0) > 0) satz(s, s.reps! + (s.kg ?? 0) / 10000, '${s.reps} Wdh.', (s.kg ?? 0) > 0 ? 'mit ${_kg(s.kg!)}' : 'ohne Gewicht')
    ]);
    // Geschätztes Maximum für eine Wiederholung nach Epley, nur aus Sätzen mit 1 bis 12 Wiederholungen.
    add('Geschätztes Maximum (1 Wdh.)', [
      for (final s in l)
        if ((s.kg ?? 0) > 0 && (s.reps ?? 0) >= 1 && s.reps! <= 12)
          satz(s, epley(s.kg!, s.reps!), _kg(epley(s.kg!, s.reps!)), 'aus ${_kg(s.kg!)} × ${s.reps}')
    ]);
    // Größte bewegte Last an einem Tag (Gewicht × Wiederholungen über alle Sätze der Übung).
    final tag = <String, double>{}, saetze = <String, int>{}, ersterSatz = <String, String>{};
    for (final s in l) {
      if ((s.kg ?? 0) <= 0 || (s.reps ?? 0) <= 0) continue;
      tag[s.date] = (tag[s.date] ?? 0) + s.kg! * s.reps!;
      saetze[s.date] = (saetze[s.date] ?? 0) + 1;
      ersterSatz.putIfAbsent(s.date, () => s.id);
    }
    add('Größte Last an einem Tag', [
      for (final d in tag.keys)
        RekordWert(
            zahl: tag[d]!,
            wert: _kg(tag[d]!),
            datum: d,
            detail: '${saetze[d]} ${saetze[d] == 1 ? 'Satz' : 'Sätze'}, Gewicht × Wdh.',
            table: 'sport_sets',
            rowId: ersterSatz[d]),
    ]);
    if (out.isNotEmpty) kraft[namen[k]!] = out;
  }

  // ---------------------------------------------------------------- Anderer Sport je Sportart
  final anderer = <String, List<Rekord>>{};
  final proSport = <String, List<SportOtherData>>{};
  final sportNamen = <String, String>{};
  for (final o in others) {
    if (o.deleted || o.state != 'erledigt' || !drin(o.date)) continue;
    final n = o.sport.trim();
    if (n.isEmpty) continue;
    final k = n.toLowerCase();
    sportNamen.putIfAbsent(k, () => n);
    (proSport[k] ??= []).add(o);
  }
  for (final k in proSport.keys) {
    final l = proSport[k]!;
    final out = <Rekord>[];
    void add(String titel, List<RekordWert> w, {bool hoeherBesser = true}) {
      if (w.isNotEmpty) out.add(Rekord(bereich: 'anderer', gruppe: sportNamen[k]!, titel: titel, plaetze: _rang(w, hoeherBesser: hoeherBesser)));
    }

    RekordWert einheit(SportOtherData o, double zahl, String wert, String? detail) =>
        RekordWert(zahl: zahl, wert: wert, datum: o.date, detail: detail, table: 'sport_other', rowId: o.id);
    add('Längste Strecke', [
      for (final o in l)
        if ((o.km ?? 0) > 0) einheit(o, o.km!, _km(o.km!), (o.seconds ?? 0) > 0 ? 'in ${durText(o.seconds!)}' : null)
    ]);
    add('Längste Dauer', [
      for (final o in l)
        if ((o.seconds ?? 0) > 0) einheit(o, o.seconds!.toDouble(), durText(o.seconds!), (o.km ?? 0) > 0 ? _km(o.km!) : null)
    ]);
    add('Schnellster Schnitt', [
      for (final o in l)
        if ((o.km ?? 0) > 0 && (o.seconds ?? 0) > 0)
          einheit(o, o.km! * 3600 / o.seconds!, '${_zahl(o.km! * 3600 / o.seconds!, 1)} km/h', '${_km(o.km!)} in ${durText(o.seconds!)}')
    ]);
    if (out.isNotEmpty) anderer[sportNamen[k]!] = out;
  }

  int abc(String a, String b) => a.toLowerCase().compareTo(b.toLowerCase());
  return Bestleistungen(
    strecken,
    rekorde,
    {for (final k in (kraft.keys.toList()..sort(abc))) k: kraft[k]!},
    {for (final k in (anderer.keys.toList()..sort(abc))) k: anderer[k]!},
  );
}

/// Geschätztes Maximum für eine Wiederholung nach Epley: kg × (1 + Wdh. ÷ 30); bei 1 Wdh. das Gewicht selbst.
double epley(double kg, int reps) => reps <= 1 ? kg : kg * (1 + reps / 30);

/// Eine im Zeitraum neu aufgestellte Bestleistung und der Bestwert davor.
class NeueBestleistung {
  const NeueBestleistung(this.rekord, this.vorher);
  final Rekord rekord;
  final RekordWert vorher;
}

/// Bestleistungen, die im Zeitraum [von]–[bis] neu aufgestellt wurden: Rekorde, deren bester Wert in
/// diesem Zeitraum liegt und die einen schon vorher bestehenden Wert verbessern (erstmalige Werte zählen nicht).
List<NeueBestleistung> neueBestleistungen({
  required Iterable<SportRun> runs,
  required Iterable<SportSet> sets,
  required Iterable<SportOtherData> others,
  Iterable<SportMetric> metriken = const [],
  required String von,
  required String bis,
}) {
  final tagDavor = _iso(addDays(DateTime.parse(von), -1));
  final vorher = {
    for (final r in bestleistungen(runs: runs, sets: sets, others: others, metriken: metriken, bis: tagDavor).alle) r.kennung: r
  };
  final jetzt = bestleistungen(runs: runs, sets: sets, others: others, metriken: metriken, bis: bis).alle;
  return [
    for (final r in jetzt)
      if (r.beste.datum.compareTo(von) >= 0 && r.beste.datum.compareTo(bis) <= 0 && vorher.containsKey(r.kennung))
        NeueBestleistung(r, vorher[r.kennung]!.beste)
  ];
}

/// Datum als „3.5.2026“.
String rekordDatum(String iso) {
  final d = DateTime.tryParse(iso);
  return d == null ? iso : '${d.day}.${d.month}.${d.year}';
}

/// „Laufen“, „Kraft: Bankdrücken“ oder die Sportart.
String rekordBereich(Rekord b) => switch (b.bereich) { 'laufen' => 'Laufen', 'kraft' => 'Kraft: ${b.gruppe}', _ => b.gruppe };
