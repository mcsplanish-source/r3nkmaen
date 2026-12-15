import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../data/db.dart';
import 'sync_page.dart';
import '../ui/services.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import '../data/closing.dart';
import '../data/write_guard.dart';
import 'backup_actions.dart';
import 'export_card.dart';
import 'home_layout_card.dart';
import 'monatsabschluss_page.dart';
import 'nav_layout_card.dart';
import 'phone_card.dart';
import 'lists_page.dart';
import 'protokoll_page.dart';
import 'schutz_card.dart';
import 'pruefung_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final name = TextEditingController();
  final device = TextEditingController();
  bool loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (loaded) return;
    loaded = true;
    final repo = Services.of(context).repo;
    repo.setting('name').then((v) => name.text = v ?? '');
    repo.setting(repo.deviceNameKey).then((v) => device.text = v ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final s = Services.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Einstellungen')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          SectionCard(
            title: 'Grundeinstellungen',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: name,
                  style: inputTextStyle,
                  decoration: const InputDecoration(labelText: 'Ihr Name'),
                  onChanged: (v) => s.repo.setSetting('name', v.trim()),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: device,
                  style: inputTextStyle,
                  decoration: const InputDecoration(
                    labelText: 'Gerätename',
                    helperText: 'z. B. „PC Büro“ oder „Handy“. Erscheint später im Geräteabgleich.',
                  ),
                  onChanged: (v) =>
                      s.repo.setSetting(s.repo.deviceNameKey, v.trim()),
                ),
                const SizedBox(height: 12),
                const InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Feiertage',
                    filled: false,
                  ),
                  child: Text('Bundesweit (anpassbar)'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.list_alt),
                  label: const Text('Auswahllisten und Personen bearbeiten'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const ListsPage()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const SchutzCard(),
          const SizedBox(height: 12),
          const _AussehenCard(),
          const SizedBox(height: 12),
          const HomeLayoutCard(),
          const SizedBox(height: 12),
          const NavLayoutCard(),
          const SizedBox(height: 12),
          const PhoneCard(),
          const SizedBox(height: 12),
          const _SyncCard(),
          const SizedBox(height: 12),
          _BackupCard(),
          const SizedBox(height: 12),
          const ExportCard(),
          const SizedBox(height: 12),
          const _WriteProtectCard(),
          const SizedBox(height: 12),
          SectionCard(
            title: 'Monatsabschluss',
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Am Monatsende: Konten abgleichen, Auffälligkeiten prüfen, Sicherung anlegen und den Abschlusstag setzen, geführt in vier Schritten.'),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                icon: const Icon(Icons.event_available),
                label: const Text('Monatsabschluss starten'),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MonatsabschlussPage())),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          const _ClosingCard(),
          const SizedBox(height: 12),
          SectionCard(
            title: 'Kontrolle',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Prüfen Sie Ihre Daten auf Unstimmigkeiten oder sehen Sie nach, was zuletzt geändert wurde.'),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.fact_check_outlined),
                    label: const Text('Datenprüfung'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const PruefungPage()),
                    ),
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.history),
                    label: const Text('Änderungsprotokoll'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const ProtokollPage()),
                    ),
                  ),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'Über dieses Programm',
            accent: AppColors.petrolDark,
            child: FutureBuilder<String>(
              future: _deviceInfo(s),
              builder: (_, snap) => Text(snap.data ?? '…'),
            ),
          ),
        ],
      ),
    );
  }

  Future<String> _deviceInfo(Services s) async {
    final files = await s.backup.list();
    return 'Version 2.40.0\n'
        '${s.portable ? 'Portable Version: Daten liegen im Ordner „daten“ neben dem Programm.\n' : ''}'
        'Gerätekennung: ${s.repo.deviceId.substring(0, 8)}\n'
        'Datenbank: ${s.backup.dbFile.path}\n'
        'Sicherungen: ${files.length}';
  }
}

class _SyncCard extends StatelessWidget {
  const _SyncCard();
  @override
  Widget build(BuildContext context) {
    final s = Services.of(context);
    return SectionCard(
      title: 'Abgleich zwischen Geräten',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Handy und PC auf denselben Stand bringen, per USB-Stick oder im WLAN.',
          ),
          const SizedBox(height: 10),
          StreamBuilder<List<Conflict>>(
            stream: s.sync.watchConflicts(),
            builder: (context, snap) {
              final n = snap.data?.length ?? 0;
              return n == 0
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AmpelChip('$n offene Konflikte', level: 2),
                    );
            },
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.sync),
            label: const Text('Abgleich öffnen'),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const SyncPage())),
          ),
        ],
      ),
    );
  }
}

