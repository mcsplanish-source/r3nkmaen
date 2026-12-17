import 'package:material_ui/material_ui.dart';

import '../../data/work_repo.dart';
import '../../logic/dates.dart';
import '../../logic/kalender_kopf.dart';
import '../../logic/work.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../finanzen/fin_widgets.dart';
import '../reiten/forms.dart';
import 'work_scope.dart';

/// Kalender: Monatsansicht mit Dienst, Soll und Ist je Tag.
class WorkCalendarTab extends StatefulWidget {
  const WorkCalendarTab({super.key});
  @override
  State<WorkCalendarTab> createState() => _WorkCalendarTabState();
}

class _WorkCalendarTabState extends State<WorkCalendarTab> {
  late int year, month;
  final selected = <String>{};
  String? lastPicked;
  final _scroll = ScrollController();
  final _heuteKey = GlobalKey();
  KopfFelder felder = KopfFelder.alle;
  bool _felderGeladen = false;

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    year = n.year;
    month = n.month;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_felderGeladen) {
      _felderGeladen = true;
      Services.of(context).repo.localValue(KopfFelder.key).then((v) {
        if (mounted) setState(() => felder = KopfFelder.parse(v));
      }).catchError((_) {});
    }
  }

  void _setFelder(KopfFelder f) {
    setState(() => felder = f);
    Services.of(context).repo.setLocalValue(KopfFelder.key, f.encode()).catchError((_) {});
  }

  /// „Zeiten“: einstellen, welche Stundenwerte über dem Monat und in den Tageszeilen stehen.
  Future<void> _felderDialog(BuildContext context) => showDialog<void>(
        context: context,
        builder: (c) => StatefulBuilder(
          builder: (c, setS) {
            Widget box(KopfFeld f) => CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: felder.on(f),
                  title: Text(f.label),
                  subtitle: Text(f.hinweis, style: TextStyle(fontSize: 11, color: AppColors.textDim)),
                  onChanged: (_) {
                    _setFelder(felder.toggled(f));
                    setS(() {});
                  },
                );
            return AlertDialog(
              title: const Text('Angezeigte Zeiten'),
              content: SizedBox(
                width: 360,
                child: SingleChildScrollView(
                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Über dem Monat', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.petrolDark)),
                    for (final f in KopfFeld.values)
                      if (f.imKopf) box(f),
                    const Divider(),
                    Text('In jeder Tageszeile', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.petrolDark)),
                    for (final f in KopfFeld.values)
                      if (!f.imKopf) box(f),
                    const SizedBox(height: 6),
                    Text('Gilt nur für dieses Gerät. An der Rechnung ändert sich nichts.',
                        style: TextStyle(fontSize: 11, color: AppColors.textDim)),
                  ]),
                ),
              ),
              actions: [
                TextButton(
                    onPressed: () {
                      _setFelder(KopfFelder.alle);
                      setS(() {});
                    },
                    child: const Text('Alle zeigen')),
                TextButton(onPressed: () => Navigator.of(c).pop(), child: const Text('Fertig')),
              ],
            );
          },
        ),
      );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Neuer Monat: Liste wieder oben beginnen, sonst bliebe die Scrollposition des alten Monats stehen.
  void _setMonth(int y, int m) {
    setState(() {
      year = y;
      month = m;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  /// „Heute“: zum aktuellen Monat wechseln und den heutigen Tag in der Liste zeigen,
  /// auch wenn der aktuelle Monat schon angezeigt wird.
  void _heute(DateTime today) {
    setState(() {
      year = today.year;
      month = today.month;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = _heuteKey.currentContext;
      if (c != null && c.mounted) Scrollable.ensureVisible(c, alignment: 0.1, duration: const Duration(milliseconds: 250));
    });
  }

  void _toggle(String iso, List<DayCalc> days, {bool range = false}) => setState(() {
        if (range && lastPicked != null) {
          final a = days.indexWhere((x) => isoOfDay(x.date) == lastPicked);
          final b = days.indexWhere((x) => isoOfDay(x.date) == iso);
          if (a >= 0 && b >= 0) {
            for (var i = a < b ? a : b; i <= (a < b ? b : a); i++) {
              selected.add(isoOfDay(days[i].date));
            }
            lastPicked = iso;
            return;
          }
        }
        if (!selected.add(iso)) selected.remove(iso);
        lastPicked = iso;
      });

  void _shift(int delta) {
    final t = year * 12 + month - 1 + delta;
    _setMonth(t ~/ 12, t % 12 + 1);
  }

  @override
  Widget build(BuildContext context) {
    return WorkScope(builder: (context, data) {
      final y = data.year(year);
      final days = y.days.where((d) => d.date.month == month).toList();
      final m = y.months[month - 1];
      final years = [for (var i = 2026; i <= 2035; i++) i];
      final kopf = <Widget>[
        if (felder.on(KopfFeld.uebertrag))
          _UebertragChip(minutes: data.calc.uebertragVormonat(year, month), year: year, month: month),
        if (felder.on(KopfFeld.soll)) AmpelChip('Soll ${hhmm(m.soll)}', level: 0),
        if (felder.on(KopfFeld.ist)) AmpelChip('Ist ${hhmm(m.ist)}', level: 0),
        if (felder.on(KopfFeld.mehrMinder))
          AmpelChip('Mehr/Minder ${hhmm(m.ist - m.soll, sign: true)}', level: m.ist - m.soll >= 0 ? 0 : 1),
        if (felder.on(KopfFeld.kontoEnde)) AmpelChip('Konto Monatsende ${hhmm(m.konto)}', level: 0),
        if (felder.on(KopfFeld.tagesaktuell))
          _TagesaktuellChip(minutes: data.calc.tagesaktuellesKonto(year, month, data.today), year: year, month: month, today: data.today),
        if (m.kappung > 0 && felder.on(KopfFeld.kappung)) AmpelChip('Verfall Kappung ${hhmm(m.kappung)}', level: 2),
      ];
      return Scaffold(
        backgroundColor: Colors.transparent,
        floatingActionButton: selected.isNotEmpty ? null : FloatingActionButton.extended(
          onPressed: () => editRange(context, data, DateTime(year, month, 1)),
          icon: const Icon(Icons.date_range),
          label: const Text('Zeitraum'),
          backgroundColor: AppColors.petrol,
          foregroundColor: Colors.white,
        ),
        body: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Wrap(spacing: 6, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
              IconButton(tooltip: 'Vorheriger Monat', icon: const Icon(Icons.chevron_left), onPressed: () => _shift(-1)),
              PassendeBreite(
                minWidth: 130,
                child: DropdownButtonFormField<int>(
                  key: ValueKey('m$month'),
                  isExpanded: true,
                  initialValue: month,
                  decoration: const InputDecoration(isDense: true),
                  items: [for (var i = 1; i <= 12; i++) DropdownMenuItem(value: i, child: Text(monthNames[i - 1]))],
                  onChanged: (v) => _setMonth(year, v ?? month),
                ),
              ),
              PassendeBreite(
                minWidth: 92,
                child: DropdownButtonFormField<int>(
                  key: ValueKey('y$year'),
                  isExpanded: true,
                  initialValue: years.contains(year) ? year : null,
                  decoration: const InputDecoration(isDense: true),
                  items: [for (final i in years) DropdownMenuItem(value: i, child: Text('$i'))],
                  onChanged: (v) => _setMonth(v ?? year, month),
                ),
              ),
              IconButton(tooltip: 'Nächster Monat', icon: const Icon(Icons.chevron_right), onPressed: () => _shift(1)),
              TextButton(onPressed: () => _heute(data.today), child: const Text('Heute')),
              TextButton.icon(
                onPressed: () => _felderDialog(context),
                icon: const Icon(Icons.tune, size: 18),
                label: Text(felder.ausCount == 0 ? 'Zeiten' : 'Zeiten (${felder.ausCount} aus)'),
              ),
            ]),
          ),
          if (kopf.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
              child: SizedBox(width: double.infinity, child: Wrap(spacing: 8, runSpacing: 4, children: kopf)),
            ),
          if (selected.isNotEmpty)
            _SelectionBar(
              count: selected.length,
              data: data,
              dates: selected,
              onClose: () => setState(selected.clear),
            ),
          Expanded(
            // Höchstens 31 Tage: alle Zeilen bauen, damit „Heute“ zur heutigen Zeile springen kann.
            child: SingleChildScrollView(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 88),
              child: Column(children: [
                for (final d in days)
                  _DayTile(
                    key: d.date == data.today ? _heuteKey : null,
                    d: d,
                    data: data,
                    felder: felder,
                    selected: selected.contains(isoOfDay(d.date)),
                    onTap: selected.isNotEmpty ? () => _toggle(isoOfDay(d.date), days) : null,
                    onLongPress: () => _toggle(isoOfDay(d.date), days, range: selected.isNotEmpty),
                  ),
              ]),
            ),
          ),
        ]),
      );
    });
  }
}

