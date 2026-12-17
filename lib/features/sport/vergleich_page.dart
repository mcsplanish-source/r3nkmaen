import 'package:material_ui/material_ui.dart';

import '../../logic/vergleich.dart';
import '../../ui/vergleich_widgets.dart';
import '../../ui/widgets.dart';
import '../arbeit/work_widgets.dart';
import '../reiten/forms.dart' show fmtNum;
import 'sport_overview.dart';

/// Sport → Vergleich (ab 2.48.0): zwei Jahre oder zwei Monate gegeneinander (Läufe, Kraft, Reiten, anderer Sport).
class SportVergleichTab extends StatefulWidget {
  const SportVergleichTab({super.key});
  @override
  State<SportVergleichTab> createState() => _SportVergleichTabState();
}

class _SportVergleichTabState extends State<SportVergleichTab> {
  bool monate = false;
  Zeitraum? a, b;
  String mass = 'Einheiten';

  @override
  Widget build(BuildContext context) {
    return SportScope(builder: (context, d) {
      final today = DateTime.now();
      final jahre = sportJahre(d.runs, d.sets, d.others, d.rides);
      final latest = jahre.contains(today.year) ? today.year : (jahre.isEmpty ? today.year : jahre.last);
      final za = a ?? (monate ? Zeitraum(latest, today.month) : Zeitraum(latest));
      final zb = b ?? (monate ? Zeitraum(latest - 1, today.month) : Zeitraum(latest - 1));
      SportSumme summe(Zeitraum z) => sportZeitraum(z, runs: d.runs, sets: d.sets, others: d.others, rides: d.rides);
      final sa = summe(za), sb = summe(zb);
      final zeilen = sportZeilen(sa, sb);

      Widget diagramm;
      String titel;
      if (monate) {
        titel = 'Einheiten nach Art';
        diagramm = VergleichSaeulen(
          labels: const ['Läufe', 'Krafttage', 'Reiten', 'Anderer Sport', 'Sporttage'],
          a: [sa.laeufe, sa.krafttage, sa.reiten, sa.anderer, sa.sporttage].map((e) => e.toDouble()).toList(),
          b: [sb.laeufe, sb.krafttage, sb.reiten, sb.anderer, sb.sporttage].map((e) => e.toDouble()).toList(),
          nameA: za.label,
          nameB: zb.label,
          art: VglArt.anzahl,
          werte: true,
        );
      } else {
        titel = '$mass je Monat';
        const m = ['Jan', 'Feb', 'Mär', 'Apr', 'Mai', 'Jun', 'Jul', 'Aug', 'Sep', 'Okt', 'Nov', 'Dez'];
        List<double> reihe(int y) => sportMonate(y, mass, runs: d.runs, sets: d.sets, others: d.others, rides: d.rides);
        diagramm = VergleichSaeulen(labels: m, a: reihe(za.year), b: reihe(zb.year), nameA: za.label, nameB: zb.label, art: VglArt.anzahl);
      }

      final alleJahre = jahre.reversed.toList();
      final jahresSummen = {
        for (final y in alleJahre) y: summe(Zeitraum(y)),
      };

      return ListView(padding: const EdgeInsets.all(12), children: [
        VergleichKopf(
          monate: monate,
          a: za,
          b: zb,
          jahre: jahre,
          onModus: (v) => setState(() {
            monate = v;
            a = v ? Zeitraum(za.year, za.month ?? today.month) : Zeitraum(za.year);
            b = v ? Zeitraum(zb.year, zb.month ?? today.month) : Zeitraum(zb.year);
          }),
          onA: (z) => setState(() => a = z),
          onB: (z) => setState(() => b = z),
        ),
        const SizedBox(height: 10),
        if (zeilen.isEmpty)
          const SectionCard(title: 'Vergleich', child: Text('In beiden Zeiträumen gibt es keinen Sport.'))
        else ...[
          VergleichFazit(vergleichFazit(zeilen, za.label, zb.label)),
          SectionCard(title: 'Kennzahlen', child: VergleichTabelle(zeilen: zeilen, nameA: za.label, nameB: zb.label)),
          SectionCard(
            title: titel,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (!monate)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Wrap(spacing: 8, runSpacing: 4, children: [
                    for (final x in sportMasse.keys)
                      ChoiceChip(label: Text(x), selected: mass == x, onSelected: (_) => setState(() => mass = x)),
                  ]),
                ),
              diagramm,
            ]),
          ),
        ],
        if (alleJahre.isNotEmpty)
          SectionCard(
            title: 'Alle Jahre',
            child: WorkTable(
              columns: const ['Jahr', 'Einheiten', 'Sporttage', 'Läufe', 'km', 'Krafttage', 'Stunden'],
              rows: [
                for (final y in alleJahre)
                  [
                    '$y',
                    '${jahresSummen[y]!.einheiten}',
                    '${jahresSummen[y]!.sporttage}',
                    '${jahresSummen[y]!.laeufe}',
                    fmtNum(jahresSummen[y]!.laufKm, digits: 1),
                    '${jahresSummen[y]!.krafttage}',
                    (jahresSummen[y]!.sekunden / 3600).toStringAsFixed(1).replaceAll('.', ','),
                  ],
              ],
            ),
          ),
        const SizedBox(height: 40),
      ]);
    });
  }
}
