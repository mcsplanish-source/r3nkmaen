import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/reiten_repo.dart';
import '../../data/work_repo.dart';
import '../../logic/holidays.dart';
import '../../logic/work.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../reiten/forms.dart';
import 'rhythm_page.dart';
import 'work_scope.dart';
import 'work_widgets.dart';
import '../../ui/rueckgaengig.dart';

String _opt(int? m) => m == null ? '' : hhmm(m);

/// Dienste & Einstellungen: Jahreswerte, Rhythmus, Dienstarten, freie Tage, Zusatzurlaub-Regeln.
class WorkSettingsTab extends StatefulWidget {
  const WorkSettingsTab({super.key});
  @override
  State<WorkSettingsTab> createState() => _WorkSettingsTabState();
}

class _WorkSettingsTabState extends State<WorkSettingsTab> {
  int year = DateTime.now().year.clamp(2026, 2035);

  @override
  Widget build(BuildContext context) {
    return WorkScope(builder: (context, data) {
      final cfg = data.config;
      final yr = data.year(year);
      final v = yr.values;
      final yc = cfg.years[year];
      return ListView(padding: const EdgeInsets.all(12), children: [
        SectionCard(
          title: 'Werte je Jahr',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            YearPick(year: year, onChanged: (i) => setState(() => year = i)),
            Text('Stundenkonto Anfang ${hhmm(v.startMin, sign: true)} · Urlaub Rest VJ ${hhmm(v.restVJ)}, Zus. VJ ${hhmm(v.zusVJ)}, '
                'Jahr ${hhmm(v.jahr)}, Zus. akt. ${hhmm(v.zusAkt)}'),
            Text('AZV ${hhmm(v.azv)} · Langzeit ${hhmm(v.lzk)} · Mehrarbeit ${hhmm(v.mak)} · Stichtag Monat ${v.stichMonat} · '
                'Grenzen ${hhmm(v.grenze1)} / ${hhmm(v.grenze2)}'),
            Text(yc == null
                ? 'Für dieses Jahr sind keine Werte eingetragen; sie werden aus dem Vorjahr übernommen.'
                : 'Leer gelassene Felder werden aus dem Vorjahr übernommen.',
                style: TextStyle(color: AppColors.textDim, fontSize: 12)),
            const SizedBox(height: 8),
            OutlinedButton.icon(onPressed: () => _editYear(context, data), icon: const Icon(Icons.edit), label: Text('Werte $year ändern')),
          ]),
        ),
        SectionCard(
          title: 'Allgemein',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Tagessoll ${hhmm(cfg.tagessoll)} · Rhythmus: ${cfg.refYear} beginnt mit Tag ${cfg.refDay} des 10er-Zyklus'),
            Text('Zusatzurlaub: mind. ${hhmm(cfg.zusRules.minNightMin)} Nachtstunden je ${cfg.zusRules.weeks} Wochen, ab '
                '${cfg.zusRules.monthsBase} Monaten ${cfg.zusRules.baseDays} Tage, je weiterem Monat ${cfg.zusRules.extraDays} Tage'),
            Text(cfg.rules.kontoCapOn
                ? 'Stundenkonto-Kappung: max. ${hhmm(cfg.rules.kontoCap)} am ${cfg.rules.capDay}.${cfg.rules.capMonth}., '
                    'erstmals ${cfg.rules.kontoCapFirst}, danach alle ${cfg.rules.kontoCapEvery} Jahre'
                : 'Stundenkonto-Kappung: aus'),
            Text(cfg.rules.zusMonatlichAb > 0
                ? 'Zusatzurlaub wird ab ${cfg.rules.zusMonatlichAb} monatlich gutgeschrieben (zum 1. des Folgemonats).'
                : 'Zusatzurlaub: Jahreswert (monatliche Gutschrift aus)'),
            Text('AZV verfällt zum 31.12., erstmals ${cfg.rules.azvVerfallAb} · Voreinstellung Verfallgrenzen: '
                'Urlaub ${hhmm(cfg.rules.grenzeUrlaub)}, Zusatzurlaub ${hhmm(cfg.rules.grenzeZus)}'),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Zeitumstellung bei Nachtdiensten berücksichtigen'),
              subtitle: const Text('Nachtdienst in der Umstellungsnacht: Ende März 1 Std. weniger, Ende Oktober 1 Std. mehr '
                  '(Ist- und Nachtstunden). Gilt für Dienste mit mindestens 6 Nachtstunden am Tag ihres Beginns, nicht bei eingetragenen Stunden. Aus: feste Stunden wie bisher.'),
              value: cfg.rules.zeitumstellungNacht,
              onChanged: (v) => _setDstNacht(context, data, v),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(onPressed: () => _editGeneral(context, data), icon: const Icon(Icons.tune), label: const Text('Ändern')),
          ]),
        ),
        SectionCard(
          title: 'Rhythmus (10 Tage)',
          child: Column(children: [
            for (final z in cfg.zyklus)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text('${z.n}. ${z.label}'),
                subtitle: Text('${z.dienst} · ${hhmm(z.minutes)}'),
                trailing: const Icon(Icons.edit, size: 18),
                onTap: () => _editZyklus(context, data, z),
              ),
          ]),
        ),
        SectionCard(
          title: 'Neuer Rhythmus ab Stichtag',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Ändert sich der Schichtrhythmus, legen Sie ihn hier mit Datum und beliebiger Länge an. '
                'Vor dem Datum gilt weiter der bisherige Rhythmus, vergangene Zeiten ändern sich nicht.'),
            const SizedBox(height: 6),
            if (cfg.rhythms.isEmpty) Text('Bisher gibt es nur den Rhythmus oben (10 Tage).', style: TextStyle(color: AppColors.textDim)),
            for (final r in cfg.rhythms)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text('ab ${dateFmt.format(r.from)} · ${r.length} Tage'),
                subtitle: Text('Beginnt mit Tag ${r.startDay}${r.leapAdjust ? ' · mit Schalttag-Ausgleich' : ''} · ${r.tage.map((t) => t.dienst).toSet().join(', ')}'),
                trailing: const Icon(Icons.edit, size: 18),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => RhythmPage(data: data, existing: r))),
              ),
            const SizedBox(height: 6),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => RhythmPage(data: data))),
              icon: const Icon(Icons.add),
              label: const Text('Neuer Rhythmus'),
            ),
          ]),
        ),
        SectionCard(
          title: 'Dienstarten',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final d in cfg.dienste)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text('${d.name}${d.code.isEmpty ? '' : ' (${d.code})'}'),
                subtitle: Text([
                  switch (d.kind) { 'plan' => 'Gutschrift des Plan-Dienstes', 'soll' => 'Tagessoll', _ => hhmm(d.minutes) },
                  if (d.account != null) 'Konto: ${d.account}',
                  if (d.night != null && d.night! > 0) 'Nacht ${hhmm(d.night!)}',
                ].join(' · ')),
                trailing: const Icon(Icons.edit, size: 18),
                onTap: () => _editDienst(context, data, d),
              ),
            const SizedBox(height: 6),
            OutlinedButton.icon(onPressed: () => _editDienst(context, data, null), icon: const Icon(Icons.add), label: const Text('Dienstart')),
          ]),
        ),
        _holidayCard(context, data),
        _rangeCard(context, data, 'Eigene freie Tage', freeType, free: true),
        _rangeCard(context, data, 'Ferien', ferienType, free: false),
        const SizedBox(height: 40),
      ]);
    });
  }

  Widget _holidayCard(BuildContext context, WorkData data) {
    final cal = data.config.holidays;
    final active = [for (final r in cal.rules) if (r.dateIn(year) != null) r]..sort((a, b) => a.dateIn(year)!.compareTo(b.dateIn(year)!));
    return SectionCard(
      title: 'Feiertage $year',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Vorbelegt sind die bundesweiten Feiertage sowie der 24.12. und 31.12. (nur Soll-frei); Landesfeiertage ergänzen Sie hier. '
            'Sie können jeden Eintrag ändern, streichen oder neue ergänzen. Beim Speichern wählen Sie, ob es nur für das gewählte Jahr oder ab diesem Jahr gilt; frühere Jahre ändern sich nie.',
            style: TextStyle(fontSize: 12)),
        const SizedBox(height: 6),
        if (active.isEmpty) const Text('Für dieses Jahr sind keine Feiertage eingetragen.'),
        for (final r in active)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(r.name),
            subtitle: Text([
              '${weekdayShort[r.dateIn(year)!.weekday - 1]} ${dateFmt.format(r.dateIn(year)!)}',
              r.sollfrei ? 'Soll-frei' : 'mit Soll',
              if (!r.show) 'nicht im Kalender',
              if (r.fromYear != null || r.toYear != null) 'gültig ${r.fromYear ?? '…'} bis ${r.toYear ?? '…'}',
            ].join(' · ')),
            onTap: () => _editHoliday(context, r),
            trailing: IconButton(
              tooltip: 'Streichen',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _deleteHoliday(context, r),
            ),
          ),
        const SizedBox(height: 6),
        OutlinedButton.icon(onPressed: () => _editHoliday(context, null), icon: const Icon(Icons.add), label: const Text('Feiertag hinzufügen')),
      ]),
    );
  }

  /// Fragt, ob die Änderung nur für [year] oder ab [year] gelten soll. null = abgebrochen.
  Future<bool?> _askScope(BuildContext context, String was) => showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text('$was: für welche Jahre?'),
          content: Text('Frühere Jahre bleiben in jedem Fall unverändert.\n\nNur $year: davor und danach gilt weiter die bisherige Regel.\nAb $year: gilt ab $year und in allen folgenden Jahren.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
            OutlinedButton(onPressed: () => Navigator.pop(c, true), child: Text('Nur $year')),
            FilledButton(onPressed: () => Navigator.pop(c, false), child: Text('Ab $year')),
          ],
        ),
      );

  Future<void> _deleteHoliday(BuildContext context, HolidayRule r) async {
    final repo = Services.of(context).repo;
    final only = await _askScope(context, '„${r.name}“ streichen');
    if (only == null) return;
    await repo.saveHolidayRule(r, null, year, onlyThisYear: only);
  }

  Future<void> _editHoliday(BuildContext context, HolidayRule? r) async {
    final repo = Services.of(context).repo;
    final name = TextEditingController(text: r?.name ?? '');
    final month = TextEditingController(text: '${r?.month ?? 1}');
    final day = TextEditingController(text: '${r?.day ?? 1}');
    final offset = TextEditingController(text: '${r?.offset ?? 0}');
    var easter = r?.easter ?? false, sollfrei = r?.sollfrei ?? true, show = r?.show ?? true;
    final res = await showDialog<HolidayRule>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setS) => AlertDialog(
          title: Text(r == null ? 'Feiertag hinzufügen' : 'Feiertag ändern'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                TextBox(name, 'Bezeichnung'),
                const SizedBox(height: 8),
                DropdownButtonFormField<bool>(
                  initialValue: easter,
                  decoration: const InputDecoration(labelText: 'Datum'),
                  items: const [
                    DropdownMenuItem(value: false, child: Text('Festes Datum')),
                    DropdownMenuItem(value: true, child: Text('Abstand zu Ostersonntag')),
                  ],
                  onChanged: (x) => setS(() => easter = x ?? false),
                ),
                const SizedBox(height: 8),
                if (easter)
                  TextBox(offset, 'Tage nach Ostersonntag (z. B. -2 Karfreitag, 1 Ostermontag, 39 Himmelfahrt)')
                else
                  Row(children: [
                    Expanded(child: TextBox(day, 'Tag (1–31)')),
                    const SizedBox(width: 10),
                    Expanded(child: TextBox(month, 'Monat (1–12)')),
                  ]),
                SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Soll-frei'),
                    subtitle: const Text('Das Tagessoll in Arbeit entfällt'),
                    value: sollfrei,
                    onChanged: (x) => setS(() => sollfrei = x)),
                SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('In Kalendern als Feiertag zeigen'),
                    value: show,
                    onChanged: (x) => setS(() => show = x)),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
            FilledButton(
              onPressed: () {
                final m = int.tryParse(month.text.trim()), d = int.tryParse(day.text.trim()), o = int.tryParse(offset.text.trim().replaceAll('+', ''));
                if (name.text.trim().isEmpty ||
                    (easter && o == null) ||
                    (!easter && (m == null || d == null || m < 1 || m > 12 || d < 1 || d > 31))) {
                  toast(c, 'Bitte Bezeichnung und ein gültiges Datum angeben.');
                  return;
                }
                Navigator.pop(
                    c,
                    (r ?? const HolidayRule(id: '', name: '')).copyWith(
                        name: name.text.trim(), easter: easter, month: m ?? 1, day: d ?? 1, offset: o ?? 0, sollfrei: sollfrei, show: show));
              },
              child: const Text('Weiter'),
            ),
          ],
        ),
      ),
    );
    if (res == null || !context.mounted) return;
    final only = await _askScope(context, r == null ? 'Feiertag hinzufügen' : '„${r.name}“ ändern');
    if (only == null) return;
    await repo.saveHolidayRule(r, res, year, onlyThisYear: only);
  }

  Widget _rangeCard(BuildContext context, WorkData data, String title, String type, {required bool free}) {
    final es = data.rawOf(type)
      ..sort((a, b) => ((jsonDecode(a.data) as Map)['from'] ?? '').toString().compareTo(((jsonDecode(b.data) as Map)['from'] ?? '').toString()));
    return SectionCard(
      title: title,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (es.isEmpty) const Text('Keine Einträge.'),
        for (final e in es)
          Builder(builder: (context) {
            final j = jsonDecode(e.data) as Map;
            final a = DateTime.tryParse('${j['from']}'), b = DateTime.tryParse('${j['to']}');
            return ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(e.title),
              subtitle: Text(a == null ? '' : (b == null || b == a ? dateFmt.format(a) : '${dateFmt.format(a)} – ${dateFmt.format(b)}') +
                  (free && j['sollfrei'] == false ? ' · mit Soll' : '')),
              onTap: () => _editRange(context, type, free, e),
              trailing: IconButton(
                tooltip: 'Löschen',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final repo = Services.of(context).repo;
                  if (await confirm(context, '„${e.title}“ löschen?', ok: 'Löschen')) {
                    if (context.mounted) await mitRueckgaengig(context, 'Gelöscht.', () => repo.softDelete(repo.db.entries, e.id));
                  }
                },
              ),
            );
          }),
        const SizedBox(height: 6),
        OutlinedButton.icon(onPressed: () => _editRange(context, type, free, null), icon: const Icon(Icons.add), label: const Text('Hinzufügen')),
      ]),
    );
  }

  Future<void> _editRange(BuildContext context, String type, bool free, Entry? e) async {
    final repo = Services.of(context).repo;
    final j = e == null ? <String, dynamic>{} : jsonDecode(e.data) as Map<String, dynamic>;
    String? from = j['from']?.toString(), to = j['to']?.toString();
    var sollfrei = j['sollfrei'] != false;
    final name = TextEditingController(text: e?.title ?? '');
    await showDialog<void>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setS) => AlertDialog(
          title: Text(e == null ? 'Eintrag hinzufügen' : 'Eintrag ändern'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                TextBox(name, 'Bezeichnung'),
                const SizedBox(height: 10),
                DateField(label: 'Von', value: from, onChanged: (d) => setS(() => from = d)),
                const SizedBox(height: 6),
                DateField(label: 'Bis (leer = ein Tag)', value: to, onChanged: (d) => setS(() => to = d)),
                if (free)
                  SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Soll-frei'),
                      subtitle: const Text('An diesen Tagen entfällt das Tagessoll'),
                      value: sollfrei,
                      onChanged: (x) => setS(() => sollfrei = x)),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
            FilledButton(
              onPressed: () async {
                if (name.text.trim().isEmpty || from == null) {
                  toast(c, 'Bitte Bezeichnung und Datum angeben.');
                  return;
                }
                final end = (to == null || to!.compareTo(from!) < 0) ? from : to;
                await repo.putEntry(e?.id ?? '${type == freeType ? 'fr' : 'fe'}-${DateTime.now().microsecondsSinceEpoch}', type,
                    name.text.trim(), {'from': from, 'to': end, if (free) 'sollfrei': sollfrei});
                if (c.mounted) Navigator.pop(c);
              },
              child: const Text('Speichern'),
            ),
          ],
        ),
      ),
    );
    name.dispose();
  }

  Future<void> _setDstNacht(BuildContext context, WorkData data, bool on) async {
    final repo = Services.of(context).repo;
    final ex = data.raw.where((e) => e.id == 'wk-einst' && !e.deleted).firstOrNull;
    Map<String, Object?> d = {};
    if (ex != null) {
      try {
        d = (jsonDecode(ex.data) as Map).cast<String, Object?>();
      } catch (_) {}
    }
    d['dstNacht'] = on;
    await repo.putEntry('wk-einst', einstType, ex?.title ?? 'Einstellungen', d);
  }

  Future<void> _editGeneral(BuildContext context, WorkData data) async {
    final repo = Services.of(context).repo;
    final c = data.config, r = c.zusRules, t = c.rules;
    final res = await askFields(context, 'Allgemeine Einstellungen', [
      ('Tagessoll (hh:mm)', hhmm(c.tagessoll)),
      ('Rhythmus: Jahr des Ankers', '${c.refYear}'),
      ('Rhythmus: Zyklustag am 1. Januar dieses Jahres (1–10)', '${c.refDay}'),
      ('Zusatzurlaub: Nachtstunden je Zeitraum (hh:mm)', hhmm(r.minNightMin)),
      ('Zusatzurlaub: Wochen je Zeitraum', '${r.weeks}'),
      ('Zusatzurlaub: Monate bis zum Basisanspruch', '${r.monthsBase}'),
      ('Zusatzurlaub: Basisanspruch in Tagen', '${r.baseDays}'),
      ('Zusatzurlaub: je weiterer Monat in Tagen', '${r.extraDays}'),
      ('Zusatzurlaub: Stunden je Urlaubstag (hh:mm)', hhmm(r.dayMin)),
      ('Stundenkonto-Kappung aktiv (ja/nein)', t.kontoCapOn ? 'ja' : 'nein'),
      ('Stundenkonto-Kappung: Grenze (hh:mm)', hhmm(t.kontoCap)),
      ('Stundenkonto-Kappung: erstmals im Jahr', '${t.kontoCapFirst}'),
      ('Stundenkonto-Kappung: alle … Jahre (2 = ungerade Jahre ab 2027)', '${t.kontoCapEvery}'),
      ('Stundenkonto-Kappung: Stichtag Monat (1–12)', '${t.capMonth}'),
      ('Stundenkonto-Kappung: Stichtag Tag (1–31)', '${t.capDay}'),
      ('AZV verfällt zum 31.12., erstmals im Jahr', '${t.azvVerfallAb}'),
      ('Voreinstellung Verfallgrenze Urlaub (hh:mm)', hhmm(t.grenzeUrlaub)),
      ('Voreinstellung Verfallgrenze Zusatzurlaub (hh:mm)', hhmm(t.grenzeZus)),
      ('Zusatzurlaub monatlich gutschreiben ab Jahr (0 = aus)', '${t.zusMonatlichAb}'),
    ]);
    if (res == null) return;
    final soll = parseHhmm(res[0]), ry = int.tryParse(res[1]), rd = int.tryParse(res[2]);
    final mn = parseHhmm(res[3]), wk = int.tryParse(res[4]), mb = int.tryParse(res[5]);
    final bd = double.tryParse(res[6].replaceAll(',', '.')), ed = double.tryParse(res[7].replaceAll(',', '.'));
    final dm = parseHhmm(res[8]);
    final capOn = res[9].trim().toLowerCase() != 'nein';
    final cap = parseHhmm(res[10]), capFirst = int.tryParse(res[11]), capEvery = int.tryParse(res[12]);
    final capM = int.tryParse(res[13]), capD = int.tryParse(res[14]), azvAb = int.tryParse(res[15]);
    final g1 = parseHhmm(res[16]), g2 = parseHhmm(res[17]), zm = int.tryParse(res[18]);
    if ([soll, ry, rd, mn, wk, mb, bd, ed, dm, cap, capFirst, capEvery, capM, capD, azvAb, g1, g2, zm].contains(null) ||
        rd! < 1 || rd > 10 || capEvery! < 1 || capM! < 1 || capM > 12 || capD! < 1 || capD > 31) {
      if (context.mounted) toast(context, 'Bitte alle Felder gültig ausfüllen.');
      return;
    }
    await repo.putEntry('wk-einst', einstType, 'Einstellungen', {
      'tagessoll': soll, 'refYear': ry, 'refDay': rd,
      'zusMinNight': mn, 'zusWeeks': wk, 'zusMonthsBase': mb, 'zusBaseDays': bd, 'zusExtraDays': ed, 'zusDayMin': dm,
      'kontoCapOn': capOn, 'kontoCap': cap, 'kontoCapFirst': capFirst, 'kontoCapEvery': capEvery,
      'capMonth': capM, 'capDay': capD, 'azvVerfallAb': azvAb, 'grenzeUrlaub': g1, 'grenzeZus': g2, 'zusMonatlichAb': zm,
      'dstNacht': t.zeitumstellungNacht,
    });
  }

  Future<void> _editYear(BuildContext context, WorkData data) async {
    final repo = Services.of(context).repo;
    final yc = data.config.years[year] ?? const YearConfig();
    final ctr = {
      'startMin': TextEditingController(text: _opt(yc.startMin)),
      'restVJ': TextEditingController(text: _opt(yc.restVJ)),
      'zusVJ': TextEditingController(text: _opt(yc.zusVJ)),
      'jahr': TextEditingController(text: _opt(yc.jahr)),
      'zusAkt': TextEditingController(text: _opt(yc.zusAkt)),
      'azv': TextEditingController(text: _opt(yc.azv)),
      'lzk': TextEditingController(text: _opt(yc.lzk)),
      'mak': TextEditingController(text: _opt(yc.mak)),
      'grenze1': TextEditingController(text: _opt(yc.grenze1)),
      'grenze2': TextEditingController(text: _opt(yc.grenze2)),
      'stichMonat': TextEditingController(text: yc.stichMonat?.toString() ?? ''),
      'zusCorr': TextEditingController(text: yc.zusCorr == 0 ? '' : hhmm(yc.zusCorr, sign: true)),
    };
    var auto = yc.zusAuto;
    const labels = {
      'startMin': 'Stundenkonto Anfang (hh:mm, auch minus)',
      'restVJ': 'Urlaub Rest Vorjahr',
      'zusVJ': 'Zusatzurlaub Vorjahr',
      'jahr': 'Jahresurlaub',
      'zusAkt': 'Zusatzurlaub aktuell (nur bei „Manuell“; bei monatlicher Gutschrift: Startwert 1. Januar)',
      'azv': 'AZV Anfangsbestand',
      'lzk': 'Langzeitkonto Anfangsbestand',
      'mak': 'Mehrarbeitskonto Anfangsbestand',
      'grenze1': 'Verfallgrenze Urlaub (Stichtag)',
      'grenze2': 'Verfallgrenze Zusatzurlaub (Stichtag)',
      'stichMonat': 'Stichtag-Monat (1–12)',
      'zusCorr': 'Zusatzurlaub Korrektur (hh:mm, nur „Automatisch“)',
    };
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setS) => AlertDialog(
          title: Text('Werte $year'),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text('Leer = aus dem Vorjahr übernehmen. Zeiten als hh:mm, z. B. 8:00.',
                    style: TextStyle(fontSize: 12, color: AppColors.textDim)),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Zusatzurlaub manuell')),
                    ButtonSegment(value: true, label: Text('Automatisch')),
                  ],
                  selected: {auto},
                  onSelectionChanged: (s) => setS(() => auto = s.first),
                ),
                for (final k in labels.keys)
                  Padding(padding: const EdgeInsets.only(top: 10), child: TextBox(ctr[k]!, labels[k]!)),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Abbrechen')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Speichern')),
          ],
        ),
      ),
    );
    if (ok == true) {
      final out = <String, Object?>{};
      var bad = false;
      for (final k in labels.keys) {
        final t = ctr[k]!.text.trim();
        if (t.isEmpty) {
          out[k] = null;
          continue;
        }
        final x = k == 'stichMonat' ? int.tryParse(t) : parseHhmm(t);
        if (x == null || (k == 'stichMonat' && (x < 1 || x > 12))) bad = true;
        out[k] = x;
      }
      if (bad) {
        if (context.mounted) toast(context, 'Ein Wert war ungültig, nichts gespeichert.');
      } else {
        out['zusCorr'] = out['zusCorr'] ?? 0;
        out['zusAuto'] = auto;
        await repo.putEntry('wk-jahr-$year', jahrType, '$year', out);
      }
    }
    for (final c in ctr.values) {
      c.dispose();
    }
  }

  Future<void> _editZyklus(BuildContext context, WorkData data, ZyklusTag z) async {
    final repo = Services.of(context).repo;
    var dienst = z.dienst;
    final min = TextEditingController(text: hhmm(z.minutes));
    final names = [for (final d in data.config.dienste) d.name];
    await showDialog<void>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setS) => AlertDialog(
          title: Text('${z.n}. ${z.label}'),
          content: SizedBox(
            width: 420,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: names.contains(dienst) ? dienst : null,
                decoration: const InputDecoration(labelText: 'Dienst'),
                items: [for (final n in names) DropdownMenuItem(value: n, child: Text(n))],
                onChanged: (x) => setS(() => dienst = x ?? dienst),
              ),
              const SizedBox(height: 10),
              TextBox(min, 'Stunden an diesem Tag (hh:mm)'),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
            FilledButton(
              onPressed: () async {
                final m = parseHhmm(min.text);
                if (m == null) {
                  toast(c, 'Bitte Stunden als hh:mm angeben.');
                  return;
                }
                await repo.putEntry('wk-zyklus-${z.n}', zyklusType, z.label, {'n': z.n, 'dienst': dienst, 'min': m});
                if (c.mounted) Navigator.pop(c);
              },
              child: const Text('Speichern'),
            ),
          ],
        ),
      ),
    );
    min.dispose();
  }

  Future<void> _editDienst(BuildContext context, WorkData data, Dienstart? d) async {
    final repo = Services.of(context).repo;
    final name = TextEditingController(text: d?.name ?? '');
    final code = TextEditingController(text: d?.code ?? '');
    final min = TextEditingController(text: hhmm(d?.minutes ?? 0));
    final credit = TextEditingController(text: hhmm(d?.credit ?? 0));
    final night = TextEditingController(text: _opt(d?.night));
    var kind = d?.kind ?? 'min';
    String? account = d?.account;
    await showDialog<void>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setS) => AlertDialog(
          title: Text(d == null ? 'Neue Dienstart' : d.name),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (d == null) ...[TextBox(name, 'Name'), const SizedBox(height: 10)],
                TextBox(code, 'Kürzel'),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: kind,
                  decoration: const InputDecoration(labelText: 'Stunden'),
                  items: const [
                    DropdownMenuItem(value: 'min', child: Text('Feste Stunden')),
                    DropdownMenuItem(value: 'plan', child: Text('Gutschrift des Plan-Dienstes')),
                    DropdownMenuItem(value: 'soll', child: Text('Tagessoll')),
                  ],
                  onChanged: (x) => setS(() => kind = x ?? kind),
                ),
                if (kind == 'min') ...[const SizedBox(height: 10), TextBox(min, 'Feste Stunden (hh:mm)')],
                const SizedBox(height: 10),
                TextBox(credit, 'Gutschrift, wenn als Plan-Dienst (hh:mm)'),
                const SizedBox(height: 10),
                DropdownButtonFormField<String?>(
                  isExpanded: true,
                  initialValue: account,
                  decoration: const InputDecoration(labelText: 'Bucht auf Konto'),
                  items: [
                    const DropdownMenuItem<String?>(value: null, child: Text('kein Konto')),
                    for (final a in accountNames) DropdownMenuItem<String?>(value: a, child: Text(a)),
                  ],
                  onChanged: (x) => setS(() => account = x),
                ),
                const SizedBox(height: 10),
                TextBox(night, 'Nachtstunden 20–6 Uhr (hh:mm, leer = unbekannt)'),
              ]),
            ),
          ),
          actions: [
            if (d != null)
              TextButton(
                onPressed: () async {
                  if (await confirm(c, '„${d.name}“ löschen? Bereits eingetragene Tage behalten ihren Namen.', ok: 'Löschen')) {
                    if (c.mounted) await mitRueckgaengig(c, 'Dienst gelöscht.', () => repo.softDelete(repo.db.entries, 'wk-dienst-${d.name}'));
                    if (c.mounted) Navigator.pop(c);
                  }
                },
                child: const Text('Löschen'),
              ),
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
            FilledButton(
              onPressed: () async {
                final n = d?.name ?? name.text.trim();
                final m = parseHhmm(min.text), cr = parseHhmm(credit.text);
                final nt = night.text.trim().isEmpty ? null : parseHhmm(night.text);
                if (n.isEmpty || m == null || cr == null || (night.text.trim().isNotEmpty && nt == null)) {
                  toast(c, 'Bitte Name und Zeiten (hh:mm) prüfen.');
                  return;
                }
                if (d == null && data.config.dienst(n) != null) {
                  toast(c, 'Diese Dienstart gibt es schon.');
                  return;
                }
                await repo.putEntry(
                    'wk-dienst-$n',
                    dienstType,
                    n,
                    dienstData(
                        Dienstart(name: n, code: code.text.trim(), kind: kind, minutes: m, credit: cr, account: account, night: nt),
                        d?.order ?? data.config.dienste.length));
                if (c.mounted) Navigator.pop(c);
              },
              child: const Text('Speichern'),
            ),
          ],
        ),
      ),
    );
    for (final x in [name, code, min, credit, night]) {
      x.dispose();
    }
  }
}
