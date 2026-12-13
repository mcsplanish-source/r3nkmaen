import 'package:material_ui/material_ui.dart';

import '../logic/phone_sync.dart';
import '../logic/uebersicht.dart';
import '../platform/phone_bridge.dart';
import '../ui/services.dart';
import '../ui/widgets.dart';

/// Einstellungen (nur Android): Erinnerungen als Benachrichtigung und Inhalte im Handy-Widget.
/// Beides ist zunächst aus, denn die Texte liegen dann außerhalb der verschlüsselten Datenbank.
class PhoneCard extends StatefulWidget {
  const PhoneCard({super.key, this.bridge = const PhoneBridge()});
  final PhoneBridge bridge;

  @override
  State<PhoneCard> createState() => _PhoneCardState();
}

class _PhoneCardState extends State<PhoneCard> {
  bool? erinnerungen;
  bool? widgetAn;
  int vorlauf = 30;
  bool uebersichtAn = false;
  final teileAn = <String, bool>{kUebersichtHeute: true, kUebersichtFinanzen: false, kUebersichtHinweise: true, kUebersichtSchnell: true};
  String? hinweis;
  late PhoneSync sync;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    sync = PhoneSync(Services.of(context).repo, bridge: widget.bridge);
    if (erinnerungen == null) _laden();
  }

  Future<void> _laden() async {
    final repo = Services.of(context).repo;
    final r = await Future.wait<Object?>([
      sync.erinnerungenAn,
      sync.widgetAn,
      sync.vorlauf,
      sync.uebersichtAn,
      for (final k in teileAn.keys) repo.localValue(k),
    ]);
    if (mounted) {
      setState(() {
        erinnerungen = r[0] as bool;
        widgetAn = r[1] as bool;
        vorlauf = r[2] as int;
        uebersichtAn = r[3] as bool;
        final keys = teileAn.keys.toList();
        for (var i = 0; i < keys.length; i++) {
          final v = r[4 + i] as String?;
          teileAn[keys[i]] = keys[i] == kUebersichtFinanzen ? v == '1' : v != '0';
        }
      });
    }
  }

  Future<void> _setErinnerungen(bool an) async {
    final repo = Services.of(context).repo;
    if (an && !await widget.bridge.requestNotifications()) {
      if (mounted) {
        setState(() => hinweis = 'Ohne Erlaubnis kann die App nichts anzeigen. Bitte in den Handy-Einstellungen unter Apps → R3nkMän → Benachrichtigungen erlauben.');
      }
      return;
    }
    await repo.setLocalValue(kErinnerungen, an ? '1' : '0');
    if (mounted) {
      setState(() {
        erinnerungen = an;
        hinweis = null;
      });
    }
    await sync.run();
  }

  Future<void> _setWidget(bool an) async {
    await Services.of(context).repo.setLocalValue(kWidgetInhalt, an ? '1' : '0');
    if (mounted) setState(() => widgetAn = an);
    await sync.run();
  }

  Future<void> _setUebersicht(bool an) async {
    await Services.of(context).repo.setLocalValue(kUebersicht, an ? '1' : '0');
    if (mounted) setState(() => uebersichtAn = an);
    await sync.run();
  }

  Future<void> _setTeil(String key, bool an) async {
    await Services.of(context).repo.setLocalValue(key, an ? '1' : '0');
    if (mounted) setState(() => teileAn[key] = an);
    await sync.run();
  }

  Future<void> _setVorlauf(int v) async {
    await Services.of(context).repo.setLocalValue(kErinnerungVorlauf, '$v');
    if (mounted) setState(() => vorlauf = v);
    await sync.run();
  }

  static String _label(int m) => m < 60 ? '$m Minuten' : (m == 60 ? '1 Stunde' : '${m ~/ 60} Stunden');

  @override
  Widget build(BuildContext context) {
    if (!widget.bridge.available) return const SizedBox.shrink();
    return SectionCard(
      title: 'Erinnerungen und Widget',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Erinnerungen als Benachrichtigung'),
          subtitle: const Text('Termine, fällige Aufgaben und TÜV/HU, für die nächsten drei Wochen.'),
          value: erinnerungen ?? false,
          onChanged: erinnerungen == null ? null : _setErinnerungen,
        ),
        if (erinnerungen ?? false)
          Row(children: [
            const Expanded(child: Text('Vor Terminen mit Uhrzeit')),
            DropdownButton<int>(
              value: vorlauf,
              items: [for (final m in erinnerungVorlaeufe) DropdownMenuItem(value: m, child: Text(_label(m)))],
              onChanged: (v) => v == null ? null : _setVorlauf(v),
            ),
          ]),
        if (erinnerungen ?? false)
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text('Ganztägige Termine und Aufgaben melden sich um 8:00 Uhr, TÜV/HU auch eine Woche vorher.'),
          ),
        if (hinweis != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(hinweis!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
        const Divider(),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Inhalte im Handy-Widget'),
          subtitle: const Text('Dienst und Termine von heute auf dem Startbildschirm. Das Widget fügen Sie dort selbst hinzu: Widgets → R3nkMän.'),
          value: widgetAn ?? false,
          onChanged: widgetAn == null ? null : _setWidget,
        ),
        const Divider(),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Widget „Übersicht“'),
          subtitle: const Text('Zweites Widget mit Heute, Finanzen, Hinweisen und Schnellknöpfen. Hinzufügen: Startbildschirm → Widgets → R3nkMän – Übersicht.'),
          value: uebersichtAn,
          onChanged: _setUebersicht,
        ),
        if (uebersichtAn) ...[
          for (final (key, text) in [
            (kUebersichtHeute, 'Heute (Dienst und Termine)'),
            (kUebersichtFinanzen, 'Finanzen des Monats (Beträge sichtbar auf dem Startbildschirm)'),
            (kUebersichtHinweise, 'Hinweise (Aufgaben, TÜV/HU)'),
            (kUebersichtSchnell, 'Schnellknöpfe (＋ Termin, ＋ Aufgabe, ＋ Buchung)'),
          ])
            CheckboxListTile(
              contentPadding: const EdgeInsets.only(left: 12),
              dense: true,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(text),
              value: teileAn[key] ?? false,
              onChanged: (v) => _setTeil(key, v ?? false),
            ),
        ],
        const SizedBox(height: 6),
        const Text(
          'Hinweis: Damit das Handy die Texte anzeigen kann, liegen sie (nur diese Tage) unverschlüsselt in der App. '
          'Ausschalten löscht sie sofort wieder.',
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          icon: const Icon(Icons.notifications_active_outlined),
          label: const Text('Test-Erinnerung in 10 Sekunden'),
          onPressed: () async {
            if (!await widget.bridge.requestNotifications()) {
              if (mounted) setState(() => hinweis = 'Benachrichtigungen sind für die App nicht erlaubt.');
              return;
            }
            await widget.bridge.test();
          },
        ),
      ]),
    );
  }
}
