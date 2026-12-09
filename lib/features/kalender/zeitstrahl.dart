import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../logic/kalender/day.dart';
import '../../logic/kalender/termin.dart';
import '../../ui/theme.dart';
import 'tages_daten.dart';
import 'termin_edit.dart';

const double stundenHoehe = 44;
const double _gutter = 38;
const _wd = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

/// Alles, was ein Tag im Zeitstrahl braucht.
class ZeitTag {
  const ZeitTag({
    required this.day,
    required this.termine,
    required this.chips,
    this.dienst,
    this.dienstCode = '',
    this.dienstColor,
    this.holiday,
    this.red = false,
  });

  final Day day;

  /// Name des Dienstes; null = Ebene „Dienst“ ist ausgeblendet.
  final String? dienst;
  final String dienstCode;
  final Color? dienstColor;
  final String? holiday;
  final bool red; // Sonntag oder Feiertag
  final List<Termin> termine;
  final List<TagesChip> chips;
}

Color _onColor(Color c) => c.computeLuminance() > 0.5 ? Colors.black87 : Colors.white;

/// Zeitstrahl 0–24 Uhr für einen Tag (Tagesansicht) oder sieben Tage nebeneinander (Woche).
/// Oben stehen je Tag Dienst, ganztägige Termine und die übrigen Einträge; Termine mit Uhrzeit
/// liegen als farbige Blöcke im Raster. Ein Tipp auf eine leere Stelle legt dort einen Termin an.
class Zeitstrahl extends StatefulWidget {
  const Zeitstrahl({
    super.key,
    required this.days,
    required this.cats,
    required this.onDayTap,
    required this.onTermin,
    required this.onNew,
  });

  final List<ZeitTag> days;
  final Map<String, CalCategory> cats;
  final ValueChanged<Day> onDayTap;
  final ValueChanged<Termin> onTermin;
  final ValueChanged<DateTime> onNew;

  @override
  State<Zeitstrahl> createState() => _ZeitstrahlState();
}

class _ZeitstrahlState extends State<Zeitstrahl> {
  final _scroll = ScrollController(initialScrollOffset: 6.5 * stundenHoehe);

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final days = widget.days;
    final single = days.length == 1;
    return Column(children: [
      _Kopf(days: days, cats: widget.cats, single: single, onDayTap: widget.onDayTap, onTermin: widget.onTermin),
      Divider(height: 1, color: AppColors.border),
      Expanded(
        child: SingleChildScrollView(
          controller: _scroll,
          child: SizedBox(
            height: 24 * stundenHoehe,
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(
                width: _gutter,
                child: Stack(children: [
                  for (var h = 1; h < 24; h++)
                    Positioned(
                      top: h * stundenHoehe - 7,
                      left: 0,
                      right: 4,
                      child: Text('${h.toString().padLeft(2, '0')}:00',
                          textAlign: TextAlign.right, style: TextStyle(fontSize: 10, color: AppColors.textDim)),
                    ),
                ]),
              ),
              for (final d in days)
                Expanded(child: _Spalte(tag: d, cats: widget.cats, single: single, onTermin: widget.onTermin, onNew: widget.onNew)),
            ]),
          ),
        ),
      ),
    ]);
  }
}

class _Kopf extends StatelessWidget {
  const _Kopf({required this.days, required this.cats, required this.single, required this.onDayTap, required this.onTermin});

  final List<ZeitTag> days;
  final Map<String, CalCategory> cats;
  final bool single;
  final ValueChanged<Day> onDayTap;
  final ValueChanged<Termin> onTermin;

  @override
  Widget build(BuildContext context) {
    final today = Day.today();
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(width: _gutter),
      for (final t in days)
        Expanded(
          child: InkWell(
            onTap: () => onDayTap(t.day),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 1),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Center(
                  child: Text(single ? '' : _wd[t.day.weekday - 1],
                      style: TextStyle(fontSize: 11, color: t.red ? AppColors.redText : AppColors.textDim)),
                ),
                Center(
                  child: Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: t.day == today ? BoxDecoration(color: AppColors.petrol, shape: BoxShape.circle) : null,
                    child: Text('${t.day.day}',
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: t.day == today ? Colors.white : (t.red ? AppColors.redText : AppColors.text))),
                  ),
                ),
                if (t.holiday != null)
                  Text(t.holiday!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 9, color: AppColors.redText)),
                if (t.dienst != null) _DienstChip(tag: t, single: single),
                for (final a in t.termine.where((a) => a.allDay))
                  _Chip(
                    text: a.title,
                    color: terminColor(a, cats),
                    onTap: () => onTermin(a),
                  ),
                ..._chips(t),
              ]),
            ),
          ),
        ),
    ]);
  }

  List<Widget> _chips(ZeitTag t) {
    final max = single ? 20 : 2;
    final shown = t.chips.take(max).toList();
    return [
      for (final c in shown) _Chip(text: c.text, color: c.color),
      if (t.chips.length > shown.length)
        Text('+${t.chips.length - shown.length}', textAlign: TextAlign.center, style: TextStyle(fontSize: 9, color: AppColors.textDim)),
    ];
  }
}

class _DienstChip extends StatelessWidget {
  const _DienstChip({required this.tag, required this.single});
  final ZeitTag tag;
  final bool single;

