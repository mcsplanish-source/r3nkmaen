import 'dart:convert';
import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/lan_sync.dart';
import '../data/sync.dart';
import '../logic/conflict_text.dart';
import '../ui/services.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'reiten/forms.dart';

final _stampFmt = DateFormat('dd.MM.yyyy HH:mm', 'de_DE');
String _when(int? ms) => ms == null
    ? 'noch nie'
    : _stampFmt.format(DateTime.fromMillisecondsSinceEpoch(ms));

/// Abgleich zwischen Geräten per Datei (USB-Stick).
class SyncPage extends StatefulWidget {
  const SyncPage({super.key});
  @override
  State<SyncPage> createState() => _SyncPageState();
}

class _SyncPageState extends State<SyncPage> {
  String? peerId; // Empfänger der zu erstellenden Datei; null = alle Daten
  String? message;
  bool messageBad = false;
  bool busy = false;
  int version = 0; // zum Neuladen der Geräteliste

  void _say(String m, {bool bad = false}) => setState(() {
    message = m;
    messageBad = bad;
  });

  Future<void> _create() async {
    final s = Services.of(context);
    setState(() => busy = true);
    try {
      final f = await s.sync.createFile(peerId: peerId);
      final bytes = await s.sync.encodeSealed(f, peerId: peerId);
      final saved = await FilePicker.saveFile(
        fileName: s.sync.suggestedFileName(f),
        bytes: bytes,
        dialogTitle: 'Abgleich-Datei speichern (z. B. auf den USB-Stick)',
      );
      if (saved == null) {
        _say('Nicht gespeichert.');
      } else {
        _say(
          'Abgleich-Datei gespeichert (${f.rowCount} Einträge). Jetzt am anderen Gerät einlesen.',
        );
      }
    } catch (e) {
      _say('Das Erstellen hat nicht geklappt: $e', bad: true);
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
          version++;
        });
      }
    }
  }

  Future<void> _read() async {
    final s = Services.of(context);
    final picked = await FilePicker.pickFile(
      dialogTitle: 'Abgleich-Datei auswählen',
    );
    final path = picked?.path;
    if (path == null) return;
    setState(() => busy = true);
    try {
      final raw = await File(path).readAsBytes();
      SyncFile file;
      try {
        file = await s.sync.decodeSealed(raw);
      } on SyncPasswordNeeded catch (e) {
        if (!mounted) return;
        final pw = await askSyncPassword(context, wrong: e.wrong);
        if (pw == null) return;
        file = await s.sync.decodeSealed(raw, password: pw);
        if (await s.sync.syncPassword() == null && mounted) {
          if (await confirm(context, 'Dieses Abgleich-Passwort auf diesem Gerät merken?', ok: 'Merken')) {
            await s.sync.setSyncPassword(pw);
          }
        }
      }
      final pre = await s.sync.preview(file);
      if (!mounted) return;
      if (pre.nothingToDo) {
        await s.sync.apply(file); // merkt sich den Stand, ändert sonst nichts
        _say(
          'Von „${file.fromName}“ gibt es nichts Neues. Beide Geräte sind auf demselben Stand.',
        );
        return;
      }
      final go = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text('Abgleich mit „${file.fromName}“'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(child: _PreviewTable(pre)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Abbrechen'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Übernehmen'),
            ),
          ],
        ),
      );
      if (go != true) return;
      await s.backup.create('vor-abgleich');
      final r = await s.sync.apply(file);
      _say(
        'Übernommen: ${r.added} neu, ${r.changed} geändert'
        '${r.conflicts > 0 ? ', ${r.conflicts} in der Konfliktliste' : ''}. '
        'Erstellen Sie jetzt die Datei für „${file.fromName}“, damit auch dieses Gerät dort ankommt.',
      );
      setState(() => peerId = file.from);
    } on SyncException catch (e) {
      _say(e.message, bad: true);
    } catch (e) {
      _say('Das Einlesen hat nicht geklappt: $e', bad: true);
    } finally {
      if (mounted) {
        setState(() {
          busy = false;
          version++;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Services.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Abgleich zwischen Geräten')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          FutureBuilder<List<SyncPeer>>(
            key: ValueKey(version),
            future: s.sync.peers(),
            builder: (context, snap) {
              final peers = snap.data ?? const <SyncPeer>[];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionCard(
                    title: 'So geht der Abgleich per USB-Stick',
                    child: const Text(
                      '1. Am Gerät, das Änderungen hat: „Datei erstellen“ und auf den Stick speichern.\n'
                      '2. Am anderen Gerät: „Datei einlesen“. Sie sehen vorher, was kommt.\n'
                      '3. Dort danach die Gegendatei erstellen und am ersten Gerät einlesen.\n\n'
                      'Es werden nur Änderungen ausgetauscht. Vor dem Einlesen sichert das Programm. '
                      'Wurde derselbe Eintrag auf beiden Geräten geändert, gewinnt die neuere '
                      'Änderung; die andere Fassung bleibt in der Konfliktliste und lässt sich zurückholen.',
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SyncPasswordCard(onChanged: () => setState(() => version++)),
                  const SizedBox(height: 12),
                  SectionCard(
                    title: 'Datei erstellen',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DropdownButtonFormField<String>(
                          key: ValueKey('peer$peerId$version'),
                          initialValue: peers.any((p) => p.id == peerId)
                              ? peerId
                              : '',
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Für welches Gerät?',
                          ),
                          items: [
                            const DropdownMenuItem(
                              value: '',
                              child: Text('Neues Gerät: alle Daten'),
                            ),
                            for (final p in peers)
                              DropdownMenuItem(
                                value: p.id,
                                child: Text(
                                  '${p.name} (zuletzt ${_when(p.lastReceived ?? p.lastSent)})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (v) => setState(
                            () => peerId = (v ?? '').isEmpty ? null : v,
                          ),
                        ),
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          onPressed: busy ? null : _create,
                          icon: const Icon(Icons.upload_file),
                          label: const Text('Abgleich-Datei erstellen'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SectionCard(
                    title: 'Datei einlesen',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Wählen Sie die Datei, die das andere Gerät erstellt hat.',
                        ),
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          onPressed: busy ? null : _read,
                          icon: const Icon(Icons.download),
                          label: const Text('Abgleich-Datei einlesen'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _LanCard(onMessage: _say),
                  if (message != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: AmpelChip(message!, level: messageBad ? 3 : 0),
                    ),
                  const SizedBox(height: 12),
                  StreamBuilder<List<Conflict>>(
                    stream: s.sync.watchConflicts(),
                    builder: (context, cs) {
                      final n = cs.data?.length ?? 0;
                      return Card(
                        child: ListTile(
                          leading: Icon(
                            Icons.compare_arrows,
                            color: n > 0
                                ? AppColors.orangeText
                                : AppColors.petrol,
                          ),
                          title: const Text('Konfliktliste'),
                          subtitle: Text(
                            n == 0 ? 'Keine offenen Konflikte' : '$n offen',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const ConflictsPage(),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  SectionCard(
                    title: 'Geräte',
                    accent: AppColors.petrolDark,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FutureBuilder<String>(
                          future: s.sync.deviceName(),
                          builder: (_, n) =>
                              Text('Dieses Gerät: ${n.data ?? '…'}'),
                        ),
                        const SizedBox(height: 6),
                        if (peers.isEmpty)
                          Text(
                            'Noch kein Abgleich mit einem anderen Gerät.',
                            style: TextStyle(color: AppColors.textDim),
                          ),
                        for (final p in peers)
                          Text(
                            '${p.name}: erhalten ${_when(p.lastReceived)}, gesendet ${_when(p.lastSent)}',
                          ),
                        const SizedBox(height: 10),
                        Text(
                          'Wichtig: Die Excel-Übernahme (Reittagebuch) bitte nur auf einem Gerät '
                          'machen und danach abgleichen, sonst entstehen alle Pferde doppelt.',
                          style: TextStyle(color: AppColors.orangeText),
                        ),
                      ],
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
}

class _PreviewTable extends StatelessWidget {
  const _PreviewTable(this.r);
  final SyncResult r;

  @override
  Widget build(BuildContext context) {
    final rows = r.byTable.entries
        .where((e) => e.value.added + e.value.changed + e.value.conflicts > 0)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${r.added} neue und ${r.changed} geänderte Einträge'
          '${r.conflicts > 0 ? ', ${r.conflicts} Konflikte' : ''}.',
        ),
        const SizedBox(height: 8),
        Table(
          columnWidths: const {
            0: FlexColumnWidth(3),
            1: FlexColumnWidth(),
            2: FlexColumnWidth(),
            3: FlexColumnWidth(),
          },
          children: [
            const TableRow(
              children: [
                Text('Bereich', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  'neu',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'geändert',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'Konflikt',
                  textAlign: TextAlign.right,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            for (final e in rows)
              TableRow(
                children: [
                  Text(SyncService.tableLabels[e.key] ?? e.key),
                  Text('${e.value.added}', textAlign: TextAlign.right),
                  Text('${e.value.changed}', textAlign: TextAlign.right),
                  Text('${e.value.conflicts}', textAlign: TextAlign.right),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// Konfliktliste: überschriebene Fassungen, ältere zurückholen.
class ConflictsPage extends StatelessWidget {
  const ConflictsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Services.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Konfliktliste')),
      body: StreamBuilder<List<Conflict>>(
        stream: s.sync.watchConflicts(),
        builder: (context, snap) {
          final list = snap.data ?? const <Conflict>[];
          if (list.isEmpty) {
            return const EmptyNote(
              'Keine offenen Konflikte. Wenn derselbe Eintrag auf zwei Geräten '
              'geändert wird, erscheint hier die Fassung, die nicht gewonnen hat.',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [for (final c in list) _ConflictCard(c)],
          );
        },
      ),
    );
  }
}

class _ConflictCard extends StatelessWidget {
  const _ConflictCard(this.c);
  final Conflict c;

  static String _summary(Map<String, Object?> row) {
    for (final k in ['title', 'name', 'label', 'exam', 'note', 'category', 'date', 'kind', 'value']) {
      final v = row[k];
      if (v != null && v.toString().isNotEmpty) return v.toString();
    }
    return '';
  }

  Future<String> _device(Services s, Object? id) async {
    final sid = id?.toString() ?? '';
    if (sid.isEmpty) return 'unbekanntes Gerät';
    final n = await s.repo.setting('geraetename:$sid');
    return n == null || n.trim().isEmpty ? 'anderes Gerät' : n.trim();
  }

  @override
  Widget build(BuildContext context) {
    final s = Services.of(context);
    final loser = (jsonDecodeMap(c.loser));
    return FutureBuilder<List<Object?>>(
      future: Future.wait<Object?>([s.sync.currentRow(c), _device(s, loser['updated_by'] ?? c.loserBy)]),
      builder: (context, snap) {
        if (!snap.hasData) return const SizedBox.shrink();
        final cur = snap.data![0] as Map<String, Object?>?;
        final otherDevice = snap.data![1] as String;
        final diffs = SyncService.diff(cur, loser);
        final what = SyncService.tableLabels[c.tbl] ?? c.tbl;
        final summary = _summary(cur ?? loser);
        Widget side(String head, String sub, bool other) => Expanded(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.textDim.withValues(alpha: 0.4)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(head, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(sub, style: TextStyle(color: AppColors.textDim, fontSize: 12)),
                  const SizedBox(height: 6),
                  for (final d in diffs)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Text('${conflictFieldLabel(d.$1)}: ${conflictValue(d.$1, other ? d.$3 : d.$2)}'),
                    ),
                ]),
              ),
            );
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dieser Eintrag wurde auf zwei Geräten verschieden geändert: $what${summary.isEmpty ? '' : ' „$summary“'}.',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Es gilt die neuere Änderung. Die andere Fassung von $otherDevice (überschrieben am ${_when(c.createdAt)}) '
                  'ist hier aufgehoben.',
                  style: TextStyle(color: AppColors.textDim, fontSize: 12),
                ),
                const SizedBox(height: 8),
                if (diffs.isEmpty)
                  const Text('Beide Fassungen unterscheiden sich in nichts, was sich anzeigen lässt.')
                else ...[
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    side('Gilt jetzt', 'neuere Änderung', false),
                    const SizedBox(width: 8),
                    side('Andere Fassung', otherDevice, true),
                  ]),
                  const SizedBox(height: 6),
                  for (final d in diffs)
                    Text('Wenn Sie die andere übernehmen: ${conflictChange(d.$1, d.$2, d.$3)}',
                        style: TextStyle(color: AppColors.textDim, fontSize: 12)),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      onPressed: () => s.sync.dismiss(c),
                      child: const Text('Diese behalten'),
                    ),
                    OutlinedButton(
                      onPressed: () async {
                        await s.sync.restore(c);
                        if (context.mounted) toast(context, 'Die andere Fassung gilt jetzt.');
                      },
                      child: const Text('Andere übernehmen'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

Map<String, Object?> jsonDecodeMap(String s) =>
    Map<String, Object?>.from(jsonDecode(s) as Map);

/// Abgleich im WLAN: anbieten oder suchen.
class _LanCard extends StatefulWidget {
  const _LanCard({required this.onMessage});
  final void Function(String text, {bool bad}) onMessage;
  @override
  State<_LanCard> createState() => _LanCardState();
}

class _LanCardState extends State<_LanCard> {
  LanSyncServer? host;
  StreamSubscription<String>? sub;
  Timer? codeTimer;
  List<String> ips = [];
  String? code;
  String? hostLog;
  List<LanDevice>? found;
  bool searching = false;
  bool syncing = false;
  final addr = TextEditingController();

  @override
  void dispose() {
    codeTimer?.cancel();
    sub?.cancel();
    host?.stop();
    addr.dispose();
    super.dispose();
  }

  Future<void> _startHost() async {
    final s = Services.of(context);
    final server = LanSyncServer(s.sync, beforeApply: () async {
      await s.backup.create('vor-abgleich');
    });
    try {
      await server.start();
    } catch (e) {
      widget.onMessage('Anbieten nicht möglich: $e', bad: true);
      return;
    }
    sub = server.events.listen((m) {
      if (!mounted) return;
      // Nach jeder Kopplung gleich einen frischen Code zeigen (für den nächsten Abgleich).
      setState(() {
        hostLog = m;
        if (m.startsWith('Gekoppelt') && host != null) code = host!.newCode();
      });
    });
    codeTimer?.cancel();
    codeTimer = Timer.periodic(const Duration(minutes: 9), (_) {
      if (mounted && host != null) setState(() => code = host!.newCode());
    });
    final list = await localAddresses();
    if (!mounted) return;
    setState(() {
      host = server;
      ips = list;
      code = server.newCode();
      hostLog = null;
    });
  }

  Future<void> _stopHost() async {
    codeTimer?.cancel();
    await sub?.cancel();
    await host?.stop();
    if (mounted) {
      setState(() {
        host = null;
        code = null;
      });
    }
  }

  Future<void> _search() async {
    final s = Services.of(context);
    setState(() {
      searching = true;
      found = null;
    });
    try {
      final list = await LanSyncClient(s.sync).discover();
      if (mounted) setState(() => found = list);
    } finally {
      if (mounted) setState(() => searching = false);
    }
  }

  Future<void> _connectAddress() async {
    final text = addr.text.trim();
    if (text.isEmpty) return;
    final parts = text.split(':');
    try {
      final dev = await LanSyncClient(Services.of(context).sync)
          .hello(parts[0], parts.length > 1 ? int.tryParse(parts[1]) ?? lanPort : lanPort);
      await _sync(dev);
    } on LanException catch (e) {
      widget.onMessage(e.message, bad: true);
    }
  }

  Future<void> _sync(LanDevice dev) async {
    final s = Services.of(context);
    final client = LanSyncClient(s.sync, beforeApply: () async {
      await s.backup.create('vor-abgleich');
    });
    setState(() => syncing = true);
    try {
      try {
        final r = await client.syncWith(dev);
        _report(r);
      } on LanException catch (e) {
        if (!e.needsPairing) rethrow;
        if (!mounted) return;
        final code = await _askCode(dev);
        if (code == null) return;
        await client.pair(dev, code);
        _report(await client.syncWith(dev));
      }
    } on LanException catch (e) {
      widget.onMessage(e.message, bad: true);
    } catch (e) {
      widget.onMessage('Der Abgleich hat nicht geklappt: $e', bad: true);
    } finally {
      if (mounted) setState(() => syncing = false);
    }
  }

  void _report(LanSyncOutcome r) {
    final x = r.received;
    widget.onMessage(
        'Abgleich mit „${r.peerName}“ fertig: ${r.sentRows} Einträge gesendet, '
        '${x.added} neu und ${x.changed} geändert erhalten'
        '${x.conflicts > 0 ? ', ${x.conflicts} in der Konfliktliste' : ''}.');
  }

  Future<String?> _askCode(LanDevice dev) async {
    final c = TextEditingController();
    final r = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Mit „${dev.name}“ koppeln'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Geben Sie den 6-stelligen Code ein, der dort angezeigt wird. '
              'Das ist beim ersten Mal und nach jeder Pause von mehr als 30 Minuten nötig.'),
          const SizedBox(height: 10),
          TextField(
            controller: c,
            autofocus: true,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(labelText: 'Code'),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Abbrechen')),
          FilledButton(onPressed: () => Navigator.pop(ctx, c.text), child: const Text('Koppeln')),
        ],
      ),
    );
    c.dispose();
    return (r == null || r.trim().isEmpty) ? null : r.trim();
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Abgleich im WLAN',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Beide Geräte im selben WLAN. Ein Gerät bietet an, das andere sucht es und '
              'gleicht ab. Die Daten bleiben im Heimnetz. Dazu geben Sie den angezeigten Code ein, beim ersten Mal und wenn der letzte Abgleich länger als 30 Minuten her ist.'),
          const SizedBox(height: 12),
          if (host == null)
            OutlinedButton.icon(
              onPressed: _startHost,
              icon: const Icon(Icons.wifi_tethering),
              label: const Text('Abgleich anbieten'),
            )
          else ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(8)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Wird angeboten. Diese Seite bitte geöffnet lassen.',
                      style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.greenText)),
                  const SizedBox(height: 6),
                  Text(code == null ? 'Kopplung erfolgt.' : 'Code zum Koppeln: $code',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  Text(ips.isEmpty
                      ? 'Adresse nicht ermittelbar.'
                      : 'Adresse zum Eintippen: ${ips.first}:${host!.port}'),
                  if (hostLog != null) Text(hostLog!),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              OutlinedButton(
                  onPressed: () => setState(() => code = host!.newCode()),
                  child: const Text('Neuen Code zeigen')),
              TextButton(onPressed: _stopHost, child: const Text('Anbieten beenden')),
            ]),
            Text('Am PC fragt Windows beim ersten Mal, ob das Programm im Netz kommunizieren '
                'darf: bitte für „Privates Netzwerk“ erlauben.',
                style: TextStyle(fontSize: 12, color: AppColors.textDim)),
          ],
          const Divider(height: 28),
          FilledButton.icon(
            onPressed: (searching || syncing) ? null : _search,
            icon: searching
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.search),
            label: Text(searching ? 'Suche läuft …' : 'Geräte im WLAN suchen und abgleichen'),
          ),
          if (found != null && found!.isEmpty)
            Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('Kein Gerät gefunden. Läuft „Abgleich anbieten“ am anderen Gerät? '
                  'Sonst unten die Adresse eintippen.',
                  style: TextStyle(color: AppColors.textDim)),
            ),
          for (final d in found ?? const <LanDevice>[])
            Card(
              child: ListTile(
                leading: const Icon(Icons.devices),
                title: Text(d.name),
                subtitle: Text('${d.host}:${d.port}'),
                trailing: syncing
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Abgleichen'),
                onTap: syncing ? null : () => _sync(d),
              ),
            ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: TextField(
                controller: addr,
                decoration: const InputDecoration(labelText: 'Oder Adresse eintippen (z. B. 192.168.0.12)'),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(onPressed: syncing ? null : _connectAddress, child: const Text('Verbinden')),
          ]),
        ],
      ),
    );
  }
}


/// Fragt nach dem Abgleich-Passwort (null = abgebrochen).
Future<String?> askSyncPassword(BuildContext context, {bool wrong = false, bool repeat = false}) {
  final a = TextEditingController(), b = TextEditingController();
  String? error = wrong ? 'Das Passwort passt nicht zu dieser Datei.' : null;
  return showDialog<String>(
    context: context,
    builder: (d) => StatefulBuilder(
      builder: (d, setS) => AlertDialog(
        title: const Text('Abgleich-Passwort'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(repeat
              ? 'Dieses Passwort geben Sie auf PC und Handy gleich ein. Es schützt nur die Abgleich-Dateien.'
              : 'Die Datei ist verschlüsselt. Bitte das Abgleich-Passwort eingeben.'),
          const SizedBox(height: 10),
          TextField(
            controller: a,
            obscureText: true,
            autofocus: true,
            style: inputTextStyle,
            decoration: const InputDecoration(labelText: 'Abgleich-Passwort'),
          ),
          if (repeat) ...[
            const SizedBox(height: 10),
            TextField(
              controller: b,
              obscureText: true,
              style: inputTextStyle,
              decoration: const InputDecoration(labelText: 'Wiederholen'),
            ),
          ],
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(error!, style: TextStyle(color: AppColors.redText)),
            ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: const Text('Abbrechen')),
          FilledButton(
            onPressed: () {
              if (repeat && a.text.length < 8) {
                setS(() => error = 'Mindestens 8 Zeichen.');
              } else if (repeat && a.text != b.text) {
                setS(() => error = 'Die beiden Eingaben sind nicht gleich.');
              } else if (a.text.isNotEmpty) {
                Navigator.pop(d, a.text);
              }
            },
            child: const Text('OK'),
          ),
        ],
      ),
    ),
  );
}

class _SyncPasswordCard extends StatelessWidget {
  const _SyncPasswordCard({required this.onChanged});
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final s = Services.of(context);
    return FutureBuilder<String?>(
      future: s.sync.syncPassword(),
      builder: (context, snap) {
        final set = snap.data != null;
        return SectionCard(
          title: 'Abgleich-Passwort',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(set
                  ? 'Abgleich-Dateien werden verschlüsselt. Das Passwort ist auf diesem Gerät gespeichert und muss am anderen Gerät gleich sein.'
                  : 'Zurzeit sind Abgleich-Dateien NICHT verschlüsselt. Legen Sie ein Abgleich-Passwort fest und geben Sie es auf dem anderen Gerät ebenso ein. '
                      'Der Abgleich im WLAN ist unabhängig davon immer verschlüsselt.'),
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                FilledButton.icon(
                  icon: const Icon(Icons.key),
                  label: Text(set ? 'Passwort ändern' : 'Passwort festlegen'),
                  onPressed: () async {
                    final pw = await askSyncPassword(context, repeat: true);
                    if (pw == null) return;
                    await s.sync.setSyncPassword(pw);
                    onChanged();
                  },
                ),
                if (set)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.no_encryption_outlined),
                    label: const Text('Verschlüsselung ausschalten'),
                    onPressed: () async {
                      await s.sync.setSyncPassword(null);
                      onChanged();
                    },
                  ),
              ]),
            ],
          ),
        );
      },
    );
  }
}
