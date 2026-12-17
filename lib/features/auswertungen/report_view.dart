import 'package:material_ui/material_ui.dart';

import '../../export/report_doc.dart';
import '../../export/save.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';

/// Vorschau einer Auswertung auf dem Bildschirm.
class ReportView extends StatelessWidget {
  const ReportView(this.doc, {super.key, this.skipHeadingPrefix});
  final ReportDoc doc;

  /// Blöcke, deren Überschrift so beginnt, werden nicht gezeigt (z. B. eine eigene Checkliste).
  final String? skipHeadingPrefix;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(doc.title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.text)),
      if (doc.subtitle != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(doc.subtitle!, style: TextStyle(color: AppColors.text))),
      for (final b in doc.blocks)
        if (skipHeadingPrefix == null || !(b.heading ?? '').startsWith(skipHeadingPrefix!))
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (b.heading != null)
                Padding(padding: const EdgeInsets.only(top: 6, bottom: 4), child: Text(b.heading!, style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.text))),
              for (final l in b.lines) Text(l, style: TextStyle(fontSize: 12, color: AppColors.textDim)),
              if (b.table != null) _tableView(b.table!),
            ]),
          ),
    ]);
  }

  Widget _tableView(ReportTable t) {
    final fs = t.dense ? 10.0 : 12.0;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: t.dense ? 8 : 14,
        horizontalMargin: t.dense ? 6 : 12,
        headingRowHeight: 32,
        dataRowMinHeight: t.dense ? 22 : 28,
        dataRowMaxHeight: t.dense ? 24 : 34,
        headingTextStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: fs, color: AppColors.text),
        dataTextStyle: TextStyle(fontSize: fs, color: AppColors.text),
        columns: [
          for (var c = 0; c < t.columns.length; c++) DataColumn(label: Text(t.columns[c]), numeric: t.rightAligned.contains(c)),
        ],
        rows: [
          for (var i = 0; i < t.rows.length; i++)
            DataRow(
              cells: [
                for (var c = 0; c < t.rows[i].length; c++)
                  DataCell(Container(
                    color: t.fills?[i][c] == null ? null : Color(t.fills![i][c]!),
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    alignment: t.rightAligned.contains(c) ? Alignment.centerRight : Alignment.centerLeft,
                    child: Text(t.rows[i][c],
                        style: TextStyle(
                          // Farbige Felder sind hell: dort immer dunkle Schrift, auch im dunklen Schema.
                          color: t.fills?[i][c] == null ? AppColors.text : const Color(0xFF1E2A33),
                          fontWeight: t.boldLast && i == t.rows.length - 1 ? FontWeight.bold : null,
                        )),
                  )),
              ],
            ),
        ],
      ),
    );
  }
}

/// Knöpfe „PDF“ und „Excel“.
class ExportBar extends StatefulWidget {
  const ExportBar(this.doc, {super.key});
  final ReportDoc doc;
  @override
  State<ExportBar> createState() => _ExportBarState();
}

class _ExportBarState extends State<ExportBar> {
  bool busy = false;

  Future<void> _go(ExportFormat f) async {
    setState(() => busy = true);
    try {
      final path = await exportDoc(widget.doc, f);
      if (mounted && path != null) toast(context, 'Gespeichert: $path');
    } catch (e) {
      if (mounted) toast(context, 'Die Datei konnte nicht gespeichert werden: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 10, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
      FilledButton.icon(
          onPressed: busy ? null : () => _go(ExportFormat.pdf), icon: const Icon(Icons.picture_as_pdf), label: const Text('PDF speichern')),
      OutlinedButton.icon(
          onPressed: busy ? null : () => _go(ExportFormat.excel), icon: const Icon(Icons.table_chart_outlined), label: const Text('Excel speichern')),
      if (busy) const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
    ]);
  }
}

/// Auswahl von Monat und Jahr.
class MonthYearBar extends StatelessWidget {
  const MonthYearBar({super.key, required this.year, this.month, required this.onChanged, this.years});
  final int year;
  final int? month;
  final void Function(int year, int? month) onChanged;
  final List<int>? years;

  static const _names = [
    'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember'
  ];

  @override
  Widget build(BuildContext context) {
    final ys = years ?? [for (var i = 2020; i <= 2035; i++) i];
    return Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
      if (month != null)
        PassendeBreite(
          minWidth: 130,
          child: DropdownButtonFormField<int>(
            key: ValueKey('rm$month'),
            isExpanded: true,
            initialValue: month,
            decoration: const InputDecoration(isDense: true),
            items: [for (var i = 1; i <= 12; i++) DropdownMenuItem(value: i, child: Text(_names[i - 1]))],
            onChanged: (v) => onChanged(year, v ?? month),
          ),
        ),
      PassendeBreite(
        minWidth: 92,
        child: DropdownButtonFormField<int>(
          key: ValueKey('ry$year'),
          isExpanded: true,
          initialValue: ys.contains(year) ? year : null,
          decoration: const InputDecoration(isDense: true),
          items: [for (final i in ys) DropdownMenuItem(value: i, child: Text('$i'))],
          onChanged: (v) => onChanged(v ?? year, month),
        ),
      ),
    ]);
  }
}

class Hint extends StatelessWidget {
  const Hint(this.text, {super.key, this.level = 1});
  final String text;
  final int level;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: AmpelChip(text, level: level));
}

Color get reportAccent => AppColors.petrol;
