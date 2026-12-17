import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../features/finanzen/fin_widgets.dart' show fmtEur, fmtPct;
import '../logic/sport.dart' show paceText;
import '../logic/vergleich.dart';
import 'theme.dart';
import 'widgets.dart';

/// Gemeinsame Bausteine der Vergleiche in Finanzen und Sport (ab 2.48.0).

/// Farben der beiden Reihen: A = Hauptfarbe des Schemas, B = Gegenfarbe daraus, auf Kontrast zur Karte geprüft,
/// damit beide in hellen wie dunklen Schemen lesbar bleiben und sich klar unterscheiden.
({Color a, Color b}) vergleichFarben() {
  final a = AppColors.petrol;
  final card = AppColors.card;
  final hsl = HSLColor.fromColor(a);
  var best = -1.0;
  var b = a;
  final hue = (hsl.hue + 180) % 360;
  // Ist die Hauptfarbe fast grau, bleibt es bei einem kräftigen Orange.
  final sat = hsl.saturation < 0.15 ? 0.7 : math.max(hsl.saturation, 0.5);
  final hueB = hsl.saturation < 0.15 ? 28.0 : hue;
  for (var l = 0.25; l <= 0.78; l += 0.02) {
    final c = HSLColor.fromAHSL(1, hueB, sat.clamp(0.0, 1.0), l).toColor();
    final m = math.min(_kontrast(c, card), _kontrast(c, a) * 1.6);
    if (m > best) {
      best = m;
      b = c;
    }
  }
  return (a: a, b: b);
}

double _kontrast(Color x, Color y) {
  final la = x.computeLuminance(), lb = y.computeLuminance();
  return ((la > lb ? la : lb) + 0.05) / ((la > lb ? lb : la) + 0.05);
}

String vergleichText(VglArt art, double v, {bool vorzeichen = false}) {
  final sign = vorzeichen && v > 0 ? '+' : '';
  String zahl(double x, int digits) => x.toStringAsFixed(digits).replaceAll('.', ',');
  String tausend(double x, int digits) {
    final s = x.abs().toStringAsFixed(digits);
    final parts = s.split('.');
    final i = parts[0].replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.');
    return '${x < 0 ? '−' : ''}$i${parts.length > 1 ? ',${parts[1]}' : ''}';
  }

  switch (art) {
    case VglArt.euro:
      return fmtEur(v, sign: vorzeichen);
    case VglArt.prozent:
      return '$sign${fmtPct(v)}';
    case VglArt.anzahl:
      return '$sign${tausend(v, 0)}';
    case VglArt.kilometer:
      return '$sign${tausend(v, 1)} km';
    case VglArt.stunden:
      return '$sign${zahl(v, 1)} h';
    case VglArt.kilogramm:
      return '$sign${tausend(v, 0)} kg';
    case VglArt.tempo:
      // Unterschied in Sekunden je km, sonst volle Pace
      return vorzeichen ? '${v > 0 ? '+' : '−'}${v.abs().round()} s/km' : paceText(v).replaceAll(' min/km', '');
  }
}

/// Kopf: „Jahre“ oder „Monate“ und die beiden Zeiträume zum Auswählen.
class VergleichKopf extends StatelessWidget {
  const VergleichKopf({
    super.key,
    required this.monate,
    required this.a,
    required this.b,
    required this.jahre,
    required this.onModus,
    required this.onA,
    required this.onB,
    this.extra = const [],
  });
  final bool monate;
  final Zeitraum a, b;
  final List<int> jahre;
  final ValueChanged<bool> onModus;
  final ValueChanged<Zeitraum> onA, onB;
  final List<Widget> extra;

