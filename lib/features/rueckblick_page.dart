import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/finance_repo.dart';
import '../data/reiten_repo.dart';
import '../data/sparziel_repo.dart';
import '../data/sport_repo.dart';
import '../data/work_repo.dart';
import '../logic/rueckblick.dart';
import '../logic/sparziel.dart';
import '../logic/sport.dart' show paceText;
import '../logic/work.dart';
import '../ui/figuren.dart';
import '../ui/horseshoe.dart';
import '../ui/services.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'finanzen/fin_widgets.dart';
import 'finanzen/sparziele_page.dart' show SparzielKarte;

/// Eigene Seite „Rückblick“ (von der Startseite aus). [zuSparzielen] öffnet Finanzen → Sparziele.
class RueckblickPage extends StatelessWidget {
  const RueckblickPage({super.key, this.zuSparzielen});
  final VoidCallback? zuSparzielen;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Rückblick')),
        body: RueckblickAnsicht(zuSparzielen: zuSparzielen),
      );
}

/// Alle Daten, die der Rückblick braucht, als ein Paket.
class RbDaten {
  RbDaten(this.werte);
  final List<Object?> werte;
  List<Booking> get bookings => (werte[0] as List<Booking>?) ?? const [];
  List<SportRun> get runs => (werte[1] as List<SportRun>?) ?? const [];
  List<SportSet> get sets => (werte[2] as List<SportSet>?) ?? const [];
  List<SportOtherData> get others => (werte[3] as List<SportOtherData>?) ?? const [];
  List<Ride> get rides => (werte[4] as List<Ride>?) ?? const [];
  List<Horse> get horses => (werte[5] as List<Horse>?) ?? const [];
  List<Entry> get workEntries => (werte[6] as List<Entry>?) ?? const [];
  List<WorkDay> get workDays => (werte[7] as List<WorkDay>?) ?? const [];
  List<Sparziel> get sparziele => (werte[8] as List<Sparziel>?) ?? const [];
  Map<String, String> get settings => (werte[9] as Map<String, String>?) ?? const {};
  bool get bereit => !werte.contains(null);
}

/// Hört auf mehrere Datenströme und baut neu, sobald einer etwas liefert.
class _Stroeme extends StatefulWidget {
  const _Stroeme({required this.builder});
  final Widget Function(BuildContext, RbDaten) builder;
  @override
  State<_Stroeme> createState() => _StroemeState();
}

class _StroemeState extends State<_Stroeme> {
  final _subs = <StreamSubscription<Object?>>[];
  late List<Object?> _werte;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_subs.isNotEmpty) return;
    final repo = Services.of(context).repo;
    final streams = <Stream<Object?>>[
      repo.watchAllBookings(),
      repo.watchRuns(),
      repo.watchSets(),
      repo.watchOtherSport(),
      repo.watchRides(),
      repo.watchHorses(),
      repo.watchWorkEntries(),
      repo.watchWorkDays(),
      repo.watchSparziele(),
      repo.watchSettings(),
    ];
    _werte = List<Object?>.filled(streams.length, null);
    for (var i = 0; i < streams.length; i++) {
      _subs.add(streams[i].listen((v) {
        if (mounted) setState(() => _werte[i] = v);
      }));
    }
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = RbDaten(_werte);
    if (!d.bereit) return const SizedBox(height: 40);
    return widget.builder(context, d);
  }
}

/// Rechnet den Rückblick für einen Zeitraum aus den geladenen Daten.
Rueckblick rueckblickAus(RbDaten d, RbZeitraum z, DateTime today) {
  final work = d.workEntries.isEmpty && d.workDays.isEmpty ? null : buildWorkConfig(d.workEntries);
  return rueckblick(
    z,
    today,
    bookings: d.bookings,
    runs: d.runs,
    sets: d.sets,
    others: d.others,
    rides: d.rides,
    pferdeNamen: {for (final h in d.horses) h.id: h.name},
    work: work,
    workDays: dayEntriesOf(d.workDays),
  );
}

