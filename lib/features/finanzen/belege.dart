import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../data/finance_repo.dart';
import '../../logic/pferdebild.dart';
import '../../ui/theme.dart';
import '../reiten/pferdebild.dart' show BildQuelle, bildHolen, kameraVerfuegbar;

/// Beleg-Fotos im Buchungsformular (ab 2.50): bis zu drei Bilder (Kassenbon, Rechnung ...).
/// Vorschaubilder, Antippen zeigt das Bild groß mit Zoom; Knöpfe zum Hinzufügen und Entfernen.
class BelegeFeld extends StatelessWidget {
  const BelegeFeld({super.key, required this.belege, required this.onChanged});
  final List<Uint8List> belege;
  final ValueChanged<List<Uint8List>> onChanged;

  static const _max = FinanzenRepo.maxReceipts;

  Future<void> _holen(BuildContext context, BildQuelle q) async {
    final b = await bildHolen(context, q, verkleinern: belegVerkleinern, titel: 'Beleg-Foto auswählen');
    if (b != null && belege.length < _max) onChanged([...belege, b]);
  }

  @override
  Widget build(BuildContext context) {
    final voll = belege.length >= _max;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Belege (${belege.length} von $_max)', style: TextStyle(color: AppColors.textDim, fontSize: 12)),
        const SizedBox(height: 6),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (var i = 0; i < belege.length; i++)
              _Vorschau(
                key: ValueKey('beleg-$i'),
                bild: belege[i],
                nummer: i + 1,
                onOeffnen: () => zeigeBeleg(context, belege, i),
                onEntfernen: () => onChanged([...belege]..removeAt(i)),
              ),
            if (!voll)
              OutlinedButton.icon(
                key: const ValueKey('beleg-waehlen'),
                onPressed: () => _holen(context, BildQuelle.galerie),
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: const Text('Beleg hinzufügen'),
              ),
            if (!voll && kameraVerfuegbar)
              OutlinedButton.icon(
                onPressed: () => _holen(context, BildQuelle.kamera),
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Beleg fotografieren'),
              ),
          ],
        ),
        if (voll)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text('Mehr als $_max Belege gehen nicht; zum Ersetzen erst eines entfernen.',
                style: TextStyle(color: AppColors.textDim, fontSize: 12)),
          ),
      ],
    );
  }
}

class _Vorschau extends StatelessWidget {
  const _Vorschau({super.key, required this.bild, required this.nummer, required this.onOeffnen, required this.onEntfernen});
  final Uint8List bild;
  final int nummer;
  final VoidCallback onOeffnen, onEntfernen;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 96,
      child: Stack(children: [
        Positioned.fill(
          child: Semantics(
            button: true,
            label: 'Beleg $nummer ansehen',
            child: InkWell(
              onTap: onOeffnen,
              borderRadius: BorderRadius.circular(10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.memory(bild, fit: BoxFit.cover, gaplessPlayback: true, cacheWidth: 192),
              ),
            ),
          ),
        ),
        Positioned(
          top: 2,
          right: 2,
          child: Material(
            color: Colors.black54,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onEntfernen,
              child: Tooltip(
                message: 'Beleg $nummer entfernen',
                child: const Padding(padding: EdgeInsets.all(4), child: Icon(Icons.close, size: 16, color: Colors.white)),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

/// Zeigt die Belege groß (mit Zoom per Finger oder Mausrad); Wischen blättert.
Future<void> zeigeBeleg(BuildContext context, List<Uint8List> belege, int start) {
  return Navigator.of(context).push(MaterialPageRoute<void>(
    fullscreenDialog: true,
    builder: (_) => _BelegAnsicht(belege: belege, start: start),
  ));
}

class _BelegAnsicht extends StatefulWidget {
  const _BelegAnsicht({required this.belege, required this.start});
  final List<Uint8List> belege;
  final int start;
  @override
  State<_BelegAnsicht> createState() => _BelegAnsichtState();
}

class _BelegAnsichtState extends State<_BelegAnsicht> {
  late final PageController _pc = PageController(initialPage: widget.start);
  late int _i = widget.start;

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.belege.length;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(n == 1 ? 'Beleg' : 'Beleg ${_i + 1} von $n'),
        actions: [
          if (n > 1) ...[
            IconButton(
              tooltip: 'Vorheriger Beleg',
              icon: const Icon(Icons.chevron_left),
              onPressed: _i == 0 ? null : () => _pc.previousPage(duration: const Duration(milliseconds: 200), curve: Curves.easeOut),
            ),
            IconButton(
              tooltip: 'Nächster Beleg',
              icon: const Icon(Icons.chevron_right),
              onPressed: _i >= n - 1 ? null : () => _pc.nextPage(duration: const Duration(milliseconds: 200), curve: Curves.easeOut),
            ),
          ],
        ],
      ),
      body: PageView.builder(
        controller: _pc,
        itemCount: n,
        onPageChanged: (i) => setState(() => _i = i),
        itemBuilder: (_, i) => InteractiveViewer(
          maxScale: 6,
          child: Center(child: Image.memory(widget.belege[i], fit: BoxFit.contain)),
        ),
      ),
    );
  }
}
