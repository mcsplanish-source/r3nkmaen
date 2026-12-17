import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/reiten_repo.dart';
import '../../data/sport_repo.dart';
import '../../logic/belastung.dart';
import '../../logic/leistung.dart';
import '../../logic/sport.dart' show durText, paceText, parseDur;
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../reiten/forms.dart';
import 'exercise_page.dart' show LinePainter;
import 'sport_widgets.dart';

String _zahl(num? n, [int d = 0]) =>
    n == null ? '–' : n.toStringAsFixed(d).replaceAll('.', ',');
String _datum(String iso) {
  final d = DateTime.tryParse(iso);
  return d == null ? iso : dateFmt.format(d);
}

/// Reiter „Leistungen“ im Sport: Profil, Gewicht, Pulswerte und -zonen, VO2max, Bestzeiten, Verlauf, Vergleich.
class LeistungenTab extends StatefulWidget {
  const LeistungenTab({super.key});
  @override
  State<LeistungenTab> createState() => _LeistungenTabState();
}

class _LeistungenTabState extends State<LeistungenTab> {
  String vergleichA = isoDate(
    DateTime.now().subtract(const Duration(days: 365)),
  );
  String vergleichB = isoDate(DateTime.now());
  String? verlaufArt;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return StreamBuilder<Map<String, String>>(
      stream: repo.watchSettings(),
      builder: (context, sSnap) => StreamBuilder<List<SportMetric>>(
        stream: repo.watchMetrics(),
        builder: (context, mSnap) => StreamBuilder<List<SportRun>>(
          stream: repo.watchRunsAll(),
          builder: (context, rAllSnap) => StreamBuilder<List<SportOtherData>>(
          stream: repo.watchOtherSportAll(),
          builder: (context, oSnap) => StreamBuilder<List<SportSet>>(
          stream: repo.watchSetsAll(),
          builder: (context, kSnap) {
            final settings = sSnap.data ?? const <String, String>{};
            final werte = mSnap.data ?? const <SportMetric>[];
            final alleLaeufe = rAllSnap.data ?? const <SportRun>[];
            final laeufe = [for (final r in alleLaeufe) if (r.state == 'erledigt') r]; // nur zählende Läufe
            final alleAndere = oSnap.data ?? const <SportOtherData>[];
            final alleSaetze = kSnap.data ?? const <SportSet>[];
            final profil = Profil.fromSettings(settings);
            final wahl = settings[Profil.keyZonenQuelle] ?? 'auto';
            final heute = isoDate(DateTime.now());
            final st = leistungsstand(
              tag: heute,
              profil: profil,
              werte: werte,
              laeufe: laeufe,
              zonenWahl: wahl,
            );
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 40),
                  children: [
                    _profilKarte(context, profil, st),
                    _koerperKarte(context, st, werte, heute),
                    _pulsKarte(context, st, werte, laeufe),
                    _zonenKarte(context, st, wahl, werte),
                    _vo2Karte(context, st, werte),
                    _bestzeitenKarte(context, st, profil),
                    _belastungKarte(context, profil, werte, laeufe, alleLaeufe, alleAndere, alleSaetze, wahl),
                    _verlaufKarte(context, werte),
                    _vergleichKarte(context, profil, werte, laeufe, wahl),
                  ],
                ),
              ),
            );
          },
        ),
        ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------------ Profil

