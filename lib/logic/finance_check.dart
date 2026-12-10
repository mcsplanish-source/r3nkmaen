import '../data/db.dart';
import 'finance.dart';

/// Eine Prüfung der Datenprüfung: 0 Info/in Ordnung, 1 Hinweis, 2 Fehler.
class FinCheck {
  FinCheck(this.title, this.level, this.items, {this.info = false, this.explain});
  final String title;
  final int level;
  final List<Booking> items;
  final bool info;

  /// Erklärung in Klartext, was der Befund bedeutet und was man tun kann.
  final String? explain;
  int get count => items.length;

  /// Kennung für „Kein Plausifehler“ eines Befunds.
  static String keyOf(String title, Booking b) => 'fin|$title|${b.id}';
  bool get dismissable => !info && !title.startsWith('Abstimmung');
  bool get ok => count == 0;
}

List<FinCheck> runChecks(Iterable<Booking> all, Set<String> knownAccounts, DateTime today, {Set<String> dismissed = const {}}) {
  final rows = all.where((b) => b.source != sourceRideBookAfter2024).toList();
  final planned = rows.where((b) => isFuture(b, today)).toList();
  final zero = rows.where((b) => b.amount == 0).toList();
  final negative = rows.where((b) => b.amount < 0).toList();
  final noTarget = rows.where((b) => b.kind == kindTransfer && (b.toAccount ?? '').isEmpty).toList();
  final sameAcc = rows.where((b) => b.kind == kindTransfer && b.toAccount == b.account && (b.toAccount ?? '').isNotEmpty).toList();
  final unknownAcc = rows
      .where((b) =>
          b.source != sourceRideBook &&
          ((b.account ?? '').isEmpty || (knownAccounts.isNotEmpty && !knownAccounts.contains(b.account))))
      .toList();
  final noCat = rows.where((b) => b.kind != kindTransfer && (b.category ?? '').isEmpty).toList();
  final seen = <String, Booking>{};
  final dups = <Booking>[];
  for (final b in rows) {
    final k = '${b.date}|${b.at}|${b.account}|${b.category}|${b.subcategory}|${b.note}|${b.amount}|${b.kind}';
    if (seen.containsKey(k)) {
      dups.add(b);
    } else {
      seen[k] = b;
    }
  }
  final big = rows.where((b) => b.amount > 2000 && b.kind != kindTransfer && !isPlanned(b, today)).toList();
  final oneOff = rows.where((b) => b.oneOff).toList();
  final unmatched = all.where((b) => b.source == sourceRideBookAfter2024).toList();
  // Abstimmung: Summe der Kategorien = Summe der Kennzahlen
  final s = summarize(all, const FinFilter(), today);
  final catSum = s.expensesByCat.values.fold<double>(0, (a, c) => a + c.sum) +
      s.incomeByCat.values.fold<double>(0, (a, c) => a + c.sum);
  final mismatch = (catSum - (s.income + s.expenses)).abs() > 0.005;
  final checks = [
    FinCheck('Anzahl Buchungen: ${rows.length}', 0, const [], info: true),
    FinCheck('Datum nicht erreicht (geplante Buchungen, zählen noch nicht)', 1, planned),
    FinCheck('Betrag 0 €', 1, zero),
    FinCheck('Betrag negativ', 2, negative),
    FinCheck('Transfer ohne Zielkonto', 2, noTarget),
    FinCheck('Transfer auf dasselbe Konto', 2, sameAcc),
    FinCheck('Konto fehlt oder ist unbekannt', 2, unknownAcc),
    FinCheck('Kategorie fehlt', 2, noCat),
    FinCheck('Mögliche Doppelte (gleiche Zeit, Konto, Kategorie, Notiz, Betrag)', 1, dups),
    FinCheck('Reittagebuch-Ausgaben ab 2024 ohne Money-Manager-Gegenstück', 1, unmatched,
        explain: 'Diese Ausgaben stehen nur im Reittagebuch (Pferd, Datum, Betrag und Notiz siehe Zeile). '
            'Beim Import aus Money Manager ließ sich keine passende Buchung mit gleichem Datum und Betrag finden, '
            'der Betrag wird deshalb in den Finanzen nicht doppelt gezählt. Meist ist das gewollt, etwa bei Barzahlungen '
            'oder Ausgaben, die nie über ein Konto liefen. Dann tippen Sie rechts auf „Als erledigt markieren“. '
            'Fehlt die Buchung wirklich, legen Sie sie unter Buchungen an.'),
    FinCheck('Abstimmung: Kategoriesummen ≠ Kennzahlen', 2, mismatch ? rows.take(1).toList() : const []),
    FinCheck('Einmalige Posten (aus Auswertungen ausnehmbar): ${oneOff.length}', 0, oneOff, info: true),
    FinCheck('Einzelbuchungen über 2.000 € (zur Kontrolle): ${big.length}', 0, big, info: true),
  ];
  if (dismissed.isEmpty) return checks;
  return [
    for (final c in checks)
      c.dismissable
          ? FinCheck(c.title, c.level, [for (final b in c.items) if (!dismissed.contains(FinCheck.keyOf(c.title, b))) b], explain: c.explain)
          : c,
  ];
}
