import 'package:material_ui/material_ui.dart';

import '../../data/urlaubsplan_repo.dart';
import '../../logic/urlaubsplan.dart';
import '../../logic/work.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../finanzen/fin_widgets.dart';
import '../reiten/forms.dart';
import 'work_scope.dart';
import '../../ui/rueckgaengig.dart';

/// Dienstarten, die als Urlaub geplant werden können (Konten und Dienstbefreiung).
List<String> urlaubsArten(WorkData data) => [
      for (final a in data.config.dienste)
        if (a.account != null || a.name == 'Dienstbefreiung') a.name
    ];

/// Karte „Urlaubsplanung“: benannte Pläne, die Tage als „Urlaub geplant“ eintragen.
class UrlaubsplanCard extends StatelessWidget {
  const UrlaubsplanCard(this.data, {super.key});
  final WorkData data;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return SectionCard(
      title: 'Urlaubsplanung',
      child: StreamBuilder<List<UrlaubsPlan>>(
        stream: repo.watchUrlaubsplaene(),
        builder: (context, snap) {
          final plaene = snap.data ?? const <UrlaubsPlan>[];
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
                'Planen Sie Urlaub mit Namen und Zeitraum. Vor dem Eintragen sehen Sie, wie viele Stunden das nach Dienstplan sind '
                'und was aus dem Stand PLAN und dem Verfall wird. Eingetragen wird „Urlaub geplant“; das IST-Konto bleibt unverändert, '
                'bis Sie den Plan auf „Genommen“ umstellen.',
                style: TextStyle(fontSize: 12, color: AppColors.textDim)),
            const SizedBox(height: 8),
            if (plaene.isEmpty) const Text('Noch keine Urlaubspläne.'),
            for (final p in plaene) _PlanTile(p, data),
            const SizedBox(height: 6),
            OutlinedButton.icon(
                onPressed: () => neuePlanung(context, data), icon: const Icon(Icons.add), label: const Text('Neue Planung')),
          ]);
        },
      ),
    );
  }
}

String _kurz(String iso) {
  final d = DateTime.tryParse(iso);
  return d == null ? iso : dateFmt.format(d);
}

class _PlanTile extends StatelessWidget {
  const _PlanTile(this.p, this.data);
  final UrlaubsPlan p;
  final WorkData data;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    final stunden = p.genommen ? null : planVorschau(data, p.days, p.art, eigene: p.days.toSet()).minuten;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold))),
            AmpelChip(p.genommen ? 'genommen' : 'geplant', level: p.genommen ? 0 : 1),
          ]),
          Text('${_kurz(p.from)} bis ${_kurz(p.to)} · ${p.art} · ${p.days.length} Tage${stunden == null ? '' : ' · ${hhmm(stunden)} Std.'}',
              style: TextStyle(color: AppColors.textDim, fontSize: 12)),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 4, children: [
            if (!p.genommen)
              FilledButton.tonalIcon(
                icon: const Icon(Icons.check),
                label: const Text('Als genommen eintragen'),
                onPressed: () async {
                  if (!await confirm(context,
                      'Plan „${p.name}“ als genommen eintragen? Die ${p.days.length} Tage werden zu ${p.art}, das IST-Konto wird belastet.',
                      ok: 'Eintragen')) {
                    return;
                  }
                  try {
                    final r = await repo.urlaubsplanNehmen(p);
                    if (context.mounted) {
                      toast(context, '${r.geaendert} Tage als genommen eingetragen${r.uebersprungen > 0 ? ', ${r.uebersprungen} mit anderem Dienst ausgelassen' : ''}.');
                    }
                  } catch (e) {
                    if (context.mounted) toast(context, 'Nicht möglich: $e');
                  }
                },
              ),
            OutlinedButton.icon(
              icon: const Icon(Icons.delete_outline),
              label: Text(p.genommen ? 'Plan entfernen' : 'Plan löschen'),
              onPressed: () async {
                final text = p.genommen
                    ? 'Plan „${p.name}“ aus der Liste entfernen? Die genommenen Tage bleiben im Kalender stehen.'
                    : 'Plan „${p.name}“ löschen? Die ${p.days.length} geplanten Tage werden wieder frei.';
                if (!await confirm(context, text, ok: 'Löschen')) return;
                try {
                  if (!context.mounted) return;
                  final r = await mitRueckgaengig(context, p.genommen ? 'Plan entfernt.' : 'Plan gelöscht.', () => repo.urlaubsplanLoeschen(p));
                  if (context.mounted) {
                    toast(context, p.genommen ? 'Plan entfernt.' : '${r.geaendert} Tage wieder frei${r.uebersprungen > 0 ? ' (${r.uebersprungen} waren schon anders)' : ''}.');
                  }
                } catch (e) {
                  if (context.mounted) toast(context, 'Nicht möglich: $e');
                }
              },
            ),
          ]),
        ]),
      ),
    );
  }
}

