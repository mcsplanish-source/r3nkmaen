import 'dates.dart';
import '../data/db.dart';

const carKinds = <String, String>{
  'rate': 'Raten',
  'werkstatt': 'Werkstatt',
  'sonstige': 'Sonstige Kosten',
  'versicherung': 'Versicherung / Steuer',
  'kraftstoff': 'Kraftstoff',
};

/// Differenz in vollen Monaten wie Excel DATEDIF(…, "m").
int monthsBetween(DateTime a, DateTime b) {
  var m = (b.year - a.year) * 12 + b.month - a.month;
  if (b.day < a.day) m--;
  return m < 0 ? 0 : m;
}

DateTime? _d(String? iso) => iso == null || iso.length < 10 ? null : DateTime.tryParse(iso.substring(0, 10));

class CarYear {
  CarYear(this.year);
  final int year;
  final byKind = <String, double>{};
  double km = 0;
  double get sum => byKind.values.fold(0, (a, b) => a + b);
  double? get perKm => km > 0 ? sum / km : null;
}

/// Kennzahlen eines Fahrzeugs (Rechenregeln wie im Excel-Blatt „PKW“).
class CarFigures {
  CarFigures(Vehicle v, List<CarItem> items, DateTime today) {
    final costs = items.where((i) => i.kind != 'km');
    total = costs.fold(0.0, (a, i) => a + i.amount);
    final kms = items.where((i) => i.kind == 'km' && i.km != null && _d(i.date) != null).toList()
      ..sort((a, b) => a.date!.compareTo(b.date!));
    // Gefahrene Kilometer: nur „Monatsstand“-Zeilen, jeweils gegen den vorigen Monatsstand
    // (der erste gegen den Kilometerstand beim Ankauf); „Ereignis“-Zeilen zählen nicht.
    final monthKm = <String, double>{};
    int? prev = v.kmAtPurchase;
    for (final k in kms.where((i) => i.category == 'Monatsstand')) {
      if (prev != null) {
        final diff = (k.km! - prev).toDouble();
        final d = _d(k.date)!;
        yearKm[d.year] = (yearKm[d.year] ?? 0) + diff;
        final mk = k.date!.substring(0, 7);
        monthKm[mk] = (monthKm[mk] ?? 0) + diff;
      }
      prev = k.km;
    }
    for (final i in costs) {
      final d = _d(i.date);
      if (d == null) continue;
      years.putIfAbsent(d.year, () => CarYear(d.year));
      final y = years[d.year]!;
      y.byKind[i.kind] = (y.byKind[i.kind] ?? 0) + i.amount;
    }
    for (final e in yearKm.entries) {
      years.putIfAbsent(e.key, () => CarYear(e.key));
      years[e.key]!.km = e.value;
    }
    final cons = <double>[];
    for (final i in costs.where((i) => i.kind == 'kraftstoff' && (i.liters ?? 0) > 0 && _d(i.date) != null)) {
      final km = monthKm[i.date!.substring(0, 7)] ?? 0;
      if (km > 0) cons.add(i.liters! / km * 100);
    }
    avgConsumption = cons.isEmpty ? null : cons.reduce((a, b) => a + b) / cons.length;
    interestPaid = costs.where((i) => i.kind == 'rate').fold(0.0, (a, i) => a + i.amount);
    final bought = _d(v.boughtOn);
    final ref = _d(v.sellDate) ?? today;
    if (bought != null) {
      months = monthsBetween(bought, ref);
      if (months! < 1) months = 1;
    }
    kmNow = v.kmNow ?? (kms.isEmpty ? null : kms.last.km);
    if (kmNow != null && v.kmAtPurchase != null) kmDriven = kmNow! - v.kmAtPurchase!;
    if (months != null) perMonth = total / months!;
    if (kmDriven != null && kmDriven! > 0) perKm = total / kmDriven!;
    if (v.priceWithInterest != null) interestSaved = v.priceWithInterest! - interestPaid;
    if (v.sellPrice != null) {
      if (v.priceNoInterest != null) valueLoss = v.priceNoInterest! - v.sellPrice!;
      final net = total - v.sellPrice!;
      if (months != null) perMonthAfterSale = net / months!;
      if (kmDriven != null && kmDriven! > 0) perKmAfterSale = net / kmDriven!;
    }
    tuvDue = _d(v.tuvDue);
  }

  late final double total;
  final years = <int, CarYear>{};
  final yearKm = <int, double>{};
  int? months;
  int? kmNow;
  int? kmDriven;
  double? perMonth, perKm, interestSaved, avgConsumption, valueLoss, perMonthAfterSale, perKmAfterSale;
  late final double interestPaid;
  DateTime? tuvDue;

  List<CarYear> get yearList => years.values.toList()..sort((a, b) => a.year.compareTo(b.year));

  /// TÜV-Status: Stufe 0 ok, 1 bald (innerhalb von [warnDays]), 3 überfällig, null ohne Datum.
  ({int level, String text})? tuvStatus(DateTime today, {int warnDays = 60}) {
    if (tuvDue == null) return null;
    final days = daysBetween(today, tuvDue!);
    if (days < 0) return (level: 3, text: 'überfällig seit ${-days} Tagen');
    if (days <= warnDays) return (level: 1, text: 'fällig in $days Tagen');
    return (level: 0, text: 'in $days Tagen');
  }
}
