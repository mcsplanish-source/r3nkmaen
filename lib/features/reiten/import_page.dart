import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../../import/reittagebuch_import.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import 'forms.dart';

/// Excel-Reittagebuch einlesen. Vorher wird automatisch gesichert.
class ReitenImportPage extends StatefulWidget {
  const ReitenImportPage({super.key});
  @override
  State<ReitenImportPage> createState() => _ReitenImportPageState();
}

class _ReitenImportPageState extends State<ReitenImportPage> {
  bool busy = false;
  String? error;
  ImportReport? report = ReittagebuchImporter.lastReport;

  Future<void> _run() async {
    final s = Services.of(context);
    final picked = await FilePicker.pickFile(
        dialogTitle: 'Reittagebuch (Excel) auswählen', allowedExtensions: const ['xlsx'], type: FileType.custom);
    final path = picked?.path;
    if (path == null) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await s.backup.create('vor-import');
      final bytes = await File(path).readAsBytes();
      final r = await ReittagebuchImporter.run(s.repo, bytes, p.basenameWithoutExtension(path));
      if (mounted) setState(() => report = r);
    } catch (e) {
      if (mounted) setState(() => error = 'Die Datei konnte nicht gelesen werden: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = report;
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        SectionCard(
          title: 'Reittagebuch aus Excel übernehmen',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Wählen Sie die Datei „Reittagebuch_2026_v1.7.xlsx“ (oder neuer). '
                  'Vor dem Einlesen wird automatisch eine Sicherung angelegt. '
                  'Sie können die Datei später erneut einlesen: Bereits übernommene Zeilen '
                  'werden erkannt und nicht doppelt angelegt, Änderungen im Programm bleiben erhalten.'),
              const SizedBox(height: 12),
              FilledButton.icon(
                  onPressed: busy ? null : _run,
                  icon: busy
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.upload_file),
                  label: Text(busy ? 'Wird eingelesen …' : 'Excel-Datei wählen')),
              if (error != null)
                Padding(padding: const EdgeInsets.only(top: 8), child: AmpelChip(error!, level: 3)),
            ],
          ),
        ),
        if (r != null) ...[
          SectionCard(
            title: 'Ergebnis',
            child: Table(
              columnWidths: const {0: FlexColumnWidth(3), 1: FlexColumnWidth(), 2: FlexColumnWidth(), 3: FlexColumnWidth()},
              children: [
                const TableRow(children: [
                  Text('Bereich', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('gefunden', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.right),
                  Text('neu', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.right),
                  Text('schon da', style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.right),
                ]),
                for (final l in r.lines)
                  TableRow(children: [
                    Text(l.label),
                    Text('${l.found}', textAlign: TextAlign.right),
                    Text('${l.added}', textAlign: TextAlign.right),
                    Text('${l.existing}', textAlign: TextAlign.right),
                  ]),
              ],
            ),
          ),
          SectionCard(
            title: 'Vergleich Excel gegen Programm',
            accent: r.allSame ? AppColors.petrol : AppColors.redText,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AmpelChip(r.allSame ? 'Alle Zahlen stimmen überein' : 'Es gibt Abweichungen', level: r.allSame ? 0 : 3),
                const SizedBox(height: 8),
                const Text('Je Jahr', style: TextStyle(fontWeight: FontWeight.bold)),
                _compare(r.compareByYear),
                const SizedBox(height: 8),
                const Text('Je Pferd', style: TextStyle(fontWeight: FontWeight.bold)),
                _compare(r.compareByHorse),
              ],
            ),
          ),
          if (r.problems.isNotEmpty)
            SectionCard(
              title: 'Hinweise (${r.problems.length})',
              accent: AppColors.orangeText,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (final x in r.problems.take(60)) Text('• $x')],
              ),
            ),
        ],
      ],
    );
  }

  Widget _compare(List<CompareRow> rows) {
    return Table(
      columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(), 2: FlexColumnWidth(), 3: FlexColumnWidth(), 4: FlexColumnWidth()},
      children: [
        const TableRow(children: [
          Text(''),
          Text('Excel Einh.', textAlign: TextAlign.right, style: TextStyle(fontSize: 11)),
          Text('Excel Std.', textAlign: TextAlign.right, style: TextStyle(fontSize: 11)),
          Text('App Einh.', textAlign: TextAlign.right, style: TextStyle(fontSize: 11)),
          Text('App Std.', textAlign: TextAlign.right, style: TextStyle(fontSize: 11)),
        ]),
        for (final c in rows)
          TableRow(
            decoration: BoxDecoration(color: c.same ? null : AppColors.red),
            children: [
              Text(c.label, overflow: TextOverflow.ellipsis),
              Text('${c.excelCount}', textAlign: TextAlign.right),
              Text(fmtNum(c.excelHours), textAlign: TextAlign.right),
              Text('${c.appCount}', textAlign: TextAlign.right),
              Text(fmtNum(c.appHours), textAlign: TextAlign.right),
            ],
          ),
      ],
    );
  }
}