/// Dialog „Neue Planung“ mit Vorschau. Trägt bei „Planen“ die Tage als „Urlaub geplant“ ein.
Future<void> neuePlanung(BuildContext context, WorkData data) async {
  final repo = Services.of(context).repo;
  final arten = urlaubsArten(data);
  if (arten.isEmpty) {
    toast(context, 'Es gibt keine Urlaubsart. Legen Sie unter „Dienste & Einstellungen“ eine Dienstart mit Konto an.');
    return;
  }
  final name = TextEditingController();
  var from = DateTime(data.today.year, data.today.month, data.today.day), to = from;
  var art = arten.contains('Urlaub') ? 'Urlaub' : arten.first;
  var skipFree = true;
  final weekdays = <int>{1, 2, 3, 4, 5, 6, 7};
  final ok = await showDialog<List<String>>(
    context: context,
    builder: (c) => StatefulBuilder(builder: (c, setS) {
      Future<void> pick(bool isFrom) async {
        final d = await showDatePicker(context: c, initialDate: isFrom ? from : to, firstDate: DateTime(2020), lastDate: DateTime(2060));
        if (d == null) return;
        setS(() {
          if (isFrom) {
            from = d;
            if (to.isBefore(from)) to = d;
          } else {
            to = d;
            if (to.isBefore(from)) from = d;
          }
        });
      }

      final tage = planTage(data, from, to, weekdays, skipFree);
      final v = planVorschau(data, tage, art);
      final blockiert = tage.isEmpty || tage.length > 400 || v.belegt.isNotEmpty;
      return AlertDialog(
        title: const Text('Neue Urlaubsplanung'),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextBox(name, 'Name (z. B. Sommerurlaub)'),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: OutlinedButton(onPressed: () => pick(true), child: Text('Von ${dateFmt.format(from)}'))),
                const SizedBox(width: 8),
                Expanded(child: OutlinedButton(onPressed: () => pick(false), child: Text('Bis ${dateFmt.format(to)}'))),
              ]),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: art,
                decoration: const InputDecoration(labelText: 'Art'),
                items: [for (final n in arten) DropdownMenuItem(value: n, child: Text(n))],
                onChanged: (x) => setS(() => art = x ?? art),
              ),
              const SizedBox(height: 8),
              Text('Nur an diesen Wochentagen:', style: TextStyle(color: AppColors.textDim)),
              Wrap(spacing: 4, children: [
                for (var i = 1; i <= 7; i++)
                  FilterChip(
                    label: Text(weekdayShort[i - 1]),
                    selected: weekdays.contains(i),
                    onSelected: (x) => setS(() => x ? weekdays.add(i) : weekdays.remove(i)),
                  ),
              ]),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Freie Tage auslassen'),
                subtitle: const Text('Wochenenden und Feiertage ohne Soll'),
                value: skipFree,
                onChanged: (x) => setS(() => skipFree = x),
              ),
              const Divider(),
              Text('Vorschau', style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('${tage.length} ${tage.length == 1 ? 'Tag' : 'Tage'} · ${hhmm(v.minuten)} Std. nach Dienstplan'),
              for (final j in v.jahre)
                Text(
                    '${j.year}: Stand PLAN ${j.kontoName} ${hhmm(j.standVorher)} → ${hhmm(j.standNachher)}'
                    '${j.kontoName == 'Urlaub' ? ' · Verfall ${hhmm(j.verfallVorher)} → ${hhmm(j.verfallNachher)}' : ''}',
                    style: TextStyle(fontSize: 12, color: AppColors.textDim)),
              if (v.ueberzogen)
                Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: AmpelChip('Der Urlaub wäre im ${monthNames[v.jahre.firstWhere((j) => j.ueberzogenMonat != null).ueberzogenMonat! - 1]} überzogen.', level: 3)),
              if (v.belegt.isNotEmpty)
                Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                        '${v.belegt.length} ${v.belegt.length == 1 ? 'Tag ist' : 'Tage sind'} schon geplant (z. B. ${_kurz(v.belegt.first)}). '
                        'Bitte den Zeitraum ändern oder den anderen Plan zuerst löschen.',
                        style: TextStyle(color: AppColors.redText))),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
          FilledButton(
            onPressed: blockiert
                ? null
                : () {
                    if (name.text.trim().isEmpty) {
                      toast(c, 'Bitte einen Namen eingeben.');
                      return;
                    }
                    Navigator.pop(c, tage);
                  },
            child: const Text('Planen'),
          ),
        ],
      );
    }),
  );
  final title = name.text.trim();
  // Das Eingabefeld wird nicht sofort freigegeben: Der Dialog läuft noch aus.
  if (ok == null || !context.mounted) return;
  try {
    await repo.urlaubsplanAnlegen(name: title, from: from, to: to, art: art, tage: ok);
    if (context.mounted) toast(context, 'Geplant: $title (${ok.length} Tage).');
  } catch (e) {
    if (context.mounted) toast(context, 'Nicht möglich: $e');
  }
}
