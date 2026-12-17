import 'package:drift/drift.dart' show Value, Variable;
import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/haushalt_repo.dart';
import '../../data/reiten_repo.dart';
import '../../logic/car.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../finanzen/fin_widgets.dart';
import '../reiten/forms.dart';
import '../../ui/figuren.dart';
import '../../ui/rueckgaengig.dart';

const _suggest = <String, List<String>>{
  'rate': ['Anzahlung', 'Rate', 'Sondertilgung', 'Schlussrate'],
  'werkstatt': ['Service / Inspektion', 'Reifen / Räder', 'Reparatur', 'Verschleißteile', 'Sonstiges'],
  'sonstige': ['Zubehör', 'Pflege / Reinigung', 'Betriebsstoffe', 'Gebühren / Parken', 'Sonstiges'],
  'versicherung': ['Versicherung', 'Kfz-Steuer', 'Zulassung / Anmeldung', 'HU / TÜV', 'Sonstiges'],
  'kraftstoff': ['Benzin', 'Diesel', 'Strom', 'Gas'],
  'km': ['Monatsstand', 'Ereignis'],
};
const _kindLabels = {...carKinds, 'km': 'Kilometer'};

/// PKW: Kennzahlen, Kosten je Jahr und die Listen je Fahrzeug.
class CarPage extends StatefulWidget {
  const CarPage({super.key});
  @override
  State<CarPage> createState() => _CarPageState();
}

class _CarPageState extends State<CarPage> {
  String? vehicleId;
  String kind = 'kraftstoff';

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return StreamBuilder<List<Vehicle>>(
      stream: repo.watchVehicles(),
      builder: (context, vs) {
        final vehicles = vs.data ?? const <Vehicle>[];
        if (vs.connectionState == ConnectionState.waiting) return const SizedBox();
        if (vehicles.isEmpty) {
          return ListView(padding: const EdgeInsets.all(12), children: [
            FigurBanner(Figur.start, maxHoehe: 120),
            const SectionCard(
              title: 'PKW',
              child: Text('Noch kein Fahrzeug. Legen Sie eines an oder lesen Sie unter Einstellungen → Datenübernahme Ihre Excel-Datei ein.'),
            ),
            FilledButton.icon(onPressed: () => editVehicle(context), icon: const Icon(Icons.add), label: const Text('Fahrzeug anlegen')),
          ]);
        }
        final v = vehicles.firstWhere((x) => x.id == vehicleId, orElse: () => vehicles.first);
        return StreamBuilder<List<CarItem>>(
          stream: repo.watchCarItems(v.id),
          builder: (context, cs) {
            final items = cs.data ?? const <CarItem>[];
            final f = CarFigures(v, items, DateTime.now());
            final list = items.where((i) => i.kind == kind).toList();
            return Scaffold(
              backgroundColor: Colors.transparent,
              floatingActionButton: FloatingActionButton.extended(
                onPressed: () => editCarItem(context, v, kind: kind),
                icon: const Icon(Icons.add),
                label: Text(kind == 'km' ? 'Kilometerstand' : (kind == 'kraftstoff' ? 'Tanken' : 'Eintrag')),
                backgroundColor: AppColors.petrol,
                foregroundColor: Colors.white,
              ),
              body: ListView(padding: const EdgeInsets.fromLTRB(12, 12, 12, 88), children: [
                Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                  for (final x in vehicles)
                    ChoiceChip(label: Text(x.name), selected: x.id == v.id, onSelected: (_) => setState(() => vehicleId = x.id)),
                  ActionChip(avatar: const Icon(Icons.add, size: 18), label: const Text('Fahrzeug'), onPressed: () => editVehicle(context)),
                ]),
                const SizedBox(height: 10),
                _Figures(v: v, f: f),
                const SizedBox(height: 12),
                _YearTable(f: f),
                const SizedBox(height: 12),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  for (final e in _kindLabels.entries)
                    ChoiceChip(label: Text(e.value), selected: kind == e.key, onSelected: (_) => setState(() => kind = e.key)),
                ]),
                const SizedBox(height: 8),
                if (list.isEmpty) const Padding(padding: EdgeInsets.all(16), child: Text('Keine Einträge.')),
                for (final i in list)
                  Card(
                    child: ListTile(
                      dense: true,
                      title: Text([
                        if (i.category != null) i.category!,
                        if ((i.comment ?? '').isNotEmpty) i.comment!,
                      ].join(' · '), maxLines: 2, overflow: TextOverflow.ellipsis),
                      subtitle: Text([
                        i.date == null ? 'ohne Datum' : dateFmt.format(parseIso(i.date)!),
                        if (i.liters != null) '${fmtNum(i.liters, digits: 2)} l',
                      ].join(' · ')),
                      trailing: Text(i.kind == 'km' ? '${fmtNum(i.km)} km' : fmtEur(i.amount),
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      onTap: () => editCarItem(context, v, item: i, kind: i.kind),
                    ),
                  ),
              ]),
            );
          },
        );
      },
    );
  }
}

