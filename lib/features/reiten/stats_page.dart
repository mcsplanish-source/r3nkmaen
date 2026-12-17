import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/reiten_repo.dart';
import '../../ui/services.dart';
import '../../ui/figuren.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import 'forms.dart';

/// Auswertung Reiten: Stunden je Monat, Pferd, Art; Kosten je Pferd.
class ReitenStatsPage extends StatefulWidget {
  const ReitenStatsPage({super.key});
  @override
  State<ReitenStatsPage> createState() => _ReitenStatsPageState();
}

class _ReitenStatsPageState extends State<ReitenStatsPage> {
  int? year;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return StreamBuilder<List<Horse>>(
      stream: repo.watchHorses(),
      builder: (context, hs) {
        final names = {for (final h in hs.data ?? const <Horse>[]) h.id: h.name};
        return StreamBuilder<List<Ride>>(
          stream: repo.watchRides(),
          builder: (context, rs) {
            return StreamBuilder<List<Booking>>(
              stream: repo.watchHorseBookings(),
              builder: (context, bs) {
                final rides = rs.data ?? const <Ride>[];
                if (rides.isEmpty) return const EmptyNote('Noch keine Einheiten für eine Auswertung.', figur: Figur.pferd);
                final years = {for (final r in rides) int.tryParse(r.date.substring(0, 4)) ?? 0}.toList()
                  ..sort((a, b) => b.compareTo(a));
                final y = year ?? years.first;
                final inYear = rides.where((r) => r.date.startsWith('$y')).toList();
                final byMonth = List<double>.filled(12, 0);
                final byHorse = <String, double>{};
                final byKind = <String, double>{};
                final days = <String>{};
                var minutes = 0;
                for (final r in inYear) {
                  final m = (r.minutes ?? 0).toDouble();
                  minutes += (r.minutes ?? 0);
                  final mo = int.tryParse(r.date.substring(5, 7)) ?? 1;
                  byMonth[mo - 1] += m / 60;
                  byHorse[names[r.horseId] ?? '?'] = (byHorse[names[r.horseId] ?? '?'] ?? 0) + m / 60;
                  final k = (r.kind ?? '').isEmpty ? 'ohne Angabe' : r.kind!;
                  byKind[k] = (byKind[k] ?? 0) + m / 60;
                  days.add(r.date);
                }
                // Kosten: vor 2024 aus den Einheiten, ab 2024 nur aus Buchungen (Pferd zugeordnet)
                final cost = <String, double>{};
                if (y < 2024) {
                  for (final r in inYear) {
                    if (r.cost != null) {
                      final n = names[r.horseId] ?? '?';
                      cost[n] = (cost[n] ?? 0) + r.cost!;
                    }
                  }
                }
                for (final b in bs.data ?? const <Booking>[]) {
                  if (b.year == y && b.kind == 'Ausgabe') {
                    final n = names[b.horseId] ?? '?';
                    cost[n] = (cost[n] ?? 0) + b.amount;
                  }
                }
                return ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      for (final yy in years)
                        ChoiceChip(label: Text('$yy'), selected: yy == y, onSelected: (_) => setState(() => year = yy)),
                    ]),
                    const SizedBox(height: 10),
                    Wrap(spacing: 8, runSpacing: 6, children: [
                      AmpelChip('${inYear.length} Einheiten'),
                      AmpelChip('${fmtNum(minutes / 60)} Stunden'),
                      AmpelChip('${days.length} Reittage'),
                      AmpelChip('${byHorse.length} Pferde'),
                    ]),
                    const SizedBox(height: 12),
                    SectionCard(
                      title: 'Stunden je Monat',
                      child: _Bars({
                        for (var i = 0; i < 12; i++) _months[i]: byMonth[i],
                      }, unit: 'h', keepOrder: true),
                    ),
                    SectionCard(
                      title: 'Stunden je Pferd',
                      child: _Bars(byHorse, unit: 'h', max: 15),
                    ),
                    SectionCard(
                      title: 'Stunden je Art',
                      child: _Bars(byKind, unit: 'h', max: 15),
                    ),
                    SectionCard(
                      title: 'Pferdekosten $y',
                      child: cost.isEmpty
                          ? const Text('Keine Kosten erfasst.')
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _Bars(cost, unit: '€', max: 15),
                                const SizedBox(height: 6),
                                Text('Summe: ${fmtEuro(cost.values.fold<double>(0, (s, x) => s + x))}',
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                if (y >= 2024)
                                  Text('Ab 2024 zählen nur Buchungen, die einem Pferd zugeordnet sind.',
                                      style: TextStyle(color: AppColors.textDim, fontSize: 12)),
                              ],
                            ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  static const _months = ['Jan', 'Feb', 'Mär', 'Apr', 'Mai', 'Jun', 'Jul', 'Aug', 'Sep', 'Okt', 'Nov', 'Dez'];
}

/// Waagerechte Balken, nach Größe sortiert.
class _Bars extends StatelessWidget {
  const _Bars(this.values, {required this.unit, this.max = 0, this.keepOrder = false});
  final Map<String, double> values;
  final String unit;
  final int max; // 0 = alle
  final bool keepOrder;

  @override
  Widget build(BuildContext context) {
    var e = values.entries.where((x) => x.value > 0).toList();
    if (!keepOrder) e.sort((a, b) => b.value.compareTo(a.value));
    if (max > 0 && e.length > max) e = e.take(max).toList();
    if (e.isEmpty) return const Text('Keine Daten.');
    final top = e.map((x) => x.value).reduce((a, b) => a > b ? a : b);
    return Column(
      children: [
        for (final x in e)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(children: [
              SizedBox(width: 110, child: Text(x.key, overflow: TextOverflow.ellipsis)),
              Expanded(
                child: LayoutBuilder(
                  builder: (c, box) => Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      height: 14,
                      width: (box.maxWidth * x.value / top).clamp(2, box.maxWidth),
                      decoration: BoxDecoration(
                          color: AppColors.petrol, borderRadius: BorderRadius.circular(3)),
                    ),
                  ),
                ),
              ),
              SizedBox(
                  width: 72,
                  child: Text('${unit == '€' ? fmtNum(x.value) : fmtNum(x.value)} $unit',
                      textAlign: TextAlign.right)),
            ]),
          ),
      ],
    );
  }
}