class _BackupCard extends StatefulWidget {
  @override
  State<_BackupCard> createState() => _BackupCardState();
}

class _BackupCardState extends State<_BackupCard> {
  @override
  Widget build(BuildContext context) {
    final s = Services.of(context);
    return SectionCard(
      title: 'Sicherung',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Das Programm sichert täglich automatisch und behält die letzten '
            '30 Sicherungen. Zusätzlich können Sie jederzeit selbst sichern oder '
            'eine Sicherung in einen Ordner, auf eine Festplatte oder einen USB-Stick speichern.',
          ),
          const SizedBox(height: 8),
          FutureBuilder<List<Object?>>(
            future: Future.wait<Object?>([BackupPrefs.every(), BackupPrefs.last()]),
            builder: (context, snap) {
              final every = (snap.data?[0] as int?) ?? BackupPrefs.defaultDays;
              final last = snap.data?[1] as DateTime?;
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(last == null
                    ? 'Noch keine Sicherung in einen Ordner gespeichert.'
                    : 'Letzte Sicherung in einen Ordner: ${dateFmt.format(last)}',
                    style: TextStyle(color: AppColors.textDim)),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  key: ValueKey(every),
                  initialValue: backupIntervals.any((e) => e.$1 == every) ? every : BackupPrefs.defaultDays,
                  decoration: const InputDecoration(labelText: 'Erinnerung an die Sicherung', isDense: true),
                  items: [for (final e in backupIntervals) DropdownMenuItem(value: e.$1, child: Text(e.$2))],
                  onChanged: (v) async {
                    await BackupPrefs.setEvery(v ?? BackupPrefs.defaultDays);
                    if (mounted) setState(() {});
                  },
                ),
              ]);
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Sicherung jetzt'),
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  await s.backup.create('manuell');
                  messenger.showSnackBar(
                    const SnackBar(content: Text('Sicherung erstellt.')),
                  );
                  if (mounted) setState(() {});
                },
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.usb),
                label: const Text('Sicherung in Ordner / auf USB-Stick'),
                onPressed: () async {
                  await saveBackupToFolder(context, s);
                  if (mounted) setState(() {});
                },
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.restore),
                label: const Text('Aus Datei wiederherstellen'),
                onPressed: () => _restoreFromPicker(s),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FutureBuilder(
            future: s.backup.list(),
            builder: (context, snap) {
              final files = snap.data ?? const <File>[];
              if (files.isEmpty) {
                return const Text('Noch keine Sicherung vorhanden.');
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Letzte Sicherungen',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  for (final f in files.take(8))
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(_pretty(p.basename(f.path))),
                      trailing: TextButton(
                        onPressed: () => _stageRestore(s, f.path),
                        child: const Text('Wiederherstellen'),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  String _pretty(String fileName) {
    final m = RegExp(
      r'sicherung_(\d{4})-(\d{2})-(\d{2})_(\d{2})(\d{2})(\d{2})_(.*)\.sqlite',
    ).firstMatch(fileName);
    if (m == null) return fileName;
    return '${m[3]}.${m[2]}.${m[1]} ${m[4]}:${m[5]} (${m[7]})';
  }

  Future<void> _restoreFromPicker(Services s) async {
    final picked = await FilePicker.pickFile(
      dialogTitle: 'Sicherung auswählen',
    );
    final path = picked?.path;
    if (path == null) return;
    await _stageRestore(s, path);
  }

  Future<void> _stageRestore(Services s, String path) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await confirm(
      context,
      'Diese Sicherung wiederherstellen? Der aktuelle Stand wird vorher gesichert. '
      'Das Programm muss danach neu gestartet werden.',
      ok: 'Wiederherstellen',
    );
    if (!ok || !mounted) return;
    Uint8List? key;
    if (s.backup.needsRecoveryKey(path)) {
      key = await askRecoveryKey(context);
      if (key == null || !mounted) return;
    }
    final staged = await s.backup.stageRestore(path, backupKey: key != null && key.isNotEmpty ? key : null);
    if (!mounted) return;
    if (!staged) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Diese Datei ist keine gültige Sicherung, oder der Wiederherstellungsschlüssel passt nicht.'),
        ),
      );
      return;
    }
    // ignore: use_build_context_synchronously
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Bitte neu starten'),
        content: const Text(
          'Die Sicherung wird eingespielt, sobald Sie das Programm '
          'schließen und wieder öffnen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}


/// Auswahl des Farbschemas (gilt nur für dieses Gerät).
class _AussehenCard extends StatelessWidget {
  const _AussehenCard();

  @override
  Widget build(BuildContext context) {
    final theme = Services.of(context).theme;
    if (theme == null) return const SizedBox.shrink();
    return SectionCard(
      title: 'Aussehen',
      child: RadioGroup<String>(
        groupValue: theme.mode,
        onChanged: (v) {
          if (v != null) theme.setMode(v);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final p in Palette.all)
              RadioListTile<String>(
                dense: true,
                contentPadding: EdgeInsets.zero,
                value: p.id,
                title: Text(p.name),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 2),
              child: Text('Farbschemen aus Kal3nder', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.petrol)),
            ),
            for (final p in Palette.kal3nder)
              RadioListTile<String>(
                dense: true,
                contentPadding: EdgeInsets.zero,
                value: p.id,
                title: Text(p.name),
              ),
            const RadioListTile<String>(
              dense: true,
              contentPadding: EdgeInsets.zero,
              value: ThemeController.systemId,
              title: Text('System folgen (Dunkel, wenn das Gerät dunkel ist)'),
            ),
            Text('Das Schwarz-Schema spart bei OLED-Handys Akku.', style: TextStyle(color: AppColors.textDim)),
          ],
        ),
      ),
    );
  }
}