  @override
  Widget build(BuildContext context) {
    final c = tag.dienstColor;
    final frei = c == null;
    if (frei && !single) return const SizedBox(height: 16);
    return Container(
      height: 16,
      margin: const EdgeInsets.only(top: 2, left: 1, right: 1),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c ?? AppColors.card,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(single ? tag.dienst! : (tag.dienstCode.isEmpty ? tag.dienst! : tag.dienstCode),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.text)),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, required this.color, this.onTap});
  final String text;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(top: 2, left: 1, right: 1),
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(3)),
          child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: _onColor(color))),
        ),
      );
}

class _Platz {
  _Platz(this.termin, this.top, this.bottom);
  final Termin termin;
  final double top;
  final double bottom;
  int lane = 0;
  int lanes = 1;
}

class _Spalte extends StatelessWidget {
  const _Spalte({required this.tag, required this.cats, required this.single, required this.onTermin, required this.onNew});

  final ZeitTag tag;
  final Map<String, CalCategory> cats;
  final bool single;
  final ValueChanged<Termin> onTermin;
  final ValueChanged<DateTime> onNew;

  /// Termine mit Uhrzeit auf die Höhe legen; überschneidende stehen nebeneinander.
  List<_Platz> _layout() {
    final dayStart = tag.day.atMinute(0);
    final dayEnd = tag.day.addDays(1).atMinute(0);
    final placed = <_Platz>[];
    for (final t in tag.termine.where((t) => !t.allDay)) {
      final s = t.start.isBefore(dayStart) ? dayStart : t.start;
      final e = t.end.isAfter(dayEnd) ? dayEnd : t.end;
      final top = s.difference(dayStart).inMinutes / 60 * stundenHoehe;
      final bottom = e.difference(dayStart).inMinutes / 60 * stundenHoehe;
      placed.add(_Platz(t, top, bottom < top + 16 ? top + 16 : bottom));
    }
    placed.sort((a, b) => a.top.compareTo(b.top));
    var cluster = <_Platz>[];
    double clusterEnd = -1;
    void flush() {
      final lanes = cluster.fold<int>(0, (m, p) => p.lane + 1 > m ? p.lane + 1 : m);
      for (final p in cluster) {
        p.lanes = lanes;
      }
      cluster = [];
    }

    for (final p in placed) {
      if (cluster.isNotEmpty && p.top >= clusterEnd) {
        flush();
        clusterEnd = -1;
      }
      final used = {for (final q in cluster) if (q.bottom > p.top) q.lane};
      var lane = 0;
      while (used.contains(lane)) {
        lane++;
      }
      p.lane = lane;
      cluster.add(p);
      if (p.bottom > clusterEnd) clusterEnd = p.bottom;
    }
    flush();
    return placed;
  }

  @override
  Widget build(BuildContext context) {
    final placed = _layout();
    final now = DateTime.now();
    final isToday = tag.day == Day.today();
    return LayoutBuilder(builder: (context, c) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) {
          final minutes = (d.localPosition.dy / stundenHoehe * 60).floor();
          onNew(tag.day.atMinute((minutes ~/ 30) * 30));
        },
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: AppColors.border, width: 0.5)),
            color: tag.red ? AppColors.redText.withValues(alpha: 0.06) : null,
          ),
          child: Stack(clipBehavior: Clip.hardEdge, children: [
            for (var h = 1; h < 24; h++)
              Positioned(
                top: h * stundenHoehe,
                left: 0,
                right: 0,
                child: Divider(height: 1, thickness: 0.5, color: AppColors.border),
              ),
            for (final p in placed)
              Positioned(
                top: p.top,
                height: p.bottom - p.top,
                left: c.maxWidth * p.lane / p.lanes + 1,
                width: c.maxWidth / p.lanes - 2,
                child: _Block(termin: p.termin, tag: tag, color: terminColor(p.termin, cats), showTimes: single, onTap: () => onTermin(p.termin)),
              ),
            if (isToday)
              Positioned(
                top: (now.hour * 60 + now.minute) / 60 * stundenHoehe,
                left: 0,
                right: 0,
                child: Container(height: 2, color: AppColors.redText),
              ),
          ]),
        ),
      );
    });
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.termin, required this.tag, required this.color, required this.showTimes, required this.onTap});

  final Termin termin;
  final ZeitTag tag;
  final Color color;
  final bool showTimes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = _onColor(color);
    final cont = termin.start.isBefore(tag.day.atMinute(0));
    final cut = termin.end.isAfter(tag.day.addDays(1).atMinute(0));
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.vertical(top: Radius.circular(cont ? 0 : 4), bottom: Radius.circular(cut ? 0 : 4)),
          border: Border.all(color: AppColors.card, width: 1),
        ),
        child: DefaultTextStyle(
          style: TextStyle(fontSize: 10, color: fg),
          overflow: TextOverflow.ellipsis,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${cont ? '↳ ' : ''}${termin.title}${cut ? ' →' : ''}', style: const TextStyle(fontWeight: FontWeight.w600), maxLines: showTimes ? 2 : 3),
            if (showTimes) Text(terminZeit(termin, on: tag.day), maxLines: 1),
          ]),
        ),
      ),
    );
  }

}
