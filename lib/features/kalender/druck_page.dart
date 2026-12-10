import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/kalender_repo.dart';
import '../../export/kalender_pdf.dart';
import '../../export/save.dart';
import '../../logic/kalender/auswertung.dart';
import '../../logic/kalender/day.dart';
import '../../logic/kalender/termin.dart';
import '../../ui/services.dart';
import '../../ui/widgets.dart';
import '../../logic/holidays.dart';
import '../arbeit/work_scope.dart';
import '../auswertungen/report_view.dart';

enum DruckArt { jahr, monat, woche, tag }

/// Kalender drucken (PDF) und Termine auswerten.
class DruckPage extends StatefulWidget {
  const DruckPage({super.key});
  @override
  State<DruckPage> createState() => _DruckPageState();
}

class _DruckPageState extends State<DruckPage> {
  final now = DateTime.now();
  DruckArt art = DruckArt.jahr;
  late int year = now.year;
  int month = DateTime.now().month;
  late Day tag = Day.fromDateTime(now);
  bool busy = false;
  bool mitDienst = true;
  WorkData? _work;
  Stream<List<Termin>>? _termineS;
  Stream<List<CalCategory>>? _katsS;
  Stream<List<Termin>> get _termine => _termineS ??= Services.of(context).repo.watchTermine();
  Stream<List<CalCategory>> get _kats => _katsS ??= Services.of(context).repo.watchCalCategories();

  // Auswertung
  late int aJahr = now.year;
  int? aMonat;

