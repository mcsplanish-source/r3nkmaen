
import 'package:drift/drift.dart';

import '../data/db.dart';
import '../data/repo.dart';
import 'xlsx_reader.dart';

class SportReport {
  int runs = 0, sets = 0, others = 0, skipped = 0;
  final problems = <String>[];
}

/// Übernahme aus „Haushalt 2026 NEU.xlsx“: Lauftraining, Krafttraining, Anderer Sport.
/// Reiten kommt aus dem Reittagebuch. Wiederholtes Einlesen legt nur Fehlendes an.
class SportImporter {
  static int? seconds(XSheet sh, int row, int col) {
    final v = sh.at(row, col);
    if (v is double) return (v * 86400).round();
    if (v is DateTime) return v.hour * 3600 + v.minute * 60 + v.second;
    return null;
  }

  static String? _t(XSheet sh, int row, int col) {
    final v = sh.text(row, col)?.trim();
    return v == null || v.isEmpty ? null : v;
  }

  static Future<SportReport> run(Repo repo, Uint8List bytes) async {
    final book = XlsxBook.open(bytes);
    final lauf = book.sheet('Lauftraining');
    final kraft = book.sheet('Krafttraining');
    final other = book.sheet('Anderer Sport');
    if (lauf == null && kraft == null && other == null) {
      throw const FormatException('Keines der Blätter „Lauftraining“, „Krafttraining“ oder „Anderer Sport“ gefunden. '
          'Bitte „Haushalt 2026 NEU.xlsx“ wählen.');
    }
    final r = SportReport();
    final db = repo.db;
    final stamp = repo.stampFast();
    Future<Set<String>> ids(String table) async =>
        {for (final x in await db.customSelect('SELECT id FROM $table').get()) x.read<String>('id')};

    if (lauf != null) {
      final have = await ids('sport_runs');
      final add = <SportRunsCompanion>[];
      for (var row = 2; row <= lauf.maxRow; row++) {
        final date = lauf.date(row, 2);
        if (date == null) continue;
        final id = 'xl-run-$row';
        if (have.contains(id)) {
          r.skipped++;
          continue;
        }
        add.add(SportRunsCompanion.insert(
          id: id, updatedAt: stamp, updatedBy: repo.deviceId, createdAt: stamp, date: date,
          origin: Value('Haushalt 2026 NEU / Lauftraining / Zeile $row'),
          kind: Value(_t(lauf, row, 3)), km: Value(lauf.number(row, 4)), seconds: Value(seconds(lauf, row, 6)),
          pulseAvg: Value(lauf.integer(row, 8)), pulseMax: Value(lauf.integer(row, 9)),
          note: Value(_t(lauf, row, 10)), weather: Value(_t(lauf, row, 11)),
          shoes: Value(_t(lauf, row, 12)), watch: Value(_t(lauf, row, 13)),
        ));
      }
      await db.batch((b) => b.insertAll(db.sportRuns, add));
      r.runs = add.length;
    }
    if (kraft != null) {
      final have = await ids('sport_sets');
      final add = <SportSetsCompanion>[];
      var textNums = 0;
      for (var row = 2; row <= kraft.maxRow; row++) {
        final date = kraft.date(row, 2);
        final ex = _t(kraft, row, 5);
        if (date == null) continue;
        if (ex == null) {
          r.problems.add('Krafttraining Zeile $row ($date) hat keine Übung und wurde übersprungen.');
          continue;
        }
        if (kraft.at(row, 11) is String || kraft.at(row, 10) is String) textNums++;
        final id = 'xl-set-$row';
        if (have.contains(id)) {
          r.skipped++;
          continue;
        }
        add.add(SportSetsCompanion.insert(
          id: id, updatedAt: stamp, updatedBy: repo.deviceId, createdAt: stamp, date: date, exercise: ex,
          origin: Value('Haushalt 2026 NEU / Krafttraining / Zeile $row'),
          ord: Value(kraft.integer(row, 3)), goal: Value(_t(kraft, row, 4)), device: Value(_t(kraft, row, 6)),
          variant: Value(_t(kraft, row, 7)), side: Value(_t(kraft, row, 8)), setNo: Value(kraft.integer(row, 9)),
          kg: Value(kraft.number(row, 10)), reps: Value(kraft.integer(row, 11)),
          art: Value(_t(kraft, row, 12)), note: Value(_t(kraft, row, 13)),
        ));
      }
      await db.batch((b) => b.insertAll(db.sportSets, add));
      if (textNums > 0) {
        r.problems.add('Im Krafttraining standen in $textNums Zeilen Gewicht oder Wiederholungen als Text. Sie wurden als Zahl übernommen und zählen im Programm mit; die Sportanalyse in Excel zählt sie nicht.');
      }
      r.sets = add.length;
    }
    if (other != null) {
      final have = await ids('sport_other');
      final add = <SportOtherCompanion>[];
      for (var row = 2; row <= other.maxRow; row++) {
        final date = other.date(row, 2);
        final sp = _t(other, row, 3);
        if (date == null) continue;
        if (sp == null) {
          r.problems.add('Anderer Sport Zeile $row ($date) hat keine Sportart und wurde übersprungen.');
          continue;
        }
        final id = 'xl-oth-$row';
        if (have.contains(id)) {
          r.skipped++;
          continue;
        }
        add.add(SportOtherCompanion.insert(
          id: id, updatedAt: stamp, updatedBy: repo.deviceId, createdAt: stamp, date: date, sport: sp,
          origin: Value('Haushalt 2026 NEU / Anderer Sport / Zeile $row'),
          km: Value(other.number(row, 4)), seconds: Value(seconds(other, row, 5)),
          pulseAvg: Value(other.integer(row, 7)), pulseMax: Value(other.integer(row, 8)),
          note: Value(_t(other, row, 9)), weather: Value(_t(other, row, 10)),
          cost: Value(other.number(row, 11)), watch: Value(_t(other, row, 12)),
        ));
      }
      await db.batch((b) => b.insertAll(db.sportOther, add));
      r.others = add.length;
    }
    final reiten = book.sheet('Reiten');
    if (reiten != null) {
      var n = 0;
      for (var row = 2; row <= reiten.maxRow; row++) {
        if (reiten.date(row, 3) != null) n++;
      }
      if (n > 0) {
        r.problems.add('Das Blatt „Reiten“ enthält $n Einträge. Reiteinheiten kommen aus dem Reittagebuch und wurden hier nicht übernommen.');
      }
    }
    return r;
  }
}
