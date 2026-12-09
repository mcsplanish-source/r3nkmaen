import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/protection.dart';
import '../data/security.dart';
import '../ui/services.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'lock_screen.dart';

String lockLabel(int minutes) => switch (minutes) {
      0 => 'Sofort beim Verlassen der App',
      60 => 'Nach 1 Stunde',
      1 => 'Nach 1 Minute',
      _ => 'Nach $minutes Minuten',
    };

/// Einstellungen für Passwortschutz, Verschlüsselung und Sperre.
class SchutzCard extends StatefulWidget {
  const SchutzCard({super.key});

  @override
  State<SchutzCard> createState() => _SchutzCardState();
}

class _SchutzCardState extends State<SchutzCard> {
  bool bioAvailable = false;
  int plainBackups = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _refresh();
  }

  Future<void> _refresh() async {
    final prot = Services.of(context).protection;
    if (prot == null) return;
    final bio = prot.phone && await prot.vault.available();
    final plain = prot.enabled ? await _plainBackups() : 0;
    if (!mounted) return;
    setState(() {
      bioAvailable = bio;
      plainBackups = plain;
    });
  }

  Future<int> _plainBackups() async {
    final s = Services.of(context);
    final files = await s.backup.list();
    return files.where((f) => Security.canOpen(f.path, null)).length;
  }

  Future<void> _deletePlain() async {
    final s = Services.of(context);
    final ok = await confirm(
      context,
      'Alle noch unverschlüsselten Sicherungen endgültig löschen? '
      'Die verschlüsselten Sicherungen bleiben erhalten.',
      ok: 'Löschen',
    );
    if (!ok) return;
    for (final f in await s.backup.list()) {
      if (Security.canOpen(f.path, null)) await f.delete();
    }
    await _refresh();
    if (mounted) toast(context, 'Unverschlüsselte Sicherungen gelöscht.');
  }

  Future<void> _setup() async {
    final s = Services.of(context);
    final prot = s.protection!;
    final password = await showDialog<String>(
      context: context,
      builder: (c) => const _NewPasswordDialog(title: 'Passwortschutz einrichten'),
    );
    if (password == null || !mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (c) => const AlertDialog(
        content: Row(children: [
          CircularProgressIndicator(),
          SizedBox(width: 16),
          Expanded(child: Text('Daten werden gesichert und verschlüsselt …')),
        ]),
      ),
    );
    String recovery;
    try {
      await s.backup.create('vor-schutz');
      recovery = await prot.enable(s.repo.db, password);
      await s.backup.create('nach-schutz');
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
        toast(context, 'Das Einrichten ist fehlgeschlagen: $e');
      }
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pop();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (c) => _RecoveryKeyDialog(recovery: recovery),
    );
    await _refresh();
  }

  Future<void> _disable() async {
    final s = Services.of(context);
    final pw = await _askPassword(context, 'Schutz ausschalten',
        'Danach liegen die Daten wieder unverschlüsselt auf dem Gerät. Zur Bestätigung das Passwort eingeben.');
    if (pw == null) return;
    final ok = await s.protection!.disable(s.repo.db, pw);
    if (!mounted) return;
    toast(context, ok ? 'Der Schutz ist ausgeschaltet.' : 'Das Passwort stimmt nicht.');
    await _refresh();
  }

  Future<void> _change() async {
    final s = Services.of(context);
    final old = await _askPassword(context, 'Passwort ändern', 'Erst das bisherige Passwort eingeben.');
    if (old == null || !mounted) return;
    final neu = await showDialog<String>(
      context: context,
      builder: (c) => const _NewPasswordDialog(title: 'Neues Passwort'),
    );
    if (neu == null) return;
    final ok = await s.protection!.changePassword(old, neu);
    if (!mounted) return;
    toast(context, ok ? 'Das Passwort wurde geändert. Der Wiederherstellungsschlüssel bleibt gleich.' : 'Das bisherige Passwort stimmt nicht.');
  }

  @override
  Widget build(BuildContext context) {
    final prot = Services.of(context).protection;
    if (prot == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: prot,
      builder: (context, _) => SectionCard(
        title: 'Schutz und Verschlüsselung',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!prot.enabled) ...[
              const Text(
                'Zurzeit ist kein Passwort eingerichtet: Wer Zugriff auf das Gerät oder den Datenordner '
                'hat, kann die Daten lesen. Mit dem Passwortschutz wird die Datenbank verschlüsselt '
                '(AES-256-Verfahren), ebenso alle neuen Sicherungen.',
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                icon: const Icon(Icons.lock_outline),
                label: const Text('Passwortschutz einrichten'),
                onPressed: _setup,
              ),
            ] else ...[
              Row(children: [
                Icon(Icons.verified_user_outlined, color: AppColors.positive),
                const SizedBox(width: 8),
                const Expanded(child: Text('Geschützt: Die Daten sind verschlüsselt, die App ist durch Passwort gesperrt.')),
              ]),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: Protection.lockChoices.contains(prot.lockMinutes) ? prot.lockMinutes : 2,
                decoration: const InputDecoration(labelText: 'Sperren'),
                items: [
                  for (final m in Protection.lockChoices) DropdownMenuItem(value: m, child: Text(lockLabel(m))),
                ],
                onChanged: (v) {
                  if (v != null) prot.setLockMinutes(v);
                },
              ),
              if (prot.phone) ...[
                const SizedBox(height: 4),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Mit Fingerabdruck entsperren'),
                  subtitle: Text(bioAvailable
                      ? 'Das Passwort funktioniert weiterhin immer.'
                      : 'Auf diesem Gerät ist kein Fingerabdruck eingerichtet.'),
                  value: prot.bioEnabled,
                  onChanged: !bioAvailable && !prot.bioEnabled
                      ? null
                      : (v) async {
                          final ok = await prot.setBiometrics(v);
                          if (!ok && context.mounted) toast(context, 'Das ließ sich nicht umstellen.');
                        },
                ),
              ],
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                OutlinedButton.icon(
                    icon: const Icon(Icons.lock_clock), label: const Text('Jetzt sperren'), onPressed: prot.lock),
                OutlinedButton.icon(
                    icon: const Icon(Icons.password), label: const Text('Passwort ändern'), onPressed: _change),
                OutlinedButton.icon(
                    icon: const Icon(Icons.lock_open), label: const Text('Schutz ausschalten'), onPressed: _disable),
              ]),
              if (plainBackups > 0) ...[
                const SizedBox(height: 12),
                Text(
                  '$plainBackups ältere Sicherungen sind noch unverschlüsselt (aus der Zeit vor dem Schutz).',
                  style: TextStyle(color: AppColors.yellowText),
                ),
                const SizedBox(height: 6),
                OutlinedButton.icon(
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Unverschlüsselte Sicherungen löschen'),
                  onPressed: _deletePlain,
                ),
              ],
              const SizedBox(height: 12),
              Text(
                'Ohne Passwort und ohne Wiederherstellungsschlüssel sind die Daten nicht mehr lesbar. '
                'Bewahren Sie den Wiederherstellungsschlüssel sicher auf (siehe Hilfe).',
                style: TextStyle(color: AppColors.textDim),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Future<String?> _askPassword(BuildContext context, String title, String text) {
  final c = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (d) => AlertDialog(
      title: Text(title),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(text),
        const SizedBox(height: 10),
        TextField(
          controller: c,
          obscureText: true,
          autofocus: true,
          style: inputTextStyle,
          decoration: const InputDecoration(labelText: 'Passwort'),
          onSubmitted: (v) => Navigator.pop(d, v),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d), child: const Text('Abbrechen')),
        FilledButton(onPressed: () => Navigator.pop(d, c.text), child: const Text('OK')),
      ],
    ),
  );
}

