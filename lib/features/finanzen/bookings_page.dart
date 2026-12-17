import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/finance_repo.dart';
import '../../data/reiten_repo.dart';
import '../../logic/finance.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../reiten/forms.dart';
import 'belege.dart';
import 'fin_widgets.dart';
import '../../ui/rueckgaengig.dart';
import '../../logic/kategorie_vorschlag.dart';

Future<void> openBooking(BuildContext context, {Booking? booking}) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => BookingEditPage(booking: booking)));

/// Buchungsliste mit Suche und Filtern.
class BookingsPage extends StatefulWidget {
  const BookingsPage({super.key});
  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  int? year;
  String? account, category, kind;
  String search = '';
  int shown = 100;
  bool selecting = false;
  bool nurMitBeleg = false;
  final sel = <String>{};
  Stream<Map<String, int>>? _belege;

  void _toggle(String id) => setState(() {
        if (!sel.remove(id)) sel.add(id);
      });

  void _endSelect() => setState(() {
        selecting = false;
        sel.clear();
      });

  String _bulkText(BulkResult r, String verb) => [
        '${r.done} ${r.done == 1 ? 'Buchung' : 'Buchungen'} $verb.',
        if (r.closed > 0) '${r.closed} vor dem Abschlusstag nicht geändert.',
        if (r.skipped > 0) '${r.skipped} Transfer${r.skipped == 1 ? '' : 's'} übersprungen.',
      ].join(' ');

  Future<void> _bulkDelete() async {
    final repo = Services.of(context).repo;
    final n = sel.length;
    if (!await confirm(context, '$n ${n == 1 ? 'Buchung' : 'Buchungen'} wirklich löschen? Buchungen vor dem Abschlusstag bleiben erhalten.', ok: 'Löschen')) return;
    if (!mounted) return;
    final r = await mitRueckgaengig(context, '', () => repo.bulkDeleteBookings(sel.toList()), meldungAus: (r) => _bulkText(r, 'gelöscht'));
    if (!mounted) return;
    _endSelect();
    if (r.done == 0) toast(context, _bulkText(r, 'gelöscht'));
  }