  Widget _wahl(String titel, Zeitraum z, ValueChanged<Zeitraum> on) {
    const mn = ['Jan', 'Feb', 'Mär', 'Apr', 'Mai', 'Jun', 'Jul', 'Aug', 'Sep', 'Okt', 'Nov', 'Dez'];
    final years = {...jahre, z.year}.toList()..sort((x, y) => y.compareTo(x));
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Text(titel, style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(width: 8),
      if (monate) ...[
        PassendeBreite(
          minWidth: 86,
          child: DropdownButtonFormField<int>(
            key: ValueKey('$titel-m-${z.month}'),
            initialValue: z.month,
            isExpanded: true,
            decoration: const InputDecoration(isDense: true),
            items: [for (var i = 1; i <= 12; i++) DropdownMenuItem(value: i, child: Text(mn[i - 1]))],
            onChanged: (v) => on(Zeitraum(z.year, v ?? z.month ?? 1)),
          ),
        ),
        const SizedBox(width: 6),
      ],
      PassendeBreite(
        minWidth: 92,
        child: DropdownButtonFormField<int>(
          key: ValueKey('$titel-y-${z.year}'),
          initialValue: z.year,
          isExpanded: true,
          decoration: const InputDecoration(isDense: true),
          items: [for (final y in years) DropdownMenuItem(value: y, child: Text('$y'))],
          onChanged: (v) => on(Zeitraum(v ?? z.year, z.month)),
        ),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final f = vergleichFarben();
    Widget punkt(Color c) => Container(width: 12, height: 12, margin: const EdgeInsets.only(right: 6), decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2)));
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        ChoiceChip(label: const Text('Jahre'), selected: !monate, onSelected: (_) => onModus(false)),
        ChoiceChip(label: const Text('Monate'), selected: monate, onSelected: (_) => onModus(true)),
        ...extra,
      ]),
      const SizedBox(height: 10),
      Wrap(spacing: 16, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Row(mainAxisSize: MainAxisSize.min, children: [punkt(f.a), _wahl('A', a, onA)]),
        Row(mainAxisSize: MainAxisSize.min, children: [punkt(f.b), _wahl('B', b, onB)]),
      ]),
    ]);
  }
}

/// Tabelle: A, B, Veränderung, Prozent und ein Pfeil mit Wertung.
class VergleichTabelle extends StatelessWidget {
  const VergleichTabelle({super.key, required this.zeilen, required this.nameA, required this.nameB});
  final List<VglZeile> zeilen;
  final String nameA, nameB;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 14,
        headingRowHeight: 34,
        dataRowMinHeight: 30,
        dataRowMaxHeight: 34,
        headingTextStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.text),
        dataTextStyle: TextStyle(fontSize: 12, color: AppColors.text),
        columns: [
          const DataColumn(label: Text('Kennzahl')),
          DataColumn(label: Text(nameA), numeric: true),
          DataColumn(label: Text(nameB), numeric: true),
          const DataColumn(label: Text('Unterschied'), numeric: true),
          const DataColumn(label: Text('%'), numeric: true),
        ],
        rows: [
          for (final r in zeilen)
            DataRow(cells: [
              DataCell(Text(r.label)),
              DataCell(Text(r.a == null ? '–' : vergleichText(r.art, r.a!))),
              DataCell(Text(r.b == null ? '–' : vergleichText(r.art, r.b!))),
              DataCell(_wert(r, r.diff == null ? '' : _unterschied(r))),
              DataCell(_wert(r, r.prozent == null ? '' : '${r.prozent! > 0 ? '+' : ''}${(r.prozent! * 100).toStringAsFixed(1).replaceAll('.', ',')} %')),
            ]),
        ],
      ),
    );
  }

  String _unterschied(VglZeile r) {
    final d = r.diff!;
    if (d.abs() < 1e-9) return '±0';
    // Prozentpunkte bei Sparquote
    if (r.art == VglArt.prozent) return '${d > 0 ? '+' : '−'}${(d.abs() * 100).toStringAsFixed(1).replaceAll('.', ',')} Pkt.';
    return vergleichText(r.art, d, vorzeichen: true);
  }

  Widget _wert(VglZeile r, String t) {
    final u = r.urteil;
    final c = u == 1 ? AppColors.positive : (u == -1 ? AppColors.redText : AppColors.text);
    final pfeil = u == 0 || r.diff == null ? '' : (r.diff! > 0 ? '▲ ' : '▼ ');
    return Text(t.isEmpty ? '' : '$pfeil$t', style: TextStyle(color: c, fontWeight: u == 0 ? FontWeight.normal : FontWeight.w600));
  }
}

/// Waagerechte Doppelbalken für Kategorien: Name oben, darunter je ein Balken für A und B.
class VergleichBalken extends StatelessWidget {
  const VergleichBalken({super.key, required this.zeilen, required this.nameA, required this.nameB, this.max = 8});
  final List<VglZeile> zeilen;
  final String nameA, nameB;
  final int max;

