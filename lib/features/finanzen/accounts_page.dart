import 'package:material_ui/material_ui.dart';

import '../../data/auswahl_pflege.dart';
import '../../data/db.dart';
import '../../data/finance_repo.dart';
import '../../data/repo.dart';
import '../../logic/finance.dart';
import '../../logic/reconcile.dart';
import '../../ui/widgets.dart' show confirm, dateFmt;
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../reiten/forms.dart';
import 'fin_widgets.dart';
import '../../ui/rueckgaengig.dart';

/// Konten: Saldo = Startsaldo + alle Buchungen und Transfers bis heute.
/// Konten lassen sich anlegen, umbenennen, löschen (ohne Buchungen), ausblenden
/// und von der Berechnung ausnehmen.
class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key});
  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  bool showHidden = false;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return StreamBuilder<Map<String, String>>(
      stream: repo.watchSettings(),
      builder: (context, ss) {
        final settings = ss.data ?? const <String, String>{};
        final start = repo.startBalancesOf(settings);
        return StreamBuilder<List<Choice>>(
          stream: repo.watchChoices('konto'),
          builder: (context, cs) {
            final choices = {for (final c in cs.data ?? const <Choice>[]) c.label: c};
            return StreamBuilder<List<Booking>>(
              stream: repo.watchAllBookings(),
              builder: (context, bs) {
                final all = bs.data ?? const <Booking>[];
                final bal = balances(all, start, DateTime.now());
                final names = {
                  ...choices.keys,
                  // Ein gelöschtes Konto (Startsaldo 0, keine Buchung) soll nicht über den Saldo-Eintrag wieder auftauchen.
                  for (final k in bal.keys)
                    if ((start[k] ?? 0) != 0 || all.any((b) => !b.deleted && (b.account == k || b.toAccount == k))) k,
                  for (final e in start.entries) if (e.value != 0) e.key,
                }.toList()
                  ..sort();
                bool hidden(String n) => choices[n]?.hidden ?? false;
                bool excluded(String n) => settings[FinRules.kExcluded(n)] == '1';
                final shown = [for (final n in names) if (showHidden || !hidden(n)) n];
                final total = [for (final n in names) if (!excluded(n)) n].fold<double>(0, (s, n) => s + (bal[n] ?? 0));
                return ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                          'Tippen Sie auf ein Konto, um den Startsaldo einzugeben, es umzubenennen, auszublenden, '
                          'von der Berechnung auszunehmen oder zu löschen. Löschen geht nur ohne Buchungen; sonst blenden Sie das Konto aus.',
                          style: TextStyle(color: AppColors.textDim)),
                    ),
                    PlannedSwitchCard(repo: repo),
                    // Am PC sitzen die Knöpfe sonst direkt unter dem Schalter.
                    SizedBox(height: MediaQuery.sizeOf(context).width >= 800 ? 16 : 0),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      OutlinedButton.icon(
                          onPressed: () => _create(context), icon: const Icon(Icons.add), label: const Text('Konto')),
                      OutlinedButton.icon(
                          onPressed: shown.isEmpty ? null : () => _reconcile(context, shown, all, start),
                          icon: const Icon(Icons.balance),
                          label: const Text('Mit Bank abgleichen')),
                      FilterChip(
                          label: const Text('Ausgeblendete zeigen'),
                          selected: showHidden,
                          onSelected: (v) => setState(() => showHidden = v)),
                    ]),
                    const SizedBox(height: 8),
                    if (shown.isEmpty) const EmptyNote('Noch keine Konten. Mit „＋ Konto“ legen Sie eines an.'),
                    for (final n in shown)
                      Card(
                        child: ListTile(
                          title: Text(n, style: TextStyle(color: hidden(n) ? AppColors.textDim : null)),
                          subtitle: Text([
                            'Startsaldo ${fmtEur(start[n] ?? 0)}',
                            if ((settings[FinRules.kReconciled(n)] ?? '').isNotEmpty)
                              'abgestimmt am ${_isoDe(settings[FinRules.kReconciled(n)]!)}',
                            if ((bal[n] ?? 0) < 0) 'im Minus (Kredit)',
                            if (hidden(n)) 'ausgeblendet',
                            if (excluded(n)) 'nicht in der Berechnung',
                          ].join(' · ')),
                          trailing: Text(fmtEur(bal[n] ?? 0),
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: (bal[n] ?? 0) < 0 ? AppColors.redText : null)),
                          onTap: () => _edit(context, n, start[n] ?? 0, hidden(n), excluded(n)),
                        ),
                      ),
                    Card(
                      color: AppColors.creamDark,
                      child: ListTile(
                        title: const Text('Gesamt (ohne ausgenommene Konten)', style: TextStyle(fontWeight: FontWeight.bold)),
                        trailing: Text(fmtEur(total), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  static String _isoDe(String iso) {
    final d = DateTime.tryParse(iso);
    return d == null ? iso : dateFmt.format(d);
  }

  Future<void> _reconcile(BuildContext context, List<String> accounts, List<Booking> all, Map<String, double> start) async {
    final repo = Services.of(context).repo;
    await showDialog<void>(
      context: context,
      builder: (ctx) => _ReconcileDialog(repo: repo, accounts: accounts, all: all, start: start),
    );
  }

  Future<void> _create(BuildContext context) async {
    final repo = Services.of(context).repo;
    final c = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Neues Konto'),
        content: TextBox(c, 'Name des Kontos', autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Abbrechen')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Anlegen')),
        ],
      ),
    );
    final name = c.text.trim();
    c.dispose();
    if (ok == true && name.isNotEmpty) await repo.addChoice('konto', name);
  }

  Future<void> _edit(BuildContext context, String account, double current, bool isHidden, bool isExcluded) async {
    final repo = Services.of(context).repo;
    final c = TextEditingController(text: current == 0 ? '' : fmtNum(current, digits: 2));
    final nameC = TextEditingController(text: account);
    var hide = isHidden, excl = isExcluded, deleteError = false;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text('Konto $account'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextBox(nameC, 'Name (Umbenennen ändert auch alle alten Buchungen)'),
              const SizedBox(height: 10),
              TextBox(c, 'Kontostand vor der ersten Buchung (€)', number: true),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('Ein Minus (z. B. -5000) legt das Konto als Kredit an, der Stand wird dann rot angezeigt.',
                    style: TextStyle(fontSize: 12, color: AppColors.textDim)),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Ausblenden'),
                subtitle: const Text('Nicht mehr in Auswahllisten und in dieser Liste.'),
                value: hide,
                onChanged: (v) => setS(() => hide = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Nicht berücksichtigen'),
                subtitle: const Text('Buchungen dieses Kontos zählen nicht in Auswertung, Budget und Gesamtsumme. Achtung: Das gilt auch für vergangene Jahre.'),
                value: excl,
                onChanged: (v) => setS(() => excl = v),
              ),
              const Divider(),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  icon: Icon(Icons.delete_outline, color: AppColors.redText),
                  label: Text('Konto löschen', style: TextStyle(color: AppColors.redText)),
                  onPressed: () async {
                    final sure = await confirm(ctx, 'Das Konto „$account“ löschen? Das geht nur, wenn es keine Buchungen hat.', ok: 'Löschen');
                    if (!sure || !ctx.mounted) return;
                    final done = await mitRueckgaengig(ctx, 'Konto gelöscht.', () => repo.deleteAccount(account));
                    if (!ctx.mounted) return;
                    if (done) {
                      Navigator.pop(ctx);
                    } else {
                      setS(() => deleteError = true);
                    }
                  },
                ),
              ),
              if (deleteError)
                Text(
                    'Das Konto hat noch Buchungen und kann nicht gelöscht werden. Blenden Sie es stattdessen mit dem Schalter „Ausblenden“ aus; '
                    'die Buchungen bleiben erhalten.',
                    style: TextStyle(color: AppColors.redText)),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Abbrechen')),
            FilledButton(
              onPressed: () async {
                final newName = nameC.text.trim().isEmpty ? account : nameC.text.trim();
                var name = account;
                if (newName != account) {
                  final locked = await repo.lockedUses('konto', account);
                  if (locked > 0) {
                    if (!ctx.mounted) return;
                    final ok = await confirm(
                        ctx,
                        '$locked Buchungen dieses Kontos liegen vor dem Abschlusstag. '
                        'Sollen sie den neuen Namen trotzdem bekommen? Beträge und Daten bleiben unverändert.',
                        ok: 'Mitändern');
                    if (!ok) return;
                  }
                  await repo.renameAccount(account, newName, includeClosed: locked > 0);
                  name = newName;
                }
                await repo.setStartBalance(name, parseNum(c.text) ?? 0);
                if (hide != isHidden) {
                  final ch = await repo.ensureAccountChoice(name);
                  await repo.updateChoice(ch.id, hidden: hide);
                }
                if (excl != isExcluded) await repo.setAccountExcluded(name, excl);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Speichern'),
            ),
          ],
        ),
      ),
    );
    // Die Eingabefelder werden bewusst nicht sofort freigegeben: Der Dialog läuft noch aus und liest sie dabei.
  }
}