class _Figures extends StatelessWidget {
  const _Figures({required this.v, required this.f});
  final Vehicle v;
  final CarFigures f;

  @override
  Widget build(BuildContext context) {
    final tuv = f.tuvStatus(DateTime.now());
    String km(num? n) => n == null ? '–' : '${fmtNum(n)} km';
    return SectionCard(
      title: v.name,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (tuv != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AmpelChip('TÜV / HU ${dateFmt.format(f.tuvDue!)}: ${tuv.text}', level: tuv.level),
          ),
        Wrap(spacing: 8, runSpacing: 8, children: [
          KpiTile('Gesamtausgaben', fmtEur(f.total), sub: 'Raten, Werkstatt, Sonstige, Versicherung, Kraftstoff'),
          KpiTile('Kosten pro Monat', f.perMonth == null ? '–' : fmtEur(f.perMonth!), sub: f.months == null ? 'Kaufdatum fehlt' : '${f.months} Monate in Besitz'),
          KpiTile('Kilometerstand', km(f.kmNow), sub: f.kmDriven == null ? null : '${fmtNum(f.kmDriven)} km gefahren'),
          KpiTile('Kosten pro km', f.perKm == null ? '–' : fmtEur(f.perKm!)),
          if (f.interestSaved != null) KpiTile('Zinsen gespart', fmtEur(f.interestSaved!), sub: 'Kaufpreis mit Zinsen − Raten'),
          if (f.avgConsumption != null) KpiTile('Ø Verbrauch', '${fmtNum(f.avgConsumption, digits: 1)} l/100 km'),
        ]),
        if (v.sellPrice != null) ...[
          const SizedBox(height: 10),
          const Text('Verkauf (Szenario)', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Wrap(spacing: 8, runSpacing: 8, children: [
            KpiTile('Verkaufspreis', fmtEur(v.sellPrice!)),
            if (f.valueLoss != null) KpiTile('Wertverlust', fmtEur(f.valueLoss!), sub: 'Kaufpreis − Verkaufspreis'),
            if (f.perMonthAfterSale != null) KpiTile('Pro Monat nach Verkauf', fmtEur(f.perMonthAfterSale!)),
            if (f.perKmAfterSale != null) KpiTile('Pro km nach Verkauf', fmtEur(f.perKmAfterSale!)),
          ]),
        ],
        if ((v.notes ?? '').isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(v.notes!, style: TextStyle(color: AppColors.textDim))),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(onPressed: () => editVehicle(context, vehicle: v), icon: const Icon(Icons.edit, size: 18), label: const Text('Fahrzeug bearbeiten')),
        ),
      ]),
    );
  }
}

class _YearTable extends StatelessWidget {
  const _YearTable({required this.f});
  final CarFigures f;