/// Inhalt des Rückblicks: Zeitraum wählen, vier Kacheln, Ritte, Sparziele.
class RueckblickAnsicht extends StatefulWidget {
  const RueckblickAnsicht({super.key, this.zuSparzielen});
  final VoidCallback? zuSparzielen;
  @override
  State<RueckblickAnsicht> createState() => _RueckblickAnsichtState();
}

class _RueckblickAnsichtState extends State<RueckblickAnsicht> {
  late RbZeitraum z = RbZeitraum.woche(DateTime.now());

  void _art(bool monat) => setState(() => z = monat ? RbZeitraum.monat(z.von) : RbZeitraum.woche(z.monat && !z.enthaelt(DateTime.now()) ? z.von : DateTime.now()));

  @override
  Widget build(BuildContext context) {
    return _Stroeme(builder: (context, d) {
      final today = DateTime.now();
      final r = rueckblickAus(d, z, today);
      final v = rueckblickAus(d, z.vorher, today);
      final aktuell = z.enthaelt(today);
      final zukunft = z.vonIso.compareTo(isoDate(today)) > 0;
      final start = d.settings.isEmpty ? const <String, double>{} : Services.of(context).repo.startBalancesOf(d.settings);
      final ziele = [for (final s in d.sparziele) if (!s.erledigt) s];
      final vorWort = z.monat ? 'Vormonat' : 'Vorwoche';
      return Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: ListView(padding: const EdgeInsets.all(12), children: [
            if (AppStil.figurenSichtbar)
              Padding(padding: const EdgeInsets.only(bottom: 10), child: FigurBanner(Figur.start, maxHoehe: 170)),
            _Kopf(
              z: z,
              aktuell: aktuell,
              onArt: _art,
              onVor: () => setState(() => z = z.vorher),
              onNach: () => setState(() => z = z.danach),
              onHeute: () => setState(() => z = z.monat ? RbZeitraum.monat(today) : RbZeitraum.woche(today)),
            ),
            const SizedBox(height: 10),
            Text(zukunft ? 'Dieser Zeitraum liegt noch in der Zukunft.' : rueckblickSatz(r, (x) => fmtEur(x, sign: true), aktuell: aktuell),
                style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            RbKacheln(kacheln: [
              RbKachel(
                key: const ValueKey('rb-finanzen'),
                titel: 'Überschuss',
                icon: const Icon(Icons.euro),
                wert: r.buchungen == 0 ? '–' : fmtEur(r.ueberschuss, sign: true),
                farbe: r.buchungen == 0 ? null : (r.ueberschuss >= 0 ? AppColors.positive : AppColors.redText),
                zeilen: [
                  'Einnahmen ${fmtEur(r.einnahmen)}',
                  'Ausgaben ${fmtEur(r.ausgaben)}',
                  if (r.groessteAusgabeKat != null) 'Größter Posten: ${r.groessteAusgabeKat} (${fmtEur(r.groessteAusgabe)})',
                ],
                vergleich: v.buchungen == 0 ? null : '$vorWort: ${fmtEur(v.ueberschuss, sign: true)}',
              ),
              RbKachel(
                key: const ValueKey('rb-sport'),
                titel: 'Sport',
                icon: const Icon(Icons.directions_run),
                wert: '${r.sportEinheiten} ${r.sportEinheiten == 1 ? 'Einheit' : 'Einheiten'}',
                zeilen: [
                  if (r.laeufe > 0) '${r.laeufe} ${r.laeufe == 1 ? 'Lauf' : 'Läufe'} · ${_km(r.laufKm)}',
                  if (r.laufKm > 0 && r.laufSek > 0) 'Ø ${paceText(r.laufSek / r.laufKm)}',
                  if (r.krafttage > 0) '${r.krafttage} ${r.krafttage == 1 ? 'Krafttag' : 'Krafttage'}',
                  if (r.andere > 0) '${r.andere} × anderer Sport',
                  if (r.sportSek > 0) '${_std(r.sportSek ~/ 60)} Training',
                  if (r.sportEinheiten == 0) 'Keine Einheit eingetragen',
                ],
                vergleich: '$vorWort: ${v.sportEinheiten} ${v.sportEinheiten == 1 ? 'Einheit' : 'Einheiten'}',
              ),
              RbKachel(
                key: const ValueKey('rb-reiten'),
                titel: 'Ritte',
                icon: const HorseshoeIcon(),
                wert: '${r.ritte}',
                zeilen: [
                  if (r.reitMin > 0) '${_std(r.reitMin)} im Sattel',
                  for (final e in (r.pferde.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).take(3))
                    '${e.key}: ${e.value} ×',
                  if (r.pferde.length > 3) 'und ${r.pferde.length - 3} weitere',
                  if (r.ritte == 0) 'Kein Ritt eingetragen',
                ],
                vergleich: '$vorWort: ${v.ritte}',
              ),
              RbKachel(
                key: const ValueKey('rb-arbeit'),
                titel: 'Arbeitsstunden',
                icon: const Icon(Icons.work_outline),
                wert: r.arbeitDa ? hhmm(r.istMin) : '–',
                zeilen: r.arbeitDa
                    ? [
                        'Soll ${hhmm(r.sollMin)}',
                        'Saldo ${hhmm(r.saldoMin, sign: true)}',
                        '${r.arbeitstage} ${r.arbeitstage == 1 ? 'Arbeitstag' : 'Arbeitstage'}',
                      ]
                    : const ['Arbeit ist noch nicht eingerichtet'],
                farbe: r.arbeitDa ? (r.saldoMin >= 0 ? AppColors.positive : AppColors.redText) : null,
                vergleich: v.arbeitDa ? '$vorWort: ${hhmm(v.istMin)}' : null,
              ),
            ]),
            if (aktuell && !z.monat)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('Gezählt bis heute; geplante Buchungen und Einheiten zählen noch nicht.',
                    style: TextStyle(color: AppColors.textDim, fontSize: 12)),
              ),
            if (ziele.isNotEmpty) ...[
              const SizedBox(height: 12),
              SectionCard(
                title: 'Sparziele',
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  LayoutBuilder(builder: (context, box) {
                    final spalten = box.maxWidth >= 760 ? 2 : 1;
                    final w = (box.maxWidth - (spalten - 1) * 12) / spalten;
                    return Wrap(spacing: 12, runSpacing: 12, children: [
                      for (final s in ziele)
                        SizedBox(width: w, child: SparzielKarte(ziel: s, stand: sparStand(s, d.bookings, start, today), kompakt: true)),
                    ]);
                  }),
                  if (widget.zuSparzielen != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                          onPressed: widget.zuSparzielen, icon: const Icon(Icons.savings_outlined), label: const Text('Zu den Sparzielen')),
                    ),
                ]),
              ),
            ],
            const SizedBox(height: 40),
          ]),
        ),
      );
    });
  }

  static String _km(double km) => '${km.toStringAsFixed(km >= 100 ? 0 : 1).replaceAll('.', ',')} km';
  static String _std(int min) => '${hhmm(min)} Std.';
}