class _ReconcileDialog extends StatefulWidget {
  const _ReconcileDialog({required this.repo, required this.accounts, required this.all, required this.start});
  final Repo repo;
  final List<String> accounts;
  final List<Booking> all;
  final Map<String, double> start;

  @override
  State<_ReconcileDialog> createState() => _ReconcileDialogState();
}

class _ReconcileDialogState extends State<_ReconcileDialog> {
  late String account = widget.accounts.first;
  DateTime day = DateTime.now();
  final bank = TextEditingController();
  ReconcileResult? result;
  bool saved = false;

  @override
  void dispose() {
    bank.dispose();
    super.dispose();
  }

  void _calc() {
    final v = parseNum(bank.text);
    setState(() {
      saved = false;
      result = v == null ? null : reconcile(widget.all, widget.start[account] ?? 0, account, isoOf(day), v);
    });
  }

  @override
  Widget build(BuildContext context) {
    final r = result;
    return AlertDialog(
      title: const Text('Mit Bank abgleichen'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            DropdownButtonFormField<String>(
              initialValue: account,
              decoration: const InputDecoration(labelText: 'Konto'),
              items: [for (final a in widget.accounts) DropdownMenuItem(value: a, child: Text(a))],
              onChanged: (v) {
                account = v ?? account;
                _calc();
              },
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              icon: const Icon(Icons.event),
              label: Text('Stichtag: ${dateFmt.format(day)}'),
              onPressed: () async {
                final d = await showDatePicker(
                    context: context, initialDate: day, firstDate: DateTime(2000), lastDate: DateTime.now());
                if (d != null) {
                  day = d;
                  _calc();
                }
              },
            ),
            const SizedBox(height: 10),
            TextBox(bank, 'Kontostand laut Bank an diesem Tag (€)', number: true, onChanged: (_) => _calc()),
            if (r != null) ...[
              const SizedBox(height: 12),
              Text('Saldo im Programm: ${fmtEur(r.saldo)}'),
              Text('Differenz: ${fmtEur(r.diff)}',
                  style: TextStyle(fontWeight: FontWeight.bold, color: r.matches ? AppColors.petrolDark : AppColors.redText)),
              if (r.matches) const Text('Stimmt überein.'),
              for (final c in r.causes) Padding(padding: const EdgeInsets.only(top: 6), child: Text('• $c')),
              if (r.recent.isNotEmpty) ...[
                const SizedBox(height: 10),
                const Text('Letzte Buchungen bis zum Stichtag:', style: TextStyle(fontWeight: FontWeight.bold)),
                for (final b in r.recent)
                  Text('${b.date}  ${b.kind == kindIncome ? '+' : (b.kind == kindTransfer && b.toAccount == account ? '+' : '−')}'
                      '${fmtEur(b.amount)}  ${b.note ?? b.category ?? ''}',
                      style: const TextStyle(fontSize: 13)),
              ],
              if (saved) const Padding(padding: EdgeInsets.only(top: 8), child: Text('Als abgestimmt gespeichert.')),
            ],
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Schließen')),
        if (r != null && r.matches && !saved)
          FilledButton(
            onPressed: () async {
              await widget.repo.setSetting(FinRules.kReconciled(account), isoOf(day));
              if (mounted) setState(() => saved = true);
            },
            child: const Text('Als abgestimmt merken'),
          ),
      ],
    );
  }
}
