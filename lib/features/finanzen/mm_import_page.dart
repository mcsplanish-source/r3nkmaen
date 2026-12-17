import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/finance_repo.dart';
import '../../data/reiten_repo.dart';
import '../../import/mm_import.dart';
import '../../import/settings_import.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../reiten/forms.dart';
import 'fin_widgets.dart';
import '../../ui/rueckgaengig.dart';

/// Money-Manager-Export einlesen und Pferd-Zuordnung pflegen.
class FinImportPage extends StatefulWidget {
  const FinImportPage({super.key});
  @override
  State<FinImportPage> createState() => _FinImportPageState();
}

class _FinImportPageState extends State<FinImportPage> {
  bool busy = false;
  String? error;
  MmReport? report = MoneyManagerImporter.lastReport;

  Future<void> _run() async {
    final s = Services.of(context);
    final picked = await FilePicker.pickFile(
        dialogTitle: 'Money-Manager-Export (Excel) auswählen', allowedExtensions: const ['xlsx'], type: FileType.custom);
    final path = picked?.path;
    if (path == null) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await s.backup.create('vor-mm-import');
      final r = await MoneyManagerImporter.run(s.repo, await File(path).readAsBytes());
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
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        SectionCard(
          title: 'Money-Manager-Export einlesen',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Wählen Sie den Excel-Export aus Money Manager (am besten den gesamten Zeitraum). '
                  'Der Export hat keine Buchungs-ID: Das Programm vergleicht die Buchungen im Zeitraum der Datei '
                  'mit den bisherigen. Unveränderte bleiben, neue kommen dazu, fehlende werden gelöscht. '
                  'Pferd-Zuordnung und „einmalig“ bleiben erhalten. Vorher wird automatisch gesichert. '
                  'Bitte nur an einem Gerät einlesen und dann abgleichen.'),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: busy ? null : _run,
                icon: busy
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.upload_file),
                label: Text(busy ? 'Wird eingelesen …' : 'Excel-Datei wählen'),
              ),
              if (error != null) Padding(padding: const EdgeInsets.only(top: 8), child: AmpelChip(error!, level: 3)),
            ],
          ),
        ),
        if (r != null) ...[
          SectionCard(
            title: 'Ergebnis (${r.from} bis ${r.to})',
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${r.rowsInFile} Buchungen in der Datei: ${r.kept} unverändert, ${r.added} neu, '
                  '${r.removed} gelöscht.'),
              if (r.planned > 0) Text('${r.planned} davon sind geplant (Datum in der Zukunft) und zählen noch nicht.'),
              if (r.rideMatched + r.rideUnmatched > 0)
                Text('Reittagebuch-Ausgaben ab 2024: ${r.rideMatched} einer MM-Buchung zugeordnet, '
                    '${r.rideUnmatched} ohne Gegenstück.'),
              if (r.horseAssigned > 0) Text('${r.horseAssigned} Buchungen per Stichwort einem Pferd zugeordnet.'),
            ]),
          ),
          SectionCard(
            title: 'Vergleich Datei gegen Programm',
            accent: r.allSame ? AppColors.petrol : AppColors.redText,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AmpelChip(r.allSame ? 'Alle Zahlen stimmen überein' : 'Es gibt Abweichungen', level: r.allSame ? 0 : 3),
              const SizedBox(height: 8),
              Table(
                columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(), 2: FlexColumnWidth(2), 3: FlexColumnWidth(), 4: FlexColumnWidth(2)},
                children: [
                  const TableRow(children: [
                    Text(''),
                    Text('Datei', textAlign: TextAlign.right, style: TextStyle(fontSize: 11)),
                    Text('Summe', textAlign: TextAlign.right, style: TextStyle(fontSize: 11)),
                    Text('Programm', textAlign: TextAlign.right, style: TextStyle(fontSize: 11)),
                    Text('Summe', textAlign: TextAlign.right, style: TextStyle(fontSize: 11)),
                  ]),
                  for (final c in r.compare)
                    TableRow(
                      decoration: BoxDecoration(color: c.same ? null : AppColors.red),
                      children: [
                        Text(c.label),
                        Text('${c.excelCount}', textAlign: TextAlign.right),
                        Text(fmtEur(c.excelSum), textAlign: TextAlign.right),
                        Text('${c.appCount}', textAlign: TextAlign.right),
                        Text(fmtEur(c.appSum), textAlign: TextAlign.right),
                      ],
                    ),
                ],
              ),
            ]),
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
        const _SettingsImportCard(),
        const HorseRulesCard(),
        const SizedBox(height: 40),
      ],
    );
  }
}

