import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../import/sport_import.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import 'leistungen_page.dart';
import 'sport_lists.dart';
import 'sport_overview.dart';
import 'sportjahr_page.dart';
import 'vergleich_page.dart';

/// Bereich Sport: Übersicht, Jahr, Vergleich, Leistungen, Laufen, Kraft, Anderer Sport.
/// Die Excel-Übernahme steht seit 2.53.0 unter Einstellungen → Datenübernahme.
class SportPage extends StatelessWidget {
  const SportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 7,
      child: Column(
        children: [
          Material(
            color: AppColors.card,
            child: const TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: [
                Tab(text: 'Übersicht'),
                Tab(text: 'Jahr'),
                Tab(text: 'Vergleich'),
                Tab(text: 'Leistungen'),
                Tab(text: 'Laufen'),
                Tab(text: 'Kraft'),
                Tab(text: 'Anderer Sport'),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(
              physics: NeverScrollableScrollPhysics(),
              children: [SportOverviewTab(), SportJahrTab(), SportVergleichTab(), LeistungenTab(), RunsTab(), KraftTab(), OtherSportTab()],
            ),
          ),
        ],
      ),
    );
  }
}

class SportImportPage extends StatefulWidget {
  const SportImportPage({super.key});
  @override
  State<SportImportPage> createState() => _SportImportPageState();
}

class _SportImportPageState extends State<SportImportPage> {
  bool busy = false;
  String? error;
  SportReport? report;

  Future<void> _run() async {
    final s = Services.of(context);
    final picked = await FilePicker.pickFile(
        dialogTitle: 'Haushalt-Excel oder Laufliste auswählen', allowedExtensions: const ['xlsx'], type: FileType.custom);
    final path = picked?.path;
    if (path == null) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await s.backup.create('vor-sport-import');
      final r = await SportImporter.run(s.repo, await File(path).readAsBytes());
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
        title: 'Sport aus Excel einlesen',
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Liest aus „Haushalt 2026 NEU“ die Blätter Lauftraining, Krafttraining und Anderer Sport ein. '
              'Reiteinheiten kommen aus dem Reittagebuch. Was schon übernommen ist, wird nicht doppelt angelegt und nicht '
              'überschrieben. Vorher wird automatisch gesichert.'),
          const SizedBox(height: 6),
          const Text('Auch die Laufliste der Jahre davor (Blatt „Laufen“) lässt sich hier einlesen. Der Lauftyp ergibt sich aus '
              'der Bemerkung (z. B. Intervall, Regeneration, Zone 2, zügig), sonst gilt Dauerlauf. Die Bemerkung bleibt als Notiz erhalten.'),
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
            Text('${r.runs} Läufe, ${r.sets} Kraftsätze und ${r.others} Einträge Anderer Sport neu übernommen.'),
            if (r.skipped > 0) Text('${r.skipped} Zeilen waren schon vorhanden und blieben unberührt.'),
            if (r.runKinds.isNotEmpty)
              Text('Läufe aus der Laufliste nach Lauftyp: '
                  '${(r.runKinds.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).map((e) => '${e.key} ${e.value}').join(', ')}.'),
          ]),
        ),
        if (r.problems.isNotEmpty)
          SectionCard(
            title: 'Hinweise (${r.problems.length})',
            accent: AppColors.orangeText,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final x in r.problems.take(30)) Text('• $x'),
              if (r.problems.length > 30) Text('… und ${r.problems.length - 30} weitere'),
            ]),
          ),
      ],
      const SizedBox(height: 40),
    ]);
  }
}
