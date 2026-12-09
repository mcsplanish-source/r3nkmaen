import 'dart:typed_data';

import '../data/finance_repo.dart';
import '../data/repo.dart';
import 'xlsx_reader.dart';

class SettingsReport {
  int budgets = 0, fixed = 0, oneOffRules = 0, oneOffMarked = 0;
}

/// Liest das Blatt „Einstellungen“ der Auswertung (v1.9): Monatsbudgets (A/B ab Zeile 6),
/// Fixkosten (D/E), einmalige Posten (J Notiz mit *, K Betrag, L Bemerkung).
/// Wiederholtes Einlesen ist unschädlich (gleiche Einträge werden aktualisiert).
class FinanceSettingsImporter {
  static Future<SettingsReport> run(Repo repo, Uint8List bytes) async {
    final book = XlsxBook.open(bytes);
    final sh = book.sheet('Einstellungen');
    if (sh == null) {
      throw const FormatException('Das Blatt „Einstellungen“ fehlt. Bitte die Auswertung (v1.9) wählen.');
    }
    final r = SettingsReport();
    // Jede Liste endet an der ersten leeren Zeile (darunter stehen Hinweistexte).
    var budgetsOpen = true, fixOpen = true, ruleOpen = true;
    for (var row = 6; row <= sh.maxRow; row++) {
      final cat = sh.text(row, 1);
      final bud = sh.number(row, 2);
      if (cat == null) budgetsOpen = false;
      if (budgetsOpen && bud != null && bud > 0) {
        await repo.setBudget(cat!, bud);
        r.budgets++;
      }
      final fc = sh.text(row, 4);
      if (fc == null) fixOpen = false;
      if (fixOpen) {
        await repo.addFixCost(fc!, sh.text(row, 5) ?? '');
        r.fixed++;
      }
      final pat = sh.text(row, 10);
      if (pat == null) ruleOpen = false;
      if (ruleOpen) {
        await repo.addOneOffRule(pat!, sh.number(row, 11), sh.text(row, 12) ?? '');
        r.oneOffRules++;
      }
    }
    r.oneOffMarked = await repo.applyOneOffRules();
    return r;
  }
}
