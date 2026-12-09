import '../data/db.dart';
import 'finance.dart';

/// Budget Soll/Ist je Kategorie (wie das Blatt „Analysen“ der Auswertung):
/// Soll = Monatsbudget × Monate mit Daten im gewählten Zeitraum.
class BudgetRow {
  BudgetRow(this.category, this.monthly, this.months, this.ist);
  final String category;
  final double monthly;
  final int months;
  final double ist;
  double get soll => monthly * months;
  double get deviation => soll - ist;
  double get usage => soll == 0 ? 0 : ist / soll;

  /// 0 im Plan, 1 knapp (ab 90 %), 2 überschritten.
  int get level => usage > 1 ? 2 : (usage >= 0.9 ? 1 : 0);
  String get status => const ['im Plan', 'knapp', 'überschritten'][level];
}

List<BudgetRow> budgetRows(Iterable<Booking> all, Map<String, double> budgets, FinFilter f, DateTime today, {int? months}) {
  final base = f.copyWith(category: () => null, sub: () => null);
  final overall = summarize(all, base, today);
  final withCat = {...budgets.keys, ...overall.expensesByCat.keys};
  final rows = <BudgetRow>[];
  for (final c in withCat) {
    final b = budgets[c];
    if (b == null) continue;
    rows.add(BudgetRow(c, b, months ?? overall.monthCount, overall.expensesByCat[c]?.sum ?? 0));
  }
  rows.sort((a, b) => b.monthly.compareTo(a.monthly));
  return rows;
}

class FixRow {
  FixRow(this.category, this.sub);
  final String category, sub;
  final byYear = <int, double>{};
  final byMonth = <String, double>{}; // 'JJJJ-MM'
  double get total => byYear.values.fold(0, (s, v) => s + v);
}

/// Fixkosten je Jahr: Summe der Ausgaben der Kategorie + Unterkategorie.
List<FixRow> fixRows(Iterable<Booking> all, List<(String, String)> fix, FinFilter f, DateTime today,
    {Map<String, (String?, String?)> limits = const {}}) {
  final rows = {for (final x in fix) '${x.$1}|${x.$2}': FixRow(x.$1, x.$2)};
  for (final b in all) {
    if (b.kind != kindExpense || b.source == sourceRideBookAfter2024 || isPlanned(b, today) || !FinRules.counts(b)) continue;
    if (!f.matches(b)) continue;
    final key = '${catOf(b)}|${subOf(b)}';
    final r = rows[key];
    final lim = limits[key];
    if (lim != null && b.date != null) {
      if (lim.$1 != null && b.date!.compareTo(lim.$1!) < 0) continue;
      if (lim.$2 != null && b.date!.compareTo(lim.$2!) > 0) continue;
    }
    if (r != null) {
      r.byYear[b.year] = (r.byYear[b.year] ?? 0) + b.amount;
      if (b.date != null && b.date!.length >= 7) {
        final m = b.date!.substring(0, 7);
        r.byMonth[m] = (r.byMonth[m] ?? 0) + b.amount;
      }
    }
  }
  return rows.values.toList();
}

/// Größte Einzelausgaben im gewählten Bereich.
List<Booking> topExpenses(Iterable<Booking> all, FinFilter f, DateTime today, {int n = 10}) {
  final l = all
      .where((b) =>
          b.kind == kindExpense && b.source != sourceRideBookAfter2024 && !isPlanned(b, today) && FinRules.counts(b) && f.matches(b))
      .toList()
    ..sort((a, b) => b.amount.compareTo(a.amount));
  return l.take(n).toList();
}

/// Kennzahlen eines Jahres für den Jahresbericht.
class YearFigures {
  YearFigures(this.year, this.s);
  final int year;
  final FinSummary s;
  double get avgExpenses => s.avgExpensesPerMonth;
  double get projectedExpenses => avgExpenses * 12;
  double get projectedSurplus => s.monthCount == 0 ? 0 : (s.income / s.monthCount) * 12 - projectedExpenses;
}

YearFigures yearFigures(Iterable<Booking> all, int year, bool includeOneOff, DateTime today) =>
    YearFigures(year, summarize(all, FinFilter(year: year, includeOneOff: includeOneOff), today));

/// Einnahmen/Ausgaben/Überschuss je Monat und Jahr für den Verlauf.
class MonthMatrix {
  MonthMatrix(this.years, this.income, this.expenses);
  final List<int> years;
  final Map<int, List<double>> income;
  final Map<int, List<double>> expenses;
  List<double> surplus(int y) => List.generate(12, (i) => income[y]![i] - expenses[y]![i]);
  double sum(List<double> l) => l.fold(0, (s, v) => s + v);
}

MonthMatrix monthMatrix(Iterable<Booking> all, FinFilter f, DateTime today) {
  final inc = <int, List<double>>{}, exp = <int, List<double>>{};
  for (final b in all) {
    if (b.kind == kindTransfer || b.source == sourceRideBookAfter2024 || isPlanned(b, today) || !FinRules.counts(b)) continue;
    if (b.date == null || !f.matches(b)) continue;
    final m = int.parse(b.date!.substring(5, 7)) - 1;
    final target = b.kind == kindIncome ? inc : exp;
    inc.putIfAbsent(b.year, () => List.filled(12, 0));
    exp.putIfAbsent(b.year, () => List.filled(12, 0));
    target[b.year]![m] += b.amount;
  }
  final years = inc.keys.toList()..sort();
  return MonthMatrix(years, inc, exp);
}

/// Tendenz gegenüber dem Vorjahr: ▲ mehr, ▼ weniger, = gleich (auf 1 € genau).
String trend(double now, double before) {
  final d = now - before;
  if (d.abs() < 1) return '=';
  return d > 0 ? '▲' : '▼';
}

/// Einmalige Posten: Muster mit * als Platzhalter, optional mit festem Betrag.
bool matchesOneOff(String? note, double amount, String pattern, double? ruleAmount) {
  if (note == null || note.trim().isEmpty) return false;
  if (ruleAmount != null && (ruleAmount - amount).abs() >= 0.005) return false;
  final re = RegExp('^${pattern.trim().split('*').map(RegExp.escape).join('.*')}\$', caseSensitive: false);
  return re.hasMatch(note.trim());
}
