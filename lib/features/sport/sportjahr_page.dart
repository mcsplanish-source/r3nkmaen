import 'package:material_ui/material_ui.dart';

import '../../logic/dates.dart';
import '../../logic/sportjahr.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../entry_open.dart';
import '../rueckblick_page.dart' show RbKachel, RbKacheln;
import 'sport_overview.dart';

const _monate = ['Januar', 'Februar', 'März', 'April', 'Mai', 'Juni', 'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember'];
const _wt = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

String _datum(DateTime d) => '${d.day}.${d.month}.${d.year}';
String _kurz(DateTime d) => '${d.day}.${d.month}.';

/// Farbe eines Kästchens nach Stufe 0 bis 4, passend zum gewählten Farbschema.
Color sjFarbe(int stufe) {
  if (stufe <= 0) return Color.lerp(AppColors.card, AppColors.textDim, AppColors.current.dark ? 0.22 : 0.13)!;
  const anteil = [0.0, 0.3, 0.55, 0.8, 1.0];
  return Color.lerp(AppColors.card, AppColors.petrol, anteil[stufe.clamp(1, 4)])!;
}

/// Reiter „Jahr“ in Sport und Reiten (ab 2.53.0): ein Kästchen je Tag, Farbe nach Dauer.
/// Am PC das ganze Jahr in Wochenspalten, am Handy Monat für Monat.
class SportJahrTab extends StatefulWidget {
  const SportJahrTab({super.key, this.startArt = SjArt.alles});
  final SjArt startArt;

  /// Ab dieser Breite steht das ganze Jahr in einer Fläche.
  static const breitAb = 900.0;

  @override
  State<SportJahrTab> createState() => _SportJahrTabState();
}

class _SportJahrTabState extends State<SportJahrTab> {
  int? jahr;
  late SjArt art = widget.startArt;

  @override
  Widget build(BuildContext context) {
    return SportScope(builder: (context, d) {
      final heute = DateTime.now();
      final jahre = sportJahrJahre(art, runs: d.runs, sets: d.sets, others: d.others, rides: d.rides);
      final y = jahr ?? heute.year;
      final sj = berechneSportJahr(y, art, runs: d.runs, sets: d.sets, others: d.others, rides: d.rides);
      return ListView(padding: const EdgeInsets.all(12), children: [
        Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(
                icon: const Icon(Icons.chevron_left),
                tooltip: 'Vorjahr',
                onPressed: y > jahre.first ? () => setState(() => jahr = y - 1) : null),
            Text('$y', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            IconButton(
                icon: const Icon(Icons.chevron_right),
                tooltip: 'Nächstes Jahr',
                onPressed: y < heute.year ? () => setState(() => jahr = y + 1) : null),
          ]),
          for (final a in SjArt.values)
            ChoiceChip(
              label: Text(a.label),
              selected: art == a,
              onSelected: (_) => setState(() => art = a),
            ),
        ]),
        const SizedBox(height: 8),
        SectionCard(
          title: art == SjArt.alles ? 'Sportjahr $y' : '${art.label} $y',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            LayoutBuilder(builder: (context, box) {
              if (box.maxWidth >= SportJahrTab.breitAb) return _JahrFlaeche(sj: sj, breite: box.maxWidth, onTag: _tippe);
              return _MonatsBloecke(sj: sj, breite: box.maxWidth, onTag: _tippe);
            }),
            const SizedBox(height: 10),
            const _Legende(),
          ]),
        ),
        _Kennzahlen(sj: sj),
        const SizedBox(height: 40),
      ]);
    });
  }

  Future<void> _tippe(SjTag t) async {
    if (!t.aktiv) {
      toast(context, '${_datum(t.datum)}: kein Sport eingetragen.');
      return;
    }
    if (t.eintraege.length == 1) {
      final e = t.eintraege.first;
      await openEntry(context, e.table, e.id);
      return;
    }
    final gewaehlt = await showModalBottomSheet<SjEintrag>(
      context: context,
      builder: (c) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          ListTile(
            title: Text('${_wt[t.datum.weekday - 1]}, ${_datum(t.datum)}', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${t.eintraege.length} Einheiten, zusammen ${sjDauer(t.minuten)}'),
          ),
          for (final e in t.eintraege)
            ListTile(
              leading: Icon(_icon(e.art), color: AppColors.petrol),
              title: Text(e.text),
              subtitle: Text(sjDauer(e.minuten)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pop(c, e),
            ),
        ]),
      ),
    );
    if (gewaehlt != null && mounted) await openEntry(context, gewaehlt.table, gewaehlt.id);
  }
}