  @override
  Widget build(BuildContext context) {
    final f = vergleichFarben();
    final shown = zeilen.take(max).toList();
    final top = shown.fold<double>(0, (m, r) => math.max(m, math.max(r.a ?? 0, r.b ?? 0)));
    Widget balken(Color c, double? v, VglArt art, String name) {
      final anteil = top <= 0 || v == null ? 0.0 : (v / top).clamp(0.0, 1.0);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 1),
        child: Row(children: [
          Expanded(
            child: LayoutBuilder(builder: (context, box) => Align(
                  alignment: Alignment.centerLeft,
                  child: Semantics(
                    label: '$name ${v == null ? 'ohne Wert' : vergleichText(art, v)}',
                    child: Container(
                      width: math.max(box.maxWidth * anteil, v != null && v > 0 ? 2 : 0),
                      height: 9,
                      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
                )),
          ),
          SizedBox(
            width: 92,
            child: Text(v == null ? '–' : vergleichText(art, v), textAlign: TextAlign.right, style: const TextStyle(fontSize: 11)),
          ),
        ]),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _legende(f.a, nameA, f.b, nameB),
      const SizedBox(height: 8),
      if (shown.isEmpty) const Text('Keine Daten in diesen Zeiträumen.'),
      for (final r in shown)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.label, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            balken(f.a, r.a, r.art, nameA),
            balken(f.b, r.b, r.art, nameB),
          ]),
        ),
      if (zeilen.length > max)
        Text('… und ${zeilen.length - max} weitere (siehe Tabelle)', style: TextStyle(fontSize: 11, color: AppColors.textDim)),
    ]);
  }
}

Widget _legende(Color a, String nameA, Color b, String nameB) {
  Widget punkt(Color c, String t) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 6),
        Text(t),
      ]);
  return Wrap(spacing: 16, runSpacing: 4, children: [punkt(a, nameA), punkt(b, nameB)]);
}

/// Senkrechte Doppelbalken: je Gruppe (Monat oder Kennzahl) ein Balken für A und B, mit Nulllinie für negative Werte.
class VergleichSaeulen extends StatelessWidget {
  const VergleichSaeulen({
    super.key,
    required this.labels,
    required this.a,
    required this.b,
    required this.nameA,
    required this.nameB,
    required this.art,
    this.hoehe = 220,
    this.werte = false,
  });
  final List<String> labels;
  final List<double> a, b;
  final String nameA, nameB;
  final VglArt art;
  final double hoehe;

  /// Werte über die Balken schreiben (bei wenigen Gruppen).
  final bool werte;

  @override
  Widget build(BuildContext context) {
    final f = vergleichFarben();
    final any = a.any((v) => v != 0) || b.any((v) => v != 0);
    if (!any) return const Text('Keine Daten in diesen Zeiträumen.');
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _legende(f.a, nameA, f.b, nameB),
      const SizedBox(height: 8),
      Semantics(
        label: 'Diagramm: $nameA gegen $nameB',
        child: SizedBox(
          height: hoehe,
          width: double.infinity,
          child: CustomPaint(
            painter: _SaeulenPainter(labels, a, b, f.a, f.b, AppColors.textDim, art, werte),
          ),
        ),
      ),
    ]);
  }
}

class _SaeulenPainter extends CustomPainter {
  _SaeulenPainter(this.labels, this.a, this.b, this.cA, this.cB, this.cText, this.art, this.werte);
  final List<String> labels;
  final List<double> a, b;
  final Color cA, cB, cText;
  final VglArt art;
  final bool werte;

  static double _nice(double v) {
    if (v <= 0) return 1;
    final p = math.pow(10, (math.log(v) / math.ln10).floor()).toDouble();
    for (final f in [1, 2, 2.5, 5, 10]) {
      if (v <= f * p) return f * p;
    }
    return 10 * p;
  }

  static String _kurz(double v) {
    final x = v.abs();
    final s = x >= 1000 ? '${(x / 1000).toStringAsFixed(x % 1000 == 0 ? 0 : 1).replaceAll('.', ',')}k' : (x == x.roundToDouble() ? x.toStringAsFixed(0) : x.toStringAsFixed(1).replaceAll('.', ','));
    return v < 0 ? '−$s' : s;
  }

