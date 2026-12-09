import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Hufeisen-Symbol (für Reiten). Verhält sich wie ein [Icon]:
/// Größe und Farbe kommen aus dem Icon-Thema, wenn nichts angegeben ist.
class HorseshoeIcon extends StatelessWidget {
  const HorseshoeIcon({super.key, this.size, this.color});
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    final c = color ?? theme.color ?? const Color(0xFF000000);
    return SizedBox(
      width: s,
      height: s,
      child: CustomPaint(painter: _HorseshoePainter(c)),
    );
  }
}

class _HorseshoePainter extends CustomPainter {
  _HorseshoePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final center = Offset(s / 2, s * 0.52);
    final r = s * 0.34;
    final stroke = s * 0.17;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    // Offen nach oben: Bogen von 145° bis 395° (über unten).
    const start = -math.pi / 2 + 0.62;
    const sweep = 2 * math.pi - 1.24;
    // Nagellöcher als helle Punkte (durchgestanzt).
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawArc(Rect.fromCircle(center: center, radius: r), start, sweep, false, paint);
    final clear = Paint()..blendMode = BlendMode.clear;
    for (final a in [math.pi * 0.0, math.pi * 0.5, math.pi * 1.0, math.pi * 0.25, math.pi * 0.75]) {
      canvas.drawCircle(center + Offset(math.cos(a), math.sin(a)) * r, stroke * 0.16, clear);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HorseshoePainter old) => old.color != color;
}
