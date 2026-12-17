import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/changelog.dart';
import '../data/db.dart';
import '../data/sync.dart';
import '../ui/services.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'reiten/forms.dart';

/// Änderungsprotokoll: was wurde wann geändert (180 Tage), mit Wiederherstellen.
class ProtokollPage extends StatefulWidget {
  const ProtokollPage({super.key});

  @override
  State<ProtokollPage> createState() => _ProtokollPageState();
}

class _ProtokollPageState extends State<ProtokollPage> {
  String? table;
  final fmt = DateFormat('dd.MM.yyyy HH:mm', 'de_DE');

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    final log = ChangeLogService(repo);
    return Scaffold(
      appBar: AppBar(title: const Text('Änderungsprotokoll')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: DropdownButtonFormField<String?>(
              initialValue: table,
              decoration: const InputDecoration(labelText: 'Bereich'),
              items: [
                const DropdownMenuItem<String?>(value: null, child: Text('Alle Bereiche')),
                for (final e in SyncService.tableLabels.entries)
                  if (e.key != 'app_settings' && e.key != 'horse_photos' && e.key != 'booking_receipts') DropdownMenuItem<String?>(value: e.key, child: Text(e.value)),
              ],
              onChanged: (v) => setState(() => table = v),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Hier steht, was auf diesem Gerät angelegt, geändert oder gelöscht wurde. '
              'Einträge werden nach ${ChangeLogService.keepDays} Tagen entfernt. '
              'Mit „Zurücksetzen“ holen Sie den früheren Stand zurück.',
              style: TextStyle(color: AppColors.textDim),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<ChangeLogData>>(
              stream: log.watch(table: table),
              builder: (context, snap) {
                final list = snap.data ?? const <ChangeLogData>[];
                if (list.isEmpty) {
                  return const EmptyNote('Noch keine Änderungen protokolliert.');
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  itemCount: list.length,
                  itemBuilder: (c, i) => _Entry(e: list[i], log: log, fmt: fmt),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({required this.e, required this.log, required this.fmt});
  final ChangeLogData e;
  final ChangeLogService log;
  final DateFormat fmt;

  @override
  Widget build(BuildContext context) {
    final diff = ChangeLogService.diff(e);
    final subject = ChangeLogService.subject(e);
    final color = switch (e.action) {
      'neu' => AppColors.positive,
      'geloescht' => AppColors.redText,
      _ => AppColors.petrol,
    };
    return Card(
      color: AppColors.card,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        title: Text('${ChangeLogService.actionLabel(e.action)}: ${ChangeLogService.tableLabel(e.tbl)}',
            style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        subtitle: Text([
          fmt.format(DateTime.fromMillisecondsSinceEpoch(e.at)),
          if (subject.isNotEmpty) subject,
        ].join('  ·  ')),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Durch: ${log.who(e.byDevice)}', style: TextStyle(color: AppColors.textDim)),
          const SizedBox(height: 6),
          for (final d in diff.take(20))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: e.action == 'neu'
                  ? Text('${d.field}: ${d.after}')
                  : Text('${d.field}: ${d.before}  →  ${d.after}'),
            ),
          if (diff.isEmpty) const Text('Keine sichtbaren Feldänderungen.'),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.undo),
              label: Text(e.action == 'neu' ? 'Eintrag entfernen' : 'Zurücksetzen auf früheren Stand'),
              onPressed: () async {
                final ok = await confirm(
                  context,
                  e.action == 'neu'
                      ? 'Diesen angelegten Eintrag wieder entfernen?'
                      : 'Den Stand vor dieser Änderung wiederherstellen?',
                  ok: 'Ja',
                );
                if (!ok) return;
                await log.restore(e);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Zurückgesetzt.')));
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
