import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/kal3nder_uebernahme.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';

/// Liest die Sicherungsdatei, die der Nutzer auswählt (nur für Tests austauschbar).
typedef SicherungPicker = Future<Uint8List?> Function();

Future<Uint8List?> _pickSicherung() async {
  final picked = await FilePicker.pickFile(dialogTitle: 'Kal3nder-Sicherung wählen (.skbak)');
  final path = picked?.path;
  if (path == null) return null;
  return File(path).readAsBytes();
}

/// Termine und Kategorien aus einer Kal3nder-Sicherung (.skbak) übernehmen.
class UebernahmePage extends StatefulWidget {
  const UebernahmePage({super.key, this.picker = _pickSicherung});

  final SicherungPicker picker;

  @override
  State<UebernahmePage> createState() => _UebernahmePageState();
}

class _UebernahmePageState extends State<UebernahmePage> {
  Kal3nderSicherung? _sicherung;
  Kal3nderDaten? _daten;
  final _geheimnis = TextEditingController();
  bool _wiederherstellung = false;
  bool _busy = false;
  String? _fehler;

  @override
  void dispose() {
    _geheimnis.dispose();
    super.dispose();
  }

  Future<void> _waehlen() async {
    final bytes = await widget.picker();
    if (bytes == null || !mounted) return;
    try {
      final s = Kal3nderSicherung.lesen(bytes);
      setState(() {
        _sicherung = s;
        _daten = null;
        _fehler = null;
      });
    } on KeineSicherung catch (e) {
      if (mounted) setState(() => _fehler = e.meldung);
    }
  }

  Future<void> _oeffnen() async {
    final s = _sicherung;
    if (s == null || _geheimnis.text.isEmpty) return;
    setState(() {
      _busy = true;
      _fehler = null;
    });
    try {
      final schluessel = await s.entsperren(_geheimnis.text, wiederherstellung: _wiederherstellung);
      final daten = kal3nderLesen(s.datenbank, schluessel);
      if (mounted) setState(() => _daten = daten);
    } on FalschesGeheimnis {
      if (mounted) setState(() => _fehler = _wiederherstellung ? 'Der Wiederherstellungsschlüssel stimmt nicht.' : 'Das Passwort stimmt nicht.');
    } on KeineSicherung catch (e) {
      if (mounted) setState(() => _fehler = e.meldung);
    } catch (_) {
      if (mounted) setState(() => _fehler = 'Die Sicherung konnte nicht gelesen werden.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _uebernehmen() async {
    final daten = _daten;
    if (daten == null) return;
    final repo = Services.of(context).repo;
    setState(() => _busy = true);
    final r = await kal3nderUebernehmen(repo, daten);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Übernahme fertig'),
        content: Text('Termine: ${r.termine.added} neu, ${r.termine.updated} aktualisiert, ${r.termine.unchanged} unverändert, '
            '${r.termine.skippedDeleted} übersprungen (zuvor gelöscht).\n'
            'Kategorien: ${r.kategorienNeu} neu, ${r.kategorienVorhanden} schon vorhanden.'),
        actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final small = TextStyle(fontSize: 12, color: AppColors.textDim);
    final d = _daten;
    final nichtUebernommen = d == null ? 0 : d.abweichungen + d.urlaubsplanungen + d.zeitbuchungen + d.tagesregeln;
    return Scaffold(
      appBar: AppBar(title: const Text('Aus Kal3nder übernehmen')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Sichern Sie in Kal3nder Ihre Daten (Einstellungen → Sicherung) und wählen Sie die Datei (.skbak) hier aus. '
            'Das Kal3nder-Passwort wird nur zum Öffnen gebraucht und nicht gespeichert. '
            'Übernommen werden Termine (auch Serien) und Terminkategorien. Kal3nder selbst bleibt unverändert.'),
        const SizedBox(height: 12),
        FilledButton.icon(
            icon: const Icon(Icons.file_open),
            label: Text(_sicherung == null ? 'Sicherung wählen (.skbak)' : 'Andere Sicherung wählen'),
            onPressed: _busy ? null : _waehlen),
        if (_sicherung != null) ...[
          const SizedBox(height: 16),
          TextField(
            controller: _geheimnis,
            obscureText: !_wiederherstellung,
            enabled: !_busy,
            decoration: InputDecoration(
                labelText: _wiederherstellung ? 'Wiederherstellungsschlüssel von Kal3nder' : 'Kal3nder-Passwort',
                border: const OutlineInputBorder()),
            onSubmitted: (_) => _oeffnen(),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Wiederherstellungsschlüssel statt Passwort'),
            value: _wiederherstellung,
            onChanged: _busy ? null : (v) => setState(() => _wiederherstellung = v),
          ),
          FilledButton(onPressed: _busy ? null : _oeffnen, child: const Text('Sicherung öffnen')),
        ],
        if (_busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
        if (_fehler != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_fehler!, style: TextStyle(color: AppColors.redText))),
        if (d != null) ...[
          const Divider(height: 32),
          Text('${d.termine.length} Termine (davon ${d.serien} Serien) und ${d.kategorien.length} Kategorien gefunden.',
              style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('Kategorien mit gleichem Namen werden zusammengeführt, neue angelegt. '
              'Eine zweite Übernahme ist gefahrlos: nichts wird doppelt angelegt, gelöschte Termine bleiben gelöscht.',
              style: small),
          if (nichtUebernommen > 0) ...[
            const SizedBox(height: 6),
            Text('Nicht übernommen (Dienst und Konten führt R3nkMän): ${d.abweichungen} Abweichungen vom Rhythmus, '
                '${d.urlaubsplanungen} Urlaubsplanungen, ${d.zeitbuchungen} Zeitbuchungen, ${d.tagesregeln} Tagesregeln.',
                style: small),
          ],
          const SizedBox(height: 16),
          FilledButton(
              onPressed: _busy || d.termine.isEmpty && d.kategorien.isEmpty ? null : _uebernehmen,
              child: Text('${d.termine.length} Termine übernehmen')),
        ],
      ]),
    );
  }
}