/// Zeitraum wählen: Woche/Monat, vor und zurück, heute. Bricht am Handy um.
class _Kopf extends StatelessWidget {
  const _Kopf({required this.z, required this.aktuell, required this.onArt, required this.onVor, required this.onNach, required this.onHeute});
  final RbZeitraum z;
  final bool aktuell;
  final ValueChanged<bool> onArt;
  final VoidCallback onVor, onNach, onHeute;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Woche')),
            ButtonSegment(value: true, label: Text('Monat')),
          ],
          selected: {z.monat},
          onSelectionChanged: (s) => onArt(s.first),
        ),
        // Am Handy darf die Beschriftung umbrechen, die Pfeile bleiben links und rechts daneben.
        LayoutBuilder(builder: (context, box) => ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(tooltip: z.monat ? 'Monat davor' : 'Woche davor', icon: const Icon(Icons.chevron_left), onPressed: onVor),
                Flexible(
                  child: Text(z.label, key: const ValueKey('rb-zeitraum'), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ),
                IconButton(tooltip: z.monat ? 'Monat danach' : 'Woche danach', icon: const Icon(Icons.chevron_right), onPressed: onNach),
              ]),
            )),
        if (!aktuell) TextButton(onPressed: onHeute, child: Text(z.monat ? 'Dieser Monat' : 'Diese Woche')),
      ],
    );
  }
}

