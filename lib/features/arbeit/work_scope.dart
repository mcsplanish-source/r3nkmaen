import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/work_repo.dart';
import '../../logic/work.dart';
import '../../ui/services.dart';
import '../../ui/widgets.dart';

/// Alle Arbeitsdaten für die Reiter: Konfiguration, Eingaben und die Rechnung.
class WorkData {
  WorkData(this.config, this.entries, this.today, [this.raw = const []]) : calc = WorkCalc(config, entries);
  final WorkConfig config;
  final Map<String, DayEntry> entries;
  final DateTime today;
  final WorkCalc calc;
  final List<Entry> raw;

  List<Entry> rawOf(String type) => [for (final e in raw) if (e.type == type && !e.deleted) e];

  YearResult year(int y) => calc.year(y);
  DayCalc day(DateTime d) => calcDay(config, d, entries[isoOfDay(d)]);

  /// Stundenkonto bis einschließlich heute (Anfang + Ist − Soll − Zuführungen).
  int kontoToday() {
    final y = year(today.year);
    var k = y.values.startMin;
    for (final d in y.days) {
      if (d.date.isAfter(today)) break;
      k += d.ist - d.soll;
    }
    for (final t in config.transfers) {
      if (t.date.year == today.year && !t.date.isAfter(today)) k -= t.minutes;
    }
    final kd = y.kappungDate;
    if (kd != null && y.kappung > 0 && !today.isBefore(kd)) k -= y.kappung;
    return k;
  }

  /// Stundenkonto heute, wenn das volle Monatssoll schon zum Monatsbeginn abgezogen wäre
  /// (Übertrag + Ist bis heute − volles Monatssoll).
  int kontoNachSollToday() {
    final y = year(today.year);
    var rest = 0;
    for (final d in y.days) {
      if (d.date.month == today.month && d.date.isAfter(today)) rest += d.soll;
    }
    return kontoToday() - rest;
  }

  /// Warnung vor dem Stichtag der Stundenkonto-Kappung, null wenn nichts verfällt oder der Stichtag noch fern ist.
  String? kappungHinweis() {
    final y = year(today.year);
    final kd = y.kappungDate;
    if (kd == null || y.kappung <= 0) return null;
    if (today.isAfter(kd)) return 'Am ${dateFmt.format(kd)} sind ${hhmm(y.kappung)} Stundenkonto verfallen (Grenze ${hhmm(config.rules.kontoCap)}).';
    if (kd.difference(today).inDays > 100) return null;
    return 'Am ${dateFmt.format(kd)} verfallen mit dem jetzigen Plan ${hhmm(y.kappung)} Stundenkonto '
        '(Grenze ${hhmm(config.rules.kontoCap)}, Stand davor ${hhmm(y.kontoVorKappung)}). Eine Übertragung ins Langzeitkonto vorher verhindert das.';
  }

  /// Warnung vor dem AZV-Verfall zum 31.12. (ab Oktober), null wenn nichts verfällt.
  String? azvHinweis() {
    final y = year(today.year);
    if (y.azvVerfall <= 0 || today.month < 10) return null;
    return 'Zum 31.12. verfallen ${hhmm(y.azvVerfall)} AZV.';
  }
}

class WorkScope extends StatelessWidget {
  const WorkScope({super.key, required this.builder});
  final Widget Function(BuildContext context, WorkData data) builder;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return StreamBuilder<List<Entry>>(
      stream: repo.watchWorkEntries(),
      builder: (context, es) => StreamBuilder<List<WorkDay>>(
        stream: repo.watchWorkDays(),
        builder: (context, ds) {
          if (!es.hasData || !ds.hasData) return const SizedBox();
          final n = DateTime.now();
          final data = WorkData(buildWorkConfig(es.data!), dayEntriesOf(ds.data!), DateTime(n.year, n.month, n.day), es.data!);
          return builder(context, data);
        },
      ),
    );
  }
}

const weekdayShort = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];
