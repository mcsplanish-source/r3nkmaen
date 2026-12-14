import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../data/repo.dart';
import '../../data/work_repo.dart';
import '../../logic/konto_abgleich.dart';
import '../../logic/work.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../reiten/forms.dart';
import 'work_scope.dart';
import 'work_widgets.dart';

/// Einstellungsschlüssel: Stichtag des letzten stimmigen Abgleichs eines Kontos.
String kontoAbgestimmtKey(String konto) => 'kontoabgleich.$konto';

/// Stichtag der Übersicht: heute im laufenden Jahr, sonst der 31.12. des gewählten Jahres.
DateTime uebersichtStichtag(WorkData data, int year) =>
    year == data.today.year ? data.today : DateTime(year, 12, 31);

String _de(DateTime d) => dateFmt.format(d);

const _monate = ['Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember'];
String _monat(DateTime d) => '${_monate[d.month - 1]} ${d.year}';

String _isoDe(String? iso) {
  final d = iso == null ? null : DateTime.tryParse(iso);
  return d == null ? (iso ?? '') : dateFmt.format(d);
}

String _zeitDe(String? iso) {
  final d = iso == null ? null : DateTime.tryParse(iso)?.toLocal();
  if (d == null) return '';
  return '${dateFmt.format(d)} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

/// Karte „Konten im IST-Zustand“: Stände, Abgleich mit dem Zeitnachweis, Korrekturen und ihr Verlauf.
class KontenIstCard extends StatelessWidget {
  const KontenIstCard(this.data, this.year, {super.key});
  final WorkData data;
  final int year;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    final day = uebersichtStichtag(data, year);
    final verlauf = [for (final k in data.config.korrekturen) if (k.date.year == year) k].reversed.toList();
    return SectionCard(
      title: 'Konten im IST-Zustand',
      child: StreamBuilder<Map<String, String>>(
        stream: repo.watchSettings(),
        builder: (context, ss) {
          final settings = ss.data ?? const <String, String>{};
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Stand am ${_de(day)} (nur genommene Tage, ohne Planung)', style: TextStyle(fontSize: 12, color: AppColors.textDim)),
            const SizedBox(height: 6),
            WorkTable(
              columns: const ['Konto', 'Stand', 'Korrekturen', 'Abgestimmt'],
              rows: [
                for (final k in korrKonten)
                  [
                    k,
                    hhmm(data.calc.standAm(k, day)),
                    hhmm(data.config.aktiveKorrekturen.where((x) => x.konto == k && x.date.year == year).fold(0, (a, x) => a + x.minutes), sign: true),
                    (settings[kontoAbgestimmtKey(k)] ?? '').isEmpty ? '–' : _isoDe(settings[kontoAbgestimmtKey(k)]),
                  ],
                // Zusätzliche Anzeige wie im Zeitnachweis: volles Monatssoll schon am Monatsersten abgezogen.
                ['Stunden abzgl. Monatssoll', hhmm(data.calc.stundenNachMonatssollAm(day)), '', ''],
              ],
            ),
            const SizedBox(height: 4),
            Text(
                '„Stunden abzgl. Monatssoll“ ist das Stundenkonto, wenn das volle Monatssoll '
                '(${_monat(day)}: ${hhmm(data.calc.monatssoll(day))}) schon am Monatsersten abgezogen ist, so wie es manche '
                'Zeitnachweise zeigen. Noch abzuziehen wären ${hhmm(data.calc.restSollImMonat(day))}. Am Monatsende ist es '
                'derselbe Wert wie „Stundenkonto“. Nur zum Vergleich, die Rechnung bleibt unverändert.',
                style: TextStyle(fontSize: 12, color: AppColors.textDim)),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              FilledButton.icon(
                onPressed: () => showDialog<void>(context: context, builder: (_) => KontoAbgleichDialog(data: data, repo: repo, day: day)),
                icon: const Icon(Icons.fact_check_outlined),
                label: const Text('Mit Zeitnachweis abgleichen'),
              ),
              OutlinedButton.icon(
                onPressed: () => showDialog<void>(context: context, builder: (_) => KorrekturDialog(data: data, repo: repo, day: day)),
                icon: const Icon(Icons.edit_note),
                label: const Text('Korrektur eintragen'),
              ),
            ]),
            const SizedBox(height: 12),
            Text('Verlauf der Korrekturen $year', style: const TextStyle(fontWeight: FontWeight.bold)),
            if (verlauf.isEmpty) const Padding(padding: EdgeInsets.only(top: 4), child: Text('Keine Korrekturen eingetragen.')),
            for (final k in verlauf)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text('${_de(k.date)} · ${k.konto} · ${hhmm(k.minutes, sign: true)}',
                    style: k.storniert ? TextStyle(decoration: TextDecoration.lineThrough, color: AppColors.textDim) : null),
                subtitle: Text([
                  k.note,
                  if (k.zeitnachweis != null && k.berechnet != null)
                    'Abgleich: Zeitnachweis ${hhmm(k.zeitnachweis!)}, Programm vorher ${hhmm(k.berechnet!)}',
                  if (k.angelegt != null) 'eingetragen ${_zeitDe(k.angelegt)}',
                  if (k.storniert) 'storniert ${_zeitDe(k.stornoAm)}${(k.stornoGrund ?? '').isEmpty ? '' : ': ${k.stornoGrund}'}',
                ].join('\n')),
                trailing: k.storniert
                    ? null
                    : IconButton(
                        tooltip: 'Stornieren',
                        icon: const Icon(Icons.undo),
                        onPressed: () => showDialog<void>(context: context, builder: (_) => StornoDialog(data: data, repo: repo, k: k)),
                      ),
              ),
            const SizedBox(height: 4),
            Text('Korrekturen werden nie überschrieben. Eine falsche Korrektur stornieren Sie mit Grund; sie bleibt im Verlauf sichtbar.',
                style: TextStyle(fontSize: 12, color: AppColors.textDim)),
          ]);
        },
      ),
    );
  }
}

