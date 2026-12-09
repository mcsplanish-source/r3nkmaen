import '../data/db.dart';
import 'finance.dart';

/// Ergebnis des Abgleichs eines Kontos mit dem Kontostand der Bank.
class ReconcileResult {
  ReconcileResult(this.saldo, this.diff, this.recent, this.causes);
  final double saldo; // Saldo laut Programm am Stichtag (einschließlich)
  final double diff; // Bank minus Programm
  final List<Booking> recent;
  final List<String> causes;
  bool get matches => diff.abs() < 0.005;
}

double _delta(Booking b, String account) {
  switch (b.kind) {
    case kindIncome:
      return b.account == account ? b.amount : 0;
    case kindTransfer:
      return (b.account == account ? -b.amount : 0) + (b.toAccount == account ? b.amount : 0);
    default:
      return b.account == account ? -b.amount : 0;
  }
}

/// Saldo bis einschließlich [dayIso] (Startsaldo plus alle Buchungen bis zu diesem Tag).
double saldoAt(Iterable<Booking> all, double start, String account, String dayIso) {
  var s = start;
  for (final b in all) {
    if (b.deleted || b.source == sourceRideBookAfter2024) continue;
    if (b.date == null || b.date!.compareTo(dayIso) > 0) continue;
    s += _delta(b, account);
  }
  return s;
}

String _eur(double v) => v.toStringAsFixed(2).replaceAll('.', ',');

/// Vergleicht den Kontostand der Bank mit dem Programm und nennt mögliche Ursachen.
/// Es wird nichts verändert.
ReconcileResult reconcile(Iterable<Booking> all, double start, String account, String dayIso, double bank) {
  final mine = all
      .where((b) => !b.deleted && b.source != sourceRideBookAfter2024 && _delta(b, account) != 0)
      .toList()
    ..sort((a, b) => '${b.date}${b.at}'.compareTo('${a.date}${a.at}'));
  final upTo = mine.where((b) => b.date != null && b.date!.compareTo(dayIso) <= 0).toList();
  final saldo = saldoAt(all, start, account, dayIso);
  final diff = bank - saldo;
  final causes = <String>[];
  if (diff.abs() >= 0.005) {
    final abs = diff.abs();
    final exact = upTo.where((b) => (_delta(b, account).abs() - abs).abs() < 0.005).toList();
    for (final b in exact.take(3)) {
      final wrongWay = (_delta(b, account) > 0) == (diff < 0);
      causes.add(wrongWay
          ? 'Die Buchung vom ${b.date} über ${_eur(b.amount)} € ist genau so hoch wie die Differenz: Fehlt sie bei der Bank, oder wurde sie dort anders gebucht?'
          : 'Die Buchung vom ${b.date} über ${_eur(b.amount)} € ist genau so hoch wie die Differenz: Wurde sie im Programm vergessen oder doppelt erfasst?');
    }
    final seen = <String, int>{};
    for (final b in upTo) {
      final k = '${b.date}|${_delta(b, account).toStringAsFixed(2)}|${b.note ?? ''}';
      seen[k] = (seen[k] ?? 0) + 1;
    }
    for (final e in seen.entries.where((e) => e.value > 1).take(3)) {
      final p = e.key.split('|');
      causes.add('Doppelt erfasst? Am ${p[0]} gibt es ${e.value} gleiche Buchungen über ${_eur(double.parse(p[1]).abs())} €.');
    }
    if (start == 0) {
      causes.add('Für dieses Konto ist kein Startsaldo eingetragen. Die Differenz könnte der Kontostand vor der ersten Buchung sein.');
    }
    final after = mine.where((b) => b.date != null && b.date!.compareTo(dayIso) > 0).length;
    if (after > 0) {
      causes.add('Es gibt $after Buchungen nach dem Stichtag. Sie sind hier nicht enthalten, die Bank könnte sie schon gebucht haben.');
    }
    if (causes.isEmpty) causes.add('Keine eindeutige Ursache gefunden. Vergleichen Sie die letzten Buchungen unten mit dem Kontoauszug.');
  }
  return ReconcileResult(saldo, diff, upTo.take(12).toList(), causes);
}
