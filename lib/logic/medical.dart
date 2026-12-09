import 'dates.dart';
import '../data/db.dart';

const frist = 24; // Monate ab Rechnungsdatum
const warnDays = 90;

DateTime? _d(String? s) => s == null || s.length < 10 ? null : DateTime.tryParse(s.substring(0, 10));

DateTime addMonths(DateTime d, int m) {
  final t = d.year * 12 + d.month - 1 + m;
  final y = t ~/ 12, mo = t % 12 + 1;
  final last = DateTime(y, mo + 1, 0).day;
  return DateTime(y, mo, d.day > last ? last : d.day);
}

class MedFigures {
  MedFigures(this.b, DateTime today, {int fristMonths = frist, int warn = warnDays}) {
    final bill = _d(b.billDate);
    deadline = bill == null ? null : addMonths(bill, fristMonths);
    refund = (b.aidAmount ?? 0) + (b.insAmount ?? 0);
    own = b.amount - refund;
    final t = DateTime(today.year, today.month, today.day);
    final aidOpen = (b.aidApplied ?? '').isNotEmpty && (b.aidReceived ?? '').isEmpty;
    final insOpen = (b.insApplied ?? '').isNotEmpty && (b.insReceived ?? '').isEmpty;
    final anyReceived = (b.aidReceived ?? '').isNotEmpty || (b.insReceived ?? '').isNotEmpty;
    // Reihenfolge der Prüfungen wie im Excel-Blatt „Arzt & Vers.“
    if (b.closed) {
      status = 'Abgeschlossen';
    } else if ((b.paidOn ?? '').isEmpty) {
      status = 'Rechnung offen';
    } else if (aidOpen || insOpen) {
      status = anyReceived ? 'Teilweise erstattet' : 'Erstattung ausstehend';
    } else if (((b.aidApplied ?? '').isEmpty || (b.insApplied ?? '').isEmpty) && own > 0.005) {
      if (deadline == null) {
        status = anyReceived ? 'Teilweise erstattet' : 'Noch nicht beantragt';
      } else if (daysBetween(t, deadline!) < 0) {
        status = 'Frist abgelaufen';
      } else if (daysBetween(t, deadline!) <= warn) {
        status = 'Frist beachten';
      } else {
        status = anyReceived ? 'Teilweise erstattet' : 'Noch nicht beantragt';
      }
    } else {
      status = own > 0.005 ? 'Teilweise erstattet' : 'Abgeschlossen';
    }
  }

  final MedBill b;
  late final DateTime? deadline;
  late final double refund, own;
  late final String status;

  /// 0 grün, 1 gelb, 2 orange, 3 rot
  int get level => switch (status) {
        'Abgeschlossen' => 0,
        'Frist abgelaufen' => 3,
        'Frist beachten' || 'Rechnung offen' => 2,
        _ => 1,
      };
  bool get needsAttention => status == 'Frist abgelaufen' || status == 'Frist beachten';
}

class MedYear {
  MedYear(this.year);
  final int year;
  int count = 0;
  double bills = 0, aid = 0, ins = 0, refund = 0, own = 0;
  double? get quote => bills > 0 ? refund / bills : null;
}

class MedSummary {
  MedSummary(List<MedBill> all, DateTime today, {int fristMonths = frist, int warn = warnDays}) {
    for (final b in all) {
      final f = MedFigures(b, today, fristMonths: fristMonths, warn: warn);
      figures.add(f);
      count++;
      bills += b.amount;
      aid += b.aidAmount ?? 0;
      ins += b.insAmount ?? 0;
      refund += f.refund;
      own += f.own;
      if (f.status != 'Abgeschlossen') open++;
      if (f.needsAttention) attention++;
      final d = _d(b.billDate);
      if (d != null) {
        final y = years.putIfAbsent(d.year, () => MedYear(d.year));
        y.count++;
        y.bills += b.amount;
        y.aid += b.aidAmount ?? 0;
        y.ins += b.insAmount ?? 0;
        y.refund += f.refund;
        y.own += f.own;
      }
    }
  }
  final figures = <MedFigures>[];
  final years = <int, MedYear>{};
  int count = 0, open = 0, attention = 0;
  double bills = 0, aid = 0, ins = 0, refund = 0, own = 0;
  double? get quote => bills > 0 ? refund / bills : null;
  List<MedYear> get yearList => years.values.toList()..sort((a, b) => a.year.compareTo(b.year));
}
