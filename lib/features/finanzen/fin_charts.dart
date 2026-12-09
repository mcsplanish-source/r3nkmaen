import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import 'fin_widgets.dart' show fmtEur;

const _pieColors = <Color>[
  Color(0xFF1A6A72), Color(0xFFDDA83C), Color(0xFFC0504D), Color(0xFF5B8DB8),
  Color(0xFF7BA05B), Color(0xFF8E6BAE), Color(0xFFE07B39), Color(0xFF9A9A9A),
];

/// Tortendiagramm: größte Kategorien einzeln, der Rest als „Übrige“.
class PieChartCard extends StatelessWidget {
  const PieChartCard({super.key, required this.title, required this.items, this.maxSlices = 7});
  final String title;
  final List<MapEntry<String, double>> items; // absteigend sortiert, nur positive Summen
  final int maxSlices;

  @override
  Widget build(BuildContext context) {
    final pos = items.where((e) => e.value > 0).toList();
    final total = pos.fold<double>(0, (a, e) => a + e.value);
    return SectionCard(
      title: title,
      child: total <= 0
          ? const Text('Keine Ausgaben im gewählten Bereich.')
          : _body(pos, total),
    );
  }

  Widget _body(List<MapEntry<String, double>> pos, double total) {
    final shown = pos.take(maxSlices).toList();
    final rest = pos.skip(maxSlices).fold<double>(0, (a, e) => a + e.value);
    if (rest > 0) shown.add(MapEntry('Übrige', rest));
    return LayoutBuilder(builder: (context, box) {
      final pie = SizedBox(
        width: 190,
        height: 190,
        child: CustomPaint(painter: _PiePainter([for (final e in shown) e.value], total)),
      );
      final legend = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (var i = 0; i < shown.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(children: [
              Container(width: 12, height: 12, color: _pieColors[i % _pieColors.length]),
              const SizedBox(width: 8),
              Expanded(child: Text(shown[i].key, overflow: TextOverflow.ellipsis)),
              Text('${(shown[i].value / total * 100).toStringAsFixed(1).replaceAll('.', ',')} %  ${fmtEur(shown[i].value)}',
                  style: const TextStyle(fontSize: 12)),
            ]),
          ),
      ]);
      if (box.maxWidth > 560) {
        return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [pie, const SizedBox(width: 20), Expanded(child: legend)]);
      }
      return Column(children: [pie, const SizedBox(height: 10), legend]);
    });
  }
}

class _PiePainter extends CustomPainter {
  _PiePainter(this.values, this.total);
  final List<double> values;
  final double total;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: math.min(size.width, size.height) / 2 - 2);
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = values[i] / total * 2 * math.pi;
      canvas.drawArc(rect, start, sweep, true, Paint()..color = _pieColors[i % _pieColors.length]);
      canvas.drawArc(rect, start, sweep, true,
          Paint()..color = const Color(0xFFFFFFFF)..style = PaintingStyle.stroke..strokeWidth = 1.5);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_PiePainter old) => old.values != values || old.total != total;
}

/// Balkendiagramm: je Monat Einnahmen und Ausgaben nebeneinander.
class MonthBarChartCard extends StatelessWidget {
  const MonthBarChartCard({super.key, required this.title, required this.income, required this.expenses});
  final String title;
  final List<double> income; // 12 Werte
  final List<double> expenses;

  static const _m = ['Jan', 'Feb', 'Mär', 'Apr', 'Mai', 'Jun', 'Jul', 'Aug', 'Sep', 'Okt', 'Nov', 'Dez'];

  @override
  Widget build(BuildContext context) {
    final any = income.any((v) => v != 0) || expenses.any((v) => v != 0);
    return SectionCard(
      title: title,
      child: !any
          ? const Text('Keine Daten in diesem Jahr.')
          : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: 12, height: 12, color: AppColors.positive),
                const SizedBox(width: 6),
                const Text('Einnahmen'),
                const SizedBox(width: 16),
                Container(width: 12, height: 12, color: AppColors.redText),
                const SizedBox(width: 6),
                const Text('Ausgaben'),
              ]),
              const SizedBox(height: 8),
              SizedBox(
                height: 220,
                width: double.infinity,
                child: CustomPaint(painter: _BarPainter(income, expenses, AppColors.positive, AppColors.redText, AppColors.textDim)),
              ),
            ]),
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter(this.inc, this.exp, this.cInc, this.cExp, this.cText);
  final List<double> inc, exp;
  final Color cInc, cExp, cText;

  static double _nice(double v) {
    if (v <= 0) return 1;
    final p = math.pow(10, (math.log(v) / math.ln10).floor()).toDouble();
    for (final f in [1, 2, 2.5, 5, 10]) {
      if (v <= f * p) return f * p;
    }
    return 10 * p;
  }

  void _text(Canvas c, String t, Offset o, {bool right = false, bool center = false}) {
    final tp = TextPainter(text: TextSpan(text: t, style: TextStyle(fontSize: 10, color: cText)), textDirection: TextDirection.ltr)..layout();
    tp.paint(c, Offset(right ? o.dx - tp.width : (center ? o.dx - tp.width / 2 : o.dx), o.dy - (right ? tp.height / 2 : 0)));
  }

  @override
  void paint(Canvas canvas, Size size) {
    const left = 44.0, bottom = 20.0, top = 6.0;
    final h = size.height - bottom - top, w = size.width - left;
    final maxV = _nice([...inc, ...exp].fold<double>(0, math.max));
    final grid = Paint()..color = cText.withValues(alpha: 0.25)..strokeWidth = 0.7;
    for (var i = 0; i <= 4; i++) {
      final y = top + h - h * i / 4;
      canvas.drawLine(Offset(left, y), Offset(size.width, y), grid);
      final v = maxV * i / 4;
      _text(canvas, v >= 1000 ? '${(v / 1000).toStringAsFixed(v % 1000 == 0 ? 0 : 1).replaceAll('.', ',')}k' : v.toStringAsFixed(0),
          Offset(left - 4, y), right: true);
    }
    final slot = w / 12;
    final bw = math.min(slot * 0.36, 14.0);
    for (var m = 0; m < 12; m++) {
      final cx = left + slot * m + slot / 2;
      final hi = h * inc[m] / maxV, he = h * exp[m] / maxV;
      canvas.drawRect(Rect.fromLTWH(cx - bw - 0.5, top + h - hi, bw, hi), Paint()..color = cInc);
      canvas.drawRect(Rect.fromLTWH(cx + 0.5, top + h - he, bw, he), Paint()..color = cExp);
      _text(canvas, MonthBarChartCard._m[m], Offset(cx, top + h + 4), center: true);
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) => old.inc != inc || old.exp != exp;
}
