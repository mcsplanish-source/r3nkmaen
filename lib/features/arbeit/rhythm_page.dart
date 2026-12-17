
import '../../data/closing.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/reiten_repo.dart';
import '../../data/work_repo.dart';
import '../../logic/dates.dart';
import '../../logic/work.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../reiten/forms.dart';
import 'work_scope.dart';
import '../../ui/rueckgaengig.dart';

/// Neuen Schichtrhythmus ab einem Stichtag anlegen oder ändern.
class RhythmPage extends StatefulWidget {
  const RhythmPage({super.key, required this.data, this.existing});
  final WorkData data;
  final RhythmChange? existing;

  @override
  State<RhythmPage> createState() => _RhythmPageState();
}

class _Row {
  _Row(this.label, this.dienst, String min) : min = TextEditingController(text: min);
  String label, dienst;
  final TextEditingController min;
}

class _RhythmPageState extends State<RhythmPage> {
  late String from;
  late int length;
  late int start;
  late bool leap;
  late final TextEditingController lengthCtl;
  final rows = <_Row>[];

  WorkConfig get cfg => widget.data.config;

  /// Vorschlag für die Stunden eines Dienstes.
  int _defaultMin(String dienst) {
    final d = cfg.dienst(dienst);
    if (d == null) return 0;
    return d.kind == 'min' ? d.minutes : (d.kind == 'plan' ? d.credit : 0);
  }

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    from = e != null ? isoDate(e.from) : isoDate(DateTime(DateTime.now().year, DateTime.now().month + 1, 1));
    length = e?.length ?? 21;
    start = e?.startDay ?? 1;
    leap = e?.leapAdjust ?? false;
    lengthCtl = TextEditingController(text: '$length');
    if (e != null) {
      for (final t in e.tage) {
        rows.add(_Row(t.label, t.dienst, hhmm(t.minutes)));
      }
    } else {
      // Vorbelegung: der bisherige Rhythmus, der sich wiederholt.
      final base = cfg.rhythmFor(DateTime.now())?.tage ?? cfg.zyklus;
      for (var i = 0; i < length; i++) {
        final t = base[i % base.length];
        rows.add(_Row('Tag ${i + 1}', t.dienst, hhmm(t.minutes)));
      }
    }
  }

  @override
  void dispose() {
    lengthCtl.dispose();
    for (final r in rows) {
      r.min.dispose();
    }
    super.dispose();
  }

  void _setLength(int n) {
    n = n.clamp(1, 60);
    setState(() {
      while (rows.length > n) {
        rows.removeLast().min.dispose();
      }
      while (rows.length < n) {
        final src = rows.isEmpty ? null : rows.first;
        rows.add(_Row('Tag ${rows.length + 1}', src?.dienst ?? 'Frei', src?.min.text ?? '0:00'));
      }
      length = n;
      if (start > n) start = n;
    });
  }

  Future<void> _save() async {
    final repo = Services.of(context).repo;
    final tage = <Map<String, Object?>>[];
    for (var i = 0; i < rows.length; i++) {
      final m = parseHhmm(rows[i].min.text);
      if (m == null) {
        toast(context, 'Tag ${i + 1}: Bitte Stunden als hh:mm angeben.');
        return;
      }
      tage.add({'label': rows[i].label, 'dienst': rows[i].dienst, 'min': m});
    }
    final closing = await repo.closingDate();
    if (closing != null && from.compareTo(closing) <= 0) {
      if (mounted) toast(context, 'Der Stichtag liegt vor dem Abschlusstag. Ein Rhythmus darf nur für die Zeit danach beginnen.');
      return;
    }
    final fromDay = DateTime.parse(from);
    final clash = cfg.rhythms.any((r) => r.id != widget.existing?.id && r.from == fromDay);
    if (clash && mounted) {
      toast(context, 'Für dieses Datum gibt es schon einen Rhythmus.');
      return;
    }
    final id = widget.existing?.id ?? 'wk-rhy-${repo.newId()}';
    await repo.putEntry(id, rhythmusType, 'ab $from', {'from': from, 'start': start, 'tage': tage, 'leap': leap});
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final e = widget.existing;
    if (e == null) return;
    if (!await confirm(context, 'Diesen Rhythmus löschen? Davor galt der vorherige Rhythmus, danach gilt er wieder.', ok: 'Löschen')) return;
    if (!mounted) return;
    final repo = Services.of(context).repo;
    await mitRueckgaengig(context, 'Rhythmus gelöscht.', () => repo.softDelete(repo.db.entries, e.id));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final names = [for (final d in cfg.dienste) d.name];
    final fromDay = DateTime.tryParse(from) ?? DateTime.now();
    final before = addDays(fromDay, -1);
    final prev = cfg.cycleInfo(before);
    return Scaffold(
      appBar: AppBar(title: Text(widget.existing == null ? 'Neuer Rhythmus' : 'Rhythmus ändern')),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        SectionCard(
          title: 'Gültig ab und Länge',
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            DateField(label: 'Gültig ab', value: from, onChanged: (v) => setState(() => from = v ?? from)),
            const SizedBox(height: 4),
            Text(
              'Bis zum Vortag (${dateFmt.format(before)}) gilt der bisherige Rhythmus; dort ist am Vortag Tag ${prev.day} von ${prev.length}.',
              style: TextStyle(color: AppColors.textDim, fontSize: 12),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: lengthCtl,
              keyboardType: TextInputType.number,
              style: inputTextStyle,
              decoration: const InputDecoration(labelText: 'Länge des Rhythmus in Tagen (1–60)', helperText: 'z. B. 21'),
              onChanged: (v) {
                final n = int.tryParse(v);
                if (n != null && n >= 1 && n <= 60) _setLength(n);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              key: ValueKey('start$length'),
              isExpanded: true,
              initialValue: start.clamp(1, length),
              decoration: const InputDecoration(labelText: 'Am Stichtag beginnt der Rhythmus mit Tag …'),
              items: [for (var i = 1; i <= length; i++) DropdownMenuItem(value: i, child: Text('Tag $i'))],
              onChanged: (v) => setState(() => start = v ?? start),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Schalttag-Ausgleich'),
              subtitle: const Text('Der 29.02. zählt im Rhythmus immer mit und wird in Jahren ohne 29.02. übersprungen '
                  '(wie beim bisherigen 10-Tage-Rhythmus). Aus: Der Rhythmus läuft einfach mit den echten Tagen weiter.'),
              value: leap,
              onChanged: (v) => setState(() => leap = v),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: 'Die $length Tage des Rhythmus',
          child: Column(children: [
            for (var i = 0; i < rows.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  SizedBox(width: 56, child: Text('Tag ${i + 1}', style: TextStyle(fontWeight: i + 1 == start ? FontWeight.bold : null))),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: names.contains(rows[i].dienst) ? rows[i].dienst : null,
                      decoration: const InputDecoration(isDense: true),
                      items: [for (final n in names) DropdownMenuItem(value: n, child: Text(n))],
                      onChanged: (v) => setState(() {
                        if (v == null) return;
                        rows[i].dienst = v;
                        rows[i].min.text = hhmm(_defaultMin(v));
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SchriftBreite(
                    width: 84,
                    child: TextField(
                      controller: rows[i].min,
                      style: inputTextStyle,
                      decoration: const InputDecoration(isDense: true, hintText: 'hh:mm'),
                    ),
                  ),
                ]),
              ),
            const SizedBox(height: 6),
            Text('Rechts stehen die Stunden des Tages (hh:mm). Beim Wechsel des Dienstes wird der Standardwert eingetragen und lässt sich ändern.',
                style: TextStyle(color: AppColors.textDim, fontSize: 12)),
          ]),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save), label: const Text('Speichern')),
          if (widget.existing != null)
            OutlinedButton.icon(onPressed: _delete, icon: const Icon(Icons.delete_outline), label: const Text('Löschen')),
        ]),
        const SizedBox(height: 40),
      ]),
    );
  }
}