  Future<void> _bulkCategory() async {
    final repo = Services.of(context).repo;
    String? cat, sub;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: Text('${sel.length} Buchungen umkategorisieren'),
          content: SizedBox(
            width: 380,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              ChoiceField(label: 'Neue Kategorie', listKey: 'finKategorie', value: cat, onChanged: (v) => setS(() { cat = v; sub = null; })),
              if ((cat ?? '').isNotEmpty) ...[
                const SizedBox(height: 10),
                ChoiceField(key: ValueKey('sub$cat'), label: 'Unterkategorie', listKey: 'finUnter:$cat', value: sub, onChanged: (v) => setS(() => sub = v)),
              ],
              const SizedBox(height: 8),
              Text('Transfers haben keine Kategorie und bleiben unverändert.', style: TextStyle(color: AppColors.textDim, fontSize: 12)),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Abbrechen')),
            FilledButton(onPressed: (cat ?? '').isEmpty ? null : () => Navigator.pop(ctx, true), child: const Text('Umstellen')),
          ],
        ),
      ),
    );
    if (ok != true || !mounted) return;
    final r = await mitRueckgaengig(context, '', () => repo.bulkRecategorize(sel.toList(), category: cat!, sub: sub),
        meldungAus: (r) => _bulkText(r, 'umkategorisiert'));
    if (!mounted) return;
    _endSelect();
    if (r.done == 0) toast(context, _bulkText(r, 'umkategorisiert'));
  }

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    final today = DateTime.now();
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'booking',
        onPressed: () => openBooking(context),
        icon: const Icon(Icons.add),
        label: const Text('Buchung'),
      ),
      body: StreamBuilder<Map<String, int>>(
        stream: _belege ??= repo.watchReceiptCounts(),
        builder: (context, belegSnap) => StreamBuilder<List<Booking>>(
        stream: repo.watchAllBookings(),
        builder: (context, snap) {
          final belege = belegSnap.data ?? const <String, int>{};
          final all = (snap.data ?? const <Booking>[]).where((b) => b.source != sourceRideBookAfter2024).toList();
          final years = {for (final b in all) b.year}.toList()..sort((a, b) => b.compareTo(a));
          final accounts = {for (final b in all) if ((b.account ?? '').isNotEmpty) b.account!}.toList()..sort();
          final cats = {for (final b in all) if (b.kind != kindTransfer) catOf(b)}.toList()..sort();
          final list = all.where((b) {
            if (year != null && b.year != year) return false;
            if (account != null && b.account != account) return false;
            if (category != null && catOf(b) != category) return false;
            if (kind != null && b.kind != kind) return false;
            if (nurMitBeleg && !belege.containsKey(b.id)) return false;
            if (search.isNotEmpty) {
              final hay = '${b.note} ${b.description} ${b.subcategory} ${catOf(b)} ${b.toAccount}'.toLowerCase();
              if (!hay.contains(search.toLowerCase())) return false;
            }
            return true;
          }).toList();
          double sum(String k) => list
              .where((b) => b.kind == k && !isPlanned(b, today))
              .fold<double>(0, (s, b) => s + b.amount);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                child: Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  FilterDrop<int>(label: 'Jahr', value: year, items: years, show: (v) => '$v', width: 110,
                      onChanged: (v) => setState(() { year = v; shown = 100; })),
                  FilterDrop<String>(label: 'Konto', value: account, items: accounts, show: (v) => v, width: 160,
                      onChanged: (v) => setState(() { account = v; shown = 100; })),
                  FilterDrop<String>(label: 'Kategorie', value: category, items: cats, show: (v) => v, width: 190,
                      onChanged: (v) => setState(() { category = v; shown = 100; })),
                  FilterDrop<String>(label: 'Art', value: kind, items: const [kindExpense, kindIncome, kindTransfer],
                      show: (v) => v, width: 150, onChanged: (v) => setState(() { kind = v; shown = 100; })),
                  SchriftBreite(
                    width: 190,
                    child: TextField(
                      decoration: const InputDecoration(labelText: 'Suchen (Notiz)', prefixIcon: Icon(Icons.search), isDense: true),
                      onChanged: (v) => setState(() { search = v; shown = 100; }),
                    ),
                  ),
                  if (belege.isNotEmpty || nurMitBeleg)
                    FilterChip(
                      avatar: const Icon(Icons.attach_file, size: 16),
                      label: const Text('Mit Beleg'),
                      selected: nurMitBeleg,
                      onSelected: (v) => setState(() { nurMitBeleg = v; shown = 100; }),
                    ),
                ]),
              ),
              if (selecting)
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                  child: Wrap(spacing: 4, runSpacing: 0, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    IconButton(tooltip: 'Auswahl beenden', icon: const Icon(Icons.close), onPressed: _endSelect),
                    Text('${sel.length} gewählt', style: const TextStyle(fontWeight: FontWeight.bold)),
                    TextButton(
                        onPressed: () => setState(() => sel.addAll(list.take(shown).map((b) => b.id))),
                        child: const Text('Alle sichtbaren')),
                    TextButton.icon(
                        onPressed: sel.isEmpty ? null : _bulkCategory,
                        icon: const Icon(Icons.category_outlined, size: 18),
                        label: const Text('Kategorie ändern')),
                    TextButton.icon(
                        onPressed: sel.isEmpty ? null : _bulkDelete,
                        icon: Icon(Icons.delete_outline, size: 18, color: sel.isEmpty ? null : AppColors.redText),
                        label: Text('Löschen', style: TextStyle(color: sel.isEmpty ? null : AppColors.redText))),
                  ]),
                )
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 8, 4),
                  child: Row(children: [
                    Expanded(
                      child: Text(
                          '${list.length} Buchungen · Einnahmen ${fmtEur(sum(kindIncome))} · Ausgaben ${fmtEur(sum(kindExpense))}',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    TextButton.icon(
                        onPressed: list.isEmpty ? null : () => setState(() => selecting = true),
                        icon: const Icon(Icons.checklist, size: 18),
                        label: const Text('Auswählen')),
                  ]),
                ),
              Expanded(
                child: list.isEmpty
                    ? const EmptyNote('Keine Buchungen gefunden.')
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 90),
                        itemCount: list.length > shown ? shown + 1 : list.length,
                        itemBuilder: (c, i) {
                          if (i >= shown) {
                            return TextButton(
                                onPressed: () => setState(() => shown += 200),
                                child: Text('Weitere anzeigen (${list.length - shown} übrig)'));
                          }
                          return BookingTile(
                            booking: list[i],
                            today: today,
                            belege: belege[list[i].id] ?? 0,
                            selecting: selecting,
                            selected: sel.contains(list[i].id),
                            onToggle: () => selecting
                                ? _toggle(list[i].id)
                                : setState(() {
                                    selecting = true;
                                    sel.add(list[i].id);
                                  }),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      ),
    );
  }
}