/// Überstunden aus dem Vormonat (Stundenkonto am Ende des Vormonats) mit Vorzeichen.
class _UebertragChip extends StatelessWidget {
  const _UebertragChip({required this.minutes, required this.year, required this.month});
  final int minutes, year, month;

  @override
  Widget build(BuildContext context) {
    final vm = DateTime(year, month, 0);
    final name = '${monthNames[vm.month - 1]}${vm.year != year ? ' ${vm.year}' : ''}';
    return Tooltip(
      message: 'Stundenkonto am Ende von $name, mit dem dieser Monat beginnt (wie „Konto Monatsende“ im Vormonat).',
      child: AmpelChip('Überstunden aus $name: ${hhmm(minutes, sign: true)}', level: minutes < 0 ? 3 : 0),
    );
  }
}

/// Tagesaktuelles Stundenkonto: Monatsbeginn nach vollem Soll plus das bis gestern Geleistete.
class _TagesaktuellChip extends StatelessWidget {
  const _TagesaktuellChip({required this.minutes, required this.year, required this.month, required this.today});
  final int minutes, year, month;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final erster = DateTime(year, month, 1);
    final naechster = DateTime(year, month + 1, 1);
    final String zusatz, hilfe;
    if (today.isBefore(erster)) {
      zusatz = ' (Monat noch nicht begonnen)';
      hilfe = 'Monatsbeginn nach Abzug des vollen Monatssolls; in diesem Monat ist noch nichts geleistet.';
    } else if (!today.isBefore(naechster)) {
      zusatz = ' (ganzer Monat)';
      hilfe = 'Monatsbeginn nach Abzug des vollen Monatssolls plus alle Tage des Monats (gleich dem Stand am Monatsende).';
    } else {
      zusatz = '';
      hilfe = 'Monatsbeginn nach Abzug des vollen Monatssolls plus die geleisteten Stunden bis gestern; der heutige Tag zählt noch nicht.';
    }
    return Tooltip(
      message: hilfe,
      child: AmpelChip('Tagesaktuelles Stundenkonto$zusatz: ${hhmm(minutes, sign: true)}', level: minutes < 0 ? 3 : 0),
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({super.key, required this.d, required this.data, this.felder = KopfFelder.alle, this.selected = false, this.onTap, this.onLongPress});
  final DayCalc d;
  final WorkData data;
  final KopfFelder felder;
  final bool selected;
  final VoidCallback? onTap, onLongPress;

  @override
  Widget build(BuildContext context) {
    final dt = d.date;
    final isToday = dt == data.today;
    final weekend = dt.weekday >= 6;
    final bg = AppColors.dienst(d.dienst) ??
        (d.holiday != null
            ? AppColors.red
            : weekend
                ? AppColors.creamDark
                : AppColors.card);
    final changed = d.changed || d.entry?.hours != null;
    final kw = _isoWeek(dt);
    final ferien = data.config.ferienName(dt);
    return Card(
      color: bg,
      shape: (isToday || selected)
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(color: selected ? AppColors.orangeText : AppColors.petrol, width: selected ? 3.5 : 2.5))
          : null,
      margin: const EdgeInsets.symmetric(vertical: 2),
      child: InkWell(
        onTap: onTap ?? () => quickDay(context, data, dt),
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(children: [
            SizedBox(
              width: 58,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${dt.day}.${dt.month}.', style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('${weekdayShort[dt.weekday - 1]} · KW $kw', style: TextStyle(fontSize: 11, color: AppColors.textDim)),
              ]),
            ),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  d.dienst,
                  style: TextStyle(fontWeight: changed ? FontWeight.bold : FontWeight.normal, color: changed ? AppColors.inputText : null),
                  overflow: TextOverflow.ellipsis,
                ),
                if (d.holiday != null || ferien != null || (d.entry?.note ?? '').isNotEmpty || d.plannedBucket != null || d.changed)
                  Text(
                    [
                      if (d.holiday != null) d.holiday!,
                      ?ferien,
                      if (d.changed) 'Plan: ${d.plan.label}',
                      if (d.plannedBucket != null) 'geplant: ${d.entry!.planned}',
                      ?d.entry?.note,
                    ].join(' · '),
                    style: TextStyle(fontSize: 11, color: AppColors.textDim),
                    overflow: TextOverflow.ellipsis,
                  ),
              ]),
            ),
            if (felder.on(KopfFeld.tagIst) || felder.on(KopfFeld.tagSoll))
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                if (felder.on(KopfFeld.tagIst))
                  Text('Ist ${hhmm(d.ist)}', style: TextStyle(fontWeight: FontWeight.w600, color: d.entry?.hours != null ? AppColors.inputText : null)),
                if (felder.on(KopfFeld.tagSoll)) Text('Soll ${hhmm(d.soll)}', style: TextStyle(fontSize: 11, color: AppColors.textDim)),
              ]),
          ]),
        ),
      ),
    );
  }
}