/// Stichwörter, die Reiten-Buchungen einem Pferd zuordnen.
class HorseRulesCard extends StatelessWidget {
  const HorseRulesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return SectionCard(
      title: 'Pferd-Zuordnung',
      accent: AppColors.petrolDark,
      child: StreamBuilder<List<Horse>>(
        stream: repo.watchHorses(),
        builder: (context, hs) {
          final names = {for (final h in hs.data ?? const <Horse>[]) h.id: h.name};
          return StreamBuilder<List<Entry>>(
            stream: repo.watchHorseRules(),
            builder: (context, snap) {
              final rules = snap.data ?? const <Entry>[];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Steht ein Stichwort in der Notiz einer Reiten-Buchung, wird das Pferd vorgeschlagen '
                      'und eingetragen (nur wenn noch keins gesetzt ist).'),
                  const SizedBox(height: 8),
                  for (final e in rules)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text('„${e.title}“ → ${names[(jsonDecode(e.data) as Map)['horseId']] ?? '?'}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          if (await confirmDelete(context, 'Dieses Stichwort') && context.mounted) {
                            await mitRueckgaengig(context, 'Stichwort gelöscht.', () => repo.softDelete(repo.db.entries, e.id));
                          }
                        },
                      ),
                    ),
                  Wrap(spacing: 8, children: [
                    OutlinedButton.icon(
                        icon: const Icon(Icons.add),
                        label: const Text('Stichwort'),
                        onPressed: () => _add(context, hs.data ?? const <Horse>[])),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.auto_fix_high),
                      label: const Text('Jetzt anwenden'),
                      onPressed: () async {
                        final n = await repo.applyHorseRules();
                        if (context.mounted) toast(context, '$n Buchungen zugeordnet.');
                      },
                    ),
                  ]),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _add(BuildContext context, List<Horse> horses) async {
    final repo = Services.of(context).repo;
    final kw = TextEditingController();
    String? horseId;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Neues Stichwort'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextBox(kw, 'Stichwort in der Notiz (z. B. der Pferdename)', autofocus: true),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: horseId,
              decoration: const InputDecoration(labelText: 'Pferd'),
              items: [for (final h in horses) DropdownMenuItem(value: h.id, child: Text(h.name))],
              onChanged: (v) => setS(() => horseId = v),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Abbrechen')),
            FilledButton(
              onPressed: () async {
                if (kw.text.trim().isEmpty || horseId == null) return;
                await repo.saveHorseRule(keyword: kw.text, horseId: horseId!);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Speichern'),
            ),
          ],
        ),
      ),
    );
    kw.dispose();
  }
}

/// Einstellungen (Monatsbudgets, Fixkosten, einmalige Posten) aus der Excel-Auswertung v1.9 übernehmen.
class _SettingsImportCard extends StatefulWidget {
  const _SettingsImportCard();
  @override
  State<_SettingsImportCard> createState() => _SettingsImportCardState();
}

class _SettingsImportCardState extends State<_SettingsImportCard> {
  bool busy = false;
  String? message;
  int level = 0;

  Future<void> _run() async {
    final s = Services.of(context);
    final picked = await FilePicker.pickFile(
        dialogTitle: 'Auswertung (MoneyManager_Auswertung) auswählen',
        allowedExtensions: const ['xlsx'],
        type: FileType.custom);
    final path = picked?.path;
    if (path == null) return;
    setState(() => busy = true);
    try {
      final r = await FinanceSettingsImporter.run(s.repo, await File(path).readAsBytes());
      if (mounted) {
        setState(() {
          level = 0;
          message = '${r.budgets} Monatsbudgets, ${r.fixed} Fixkosten-Einträge und ${r.oneOffRules} '
              'Regeln für einmalige Posten übernommen; ${r.oneOffMarked} Buchungen als einmalig markiert.';
        });
      }
    } on FormatException catch (e) {
      if (mounted) {
        setState(() {
          level = 3;
          message = e.message;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          level = 3;
          message = 'Die Datei konnte nicht gelesen werden: $e';
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Einstellungen aus der Auswertung übernehmen',
      accent: AppColors.petrolDark,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Liest das Blatt „Einstellungen“ der Excel-Auswertung (v1.9): Monatsbudgets, Fixkostenliste und '
            'die Regeln für einmalige Posten. Mehrfaches Einlesen schadet nicht.'),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: busy ? null : _run,
          icon: const Icon(Icons.settings_backup_restore),
          label: Text(busy ? 'Wird eingelesen …' : 'Auswertung wählen'),
        ),
        if (message != null) Padding(padding: const EdgeInsets.only(top: 8), child: AmpelChip(message!, level: level)),
      ]),
    );
  }
}