class BookingTile extends StatelessWidget {
  const BookingTile({super.key, required this.booking, required this.today, this.selecting = false, this.selected = false, this.onToggle, this.belege = 0});
  final Booking booking;
  final DateTime today;

  /// Zahl der Beleg-Fotos (zeigt eine Büroklammer).
  final int belege;

  /// Auswahlmodus der Liste: Tippen wählt, statt die Buchung zu öffnen; langes Drücken startet ihn.
  final bool selecting, selected;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final st = amountStyle(b);
    final d = parseIso(b.date);
    final title = (b.note ?? '').isNotEmpty
        ? b.note!
        : (b.kind == kindTransfer ? 'Transfer' : catOf(b));
    return Card(
      color: selected ? AppColors.green : null,
      child: ListTile(
        dense: true,
        leading: selecting ? Icon(selected ? Icons.check_box : Icons.check_box_outline_blank) : null,
        title: belege == 0
            ? Text(title, maxLines: 1, overflow: TextOverflow.ellipsis)
            : Row(children: [
                Flexible(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis)),
                const SizedBox(width: 4),
                Tooltip(
                  message: belege == 1 ? '1 Beleg' : '$belege Belege',
                  child: Icon(Icons.attach_file, size: 16, color: AppColors.textDim, semanticLabel: 'mit Beleg'),
                ),
              ]),
        subtitle: Text([
          d == null ? '${b.year}' : dateFmt.format(d),
          if (FinanceRepoRec.ruleDate(b) != null) FinanceRepoRec.ruleLabel(b),
          if (b.kind == kindTransfer) '${b.account ?? '?'} → ${b.toAccount ?? '?'}' else ...[
            catOf(b),
            if (subOf(b).isNotEmpty) subOf(b),
            if ((b.account ?? '').isNotEmpty) b.account!,
          ],
        ].join(' · '), maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(st.text, style: TextStyle(color: st.color, fontWeight: FontWeight.bold)),
            if (isFuture(b, today)) AmpelChip(FinRules.includePlanned ? 'geplant (zählt)' : 'geplant', level: 1),
            if (b.oneOff) Text('einmalig', style: TextStyle(fontSize: 11, color: AppColors.textDim)),
          ],
        ),
        onTap: selecting && onToggle != null ? onToggle : () => openBooking(context, booking: b),
        onLongPress: onToggle,
      ),
    );
  }
}

// ------------------------------------------------------------------ Bearbeiten

class BookingEditPage extends StatefulWidget {
  const BookingEditPage({super.key, this.booking, this.copyOf});
  final Booking? booking;

  /// Kopie: Felder werden übernommen, gespeichert wird eine neue Buchung (Datum heute).
  final Booking? copyOf;
  @override
  State<BookingEditPage> createState() => _BookingEditPageState();
}

class _BookingEditPageState extends State<BookingEditPage> {
  late String date;
  String kind = kindExpense;
  String? account, toAccount, category, sub, horseId;
  bool oneOff = false;
  final note = TextEditingController();
  final amount = TextEditingController();
  final desc = TextEditingController();
  List<Horse> horses = [];
  bool loaded = false;

  /// Beleg-Fotos; geschrieben wird erst beim Speichern und nur, wenn sie sich geändert haben.
  List<Uint8List> belege = [];
  bool belegeGeaendert = false;

  /// Bisherige Buchungen und sichtbare Kategorien für „Zuletzt und häufig“ (nur bei neuen Buchungen).
  List<Booking> bisher = const [];
  Set<String>? sichtbar;