IconData _icon(SjArt a) => switch (a) {
      SjArt.laufen => Icons.directions_run,
      SjArt.kraft => Icons.fitness_center,
      SjArt.reiten => Icons.pets,
      SjArt.anderer => Icons.sports,
      SjArt.alles => Icons.event_available,
    };

class _Kaestchen extends StatelessWidget {
  const _Kaestchen({required this.tag, required this.groesse, required this.onTag, this.heute = false});
  final SjTag tag;
  final double groesse;
  final bool heute;
  final void Function(SjTag) onTag;

  @override
  Widget build(BuildContext context) {
    final r = AppStil.radius(2, groesse * 0.3);
    final hinweis = '${_wt[tag.datum.weekday - 1]}, ${_datum(tag.datum)}: '
        '${tag.aktiv ? '${tag.eintraege.length == 1 ? tag.eintraege.first.text : '${tag.eintraege.length} Einheiten'}, ${sjDauer(tag.minuten)}' : 'kein Sport'}';
    return Tooltip(
      message: hinweis,
      waitDuration: const Duration(milliseconds: 300),
      child: Semantics(
        label: hinweis,
        button: true,
        child: InkWell(
          onTap: () => onTag(tag),
          borderRadius: BorderRadius.circular(r),
          child: Container(
            key: ValueKey('sj-${isoOf(tag.datum)}'),
            width: groesse,
            height: groesse,
            decoration: BoxDecoration(
              color: sjFarbe(tag.stufe),
              borderRadius: BorderRadius.circular(r),
              border: heute ? Border.all(color: AppColors.orangeText, width: 1.5) : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// PC: das ganze Jahr, eine Spalte je Woche (Montag oben), Monatsnamen darüber.
class _JahrFlaeche extends StatelessWidget {
  const _JahrFlaeche({required this.sj, required this.breite, required this.onTag});
  final SportJahr sj;
  final double breite;
  final void Function(SjTag) onTag;

  @override
  Widget build(BuildContext context) {
    final erster = DateTime(sj.jahr);
    final versatz = erster.weekday - 1; // leere Felder vor dem 1. Januar
    final spalten = ((versatz + sj.tage.length) / 7).ceil();
    const links = 26.0, abstand = 3.0;
    final groesse = ((breite - links) / spalten - abstand).clamp(8.0, 22.0);
    final schritt = groesse + abstand;
    final heute = DateTime.now();
    final heuteIso = isoOf(heute);

    final kopf = <Widget>[];
    for (var m = 1; m <= 12; m++) {
      final spalte = (versatz + daysBetween(erster, DateTime(sj.jahr, m))) ~/ 7;
      kopf.add(Positioned(
        left: links + spalte * schritt,
        top: 0,
        child: Text(_monate[m - 1].substring(0, 3), style: TextStyle(fontSize: 11, color: AppColors.textDim)),
      ));
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: links + spalten * schritt,
        height: 18 + 7 * schritt,
        child: Stack(children: [
          ...kopf,
          for (final i in [0, 2, 4])
            Positioned(
              left: 0,
              top: 18 + i * schritt + (groesse - 12) / 2,
              child: Text(_wt[i], style: TextStyle(fontSize: 10, color: AppColors.textDim)),
            ),
          for (var i = 0; i < sj.tage.length; i++)
            Positioned(
              left: links + ((versatz + i) ~/ 7) * schritt,
              top: 18 + ((versatz + i) % 7) * schritt,
              child: _Kaestchen(tag: sj.tage[i], groesse: groesse, onTag: onTag, heute: isoOf(sj.tage[i].datum) == heuteIso),
            ),
        ]),
      ),
    );
  }
}

/// Handy: Monate untereinander, je Monat eine kleine Wochenansicht (Mo bis So).
/// Ist Platz für zwei Monate nebeneinander, stehen jeweils zwei in einer Reihe.
class _MonatsBloecke extends StatelessWidget {
  const _MonatsBloecke({required this.sj, required this.breite, required this.onTag});
  final SportJahr sj;
  final double breite;
  final void Function(SjTag) onTag;

  @override
  Widget build(BuildContext context) {
    const abstand = 3.0, zwischen = 16.0;
    final proReihe = breite >= 300 ? 2 : 1;
    final monatBreite = (breite - (proReihe - 1) * zwischen) / proReihe;
    final groesse = (monatBreite / 7 - abstand).clamp(12.0, 34.0);
    final heuteIso = isoOf(DateTime.now());
    final bloecke = <Widget>[];
    for (var m = 1; m <= 12; m++) {
      final erster = DateTime(sj.jahr, m);
      final tageImMonat = daysBetween(erster, DateTime(sj.jahr, m + 1));
      final versatz = erster.weekday - 1;
      final aktiv = [for (var t = 1; t <= tageImMonat; t++) sj.tag(DateTime(sj.jahr, m, t))!].where((t) => t.aktiv).length;
      bloecke.add(SizedBox(
        width: monatBreite,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(_monate[m - 1], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
            Text('$aktiv ${aktiv == 1 ? 'Tag' : 'Tage'}', style: TextStyle(fontSize: 11, color: AppColors.textDim)),
          ]),
          const SizedBox(height: 4),
          Wrap(spacing: abstand, runSpacing: abstand, children: [
            for (var i = 0; i < versatz; i++) SizedBox(width: groesse, height: groesse),
            for (var t = 1; t <= tageImMonat; t++)
              _Kaestchen(
                tag: sj.tag(DateTime(sj.jahr, m, t))!,
                groesse: groesse,
                onTag: onTag,
                heute: isoOf(DateTime(sj.jahr, m, t)) == heuteIso,
              ),
          ]),
        ]),
      ));
    }
    return Wrap(spacing: zwischen, runSpacing: 14, children: bloecke);
  }
}

class _Legende extends StatelessWidget {
  const _Legende();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      Widget feld(int s, String text) => ConstrainedBox(
            constraints: BoxConstraints(maxWidth: box.maxWidth),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(color: sjFarbe(s), borderRadius: BorderRadius.circular(AppStil.radius(2, 4))),
              ),
              const SizedBox(width: 4),
              Flexible(child: Text(text, style: TextStyle(fontSize: 12, color: AppColors.textDim))),
            ]),
          );
      return Wrap(spacing: 12, runSpacing: 4, children: [
      feld(0, 'kein Sport'),
      feld(1, 'unter 30 Min. oder ohne Dauer'),
      feld(2, 'ab 30 Min.'),
      feld(3, 'ab 1 Std.'),
        feld(4, 'ab 1,5 Std.'),
      ]);
    });
  }
}

