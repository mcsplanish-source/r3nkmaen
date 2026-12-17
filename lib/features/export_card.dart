import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../export/data_export.dart';
import '../export/xlsx_sheets.dart';
import '../ui/services.dart';
import '../ui/widgets.dart';

/// Einstellungen: alle Daten als Excel-Datei ausgeben (Buchungen im Money-Manager-Layout).
class ExportCard extends StatefulWidget {
  const ExportCard({super.key});

  @override
  State<ExportCard> createState() => _ExportCardState();
}

class _ExportCardState extends State<ExportCard> {
  int? year; // null = alle Jahre
  bool busy = false;

  Future<void> _export() async {
    final s = Services.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => busy = true);
    try {
      final sheets = await buildDataSheets(s.repo, year: year);
      final bytes = buildWorkbook(sheets);
      final name = year == null ? 'R3nkMaen-Daten' : 'R3nkMaen-Daten-$year';
      final uri = await FilePicker.saveFile(
        dialogTitle: 'Excel-Datei speichern',
        fileName: '$name.xlsx',
        bytes: bytes,
        mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
      if (uri != null) {
        messenger.showSnackBar(SnackBar(
            content: Text('Gespeichert: ${uri.scheme == 'file' ? uri.toFilePath() : '$name.xlsx'}')));
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Export fehlgeschlagen: $e')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final thisYear = DateTime.now().year;
    return SectionCard(
      title: 'Daten exportieren',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Alle Daten als Excel-Datei: Das Blatt „Buchungen“ hat genau den Aufbau des '
              'Money-Manager-Exports, dazu kommen Konten, Sparziele, Reiten (mit Gesundheit, Gewicht, Übungen), Sport, Arbeit, '
              'Notizen, Aufgaben, PKW, Arzt & Versicherung, Termine, Auswahllisten und alle übrigen Einträge. '
              'Achtung: Die Datei ist nicht verschlüsselt. Bewahren Sie sie sicher auf.'),
          const SizedBox(height: 10),
          DropdownButtonFormField<int?>(
            initialValue: year,
            decoration: const InputDecoration(labelText: 'Zeitraum'),
            items: [
              const DropdownMenuItem(value: null, child: Text('Alle Jahre')),
              for (var y = thisYear; y >= thisYear - 8; y--) DropdownMenuItem(value: y, child: Text('$y')),
            ],
            onChanged: (v) => setState(() => year = v),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.table_view),
              label: Text(busy ? 'Einen Moment …' : 'Alle Daten als Excel exportieren'),
              onPressed: busy ? null : _export,
            ),
          ),
        ],
      ),
    );
  }
}
