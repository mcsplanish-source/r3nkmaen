import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../import/haushalt_import.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../tasks_page.dart';
import 'car_page.dart';
import 'med_page.dart';

/// Bereich Haushalt: PKW, Arzt & Versicherung, Aufgaben.
/// Die Excel-Übernahme (HaushaltImportPage) steht seit 2.53.0 unter Einstellungen → Datenübernahme.
class HaushaltPage extends StatelessWidget {
  const HaushaltPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Material(
            color: AppColors.card,
            child: const TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: [
                Tab(text: 'PKW'),
                Tab(text: 'Arzt & Versicherung'),
                Tab(text: 'Aufgaben'),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(
              physics: NeverScrollableScrollPhysics(),
              children: [CarPage(), MedPage(), TasksPage()],
            ),
          ),
        ],
      ),
    );
  }
}

class HaushaltImportPage extends StatefulWidget {
  const HaushaltImportPage({super.key});
  @override
  State<HaushaltImportPage> createState() => _HaushaltImportPageState();
}

class _HaushaltImportPageState extends State<HaushaltImportPage> {
  bool busy = false;
  String? error;
  HaushaltReport? report;

  Future<void> _run() async {
    final s = Services.of(context);
    final picked = await FilePicker.pickFile(
        dialogTitle: 'Haushalt-Excel (Haushalt 2026 NEU) auswählen', allowedExtensions: const ['xlsx'], type: FileType.custom);
    final path = picked?.path;
    if (path == null) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await s.backup.create('vor-haushalt-import');
      final r = await HaushaltImporter.run(s.repo, await File(path).readAsBytes());
      if (mounted) setState(() => report = r);
    } on FormatException catch (e) {
      if (mounted) setState(() => error = e.message);
    } catch (e) {
      if (mounted) setState(() => error = 'Die Datei konnte nicht gelesen werden: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = report;
    return ListView(padding: const EdgeInsets.all(12), children: [
      SectionCard(
        title: 'Haushalt-Excel einlesen',
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Liest aus „Haushalt 2026 NEU“ die Blätter PKW (Fahrzeug, Kosten, Kilometerstände), '
              '„Arzt & Vers.“ (Rechnungen) und „Aufgaben“ ein. Was schon übernommen ist, wird nicht doppelt '
              'angelegt und nicht überschrieben. Vorher wird automatisch gesichert.'),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: busy ? null : _run,
            icon: busy
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.upload_file),
            label: Text(busy ? 'Wird eingelesen …' : 'Excel-Datei wählen'),
          ),
          if (error != null) Padding(padding: const EdgeInsets.only(top: 8), child: AmpelChip(error!, level: 3)),
        ]),
      ),
      if (r != null) ...[
        SectionCard(
          title: 'Ergebnis',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${r.vehicles} Fahrzeuge, ${r.carItems} Kosten- und Kilometerzeilen, ${r.bills} Arztrechnungen '
                'und ${r.tasks} Aufgaben neu übernommen.'),
            if (r.skipped > 0) Text('${r.skipped} Zeilen waren schon vorhanden und blieben unberührt.'),
          ]),
        ),
        if (r.problems.isNotEmpty)
          SectionCard(
            title: 'Hinweise (${r.problems.length})',
            accent: AppColors.orangeText,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final x in r.problems) Text('• $x'),
              const SizedBox(height: 6),
              Text('Bitte die genannten Einträge im Programm von Hand korrigieren.', style: TextStyle(color: AppColors.textDim)),
            ]),
          ),
      ],
      const SizedBox(height: 40),
    ]);
  }
}
