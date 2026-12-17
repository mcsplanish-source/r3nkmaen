import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/repo.dart';
import '../../logic/finance.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';

String fmtEur(num v, {bool sign = false}) {
  final neg = v < 0;
  final s = v.abs().toStringAsFixed(2);
  final parts = s.split('.');
  final intPart = parts[0].replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.');
  return '${neg ? '−' : (sign ? '+' : '')}$intPart,${parts[1]} €';
}

String fmtPct(double? v) => v == null ? '–' : '${(v * 100).toStringAsFixed(1).replaceAll('.', ',')} %';

const monthNames = [
  'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August',
  'September', 'Oktober', 'November', 'Dezember'
];

/// Auswahl für Filter: „alle“ oder ein Wert.
class FilterDrop<T> extends StatelessWidget {
  const FilterDrop({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.show,
    this.width = 150,
  });
  final String label;
  final T? value;
  final List<T> items;
  final ValueChanged<T?> onChanged;
  final String Function(T) show;
  final double width;

  @override
  Widget build(BuildContext context) {
    return PassendeBreite(
      minWidth: width,
      // Kurze Einträge (Jahre, Monate, Arten) immer ganz zeigen; bei langen Namen wächst das Feld nur
      // mit der Schriftgröße mit und kürzt wie bisher mit „…“.
      maxWidth: items.every((i) => show(i).length <= 14) ? double.infinity : width,
      child: DropdownButtonFormField<T>(
        key: ValueKey('$label$value'),
        initialValue: items.contains(value) ? value : null,
        isExpanded: true,
        decoration: InputDecoration(labelText: label, isDense: true),
        items: [
          DropdownMenuItem<T>(value: null, child: const Text('alle')),
          for (final i in items) DropdownMenuItem(value: i, child: Text(show(i), overflow: TextOverflow.ellipsis)),
        ],
        onChanged: onChanged,
      ),
    );
  }
}

/// Kennzahl-Kachel.
class KpiTile extends StatelessWidget {
  const KpiTile(this.label, this.value, {super.key, this.color, this.sub});
  final String label;
  final String value;
  final Color? color;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: AppColors.textDim, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          if (sub != null) Text(sub!, style: TextStyle(color: AppColors.textDim, fontSize: 11)),
        ],
      ),
    );
  }
}

/// Zeile mit Balken: Kategorie, Betrag, Anteil.
class BarRow extends StatelessWidget {
  const BarRow({super.key, required this.label, required this.value, required this.share, this.sub, this.onTap, this.color});
  final String label;
  final String value;
  final double share; // 0..1 Anteil der Gesamtsumme
  final double? sub;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text(label, overflow: TextOverflow.ellipsis)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
              SizedBox(width: 56, child: Text(fmtPct(share), textAlign: TextAlign.right, style: TextStyle(color: AppColors.textDim, fontSize: 12))),
            ]),
            const SizedBox(height: 2),
            LayoutBuilder(
              builder: (c, box) => Container(
                height: 6,
                width: (box.maxWidth * share.clamp(0.0, 1.0)).clamp(2.0, box.maxWidth),
                decoration: BoxDecoration(color: color ?? AppColors.petrol, borderRadius: BorderRadius.circular(3)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Farbe und Vorzeichen eines Betrags.
({Color color, String text}) amountStyle(Booking b) {
  switch (b.kind) {
    case kindIncome:
      return (color: AppColors.positive, text: fmtEur(b.amount, sign: true));
    case kindTransfer:
      return (color: AppColors.inputText, text: fmtEur(b.amount));
    default:
      return (color: AppColors.redText, text: fmtEur(-b.amount));
  }
}

/// Schalter „Geplante Buchungen mitrechnen“. Steht auf der Übersicht und unter Konten;
/// beide lesen und schreiben dieselbe Einstellung und sind damit immer gleich gestellt.
class PlannedSwitchCard extends StatelessWidget {
  const PlannedSwitchCard({super.key, required this.repo});
  final Repo repo;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SwitchListTile(
        title: const Text('Geplante Buchungen mitrechnen'),
        subtitle: const Text(
            'Aus: Buchungen mit Datum nach heute zählen erst, wenn sie fällig sind. An: sie zählen schon jetzt in Salden, Auswertung und Budget. '
            'Gilt für Übersicht und Konten gemeinsam.'),
        value: FinRules.includePlanned,
        onChanged: (v) => repo.setSetting(FinRules.kPlanned, v ? '1' : '0'),
      ),
    );
  }
}