int _isoWeek(DateTime d) {
  return isoWeekOf(d);
}

List<String> _urlaubArten(WorkData data) => [
      for (final a in data.config.dienste)
        if (a.account != null || a.name == 'Dienstbefreiung') a.name
    ];

Future<void> editWorkDay(BuildContext context, WorkData data, DateTime date) async {
  final repo = Services.of(context).repo;
  final iso = isoOfDay(date);
  final e = data.entries[iso];
  final calc = data.day(date);
  String? change = e?.change, planned = e?.planned;
  final hours = TextEditingController(text: e?.hours == null ? '' : hhmm(e!.hours!));
  final night = TextEditingController(text: e?.night == null ? '' : hhmm(e!.night!));
  final note = TextEditingController(text: e?.note ?? '');
  final names = [for (final a in data.config.dienste) a.name];
  await showDialog<void>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setS) => AlertDialog(
        title: Text('${weekdayShort[date.weekday - 1]}, ${dateFmt.format(date)}'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('Plan nach Rhythmus: ${calc.plan.label} (${hhmm(calc.plan.minutes)})'
                  '${calc.holiday == null ? '' : ' · ${calc.holiday}'}  ·  Soll ${hhmm(calc.soll)}',
                  style: TextStyle(color: AppColors.textDim)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                isExpanded: true,
                initialValue: names.contains(change) ? change : null,
                decoration: const InputDecoration(labelText: 'Änderung (Dienst tatsächlich)'),
                items: [
                  const DropdownMenuItem<String?>(value: null, child: Text('keine (Plan-Dienst)')),
                  for (final n in names) DropdownMenuItem<String?>(value: n, child: Text(n)),
                ],
                onChanged: (v) => setS(() => change = v),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String?>(
                isExpanded: true,
                initialValue: _urlaubArten(data).contains(planned) ? planned : null,
                decoration: const InputDecoration(labelText: 'Urlaub geplant (nur Planung)', helperText: 'Zum Löschen „nicht geplant“ wählen'),
                items: [
                  const DropdownMenuItem<String?>(value: null, child: Text('nicht geplant')),
                  for (final n in _urlaubArten(data)) DropdownMenuItem<String?>(value: n, child: Text(n)),
                ],
                onChanged: (v) => setS(() => planned = v),
              ),
              const SizedBox(height: 10),
              TextBox(hours, 'Stunden abweichend (hh:mm, leer = automatisch)'),
              const SizedBox(height: 10),
              TextBox(night, 'Nachtstunden abweichend (hh:mm, nur Zusatzurlaub)'),
              const SizedBox(height: 10),
              TextBox(note, 'Bemerkung', lines: 2),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
          FilledButton(
            onPressed: () async {
              final h = hours.text.trim().isEmpty ? null : parseHhmm(hours.text);
              final nt = night.text.trim().isEmpty ? null : parseHhmm(night.text);
              if ((hours.text.trim().isNotEmpty && h == null) || (night.text.trim().isNotEmpty && nt == null)) {
                toast(c, 'Bitte Stunden als hh:mm eingeben, z. B. 8:45.');
                return;
              }
              await repo.saveWorkDay(iso,
                  change: change, planned: planned, hours: h, night: nt, note: note.text.trim());
              if (c.mounted) Navigator.pop(c);
            },
            child: const Text('Speichern'),
          ),
        ],
      ),
    ),
  );
  hours.dispose();
  night.dispose();
  note.dispose();
}


