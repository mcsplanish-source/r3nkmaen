import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../data/protection.dart';
import '../ui/figuren.dart';
import '../ui/theme.dart';

/// Mindestlänge für das Passwort.
const minPasswordLength = 8;

/// Sperrbildschirm: Passwort, Fingerabdruck (Handy) oder Wiederherstellungsschlüssel.
class LockScreen extends StatefulWidget {
  const LockScreen({super.key, required this.protection, this.dbFile, this.autoBiometric = true});
  final Protection protection;

  /// Datenbankdatei (beim Start nötig, um den Wiederherstellungsschlüssel zu prüfen).
  final File? dbFile;
  final bool autoBiometric;

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final pw = TextEditingController();
  String? error;
  bool busy = false;

  Protection get prot => widget.protection;

  @override
  void initState() {
    super.initState();
    if (widget.autoBiometric && prot.bioEnabled && prot.phone) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _bio());
    }
  }

  @override
  void dispose() {
    pw.dispose();
    super.dispose();
  }

  Future<void> _bio() async {
    if (busy) return;
    final ok = await prot.unlockWithBiometrics();
    if (!ok && mounted) setState(() => error = null);
  }

  Future<void> _unlock() async {
    if (pw.text.isEmpty || busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    final ok = await prot.unlockWithPassword(pw.text);
    if (!mounted) return;
    setState(() {
      busy = false;
      if (!ok) {
        error = 'Das Passwort stimmt nicht.';
        pw.clear();
      }
    });
  }

  Future<void> _forgot() async {
    await showDialog<void>(
      context: context,
      builder: (c) => _RecoveryDialog(protection: prot, dbFile: widget.dbFile),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (AppStil.figurenSichtbar)
                    const Center(child: FigurBild(Figur.pferd, hoehe: 150, radius: 28))
                  else
                    Icon(Icons.lock_outline, size: 56, color: AppColors.petrol),
                  const SizedBox(height: 12),
                  Text('R3nkMän',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.text)),
                  const SizedBox(height: 4),
                  Text('Bitte entsperren', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textDim)),
                  const SizedBox(height: 20),
                  TextField(
                    controller: pw,
                    obscureText: true,
                    autofocus: true,
                    style: inputTextStyle,
                    decoration: InputDecoration(labelText: 'Passwort', errorText: error),
                    onSubmitted: (_) => _unlock(),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: busy ? null : _unlock,
                    child: busy
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Entsperren'),
                  ),
                  if (prot.bioEnabled && prot.phone) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.fingerprint),
                      label: const Text('Mit Fingerabdruck entsperren'),
                      onPressed: _bio,
                    ),
                  ],
                  const SizedBox(height: 8),
                  TextButton(onPressed: _forgot, child: const Text('Passwort vergessen?')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RecoveryDialog extends StatefulWidget {
  const _RecoveryDialog({required this.protection, this.dbFile});
  final Protection protection;
  final File? dbFile;

  @override
  State<_RecoveryDialog> createState() => _RecoveryDialogState();
}

class _RecoveryDialogState extends State<_RecoveryDialog> {
  final key = TextEditingController();
  final p1 = TextEditingController();
  final p2 = TextEditingController();
  String? error;
  bool busy = false;

  Future<void> _go() async {
    if (p1.text.length < minPasswordLength) {
      setState(() => error = 'Das neue Passwort braucht mindestens $minPasswordLength Zeichen.');
      return;
    }
    if (p1.text != p2.text) {
      setState(() => error = 'Die beiden Passwörter sind nicht gleich.');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    final ok = widget.protection.unlockWithRecovery(key.text, dbFile: widget.dbFile);
    if (!ok) {
      setState(() {
        busy = false;
        error = 'Der Wiederherstellungsschlüssel passt nicht. Bitte genau abtippen (64 Zeichen, Striche egal).';
      });
      return;
    }
    await widget.protection.setNewPassword(p1.text);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Mit Wiederherstellungsschlüssel'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: key,
              style: inputTextStyle,
              minLines: 2,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Wiederherstellungsschlüssel'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: p1,
              obscureText: true,
              style: inputTextStyle,
              decoration: const InputDecoration(labelText: 'Neues Passwort'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: p2,
              obscureText: true,
              style: inputTextStyle,
              decoration: const InputDecoration(labelText: 'Neues Passwort wiederholen'),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(error!, style: TextStyle(color: AppColors.redText)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: busy ? null : () => Navigator.pop(context), child: const Text('Abbrechen')),
        FilledButton(onPressed: busy ? null : _go, child: const Text('Entsperren')),
      ],
    );
  }
}

/// Legt die Sperre über die App, solange [Protection.locked] gilt.
class LockGate extends StatelessWidget {
  const LockGate({super.key, required this.protection, required this.dbFile, required this.child});
  final Protection protection;
  final File? dbFile;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: protection,
      builder: (context, _) {
        final locked = protection.enabled && protection.locked;
        return Stack(
          children: [
            Positioned.fill(child: ExcludeSemantics(excluding: locked, child: child)),
            if (locked)
              Positioned.fill(
                child: LockScreen(protection: protection, dbFile: dbFile),
              ),
          ],
        );
      },
    );
  }
}
