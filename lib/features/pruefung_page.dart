import 'package:material_ui/material_ui.dart';

import '../data/checks.dart';
import '../data/db.dart';
import '../data/plausi_repo.dart';
import '../ui/services.dart';
import '../ui/shell.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'entry_open.dart';

/// Plausibilitätsprüfung über alle Rubriken (verändert nichts, außer auf Wunsch am Eintrag).
class PruefungPage extends StatefulWidget {
  const PruefungPage({super.key});

  @override
  State<PruefungPage> createState() => _PruefungPageState();
}

class _PruefungPageState extends State<PruefungPage> {
  Future<List<Finding>>? _future;
  List<Entry> hidden = const [];

  Future<List<Finding>> _load() async {
    final repo = Services.of(context).repo;
    final rows = await repo.watchDismissed().first;
    hidden = rows.where((e) => !(PlausiRepo.keysOf([e]).any((k) => k.startsWith('fin|')))).toList();
    return DataChecks(repo.db).run(dismissed: PlausiRepo.keysOf(rows));
  }

  void _run() => setState(() => _future = _load());

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= _load();
  }

  Future<void> _open(Finding f) async {
    final ok = f.table != null && f.rowId != null && await openEntry(context, f.table!, f.rowId!);
    if (!mounted) return;
    if (ok) {
      _run(); // nach dem Ändern neu prüfen
    } else if (f.table != null && f.rowId != null) {
      toast(context, 'Diesen Eintrag gibt es nicht mehr.');
      _run();
    } else {
      Navigator.of(context).popUntil((r) => r.isFirst);
      Shell.navigate?.call(f.dest);
    }
  }

  Future<void> _dismiss(Finding f) async {
    final repo = Services.of(context).repo;
    await repo.dismissFinding(f.key, '${f.check}: ${f.text}');
    if (!mounted) return;
    _run();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: const Text('Als „Kein Plausifehler“ gemerkt.'),
        action: SnackBarAction(
          label: 'Rückgängig',
          onPressed: () async {
            await repo.restoreFinding(PlausiRepo.idOf(f.key));
            if (mounted) _run();
          },
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Datenprüfung')),
      body: FutureBuilder<List<Finding>>(
        future: _future,
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('Die Prüfung ist fehlgeschlagen: ${snap.error}'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final list = snap.data!;
          final byCheck = <String, List<Finding>>{};
          for (final f in list) {
            byCheck.putIfAbsent(f.check, () => []).add(f);
          }
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              SectionCard(
                title: list.isEmpty ? 'Alles in Ordnung' : '${list.length} Auffälligkeiten',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(list.isEmpty
                        ? 'Es wurden keine Unstimmigkeiten gefunden.'
                        : 'Das sind Hinweise, keine Fehlermeldungen: Manches ist gewollt. '
                            'Tippen Sie einen Befund an, um den Eintrag zu ändern. Mit dem Symbol rechts '
                            'stufen Sie ihn als „Kein Plausifehler“ ein; er wird dann nicht mehr gemeldet.'),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.refresh),
                      label: const Text('Erneut prüfen'),
                      onPressed: _run,
                    ),
                  ],
                ),
              ),
              for (final e in byCheck.entries) ...[
                const SizedBox(height: 12),
                SectionCard(
                  title: '${e.key} (${e.value.length})',
                  accent: e.value.first.level == 2 ? AppColors.redText : AppColors.petrol,
                  child: Column(
                    children: [
                      for (final f in e.value.take(50))
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            f.level == 2 ? Icons.error_outline : Icons.info_outline,
                            color: f.level == 2 ? AppColors.redText : AppColors.yellowText,
                          ),
                          title: Text(f.text),
                          subtitle: f.table != null ? Text('Antippen zum Ändern', style: TextStyle(color: AppColors.textDim, fontSize: 11)) : null,
                          trailing: f.table == null
                              ? const Icon(Icons.chevron_right)
                              : IconButton(
                                  tooltip: 'Kein Plausifehler',
                                  icon: const Icon(Icons.visibility_off_outlined),
                                  onPressed: () => _dismiss(f),
                                ),
                          onTap: () => _open(f),
                        ),
                      if (e.value.length > 50)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text('… und ${e.value.length - 50} weitere',
                              style: TextStyle(color: AppColors.textDim)),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              HiddenFindings(rows: hidden, onChanged: _run),
              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }
}

/// Liste der als „Kein Plausifehler“ gemerkten Befunde, mit Wiederzulassen.
class HiddenFindings extends StatelessWidget {
  const HiddenFindings({super.key, required this.rows, required this.onChanged});
  final List<Entry> rows;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();
    final repo = Services.of(context).repo;
    return Card(
      color: AppColors.card,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        title: Text('Als „Kein Plausifehler“ gemerkt (${rows.length})'),
        children: [
          for (final e in rows)
            ListTile(
              dense: true,
              title: Text(e.title),
              trailing: TextButton(
                onPressed: () async {
                  await repo.restoreFinding(e.id);
                  onChanged();
                },
                child: const Text('Wieder prüfen'),
              ),
            ),
        ],
      ),
    );
  }
}