  Widget _profilKarte(BuildContext context, Profil p, Leistungsstand st) {
    return SectionCard(
      title: 'Profil',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _zeile(
            'Alter',
            st.alter == null
                ? 'Geburtsdatum fehlt'
                : '${st.alter} Jahre (geboren ${_datum(p.geburt!)})',
          ),
          _zeile(
            'Körpergröße',
            p.groesse == null ? '–' : '${_zahl(p.groesse)} cm',
          ),
          _zeile(
            'Geschlecht',
            p.geschlecht == 'm'
                ? 'männlich'
                : p.geschlecht == 'w'
                ? 'weiblich'
                : '–',
          ),
          const SizedBox(height: 6),
          Text(
            'Das Alter rechnet sich selbst weiter. Das Geschlecht braucht die Belastungsrechnung (TRIMP) der nächsten Etappe.',
            style: TextStyle(color: AppColors.textDim, fontSize: 12),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _profilBearbeiten(context, p),
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Profil bearbeiten'),
          ),
        ],
      ),
    );
  }

  Future<void> _profilBearbeiten(BuildContext context, Profil p) async {
    final repo = Services.of(context).repo;
    String? geburt = p.geburt;
    String? sex = p.geschlecht;
    final gr = TextEditingController(
      text: p.groesse == null ? '' : _zahl(p.groesse),
    );
    await showForm(
      context,
      'Profil',
      (setS) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DateField(
            label: 'Geburtsdatum',
            firstYear: 1920,
            startDate: DateTime(1985, 1, 1),
            value: geburt,
            onChanged: (d) => setS(() => geburt = d),
          ),
          const SizedBox(height: 10),
          TextBox(gr, 'Körpergröße (cm)', number: true),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('männlich'),
                selected: sex == 'm',
                onSelected: (_) => setS(() => sex = sex == 'm' ? null : 'm'),
              ),
              ChoiceChip(
                label: const Text('weiblich'),
                selected: sex == 'w',
                onSelected: (_) => setS(() => sex = sex == 'w' ? null : 'w'),
              ),
            ],
          ),
        ],
      ),
      save: () async {
        final g = parseNum(gr.text);
        if (gr.text.trim().isNotEmpty && (g == null || g < 100 || g > 250)) {
          return 'Körpergröße bitte in cm, z. B. 180.';
        }
        await repo.setSetting(Profil.keyGeburt, geburt ?? '');
        await repo.setSetting(Profil.keyGeschlecht, sex ?? '');
        await repo.setSetting(Profil.keyGroesse, g == null ? '' : g.toString());
        return null;
      },
    );
    gr.dispose();
  }

  // ------------------------------------------------------------------ Körper

  Widget _koerperKarte(
    BuildContext context,
    Leistungsstand st,
    List<SportMetric> werte,
    String heute,
  ) {
    final verlauf = [
      for (final m in werte)
        if (m.kind == kGewicht && m.value != null) m,
    ]..sort((a, b) => a.date.compareTo(b.date));
    final g = st.gewicht;
    String vorher(int tage) {
      if (g == null) return '–';
      final t = DateTime.now().subtract(Duration(days: tage));
      final alt = gueltig(werte, kGewicht, isoDate(t), neuesteGewinnt: true);
      if (alt == null) return '–';
      final d = g.wert - alt.wert;
      return '${d > 0
          ? '+'
          : d < 0
          ? '−'
          : '±'}${_zahl(d.abs(), 1)} kg';
    }

    final jahr = gueltig(
      werte,
      kGewicht,
      '${DateTime.now().year - 1}-12-31',
      neuesteGewinnt: true,
    );
    return SectionCard(
      title: 'Körper',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _zeile(
            'Gewicht',
            g == null
                ? 'noch nichts eingetragen'
                : '${_zahl(g.wert, 1)} kg (${_datum(g.datum)})',
          ),
          if (g != null)
            _zeile(
              'Änderung',
              'seit 30 Tagen ${vorher(30)} · seit Jahresbeginn ${jahr == null ? '–' : '${g.wert - jahr.wert >= 0 ? '+' : '−'}${_zahl((g.wert - jahr.wert).abs(), 1)} kg'}',
            ),
          if (st.bmiWert != null)
            _zeile(
              'BMI',
              '${_zahl(st.bmiWert, 1)}  (Gewicht ÷ Größe², nur ein grober Richtwert)',
            ),
          if (verlauf.length >= 2)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: SizedBox(
                height: 90,
                child: CustomPaint(
                  size: const Size(double.infinity, 90),
                  painter: LinePainter(
                    [
                      for (final m
                          in verlauf.reversed.take(30).toList().reversed)
                        m.value!,
                    ],
                    AppColors.petrol,
                    AppColors.textDim,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => editMetric(context, kind: kGewicht),
            icon: const Icon(Icons.add),
            label: const Text('Gewicht eintragen'),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ Pulswerte

  Widget _pulsKarte(
    BuildContext context,
    Leistungsstand st,
    List<SportMetric> werte,
    List<SportRun> laeufe,
  ) {
    Widget zeile(String label, Gueltig? g, {String? ersatz}) {
      if (g == null) return _zeile(label, ersatz ?? '–');
      final alt =
          (g.quelle == 'Labor' || g.quelle == 'Test') &&
          _aelterAlsJahr(g.datum);
      return _zeile(
        label,
        '${_zahl(g.wert)} /min · ${g.quelle}, ${_datum(g.datum)}${alt ? ' · schon über 12 Monate alt, neu messen?' : ''}',
      );
    }

    return SectionCard(
      title: 'Pulswerte',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          zeile(
            'Ruhepuls',
            st.ruhepuls,
            ersatz: 'fehlt (morgens im Liegen messen)',
          ),
          _zeile(
            'Maximalpuls',
            st.hfmax == null
                ? 'fehlt (Geburtsdatum oder Messwert eintragen)'
                : '${_zahl(st.hfmax)} /min · ${_hfmaxBasis(st)}',
          ),
          zeile('Schwellenpuls (LTHR)', st.lthr),
          zeile('LT1 (aerobe Schwelle)', st.lt1),
          zeile('LT2 (anaerobe Schwelle)', st.lt2),
          if (st.hfmaxVorschlag != null &&
              (st.hfmaxGemessen == null ||
                  st.hfmaxVorschlag! > st.hfmaxGemessen!.wert))
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Text(
                    'Höchster Puls deiner Läufe der letzten 12 Monate: ${st.hfmaxVorschlag} /min.',
                  ),
                  TextButton(
                    onPressed: () => editMetric(
                      context,
                      kind: kHfmax,
                      vorbelegt: st.hfmaxVorschlag!.toDouble(),
                      quelle: 'Uhr',
                    ),
                    child: const Text('Als Maximalpuls übernehmen'),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => editMetric(context),
                icon: const Icon(Icons.add),
                label: const Text('Wert eintragen'),
              ),
              OutlinedButton(
                onPressed: () => editMetric(context, kind: kRuhepuls),
                child: const Text('Ruhepuls'),
              ),
              OutlinedButton(
                onPressed: () => editMetric(context, kind: kHfmax),
                child: const Text('Maximalpuls'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _hfmaxBasis(Leistungsstand st) {
    if (st.hfmaxBasis == 'Tanaka') {
      return 'Tanaka: 208 − 0,7 × ${st.alter} Jahre (Schätzung, ein Messwert ist genauer)';
    }
    return '${st.hfmaxBasis}, ${_datum(st.hfmaxGemessen!.datum)}';
  }

  bool _aelterAlsJahr(String iso) {
    final d = DateTime.tryParse(iso);
    return d != null && DateTime.now().difference(d).inDays > 365;
  }

  // ------------------------------------------------------------------ Zonen

  Widget _zonenKarte(
    BuildContext context,
    Leistungsstand st,
    String wahl,
    List<SportMetric> werte,
  ) {
    final repo = Services.of(context).repo;
    final gueltigKey = st.zonenGewaehlt;
    Widget kopf(String key) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        '${zonenTitel[key]}${gueltigKey == key ? ' ✓' : ''}',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: gueltigKey == key ? AppColors.petrol : null,
        ),
      ),
    );
    final hinweise = <String>[];
    final b = st.zonen['berechnet'];
    if (b != null) {
      for (final key in const ['test', 'labor', 'frei']) {
        final s = st.zonen[key];
        if (s == null) continue;
        for (var i = 0; i < 5; i++) {
          final x = s.zonen[i], y = b.zonen[i];
          final int? d = (x.lo != null && y.lo != null)
              ? x.lo! - y.lo!
              : (x.hi != null && y.hi != null ? x.hi! - y.hi! : null);
          if (d != null && d.abs() >= 5) {
            hinweise.add(
              'Zone ${i + 1} laut ${zonenTitel[key]} ${d.abs()} Schläge ${d < 0 ? 'tiefer' : 'höher'} als berechnet.',
            );
          }
        }
      }
    }
    return SectionCard(
      title: 'Pulszonen',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (st.zonen.isEmpty)
            const Text(
              'Noch keine Zonen. Mit Geburtsdatum und Ruhepuls rechnet die App sie nach Karvonen aus; Test-, Labor- und freie Werte trägst du unten ein.',
            )
          else
            Table(
              columnWidths: const {0: FlexColumnWidth(1.6)},
              children: [
                TableRow(
                  children: [
                    const SizedBox.shrink(),
                    for (final k in zonenQuellen) kopf(k),
                  ],
                ),
                for (var i = 0; i < 5; i++)
                  TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          'Z${i + 1} ${zonenNamen[i]}',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                      for (final k in zonenQuellen)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            st.zonen[k]?.zonen[i].text ?? '–',
                            style: TextStyle(
                              fontWeight: gueltigKey == k
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          const SizedBox(height: 8),
          for (final k in zonenQuellen)
            if (st.zonen[k] != null)
              Text(
                '${zonenTitel[k]}: ${st.zonen[k]!.basis}${st.zonen[k]!.datum == null ? '' : ' (${_datum(st.zonen[k]!.datum!)})'}',
                style: TextStyle(color: AppColors.textDim, fontSize: 12),
              ),
          for (final h in hinweise)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: AmpelChip(h, level: 2),
            ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text('Gültig: '),
              Expanded(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: wahl == 'auto' || st.zonen.containsKey(wahl)
                      ? wahl
                      : 'auto',
                  items: [
                    const DropdownMenuItem(
                      value: 'auto',
                      child: Text(
                        'automatisch',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    for (final k in zonenQuellen)
                      if (st.zonen.containsKey(k))
                        DropdownMenuItem(value: k, child: Text(zonenTitel[k]!)),
                  ],
                  onChanged: (v) =>
                      repo.setSetting(Profil.keyZonenQuelle, v ?? 'auto'),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: () =>
                    editMetric(context, kind: kLthr, quelle: 'Test'),
                child: const Text('Test (LTHR) eintragen'),
              ),
              OutlinedButton(
                onPressed: () => _laborDialog(context),
                child: const Text('Labor eintragen'),
              ),
              OutlinedButton(
                onPressed: () => editZonen(
                  context,
                  quelle: 'Frei',
                  start: st.gueltigeZonen?.zonen,
                ),
                child: const Text('Freie Zonen eintragen'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text(
              'So wird gerechnet',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Berechnet (Karvonen, Herzfrequenzreserve): Zielpuls = Ruhepuls + Anteil × (Maximalpuls − Ruhepuls). '
                  'Zonen ab 50, 60, 70, 80 und 90 % der Reserve. Der Maximalpuls ist ein eingetragener Messwert, sonst nach Tanaka '
                  '208 − 0,7 × Alter.\n\n'
                  'Test (nach Friel): Aus dem Schwellenpuls LTHR, dem Durchschnittspuls der letzten 20 Minuten eines 30-Minuten-Alleinlaufs '
                  'in Wettkampftempo. Zone 1 unter 85 %, Zone 2 85–89 %, Zone 3 90–94 %, Zone 4 95–99 %, Zone 5 ab 100 % des LTHR '
                  '(Friels 5a bis 5c zusammengefasst).\n\n'
                  'Labor: Entweder fertige Zonengrenzen aus dem Befund oder die Schwellenpulse LT1 und LT2. Aus LT1 und LT2 leitet die App ab: '
                  'Zone 1 bis 90 % LT1, Zone 2 bis LT1, Zone 3 bis zur Mitte von LT1 und LT2, Zone 4 bis LT2, Zone 5 ab LT2. '
                  'Das ist eine Festlegung der App; steht im Befund etwas anderes, trage die Zonen direkt ein.\n\n'
                  'Frei: Deine eigenen Grenzen, genau wie eingetragen.\n\n'
                  'Gültig ist automatisch Labor vor Test vor Frei vor Berechnet, oder die Spalte, die du oben wählst. Die Spalten bleiben '
                  'nebeneinander stehen, damit du siehst, wie weit die Formel von deinen Messungen abweicht.',
                  style: TextStyle(color: AppColors.textDim, fontSize: 12.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _laborDialog(BuildContext context) async {
    final art = await showDialog<String>(
      context: context,
      builder: (c) => SimpleDialog(
        title: const Text('Laborbefund eintragen'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(c, 'lt'),
            child: const Text('Schwellenpulse LT1 und LT2'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(c, 'zonen'),
            child: const Text('Fertige Zonengrenzen aus dem Befund'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(c, 'hfmax'),
            child: const Text('Maximalpuls aus dem Befund'),
          ),
        ],
      ),
    );
    if (!context.mounted || art == null) return;
    switch (art) {
      case 'lt':
        await editLaborSchwellen(context);
      case 'zonen':
        await editZonen(context, quelle: 'Labor');
      default:
        await editMetric(context, kind: kHfmax, quelle: 'Labor');
    }
  }

  // ------------------------------------------------------------------ VO2max

  Widget _vo2Karte(
    BuildContext context,
    Leistungsstand st,
    List<SportMetric> werte,
  ) {
    final v = st.vo2max;
    final lab = gueltig(
      werte,
      kVo2max,
      isoDate(DateTime.now()),
      nur: (m) => m.source == 'Labor',
    );
    final uhr = gueltig(
      werte,
      kVo2max,
      isoDate(DateTime.now()),
      nur: (m) => m.source == 'Uhr',
    );
    return SectionCard(
      title: 'VO2max',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _zeile(
            'Gültig',
            v == null
                ? 'noch kein Wert'
                : '${_zahl(v.$1, 1)} ml/kg/min · ${v.$2}',
          ),
          _zeile(
            'Labor',
            lab == null ? '–' : '${_zahl(lab.wert, 1)} (${_datum(lab.datum)})',
          ),
          _zeile(
            'Uhr',
            uhr == null ? '–' : '${_zahl(uhr.wert, 1)} (${_datum(uhr.datum)})',
          ),
          _zeile(
            'Geschätzt aus Bestzeit',
            st.vo2Bestzeit == null
                ? 'eine Bestzeit fehlt'
                : '${_zahl(st.vo2Bestzeit, 1)} · ${st.vo2BestzeitBasis}',
          ),
          _zeile(
            'Geschätzt aus Puls',
            st.vo2Puls == null
                ? 'Ruhepuls und Maximalpuls fehlen'
                : '${_zahl(st.vo2Puls, 1)} · 15,3 × HFmax ÷ Ruhepuls (grober Anhaltswert)',
          ),
          const SizedBox(height: 4),
          Text(
            'Gültig ist ein gemessener Wert (Labor vor Test vor Uhr vor Eigene), sonst die Schätzung aus der Bestzeit nach Daniels (VDOT), sonst die aus dem Puls.',
            style: TextStyle(color: AppColors.textDim, fontSize: 12),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => editMetric(context, kind: kVo2max),
            icon: const Icon(Icons.add),
            label: const Text('VO2max eintragen'),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ Bestzeiten

  Widget _bestzeitenKarte(BuildContext context, Leistungsstand st, Profil profil) {
    // Prognose aus der Strecke mit der besten Leistung (höchster VDOT) nach Riegel
    String? anker;
    double? beste;
    for (final e in st.bestzeiten.entries) {
      final v = vdot(bestzeitStrecken[e.key]!, e.value.sekunden);
      if (beste == null || v > beste) {
        beste = v;
        anker = e.key;
      }
    }
    String pace(double sec, double meter) => paceText(sec / (meter / 1000));
    return SectionCard(
      title: 'Bestzeiten',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Table(
            columnWidths: const {
              0: IntrinsicColumnWidth(), // Streckennamen wie „Halbmarathon“ nie mitten im Wort trennen
              1: FlexColumnWidth(1.6),
              2: FlexColumnWidth(1.6),
              3: FlexColumnWidth(1.3),
            },
            children: [
              TableRow(
                children: [
                  const SizedBox.shrink(),
                  for (final t in const ['Wettkampf', 'Training', 'Prognose'])
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      // Bei großer Schrift am Handy verkleinert statt mitten im Wort getrennt.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          t,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                ],
              ),
              for (final e in bestzeitStrecken.entries)
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(bestzeitNamen[e.key]!),
                    ),
                    _bz(st.bestzeitWettkampf[e.key], e.value, pace),
                    _bz(st.bestzeitTraining[e.key], e.value, pace),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        anker == null || anker == e.key
                            ? '–'
                            : durText(
                                riegel(
                                  st.bestzeiten[anker]!.sekunden,
                                  bestzeitStrecken[anker]!,
                                  e.value,
                                ).round(),
                              ),
                        style: TextStyle(color: AppColors.textDim),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Wettkampf: eingetragene Zeiten. Training: deine von Hand eingetragene Zeit, sonst der schnellste erledigte Lauf von der Streckenlänge bis 3 % darüber, anteilig auf die Strecke gerechnet (mit Ein- und Auslaufen, daher eher zu langsam). '
            'Geplante Läufe zählen nie. Prognose nach Riegel, T2 = T1 × (D2 ÷ D1)^1,06, ausgehend von deiner stärksten Strecke'
            '${anker == null ? '' : ' (${bestzeitNamen[anker]})'}.',
            style: TextStyle(color: AppColors.textDim, fontSize: 12),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Trainingsläufe automatisch auswerten'),
            subtitle: const Text('Aus: Training zeigt nur Zeiten, die du von Hand einträgst.'),
            value: profil.trainingAuto,
            onChanged: (v) => Services.of(context).repo.setSetting(Profil.keyTrainingAuto, v ? '1' : '0'),
          ),
          FilledButton.icon(
            onPressed: () => _bestzeitDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Bestzeit eintragen'),
          ),
        ],
      ),
    );
  }

  Widget _bz(Bestzeit? b, double meter, String Function(double, double) pace) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: b == null
            ? const Text('–')
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    durText(b.sekunden.round()),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${pace(b.sekunden, meter)} · ${_datum(b.datum)}',
                    style: TextStyle(fontSize: 11, color: AppColors.textDim),
                  ),
                ],
              ),
      );

  Future<void> _bestzeitDialog(BuildContext context) async {
    final repo = Services.of(context).repo;
    var art = 'bestzeit_5';
    var quelle = 'Wettkampf';
    String? dt = isoDate(DateTime.now());
    final zeit = TextEditingController();
    final note = TextEditingController();
    await showForm(
      context,
      'Bestzeit eintragen',
      (setS) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final q in const ['Wettkampf', 'Training'])
                ChoiceChip(
                  label: Text(q),
                  selected: quelle == q,
                  onSelected: (_) => setS(() => quelle = q),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              for (final e in bestzeitNamen.entries)
                ChoiceChip(
                  label: Text(e.value),
                  selected: art == e.key,
                  onSelected: (_) => setS(() => art = e.key),
                ),
            ],
          ),
          const SizedBox(height: 10),
          DateField(
            label: 'Datum',
            value: dt,
            onChanged: (d) => setS(() => dt = d ?? dt),
          ),
          const SizedBox(height: 10),
          TextBox(zeit, 'Zeit (h:mm:ss)'),
          const SizedBox(height: 10),
          TextBox(note, quelle == 'Wettkampf' ? 'Wettkampf, Ort' : 'Notiz (z. B. Strecke, Bahn)', lines: 1),
        ],
      ),
      save: () async {
        final s = parseDur(zeit.text);
        if (s == null || s <= 0 || dt == null) {
          return 'Bitte Datum und Zeit angeben, z. B. 0:24:30.';
        }
        await repo.saveMetric(
          data: SportMetricsCompanion(
            date: Value(dt!),
            kind: Value(art),
            value: Value(s.toDouble()),
            source: Value(quelle),
            note: Value(nullIfEmpty(note.text)),
          ),
        );
        return null;
      },
    );
    zeit.dispose();
    note.dispose();
  }


  // ------------------------------------------------------------------ Belastung

  Widget _belastungKarte(BuildContext context, Profil profil, List<SportMetric> werte, List<SportRun> laeufe,
      List<SportRun> alleLaeufe, List<SportOtherData> andere, List<SportSet> saetze, String wahl) {
    final jetzt = DateTime.now();
    final b = rechneBelastung(
      einheiten: einheitenAus(laeufe: alleLaeufe, andere: andere, saetze: saetze),
      heute: jetzt,
      geschlecht: profil.geschlecht,
      standAm: (tag) => leistungsstand(tag: tag, profil: profil, werte: werte, laeufe: laeufe, zonenWahl: wahl),
    );
    final v = b.verhaeltnis;
    final ampel = v == null ? null : ampelAkutChronisch(v);
    // Letzte 12 Wochen, älteste links
    final montag = DateTime.parse(wochenStart(jetzt));
    final wochen = [for (var i = 11; i >= 0; i--) isoDate(DateTime(montag.year, montag.month, montag.day - 7 * i))];
    final laufen = [for (final w in wochen) b.wochen[w]?['Laufen'] ?? 0.0];
    final sonst = [for (final w in wochen) b.wochen[w]?['Anderer Sport'] ?? 0.0];
    final kraft = [for (final w in wochen) b.wochen[w]?['Kraft'] ?? 0.0];
    final plan = [for (final w in wochen) b.wochenPlan[w] ?? 0.0];
    final zSum = b.zonenMinuten.fold<double>(0, (a, x) => a + x);
    final hatDaten = b.tage.values.any((t) => t.ist > 0 || t.plan > 0);
    return SectionCard(
      title: 'Trainingsbelastung',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (!hatDaten)
          const Text('Noch keine Belastung: Sie wird aus Dauer und Durchschnittspuls berechnet (Ruhepuls und Maximalpuls nötig) oder aus Dauer und Anstrengung 1–10. Trage dazu bei Läufen den Puls oder die Anstrengung ein.')
        else ...[
          _zeile('Letzte 7 Tage', _zahl(b.akut)),
          _zeile('Wochenschnitt 28 Tage', _zahl(b.chronischWoche)),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
              SizedBox(width: 150, child: Text('Akut : Chronisch', style: TextStyle(color: AppColors.textDim))),
              if (v == null) const Text('noch nicht berechenbar') else AmpelChip(
                  '${_zahl(v, 2)}  ${ampel == 0 ? 'im grünen Bereich' : ampel == 1 ? 'erhöht' : ampel == 3 ? 'zu hoch, Verletzungsrisiko' : 'Trainingsrückstand'}',
                  level: ampel == 4 ? 1 : ampel!),
            ]),
          ),
          _zeile('Fitness', _zahl(b.fitness, 1)),
          _zeile('Ermüdung', _zahl(b.ermuedung, 1)),
          _zeile('Form', '${b.form >= 0 ? '+' : '−'}${_zahl(b.form.abs(), 1)}  (Fitness minus Ermüdung)'),
          const SizedBox(height: 8),
          const Text('Wochenbelastung, letzte 12 Wochen', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          SizedBox(
            height: 130,
            child: CustomPaint(
              size: const Size(double.infinity, 130),
              painter: WochenBalken(laufen, sonst, kraft, plan, AppColors.petrol, AppColors.petrol.withValues(alpha: 0.45), AppColors.textDim),
            ),
          ),
          Row(children: [
            Text('Älteste Woche ${_datum(wochen.first)}', style: TextStyle(fontSize: 11, color: AppColors.textDim)),
            const Spacer(),
            Text('Diese Woche ${_datum(wochen.last)}', style: TextStyle(fontSize: 11, color: AppColors.textDim)),
          ]),
          Text('Dunkel: Laufen, hell: Anderer Sport, mittel: Kraft, heller Aufsatz: geplant.', style: TextStyle(fontSize: 11, color: AppColors.textDim)),
          if (zSum > 0) ...[
            const SizedBox(height: 10),
            const Text('Zeit je Zone (nach Durchschnittspuls der Einheit)', style: TextStyle(fontWeight: FontWeight.w600)),
            for (var i = 0; i < 5; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(children: [
                  SizedBox(width: 130, child: Text('Z${i + 1} ${zonenNamen[i]}', style: const TextStyle(fontSize: 12))),
                  Expanded(child: LinearProgressIndicator(value: b.zonenMinuten[i] / zSum, minHeight: 8)),
                  SizedBox(width: 48, child: Text('${_zahl(100 * b.zonenMinuten[i] / zSum)} %', textAlign: TextAlign.right, style: const TextStyle(fontSize: 12))),
                ]),
              ),
          ],
          if (b.ohneWert > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('${b.ohneWert} erledigte Einheiten ohne Puls und ohne Anstrengung zählen nur in der Anzahl, nicht in der Belastung.', style: TextStyle(fontSize: 12, color: AppColors.textDim)),
            ),
        ],
        if (profil.geschlecht == null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('Ohne Angabe des Geschlechts im Profil rechnet die App mit den Faktoren für Männer.', style: TextStyle(fontSize: 12, color: AppColors.textDim)),
          ),
        const SizedBox(height: 4),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: const Text('So wird gerechnet', style: TextStyle(fontWeight: FontWeight.w600)),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Belastung je Einheit (TRIMP nach Banister): Dauer in Minuten × x × a · e^(b · x), dabei ist x = (Durchschnittspuls − Ruhepuls) ÷ (Maximalpuls − Ruhepuls). '
                'Männer a = 0,64 und b = 1,92, Frauen a = 0,86 und b = 1,67. Ruhe- und Maximalpuls gelten so, wie sie am Tag der Einheit eingetragen waren, '
                'ältere Einheiten ändern sich also nicht, wenn Sie später einen neuen Wert eintragen.\n\n'
                'Ohne Puls gilt die Anstrengungsmethode: Dauer in Minuten × Anstrengung (1–10) × 0,3. Der Faktor bringt sie auf dieselbe Skala; es ist eine Näherung. '
                'Fehlt beides, zählt die Einheit nur in der Anzahl. Krafttraining zählt, wenn am Krafttag Dauer (und Anstrengung oder Puls) eingetragen ist. '
                'Geplante Einheiten erscheinen nur als heller Aufsatz in der Wochenbelastung.\n\n'
                'Akut : Chronisch = Belastung der letzten 7 Tage ÷ Wochenschnitt der letzten 28 Tage. 0,8 bis 1,3 grün, bis 1,5 gelb, darüber rot, unter 0,8 Trainingsrückstand. '
                'Das ist ein Richtwert aus der Sportwissenschaft, keine Diagnose.\n\n'
                'Fitness und Ermüdung sind gleitende Mittel der Tagesbelastung über 42 und 7 Tage, Form = Fitness − Ermüdung. '
                'Vor einem Wettkampf soll die Form eher positiv sein.\n\n'
                'Zeit je Zone: Von jeder Einheit ist nur der Durchschnittspuls bekannt. Sie wird deshalb ganz der Zone dieses Pulses zugeordnet. Das ist eine Näherung, keine Auswertung Sekunde für Sekunde.',
                style: TextStyle(color: AppColors.textDim, fontSize: 12.5),
              ),
            ),
          ],
        ),
      ]),
    );
  }

  // ------------------------------------------------------------------ Verlauf

  Widget _verlaufKarte(BuildContext context, List<SportMetric> werte) {
    final alle = [
      for (final m in werte)
        if (verlaufArt == null || m.kind == verlaufArt) m,
    ];
    final shown = alle.take(60).toList();
    final namen = {
      ...arten.map((k, v) => MapEntry(k, v.label)),
      kZonen: 'Zonen',
    };
    return SectionCard(
      title: 'Verlauf und Ablage',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Jeder eingetragene Wert bleibt mit Datum und Quelle erhalten. Eine Änderung legt einen neuen Wert an, der alte steht weiter hier.',
            style: TextStyle(color: AppColors.textDim, fontSize: 12),
          ),
          const SizedBox(height: 8),
          PassendeBreite(
            minWidth: 260,
            child: DropdownButtonFormField<String?>(
              initialValue: verlaufArt,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Art',
                isDense: true,
              ),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('alle'),
                ),
                for (final e in namen.entries)
                  DropdownMenuItem<String?>(
                    value: e.key,
                    child: Text(e.value, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => setState(() => verlaufArt = v),
            ),
          ),
          if (shown.isEmpty)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text('Noch keine Werte eingetragen.'),
            ),
          for (final m in shown)
            Builder(
              builder: (context) {
                final vor = vorgaenger(werte, m);
                String? diff;
                if (vor != null &&
                    m.value != null &&
                    vor.value != null &&
                    m.kind != kZonen) {
                  final d = m.value! - vor.value!;
                  final txt = bestzeitStrecken.containsKey(m.kind)
                      ? durText(d.abs().round())
                      : _zahl(
                          d.abs(),
                          (m.kind == kGewicht || m.kind == kVo2max) ? 1 : 0,
                        );
                  diff =
                      '${messText(vor)} → ${messText(m)}  (${d > 0
                          ? '+'
                          : d < 0
                          ? '−'
                          : '±'}$txt)';
                }
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  onTap: () => m.kind == kZonen
                      ? editZonen(context, quelle: m.source, bestehend: m)
                      : editMetric(context, bestehend: m),
                  title: Text('${namen[m.kind] ?? m.kind}: ${messText(m)}'),
                  subtitle: Text(
                    [
                      '${_datum(m.date)} · ${m.source}',
                      if ((m.note ?? '').isNotEmpty) m.note!,
                      ?diff,
                    ].join('\n'),
                  ),
                  isThreeLine: diff != null || (m.note ?? '').isNotEmpty,
                );
              },
            ),
          if (alle.length > shown.length)
            Text(
              '… und ${alle.length - shown.length} ältere. Filter „Art“ eingrenzen.',
              style: TextStyle(color: AppColors.textDim),
            ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------------ Vergleich

  Widget _vergleichKarte(
    BuildContext context,
    Profil profil,
    List<SportMetric> werte,
    List<SportRun> laeufe,
    String wahl,
  ) {
    final a = leistungsstand(
      tag: vergleichA,
      profil: profil,
      werte: werte,
      laeufe: laeufe,
      zonenWahl: wahl,
    ).kennzahlen();
    final b = leistungsstand(
      tag: vergleichB,
      profil: profil,
      werte: werte,
      laeufe: laeufe,
      zonenWahl: wahl,
    ).kennzahlen();
    return SectionCard(
      title: 'Vergleich zweier Zeitpunkte',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Am Handy untereinander, damit „Früher: 17.12.2025“ ganz lesbar bleibt.
          LayoutBuilder(builder: (context, c) {
            final frueher = DateField(
              label: 'Früher',
              value: vergleichA,
              onChanged: (d) => setState(() => vergleichA = d ?? vergleichA),
            );
            final spaeter = DateField(
              label: 'Später',
              value: vergleichB,
              onChanged: (d) => setState(() => vergleichB = d ?? vergleichB),
            );
            if (c.maxWidth < 520) return Column(children: [frueher, const SizedBox(height: 6), spaeter]);
            return Row(children: [Expanded(child: frueher), const SizedBox(width: 8), Expanded(child: spaeter)]);
          }),
          const SizedBox(height: 8),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(1.5),
              1: FlexColumnWidth(1.6),
              2: FlexColumnWidth(1.6),
              3: FlexColumnWidth(1),
            },
            children: [
              TableRow(
                children: [
                  const SizedBox.shrink(),
                  for (final t in [
                    _datum(vergleichA),
                    _datum(vergleichB),
                    'Änderung',
                  ])
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        t,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                ],
              ),
              for (var i = 0; i < a.length; i++)
                TableRow(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Text(
                        a[i].label,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Text(
                        a[i].text,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Text(
                        b[i].text,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Text(
                        b[i].diffZu(a[i]) ?? '',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Es gilt jeweils der Stand, der an dem Tag eingetragen war. Berechnete Werte (Alter, Zonen, Maximalpuls nach Tanaka) werden für den Tag neu gerechnet.',
            style: TextStyle(color: AppColors.textDim, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _zeile(String label, String wert) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 150,
          child: Text(label, style: TextStyle(color: AppColors.textDim)),
        ),
        Expanded(child: Text(wert)),
      ],
    ),
  );
}

// ============================================================================ Eingabe

/// Wert eintragen oder ändern. Ohne [kind] wählt man die Art im Dialog.
Future<void> editMetric(
  BuildContext context, {
  String? kind,
  SportMetric? bestehend,
  double? vorbelegt,
  String? quelle,
}) async {
  final repo = Services.of(context).repo;
  final m = bestehend;
  var art = m?.kind ?? kind ?? kRuhepuls;
  var src = m?.source ?? quelle ?? arten[art]!.quellen.first;
  String? dt = m?.date ?? isoDate(DateTime.now());
  final bestzeit = bestzeitStrecken.containsKey(art);
  final zahl = TextEditingController(
    text: m?.value != null
        ? (bestzeit
              ? durText(m!.value!.round())
              : _zahl(
                  m!.value,
                  art == kGewicht || art == kVo2max ? 1 : 0,
                ).replaceAll(',0', ''))
        : (vorbelegt == null ? '' : _zahl(vorbelegt)),
  );
  final note = TextEditingController(text: m?.note ?? '');
  final waehlbar = [kGewicht, kRuhepuls, kHfmax, kLthr, kLt1, kLt2, kVo2max];
  await showForm(
    context,
    m == null ? 'Wert eintragen' : 'Wert ändern',
    (setS) {
      final info = arten[art]!;
      if (!info.quellen.contains(src)) src = info.quellen.first;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (kind == null && m == null)
            DropdownButtonFormField<String>(
              initialValue: art,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Art'),
              items: [
                for (final k in waehlbar)
                  DropdownMenuItem(
                    value: k,
                    child: Text(
                      arten[k]!.label,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (v) => setS(() => art = v ?? art),
            )
          else
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                info.label,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          const SizedBox(height: 10),
          DateField(
            label: 'Datum',
            value: dt,
            onChanged: (d) => setS(() => dt = d ?? dt),
          ),
          const SizedBox(height: 10),
          TextBox(
            zahl,
            bestzeit ? 'Zeit (h:mm:ss)' : 'Wert (${info.einheit})',
            number: !bestzeit,
          ),
          if (info.quellen.length > 1) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                for (final q in info.quellen)
                  ChoiceChip(
                    label: Text(q),
                    selected: src == q,
                    onSelected: (_) => setS(() => src = q),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          TextBox(
            note,
            'Notiz (z. B. Leistungsdiagnostik, Laufband)',
            lines: 2,
          ),
        ],
      );
    },
    save: () async {
      if (dt == null) return 'Bitte ein Datum wählen.';
      final double? v = bestzeitStrecken.containsKey(art)
          ? parseDur(zahl.text)?.toDouble()
          : parseNum(zahl.text);
      if (v == null || v <= 0) return 'Bitte einen Wert als Zahl eingeben.';
      final grenze = switch (art) {
        kGewicht => (20.0, 300.0),
        kRuhepuls => (25.0, 120.0),
        kHfmax || kLthr || kLt1 || kLt2 => (80.0, 240.0),
        kVo2max => (10.0, 100.0),
        _ => (1.0, 1e9),
      };
      if (v < grenze.$1 || v > grenze.$2) {
        return 'Der Wert liegt außerhalb des Üblichen (${_zahl(grenze.$1)} bis ${_zahl(grenze.$2)}). Bitte prüfen.';
      }
      await repo.saveMetric(
        id: m?.id,
        data: SportMetricsCompanion(
          date: Value(dt!),
          kind: Value(art),
          value: Value(v),
          source: Value(src),
          note: Value(nullIfEmpty(note.text)),
        ),
      );
      return null;
    },
    delete: m == null
        ? null
        : () => repo.softDelete(repo.db.sportMetrics, m.id),
  );
  zahl.dispose();
  note.dispose();
}

/// Laborbefund mit den beiden Schwellenpulsen: legt LT1 und LT2 am selben Tag ab.
Future<void> editLaborSchwellen(BuildContext context) async {
  final repo = Services.of(context).repo;
  String? dt = isoDate(DateTime.now());
  final l1 = TextEditingController(),
      l2 = TextEditingController(),
      mx = TextEditingController(),
      note = TextEditingController();
  await showForm(
    context,
    'Laborbefund: Schwellenpulse',
    (setS) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DateField(
          label: 'Datum der Messung',
          value: dt,
          onChanged: (d) => setS(() => dt = d ?? dt),
        ),
        const SizedBox(height: 10),
        TextBox(l1, 'Puls an LT1, aerobe Schwelle (/min)', number: true),
        const SizedBox(height: 10),
        TextBox(l2, 'Puls an LT2, anaerobe Schwelle (/min)', number: true),
        const SizedBox(height: 10),
        TextBox(mx, 'Maximalpuls aus dem Befund (optional)', number: true),
        const SizedBox(height: 10),
        TextBox(note, 'Notiz (Labor, Verfahren)', lines: 2),
      ],
    ),
    save: () async {
      final a = parseNum(l1.text), b = parseNum(l2.text), c = parseNum(mx.text);
      if (dt == null || a == null || b == null) {
        return 'Bitte Datum, LT1 und LT2 angeben.';
      }
      if (a < 80 || b > 240 || b <= a) {
        return 'LT2 muss über LT1 liegen (Werte zwischen 80 und 240).';
      }
      final n = nullIfEmpty(note.text);
      await repo.saveMetric(
        data: SportMetricsCompanion(
          date: Value(dt!),
          kind: const Value(kLt1),
          value: Value(a),
          source: const Value('Labor'),
          note: Value(n),
        ),
      );
      await repo.saveMetric(
        data: SportMetricsCompanion(
          date: Value(dt!),
          kind: const Value(kLt2),
          value: Value(b),
          source: const Value('Labor'),
          note: Value(n),
        ),
      );
      if (c != null) {
        await repo.saveMetric(
          data: SportMetricsCompanion(
            date: Value(dt!),
            kind: const Value(kHfmax),
            value: Value(c),
            source: const Value('Labor'),
            note: Value(n),
          ),
        );
      }
      return null;
    },
  );
  for (final c in [l1, l2, mx, note]) {
    c.dispose();
  }
}

/// Fünf Zonen von Hand eintragen (Laborbefund oder „Frei“).
Future<void> editZonen(
  BuildContext context, {
  required String quelle,
  List<Zone>? start,
  SportMetric? bestehend,
}) async {
  final repo = Services.of(context).repo;
  final vorher = bestehend == null ? start : zonenAusJson(bestehend.extra);
  String? dt = bestehend?.date ?? isoDate(DateTime.now());
  final lo = [
    for (var i = 0; i < 5; i++)
      TextEditingController(text: vorher?[i].lo?.toString() ?? ''),
  ];
  final hi = [
    for (var i = 0; i < 5; i++)
      TextEditingController(text: vorher?[i].hi?.toString() ?? ''),
  ];
  final note = TextEditingController(text: bestehend?.note ?? '');
  await showForm(
    context,
    quelle == 'Labor' ? 'Laborzonen eintragen' : 'Freie Zonen eintragen',
    (setS) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DateField(
          label: 'Datum',
          value: dt,
          onChanged: (d) => setS(() => dt = d ?? dt),
        ),
        const SizedBox(height: 8),
        Text(
          'Grenzen in Schlägen pro Minute. Die erste Zone darf nach unten, die letzte nach oben offen bleiben.',
          style: TextStyle(color: AppColors.textDim, fontSize: 12),
        ),
        for (var i = 0; i < 5; i++) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              SizedBox(
                width: 90,
                child: Text(
                  'Z${i + 1} ${zonenNamen[i]}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              Expanded(child: TextBox(lo[i], 'von', number: true)),
              const SizedBox(width: 8),
              Expanded(child: TextBox(hi[i], 'bis', number: true)),
            ],
          ),
        ],
        const SizedBox(height: 10),
        TextBox(note, 'Notiz', lines: 2),
      ],
    ),
    save: () async {
      if (dt == null) return 'Bitte ein Datum wählen.';
      final zonen = <Zone>[];
      for (var i = 0; i < 5; i++) {
        final a = lo[i].text.trim().isEmpty
            ? null
            : int.tryParse(lo[i].text.trim());
        final b = hi[i].text.trim().isEmpty
            ? null
            : int.tryParse(hi[i].text.trim());
        if ((lo[i].text.trim().isNotEmpty && a == null) ||
            (hi[i].text.trim().isNotEmpty && b == null)) {
          return 'Zone ${i + 1}: bitte ganze Zahlen eingeben.';
        }
        if (a != null && b != null && b < a) {
          return 'Zone ${i + 1}: „bis“ liegt unter „von“.';
        }
        if (i > 0 && a == null) return 'Zone ${i + 1}: „von“ fehlt.';
        if (i < 4 && b == null) return 'Zone ${i + 1}: „bis“ fehlt.';
        zonen.add(Zone(a, b));
      }
      await repo.saveMetric(
        id: bestehend?.id,
        data: SportMetricsCompanion(
          date: Value(dt!),
          kind: const Value(kZonen),
          source: Value(quelle),
          value: const Value(null),
          extra: Value(zonenJson(zonen)),
          note: Value(nullIfEmpty(note.text)),
        ),
      );
      return null;
    },
    delete: bestehend == null
        ? null
        : () => repo.softDelete(repo.db.sportMetrics, bestehend.id),
  );
  for (final c in [...lo, ...hi, note]) {
    c.dispose();
  }
}


/// Gestapelte Wochenbalken: Laufen, anderer Sport und darüber heller die geplante Belastung.
class WochenBalken extends CustomPainter {
  WochenBalken(this.laufen, this.sonst, this.kraft, this.plan, this.farbe, this.hell, this.dim);
  final List<double> laufen, sonst, kraft, plan;
  final Color farbe, hell, dim;

  @override
  void paint(Canvas canvas, Size size) {
    final n = laufen.length;
    if (n == 0) {
      return;
    }
    var hoch = 1.0;
    for (var i = 0; i < n; i++) {
      hoch = math.max(hoch, laufen[i] + sonst[i] + kraft[i] + plan[i]);
    }
    final w = size.width / n;
    final unten = size.height - 2;
    double h(double v) => (size.height - 8) * v / hoch;
    canvas.drawLine(Offset(0, unten), Offset(size.width, unten), Paint()..color = dim.withValues(alpha: 0.4));
    for (var i = 0; i < n; i++) {
      final x = i * w + w * 0.15;
      final bw = w * 0.7;
      var y = unten;
      for (final (v, c) in [(laufen[i], farbe), (sonst[i], hell), (kraft[i], farbe.withValues(alpha: 0.7))]) {
        final bh = h(v);
        if (bh > 0) {
          canvas.drawRect(Rect.fromLTWH(x, y - bh, bw, bh), Paint()..color = c);
          y -= bh;
        }
      }
      final ph = h(plan[i]);
      if (ph > 0) {
        canvas.drawRect(Rect.fromLTWH(x, y - ph, bw, ph), Paint()..color = farbe.withValues(alpha: 0.2));
        canvas.drawRect(
            Rect.fromLTWH(x, y - ph, bw, ph),
            Paint()
              ..color = farbe
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1);
      }
    }
  }

  @override
  bool shouldRepaint(covariant WochenBalken old) => old.laufen != laufen || old.sonst != sonst || old.kraft != kraft || old.plan != plan;
}