  void _text(Canvas c, String t, Offset o, {bool right = false, bool center = false, double? maxWidth, int maxLines = 1, double size = 10}) {
    final tp = TextPainter(
      text: TextSpan(text: t, style: TextStyle(fontSize: size, color: cText)),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: maxLines,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth ?? double.infinity);
    final dx = right ? o.dx - tp.width : (center ? o.dx - tp.width / 2 : o.dx);
    tp.paint(c, Offset(dx, right ? o.dy - tp.height / 2 : o.dy));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final n = labels.length;
    final lang = labels.any((l) => l.length > 4);
    final bottom = lang ? 30.0 : 20.0;
    const left = 44.0;
    final top = werte ? 16.0 : 6.0;
    final h = size.height - bottom - top, w = size.width - left;
    final vals = [...a, ...b];
    final maxRaw = vals.fold<double>(0, math.max);
    final minRaw = vals.fold<double>(0, math.min);
    final hi = maxRaw > 0 ? _nice(maxRaw) : 0.0;
    final lo = minRaw < 0 ? -_nice(-minRaw) : 0.0;
    final range = (hi - lo) == 0 ? 1.0 : hi - lo;
    double yOf(double v) => top + h - h * (v - lo) / range;
    final grid = Paint()..color = cText.withValues(alpha: 0.25)..strokeWidth = 0.7;
    for (var i = 0; i <= 4; i++) {
      final v = lo + range * i / 4;
      final y = yOf(v);
      canvas.drawLine(Offset(left, y), Offset(size.width, y), grid);
      _text(canvas, _kurz(v), Offset(left - 4, y), right: true);
    }
    final nullLinie = Paint()..color = cText.withValues(alpha: 0.7)..strokeWidth = 1.2;
    canvas.drawLine(Offset(left, yOf(0)), Offset(size.width, yOf(0)), nullLinie);
    final slot = w / n;
    final bw = math.min(slot * 0.38, 18.0);
    for (var i = 0; i < n; i++) {
      final cx = left + slot * i + slot / 2;
      void balken(double v, double x, Color c) {
        if (v == 0) return;
        final y0 = yOf(0), y1 = yOf(v);
        canvas.drawRect(Rect.fromLTRB(x, math.min(y0, y1), x + bw, math.max(y0, y1)), Paint()..color = c);
        if (werte) {
          _text(canvas, _kurz(v), Offset(x + bw / 2, v >= 0 ? y1 - 12 : y1 + 2), center: true, size: 9);
        }
      }

      balken(a[i], cx - bw - 0.5, cA);
      balken(b[i], cx + 0.5, cB);
      _text(canvas, labels[i], Offset(cx, size.height - bottom + 4), center: true, maxWidth: slot - 2, maxLines: lang ? 2 : 1);
    }
  }

  @override
  bool shouldRepaint(_SaeulenPainter old) =>
      old.a != a || old.b != b || old.labels != labels || old.cA != cA || old.cB != cB || old.cText != cText;
}

/// Kopfzeile mit Kurzaussage, z. B. „Ausgaben: 120 € weniger als im Vorjahr“.
class VergleichFazit extends StatelessWidget {
  const VergleichFazit(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => SectionCard(title: 'Auf einen Blick', child: Text(text));
}

/// Kurztext zur auffälligsten Veränderung zwischen A und B (größte relative Änderung der wichtigsten Zeilen).
String vergleichFazit(List<VglZeile> zeilen, String nameA, String nameB) {
  final teile = <String>[];
  for (final r in zeilen) {
    if (r.diff == null || r.diff!.abs() < 1e-9 || r.mehrIstGut == null) continue;
    if (r.art == VglArt.prozent || r.art == VglArt.tempo) continue;
    teile.add('${r.label}: ${vergleichText(r.art, r.diff!.abs())} ${r.diff! > 0 ? 'mehr' : 'weniger'}');
    if (teile.length == 3) break;
  }
  if (teile.isEmpty && zeilen.every((r) => r.diff == null)) return 'Für $nameB gibt es keine Daten, ein Vergleich ist noch nicht möglich.';
  if (teile.isEmpty) return 'Zwischen $nameA und $nameB gibt es keine Veränderung.';
  return '$nameA gegenüber $nameB – ${teile.join(' · ')}.';
}