class _Kennzahlen extends StatelessWidget {
  const _Kennzahlen({required this.sj});
  final SportJahr sj;

  @override
  Widget build(BuildContext context) {
    final serie = sj.laengsteSerie, pause = sj.laengstePause;
    final gezaehlt = sj.gezaehlteTage;
    String strecke(SjStrecke? s) => s == null ? '' : (s.tage == 1 ? 'am ${_datum(s.von)}' : '${_kurz(s.von)} bis ${_datum(s.bis)}');
    final quote = gezaehlt == 0 ? '' : ' (${(sj.aktiveTage * 100 / gezaehlt).round()} %)';
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: RbKacheln(kacheln: [
        RbKachel(
          titel: 'Aktive Tage',
          icon: const Icon(Icons.event_available),
          wert: '${sj.aktiveTage}',
          zeilen: [
            gezaehlt == 0 ? 'Das Jahr hat noch nicht begonnen.' : 'von $gezaehlt Tagen$quote',
            '${sj.einheiten} Einheiten',
          ],
        ),
        RbKachel(
          titel: 'Längste Serie',
          icon: const Icon(Icons.local_fire_department_outlined),
          wert: serie == null ? '–' : '${serie.tage} ${serie.tage == 1 ? 'Tag' : 'Tage'}',
          zeilen: [
            if (serie != null) strecke(serie),
            if (sj.aktuelleSerie > 0) 'Laufende Serie: ${sj.aktuelleSerie} ${sj.aktuelleSerie == 1 ? 'Tag' : 'Tage'}',
          ],
        ),
        RbKachel(
          titel: 'Längste Pause',
          icon: const Icon(Icons.hourglass_empty),
          wert: pause == null ? '–' : '${pause.tage} ${pause.tage == 1 ? 'Tag' : 'Tage'}',
          zeilen: [if (pause != null) strecke(pause)],
        ),
        RbKachel(
          titel: 'Gesamtzeit',
          icon: const Icon(Icons.timer_outlined),
          wert: sjDauer(sj.minuten).replaceAll('ohne Dauer', '–'),
          zeilen: const ['nur Einheiten mit Dauer'],
        ),
      ]),
    );
  }
}
