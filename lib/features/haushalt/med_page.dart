import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/haushalt_repo.dart';
import '../../data/reiten_repo.dart';
import '../../logic/medical.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../finanzen/fin_widgets.dart';
import '../reiten/forms.dart';
import '../../ui/rueckgaengig.dart';

const fristKey = 'arztFristMonate';
const warnKey = 'arztWarnTage';

({int months, int warn}) medSettings(Map<String, String> s) =>
    (months: int.tryParse(s[fristKey] ?? '') ?? frist, warn: int.tryParse(s[warnKey] ?? '') ?? warnDays);

/// Arztrechnungen, Beihilfe und Versicherung.
class MedPage extends StatefulWidget {
  const MedPage({super.key});
  @override
  State<MedPage> createState() => _MedPageState();
}

class _MedPageState extends State<MedPage> {
  bool onlyOpen = true;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return StreamBuilder<Map<String, String>>(
      stream: repo.watchSettings(),
      builder: (context, ss) => StreamBuilder<List<MedBill>>(
        stream: repo.watchMedBills(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const SizedBox();
          final st = medSettings(ss.data ?? const {});
          final all = snap.data ?? const <MedBill>[];
          final today = DateTime.now();
          final sum = MedSummary(all, today, fristMonths: st.months, warn: st.warn);
          final shown = sum.figures.where((f) => !onlyOpen || f.status != 'Abgeschlossen').toList()
            ..sort((a, b) => (b.b.billDate ?? '').compareTo(a.b.billDate ?? ''));
          return Scaffold(
            backgroundColor: Colors.transparent,
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => editMedBill(context),
              icon: const Icon(Icons.add),
              label: const Text('Rechnung'),
              backgroundColor: AppColors.petrol,
              foregroundColor: Colors.white,
            ),
            body: ListView(padding: const EdgeInsets.fromLTRB(12, 12, 12, 88), children: [
              AmpelChip(
                sum.attention == 0 ? 'Keine Fristen in Gefahr' : '${sum.attention} Rechnungen mit Frist beachten oder abgelaufen',
                level: sum.attention == 0 ? 0 : 3,
              ),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, children: [
                KpiTile('Arztkosten gesamt', fmtEur(sum.bills), sub: '${sum.count} Rechnungen'),
                KpiTile('Erstattung Beihilfe', fmtEur(sum.aid), color: AppColors.positive),
                KpiTile('Erstattung Versicherung', fmtEur(sum.ins), color: AppColors.positive),
                KpiTile('Erstattung gesamt', fmtEur(sum.refund), sub: 'Quote ${fmtPct(sum.quote)}'),
                KpiTile('Eigenanteil', fmtEur(sum.own), color: AppColors.redText),
                KpiTile('Offene Vorgänge', '${sum.open}', sub: 'nicht abgeschlossen'),
              ]),
              const SizedBox(height: 12),
              if (sum.years.isNotEmpty)
                SectionCard(
                  title: 'Auswertung je Rechnungsjahr',
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columnSpacing: 14,
                      headingRowHeight: 36,
                      dataRowMinHeight: 30,
                      dataRowMaxHeight: 34,
                      columns: const [
                        DataColumn(label: Text('Jahr')),
                        DataColumn(label: Text('Rechnungen'), numeric: true),
                        DataColumn(label: Text('Summe'), numeric: true),
                        DataColumn(label: Text('Beihilfe'), numeric: true),
                        DataColumn(label: Text('Versicherung'), numeric: true),
                        DataColumn(label: Text('Erstattung'), numeric: true),
                        DataColumn(label: Text('Eigenanteil'), numeric: true),
                        DataColumn(label: Text('Quote'), numeric: true),
                      ],
                      rows: [
                        for (final y in sum.yearList)
                          DataRow(cells: [
                            DataCell(Text('${y.year}')),
                            DataCell(Text('${y.count}')),
                            DataCell(Text(fmtEur(y.bills))),
                            DataCell(Text(fmtEur(y.aid))),
                            DataCell(Text(fmtEur(y.ins))),
                            DataCell(Text(fmtEur(y.refund))),
                            DataCell(Text(fmtEur(y.own))),
                            DataCell(Text(fmtPct(y.quote))),
                          ]),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                FilterChip(label: const Text('Nur offene Vorgänge'), selected: onlyOpen, onSelected: (v) => setState(() => onlyOpen = v)),
                TextButton.icon(
                    onPressed: () => _settings(context, st),
                    icon: const Icon(Icons.tune, size: 18),
                    label: Text('Frist ${st.months} Monate, Warnung ${st.warn} Tage')),
              ]),
              const SizedBox(height: 4),
              if (shown.isEmpty) const Padding(padding: EdgeInsets.all(16), child: Text('Keine Rechnungen in dieser Auswahl.')),
              for (final f in shown)
                Card(
                  child: ListTile(
                    title: Text(f.b.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                    subtitle: Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      Text(f.b.billDate == null ? 'ohne Datum' : dateFmt.format(parseIso(f.b.billDate)!)),
                      AmpelChip(f.status, level: f.level),
                      if (f.deadline != null && f.status != 'Abgeschlossen') Text('Frist ${dateFmt.format(f.deadline!)}', style: const TextStyle(fontSize: 12)),
                    ]),
                    trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text(fmtEur(f.b.amount), style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text('Eigen ${fmtEur(f.own)}', style: TextStyle(fontSize: 11, color: AppColors.textDim)),
                    ]),
                    onTap: () => editMedBill(context, bill: f.b),
                  ),
                ),
            ]),
          );
        },
      ),
    );
  }

  Future<void> _settings(BuildContext context, ({int months, int warn}) st) async {
    final repo = Services.of(context).repo;
    final m = TextEditingController(text: '${st.months}');
    final w = TextEditingController(text: '${st.warn}');
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Fristen'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextBox(m, 'Frist in Monaten ab Rechnungsdatum', number: true),
          const SizedBox(height: 10),
          TextBox(w, 'Warnung so viele Tage vor Fristende', number: true),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
          FilledButton(
            onPressed: () async {
              final mm = int.tryParse(m.text.trim()), ww = int.tryParse(w.text.trim());
              if (mm == null || mm < 1 || ww == null || ww < 0) return;
              await repo.setSetting(fristKey, '$mm');
              await repo.setSetting(warnKey, '$ww');
              if (c.mounted) Navigator.pop(c);
            },
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
    m.dispose();
    w.dispose();
  }
}