/// Fragt nach dem Wiederherstellungsschlüssel einer fremden Sicherung. Null bei Abbruch.
Future<Uint8List?> askRecoveryKey(BuildContext context) async {
  final c = TextEditingController();
  final text = await showDialog<String>(
    context: context,
    builder: (d) => AlertDialog(
      title: const Text('Wiederherstellungsschlüssel'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Diese Sicherung stammt aus einer anderen Installation oder ist verschlüsselt. '
            'Bitte den Wiederherstellungsschlüssel eingeben, mit dem sie erstellt wurde.'),
        const SizedBox(height: 10),
        TextField(
          controller: c,
          minLines: 2,
          maxLines: 3,
          style: inputTextStyle,
          decoration: const InputDecoration(labelText: 'Wiederherstellungsschlüssel'),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(d), child: const Text('Abbrechen')),
        FilledButton(onPressed: () => Navigator.pop(d, c.text), child: const Text('OK')),
      ],
    ),
  );
  if (text == null) return null;
  return Security.parseRecovery(text) ?? Uint8List(0);
}

class _NewPasswordDialog extends StatefulWidget {
  const _NewPasswordDialog({required this.title});
  final String title;

  @override
  State<_NewPasswordDialog> createState() => _NewPasswordDialogState();
}

class _NewPasswordDialogState extends State<_NewPasswordDialog> {
  final a = TextEditingController();
  final b = TextEditingController();
  String? error;

