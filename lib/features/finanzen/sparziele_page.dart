import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/finance_repo.dart';
import '../../data/sparziel_repo.dart';
import '../../logic/finance.dart';
import '../../logic/sparziel.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../reiten/forms.dart';
import 'fin_widgets.dart';

/// Finanzen → Sparziele (ab 2.50).
class SparzielePage extends StatelessWidget {
  const SparzielePage({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return StreamBuilder<List<Sparziel>>(
      stream: repo.watchSparziele(),
      builder: (context, zs) => StreamBuilder<List<Booking>>(
        stream: repo.watchAllBookings(),
        builder: (context, bs) => StreamBuilder<Map<String, String>>(
          stream: repo.watchSettings(),
          builder: (context, ss) {
            if (!zs.hasData || !bs.hasData) return const SizedBox();
            final ziele = zs.data!;
            final all = bs.data!;
            final start = repo.startBalancesOf(ss.data ?? const {});
            final today = DateTime.now();
            final konten = {for (final b in all) if ((b.account ?? '').isNotEmpty) b.account!, ...start.keys}.toList()..sort();
            return Scaffold(
              backgroundColor: Colors.transparent,
              floatingActionButton: FloatingActionButton.extended(
                heroTag: 'sparziel',
                onPressed: () => bearbeiteSparziel(context, null, konten),
                icon: const Icon(Icons.add),
                label: const Text('Sparziel'),
              ),
              body: ListView(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
                children: [
                  if (ziele.isEmpty)
                    const SizedBox(
                      height: 360,
                      child: EmptyNote('Noch keine Sparziele. Mit „＋ Sparziel“ ein Ziel mit Betrag und Datum anlegen, '
                          'zum Beispiel „Urlaub 2027: 1.500 € bis 1. Juni“.'),
                    )
                  else ...[
                    Text(
                      'Der Stand kommt aus Ihren Buchungen: entweder der Überschuss seit dem Start oder der Kontostand '
                      'eines Sparkontos. „Nötig je Monat“ ist, was ab heute bis zum Zieldatum noch dazukommen muss.',
                      style: TextStyle(color: AppColors.textDim, fontSize: 12),
                    ),
                    const SizedBox(height: 10),
                    LayoutBuilder(builder: (context, box) {
                      // Breit: zwei Karten nebeneinander, schmal untereinander.
                      final spalten = box.maxWidth >= 760 ? 2 : 1;
                      final w = (box.maxWidth - (spalten - 1) * 12) / spalten;
                      return Wrap(spacing: 12, runSpacing: 12, children: [
                        for (final z in ziele)
                          SizedBox(
                            width: w,
                            child: SparzielKarte(
                              ziel: z,
                              stand: sparStand(z, all, start, today),
                              onTap: () => bearbeiteSparziel(context, z, konten),
                            ),
                          ),
                      ]);
                    }),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Eine Karte je Ziel: Name, Balken, Betrag, Tempo und Ampel. Texte brechen um statt abgeschnitten zu werden.
class SparzielKarte extends StatelessWidget {
  const SparzielKarte({super.key, required this.ziel, required this.stand, this.onTap, this.kompakt = false});
  final Sparziel ziel;
  final SparStand stand;
  final VoidCallback? onTap;

  /// Kurzform für den Rückblick (ohne Erklärzeilen).
  final bool kompakt;

  @override
  Widget build(BuildContext context) {
    final s = stand;
    final zielDatum = DateTime.tryParse(ziel.ziel);
    final quelle = ziel.quelle == SparQuelle.konto
        ? 'Kontostand ${ziel.konto ?? '?'}'
        : 'Überschuss seit ${dateFmt.format(DateTime.parse(ziel.start))}${ziel.konto == null ? '' : ' (${ziel.konto})'}';
    final farbe = switch (kursStufe(s.kurs)) { 0 => AppColors.positive, 1 => AppColors.yellowText, 2 => AppColors.orangeText, _ => AppColors.redText };
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(ziel.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              if (ziel.erledigt) const AmpelChip('abgelegt', level: 0) else AmpelChip(kursText(s.kurs), level: kursStufe(s.kurs)),
            ]),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: s.anteil,
                minHeight: 12,
                backgroundColor: AppColors.border,
                color: farbe,
                semanticsLabel: 'Fortschritt ${ziel.name}',
              ),
            ),
            const SizedBox(height: 8),
            Text('${fmtEur(s.gespart)} von ${fmtEur(s.betrag)} · ${(s.anteil * 100).round()} %',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(
              [
                if (zielDatum != null) 'bis ${dateFmt.format(zielDatum)}',
                if (s.tageRest > 0) _restZeit(s.tageRest),
                if (s.rest > 0) 'fehlen ${fmtEur(s.rest)}',
              ].join(' · '),
              style: TextStyle(color: AppColors.textDim, fontSize: 12),
            ),
            if (!kompakt) ...[
              const SizedBox(height: 6),
              if (s.proMonatNoetig != null) Text('Nötig je Monat: ${fmtEur(s.proMonatNoetig!)}', style: const TextStyle(fontSize: 13)),
              if (s.proMonatBisher != null)
                Text('Bisher je Monat: ${fmtEur(s.proMonatBisher!, sign: true)}', style: const TextStyle(fontSize: 13)),
              Text(quelle, style: TextStyle(color: AppColors.textDim, fontSize: 12)),
            ],
          ]),
        ),
      ),
    );
  }

  static String _restZeit(int tage) {
    if (tage < 45) return 'noch $tage ${tage == 1 ? 'Tag' : 'Tage'}';
    final m = (tage / 30.4375).round();
    return 'noch $m Monate';
  }
}

/// Dialog zum Anlegen oder Ändern eines Ziels ([z] null = neu).
Future<void> bearbeiteSparziel(BuildContext context, Sparziel? z, List<String> konten) => showDialog<void>(
      context: context,
      builder: (_) => _SparzielDialog(ziel: z, konten: konten),
    );

class _SparzielDialog extends StatefulWidget {
  const _SparzielDialog({required this.ziel, required this.konten});
  final Sparziel? ziel;
  final List<String> konten;
  @override
  State<_SparzielDialog> createState() => _SparzielDialogState();
}

class _SparzielDialogState extends State<_SparzielDialog> {
  late final name = TextEditingController(text: widget.ziel?.name ?? '');
  late final betrag = TextEditingController(text: widget.ziel == null ? '' : fmtNum(widget.ziel!.betrag, digits: 2));
  late final startbetrag = TextEditingController(
      text: (widget.ziel?.startbetrag ?? 0) == 0 ? '' : fmtNum(widget.ziel!.startbetrag, digits: 2));
  late String? ziel = widget.ziel?.ziel;
  late String start = widget.ziel?.start ?? isoOf(DateTime.now());
  late SparQuelle quelle = widget.ziel?.quelle ?? SparQuelle.ueberschuss;
  late String? konto = widget.ziel?.konto;
  late bool erledigt = widget.ziel?.erledigt ?? false;

  @override
  void dispose() {
    name.dispose();
    betrag.dispose();
    startbetrag.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final b = parseNum(betrag.text);
    if (name.text.trim().isEmpty) return toast(context, 'Bitte einen Namen eingeben.');
    if (b == null || b <= 0) return toast(context, 'Bitte einen Zielbetrag über 0 eingeben.');
    if (ziel == null) return toast(context, 'Bitte ein Zieldatum wählen.');
    if (ziel!.compareTo(start) <= 0) return toast(context, 'Das Zieldatum muss nach dem Start liegen.');
    if (quelle == SparQuelle.konto && konto == null) return toast(context, 'Bitte das Sparkonto wählen.');
    final repo = Services.of(context).repo;
    await repo.saveSparziel(Sparziel(
      id: widget.ziel?.id ?? '',
      name: name.text.trim(),
      betrag: b,
      ziel: ziel!,
      start: start,
      quelle: quelle,
      konto: konto,
      startbetrag: quelle == SparQuelle.ueberschuss ? (parseNum(startbetrag.text) ?? 0) : 0,
      erledigt: erledigt,
    ));
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    if (!await confirm(context, 'Sparziel „${widget.ziel!.name}“ löschen? Die Buchungen bleiben unberührt.', ok: 'Löschen')) return;
    if (!mounted) return;
    await Services.of(context).repo.deleteSparziel(widget.ziel!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    Widget gap(Widget w) => Padding(padding: const EdgeInsets.only(bottom: 12), child: w);
    return AlertDialog(
      title: Text(widget.ziel == null ? 'Neues Sparziel' : 'Sparziel bearbeiten'),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            gap(TextBox(name, 'Name (z. B. Urlaub, Sattel, Rücklage)', autofocus: widget.ziel == null)),
            gap(TextBox(betrag, 'Zielbetrag in €', number: true)),
            gap(DateField(label: 'Zieldatum', value: ziel, firstYear: DateTime.now().year - 5, onChanged: (v) => setState(() => ziel = v))),
            gap(DateField(label: 'Start', value: start, onChanged: (v) => setState(() => start = v ?? isoOf(DateTime.now())))),
            Text('Stand messen über', style: TextStyle(color: AppColors.textDim, fontSize: 12)),
            const SizedBox(height: 4),
            gap(SegmentedButton<SparQuelle>(
              segments: const [
                ButtonSegment(value: SparQuelle.ueberschuss, label: Text('Überschuss')),
                ButtonSegment(value: SparQuelle.konto, label: Text('Sparkonto')),
              ],
              selected: {quelle},
              onSelectionChanged: (s) => setState(() => quelle = s.first),
            )),
            Text(
              quelle == SparQuelle.ueberschuss
                  ? 'Zählt Einnahmen minus Ausgaben ab dem Start. Mit Konto nur dessen Überschuss (Transfers dorthin zählen mit).'
                  : 'Zählt den aktuellen Kontostand (Startsaldo plus alle Buchungen bis heute).',
              style: TextStyle(color: AppColors.textDim, fontSize: 12),
            ),
            const SizedBox(height: 8),
            gap(DropdownButtonFormField<String>(
              initialValue: widget.konten.contains(konto) ? konto : null,
              isExpanded: true,
              decoration: InputDecoration(labelText: quelle == SparQuelle.konto ? 'Sparkonto' : 'Konto (leer = alle Konten)'),
              items: [
                if (quelle == SparQuelle.ueberschuss) const DropdownMenuItem<String>(value: '', child: Text('alle Konten')),
                for (final k in widget.konten) DropdownMenuItem(value: k, child: Text(k, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (v) => setState(() => konto = (v ?? '').isEmpty ? null : v),
            )),
            if (quelle == SparQuelle.ueberschuss) gap(TextBox(startbetrag, 'Schon gespart in € (optional)', number: true)),
            if (widget.ziel != null)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Abgelegt (erledigt oder aufgegeben)'),
                value: erledigt,
                onChanged: (v) => setState(() => erledigt = v ?? false),
              ),
          ]),
        ),
      ),
      actions: [
        if (widget.ziel != null) TextButton(onPressed: _delete, child: Text('Löschen', style: TextStyle(color: AppColors.redText))),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
        FilledButton(onPressed: _save, child: const Text('Speichern')),
      ],
    );
  }
}