  @override
  Widget build(BuildContext context) {
    final ys = f.yearList;
    if (ys.isEmpty) return const SizedBox();
    double sumOf(String k) => ys.fold(0, (a, y) => a + (y.byKind[k] ?? 0));
    final totalKm = ys.fold<double>(0, (a, y) => a + y.km);
    final totalAll = ys.fold<double>(0, (a, y) => a + y.sum);
    return SectionCard(
      title: 'Kosten pro Jahr',
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 14,
          headingRowHeight: 36,
          dataRowMinHeight: 30,
          dataRowMaxHeight: 34,
          columns: [
            const DataColumn(label: Text('Jahr')),
            for (final k in carKinds.values) DataColumn(label: Text(k), numeric: true),
            const DataColumn(label: Text('Summe'), numeric: true),
            const DataColumn(label: Text('km'), numeric: true),
            const DataColumn(label: Text('€ / km'), numeric: true),
          ],
          rows: [
            for (final y in ys)
              DataRow(cells: [
                DataCell(Text('${y.year}')),
                for (final k in carKinds.keys) DataCell(Text(fmtEur(y.byKind[k] ?? 0))),
                DataCell(Text(fmtEur(y.sum), style: const TextStyle(fontWeight: FontWeight.bold))),
                DataCell(Text(fmtNum(y.km))),
                DataCell(Text(y.perKm == null ? '–' : fmtEur(y.perKm!))),
              ]),
            DataRow(cells: [
              const DataCell(Text('Gesamt', style: TextStyle(fontWeight: FontWeight.bold))),
              for (final k in carKinds.keys) DataCell(Text(fmtEur(sumOf(k)), style: const TextStyle(fontWeight: FontWeight.bold))),
              DataCell(Text(fmtEur(totalAll), style: const TextStyle(fontWeight: FontWeight.bold))),
              DataCell(Text(fmtNum(totalKm), style: const TextStyle(fontWeight: FontWeight.bold))),
              DataCell(Text(totalKm > 0 ? fmtEur(totalAll / totalKm) : '–', style: const TextStyle(fontWeight: FontWeight.bold))),
            ]),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ Bearbeiten

Future<void> editVehicle(BuildContext context, {Vehicle? vehicle}) async {
  final repo = Services.of(context).repo;
  final v = vehicle;
  final name = TextEditingController(text: v?.name ?? '');
  final reg = TextEditingController(text: v?.firstReg ?? '');
  final p1 = TextEditingController(text: v?.priceNoInterest == null ? '' : fmtNum(v!.priceNoInterest, digits: 2));
  final p2 = TextEditingController(text: v?.priceWithInterest == null ? '' : fmtNum(v!.priceWithInterest, digits: 2));
  final k1 = TextEditingController(text: v?.kmAtPurchase?.toString() ?? '');
  final k2 = TextEditingController(text: v?.kmNow?.toString() ?? '');
  final sp = TextEditingController(text: v?.sellPrice == null ? '' : fmtNum(v!.sellPrice, digits: 2));
  final sk = TextEditingController(text: v?.sellKm?.toString() ?? '');
  final notes = TextEditingController(text: v?.notes ?? '');
  String? bought = v?.boughtOn, tuv = v?.tuvDue, sell = v?.sellDate;
  await showDialog<void>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setS) => AlertDialog(
        title: Text(v == null ? 'Neues Fahrzeug' : 'Fahrzeug bearbeiten'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextBox(name, 'Fahrzeug (Name)', autofocus: v == null),
              const SizedBox(height: 10),
              TextBox(reg, 'Erstzulassung (z. B. 03 / 2018)'),
              const SizedBox(height: 10),
              DateField(label: 'Kaufdatum', value: bought, onChanged: (d) => setS(() => bought = d)),
              const SizedBox(height: 10),
              TextBox(p1, 'Kaufpreis ohne Zinsen (€)', number: true),
              const SizedBox(height: 10),
              TextBox(p2, 'Kaufpreis mit Zinsen (€)', number: true),
              const SizedBox(height: 10),
              TextBox(k1, 'Kilometerstand beim Kauf', number: true),
              const SizedBox(height: 10),
              TextBox(k2, 'Aktueller Kilometerstand (leer = letzter Eintrag)', number: true),
              const SizedBox(height: 10),
              DateField(label: 'TÜV / HU fällig bis', value: tuv, onChanged: (d) => setS(() => tuv = d)),
              const SizedBox(height: 14),
              const Text('Verkauf (Szenario)', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              DateField(label: 'Verkaufsdatum', value: sell, onChanged: (d) => setS(() => sell = d)),
              const SizedBox(height: 10),
              TextBox(sp, 'Verkaufspreis (€)', number: true),
              const SizedBox(height: 10),
              TextBox(sk, 'Kilometerstand beim Verkauf', number: true),
              const SizedBox(height: 10),
              TextBox(notes, 'Hinweise / Notizen', lines: 3),
            ]),
          ),
        ),
        actions: [
          if (v != null)
            TextButton(
              onPressed: () async {
                if (await confirm(c, 'Fahrzeug mit allen Einträgen löschen?', ok: 'Löschen')) {
                  if (c.mounted) await mitRueckgaengig(c, 'Fahrzeug gelöscht.', () => repo.deleteVehicle(v.id));
                  if (c.mounted) Navigator.pop(c);
                }
              },
              child: Text('Löschen', style: TextStyle(color: AppColors.redText)),
            ),
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
          FilledButton(
            onPressed: () async {
              if (name.text.trim().isEmpty) return;
              await repo.saveVehicle(
                id: v?.id,
                data: VehiclesCompanion(
                  name: Value(name.text.trim()),
                  firstReg: Value(nullIfEmpty(reg.text)),
                  boughtOn: Value(bought),
                  priceNoInterest: Value(parseNum(p1.text)),
                  priceWithInterest: Value(parseNum(p2.text)),
                  kmAtPurchase: Value(parseNum(k1.text)?.round()),
                  kmNow: Value(parseNum(k2.text)?.round()),
                  tuvDue: Value(tuv),
                  sellDate: Value(sell),
                  sellPrice: Value(parseNum(sp.text)),
                  sellKm: Value(parseNum(sk.text)?.round()),
                  notes: Value(nullIfEmpty(notes.text)),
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
  for (final t in [name, reg, p1, p2, k1, k2, sp, sk, notes]) {
    t.dispose();
  }
}

/// [copy]: [item] dient nur als Vorlage; neuer Eintrag mit Datum heute, Kilometerstand leer.
Future<void> editCarItem(BuildContext context, Vehicle v, {CarItem? item, required String kind, bool copy = false}) async {
  final repo = Services.of(context).repo;
  final existing = await repo.db.customSelect(
      'SELECT DISTINCT category AS c FROM car_items WHERE kind = ? AND deleted = 0 AND category IS NOT NULL',
      variables: [Variable(kind)]).get();
  final cats = <String>{..._suggest[kind]!, for (final r in existing) r.read<String>('c')}.toList();
  var date = copy ? isoDate(DateTime.now()) : (item?.date ?? isoDate(DateTime.now()));
  String? cat = item?.category ?? (kind == 'kraftstoff' ? 'Benzin' : (kind == 'km' ? 'Monatsstand' : null));
  if (cat != null && !cats.contains(cat)) cats.add(cat);
  final comment = TextEditingController(text: item?.comment ?? '');
  final amount = TextEditingController(text: item == null || kind == 'km' ? '' : fmtNum(item.amount, digits: 2));
  final liters = TextEditingController(text: item?.liters == null ? '' : fmtNum(item!.liters, digits: 2));
  final km = TextEditingController(text: copy ? '' : item?.km?.toString() ?? '');
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setS) => AlertDialog(
        title: Text('${_kindLabels[kind]}${item == null ? '' : (copy ? ' kopieren' : ' bearbeiten')}'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              DateField(label: 'Datum', value: date, onChanged: (d) => setS(() => date = d ?? date)),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: cat,
                decoration: InputDecoration(labelText: kind == 'kraftstoff' ? 'Kraftstoffart' : (kind == 'km' ? 'Art' : 'Kategorie')),
                items: [for (final x in cats) DropdownMenuItem(value: x, child: Text(x))],
                onChanged: (x) => setS(() => cat = x),
              ),
              const SizedBox(height: 10),
              if (kind == 'km')
                TextBox(km, 'Kilometerstand', number: true, autofocus: item == null || copy)
              else
                TextBox(amount, 'Kosten (€)', number: true, autofocus: item == null || copy),
              if (kind == 'kraftstoff') ...[
                const SizedBox(height: 10),
                TextBox(liters, 'Liter (optional)', number: true),
              ],
              const SizedBox(height: 10),
              TextBox(comment, kind == 'km' ? 'Bemerkung' : 'Kommentar', lines: 2),
            ]),
          ),
        ),
        actions: [
          if (item != null && !copy)
            TextButton(
              onPressed: () {
                Navigator.pop(c);
                editCarItem(context, v, item: item, kind: kind, copy: true);
              },
              child: const Text('Kopieren'),
            ),
          if (item != null && !copy)
            TextButton(
              onPressed: () async {
                if (await confirm(c, 'Eintrag wirklich löschen?', ok: 'Löschen')) {
                  if (c.mounted) await mitRueckgaengig(c, 'Eintrag gelöscht.', () => repo.softDelete(repo.db.carItems, item.id));
                  if (c.mounted) Navigator.pop(c);
                }
              },
              child: Text('Löschen', style: TextStyle(color: AppColors.redText)),
            ),
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
          FilledButton(
            onPressed: () async {
              final isKm = kind == 'km';
              final value = parseNum(isKm ? km.text : amount.text);
              if (value == null || (!isKm && value < 0) || (isKm && value <= 0)) {
                toast(c, isKm ? 'Bitte den Kilometerstand eingeben.' : 'Bitte die Kosten eingeben.');
                return;
              }
              final punkt = copy ? await RueckgaengigPunkt.setzen(c) : null;
              await repo.saveCarItem(
                id: copy ? null : item?.id,
                data: CarItemsCompanion(
                  vehicleId: Value(v.id),
                  kind: Value(kind),
                  date: Value(date),
                  category: Value(cat),
                  comment: Value(nullIfEmpty(comment.text)),
                  amount: Value(isKm ? 0 : value),
                  liters: Value(kind == 'kraftstoff' ? parseNum(liters.text) : null),
                  km: Value(isKm ? value.round() : null),
                ),
              );
              if (c.mounted) Navigator.pop(c);
              await punkt?.anbieten('Kopie gespeichert.');
            },
            child: const Text('Speichern'),
          ),
        ],
      ),
    ),
  );
  for (final t in [comment, amount, liters, km]) {
    t.dispose();
  }
}
