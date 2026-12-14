import 'package:material_ui/material_ui.dart';

import '../logic/erinnerung_wahl.dart';
import '../ui/theme.dart';

/// Feld „Erinnerung“ für das Formular eines Termins oder einer Aufgabe.
/// [vorBeginn] erlaubt „Minuten vor dem Beginn“ (nur Termine mit Uhrzeit); sonst gibt es „Tage vorher um …“.
class ErinnerungFeld extends StatelessWidget {
  const ErinnerungFeld({
    super.key,
    required this.wert,
    required this.onChanged,
    required this.vorBeginn,
    this.hinweis,
  });

  final ErinnerungWahl wert;
  final ValueChanged<ErinnerungWahl> onChanged;
  final bool vorBeginn;

  /// Zusatzzeile unter dem Feld, zum Beispiel „wirkt erst mit Frist“.
  final String? hinweis;

  static const _standard = 'standard',
      _aus = 'aus',
      _vor = 'vor',
      _tage = 'tage';

  String get _art {
    final w = wert;
    if (w is ErinnerungAus) return _aus;
    if (w is ErinnerungVorher) return vorBeginn ? _vor : _standard;
    if (w is ErinnerungTage) return _tage;
    return _standard;
  }

  void _setArt(String art) {
    switch (art) {
      case _aus:
        onChanged(ErinnerungWahl.aus);
      case _vor:
        onChanged(wert is ErinnerungVorher ? wert : const ErinnerungVorher(30));
      case _tage:
        onChanged(
          wert is ErinnerungTage
              ? wert
              : const ErinnerungTage(0, ErinnerungWahl.standardMinute),
        );
      default:
        onChanged(ErinnerungWahl.standard);
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = wert;
    final art = _art;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        DropdownButtonFormField<String>(
          key: ValueKey('erinnerung-art-$art'),
          isExpanded: true,
          initialValue: art,
          decoration: const InputDecoration(labelText: 'Erinnerung'),
          items: [
            const DropdownMenuItem(
              value: _standard,
              child: Text('Standard laut Einstellungen'),
            ),
            const DropdownMenuItem(
              value: _aus,
              child: Text('Keine Erinnerung'),
            ),
            if (vorBeginn)
              const DropdownMenuItem(
                value: _vor,
                child: Text('Eine Zeit vor dem Beginn'),
              ),
            const DropdownMenuItem(
              value: _tage,
              child: Text('Am Tag oder Tage vorher, um …'),
            ),
          ],
          onChanged: (v) => _setArt(v ?? _standard),
        ),
        if (art == _vor && w is ErinnerungVorher) ...[
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            key: const ValueKey('erinnerung-minuten'),
            isExpanded: true,
            initialValue: w.minuten,
            decoration: const InputDecoration(labelText: 'Wie früh'),
            items: [
              for (final m in {
                ...ErinnerungWahl.vorlaufMinuten,
                w.minuten,
              }.toList()..sort())
                DropdownMenuItem(
                  value: m,
                  child: Text(
                    m == 0 ? 'Zum Beginn' : '${minutenText(m)} vorher',
                  ),
                ),
            ],
            onChanged: (v) => onChanged(ErinnerungVorher(v ?? w.minuten)),
          ),
        ],
        if (art == _tage && w is ErinnerungTage) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  key: const ValueKey('erinnerung-tage'),
                  isExpanded: true,
                  initialValue: w.tage,
                  decoration: const InputDecoration(labelText: 'Wann'),
                  items: [
                    for (final d in {
                      ...ErinnerungWahl.vorlaufTage,
                      w.tage,
                    }.toList()..sort())
                      DropdownMenuItem(
                        value: d,
                        child: Text(
                          d == 0
                              ? 'Am Tag selbst'
                              : d == 1
                              ? '1 Tag vorher'
                              : '$d Tage vorher',
                        ),
                      ),
                  ],
                  onChanged: (v) =>
                      onChanged(ErinnerungTage(v ?? w.tage, w.minute)),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                key: const ValueKey('erinnerung-zeit'),
                icon: const Icon(Icons.schedule, size: 18),
                label: Text('${uhrzeit(w.minute)} Uhr'),
                onPressed: () async {
                  final t = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay(
                      hour: w.minute ~/ 60,
                      minute: w.minute % 60,
                    ),
                  );
                  if (t != null) {
                    onChanged(ErinnerungTage(w.tage, t.hour * 60 + t.minute));
                  }
                },
              ),
            ],
          ),
        ],
        if (hinweis != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              hinweis!,
              style: TextStyle(fontSize: 12, color: AppColors.textDim),
            ),
          ),
      ],
    );
  }
}
