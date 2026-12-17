import '../../logic/erinnerung_wahl.dart';
import '../erinnerung_feld.dart';
import 'package:flutter/services.dart' show FilteringTextInputFormatter, TextEditingValue, TextInputFormatter, TextSelection;
import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/kalender_repo.dart';
import '../../logic/dates.dart';
import '../../logic/kalender/day.dart';
import '../../logic/kalender/recurrence.dart';
import '../../logic/kalender/series.dart';
import '../../logic/kalender/termin.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../../ui/rueckgaengig.dart';

const _weekdayShort = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

/// Wiederholung im Formular: null = keine.
const _freqLabels = <RecurrenceFreq?, String>{
  null: 'keine (einmaliger Termin)',
  RecurrenceFreq.daily: 'täglich',
  RecurrenceFreq.weekly: 'wöchentlich',
  RecurrenceFreq.monthly: 'monatlich',
  RecurrenceFreq.yearly: 'jährlich',
};

const _unitLabels = {
  RecurrenceFreq.daily: 'Tag(e)',
  RecurrenceFreq.weekly: 'Woche(n)',
  RecurrenceFreq.monthly: 'Monat(e)',
  RecurrenceFreq.yearly: 'Jahr(e)',
};

String _hm(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// Liest eine eingetippte Uhrzeit: „9“, „930“, „0930“, „9:30“, „09.30“. null, wenn ungültig.
TimeOfDay? parseTime(String text) {
  final t = text.trim().replaceAll('.', ':').replaceAll(',', ':');
  int h, m;
  if (t.contains(':')) {
    final parts = t.split(':');
    if (parts.length != 2 || parts[0].isEmpty || parts[1].isEmpty) return null;
    final a = int.tryParse(parts[0]), b = int.tryParse(parts[1]);
    if (a == null || b == null || parts[1].length > 2) return null;
    h = a;
    m = b;
  } else {
    if (t.isEmpty || t.length > 4 || int.tryParse(t) == null) return null;
    if (t.length <= 2) {
      h = int.parse(t);
      m = 0;
    } else {
      h = int.parse(t.substring(0, t.length - 2));
      m = int.parse(t.substring(t.length - 2));
    }
  }
  if (h < 0 || h > 23 || m < 0 || m > 59) return null;
  return TimeOfDay(hour: h, minute: m);
}

/// Setzt beim Tippen von nur Ziffern den Doppelpunkt: „930“ wird „9:30“, „0930“ wird „09:30“.
class _TimeFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue neu) {
    final t = neu.text;
    if (t.contains(':') || t.length < 3 || t.length > 4 || int.tryParse(t) == null) return neu;
    final f = '${t.substring(0, t.length - 2)}:${t.substring(t.length - 2)}';
    return TextEditingValue(text: f, selection: TextSelection.collapsed(offset: f.length));
  }
}

