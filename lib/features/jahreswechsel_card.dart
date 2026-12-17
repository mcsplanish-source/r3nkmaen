import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/reiten_repo.dart';
import '../logic/reports.dart';
import '../ui/services.dart';
import '../ui/shell.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'auswertungen/auswertungen_page.dart';

/// Startseite: Im Dezember und Januar erinnert die Karte an die Checkliste zum Jahreswechsel.
class JahreswechselCard extends StatefulWidget {
  const JahreswechselCard({super.key});
  @override
  State<JahreswechselCard> createState() => _JahreswechselCardState();
}

class _JahreswechselCardState extends State<JahreswechselCard> {
  bool? hidden;
  int? year;

  bool started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (started) return;
    started = true;
    year = jahreswechselJahr(DateTime.now());
    if (year == null) return;
    final repo = Services.of(context).repo;
    repo.localValue('jw-karte-aus-$year').then((v) {
      if (mounted) setState(() => hidden = v == '1');
    });
  }

  @override
  Widget build(BuildContext context) {
    final y = year;
    if (y == null || hidden != false) return const SizedBox.shrink();
    final repo = Services.of(context).repo;
    return StreamBuilder<List<Entry>>(
      stream: repo.watchEntries('jwcheck'),
      builder: (context, snap) {
        final n = yearChangeTargets.length;
        var done = 0;
        for (final e in snap.data ?? const <Entry>[]) {
          if (e.id.startsWith('jw-$y-') && (jsonDecode(e.data) as Map)['done'] == true) done++;
        }
        if (done >= n) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: SectionCard(
            title: 'Jahreswechsel $y → ${y + 1}',
            accent: AppColors.yellowText,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('$done von $n Punkten der Checkliste erledigt.'),
              const SizedBox(height: 8),
              Wrap(spacing: 8, children: [
                FilledButton.icon(
                  icon: const Icon(Icons.checklist),
                  label: const Text('Checkliste öffnen'),
                  onPressed: () {
                    AuswertungenPage.startTab = 4;
                    AuswertungenPage.startYear = y;
                    Shell.navigate?.call(9);
                  },
                ),
                TextButton(
                  onPressed: () async {
                    await repo.setLocalValue('jw-karte-aus-$y', '1');
                    if (mounted) setState(() => hidden = true);
                  },
                  child: const Text('Ausblenden'),
                ),
              ]),
            ]),
          ),
        );
      },
    );
  }
}