/// Abgleich mit dem Zeitnachweis: Stand eintragen, Differenz und mögliche Ursachen sehen.
class KontoAbgleichDialog extends StatefulWidget {
  const KontoAbgleichDialog({super.key, required this.data, required this.repo, required this.day});
  final WorkData data;
  final Repo repo;
  final DateTime day;
  @override
  State<KontoAbgleichDialog> createState() => _KontoAbgleichDialogState();
}

class _KontoAbgleichDialogState extends State<KontoAbgleichDialog> {
  String konto = korrKonten.first;
  late DateTime day = widget.day;
  final wert = TextEditingController();
  KontoAbgleich? result;
  bool saved = false;

  @override
  void dispose() {
    wert.dispose();
    super.dispose();
  }

  void _calc() {
    final v = parseHhmm(wert.text);
    setState(() {
      saved = false;
      result = v == null ? null : kontoAbgleich(widget.data.calc, konto, day, v);
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = result;
    final stand = widget.data.calc.standAm(konto, day);
    return AlertDialog(
      title: const Text('Mit Zeitnachweis abgleichen'),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: konto,
              decoration: const InputDecoration(labelText: 'Konto'),
              items: [for (final a in korrKonten) DropdownMenuItem(value: a, child: Text(a))],
              onChanged: (v) {
                konto = v ?? konto;
                _calc();
              },
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              icon: const Icon(Icons.event),
              label: Text('Stichtag: ${_de(day)}'),
              onPressed: () async {
                final d = await showDatePicker(context: context, initialDate: day, firstDate: DateTime(2020), lastDate: DateTime(2035, 12, 31));
                if (d != null) {
                  day = DateTime(d.year, d.month, d.day);
                  _calc();
                }
              },
            ),
            const SizedBox(height: 6),
            Text('Stand im Programm am Ende des Stichtags: ${hhmm(stand)}', style: TextStyle(color: AppColors.textDim)),
            if (konto == 'Stundenkonto')
              Text('Abzüglich Monatssoll (volles Soll schon am Monatsersten abgezogen): ${hhmm(widget.data.calc.stundenNachMonatssollAm(day))}',
                  style: TextStyle(color: AppColors.textDim)),
            const SizedBox(height: 10),
            TextBox(wert, 'Stand laut Zeitnachweis (hh:mm, z. B. -12:30)', onChanged: (_) => _calc()),
            if (r != null) ...[
              const SizedBox(height: 12),
              Text('Differenz (Zeitnachweis − Programm): ${hhmm(r.diff, sign: true)}',
                  style: TextStyle(fontWeight: FontWeight.bold, color: r.matches ? AppColors.petrolDark : AppColors.redText)),
              if (r.matches) const Text('Stimmt überein.'),
              if (r.diffNachMonatssoll != null)
                Text('Differenz zum Stand abzüglich Monatssoll: ${hhmm(r.diffNachMonatssoll!, sign: true)}',
                    style: TextStyle(fontWeight: FontWeight.bold, color: r.diffNachMonatssoll == 0 ? AppColors.petrolDark : AppColors.textDim)),
              if (r.matchesNachMonatssoll)
                const Text('Stimmt mit dem Stand abzüglich Monatssoll überein. Der Zeitnachweis zieht das Monatssoll schon am Monatsersten ab; '
                    'eine Korrektur ist nicht nötig.'),
              for (final c in r.causes) Padding(padding: const EdgeInsets.only(top: 6), child: Text('• $c')),
              if (r.recent.isNotEmpty) ...[
                const SizedBox(height: 10),
                const Text('Letzte Einträge bis zum Stichtag:', style: TextStyle(fontWeight: FontWeight.bold)),
                for (final l in r.recent) Text(l, style: const TextStyle(fontSize: 13)),
              ],
              if (saved) const Padding(padding: EdgeInsets.only(top: 8), child: Text('Als abgestimmt gespeichert.')),
            ],
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Schließen')),
        if (r != null && (r.matches || r.matchesNachMonatssoll) && !saved)
          FilledButton(
            onPressed: () async {
              await widget.repo.setSetting(kontoAbgestimmtKey(konto), isoDate(day));
              if (mounted) setState(() => saved = true);
            },
            child: const Text('Als abgestimmt merken'),
          ),
        if (r != null && !r.matches && !r.matchesNachMonatssoll)
          FilledButton(
            onPressed: () {
              final nav = Navigator.of(context);
              final ctx = nav.context;
              nav.pop();
              showDialog<void>(
                context: ctx,
                builder: (_) => KorrekturDialog(data: widget.data, repo: widget.repo, day: r.day, abgleich: r),
              );
            },
            child: const Text('Differenz als Korrektur buchen'),
          ),
      ],
    );
  }
}