/// Fragt bei Serien, worauf sich die Änderung bezieht. null = abgebrochen.
Future<SeriesScope?> askSeriesScope(BuildContext context, {required bool delete}) => showDialog<SeriesScope>(
      context: context,
      builder: (c) => SimpleDialog(
        title: Text(delete ? 'Serientermin löschen' : 'Serientermin ändern'),
        children: [
          for (final s in SeriesScope.values)
            SimpleDialogOption(onPressed: () => Navigator.pop(c, s), child: Text(s.label)),
          SimpleDialogOption(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
        ],
      ),
    );

/// Neuer Termin (optional am Tag [date]) oder Bearbeiten von [termin].
/// Bei Serien ist [termin] der Termin an einem Tag (aus [termineBetween]); die Serie selbst
/// wird aus der Datenbank geholt.
///
/// [copy]: [termin] dient nur als Vorlage; es entsteht ein neuer Einzeltermin am heutigen Tag
/// (Uhrzeit, Dauer, Kategorie, Ort, Notiz und Erinnerung werden übernommen).
Future<void> editTermin(BuildContext context, {Termin? termin, DateTime? date, DateTime? at, bool copy = false}) async {
  final repo = Services.of(context).repo;
  final cats = await repo.calCategories();
  final master = termin == null || copy ? null : await repo.termin(termin.id);
  if (!context.mounted) return;
  final occurrence = termin?.firstDay;

  final now = DateTime.now();
  final base = at ?? date ?? DateTime(now.year, now.month, now.day);
  final title = TextEditingController(text: termin?.title ?? '');
  final location = TextEditingController(text: termin?.location ?? '');
  final note = TextEditingController(text: termin?.note ?? '');
  var allDay = termin?.allDay ?? false;
  var startDay = termin == null || copy
      ? DateTime(base.year, base.month, base.day)
      : DateTime(termin.start.year, termin.start.month, termin.start.day);
  var startTime = termin == null
      ? (at != null ? TimeOfDay.fromDateTime(at) : TimeOfDay(hour: now.hour + 1 > 23 ? 9 : now.hour + 1, minute: 0))
      : TimeOfDay.fromDateTime(termin.start);
  var endDay = termin == null
      ? startDay
      : (copy
          ? startDay.add(Duration(days: DateTime(termin.end.year, termin.end.month, termin.end.day)
              .difference(DateTime(termin.start.year, termin.start.month, termin.start.day)).inDays))
          : DateTime(termin.end.year, termin.end.month, termin.end.day));
  var endTime = termin == null
      ? (startTime.hour < 23 ? TimeOfDay(hour: startTime.hour + 1, minute: 0) : const TimeOfDay(hour: 23, minute: 59))
      : TimeOfDay.fromDateTime(termin.end);
  if (termin != null && !termin.allDay && termin.end.hour == 0 && termin.end.minute == 0 && termin.end.isAfter(termin.start)) {
    // endet um Mitternacht: als 24:00 des Vortags zeigen wäre verwirrend, also 23:59 am Starttag
    final last = termin.lastDay;
    endDay = copy ? startDay : DateTime(last.year, last.month, last.day);
    endTime = const TimeOfDay(hour: 23, minute: 59);
  }
  final startCtl = TextEditingController(text: _hm(startTime));
  final endCtl = TextEditingController(text: _hm(endTime));
  String? categoryId = termin?.categoryId ?? (cats.isEmpty ? null : cats.first.id);
  if (categoryId != null && !cats.any((c) => c.id == categoryId)) categoryId = null;
  final rule = master?.recurrence;
  RecurrenceFreq? freq = rule?.freq;
  var interval = rule?.interval ?? 1;
  var weekdays = {...?rule?.weekdays};
  DateTime? until = rule?.until == null ? null : DateTime(rule!.until!.year, rule.until!.month, rule.until!.day);
  var erinnerung = ErinnerungWahl.parse(termin?.reminder);
  String? error;
  var busy = false; // gegen doppeltes Speichern oder Löschen

  Termin build(String id) {
    startTime = parseTime(startCtl.text) ?? startTime;
    endTime = parseTime(endCtl.text) ?? endTime;
    final s = allDay ? startDay : DateTime(startDay.year, startDay.month, startDay.day, startTime.hour, startTime.minute);
    final e = allDay ? endDay : DateTime(endDay.year, endDay.month, endDay.day, endTime.hour, endTime.minute);
    return Termin(
      id: id,
      title: title.text.trim(),
      start: s,
      end: e,
      allDay: allDay,
      categoryId: categoryId,
      location: location.text.trim(),
      note: note.text.trim(),
      recurrence: freq == null
          ? null
          : Recurrence(
              freq: freq!,
              interval: interval < 1 ? 1 : interval,
              weekdays: freq == RecurrenceFreq.weekly ? weekdays : const {},
              until: until == null ? null : Day.fromDateTime(until!),
            ),
      exdates: master?.exdates ?? const {},
      // „Minuten vor dem Beginn“ gibt es nur mit Uhrzeit; ganztägig gilt dann wieder der Standard.
      reminder: allDay && erinnerung is ErinnerungVorher ? null : erinnerung.encoded,
    );
  }

  String? validate(Termin t) {
    if (!allDay && (parseTime(startCtl.text) == null || parseTime(endCtl.text) == null)) {
      return 'Bitte die Uhrzeit als Stunden:Minuten eingeben, z. B. 9:30.';
    }
    if (t.title.isEmpty) return 'Bitte einen Titel eingeben.';
    if (t.allDay ? t.end.isBefore(t.start) : !t.end.isAfter(t.start)) return 'Das Ende liegt vor dem Beginn.';
    if (t.recurrence?.until != null && t.recurrence!.until!.isBefore(t.firstDay)) return 'Die Serie endet vor dem ersten Termin.';
    return null;
  }

  await showDialog<void>(
    context: context,
    builder: (c) => StatefulBuilder(builder: (c, setS) {
      /// Schließt nur diesen Dialog, auch wenn das Speichern länger gedauert hat.
      void close() {
        if (c.mounted && (ModalRoute.of(c)?.isCurrent ?? false)) Navigator.pop(c);
      }

      Future<DateTime?> pickDay(DateTime initial) =>
          showDatePicker(context: c, initialDate: initial, firstDate: DateTime(2000), lastDate: DateTime(2100));
      Future<TimeOfDay?> pickTime(TimeOfDay initial) => showTimePicker(context: c, initialTime: initial);

      Widget dayButton(String label, DateTime value, void Function(DateTime) set) => OutlinedButton.icon(
            icon: const Icon(Icons.event, size: 18),
            label: Text('$label ${dateFmt.format(value)}'),
            onPressed: () async {
              final d = await pickDay(value);
              if (d != null) setS(() => set(d));
            },
          );
      /// Uhrzeit per Tastatur („930“ genügt); der Knopf daneben öffnet auf Wunsch die Uhr.
      Widget timeField(TextEditingController ctl, TimeOfDay Function() get, void Function(TimeOfDay) set, {Key? key, VoidCallback? done}) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SchriftBreite(
                width: 84,
                child: TextField(
                  key: key,
                  controller: ctl,
                  keyboardType: TextInputType.datetime,
                  textAlign: TextAlign.center,
                  style: inputTextStyle,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9:.,]')), _TimeFormatter()],
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: 'hh:mm',
                    errorText: parseTime(ctl.text) == null ? ' ' : null,
                    errorStyle: const TextStyle(fontSize: 0, height: 0),
                  ),
                  onChanged: (v) {
                    final t = parseTime(v);
                    setS(() {
                      if (t != null) set(t);
                    });
                  },
                  onEditingComplete: () {
                    final t = parseTime(ctl.text);
                    if (t != null) {
                      ctl.text = _hm(t);
                      setS(() => done?.call());
                    }
                    FocusScope.of(c).nextFocus();
                  },
                ),
              ),
              IconButton(
                tooltip: 'Uhr öffnen',
                icon: const Icon(Icons.schedule, size: 20),
                onPressed: () async {
                  final t = await pickTime(parseTime(ctl.text) ?? get());
                  if (t != null) {
                    ctl.text = _hm(t);
                    setS(() {
                      set(t);
                      done?.call();
                    });
                  }
                },
              ),
            ],
          );

      return AlertDialog(
        title: Text(termin == null ? 'Neuer Termin' : (copy ? 'Termin kopieren' : 'Termin bearbeiten')),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextField(
                key: const ValueKey('termin-titel'),
                controller: title,
                autofocus: termin == null,
                style: inputTextStyle,
                decoration: const InputDecoration(labelText: 'Titel'),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Ganztägig'),
                value: allDay,
                onChanged: (v) => setS(() => allDay = v),
              ),
              Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                dayButton('Beginn', startDay, (d) {
                  final shift = daysBetween(startDay, d);
                  startDay = DateTime(d.year, d.month, d.day);
                  endDay = DateTime(endDay.year, endDay.month, endDay.day + shift);
                }),
                if (!allDay) timeField(startCtl, () => startTime, (t) => startTime = t, key: const ValueKey('termin-von'), done: () {
                  // Liegt das Ende nicht nach dem Beginn, wird es auf eine Stunde später gesetzt.
                  final sMin = startTime.hour * 60 + startTime.minute, eMin = endTime.hour * 60 + endTime.minute;
                  if (endDay == startDay && eMin <= sMin) {
                    final n = sMin + 60 > 1439 ? 1439 : sMin + 60;
                    endTime = TimeOfDay(hour: n ~/ 60, minute: n % 60);
                    endCtl.text = _hm(endTime);
                  }
                }),
              ]),
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                dayButton('Ende', endDay, (d) => endDay = DateTime(d.year, d.month, d.day)),
                if (!allDay) timeField(endCtl, () => endTime, (t) => endTime = t, key: const ValueKey('termin-bis')),
              ]),
              const SizedBox(height: 12),
              DropdownButtonFormField<String?>(
                isExpanded: true,
                initialValue: categoryId,
                decoration: const InputDecoration(labelText: 'Kategorie'),
                items: [
                  const DropdownMenuItem<String?>(value: null, child: Text('ohne Kategorie')),
                  for (final k in cats)
                    DropdownMenuItem<String?>(
                      value: k.id,
                      child: Row(children: [
                        Container(width: 12, height: 12, decoration: BoxDecoration(color: Color(k.color), shape: BoxShape.circle)),
                        const SizedBox(width: 8),
                        Flexible(child: Text(k.name, overflow: TextOverflow.ellipsis)),
                      ]),
                    ),
                ],
                onChanged: (v) => setS(() => categoryId = v),
              ),
              const SizedBox(height: 12),
              ErinnerungFeld(wert: erinnerung, vorBeginn: !allDay, onChanged: (v) => setS(() => erinnerung = v)),
              const SizedBox(height: 12),
              TextField(controller: location, style: inputTextStyle, decoration: const InputDecoration(labelText: 'Ort')),
              const SizedBox(height: 12),
              DropdownButtonFormField<RecurrenceFreq?>(
                isExpanded: true,
                initialValue: freq,
                decoration: const InputDecoration(labelText: 'Wiederholen'),
                items: [for (final e in _freqLabels.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
                onChanged: (v) => setS(() => freq = v),
              ),
              if (freq != null) ...[
                const SizedBox(height: 8),
                Row(children: [
                  const Text('alle '),
                  SchriftBreite(
                    width: 56,
                    child: TextFormField(
                      initialValue: '$interval',
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      style: inputTextStyle,
                      decoration: const InputDecoration(isDense: true),
                      onChanged: (v) => interval = int.tryParse(v.trim()) ?? 1,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(_unitLabels[freq]!),
                ]),
                if (freq == RecurrenceFreq.weekly) ...[
                  const SizedBox(height: 8),
                  Wrap(spacing: 4, runSpacing: 4, children: [
                    for (var i = 1; i <= 7; i++)
                      FilterChip(
                        label: Text(_weekdayShort[i - 1]),
                        selected: weekdays.isEmpty ? startDay.weekday == i : weekdays.contains(i),
                        onSelected: (on) => setS(() {
                          if (weekdays.isEmpty) weekdays = {startDay.weekday};
                          on ? weekdays.add(i) : weekdays.remove(i);
                        }),
                      ),
                  ]),
                ],
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.event_busy, size: 18),
                      label: Text(until == null ? 'Ende der Serie: offen' : 'Serie bis ${dateFmt.format(until!)}'),
                      onPressed: () async {
                        final d = await pickDay(until ?? startDay);
                        if (d != null) setS(() => until = d);
                      },
                    ),
                  ),
                  if (until != null)
                    IconButton(tooltip: 'Ohne Ende', icon: const Icon(Icons.clear), onPressed: () => setS(() => until = null)),
                ]),
                if (rule != null && freq != null && occurrence != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text('Serie: ${recurrenceLabel(rule, master!.firstDay)}',
                        style: TextStyle(fontSize: 12, color: AppColors.textDim)),
                  ),
              ],
              const SizedBox(height: 12),
              TextField(controller: note, maxLines: 3, style: inputTextStyle, decoration: const InputDecoration(labelText: 'Notiz')),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(error!, style: TextStyle(color: AppColors.redText)),
                ),
            ]),
          ),
        ),
        actions: [
          if (master != null)
            TextButton(
              onPressed: () async {
                if (busy) return;
                if (master.isSeries) {
                  final scope = await askSeriesScope(c, delete: true);
                  if (scope == null) return;
                  busy = true;
                  if (c.mounted) await mitRueckgaengig(c, 'Termin gelöscht.', () => repo.applySeriesChange(deleteInSeries(master, occurrence!, scope)));
                } else {
                  if (!await confirm(c, 'Termin „${master.title}“ wirklich löschen?', ok: 'Löschen')) return;
                  busy = true;
                  if (c.mounted) await mitRueckgaengig(c, 'Termin gelöscht.', () => repo.deleteTermin(master.id));
                }
                close();
              },
              child: Text('Löschen', style: TextStyle(color: AppColors.redText)),
            ),
          if (master != null)
            TextButton(
              onPressed: () {
                if (busy) return;
                busy = true;
                final src = termin!;
                Navigator.pop(c);
                editTermin(context, termin: src, copy: true);
              },
              child: const Text('Kopieren'),
            ),
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
          FilledButton(
            onPressed: () async {
              if (busy) return;
              final t = build(master?.id ?? '');
              final msg = validate(t);
              if (msg != null) {
                setS(() => error = msg);
                return;
              }
              if (master == null) {
                busy = true;
                if (copy) {
                  await mitRueckgaengig(c, 'Kopie gespeichert.', () => repo.saveTermin(t));
                } else {
                  await repo.saveTermin(t);
                }
              } else if (master.isSeries) {
                final scope = await askSeriesScope(c, delete: false);
                if (scope == null) return;
                busy = true;
                await repo.applySeriesChange(editInSeries(master, t, occurrence!, scope, repo.newId));
              } else {
                busy = true;
                await repo.saveTermin(t);
              }
              close();
            },
            child: const Text('Speichern'),
          ),
        ],
      );
    }),
  );
}

/// Farbe einer Kategorie (Termine ohne Kategorie: grau-blau).
Color terminColor(Termin t, Map<String, CalCategory> cats) => Color(cats[t.categoryId]?.color ?? noCategoryColor);

/// Eine Zeile „09:00–10:00 Titel · Ort“ mit Farbbalken; Antippen bearbeitet.
class TerminTile extends StatelessWidget {
  const TerminTile({super.key, required this.termin, required this.cats, this.on, this.onTap});
  final Termin termin;
  final Map<String, CalCategory> cats;
  final Day? on;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = termin;
    return InkWell(
      onTap: onTap ?? () => editTermin(context, termin: t),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 4, height: 34, color: terminColor(t, cats)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.title, style: const TextStyle(fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
              Text(
                [
                  terminZeit(t, on: on),
                  if (t.location.isNotEmpty) t.location,
                  if (t.isSeries) 'Serie',
                ].join(' · '),
                style: TextStyle(fontSize: 12, color: AppColors.textDim),
                overflow: TextOverflow.ellipsis,
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