Future<void> editMedBill(BuildContext context, {MedBill? bill}) async {
  final repo = Services.of(context).repo;
  final b = bill;
  final title = TextEditingController(text: b?.title ?? '');
  final amount = TextEditingController(text: b == null ? '' : fmtNum(b.amount, digits: 2));
  final aid = TextEditingController(text: b?.aidAmount == null ? '' : fmtNum(b!.aidAmount, digits: 2));
  final ins = TextEditingController(text: b?.insAmount == null ? '' : fmtNum(b!.insAmount, digits: 2));
  final note = TextEditingController(text: b?.note ?? '');
  String? billDate = b?.billDate ?? (b == null ? isoDate(DateTime.now()) : null);
  String? paid = b?.paidOn, aidA = b?.aidApplied, aidR = b?.aidReceived, insA = b?.insApplied, insR = b?.insReceived;
  var closed = b?.closed ?? false;
  await showDialog<void>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setS) => AlertDialog(
        title: Text(b == null ? 'Neue Rechnung' : 'Rechnung bearbeiten'),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextBox(title, 'Bemerkung / Anlass', lines: 2, autofocus: b == null),
              const SizedBox(height: 10),
              TextBox(amount, 'Rechnungsbetrag (€)', number: true),
              const SizedBox(height: 10),
              DateField(label: 'Rechnungsdatum', value: billDate, onChanged: (d) => setS(() => billDate = d)),
              const SizedBox(height: 10),
              DateField(label: 'Überwiesen am', value: paid, onChanged: (d) => setS(() => paid = d)),
              const SizedBox(height: 14),
              const Text('Beihilfe', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              DateField(label: 'Beantragt am', value: aidA, onChanged: (d) => setS(() => aidA = d)),
              const SizedBox(height: 8),
              TextBox(aid, 'Betrag (€)', number: true),
              const SizedBox(height: 8),
              DateField(label: 'Erhalten am', value: aidR, onChanged: (d) => setS(() => aidR = d)),
              const SizedBox(height: 14),
              const Text('Versicherung', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              DateField(label: 'Beantragt am', value: insA, onChanged: (d) => setS(() => insA = d)),
              const SizedBox(height: 8),
              TextBox(ins, 'Betrag (€)', number: true),
              const SizedBox(height: 8),
              DateField(label: 'Erhalten am', value: insR, onChanged: (d) => setS(() => insR = d)),
              const SizedBox(height: 10),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Abgeschlossen'),
                subtitle: const Text('Keine weitere Erstattung mehr zu erwarten'),
                value: closed,
                onChanged: (v) => setS(() => closed = v),
              ),
              TextBox(note, 'Notiz', lines: 2),
            ]),
          ),
        ),
        actions: [
          if (b != null)
            TextButton(
              onPressed: () async {
                if (await confirm(c, 'Rechnung wirklich löschen?', ok: 'Löschen')) {
                  if (c.mounted) await mitRueckgaengig(c, 'Rechnung gelöscht.', () => repo.softDelete(repo.db.medBills, b.id));
                  if (c.mounted) Navigator.pop(c);
                }
              },
              child: Text('Löschen', style: TextStyle(color: AppColors.redText)),
            ),
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
          FilledButton(
            onPressed: () async {
              final v = parseNum(amount.text);
              if (title.text.trim().isEmpty || v == null || v < 0) {
                toast(c, 'Bitte Anlass und Rechnungsbetrag eingeben.');
                return;
              }
              await repo.saveMedBill(
                id: b?.id,
                data: MedBillsCompanion(
                  title: Value(title.text.trim()),
                  amount: Value(v),
                  billDate: Value(billDate),
                  paidOn: Value(paid),
                  aidApplied: Value(aidA),
                  aidAmount: Value(parseNum(aid.text)),
                  aidReceived: Value(aidR),
                  insApplied: Value(insA),
                  insAmount: Value(parseNum(ins.text)),
                  insReceived: Value(insR),
                  closed: Value(closed),
                  note: Value(nullIfEmpty(note.text)),
                ),
              );
              if (c.mounted) Navigator.pop(c);
            },
            child: const Text('Speichern'),
          ),
        ],
      ),
    ),
  );
  for (final t in [title, amount, aid, ins, note]) {
    t.dispose();
  }
}