/// Händische Korrektur mit Pflicht-Bemerkung und Plausibilitätsprüfung.
class KorrekturDialog extends StatefulWidget {
  const KorrekturDialog({super.key, required this.data, required this.repo, required this.day, this.abgleich});
  final WorkData data;
  final Repo repo;
  final DateTime day;
  final KontoAbgleich? abgleich;
  @override
  State<KorrekturDialog> createState() => _KorrekturDialogState();
}

class _KorrekturDialogState extends State<KorrekturDialog> {
  late String konto = widget.abgleich?.konto ?? korrKonten.first;
  late String? date = isoDate(widget.abgleich?.day ?? widget.day);
  late final min = TextEditingController(text: widget.abgleich == null ? '' : hhmm(widget.abgleich!.diff, sign: true));
  late final note = TextEditingController(text: widget.abgleich == null ? '' : 'Abgleich mit Zeitnachweis');
  bool busy = false;

  @override
  void dispose() {
    min.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.abgleich;
    final d = dayOfIso(date);
    final m = parseHhmm(min.text);
    final calc = widget.data.calc;
    final vorher = d == null ? null : calc.standAm(konto, d);
    final hints = (d == null || m == null || m == 0) ? const <String>[] : korrekturPruefen(calc, konto, d, m, heute: widget.data.today);
    final ok = d != null && m != null && m != 0 && note.text.trim().isNotEmpty;
    return AlertDialog(
      title: const Text('Korrektur eintragen'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (a != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('Aus dem Abgleich: Zeitnachweis ${hhmm(a.zeitnachweis)}, Programm ${hhmm(a.berechnet)} am ${_de(a.day)}.'),
              ),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: konto,
              decoration: const InputDecoration(labelText: 'Konto'),
              items: [for (final k in korrKonten) DropdownMenuItem(value: k, child: Text(k))],
              onChanged: a != null ? null : (x) => setState(() => konto = x ?? konto),
            ),
            const SizedBox(height: 10),
            DateField(label: 'Gilt ab (Datum)', value: date, firstYear: 2020, onChanged: (x) => setState(() => date = x ?? date)),
            const SizedBox(height: 10),
            TextBox(min, 'Korrektur (hh:mm, mit - für Abzug)', onChanged: (_) => setState(() {})),
            const SizedBox(height: 10),
            TextBox(note, 'Bemerkung (Pflicht, z. B. „laut Zeitnachweis 11/2026“)', onChanged: (_) => setState(() {})),
            if (vorher != null && m != null && m != 0) ...[
              const SizedBox(height: 10),
              Text('$konto am ${_de(d!)}: ${hhmm(vorher)} → ${hhmm(vorher + m)}', style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
            if (konto == 'Urlaub' || konto == 'Zusatzurlaub')
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                    konto == 'Urlaub' ? 'Die Korrektur wirkt auf den Jahresurlaub.' : 'Die Korrektur wirkt auf den aktuellen Zusatzurlaub.',
                    style: TextStyle(fontSize: 12, color: AppColors.textDim)),
              ),
            for (final h in hints)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('⚠ $h', style: TextStyle(color: AppColors.redText)),
              ),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
        FilledButton(
          onPressed: !ok || busy
              ? null
              : () async {
                  setState(() => busy = true);
                  final id = 'kk-${DateTime.now().microsecondsSinceEpoch}';
                  await widget.repo.putEntry(id, korrType, note.text.trim(), {
                    'date': date,
                    'konto': konto,
                    'min': m,
                    'angelegt': DateTime.now().toUtc().toIso8601String(),
                    if (a != null && a.konto == konto) 'zeitnachweis': a.zeitnachweis,
                    if (a != null && a.konto == konto) 'berechnet': a.berechnet,
                  });
                  if (a != null && a.konto == konto && date == isoDate(a.day) && m == a.diff) {
                    await widget.repo.setSetting(kontoAbgestimmtKey(konto), isoDate(a.day));
                  }
                  if (context.mounted) Navigator.pop(context);
                },
          child: Text(hints.isEmpty ? 'Speichern' : 'Trotzdem speichern'),
        ),
      ],
    );
  }
}

