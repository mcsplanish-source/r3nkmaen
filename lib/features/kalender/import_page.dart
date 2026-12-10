import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/kalender_repo.dart';
import '../../logic/kalender/ics.dart';
import '../../logic/kalender/ics_files.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import 'uebernahme_page.dart';

/// Liest die Datei, die der Nutzer auswählt (nur für Tests austauschbar).
typedef IcsPicker = Future<Uint8List?> Function();

Future<Uint8List?> _pickFromDevice() async {
  final picked = await FilePicker.pickFile(dialogTitle: 'Kalenderdatei wählen (.ics oder .zip)');
  final path = picked?.path;
  if (path == null) return null;
  return File(path).readAsBytes();
}

class _Loaded {
  _Loaded(this.name, this.result) : selected = true;
  final String name;
  final IcsResult result;
  bool selected;
}

/// Termine aus .ics-Dateien übernehmen (Google-Kalender-Export, auch als ZIP).
class ImportPage extends StatefulWidget {
  const ImportPage({super.key, this.picker = _pickFromDevice});

  final IcsPicker picker;

  @override
  State<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends State<ImportPage> {
  final _loaded = <_Loaded>[];
  String? _categoryId;
  bool _busy = false;
  Stream<List<CalCategory>>? _cats;

  Future<void> _pick() async {
    final bytes = await widget.picker();
    if (bytes == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final loaded = [
        for (final s in readIcsSources(bytes)) _Loaded(s.name.isEmpty ? 'Kalender' : s.name, parseIcs(s.text)),
      ];
      if (mounted) {
        setState(() {
          _loaded
            ..clear()
            ..addAll(loaded);
        });
      }
    } catch (e) {
      if (mounted) toast(context, e is FormatException ? e.message : 'Die Datei konnte nicht gelesen werden.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _run() async {
    final repo = Services.of(context).repo;
    final items = [for (final c in _loaded.where((c) => c.selected)) ...c.result.appointments];
    setState(() => _busy = true);
    final r = await repo.importTermine(items, categoryId: _categoryId);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Import fertig'),
        content: Text('${r.added} neu, ${r.updated} aktualisiert, ${r.unchanged} unverändert, '
            '${r.skippedDeleted} übersprungen (zuvor gelöscht).'),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    _cats ??= repo.watchCalCategories();
    final selected = _loaded.where((c) => c.selected).toList();
    final total = selected.fold<int>(0, (n, c) => n + c.result.appointments.length);
    final series = selected.fold<int>(0, (n, c) => n + c.result.recurringSeries);
    final partial = selected.fold<int>(0, (n, c) => n + c.result.partialSeries);
    final expanded = selected.fold<int>(0, (n, c) => n + c.result.expandedSeries);
    final zones = {for (final c in selected) ...c.result.foreignZones};
    final small = TextStyle(fontSize: 12, color: AppColors.textDim);
    return Scaffold(
      appBar: AppBar(title: const Text('Termine importieren')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Exportieren Sie Ihren Kalender bei Google als .ics-Datei und wählen Sie sie hier aus. '
            'Eine ZIP-Datei von Google darf ungeöffnet gewählt werden.'),
        const SizedBox(height: 12),
        OutlinedButton.icon(
            icon: const Icon(Icons.swap_horiz),
            label: const Text('Aus Kal3nder übernehmen (Sicherung .skbak)'),
            onPressed: _busy ? null : () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const UebernahmePage()))),
        const SizedBox(height: 8),
        FilledButton.icon(
            icon: const Icon(Icons.file_open),
            label: const Text('Datei wählen (.ics oder .zip)'),
            onPressed: _busy ? null : _pick),
        if (_busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
        if (_loaded.isNotEmpty) ...[
          const Divider(height: 32),
          for (final c in _loaded)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: c.selected,
              onChanged: (v) => setState(() => c.selected = v ?? false),
              title: Text(c.result.calendarName.isNotEmpty ? c.result.calendarName : c.name),
              subtitle: Text('${c.result.appointments.length} Termine, '
                  '${c.result.appointments.isEmpty ? 'keine Termine' : '${c.result.firstDay!.toGerman()} – ${c.result.lastDay!.toGerman()}'}'),
            ),
          const SizedBox(height: 8),
          StreamBuilder<List<CalCategory>>(
            stream: _cats,
            builder: (context, snap) => DropdownButtonFormField<String?>(
              initialValue: _categoryId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Kategorie für neue Termine', border: OutlineInputBorder()),
              items: [
                const DropdownMenuItem(value: null, child: Text('Ohne Kategorie')),
                for (final c in snap.data ?? const <CalCategory>[]) DropdownMenuItem(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) => setState(() => _categoryId = v),
            ),
          ),
          const SizedBox(height: 12),
          if (series - expanded > 0) Text('${series - expanded} wiederkehrende Termine werden als Serien übernommen.', style: small),
          if (expanded > 0)
            Text('$expanded Serien mit besonderen Regeln (z. B. „jeden ersten Montag“) werden in Einzeltermine aufgelöst, bis zwei Jahre voraus.',
                style: small),
          if (partial > 0)
            Text('$partial Serien haben Regeln, die nicht vollständig unterstützt werden; dort fehlen eventuell Termine.', style: small),
          if (zones.isNotEmpty) Text('Zeitzonen außerhalb Europas werden nicht umgerechnet: ${zones.join(', ')}.', style: small),
          const SizedBox(height: 4),
          Text('Ein erneuter Import ist gefahrlos: bekannte Termine werden aktualisiert, nichts wird doppelt angelegt, '
              'gelöschte bleiben gelöscht, Kategorien bleiben.',
              style: small),
          const SizedBox(height: 16),
          FilledButton(
              onPressed: total == 0 || _busy ? null : _run, child: Text('$total Termine importieren')),
        ],
      ]),
    );
  }
}
