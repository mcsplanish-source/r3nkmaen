import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/work_repo.dart';
import '../../import/work_import.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import 'calendar_tab.dart';
import 'leave_tab.dart';
import 'report_tab.dart';
import 'settings_tab.dart';
import 'today_tab.dart';

/// Bereich Arbeit: Heute, Kalender, Urlaub & Konten, Auswertung, Dienste & Einstellungen.
/// Die Excel-Übernahme (WorkImportPage) steht seit 2.53.0 unter Einstellungen → Datenübernahme.
class ArbeitPage extends StatefulWidget {
  const ArbeitPage({super.key});
  @override
  State<ArbeitPage> createState() => _ArbeitPageState();
}

class _ArbeitPageState extends State<ArbeitPage> {
  bool _seeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_seeded) {
      _seeded = true;
      final repo = Services.of(context).repo;
      repo.seedWork().then((_) => repo.ensureWorkDefaults()).catchError((_) {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Column(
        children: [
          Material(
            color: AppColors.card,
            child: const TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: [
                Tab(text: 'Heute'),
                Tab(text: 'Kalender'),
                Tab(text: 'Urlaub & Konten'),
                Tab(text: 'Auswertung'),
                Tab(text: 'Dienste & Einstellungen'),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(
              physics: NeverScrollableScrollPhysics(),
              children: [WorkTodayTab(), WorkCalendarTab(), WorkLeaveTab(), WorkReportTab(), WorkSettingsTab()],
            ),
          ),
        ],
      ),
    );
  }
}

class WorkImportPage extends StatefulWidget {
  const WorkImportPage({super.key});
  @override
  State<WorkImportPage> createState() => _WorkImportPageState();
}

class _WorkImportPageState extends State<WorkImportPage> {
  bool busy = false;
  String? error;
  WorkReport? report;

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
      await s.backup.create('vor-arbeit-import');
      final r = await WorkImporter.run(s.repo, await File(path).readAsBytes());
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
        title: 'Arbeit aus Excel einlesen',
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Liest aus „Haushalt 2026 NEU“ die Blätter Einstellungen, Dienste, Urlaubskonto, Feiertage und den Kalender '
              '(Dienständerungen, geplanter Urlaub, abweichende Stunden, Bemerkungen) ein. Was schon übernommen ist, wird nicht '
              'doppelt angelegt und nicht überschrieben. Vorher wird automatisch gesichert.'),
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
          title: 'Ergebnis${r.year == null ? '' : ' (Jahr ${r.year})'}',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${r.days} Kalendertage, ${r.dienste} Dienstarten, ${r.transfers} Zuführungen und ${r.free} freie Tage/Ferien neu übernommen.'),
            if (r.skipped > 0) Text('${r.skipped} Einträge waren schon vorhanden und blieben unberührt.'),
          ]),
        ),
        if (r.problems.isNotEmpty)
          SectionCard(
            title: 'Hinweise (${r.problems.length})',
            accent: AppColors.orangeText,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final x in r.problems) Text('• $x'),
            ]),
          ),
      ],
      const SizedBox(height: 40),
    ]);
  }
}