/// Setzt Dienst/Planung für mehrere Tage und bietet danach „Rückgängig“ an.
/// [reset] entfernt Änderung, abweichende Stunden und Nachtstunden (zurück auf Plan).
Future<void> applyDays(BuildContext context, WorkData data, List<String> dates,
    {String? change, String? planned, bool clearPlanned = false, bool reset = false, String? message}) async {
  final repo = Services.of(context).repo;
  final messenger = ScaffoldMessenger.of(context);
  final before = {for (final d in dates) d: data.entries[d]};
  try {
    for (final d in dates) {
      final e = before[d];
      await repo.saveWorkDay(d,
          change: reset ? null : (change ?? e?.change),
          planned: clearPlanned ? null : (planned ?? e?.planned),
          hours: reset ? null : e?.hours,
          night: reset ? null : e?.night,
          note: e?.note);
    }
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Nicht möglich: $e')));
    return;
  }
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(
    content: Text(message ?? '${dates.length} ${dates.length == 1 ? 'Tag' : 'Tage'} geändert.'),
    duration: const Duration(seconds: 8),
    action: SnackBarAction(
      label: 'Rückgängig',
      onPressed: () async {
        for (final d in dates) {
          final e = before[d];
          await repo.saveWorkDay(d, change: e?.change, planned: e?.planned, hours: e?.hours, night: e?.night, note: e?.note);
        }
      },
    ),
  ));
}

