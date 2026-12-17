import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/reiten_repo.dart';
import '../../data/work_repo.dart';
import '../../logic/work.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../finanzen/fin_widgets.dart';
import '../reiten/forms.dart';
import 'konto_korrektur_ui.dart';
import 'today_tab.dart';
import 'urlaubsplan_ui.dart';
import 'work_scope.dart';
import 'work_widgets.dart';
import '../../ui/rueckgaengig.dart';

/// Urlaub und Konten: Urlaubskonto IST/PLAN, AZV, Langzeit-, Mehrarbeitskonto, Zuführungen.
class WorkLeaveTab extends StatefulWidget {
  const WorkLeaveTab({super.key});
  @override
  State<WorkLeaveTab> createState() => _WorkLeaveTabState();
}

class _WorkLeaveTabState extends State<WorkLeaveTab> {
  int year = DateTime.now().year.clamp(2026, 2035);

  @override
  Widget build(BuildContext context) {
    return WorkScope(builder: (context, data) {
      final y = data.year(year);
      final v = y.values;
      final ui = y.urlaubIst.last, up = y.urlaubPlan.last;
      final warn = urlaubVerfallHinweis(data, year);
      final over = y.urlaubPlan.indexWhere((u) => u.over > 0);
      final zufs = [
        for (final e in data.rawOf(zufType))
          if ((jsonDecode(e.data) as Map)['date'].toString().startsWith('$year')) e
      ]..sort((a, b) => (jsonDecode(a.data) as Map)['date'].toString().compareTo((jsonDecode(b.data) as Map)['date'].toString()));
      return ListView(padding: const EdgeInsets.all(12), children: [
        Align(alignment: Alignment.centerLeft, child: YearPick(year: year, onChanged: (i) => setState(() => year = i))),
        Wrap(spacing: 10, runSpacing: 10, children: [
          KpiTile('Urlaub Jahresanfang', hhmm(y.urlaubStartTotal)),
          KpiTile('Genommen', hhmm(y.urlaubTaken)),
          KpiTile('Geplant', hhmm(y.urlaubPlanned)),
          KpiTile('Stand IST', hhmm(ui.total), color: ui.total < 0 ? AppColors.redText : null),
          KpiTile('Stand PLAN', hhmm(up.total), color: up.total < 0 ? AppColors.redText : null),
        ]),
        if (warn != null) Padding(padding: const EdgeInsets.only(top: 10), child: AmpelChip(warn, level: 2)),
        if (over >= 0)
          Padding(
              padding: const EdgeInsets.only(top: 10),
              child: AmpelChip('Urlaub wäre im ${monthNames[over]} überzogen.', level: 3)),
        const SizedBox(height: 10),
        UrlaubsplanCard(data),
        SectionCard(
          title: 'Urlaubskonto je Monat',
          child: WorkTable(
            columns: const ['Monat', 'Genommen', 'Geplant', 'Rest VJ', 'Zus. VJ', 'Jahr', 'Zus. akt.', 'Stand IST', 'Stand PLAN', 'Verfall'],
            rows: [
              for (var m = 0; m < 12; m++)
                [
                  monthNames[m].substring(0, 3),
                  hhmm(y.months[m].urlaub),
                  hhmm(y.months[m].urlaubPlan),
                  hhmm(y.urlaubIst[m].standRest),
                  hhmm(y.urlaubIst[m].standZusVJ),
                  hhmm(y.urlaubIst[m].standJahr),
                  hhmm(y.urlaubIst[m].standZus),
                  hhmm(y.urlaubIst[m].total),
                  hhmm(y.urlaubPlan[m].total),
                  hhmm(y.urlaubIst[m].verfall),
                ],
            ],
          ),
        ),
        SectionCard(
          title: 'AZV, Langzeit- und Mehrarbeitskonto',
          child: WorkTable(
            columns: const ['Konto', 'Start', 'Zuführung', 'Genommen', 'Geplant', 'Stand IST', 'Stand PLAN'],
            rows: [
              for (final a in y.accounts.values)
                [a.name, hhmm(a.start), hhmm(a.transfers), hhmm(a.taken), hhmm(a.planned), hhmm(a.standIst), hhmm(a.standPlan)],
            ],
          ),
        ),
        KontenIstCard(data, year),
        if (y.azvVerfall > 0 || data.config.rules.azvVerfallAb <= year)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Text(
                y.azvVerfall > 0
                    ? 'AZV: Zum 31.12.$year verfallen ${hhmm(y.azvVerfall)}. Das Folgejahr beginnt bei 0 (oder mit dem eingetragenen Anfangsbestand).'
                    : 'AZV verfällt zum 31.12. jedes Jahres; für $year ist kein Rest übrig.',
                style: TextStyle(fontSize: 12, color: AppColors.textDim)),
          ),
        SectionCard(
          title: 'Hinweis',
          child: const Text('Verfall zum Stichtag: Urlaub (Rest + Jahresurlaub) und Zusatzurlaub (Rest Vorjahr + aktuell) werden auf die Grenzen gekappt, bei beiden zuerst der Rest aus dem Vorjahr.',
              style: TextStyle(fontSize: 12)),
        ),
        SectionCard(
          title: 'Zusatzurlaub (Nachtdienst)',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (y.zusMonthly) ...[
              Text('Monatliche Gutschrift: Stand am 1. Januar ${hhmm(v.zusAkt)}, danach kommt die Gutschrift jeweils zum 1. des Folgemonats '
                  '(Dezember zum 1. Januar des nächsten Jahres). Sie ist erst ab diesem Tag nutzbar.'),
              Text('Im Dezember verdient: ${hhmm(y.zusEarned[11])} (kommt am 01.01.${year + 1})', style: TextStyle(color: AppColors.textDim)),
              const SizedBox(height: 8),
              WorkTable(
                columns: const ['Monat', 'Nachtstunden', 'Anspruch', 'Verdient', 'Gebucht am', 'Gutschrift im Monat'],
                rows: [
                  for (var m = 0; m < 12; m++)
                    [
                      monthNames[m].substring(0, 3),
                      hhmm(y.zusAutoMonthNight[m]),
                      hhmm(y.zusAutoClaim[m]),
                      hhmm(y.zusEarned[m]),
                      m == 11 ? '01.01.${year + 1}' : '01.${(m + 2).toString().padLeft(2, '0')}.',
                      hhmm(y.urlaubIst[m].gutschrift),
                    ]
                ],
              ),
              const SizedBox(height: 4),
              Text('Den Startwert am 1. Januar oder eine Korrektur tragen Sie unter „Dienste & Einstellungen“ je Jahr ein. '
                  'Die monatliche Gutschrift stellen Sie unter Allgemein → Ändern ein.',
                  style: TextStyle(fontSize: 12, color: AppColors.textDim)),
            ] else ...[
              Text('Aktuell im Konto: ${hhmm(v.zusAkt)}'
                  '${(data.config.years[year]?.zusAuto ?? false) ? ' (automatisch berechnet)' : ' (von Hand eingetragen)'}'),
              Text('Berechnet aus den Nachtstunden: ${hhmm(y.zusAutoValue)}', style: TextStyle(color: AppColors.textDim)),
              const SizedBox(height: 8),
              WorkTable(
                columns: const ['Monat', 'Nachtstunden', 'Anspruch'],
                rows: [for (var m = 0; m < 12; m++) [monthNames[m].substring(0, 3), hhmm(y.zusAutoMonthNight[m]), hhmm(y.zusAutoClaim[m])]],
              ),
              const SizedBox(height: 4),
              Text('Automatik oder Handwert stellst du unter „Dienste & Einstellungen“ je Jahr ein.',
                  style: TextStyle(fontSize: 12, color: AppColors.textDim)),
            ],
          ]),
        ),
        SectionCard(
          title: 'Zuführungen $year',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (zufs.isEmpty) const Text('Keine Zuführungen eingetragen.'),
            for (final e in zufs)
              Builder(builder: (context) {
                final j = jsonDecode(e.data) as Map;
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text('${dateFmt.format(DateTime.parse(j['date'].toString()))} · ${j['konto']} · ${hhmm((j['min'] as num).round())}'),
                  subtitle: Text(e.title),
                  onTap: () => _editZuf(context, data, e),
                  trailing: IconButton(
                    tooltip: 'Löschen',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      final repo = Services.of(context).repo;
                      if (await confirm(context, 'Zuführung löschen?', ok: 'Löschen')) {
                        if (context.mounted) await mitRueckgaengig(context, 'Zuführung gelöscht.', () => repo.softDelete(repo.db.entries, e.id));
                      }
                    },
                  ),
                );
              }),
            const SizedBox(height: 6),
            OutlinedButton.icon(onPressed: () => _editZuf(context, data, null), icon: const Icon(Icons.add), label: const Text('Zuführung')),
          ]),
        ),
        const SizedBox(height: 40),
      ]);
    });
  }

  Future<void> _editZuf(BuildContext context, WorkData data, Entry? e) async {
    final repo = Services.of(context).repo;
    final j = e == null ? <String, dynamic>{} : jsonDecode(e.data) as Map<String, dynamic>;
    String? date = j['date']?.toString() ?? isoDate(DateTime(year, DateTime.now().year == year ? DateTime.now().month : 1, 1));
    var konto = (j['konto'] ?? 'AZV').toString();
    final min = TextEditingController(text: j['min'] == null ? '' : hhmm((j['min'] as num).round()));
    final note = TextEditingController(text: e?.title == 'Zuführung' ? '' : (e?.title ?? ''));
    await showDialog<void>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setS) => AlertDialog(
          title: Text(e == null ? 'Zuführung eintragen' : 'Zuführung ändern'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                DateField(label: 'Datum', value: date, onChanged: (d) => setS(() => date = d ?? date)),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: accountNames.contains(konto) ? konto : accountNames.first,
                  decoration: const InputDecoration(labelText: 'Konto'),
                  items: [for (final a in accountNames) DropdownMenuItem(value: a, child: Text(a))],
                  onChanged: (x) => setS(() => konto = x ?? konto),
                ),
                const SizedBox(height: 10),
                TextBox(min, 'Stunden (hh:mm)'),
                const SizedBox(height: 10),
                TextBox(note, 'Bemerkung'),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
            FilledButton(
              onPressed: () async {
                final m = parseHhmm(min.text);
                if (m == null || date == null) {
                  toast(c, 'Bitte Datum und Stunden (z. B. 8:00) angeben.');
                  return;
                }
                final alt = j['min'] is num ? (j['min'] as num).round() : 0;
                final altAm = dayOfIso(j['date']?.toString());
                if (!await zufuehrungOk(c, data, dayOfIso(date)!, konto, m, ohne: alt, ohneAm: altAm)) return;
                final id = e?.id ?? 'zf-${DateTime.now().microsecondsSinceEpoch}';
                await repo.putEntry(id, zufType, note.text.trim().isEmpty ? 'Zuführung' : note.text.trim(),
                    {'date': date, 'konto': konto, 'min': m});
                if (c.mounted) Navigator.pop(c);
              },
              child: const Text('Speichern'),
            ),
          ],
        ),
      ),
    );
    min.dispose();
    note.dispose();
  }
}