/// Storno einer Korrektur: Sie bleibt im Verlauf, zählt aber nicht mehr.
class StornoDialog extends StatefulWidget {
  const StornoDialog({super.key, required this.data, required this.repo, required this.k});
  final WorkData data;
  final Repo repo;
  final Korrektur k;
  @override
  State<StornoDialog> createState() => _StornoDialogState();
}

class _StornoDialogState extends State<StornoDialog> {
  final grund = TextEditingController();
  bool busy = false;

  @override
  void dispose() {
    grund.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final k = widget.k;
    return AlertDialog(
      title: const Text('Korrektur stornieren'),
      content: SizedBox(
        width: 420,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('${_de(k.date)} · ${k.konto} · ${hhmm(k.minutes, sign: true)}\n${k.note}'),
          const SizedBox(height: 10),
          TextBox(grund, 'Grund für das Storno (Pflicht)', onChanged: (_) => setState(() {})),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
        FilledButton(
          onPressed: grund.text.trim().isEmpty || busy
              ? null
              : () async {
                  setState(() => busy = true);
                  final raw = widget.data.raw.where((e) => e.id == k.id).firstOrNull;
                  final d = raw == null ? <String, Object?>{} : (jsonDecode(raw.data) as Map).cast<String, Object?>();
                  d['storno'] = {'am': DateTime.now().toUtc().toIso8601String(), 'grund': grund.text.trim()};
                  await widget.repo.putEntry(k.id, korrType, raw?.title ?? k.note, d);
                  if (context.mounted) Navigator.pop(context);
                },
          child: const Text('Stornieren'),
        ),
      ],
    );
  }
}

/// Plausibilitätshinweise zu einer Zuführung; true, wenn gespeichert werden soll.
Future<bool> zufuehrungOk(BuildContext context, WorkData data, DateTime day, String konto, int minutes, {int ohne = 0, DateTime? ohneAm}) async {
  final h = zufuehrungPruefen(data.calc, day, konto, minutes, ohne: ohne, ohneAm: ohneAm);
  if (h.isEmpty) return true;
  return confirm(context, '${h.join('\n\n')}\n\nTrotzdem speichern?', ok: 'Speichern');
}