/// Tippen auf einen Tag: Dienste zum Antippen, dazu Tauschen/Kopieren und die ausführliche Maske.
Future<void> quickDay(BuildContext context, WorkData data, DateTime date) async {
  final iso = isoOfDay(date);
  final calc = data.day(date);
  final names = [for (final a in data.config.dienste) a.name];
  final choice = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (c) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('${weekdayShort[date.weekday - 1]}, ${dateFmt.format(date)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text('Jetzt: ${calc.dienst}${calc.changed ? ' (Plan: ${calc.plan.label})' : ''}',
              style: TextStyle(color: AppColors.textDim)),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final n in names)
              ActionChip(
                label: Text(n),
                backgroundColor: AppColors.dienst(n),
                onPressed: () => Navigator.pop(c, 'd:$n'),
              ),
          ]),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (calc.changed || data.entries[iso]?.hours != null || data.entries[iso]?.night != null)
              OutlinedButton.icon(
                  onPressed: () => Navigator.pop(c, 'reset'), icon: const Icon(Icons.undo), label: const Text('Zurück auf Plan')),
            OutlinedButton.icon(
                onPressed: () => Navigator.pop(c, 'swap'), icon: const Icon(Icons.swap_horiz), label: const Text('Tauschen / kopieren')),
            OutlinedButton.icon(
                onPressed: () => Navigator.pop(c, 'more'), icon: const Icon(Icons.tune), label: const Text('Weitere Angaben')),
          ]),
        ]),
      ),
    ),
  );
  if (choice == null || !context.mounted) return;
  if (choice == 'more') return editWorkDay(context, data, date);
  if (choice == 'reset') return applyDays(context, data, [iso], reset: true, message: 'Zurück auf Plan.');
  if (choice == 'swap') return swapDays(context, data, date);
  final n = choice.substring(2);
  // Entspricht der gewählte Dienst dem Plan, entfällt die Änderung.
  final same = n == calc.plan.dienst && data.entries[iso]?.change == null;
  if (same) return;
  await applyDays(context, data, [iso], change: n, message: '${weekdayShort[date.weekday - 1]} ${dateFmt.format(date)}: $n');
}