  Booking? get b => widget.booking;

  @override
  void initState() {
    super.initState();
    final x = b ?? widget.copyOf;
    date = b?.date ?? isoDate(DateTime.now());
    kind = x?.kind ?? kindExpense;
    account = x?.account;
    toAccount = x?.toAccount;
    category = x?.category;
    sub = x?.subcategory;
    horseId = x?.horseId;
    oneOff = x?.oneOff ?? false;
    note.text = x?.note ?? '';
    amount.text = x == null ? '' : fmtNum(x.amount, digits: 2);
    desc.text = x?.description ?? '';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (loaded) return;
    loaded = true;
    final repo = Services.of(context).repo;
    repo.horses().then((h) {
      if (mounted) setState(() => horses = h);
    });
    if (b != null) {
      repo.receipts(b!.id).then((r) {
        if (mounted && !belegeGeaendert) setState(() => belege = r);
      });
    }
    if (b == null) {
      Future.wait([repo.watchAllBookings().first, repo.choiceLabels('finKategorie')]).then((r) {
        if (!mounted) return;
        setState(() {
          bisher = r[0] as List<Booking>;
          sichtbar = (r[1] as List<String>).toSet();
        });
      }).catchError((_) {});
    }
  }

  @override
  void dispose() {
    note.dispose();
    amount.dispose();
    desc.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final v = parseNum(amount.text);
    if (v == null || v <= 0) {
      toast(context, 'Bitte einen Betrag über 0 eingeben.');
      return;
    }
    if ((account ?? '').isEmpty) {
      toast(context, 'Bitte ein Konto wählen.');
      return;
    }
    if (kind == kindTransfer && ((toAccount ?? '').isEmpty || toAccount == account)) {
      toast(context, 'Bitte ein anderes Zielkonto wählen.');
      return;
    }
    if (kind != kindTransfer && (category ?? '').isEmpty) {
      toast(context, 'Bitte eine Kategorie wählen.');
      return;
    }
    final repo = Services.of(context).repo;
    final isTransfer = kind == kindTransfer;
    final punkt = widget.copyOf != null ? await RueckgaengigPunkt.setzen(context) : null;
    final id = await repo.saveBooking(
      id: b?.id,
      data: BookingsCompanion(
        date: Value(date),
        year: Value(int.parse(date.substring(0, 4))),
        at: Value(b?.at ?? DateTime.now().toIso8601String().substring(11, 23)),
        account: Value(account),
        toAccount: Value(isTransfer ? toAccount : null),
        category: Value(isTransfer ? null : category),
        subcategory: Value(isTransfer ? null : sub),
        note: Value(nullIfEmpty(note.text)),
        description: Value(nullIfEmpty(desc.text)),
        amount: Value(v),
        kind: Value(kind),
        horseId: Value(horseId),
        oneOff: Value(oneOff),
      ),
    );
    if (belegeGeaendert) await repo.setReceipts(id, belege);
    if (mounted) Navigator.pop(context);
    await punkt?.anbieten('Kopie gespeichert.');
  }

