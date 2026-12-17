import 'package:material_ui/material_ui.dart';

import '../logic/erinnerung.dart';
import '../logic/pc_erinnerung.dart';
import '../logic/phone_sync.dart';
import '../logic/uebersicht.dart';
import '../platform/phone_bridge.dart';
import '../ui/services.dart';
import 'erinnerung_dialog.dart';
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
  bool abendAn = false;
  int abendUm = erinnerungAbendStandard;
  bool ruheAn = false;
  bool privatAn = false;
  int ruheVon = ruhezeitVonStandard;
  int ruheBis = ruhezeitBisStandard;
  bool uebersichtAn = false;
  final teileAn = <String, bool>{
    kUebersichtHeute: true,
    kUebersichtMorgen: false,
    kUebersichtWoche: false,
    kUebersichtFinanzen: false,
    kUebersichtHinweise: true,
    kUebersichtSchnell: true,
  };

  /// Teile, die erst auf Wunsch erscheinen (gespeichert „1“ = an); alle anderen sind ohne Wert an.
  static const _ausVorgabe = {kUebersichtMorgen, kUebersichtWoche, kUebersichtFinanzen};
  List<String> reihenfolge = [...uebersichtStandardReihenfolge];
  String schrift = 'normal';
  String farbe = 'petrol';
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
      sync.abendMin,
      sync.ruhezeit,
      repo.localValue(kErinnerungAbendUm),
      repo.localValue(kErinnerungRuheVon),
      repo.localValue(kErinnerungRuheBis),
      for (final k in teileAn.keys) repo.localValue(k),
      repo.localValue(kUebersichtReihenfolge),
      repo.localValue(kWidgetSchrift),
      repo.localValue(kWidgetFarbe),
      sync.privatAn,
    ]);
    if (mounted) {
      setState(() {
        erinnerungen = r[0] as bool;
        widgetAn = r[1] as bool;
        vorlauf = r[2] as int;
        uebersichtAn = r[3] as bool;
        abendAn = r[4] != null;
        ruheAn = r[5] != null;
        abendUm = _minute(r[6] as String?, erinnerungAbendStandard);
        ruheVon = _minute(r[7] as String?, ruhezeitVonStandard);
        ruheBis = _minute(r[8] as String?, ruhezeitBisStandard);
        final keys = teileAn.keys.toList();
        for (var i = 0; i < keys.length; i++) {
          final v = r[9 + i] as String?;
          teileAn[keys[i]] = _ausVorgabe.contains(keys[i]) ? v == '1' : v != '0';
        }
        final n = 9 + keys.length;
        reihenfolge = uebersichtReihenfolge(r[n] as String?);
        final f = widgetFormat(schrift: r[n + 1] as String?, farbe: r[n + 2] as String?);
        schrift = f['schrift']!;
        farbe = f['farbe']!;
        privatAn = r[n + 3] as bool;
      });
    }
  }

  static int _minute(String? v, int standard) {
    final m = int.tryParse(v ?? '');
    return m != null && m >= 0 && m < 24 * 60 ? m : standard;
  }

  static String _hhmm(int m) => '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';

  Future<int?> _uhrzeit(int aktuell) async {
    final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: aktuell ~/ 60, minute: aktuell % 60));
    return t == null ? null : t.hour * 60 + t.minute;
  }

  /// Auf dem Handy gleich neu planen; am PC prüft die laufende App von selbst.
  Future<void> _planNeu() async {
    if (widget.bridge.available) await sync.run();
  }

  Future<void> _setAbend(bool an) async {
    await Services.of(context).repo.setLocalValue(kErinnerungAbend, an ? '1' : '0');
    if (mounted) setState(() => abendAn = an);
    await _planNeu();
  }

  Future<void> _setAbendUm() async {
    final m = await _uhrzeit(abendUm);
    if (m == null || !mounted) return;
    await Services.of(context).repo.setLocalValue(kErinnerungAbendUm, '$m');
    if (mounted) setState(() => abendUm = m);
    await _planNeu();
  }

  Future<void> _setRuhe(bool an) async {
    await Services.of(context).repo.setLocalValue(kErinnerungRuhe, an ? '1' : '0');
    if (mounted) setState(() => ruheAn = an);
    await _planNeu();
  }

  Future<void> _setRuheZeit({required bool von}) async {
    final m = await _uhrzeit(von ? ruheVon : ruheBis);
    if (m == null || !mounted) return;
    await Services.of(context).repo.setLocalValue(von ? kErinnerungRuheVon : kErinnerungRuheBis, '$m');
    if (mounted) setState(() => von ? ruheVon = m : ruheBis = m);
    await _planNeu();
  }

  Future<void> _setPrivat(bool an) async {
    await Services.of(context).repo.setLocalValue(kErinnerungPrivat, an ? '1' : '0');
    if (mounted) setState(() => privatAn = an);
    await _planNeu();
  }

  Future<void> _testPc() async {
    final e = Erinnerung(key: 'test', at: DateTime.now(), title: 'R3nkMän', text: 'So sehen Erinnerungen am PC aus.');
    await zeigeErinnerungen(context, [e]);
  }

  Future<void> _setErinnerungen(bool an) async {
    final repo = Services.of(context).repo;
    if (an && widget.bridge.available && !await widget.bridge.requestNotifications()) {
      if (mounted) {
        setState(() => hinweis = 'Ohne Erlaubnis kann die App nichts anzeigen. Bitte in den Handy-Einstellungen unter Apps → R3nkMän → Benachrichtigungen erlauben.');
      }
      return;
    }
    await repo.setLocalValue(kErinnerungen, an ? '1' : '0');
    if (an) await PcErinnerung(sync).eingeschaltet();
    if (mounted) {
      setState(() {
        erinnerungen = an;
        hinweis = null;
      });
    }
    await _planNeu();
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

  /// Verschiebt einen Teil der Übersicht um eine Stelle nach oben (-1) oder unten (+1).
  Future<void> _verschieben(String teil, int richtung) async {
    final neu = [...reihenfolge];
    final i = neu.indexOf(teil);
    final j = i + richtung;
    if (i < 0 || j < 0 || j >= neu.length) return;
    neu[i] = neu[j];
    neu[j] = teil;
    await Services.of(context).repo.setLocalValue(kUebersichtReihenfolge, neu.join(','));
    if (mounted) setState(() => reihenfolge = neu);
    await sync.run();
  }

  Future<void> _setFormat({String? schrift, String? farbe}) async {
    final repo = Services.of(context).repo;
    if (schrift != null) await repo.setLocalValue(kWidgetSchrift, schrift);
    if (farbe != null) await repo.setLocalValue(kWidgetFarbe, farbe);
    if (mounted) {
      setState(() {
        this.schrift = schrift ?? this.schrift;
        this.farbe = farbe ?? this.farbe;
      });
    }
    await sync.run();
  }

  static const _teilKey = {
    'heute': kUebersichtHeute,
    'morgen': kUebersichtMorgen,
    'woche': kUebersichtWoche,
    'finanzen': kUebersichtFinanzen,
    'hinweise': kUebersichtHinweise,
  };
  static const _teilText = {
    'heute': 'Heute (Dienst und Termine)',
    'morgen': 'Morgen (Dienst, Termine, Aufgaben)',
    'woche': 'Nächste 7 Tage (eine Zeile je Tag mit Dienst, Terminen, Aufgaben)',
    'finanzen': 'Finanzen des Monats (Beträge sichtbar auf dem Startbildschirm)',
    'hinweise': 'Hinweise (Aufgaben, TÜV/HU)',
  };

  Future<void> _setVorlauf(int v) async {
    await Services.of(context).repo.setLocalValue(kErinnerungVorlauf, '$v');
    if (mounted) setState(() => vorlauf = v);
    await _planNeu();
  }

  static String _label(int m) => m < 60 ? '$m Minuten' : (m == 60 ? '1 Stunde' : '${m ~/ 60} Stunden');

  @override
  Widget build(BuildContext context) {
    final handy = widget.bridge.available;
    if (!handy && !widget.bridge.desktop) return const SizedBox.shrink();
    return SectionCard(
      title: handy ? 'Erinnerungen und Widget' : 'Erinnerungen',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Erinnerungen als Benachrichtigung'),
          subtitle: Text(handy
              ? 'Termine, fällige Aufgaben und TÜV/HU, für die nächsten drei Wochen.'
              : 'Termine, fällige Aufgaben und TÜV/HU als Fenster, solange R3nkMän läuft. Wurde die App geschlossen, holt sie beim Start nach, was in den letzten 12 Stunden fällig wurde.'),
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
        if (erinnerungen ?? false) ...[
          SwitchListTile(
            key: const ValueKey('abendVorher'),
            contentPadding: EdgeInsets.zero,
            title: const Text('Abend vorher'),
            subtitle: const Text('Am Vorabend eine Übersicht über den nächsten Tag: Dienst, Termine, Aufgaben, TÜV/HU. Tage ohne Eintrag und ohne Dienst bleiben still.'),
            value: abendAn,
            onChanged: _setAbend,
          ),
          if (abendAn)
            Row(children: [
              const Expanded(child: Text('Uhrzeit am Vorabend')),
              OutlinedButton(key: const ValueKey('abendUm'), onPressed: _setAbendUm, child: Text('${_hhmm(abendUm)} Uhr')),
            ]),
          SwitchListTile(
            key: const ValueKey('ruhezeit'),
            contentPadding: EdgeInsets.zero,
            title: const Text('Ruhezeit'),
            subtitle: const Text('In dieser Zeit erscheint keine Erinnerung. Was hineinfällt, kommt am Ende der Ruhezeit. Ein Termin mit Uhrzeit meldet sich trotzdem rechtzeitig vor seinem Beginn.'),
            value: ruheAn,
            onChanged: _setRuhe,
          ),
          if (ruheAn)
            Row(children: [
              const Expanded(child: Text('Von … bis')),
              OutlinedButton(key: const ValueKey('ruheVon'), onPressed: () => _setRuheZeit(von: true), child: Text(_hhmm(ruheVon))),
              const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('bis')),
              OutlinedButton(key: const ValueKey('ruheBis'), onPressed: () => _setRuheZeit(von: false), child: Text('${_hhmm(ruheBis)} Uhr')),
            ]),
          if (handy)
            SwitchListTile(
              key: const ValueKey('sperrschutz'),
              contentPadding: EdgeInsets.zero,
              title: const Text('Inhalt auf dem Sperrbildschirm verbergen'),
              subtitle: const Text('Auf dem gesperrten Handy steht nur „R3nkMän – Erinnerung“. Titel und Text erscheinen erst nach dem Entsperren.'),
              value: privatAn,
              onChanged: _setPrivat,
            ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(handy
                ? 'Schlummern: In der Benachrichtigung „10 Min. später“ oder „1 Std. später“ antippen, dann meldet sie sich noch einmal.'
                : 'Schlummern: Im Erinnerungsfenster „In 10 Minuten erneut“ oder „In 1 Stunde erneut“ wählen.'),
          ),
        ],
        if (hinweis != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(hinweis!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
        if (handy) ...[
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
          subtitle: const Text('Zweites Widget mit Heute, Morgen, den nächsten 7 Tagen, Finanzen, Hinweisen und Schnellknöpfen. '
              'Jeder Teil lässt sich einzeln abschalten. Hinzufügen: Startbildschirm → Widgets → R3nkMän – Übersicht.'),
          value: uebersichtAn,
          onChanged: _setUebersicht,
        ),
        if (uebersichtAn) ...[
          for (final (i, teil) in reihenfolge.indexed)
            Row(children: [
              Expanded(
                child: CheckboxListTile(
                  contentPadding: const EdgeInsets.only(left: 12),
                  dense: true,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(_teilText[teil]!),
                  value: teileAn[_teilKey[teil]] ?? false,
                  onChanged: (v) => _setTeil(_teilKey[teil]!, v ?? false),
                ),
              ),
              IconButton(
                tooltip: 'Nach oben',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.arrow_upward),
                onPressed: i == 0 ? null : () => _verschieben(teil, -1),
              ),
              IconButton(
                tooltip: 'Nach unten',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.arrow_downward),
                onPressed: i == reihenfolge.length - 1 ? null : () => _verschieben(teil, 1),
              ),
            ]),
          CheckboxListTile(
            contentPadding: const EdgeInsets.only(left: 12),
            dense: true,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('Schnellknöpfe (＋ Termin, ＋ Aufgabe, ＋ Buchung), immer unten'),
            value: teileAn[kUebersichtSchnell] ?? false,
            onChanged: (v) => _setTeil(kUebersichtSchnell, v ?? false),
          ),
          if ((teileAn[kUebersichtMorgen] ?? false) || (teileAn[kUebersichtWoche] ?? false))
            const Padding(
              padding: EdgeInsets.only(left: 12, top: 2),
              child: Text('Das Widget zeigt höchstens 20 Zeilen und blättert nicht. Mit Morgen und den nächsten 7 Tagen '
                  'am besten groß ziehen (etwa 4 × 4 Felder). Ist „Morgen“ an, beginnen die 7 Tage übermorgen.'),
            ),
        ],
        if ((widgetAn ?? false) || uebersichtAn) ...[
          const Divider(),
          const Text('Darstellung der Widgets', style: TextStyle(fontWeight: FontWeight.w600)),
          Row(children: [
            const Expanded(child: Text('Schriftgröße')),
            DropdownButton<String>(
              key: const ValueKey('widgetSchrift'),
              value: schrift,
              items: [for (final e in widgetSchriften.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
              onChanged: (v) => v == null ? null : _setFormat(schrift: v),
            ),
          ]),
          Row(children: [
            const Expanded(child: Text('Hintergrund')),
            DropdownButton<String>(
              key: const ValueKey('widgetFarbe'),
              value: farbe,
              items: [for (final e in widgetFarben.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
              onChanged: (v) => v == null ? null : _setFormat(farbe: v),
            ),
          ]),
          const Text('Gilt für beide Widgets. Bei großer Schrift passen weniger Zeilen hinein; ziehen Sie das Widget dann größer.'),
        ],
        const SizedBox(height: 6),
        const Text(
          'Hinweis: Damit das Handy die Texte anzeigen kann, liegen sie (nur diese Tage) unverschlüsselt in der App. '
          'Ausschalten löscht sie sofort wieder.',
        ),
        ],
        const SizedBox(height: 10),
        OutlinedButton.icon(
          icon: const Icon(Icons.notifications_active_outlined),
          label: Text(handy ? 'Test-Erinnerung in 10 Sekunden' : 'Test-Erinnerung jetzt zeigen'),
          onPressed: () async {
            if (!handy) return _testPc();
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
