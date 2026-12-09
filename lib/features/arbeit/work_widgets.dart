import 'package:material_ui/material_ui.dart';

import '../../ui/theme.dart';
import '../reiten/forms.dart';

/// Kleiner Dialog mit mehreren Textfeldern; liefert die getrimmten Texte oder null.
Future<List<String>?> askFields(BuildContext context, String title, List<(String, String)> fields, {String? hint}) async {
  final cs = [for (final f in fields) TextEditingController(text: f.$2)];
  final r = await showDialog<List<String>>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (hint != null) Text(hint, style: TextStyle(color: AppColors.textDim, fontSize: 12)),
            for (var i = 0; i < fields.length; i++)
              Padding(padding: const EdgeInsets.only(top: 10), child: TextBox(cs[i], fields[i].$1)),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
        FilledButton(onPressed: () => Navigator.pop(c, [for (final x in cs) x.text.trim()]), child: const Text('Speichern')),
      ],
    ),
  );
  for (final c in cs) {
    c.dispose();
  }
  return r;
}

/// Tabelle, die bei schmalem Bildschirm seitlich scrollt.
class WorkTable extends StatelessWidget {
  const WorkTable({super.key, required this.columns, required this.rows, this.boldLast = false});
  final List<String> columns;
  final List<List<String>> rows;
  final bool boldLast;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 14,
        headingRowHeight: 36,
        dataRowMinHeight: 30,
        dataRowMaxHeight: 34,
        headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        dataTextStyle: TextStyle(fontSize: 12, color: AppColors.text),
        columns: [for (final c in columns) DataColumn(label: Text(c))],
        rows: [
          for (var i = 0; i < rows.length; i++)
            DataRow(
              color: boldLast && i == rows.length - 1 ? WidgetStatePropertyAll(AppColors.creamDark) : null,
              cells: [
                for (final c in rows[i])
                  DataCell(Text(c,
                      style: boldLast && i == rows.length - 1 ? const TextStyle(fontWeight: FontWeight.bold) : null)),
              ],
            ),
        ],
      ),
    );
  }
}

class YearPick extends StatelessWidget {
  const YearPick({super.key, required this.year, required this.onChanged});
  final int year;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      IconButton(
          tooltip: 'Vorjahr',
          icon: const Icon(Icons.chevron_left),
          onPressed: year > 2026 ? () => onChanged(year - 1) : null),
      Text('$year', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      IconButton(
          tooltip: 'Nächstes Jahr',
          icon: const Icon(Icons.chevron_right),
          onPressed: year < 2035 ? () => onChanged(year + 1) : null),
    ]);
  }
}