  void _ok() {
    if (a.text.length < minPasswordLength) {
      setState(() => error = 'Mindestens $minPasswordLength Zeichen, am besten ein Satz oder mehrere Wörter.');
    } else if (a.text != b.text) {
      setState(() => error = 'Die beiden Eingaben sind nicht gleich.');
    } else {
      Navigator.pop(context, a.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: a,
            obscureText: true,
            autofocus: true,
            style: inputTextStyle,
            decoration: const InputDecoration(labelText: 'Passwort'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: b,
            obscureText: true,
            style: inputTextStyle,
            decoration: const InputDecoration(labelText: 'Passwort wiederholen'),
            onSubmitted: (_) => _ok(),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(error!, style: TextStyle(color: AppColors.redText)),
            ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
        FilledButton(onPressed: _ok, child: const Text('Weiter')),
      ],
    );
  }
}

class _RecoveryKeyDialog extends StatefulWidget {
  const _RecoveryKeyDialog({required this.recovery});
  final String recovery;

  @override
  State<_RecoveryKeyDialog> createState() => _RecoveryKeyDialogState();
}

class _RecoveryKeyDialogState extends State<_RecoveryKeyDialog> {
  bool saved = false;

  Future<void> _save() async {
    final text = 'R3nkMän – Wiederherstellungsschlüssel\n\n${widget.recovery}\n\n'
        'Bewahren Sie diese Datei NICHT auf dem Gerät auf, das sie schützt.\n';
    final r = await FilePicker.saveFile(
      fileName: 'Wiederherstellungsschluessel.txt',
      bytes: Uint8List.fromList(utf8.encode(text)),
      dialogTitle: 'Wiederherstellungsschlüssel speichern (z. B. auf den USB-Stick)',
    );
    if (r != null && mounted) toast(context, 'Gespeichert.');
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ihr Wiederherstellungsschlüssel'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Mit diesem Schlüssel kommen Sie an Ihre Daten, wenn Sie das Passwort vergessen '
              'oder ein neues Gerät einrichten. Ohne ihn sind die Daten dann für immer verloren. '
              'Bitte jetzt ausdrucken oder abschreiben und sicher aufbewahren, nicht nur auf diesem Gerät.',
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.input, borderRadius: BorderRadius.circular(8)),
              child: SelectableText(
                widget.recovery,
                style: TextStyle(fontFamily: 'monospace', fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.inputText),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.copy),
                label: const Text('Kopieren'),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: widget.recovery));
                  toast(context, 'Kopiert.');
                },
              ),
              OutlinedButton.icon(icon: const Icon(Icons.save_alt), label: const Text('Als Datei speichern'), onPressed: _save),
            ]),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: saved,
              onChanged: (v) => setState(() => saved = v ?? false),
              title: const Text('Ich habe den Schlüssel sicher aufbewahrt.'),
            ),
          ],
        ),
      ),
      actions: [
        FilledButton(onPressed: saved ? () => Navigator.pop(context) : null, child: const Text('Fertig')),
      ],
    );
  }
}
