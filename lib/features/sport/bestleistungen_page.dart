import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/sport_repo.dart';
import '../../logic/bestleistung.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../entry_open.dart';

/// Reiter „Bestleistungen“ im Sport (ab 2.57): persönliche Bestzeiten und Rekorde für Laufen,
/// Kraft je Übung und anderen Sport je Sportart, mit Datum und Verweis auf den Eintrag.
class BestleistungenTab extends StatefulWidget {
  const BestleistungenTab({super.key});
  @override
  State<BestleistungenTab> createState() => _BestleistungenTabState();
}

class _BestleistungenTabState extends State<BestleistungenTab> {
  /// null = alle Jahre, sonst nur Einheiten dieses Jahres.
  int? jahr;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return StreamBuilder<List<SportRun>>(
      stream: repo.watchRuns(),
      builder: (context, rSnap) => StreamBuilder<List<SportSet>>(
        stream: repo.watchSets(),
        builder: (context, kSnap) => StreamBuilder<List<SportOtherData>>(
          stream: repo.watchOtherSport(),
          builder: (context, oSnap) => StreamBuilder<List<SportMetric>>(
            stream: repo.watchMetrics(),
            builder: (context, mSnap) {
              if (!rSnap.hasData || !kSnap.hasData || !oSnap.hasData || !mSnap.hasData) return const SizedBox(height: 40);
              final runs = rSnap.data!, sets = kSnap.data!, others = oSnap.data!, metriken = mSnap.data!;
              final jahre = <int>{
                for (final d in [...runs.map((x) => x.date), ...sets.map((x) => x.date), ...others.map((x) => x.date)])
                  if (int.tryParse(d.length >= 4 ? d.substring(0, 4) : '') != null) int.parse(d.substring(0, 4)),
              }.toList()
                ..sort((a, b) => b.compareTo(a));
              final j = jahre.contains(jahr) ? jahr : null;
              final b = bestleistungen(
                runs: runs,
                sets: sets,
                others: others,
                metriken: metriken,
                von: j == null ? null : '$j-01-01',
                bis: j == null ? null : '$j-12-31',
              );
              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 900),
                  child: ListView(padding: const EdgeInsets.fromLTRB(8, 8, 8, 40), children: [
                    Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      const Text('Zeitraum', style: TextStyle(fontWeight: FontWeight.w600)),
                      DropdownButton<int?>(
                        key: const ValueKey('bl-jahr'),
                        value: j,
                        items: [
                          const DropdownMenuItem<int?>(value: null, child: Text('Alle Jahre')),
                          for (final y in jahre) DropdownMenuItem<int?>(value: y, child: Text('$y')),
                        ],
                        onChanged: (v) => setState(() => jahr = v),
                      ),
                    ]),
                    const SizedBox(height: 4),
                    if (b.leer)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          j == null ? 'Noch keine erledigten Einheiten eingetragen.' : 'In $j gibt es keine erledigten Einheiten.',
                          style: TextStyle(color: AppColors.textDim),
                        ),
                      ),
                    if (b.laufStrecken.isNotEmpty)
                      SectionCard(
                        key: const ValueKey('bl-strecken'),
                        title: 'Laufen: Bestzeiten je Strecke',
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          for (final r in b.laufStrecken) RekordZeile(rekord: r),
                        ]),
                      ),
                    if (b.laufRekorde.isNotEmpty)
                      SectionCard(
                        key: const ValueKey('bl-laufrekorde'),
                        title: 'Laufen: Rekorde',
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          for (final r in b.laufRekorde) RekordZeile(rekord: r),
                        ]),
                      ),
                    if (b.kraft.isNotEmpty)
                      SectionCard(
                        key: const ValueKey('bl-kraft'),
                        title: 'Kraft je Übung',
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          for (final e in b.kraft.entries) _Gruppe(name: e.key, rekorde: e.value),
                        ]),
                      ),
                    if (b.anderer.isNotEmpty)
                      SectionCard(
                        key: const ValueKey('bl-anderer'),
                        title: 'Anderer Sport je Sportart',
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          for (final e in b.anderer.entries) _Gruppe(name: e.key, rekorde: e.value),
                        ]),
                      ),
                    if (!b.leer)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                        child: Text(
                          'Es zählen nur erledigte Einheiten; bei Gleichstand gilt der frühere Tag. Antippen öffnet den Eintrag. '
                          'Strecken: Läufe von der Streckenlänge bis 3 % darüber, die Zeit anteilig auf die Strecke gerechnet; '
                          'dazu die in Leistungen eingetragenen Bestzeiten. Schnellstes Tempo zählt ab ${tempoAbKm.toStringAsFixed(0)} km. '
                          'Kraft: geschätztes Maximum nach Epley (Gewicht × (1 + Wdh. ÷ 30)) aus Sätzen mit 1 bis 12 Wiederholungen.',
                          style: TextStyle(color: AppColors.textDim, fontSize: 12),
                        ),
                      ),
                  ]),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Eine Übung oder Sportart zum Aufklappen; zugeklappt steht der erste Rekord als Zusammenfassung.
class _Gruppe extends StatelessWidget {
  const _Gruppe({required this.name, required this.rekorde});
  final String name;
  final List<Rekord> rekorde;

  @override
  Widget build(BuildContext context) {
    final erster = rekorde.first;
    return ExpansionTile(
      key: PageStorageKey('bl-gruppe-$name'),
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(left: 8, bottom: 6),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('${erster.titel}: ${erster.beste.wert} (${rekordDatum(erster.beste.datum)})', style: TextStyle(color: AppColors.textDim, fontSize: 12.5)),
      children: [for (final r in rekorde) RekordZeile(rekord: r)],
    );
  }
}

/// Ein Rekord: Titel und bester Wert, darunter Datum und Zusatz, dann Platz 2 und 3.
/// Antippen öffnet den Eintrag (eingetragene Bestzeiten aus Leistungen lassen sich nicht einzeln öffnen).
class RekordZeile extends StatelessWidget {
  const RekordZeile({super.key, required this.rekord});
  final Rekord rekord;

  @override
  Widget build(BuildContext context) {
    Future<void> oeffne(RekordWert w) async {
      final ok = await openEntry(context, w.table!, w.rowId!);
      if (!ok && context.mounted) toast(context, 'Der Eintrag ist nicht mehr da.');
    }

    final b = rekord.beste;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      InkWell(
        onTap: b.table == null ? null : () => oeffne(b),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.only(top: 2, right: 8),
              child: Icon(Icons.emoji_events_outlined, size: 18, color: AppColors.petrol),
            ),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(rekord.titel, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(
                  [rekordDatum(b.datum), if (b.detail != null) b.detail!].join(' · '),
                  style: TextStyle(color: AppColors.textDim, fontSize: 12.5),
                ),
              ]),
            ),
            const SizedBox(width: 8),
            Text(b.wert, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ]),
        ),
      ),
      for (var i = 1; i < rekord.plaetze.length; i++)
        InkWell(
          onTap: rekord.plaetze[i].table == null ? null : () => oeffne(rekord.plaetze[i]),
          child: Padding(
            padding: const EdgeInsets.only(left: 26, bottom: 3),
            child: Text(
              '${i + 1}. ${rekord.plaetze[i].wert} · ${rekordDatum(rekord.plaetze[i].datum)}',
              style: TextStyle(color: AppColors.textDim, fontSize: 12.5),
            ),
          ),
        ),
      const Divider(height: 8),
    ]);
  }
}