class _WriteProtectCard extends StatelessWidget {
  const _WriteProtectCard();
  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Schreibschutz',
      child: ValueListenableBuilder<bool>(
        valueListenable: writeProtected,
        builder: (context, on, _) => SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Schreibschutz'),
          subtitle: const Text(
              'An: Nichts kann geändert, gelöscht oder importiert werden, auch nicht beim Abgleich. Ansehen, '
              'Auswerten und Sichern funktionieren weiter. Der Schalter gilt nur für dieses Gerät.'),
          value: on,
          onChanged: (v) => Services.of(context).repo.setWriteProtect(v),
        ),
      ),
    );
  }
}

class _ClosingCard extends StatefulWidget {
  const _ClosingCard();
  @override
  State<_ClosingCard> createState() => _ClosingCardState();
}

class _ClosingCardState extends State<_ClosingCard> {
  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return SectionCard(
      title: 'Abschlusstag',
      child: StreamBuilder<Map<String, String>>(
        stream: repo.watchSettings(),
        builder: (context, snap) {
          final v = snap.data?[closingKey];
          final date = (v == null || v.isEmpty) ? null : DateTime.tryParse(v);
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text(
                'Alles bis einschließlich dem Abschlusstag ist gesperrt: Buchungen, Dienste, Sport, Reiteinheiten und '
                'Gewichte lassen sich dort nicht mehr anlegen, ändern oder löschen. Ansehen, Auswerten und Sichern '
                'gehen weiter. Einrichtung und Stammdaten bleiben änderbar. Die Sperre gilt auf allen Geräten.'),
            const SizedBox(height: 8),
            Text(date == null ? 'Kein Abschlusstag gesetzt.' : 'Abschlusstag: ${dateFmt.format(date)}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.event_busy),
                label: Text(date == null ? 'Abschlusstag setzen' : 'Abschlusstag ändern'),
                onPressed: () => _set(context, date),
              ),
              if (date != null)
                OutlinedButton.icon(
                  icon: const Icon(Icons.lock_open),
                  label: const Text('Sperre aufheben'),
                  onPressed: () => _lift(context),
                ),
            ]),
          ]);
        },
      ),
    );
  }

  Future<void> _set(BuildContext context, DateTime? current) async {
    final repo = Services.of(context).repo;
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime(now.year - 1, 12, 31),
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 1, 12, 31),
      helpText: 'Letzter gesperrter Tag',
    );
    if (picked == null || !context.mounted) return;
    final iso = '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    if (current != null && picked.isBefore(current)) {
      if (!await confirm(context,
          'Der Abschlusstag liegt vor dem bisherigen. Dadurch werden Zeiträume wieder änderbar. Wirklich ändern?',
          ok: 'Ändern')) {
        return;
      }
    } else if (!await confirm(context,
        'Alles bis ${dateFmt.format(picked)} wird gesperrt. Danach lassen sich Einträge in dieser Zeit nicht mehr ändern oder löschen. Setzen?',
        ok: 'Sperren')) {
      return;
    }
    await repo.setClosingDate(iso);
  }

  Future<void> _lift(BuildContext context) async {
    final repo = Services.of(context).repo;
    if (await confirm(context,
        'Die Sperre aufheben? Vergangene Einträge lassen sich dann wieder ändern. Bitte nur, wenn Sie wirklich etwas korrigieren müssen.',
        ok: 'Aufheben')) {
      await repo.setClosingDate(null);
    }
  }
}