  Future<void> _drucken() async {
    final s = Services.of(context);
    setState(() => busy = true);
    try {
      final termine = await s.repo.termine();
      final cats = {for (final c in await s.repo.watchCalCategories().first) c.id: c};
      final d = KalenderDruck(
        termine: termine,
        cats: cats,
        regular: (await rootBundle.load('assets/fonts/Roboto-Regular.ttf')).buffer.asUint8List(),
        bold: (await rootBundle.load('assets/fonts/Roboto-Bold.ttf')).buffer.asUint8List(),
        dienst: mitDienst && _work != null ? dienstFuer(_work!) : null,
      );
      final (bytes, name) = switch (art) {
        DruckArt.jahr => (await d.jahr(year), 'Kalender-$year'),
        DruckArt.monat => (await d.monat(year, month), 'Kalender-$year-${month.toString().padLeft(2, '0')}'),
        DruckArt.woche => (await d.woche(tag), 'Kalender-Woche-${tag.toIso()}'),
        DruckArt.tag => (await d.tag(tag), 'Kalender-Tag-${tag.toIso()}'),
      };
      final path = await savePdfBytes(name, bytes);
      if (mounted && path != null) toast(context, 'Gespeichert: $path');
    } catch (e) {
      if (mounted) toast(context, 'Die Datei konnte nicht erstellt werden: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  /// Dienst und Feiertag je Tag aus den Arbeitsdaten.
  DienstLookup dienstFuer(WorkData work) => (Day d) {
        final dt = DateTime(d.year, d.month, d.day);
        final c = work.day(dt);
        final name = c.dienst;
        final frei = name.isEmpty || name == 'Frei';
        final feiertag = Holidays.nameOf(dt) ?? c.holiday;
        if (frei && feiertag == null) return null;
        return DienstTag(code: frei ? '' : (work.config.dienst(name)?.code ?? ''), name: frei ? '' : name, feiertag: feiertag);
      };

  Future<void> _tagWaehlen() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime(tag.year, tag.month, tag.day),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => tag = Day.fromDateTime(d));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kalender drucken und auswerten')),
      body: WorkScope(builder: (context, work) {
        _work = work;
        return ListView(padding: const EdgeInsets.all(12), children: [
        SectionCard(
          title: 'Kalender drucken',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Das PDF zeigt Ihre Termine im Raster mit Uhrzeit und Titel. Darunter steht die vollständige '
                'Liste aller Termine des Monats, damit auch an vollen Tagen nichts fehlt. Drucken Sie die Datei dann aus '
                'Ihrem PDF-Programm.'),
            const SizedBox(height: 10),
            SegmentedButton<DruckArt>(
              segments: const [
                ButtonSegment(value: DruckArt.jahr, label: Text('Jahr')),
                ButtonSegment(value: DruckArt.monat, label: Text('Monat')),
                ButtonSegment(value: DruckArt.woche, label: Text('Woche')),
                ButtonSegment(value: DruckArt.tag, label: Text('Tag')),
              ],
              selected: {art},
              onSelectionChanged: (v) => setState(() => art = v.first),
            ),
            const SizedBox(height: 10),
            if (art == DruckArt.jahr || art == DruckArt.monat)
              MonthYearBar(
                year: year,
                month: art == DruckArt.monat ? month : null,
                onChanged: (y, m) => setState(() {
                  year = y;
                  if (m != null) month = m;
                }),
              )
            else
              OutlinedButton.icon(
                  onPressed: _tagWaehlen,
                  icon: const Icon(Icons.event),
                  label: Text(art == DruckArt.woche ? 'Woche mit dem ${deDate(tag)}' : deDate(tag))),
            const SizedBox(height: 10),
            Text(switch (art) {
              DruckArt.jahr => 'Zwölf Seiten (A4 quer), ein Monat je Seite.',
              DruckArt.monat => 'Ein Monat (A4 quer) mit Terminliste.',
              DruckArt.woche => 'Eine Woche (A4 quer), sieben Spalten.',
              DruckArt.tag => 'Ein Tag (A4 hoch) mit allen Angaben.',
            }),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Dienstplan mitdrucken'),
              subtitle: const Text('Dienstkürzel und Farbe je Tag, dazu Feiertage.'),
              value: mitDienst,
              onChanged: (v) => setState(() => mitDienst = v),
            ),
            const SizedBox(height: 4),
            FilledButton.icon(
                onPressed: busy ? null : _drucken, icon: const Icon(Icons.picture_as_pdf), label: const Text('PDF erstellen und speichern')),
          ]),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: 'Terminauswertung',
          child: StreamBuilder<List<Termin>>(
            stream: _termine,
            builder: (context, snap) => StreamBuilder<List<CalCategory>>(
              stream: _kats,
              builder: (context, ks) {
                final termine = snap.data;
                if (termine == null) return const Center(child: CircularProgressIndicator());
                final cats = {for (final c in ks.data ?? const <CalCategory>[]) c.id: c};
                final from = aMonat == null ? Day(aJahr, 1, 1) : Day(aJahr, aMonat!, 1);
                final to = aMonat == null ? Day(aJahr, 12, 31) : Day(aJahr, aMonat!, Day.daysInMonth(aJahr, aMonat!));
                final rows = terminAuswertung(termine, cats, from, to);
                final label = aMonat == null ? '$aJahr' : '${aMonat.toString().padLeft(2, '0')}/$aJahr';
                final doc = terminAuswertungDoc(rows, label, 'Terminauswertung-${label.replaceAll('/', '-')}');
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Wrap(spacing: 8, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    MonthYearBar(year: aJahr, month: aMonat, onChanged: (y, m) => setState(() {
                          aJahr = y;
                          aMonat = m;
                        })),
                    FilterChip(
                        label: const Text('Nur ein Monat'),
                        selected: aMonat != null,
                        onSelected: (v) => setState(() => aMonat = v ? now.month : null)),
                  ]),
                  const SizedBox(height: 10),
                  if (rows.isEmpty) const Text('Keine Termine in diesem Zeitraum.') else ReportView(doc),
                  const SizedBox(height: 10),
                  if (rows.isNotEmpty) ExportBar(doc),
                ]);
              },
            ),
          ),
        ),
      ]);
      }),
    );
  }
}