  /// Öffnet eine neue Buchung mit den aktuellen Werten des Formulars (Datum heute).
  void _copy() {
    final x = b!;
    Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
        builder: (_) => BookingEditPage(copyOf: x.copyWith(
              kind: kind, account: Value(account), toAccount: Value(toAccount), category: Value(category),
              subcategory: Value(sub), horseId: Value(horseId), oneOff: oneOff,
              note: Value(nullIfEmpty(note.text)), description: Value(nullIfEmpty(desc.text)),
              amount: parseNum(amount.text) ?? x.amount))));
  }

  Future<void> _delete() async {
    final repo = Services.of(context).repo;
    final rule = FinanzenRepo.recRuleDate(b!);
    final text = rule == null
        ? 'Diese Buchung wirklich löschen?'
        : 'Nur diese eine Regelbuchung (Termin ${dateFmt.format(DateTime.parse(rule))}) wird gelöscht. '
            'Die Serie läuft weiter: Der nächste Termin entsteht wie gewohnt. '
            'Soll die Serie enden, löschen Sie die Vorlage unter Budget > Wiederkehrende Buchungen.';
    if (!await confirm(context, text, ok: 'Löschen')) return;
    if (mounted) await mitRueckgaengig(context, 'Buchung gelöscht.', () => repo.deleteBooking(b!.id));
    if (mounted) Navigator.pop(context);
  }

  Widget _vorschlaege() => KategorieVorschlaege(
        vorschlaege: kategorieVorschlaege(bisher, kind: kind, heute: DateTime.now(), sichtbar: sichtbar),
        gewaehlt: (category ?? '').isEmpty ? null : KatVorschlag(category!, (sub ?? '').isEmpty ? null : sub),
        onWahl: (v) => setState(() {
          category = v.kategorie;
          sub = v.unter;
        }),
      );

  @override
  Widget build(BuildContext context) {
    Widget gap(Widget w) => Padding(padding: const EdgeInsets.only(bottom: 12), child: w);
    final isTransfer = kind == kindTransfer;
    final showHorse = !isTransfer && (category ?? '').contains('Reiten');
    return Scaffold(
      appBar: AppBar(
        title: Text(b == null ? (widget.copyOf == null ? 'Neue Buchung' : 'Buchung kopieren') : 'Buchung bearbeiten'),
        actions: [
          if (b != null) IconButton(icon: const Icon(Icons.delete_outline), tooltip: 'Löschen', onPressed: _delete),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          if (b != null && b!.source == sourceMm)
            gap(Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.yellow, borderRadius: BorderRadius.circular(8)),
              child: Text(
                  'Diese Buchung stammt aus Money Manager. Ändern Sie Datum, Betrag, Konto oder Kategorie, '
                  'wird sie beim nächsten Import durch die Fassung aus Money Manager ersetzt. '
                  'Pferd und „einmalig“ bleiben erhalten.',
                  style: TextStyle(color: AppColors.yellowText, fontSize: 12)),
            )),
          if (b != null && FinanceRepoRec.ruleDate(b!) != null) gap(_RuleBox(
            ruleIso: FinanceRepoRec.ruleDate(b!)!,
            date: date,
            onDate: (v) => setState(() => date = v),
          )),
          gap(SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: kindExpense, label: Text('Ausgabe')),
              ButtonSegment(value: kindIncome, label: Text('Einnahme')),
              ButtonSegment(value: kindTransfer, label: Text('Transfer')),
            ],
            selected: {kind},
            onSelectionChanged: (s) => setState(() => kind = s.first),
          )),
          gap(DateField(label: 'Datum', value: date, onChanged: (v) {
            if (v != null) setState(() => date = v);
          })),
          gap(TextBox(amount, 'Betrag in €', number: true, autofocus: b == null)),
          gap(ChoiceField(label: isTransfer ? 'Von Konto' : 'Konto', listKey: 'konto', value: account,
              onChanged: (v) => setState(() => account = v))),
          if (isTransfer)
            gap(ChoiceField(label: 'Auf Konto', listKey: 'konto', value: toAccount,
                onChanged: (v) => setState(() => toAccount = v)))
          else ...[
            if (b == null) _vorschlaege(),
            gap(ChoiceField(key: ValueKey('kat$category'), label: 'Kategorie', listKey: 'finKategorie', value: category,
                onChanged: (v) => setState(() { category = v; sub = null; }))),
            if ((category ?? '').isNotEmpty)
              gap(ChoiceField(key: ValueKey('sub$category'), label: 'Unterkategorie',
                  listKey: 'finUnter:$category', value: sub, onChanged: (v) => setState(() => sub = v))),
          ],
          gap(TextBox(note, 'Notiz')),
          if (showHorse)
            gap(DropdownButtonFormField<String>(
              initialValue: horses.any((h) => h.id == horseId) ? horseId : null,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Pferd (für die Pferdekosten)'),
              items: [
                const DropdownMenuItem<String>(value: '', child: Text('–')),
                for (final h in horses) DropdownMenuItem(value: h.id, child: Text(h.name)),
              ],
              onChanged: (v) => setState(() => horseId = (v ?? '').isEmpty ? null : v),
            )),
          if (!isTransfer)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Einmaliger Posten (kann aus Auswertungen ausgenommen werden)'),
              value: oneOff,
              onChanged: (v) => setState(() => oneOff = v ?? false),
            ),
          gap(TextBox(desc, 'Beschreibung', lines: 2)),
          gap(BelegeFeld(
            belege: belege,
            onChanged: (v) => setState(() {
              belege = v;
              belegeGeaendert = true;
            }),
          )),
          Wrap(spacing: 12, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            FilledButton.icon(onPressed: _save, icon: const Icon(Icons.check), label: const Text('Speichern')),
            if (b != null)
              OutlinedButton.icon(onPressed: _copy, icon: const Icon(Icons.copy_outlined), label: const Text('Kopieren')),
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
          ]),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

