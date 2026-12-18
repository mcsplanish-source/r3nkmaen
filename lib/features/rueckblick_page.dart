import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/db.dart';
import '../data/finance_repo.dart';
import '../data/reiten_repo.dart';
import '../data/sparziel_repo.dart';
import '../data/sport_repo.dart';
import '../data/work_repo.dart';
import '../export/report_doc.dart' show ReportDoc;
import '../export/rueckblick_doc.dart';
import '../export/save.dart';
import '../logic/bestleistung.dart';
import '../logic/rueckblick.dart';
import '../logic/sparziel.dart';
import '../logic/work.dart';
import '../ui/figuren.dart';
import '../ui/horseshoe.dart';
import '../ui/services.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'entry_open.dart';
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
  List<SportMetric> get metriken => (werte[10] as List<SportMetric>?) ?? const [];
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
      repo.watchMetrics(),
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

/// Neue Bestleistungen im Zeitraum [z] (nur bis heute gezählt).
List<NeueBestleistung> neueBestleistungenAus(RbDaten d, RbZeitraum z, DateTime today) {
  final heute = isoDate(today);
  if (z.vonIso.compareTo(heute) > 0) return const [];
  return neueBestleistungen(
    runs: d.runs,
    sets: d.sets,
    others: d.others,
    metriken: d.metriken,
    von: z.vonIso,
    bis: heute.compareTo(z.bisIso) < 0 ? heute : z.bisIso,
  );
}

/// Baut die PDF-Beschreibung des Rückblicks [z] (dieselben Zahlen wie auf der Seite).
ReportDoc rueckblickPdfDoc(RbDaten d, RbZeitraum z, DateTime today, {Map<String, double> startSalden = const {}}) {
  final r = rueckblickAus(d, z, today);
  return rueckblickDoc(
    r: r,
    vorher: rueckblickAus(d, z.vorher, today),
    euro: fmtEur,
    erstellt: today,
    monate: z.jahr ? [for (var m = 1; m <= 12; m++) rueckblickAus(d, RbZeitraum.monat(DateTime(z.von.year, m, 1)), today)] : const [],
    neueBestleistungen: neueBestleistungenAus(d, z, today),
    sparziele: [for (final s in d.sparziele) if (!s.erledigt) (s, sparStand(s, d.bookings, startSalden, today))],
    zukunft: z.vonIso.compareTo(isoDate(today)) > 0,
  );
}

/// Inhalt des Rückblicks: Zeitraum wählen (Woche, Monat, Jahr), vier Kacheln, beim Jahr die Monate,
/// neue Bestleistungen, Sparziele; als PDF speicherbar.
class RueckblickAnsicht extends StatefulWidget {
  const RueckblickAnsicht({super.key, this.zuSparzielen});
  final VoidCallback? zuSparzielen;
  @override
  State<RueckblickAnsicht> createState() => _RueckblickAnsichtState();
}

class _RueckblickAnsichtState extends State<RueckblickAnsicht> {
  late RbZeitraum z = RbZeitraum.woche(DateTime.now());
  bool _pdfLaeuft = false;

  /// Art wechseln: Läuft der gewählte Zeitraum gerade, gilt heute, sonst sein erster Tag.
  void _art(RbArt a) {
    final n = DateTime.now();
    setState(() => z = RbZeitraum.von(a, z.enthaelt(n) ? n : z.von));
  }

  Future<void> _pdf(RbDaten d) async {
    setState(() => _pdfLaeuft = true);
    try {
      final start = d.settings.isEmpty ? const <String, double>{} : Services.of(context).repo.startBalancesOf(d.settings);
      final path = await exportDoc(rueckblickPdfDoc(d, z, DateTime.now(), startSalden: start), ExportFormat.pdf);
      if (mounted && path != null) toast(context, 'Gespeichert: $path');
    } catch (e) {
      if (mounted) toast(context, 'Die PDF konnte nicht gespeichert werden: $e');
    } finally {
      if (mounted) setState(() => _pdfLaeuft = false);
    }
  }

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
      final neu = neueBestleistungenAus(d, z, today);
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
              onHeute: () => setState(() => z = RbZeitraum.von(z.art, today)),
              onPdf: _pdfLaeuft ? null : () => _pdf(d),
            ),
            const SizedBox(height: 10),
            Text(zukunft ? 'Dieser Zeitraum liegt noch in der Zukunft.' : rueckblickSatz(r, (x) => fmtEur(x, sign: true), aktuell: aktuell),
                style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            RbKacheln(kacheln: [
              for (final k in rbKachelDaten(r, v, fmtEur))
                RbKachel(
                  key: ValueKey(k.key),
                  titel: k.titel,
                  icon: switch (k.key) {
                    'rb-finanzen' => const Icon(Icons.euro),
                    'rb-sport' => const Icon(Icons.directions_run),
                    'rb-reiten' => const HorseshoeIcon(),
                    _ => const Icon(Icons.work_outline),
                  },
                  wert: k.wert,
                  farbe: k.gutSchlecht == null ? null : (k.gutSchlecht! ? AppColors.positive : AppColors.redText),
                  zeilen: k.zeilen,
                  vergleich: k.vergleich,
                ),
            ]),
            if (aktuell)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('Gezählt bis heute; geplante Buchungen und Einheiten zählen noch nicht.',
                    style: TextStyle(color: AppColors.textDim, fontSize: 12)),
              ),
            if (z.jahr && !zukunft) ...[
              const SizedBox(height: 12),
              SectionCard(
                key: const ValueKey('rb-monate'),
                title: 'Monate',
                child: _MonatsTabelle(monate: [
                  for (var m = 1; m <= 12; m++) rueckblickAus(d, RbZeitraum.monat(DateTime(z.von.year, m, 1)), today),
                ], jahr: r),
              ),
            ],
            if (neu.isNotEmpty) ...[
              const SizedBox(height: 12),
              SectionCard(
                key: const ValueKey('rb-bestleistungen'),
                title: 'Neue Bestleistungen',
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (final n in neu)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.emoji_events_outlined, color: AppColors.petrol),
                      title: Text('${rekordBereich(n.rekord)} · ${n.rekord.titel}'),
                      subtitle: Text('${n.rekord.beste.wert} am ${rekordDatum(n.rekord.beste.datum)} · vorher ${n.vorher.wert}'),
                      onTap: n.rekord.beste.table == null ? null : () => openEntry(context, n.rekord.beste.table!, n.rekord.beste.rowId!),
                    ),
                ]),
              ),
            ],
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
}

