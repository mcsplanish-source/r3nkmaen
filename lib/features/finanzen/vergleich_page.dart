import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/finance_repo.dart';
import '../../logic/finance.dart';
import '../../logic/vergleich.dart';
import '../../ui/services.dart';
import '../../ui/vergleich_widgets.dart';
import '../../ui/widgets.dart';
import '../reiten/forms.dart' show EmptyNote;
import 'fin_widgets.dart';

/// Finanzen → Vergleich (ab 2.48.0): zwei Jahre oder zwei Monate gegeneinander.
class FinVergleichPage extends StatefulWidget {
  const FinVergleichPage({super.key});
  @override
  State<FinVergleichPage> createState() => _FinVergleichPageState();
}

class _FinVergleichPageState extends State<FinVergleichPage> {
  bool monate = false;
  Zeitraum? a, b;
  bool oneOff = true;
  String? konto;
  String mass = 'Ausgaben';
  bool kategorieEinnahmen = false;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return StreamBuilder<List<Booking>>(
      stream: repo.watchAllBookings(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const SizedBox();
        final all = snap.data ?? const <Booking>[];
        if (all.isEmpty) return const EmptyNote('Noch keine Buchungen. Unter Einstellungen → Datenübernahme den Excel-Export einlesen.');
        final today = DateTime.now();
        final counted = all.where((x) => x.source != sourceRideBookAfter2024).toList();
        final jahre = ({for (final x in counted) x.year}.toList()..sort());
        final konten = {for (final x in counted) if ((x.account ?? '').isNotEmpty) x.account!}.toList()..sort();
        final latest = jahre.contains(today.year) ? today.year : jahre.last;
        final za = a ?? (monate ? Zeitraum(latest, today.month) : Zeitraum(latest));
        final zb = b ?? (monate ? Zeitraum(latest - 1, today.month) : Zeitraum(latest - 1));
        final sa = finZeitraum(counted, za, today, einmalige: oneOff, konto: konto);
        final sb = finZeitraum(counted, zb, today, einmalige: oneOff, konto: konto);
        final zeilen = finanzZeilen(sa, sb);
        final kat = kategorienVergleich(sa, sb, einnahmen: kategorieEinnahmen);

        Widget diagramm;
        if (monate) {
          double s(FinSummary x) => x.surplus;
          diagramm = VergleichSaeulen(
            labels: const ['Einnahmen', 'Ausgaben', 'Überschuss'],
            a: [sa.income, sa.expenses, s(sa)],
            b: [sb.income, sb.expenses, s(sb)],
            nameA: za.label,
            nameB: zb.label,
            art: VglArt.euro,
            werte: true,
          );
        } else {
          const m = ['Jan', 'Feb', 'Mär', 'Apr', 'Mai', 'Jun', 'Jul', 'Aug', 'Sep', 'Okt', 'Nov', 'Dez'];
          diagramm = VergleichSaeulen(
            labels: m,
            a: finMonate(counted, za.year, mass, today, einmalige: oneOff, konto: konto),
            b: finMonate(counted, zb.year, mass, today, einmalige: oneOff, konto: konto),
            nameA: za.label,
            nameB: zb.label,
            art: VglArt.euro,
          );
        }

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
            extra: [
              FilterDrop<String>(label: 'Konto', value: konto, items: konten, show: (v) => v, width: 170, onChanged: (v) => setState(() => konto = v)),
              FilterChip(label: const Text('Einmalige Posten'), selected: oneOff, onSelected: (v) => setState(() => oneOff = v)),
            ],
          ),
          const SizedBox(height: 10),
          if (zeilen.isEmpty)
            const SectionCard(title: 'Vergleich', child: Text('In beiden Zeiträumen gibt es keine Buchungen.'))
          else ...[
            VergleichFazit(vergleichFazit(zeilen, za.label, zb.label)),
            SectionCard(title: 'Kennzahlen', child: VergleichTabelle(zeilen: zeilen, nameA: za.label, nameB: zb.label)),
            SectionCard(
              title: monate ? 'Einnahmen, Ausgaben, Überschuss' : '$mass je Monat',
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (!monate)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Wrap(spacing: 8, children: [
                      for (final x in const ['Ausgaben', 'Einnahmen', 'Überschuss'])
                        ChoiceChip(label: Text(x), selected: mass == x, onSelected: (_) => setState(() => mass = x)),
                    ]),
                  ),
                diagramm,
              ]),
            ),
            SectionCard(
              title: kategorieEinnahmen ? 'Einnahmen je Kategorie' : 'Ausgaben je Kategorie',
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Wrap(spacing: 8, children: [
                    ChoiceChip(label: const Text('Ausgaben'), selected: !kategorieEinnahmen, onSelected: (_) => setState(() => kategorieEinnahmen = false)),
                    ChoiceChip(label: const Text('Einnahmen'), selected: kategorieEinnahmen, onSelected: (_) => setState(() => kategorieEinnahmen = true)),
                  ]),
                ),
                VergleichBalken(zeilen: kat, nameA: za.label, nameB: zb.label),
                if (kat.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  VergleichTabelle(zeilen: kat, nameA: za.label, nameB: zb.label),
                ],
              ]),
            ),
          ],
          const SizedBox(height: 40),
        ]);
      },
    );
  }
}