/// Dienst eines Tages auf einen anderen Tag kopieren oder beide Tage tauschen.
Future<void> swapDays(BuildContext context, WorkData data, DateTime from) async {
  var other = addDays(from, 1);
  var swap = true;
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setS) => AlertDialog(
        title: Text('Dienst von ${dateFmt.format(from)}'),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Jetzt: ${data.day(from).dienst}'),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('Tauschen')),
              ButtonSegment(value: false, label: Text('Kopieren')),
            ],
            selected: {swap},
            onSelectionChanged: (s) => setS(() => swap = s.first),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () async {
              final d = await showDatePicker(context: c, initialDate: other, firstDate: DateTime(2000), lastDate: DateTime(2060));
              if (d != null) setS(() => other = d);
            },
            child: Text('Mit Tag: ${weekdayShort[other.weekday - 1]} ${dateFmt.format(other)}'),
          ),
          const SizedBox(height: 8),
          Text('Dort ist jetzt: ${data.day(other).dienst}', style: TextStyle(color: AppColors.textDim)),
          Text(swap ? 'Beide Tage tauschen ihre Dienste.' : 'Der Dienst wird auf den anderen Tag übertragen.',
              style: TextStyle(color: AppColors.textDim)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Abbrechen')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(swap ? 'Tauschen' : 'Kopieren')),
        ],
      ),
    ),
  );
  if (ok != true || !context.mounted) return;
  final a = isoOfDay(from), b = isoOfDay(other);
  if (a == b) return;
  final da = data.day(from).dienst, db = data.day(other).dienst;
  // Rückgängig muss beide Tage umfassen: erst Tag b setzen, dann ggf. Tag a, in einem Schritt.
  if (!swap) return applyDays(context, data, [b], change: da, message: 'Dienst auf ${dateFmt.format(other)} kopiert.');
  final repo = Services.of(context).repo;
  final messenger = ScaffoldMessenger.of(context);
  final ea = data.entries[a], eb = data.entries[b];
  Future<void> put(String iso, DayEntry? e, {String? change}) =>
      repo.saveWorkDay(iso, change: change, planned: e?.planned, hours: e?.hours, night: e?.night, note: e?.note);
  try {
    await put(a, ea, change: db);
    await put(b, eb, change: da);
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Nicht möglich: $e')));
    return;
  }
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(
    content: Text('${dateFmt.format(from)} und ${dateFmt.format(other)} getauscht.'),
    duration: const Duration(seconds: 8),
    action: SnackBarAction(
      label: 'Rückgängig',
      onPressed: () async {
        await put(a, ea, change: ea?.change);
        await put(b, eb, change: eb?.change);
      },
    ),
  ));
}

