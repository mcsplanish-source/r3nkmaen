import '../data/db.dart';

/// Rechenregeln der Finanzen (wie in der Auswertung „MoneyManager_Auswertung v1.9“):
/// * Einnahmen und Ausgaben ohne Transfers; Transfers stehen getrennt als Volumen.
/// * Geplante Buchungen (Datum nach heute) zählen noch nicht.
/// * Ausgaben aus dem Reittagebuch ab 2024 sind nur Zuordnungshilfen und zählen nie.
const kindExpense = 'Ausgabe';
const kindIncome = 'Einkommen';
const kindTransfer = 'Transfer';
const sourceMm = 'mm';
const sourceRideBookAfter2024 = 'reittagebuch-ab2024';
const sourceRideBook = 'reittagebuch';

String isoOf(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Einstellungen, die die Rechenregeln beeinflussen (werden von der Oberfläche aus den
/// Einstellungen geladen; Standard: geplante Buchungen zählen nicht, kein Konto ausgenommen).
class FinRules {
  static bool includePlanned = false;
  static bool budgetOn = true;
  static Set<String> excludedAccounts = {};

  static const kPlanned = 'fin:geplant';
  static const kBudget = 'fin:budget';
  static String kExcluded(String account) => 'konto:$account:ausgenommen';
  static String kReconciled(String account) => 'konto:$account:abgestimmt';

  static void apply(Map<String, String> s) {
    includePlanned = s[kPlanned] == '1';
    budgetOn = s[kBudget] != '0';
    excludedAccounts = {
      for (final e in s.entries)
        if (e.key.startsWith('konto:') && e.key.endsWith(':ausgenommen') && e.value == '1')
          e.key.substring(6, e.key.length - 12),
    };
  }

  static bool counts(Booking b) => !excludedAccounts.contains(b.account);
}

/// Liegt das Datum nach heute (unabhängig davon, ob geplante Buchungen mitzählen)?
bool isFuture(Booking b, DateTime today) => b.date != null && b.date!.compareTo(isoOf(today)) > 0;

/// Zählt die Buchung noch nicht, weil sie geplant ist (und geplante nicht mitgerechnet werden)?
bool isPlanned(Booking b, DateTime today) => !FinRules.includePlanned && isFuture(b, today);

/// Kategorie für die Anzeige: Alte Reittagebuch-Ausgaben laufen unter „🐎 Reiten“.
String catOf(Booking b) {
  if (b.source == sourceRideBook) return '🐎 Reiten';
  return (b.category ?? '').isEmpty ? 'ohne Kategorie' : b.category!;
}

String subOf(Booking b) {
  if (b.source == sourceRideBook) return b.category ?? '';
  return b.subcategory ?? '';
}

class FinFilter {
  const FinFilter({this.year, this.month, this.account, this.category, this.sub, this.includeOneOff = true});
  final int? year;
  final int? month;
  final String? account;
  final String? category;
  final String? sub;
  final bool includeOneOff;

  FinFilter copyWith({
    int? Function()? year,
    int? Function()? month,
    String? Function()? account,
    String? Function()? category,
    String? Function()? sub,
    bool? includeOneOff,
  }) =>
      FinFilter(
        year: year != null ? year() : this.year,
        month: month != null ? month() : this.month,
        account: account != null ? account() : this.account,
        category: category != null ? category() : this.category,
        sub: sub != null ? sub() : this.sub,
        includeOneOff: includeOneOff ?? this.includeOneOff,
      );

  bool matches(Booking b) {
    if (year != null && b.year != year) return false;
    if (month != null) {
      final m = b.date == null ? null : int.tryParse(b.date!.substring(5, 7));
      if (m != month) return false;
    }
    if (account != null && b.account != account) return false;
    if (category != null && b.kind != kindTransfer && catOf(b) != category) return false;
    if (category != null && b.kind == kindTransfer) return false;
    if (sub != null && subOf(b) != sub) return false;
    if (!includeOneOff && b.oneOff) return false;
    return true;
  }
}

class CatSum {
  double sum = 0;
  int count = 0;
}

class FinSummary {
  double income = 0, expenses = 0, transfers = 0;
  int incomeCount = 0, expenseCount = 0, transferCount = 0;

  /// Nur bei gewähltem Konto: Transfers, die auf dieses Konto eingehen (je Herkunftskonto).
  double transfersIn = 0;
  int transferInCount = 0;
  final transferInFrom = <String, double>{};

  /// Ist ein Konto gewählt? Dann wirken Transfers auf Einnahmen und Überschuss dieses Kontos.
  bool accountView = false;
  final months = <String>{};
  final expensesByCat = <String, CatSum>{};
  final incomeByCat = <String, CatSum>{};

  /// Einnahmen aus Buchungen, ohne Transfers.
  double get realSurplus => income - expenses;

  /// Einnahmen einschließlich eingehender Transfers (nur bei gewähltem Konto, sonst gleich [income]).
  double get incomeWithTransfers => accountView ? income + transfersIn : income;

  /// Überschuss: Bei gewähltem Konto zählen eingehende Transfers dazu und ausgehende ab,
  /// über alle Konten heben sich Transfers auf.
  double get surplus => accountView ? realSurplus + transfersIn - transfers : realSurplus;

  /// Sparquote nur aus echten Einnahmen und Ausgaben, nie aus Transfers.
  double? get savingsRate => income > 0 ? realSurplus / income : null;
  int get monthCount => months.length;
  double get avgExpensesPerMonth => months.isEmpty ? 0 : expenses / months.length;
  int get bookingCount => incomeCount + expenseCount;
}

/// Bucht die Zahlen aller zählenden Buchungen, die zum Filter passen.
FinSummary summarize(Iterable<Booking> all, FinFilter f, DateTime today) {
  final s = FinSummary()..accountView = f.account != null;
  final noAcc = f.account == null ? f : f.copyWith(account: () => null);
  for (final b in all) {
    if (b.source == sourceRideBookAfter2024) continue;
    if (isPlanned(b, today)) continue;
    if (!FinRules.counts(b)) continue;
    if (s.accountView &&
        b.kind == kindTransfer &&
        b.toAccount == f.account &&
        b.account != f.account &&
        noAcc.matches(b)) {
      s.transfersIn += b.amount;
      s.transferInCount++;
      final from = (b.account ?? '').isEmpty ? '?' : b.account!;
      s.transferInFrom[from] = (s.transferInFrom[from] ?? 0) + b.amount;
    }
    if (!f.matches(b)) continue;
    if (b.kind == kindTransfer) {
      s.transfers += b.amount;
      s.transferCount++;
      continue;
    }
    if (b.date != null) s.months.add(b.date!.substring(0, 7));
    final cat = catOf(b);
    if (b.kind == kindIncome) {
      s.income += b.amount;
      s.incomeCount++;
      final c = s.incomeByCat.putIfAbsent(cat, CatSum.new);
      c.sum += b.amount;
      c.count++;
    } else {
      s.expenses += b.amount;
      s.expenseCount++;
      final c = s.expensesByCat.putIfAbsent(cat, CatSum.new);
      c.sum += b.amount;
      c.count++;
    }
  }
  return s;
}

/// Kontostand je Konto: Startsaldo + Einnahmen − Ausgaben − ausgehende Transfers
/// + eingehende Transfers (nur Buchungen bis heute).
Map<String, double> balances(Iterable<Booking> all, Map<String, double> start, DateTime today) {
  final m = <String, double>{...start};
  void add(String? acc, double v) {
    if (acc == null || acc.isEmpty) return;
    m[acc] = (m[acc] ?? 0) + v;
  }

  for (final b in all) {
    if (b.source == sourceRideBookAfter2024 || isPlanned(b, today)) continue;
    switch (b.kind) {
      case kindIncome:
        add(b.account, b.amount);
      case kindTransfer:
        add(b.account, -b.amount);
        add(b.toAccount, b.amount);
      default:
        add(b.account, -b.amount);
    }
  }
  return m;
}