/// Zuletzt und häufig benutzte Kategorien als Knöpfe; Antippen setzt Kategorie und Unterkategorie.
class KategorieVorschlaege extends StatelessWidget {
  const KategorieVorschlaege({super.key, required this.vorschlaege, required this.gewaehlt, required this.onWahl});
  final List<KatVorschlag> vorschlaege;
  final KatVorschlag? gewaehlt;
  final ValueChanged<KatVorschlag> onWahl;

  @override
  Widget build(BuildContext context) {
    if (vorschlaege.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Zuletzt und häufig', style: TextStyle(color: AppColors.textDim, fontSize: 12)),
        const SizedBox(height: 4),
        LayoutBuilder(builder: (context, box) {
          // Am Handy eine Zeile zum Wischen, am PC alle nebeneinander; lange Namen enden mit „…“.
          final schmal = box.maxWidth < 500;
          final chips = [
            for (final v in vorschlaege)
              ChoiceChip(
                key: ValueKey('vorschlag:${v.text}'),
                visualDensity: VisualDensity.compact,
                selected: v == gewaehlt,
                showCheckmark: false,
                tooltip: v.anzahl > 0 ? '${v.text} (${v.anzahl}× im letzten Jahr)' : v.text,
                label: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: schmal ? box.maxWidth * 0.62 : 260.0),
                  child: Text(v.text, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                onSelected: (_) => onWahl(v),
              ),
          ];
          if (!schmal) return Wrap(spacing: 6, runSpacing: 6, children: chips);
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for (final c in chips) Padding(padding: const EdgeInsets.only(right: 6), child: c),
            ]),
          );
        }),
      ]),
    );
  }
}

/// Hilfen für Buchungen, die aus einer wiederkehrenden Vorlage stammen.
class FinanceRepoRec {
  static String? ruleDate(Booking b) => FinanzenRepo.recRuleDate(b);

  /// „↻ Regel“ oder „↻ verschoben (Regel: 15.12.)“ für die Buchungsliste.
  static String ruleLabel(Booking b) {
    final r = ruleDate(b);
    if (r == null) return '';
    final rd = parseIso(r);
    if (b.date == r || rd == null) return '↻ Regel';
    return '↻ verschoben (Regel: ${rd.day.toString().padLeft(2, '0')}.${rd.month.toString().padLeft(2, '0')}.)';
  }
}

class _RuleBox extends StatelessWidget {
  const _RuleBox({required this.ruleIso, required this.date, required this.onDate});
  final String ruleIso;
  final String date;
  final void Function(String) onDate;

  @override
  Widget build(BuildContext context) {
    final rd = parseIso(ruleIso);
    final today = isoDate(DateTime.now());
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: AppColors.yellow, borderRadius: BorderRadius.circular(8)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
            'Diese Buchung kommt aus einer wiederkehrenden Vorlage (Regeltermin ${rd == null ? ruleIso : dateFmt.format(rd)}). '
            'Sie dürfen Datum und Betrag ändern, zum Beispiel auf den echten Buchungstag. '
            'Die nächsten Termine der Vorlage bleiben dabei unverändert.',
            style: TextStyle(color: AppColors.yellowText, fontSize: 12)),
        Wrap(spacing: 8, children: [
          if (date != ruleIso)
            TextButton(onPressed: () => onDate(ruleIso), child: const Text('Auf Regeltag zurück')),
          if (date != today)
            TextButton(onPressed: () => onDate(today), child: const Text('Auf heute setzen')),
        ]),
      ]),
    );
  }
}