/// Leiste über dem Kalender, solange Tage ausgewählt sind.
class _SelectionBar extends StatelessWidget {
  const _SelectionBar({required this.count, required this.data, required this.dates, required this.onClose});
  final int count;
  final WorkData data;
  final Set<String> dates;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final list = dates.toList()..sort();
    Future<void> run(Future<void> Function() f) async {
      await f();
      onClose();
    }

    return Material(
      color: AppColors.yellow,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(children: [
          IconButton(tooltip: 'Auswahl beenden', icon: const Icon(Icons.close), onPressed: onClose),
          Expanded(child: Text('$count ${count == 1 ? 'Tag' : 'Tage'} gewählt', style: const TextStyle(fontWeight: FontWeight.bold))),
          PopupMenuButton<String>(
            tooltip: 'Aktion',
            child: Chip(avatar: const Icon(Icons.edit_calendar, size: 18), label: const Text('Ändern')),
            onSelected: (v) {
              if (v == 'dienst') {
                run(() async {
                  final n = await _pickName(context, 'Dienst für $count Tage', [for (final a in data.config.dienste) a.name]);
                  if (n != null && context.mounted) await applyDays(context, data, list, change: n);
                });
              } else if (v == 'plan') {
                run(() async {
                  final n = await _pickName(context, 'Urlaub planen für $count Tage', _urlaubArten(data));
                  if (n != null && context.mounted) await applyDays(context, data, list, planned: n);
                });
              } else if (v == 'clearplan') {
                run(() => applyDays(context, data, list, clearPlanned: true, message: 'Planung gelöscht.'));
              } else if (v == 'reset') {
                run(() => applyDays(context, data, list, reset: true, message: 'Zurück auf Plan.'));
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'dienst', child: Text('Dienst setzen …')),
              PopupMenuItem(value: 'plan', child: Text('Urlaub planen …')),
              PopupMenuItem(value: 'clearplan', child: Text('Planung löschen')),
              PopupMenuItem(value: 'reset', child: Text('Zurück auf Plan')),
            ],
          ),
        ]),
      ),
    );
  }
}

Future<String?> _pickName(BuildContext context, String title, List<String> names) => showDialog<String>(
      context: context,
      builder: (c) => SimpleDialog(
        title: Text(title),
        children: [for (final n in names) SimpleDialogOption(onPressed: () => Navigator.pop(c, n), child: Text(n))],
      ),
    );

List<String> _rangeDates(WorkData data, DateTime from, DateTime to, Set<int> weekdays, bool skipFree) => [
      for (var d = from; !d.isAfter(to); d = DateTime(d.year, d.month, d.day + 1))
        if (weekdays.contains(d.weekday) && !(skipFree && data.day(d).soll == 0)) isoOfDay(d)
    ];

