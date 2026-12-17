import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/finance_repo.dart';
import '../../logic/finance.dart';
import '../../logic/recurring.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../reiten/forms.dart';
import 'bookings_page.dart' show openBooking;
import 'fin_widgets.dart';
import '../../ui/rueckgaengig.dart';

/// Vorlagen für Buchungen, die sich regelmäßig wiederholen (Miete, Versicherung, Abos).
class RecurringCard extends StatelessWidget {
  const RecurringCard({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return StreamBuilder<List<Entry>>(
      stream: repo.watchRecurring(),
      builder: (context, snap) {
        final list = snap.data ?? const <Entry>[];
        return SectionCard(
          title: 'Wiederkehrende Buchungen',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
                'Aus jeder Vorlage legt die App die Buchungen des laufenden Monats ab dem Monatsersten als geplante Buchungen an. '
                'Eine einzelne Regelbuchung löschen Sie in der Buchung selbst: Dann fällt nur dieser Termin weg, die Serie läuft weiter. '
                'Künftige Termine lassen Sie in der Vorlage mit „Termin auslassen“ aus. '
                'Den echten Buchungstag können Sie in der Buchung selbst ändern; die nächsten Termine bleiben nach der Regel. '
                'Ob geplante Buchungen schon zählen, stellen Sie unter Übersicht oder Konten ein.',
                style: TextStyle(color: AppColors.textDim, fontSize: 12)),
            const SizedBox(height: 6),
            const _OpenTerms(),
            if (list.isEmpty) const Text('Noch keine Vorlagen.'),
            for (final e in list) _tile(context, e),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                  onPressed: () => _edit(context, null),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Vorlage')),
            ),
          ]),
        );
      },
    );
  }

  Widget _tile(BuildContext context, Entry e) {
    final d = jsonDecode(e.data) as Map;
    final every = RecEvery.values.firstWhere((x) => x.name == d['every'], orElse: () => RecEvery.monthly);
    final w = (d['weeks'] as num?)?.toInt() ?? 1;
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(e.title),
      subtitle: Text([
        every == RecEvery.weeks ? 'alle $w Wochen' : recEveryLabels[every]!,
        'ab ${dateFmt.format(DateTime.parse(d['start'].toString()))}',
        if ((d['end'] ?? '').toString().isNotEmpty) 'bis ${dateFmt.format(DateTime.parse(d['end'].toString()))}',
        if ((d['account'] ?? '').toString().isNotEmpty) d['account'].toString(),
      ].join(' · ')),
      trailing: Text(fmtEur((d['amount'] as num?)?.toDouble() ?? 0), style: const TextStyle(fontWeight: FontWeight.w600)),
      onTap: () => _edit(context, e),
    );
  }

  Future<void> _edit(BuildContext context, Entry? e) async {
    final repo = Services.of(context).repo;
    final d = e == null ? <String, dynamic>{} : jsonDecode(e.data) as Map<String, dynamic>;
    final name = TextEditingController(text: e?.title ?? '');
    final amount = TextEditingController(text: d['amount'] == null ? '' : fmtNum((d['amount'] as num).toDouble(), digits: 2));
    final note = TextEditingController(text: (d['note'] ?? '').toString());
    final weeks = TextEditingController(text: ((d['weeks'] as num?)?.toInt() ?? 2).toString());
    var kind = (d['kind'] ?? kindExpense).toString();
    var every = RecEvery.values.firstWhere((x) => x.name == d['every'], orElse: () => RecEvery.monthly);
    String? account = d['account'] as String?, toAccount = d['toAccount'] as String?;
    String? category = d['category'] as String?, sub = d['sub'] as String?;
    String? start = d['start'] as String? ?? isoDate(DateTime.now());
    String? end = (d['end'] ?? '').toString().isEmpty ? null : d['end'].toString();
    final skips = <String>[
      for (final x in (d['skip'] as List?) ?? const []) x.toString(),
    ]..sort();
    String? error;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) {
          final transfer = kind == kindTransfer;
          Widget gap(Widget w) => Padding(padding: const EdgeInsets.only(bottom: 10), child: w);
          return AlertDialog(
            title: Text(e == null ? 'Neue Vorlage' : 'Vorlage ändern'),
            content: SizedBox(
              width: 420,
              child: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  gap(TextBox(name, 'Name (z. B. Miete)', autofocus: e == null)),
                  gap(SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: kindExpense, label: Text('Ausgabe')),
                      ButtonSegment(value: kindIncome, label: Text('Einnahme')),
                      ButtonSegment(value: kindTransfer, label: Text('Transfer')),
                    ],
                    selected: {kind},
                    onSelectionChanged: (v) => setS(() => kind = v.first),
                  )),
                  gap(TextBox(amount, 'Betrag in €', number: true)),
                  gap(ChoiceField(label: transfer ? 'Von Konto' : 'Konto', listKey: 'konto', value: account, onChanged: (v) => setS(() => account = v))),
                  if (transfer)
                    gap(ChoiceField(label: 'Auf Konto', listKey: 'konto', value: toAccount, onChanged: (v) => setS(() => toAccount = v)))
                  else ...[
                    gap(ChoiceField(label: 'Kategorie', listKey: 'finKategorie', value: category, onChanged: (v) => setS(() { category = v; sub = null; }))),
                    if ((category ?? '').isNotEmpty)
                      gap(ChoiceField(key: ValueKey('sub$category'), label: 'Unterkategorie', listKey: 'finUnter:$category', value: sub, onChanged: (v) => setS(() => sub = v))),
                  ],
                  gap(TextBox(note, 'Notiz (leer: Name der Vorlage)')),
                  gap(DropdownButtonFormField<RecEvery>(
                    initialValue: every,
                    decoration: const InputDecoration(labelText: 'Rhythmus'),
                    items: [for (final x in RecEvery.values) DropdownMenuItem(value: x, child: Text(recEveryLabels[x]!))],
                    onChanged: (v) => setS(() => every = v ?? RecEvery.monthly),
                  )),
                  if (every == RecEvery.weeks) gap(TextBox(weeks, 'Alle wie viele Wochen?', number: true)),
                  gap(DateField(label: 'Erster Termin', value: start, onChanged: (v) => setS(() => start = v ?? start))),
                  gap(DateField(label: 'Ende (leer: unbefristet)', value: end, onChanged: (v) => setS(() => end = v))),
                  gap(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Ausgelassene Termine', style: TextStyle(color: AppColors.textDim, fontSize: 12)),
                    if (skips.isEmpty)
                      Text('Keine. Einen künftigen Termin können Sie hier auslassen; die Serie läuft danach normal weiter.',
                          style: TextStyle(color: AppColors.textDim, fontSize: 12))
                    else
                      Wrap(spacing: 6, children: [
                        for (final x in skips)
                          InputChip(
                            label: Text(dateFmt.format(DateTime.parse(x))),
                            onDeleted: () => setS(() => skips.remove(x)),
                          ),
                      ]),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        icon: const Icon(Icons.event_busy, size: 18),
                        label: const Text('Termin auslassen …'),
                        onPressed: () async {
                          final st = DateTime.tryParse(start ?? '');
                          if (st == null) return setS(() => error = 'Bitte zuerst den ersten Termin eintragen.');
                          final n = DateTime.now();
                          final from = DateTime(n.year, n.month, n.day);
                          final next = [
                            for (final x in recOccurrences(
                              start: st,
                              end: DateTime.tryParse(end ?? ''),
                              every: every,
                              weeks: int.tryParse(weeks.text.trim()) ?? 1,
                              from: from,
                              to: DateTime(n.year + 4, n.month, n.day),
                            ))
                              if (!skips.contains(isoDate(x))) isoDate(x)
                          ].take(12).toList();
                          final pick = await showDialog<String>(
                            context: ctx,
                            builder: (c) => SimpleDialog(
                              title: const Text('Welchen Termin auslassen?'),
                              children: [
                                if (next.isEmpty) const Padding(padding: EdgeInsets.all(16), child: Text('Keine kommenden Termine.')),
                                for (final x in next)
                                  SimpleDialogOption(onPressed: () => Navigator.pop(c, x), child: Text(dateFmt.format(DateTime.parse(x)))),
                                SimpleDialogOption(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
                              ],
                            ),
                          );
                          if (pick != null) setS(() => skips..add(pick)..sort());
                        },
                      ),
                    ),
                  ])),
                  if (error != null) Text(error!, style: TextStyle(color: AppColors.redText)),
                ]),
              ),
            ),
            actions: [
              if (e != null)
                TextButton(
                  onPressed: () async {
                    if (await confirm(ctx, 'Die ganze Serie „${e.title}“ löschen? Künftige, noch nicht fällige Buchungen daraus werden entfernt und es entstehen keine neuen. Schon vorhandene Buchungen bleiben.', ok: 'Löschen')) {
                      if (ctx.mounted) await mitRueckgaengig(ctx, 'Serie gelöscht.', () => repo.deleteRecurring(e.id));
                      if (ctx.mounted) Navigator.pop(ctx);
                    }
                  },
                  child: Text('Löschen', style: TextStyle(color: AppColors.redText)),
                ),
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Abbrechen')),
              FilledButton(
                onPressed: () async {
                  final amt = parseNum(amount.text);
                  if (name.text.trim().isEmpty) return setS(() => error = 'Bitte einen Namen eingeben.');
                  if (amt == null || amt == 0) return setS(() => error = 'Bitte einen Betrag eingeben.');
                  if (transfer && ((account ?? '').isEmpty || (toAccount ?? '').isEmpty)) {
                    return setS(() => error = 'Bitte beide Konten wählen.');
                  }
                  await repo.saveRecurring(id: e?.id, name: name.text.trim(), data: {
                    'kind': kind,
                    'amount': amt.abs(),
                    'account': account,
                    'toAccount': transfer ? toAccount : null,
                    'category': transfer ? null : category,
                    'sub': transfer ? null : sub,
                    'note': note.text.trim(),
                    'every': every.name,
                    'weeks': int.tryParse(weeks.text.trim()) ?? 1,
                    'start': start,
                    'end': end,
                    'skip': skips,
                  });
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Speichern'),
              ),
            ],
          );
        },
      ),
    );
    for (final c in [name, amount, note, weeks]) {
      c.dispose();
    }
  }
}