/// Jahresrückblick: eine Zeile je Monat und die Summe. Zellen verkleinern sich statt abzuschneiden.
class _MonatsTabelle extends StatelessWidget {
  const _MonatsTabelle({required this.monate, required this.jahr});
  final List<Rueckblick> monate;
  final Rueckblick jahr;

  @override
  Widget build(BuildContext context) {
    final heute = isoDate(DateTime.now());
    Widget zelle(String t, {bool kopf = false, bool rechts = true, Color? farbe}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 3),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: rechts ? Alignment.centerRight : Alignment.centerLeft,
            child: Text(t, style: TextStyle(fontWeight: kopf ? FontWeight.bold : null, color: farbe, fontSize: 13)),
          ),
        );
    TableRow zeile(String name, Rueckblick m, {bool fett = false}) => TableRow(
          decoration: fett ? BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))) : null,
          children: [
            zelle(name, rechts: false, kopf: fett),
            zelle(m.buchungen == 0 ? '–' : fmtEur(m.ueberschuss, sign: true),
                kopf: fett, farbe: m.buchungen == 0 ? null : (m.ueberschuss >= 0 ? AppColors.positive : AppColors.redText)),
            zelle('${m.sportEinheiten}', kopf: fett),
            zelle('${m.ritte}', kopf: fett),
            zelle(m.arbeitDa ? hhmm(m.istMin) : '–', kopf: fett),
          ],
        );
    return Table(
      columnWidths: const {0: FlexColumnWidth(1), 1: FlexColumnWidth(2.2), 2: FlexColumnWidth(1), 3: FlexColumnWidth(1), 4: FlexColumnWidth(1.4)},
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(children: [
          zelle('Monat', kopf: true, rechts: false),
          zelle('Überschuss', kopf: true),
          zelle('Sport', kopf: true),
          zelle('Ritte', kopf: true),
          zelle('Arbeitszeit', kopf: true),
        ]),
        for (final m in monate)
          if (m.zeitraum.vonIso.compareTo(heute) <= 0) zeile(rbMonateKurz[m.zeitraum.von.month - 1], m),
        zeile('Jahr', jahr, fett: true),
      ],
    );
  }
}

/// Zeitraum wählen: Woche/Monat/Jahr, vor und zurück, heute, als PDF. Bricht am Handy um.
class _Kopf extends StatelessWidget {
  const _Kopf(
      {required this.z, required this.aktuell, required this.onArt, required this.onVor, required this.onNach, required this.onHeute, this.onPdf});
  final RbZeitraum z;
  final bool aktuell;
  final ValueChanged<RbArt> onArt;
  final VoidCallback onVor, onNach, onHeute;
  final VoidCallback? onPdf;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SegmentedButton<RbArt>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: RbArt.woche, label: Text('Woche')),
            ButtonSegment(value: RbArt.monat, label: Text('Monat')),
            ButtonSegment(value: RbArt.jahr, label: Text('Jahr')),
          ],
          selected: {z.art},
          onSelectionChanged: (s) => onArt(s.first),
        ),
        // Am Handy darf die Beschriftung umbrechen, die Pfeile bleiben links und rechts daneben.
        LayoutBuilder(builder: (context, box) => ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(tooltip: '${z.artWort} davor', icon: const Icon(Icons.chevron_left), onPressed: onVor),
                Flexible(
                  child: Text(z.label, key: const ValueKey('rb-zeitraum'), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                ),
                IconButton(tooltip: '${z.artWort} danach', icon: const Icon(Icons.chevron_right), onPressed: onNach),
              ]),
            )),
        if (!aktuell) TextButton(onPressed: onHeute, child: Text(z.diesWort)),
        OutlinedButton.icon(
          key: const ValueKey('rb-pdf'),
          onPressed: onPdf,
          icon: const Icon(Icons.picture_as_pdf_outlined),
          label: const Text('Als PDF'),
        ),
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
          wert('Arbeitszeit', r.arbeitDa ? '${hhmm(r.istMin)} Std.' : '–'),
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