Future<void> editRange(BuildContext context, WorkData data, DateTime start) async {
  DateTime from = start, to = start;
  String? change;
  var mode = 0, skipFree = true; // 0 genommen, 1 geplant, 2 Planung löschen, 3 zurück auf Plan
  final weekdays = <int>{1, 2, 3, 4, 5, 6, 7};
  final names = [for (final a in data.config.dienste) a.name];
  final dates = await showDialog<List<String>>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setS) {
        Future<void> pick(bool isFrom) async {
          final d = await showDatePicker(
              context: c, initialDate: isFrom ? from : to, firstDate: DateTime(2000), lastDate: DateTime(2060));
          if (d == null) return;
          setS(() {
            if (isFrom) {
              from = d;
              if (to.isBefore(from)) to = d;
            } else {
              to = d;
              if (to.isBefore(from)) from = d;
            }
          });
        }

        final asPlan = mode == 1;
        final choices = asPlan ? _urlaubArten(data) : names;
        final preview = _rangeDates(data, from, to, weekdays, mode < 2 && skipFree);
        const modeLabels = ['Genommen', 'Geplant', 'Plan löschen', 'Zurück auf Plan'];
        return AlertDialog(
          title: const Text('Zeitraum eintragen'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  Expanded(child: OutlinedButton(onPressed: () => pick(true), child: Text('Von ${dateFmt.format(from)}'))),
                  const SizedBox(width: 8),
                  Expanded(child: OutlinedButton(onPressed: () => pick(false), child: Text('Bis ${dateFmt.format(to)}'))),
                ]),
                const SizedBox(height: 10),
                Wrap(spacing: 6, runSpacing: 4, children: [
                  for (var i = 0; i < modeLabels.length; i++)
                    ChoiceChip(
                      label: Text(modeLabels[i]),
                      selected: mode == i,
                      onSelected: (_) => setS(() {
                        mode = i;
                        change = null;
                      }),
                    ),
                ]),
                const SizedBox(height: 10),
                if (mode == 2)
                  Text('Entfernt die geplante Urlaubsart (Urlaub „geplant“) an allen Tagen des Zeitraums. '
                      'Tatsächlich eingetragene Dienste bleiben unverändert.',
                      style: TextStyle(color: AppColors.textDim))
                else if (mode == 3)
                  Text('Entfernt Änderungen und abweichende Stunden im Zeitraum: Es gilt wieder der Dienst nach Rhythmus. '
                      'Geplanter Urlaub und Bemerkungen bleiben.',
                      style: TextStyle(color: AppColors.textDim))
                else
                  DropdownButtonFormField<String?>(
                    isExpanded: true,
                    initialValue: choices.contains(change) ? change : null,
                    decoration: InputDecoration(labelText: asPlan ? 'Urlaub geplant' : 'Dienst'),
                    items: [for (final n in choices) DropdownMenuItem<String?>(value: n, child: Text(n))],
                    onChanged: (v) => setS(() => change = v),
                  ),
                const SizedBox(height: 8),
                Text('Nur an diesen Wochentagen:', style: TextStyle(color: AppColors.textDim)),
                Wrap(spacing: 4, children: [
                  for (var i = 1; i <= 7; i++)
                    FilterChip(
                      label: Text(weekdayShort[i - 1]),
                      selected: weekdays.contains(i),
                      onSelected: (v) => setS(() => v ? weekdays.add(i) : weekdays.remove(i)),
                    ),
                ]),
                if (mode < 2)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Freie Tage auslassen'),
                    subtitle: const Text('Wochenenden und Feiertage ohne Soll'),
                    value: skipFree,
                    onChanged: (v) => setS(() => skipFree = v),
                  ),
                const SizedBox(height: 4),
                Text('${preview.length} ${preview.length == 1 ? 'Tag wird' : 'Tage werden'} geändert.',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
            FilledButton(
              onPressed: () {
                if (mode < 2 && change == null) {
                  toast(c, 'Bitte eine Dienstart wählen.');
                  return;
                }
                if (preview.isEmpty) {
                  toast(c, 'Im Zeitraum bleibt kein Tag übrig.');
                  return;
                }
                if (preview.length > 400) {
                  toast(c, 'Der Zeitraum ist zu lang.');
                  return;
                }
                Navigator.pop(c, preview);
              },
              child: const Text('Eintragen'),
            ),
          ],
        );
      },
    ),
  );
  if (dates == null || !context.mounted) return;
  await applyDays(context, data, dates,
      change: mode == 0 ? change : null,
      planned: mode == 1 ? change : null,
      clearPlanned: mode == 2,
      reset: mode == 3,
      message: switch (mode) {
        2 => 'Planung für ${dates.length} Tage gelöscht.',
        3 => '${dates.length} Tage zurück auf Plan.',
        _ => '${dates.length} Tage eingetragen.',
      });
}
