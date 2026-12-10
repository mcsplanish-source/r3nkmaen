import 'package:material_ui/material_ui.dart';

import '../data/checks.dart';
import '../data/closing.dart';
import '../data/finance_repo.dart';
import '../data/plausi_repo.dart';
import '../logic/finance.dart';
import '../logic/finance_check.dart';
import '../ui/services.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'auswertungen/report_view.dart';
import 'finanzen/accounts_page.dart';
import 'finanzen/fin_widgets.dart';
import 'finanzen/report_pages.dart';
import 'pruefung_page.dart';

/// Letzter Tag des Monats als ISO-Datum.
String monatsEnde(int year, int month) {
  final d = DateTime(year, month + 1, 0);
  return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

/// Monatsabschluss in vier Schritten: Konten ansehen und abgleichen, Auffälligkeiten prüfen,
/// Sicherung anlegen, Abschlusstag setzen. Jeder Schritt ist einzeln aufrufbar.
class MonatsabschlussPage extends StatefulWidget {
  const MonatsabschlussPage({super.key});
  @override
  State<MonatsabschlussPage> createState() => _MonatsabschlussPageState();
}

class _MonatsabschlussPageState extends State<MonatsabschlussPage> {
  late int year, month;
  String? closing;
  int? findings, finFindings;
  Map<String, double> saldo = const {};
  bool loading = true;
  String? backupInfo;
  bool backupBusy = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    // Standard: der letzte abgeschlossene Monat.
    final v = DateTime(n.year, n.month - 1, 1);
    year = v.year;
    month = v.month;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  Future<void> _load() async {
    final repo = Services.of(context).repo;
    setState(() => loading = true);
    final c = await repo.closingDate();
    final dismissedRows = await repo.watchDismissed().first;
    final keys = PlausiRepo.keysOf(dismissedRows);
    final f = await DataChecks(repo.db).run(dismissed: keys);
    final all = await repo.watchAllBookings().first;
    final known = {for (final x in await repo.watchChoices('konto').first) x.label};
    final fin = runChecks(all, known, DateTime.now(), dismissed: keys);
    final settings = await repo.watchSettings().first;
    final end = DateTime(year, month + 1, 0);
    final bal = balances(all, repo.startBalancesOf(settings), end);
    if (!mounted) return;
    setState(() {
      closing = c;
      findings = f.length;
      finFindings = fin.where((x) => !x.info && x.count > 0).length;
      saldo = bal;
      loading = false;
    });
  }

  Future<void> _push(Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
    if (mounted) await _load();
  }

  Future<void> _backup() async {
    final s = Services.of(context);
    setState(() => backupBusy = true);
    try {
      final f = await s.backup.create('monatsabschluss');
      if (mounted) setState(() => backupInfo = 'Sicherung angelegt: ${f.path.split(RegExp(r'[\\/]')).last}');
    } catch (e) {
      if (mounted) setState(() => backupInfo = 'Die Sicherung ist fehlgeschlagen: $e');
    } finally {
      if (mounted) setState(() => backupBusy = false);
    }
  }

  Future<void> _sperren() async {
    final repo = Services.of(context).repo;
    final iso = monatsEnde(year, month);
    final d = DateTime.parse(iso);
    if (!await confirm(context,
        'Alles bis ${dateFmt.format(d)} wird gesperrt. Danach lassen sich Einträge in dieser Zeit nicht mehr ändern oder löschen. '
        'Sie können die Sperre in den Einstellungen wieder aufheben. Setzen?',
        ok: 'Sperren')) {
      return;
    }
    await repo.setClosingDate(iso);
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final iso = monatsEnde(year, month);
    final schonGesperrt = closing != null && closing!.compareTo(iso) >= 0;
    final endText = dateFmt.format(DateTime.parse(iso));
    Widget schritt(int n, String titel, bool? ok, List<Widget> children) => SectionCard(
          title: '$n. $titel',
          accent: ok == null ? null : (ok ? AppColors.positive : AppColors.redText),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
        );
    return Scaffold(
      appBar: AppBar(title: const Text('Monatsabschluss')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(12), children: [
              const Text('Vier Schritte am Monatsende. Sie können jeden Schritt einzeln machen und in beliebiger Reihenfolge zurückkehren.'),
              const SizedBox(height: 8),
              MonthYearBar(
                  year: year,
                  month: month,
                  onChanged: (y, m) {
                    setState(() {
                      year = y;
                      month = m ?? month;
                      backupInfo = null;
                    });
                    _load();
                  }),
              const SizedBox(height: 8),
              schritt(1, 'Konten abgleichen', null, [
                Text('Kontostände am $endText:'),
                for (final e in (saldo.entries.toList()..sort((a, b) => a.key.compareTo(b.key))))
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Row(children: [
                      Expanded(child: Text(e.key)),
                      Text(fmtEur(e.value), style: TextStyle(color: e.value < 0 ? AppColors.redText : null)),
                    ]),
                  ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                    onPressed: () => _push(Scaffold(appBar: AppBar(title: const Text('Konten')), body: const AccountsPage())),
                    icon: const Icon(Icons.balance),
                    label: const Text('Konten öffnen und mit der Bank abgleichen')),
              ]),
              schritt(2, 'Auffälligkeiten prüfen', findings == 0 && finFindings == 0, [
                Text(findings == 0 && finFindings == 0
                    ? 'Keine Auffälligkeiten.'
                    : 'Datenprüfung: $findings Auffälligkeiten. Finanz-Prüfung: $finFindings Prüfungen mit Befund.'),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  OutlinedButton.icon(
                      onPressed: () => _push(const PruefungPage()), icon: const Icon(Icons.fact_check_outlined), label: const Text('Datenprüfung')),
                  OutlinedButton.icon(
                      onPressed: () => _push(Scaffold(appBar: AppBar(title: const Text('Finanz-Prüfung')), body: const CheckPage())),
                      icon: const Icon(Icons.rule),
                      label: const Text('Finanz-Prüfung')),
                ]),
              ]),
              schritt(3, 'Sicherung anlegen', backupInfo?.startsWith('Sicherung angelegt'), [
                const Text('Legen Sie vor dem Sperren eine Sicherung an, falls später doch etwas korrigiert werden muss.'),
                const SizedBox(height: 8),
                FilledButton.icon(
                    onPressed: backupBusy ? null : _backup, icon: const Icon(Icons.save_alt), label: const Text('Sicherung jetzt anlegen')),
                if (backupInfo != null) Padding(padding: const EdgeInsets.only(top: 6), child: Text(backupInfo!)),
              ]),
              schritt(4, 'Abschlusstag setzen', schonGesperrt, [
                Text(closing == null
                    ? 'Es ist noch kein Abschlusstag gesetzt.'
                    : 'Aktueller Abschlusstag: ${dateFmt.format(DateTime.parse(closing!))}.'),
                if (schonGesperrt) const Text('Dieser Monat ist schon gesperrt.'),
                const SizedBox(height: 8),
                FilledButton.icon(
                    onPressed: schonGesperrt ? null : _sperren,
                    icon: const Icon(Icons.lock_outline),
                    label: Text('Bis $endText sperren')),
              ]),
              const SizedBox(height: 40),
            ]),
    );
  }
}