/// Kacheln in Reihen: am PC vier nebeneinander, mittelbreit zwei, am Handy zwei (sehr schmal eine).
/// Jede Reihe ist gleich hoch; Texte brechen um, nichts wird abgeschnitten.
class RbKacheln extends StatelessWidget {
  const RbKacheln({super.key, required this.kacheln});
  final List<Widget> kacheln;

  /// Spalten bei verfügbarer Breite [w].
  static int spalten(double w) => w >= 960 ? 4 : (w >= 330 ? 2 : 1);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final n = spalten(box.maxWidth);
      final reihen = <Widget>[];
      for (var i = 0; i < kacheln.length; i += n) {
        final teil = kacheln.sublist(i, i + n > kacheln.length ? kacheln.length : i + n);
        reihen.add(IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var k = 0; k < n; k++) ...[
              if (k > 0) const SizedBox(width: 10),
              Expanded(child: k < teil.length ? teil[k] : const SizedBox()),
            ],
          ]),
        ));
      }
      return Column(children: [
        for (var i = 0; i < reihen.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          reihen[i],
        ],
      ]);
    });
  }
}

/// Eine Kachel: Symbol und Titel, großer Wert, darunter Zeilen und der Vergleich mit dem Zeitraum davor.
class RbKachel extends StatelessWidget {
  const RbKachel({super.key, required this.titel, required this.icon, required this.wert, this.zeilen = const [], this.vergleich, this.farbe});
  final String titel;
  final Widget icon;
  final String wert;
  final List<String> zeilen;
  final String? vergleich;
  final Color? farbe;

  @override
  Widget build(BuildContext context) {
    final rund = AppStil.rund;
    return Container(
      padding: EdgeInsets.all(rund ? 14 : 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(rund ? 18 : 10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          IconTheme(data: IconThemeData(color: AppColors.petrol, size: 20), child: icon),
          const SizedBox(width: 6),
          Expanded(child: Text(titel, style: TextStyle(color: AppColors.textDim, fontSize: 13, fontWeight: FontWeight.w600))),
        ]),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(wert, maxLines: 1, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: farbe)),
        ),
        const SizedBox(height: 4),
        for (final z in zeilen) Text(z, style: const TextStyle(fontSize: 12.5)),
        if (vergleich != null) ...[
          const SizedBox(height: 4),
          Text(vergleich!, style: TextStyle(color: AppColors.textDim, fontSize: 12)),
        ],
      ]),
    );
  }
}

/// Karte „Rückblick“ auf der Startseite: die laufende Woche in Kurzform.
class RueckblickKarte extends StatelessWidget {
  const RueckblickKarte({super.key, required this.onOeffnen});
  final VoidCallback onOeffnen;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Rückblick',
      child: _Stroeme(builder: (context, d) {
        final today = DateTime.now();
        final r = rueckblickAus(d, RbZeitraum.woche(today), today);
        Widget wert(String label, String w, {Color? farbe}) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: TextStyle(color: AppColors.textDim, fontSize: 12)),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(w, maxLines: 1, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: farbe)),
              ),
            ]);
        final werte = [
          wert('Überschuss', r.buchungen == 0 ? '–' : fmtEur(r.ueberschuss, sign: true),
              farbe: r.buchungen == 0 ? null : (r.ueberschuss >= 0 ? AppColors.positive : AppColors.redText)),
          wert('Sport', '${r.sportEinheiten} ×'),
          wert('Ritte', '${r.ritte}'),
          wert('Arbeitsstunden', r.arbeitDa ? '${hhmm(r.istMin)} Std.' : '–'),
        ];
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Diese Woche bisher (${RbZeitraum.woche(today).label})', style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          LayoutBuilder(builder: (context, box) {
            final n = box.maxWidth >= 380 ? 4 : 2;
            final w = (box.maxWidth - (n - 1) * 10) / n;
            return Wrap(spacing: 10, runSpacing: 8, children: [for (final x in werte) SizedBox(width: w, child: x)]);
          }),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(onPressed: onOeffnen, icon: const Icon(Icons.history), label: const Text('Ganzer Rückblick')),
          ),
        ]);
      }),
    );
  }
}