/// „Noch offen in diesem Monat“: Regelbuchungen des laufenden Monats, deren Tag noch nicht erreicht ist.
class _OpenTerms extends StatelessWidget {
  const _OpenTerms();

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return StreamBuilder<List<Booking>>(
      stream: repo.watchAllBookings(),
      builder: (context, snap) {
        final now = DateTime.now();
        final today = isoDate(now);
        final month = today.substring(0, 7);
        final open = [
          for (final b in snap.data ?? const <Booking>[])
            if (FinanzenRepo.recRuleDate(b) != null && (b.date ?? '').startsWith(month) && b.date!.compareTo(today) > 0) b
        ]..sort((a, b) => a.date!.compareTo(b.date!));
        if (open.isEmpty) return const SizedBox.shrink();
        final sum = open.fold<double>(0, (a, b) => a + (b.kind == kindIncome ? b.amount : -b.amount));
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: AppColors.yellow, borderRadius: BorderRadius.circular(8)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Noch offen in diesem Monat: ${open.length} Buchung${open.length == 1 ? '' : 'en'}, zusammen ${fmtEur(sum)}',
                style: TextStyle(color: AppColors.yellowText, fontWeight: FontWeight.w600, fontSize: 12.5)),
            for (final b in open)
              InkWell(
                onTap: () => openBooking(context, booking: b),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(children: [
                    SizedBox(width: 52, child: Text('${b.date!.substring(8)}.${b.date!.substring(5, 7)}.', style: TextStyle(color: AppColors.yellowText, fontSize: 12))),
                    Expanded(child: Text(b.note ?? catOf(b), overflow: TextOverflow.ellipsis, style: TextStyle(color: AppColors.yellowText, fontSize: 12))),
                    Text(fmtEur(b.kind == kindIncome ? b.amount : -b.amount), style: TextStyle(color: AppColors.yellowText, fontSize: 12)),
                  ]),
                ),
              ),
          ]),
        );
      },
    );
  }
}
