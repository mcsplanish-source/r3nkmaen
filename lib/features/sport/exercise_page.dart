import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../data/sport_repo.dart';
import '../../logic/strength.dart';
import '../../ui/services.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../reiten/forms.dart' show EmptyNote, fmtNum;
import 'sport_lists.dart';

void openExercise(BuildContext context, String exercise) => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ExercisePage(exercise: exercise)),
    );

/// Verlauf einer Kraftübung: Bestgewicht, geschätztes Maximum und Volumen je Trainingstag.
class ExercisePage extends StatelessWidget {
  const ExercisePage({super.key, required this.exercise});
  final String exercise;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return Scaffold(
      appBar: AppBar(title: Text(exercise)),
      body: StreamBuilder<List<SportSet>>(
        stream: repo.watchSets(),
        builder: (context, snap) {
          final st = exerciseStats(snap.data ?? const <SportSet>[], exercise);
          if (st.days.isEmpty) return const EmptyNote('Zu dieser Übung gibt es noch keine Sätze.');
          final shown = st.days.reversed.toList();
          return ListView(padding: const EdgeInsets.all(12), children: [
            SectionCard(
              title: 'Bestwerte',
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Bestgewicht: ${fmtNum(st.bestKg, digits: 2)} kg'
                    '${st.bestKgDate == null ? '' : ' (${dateFmt.format(DateTime.parse(st.bestKgDate!))})'}'),
                Text('Geschätztes Maximum: ${fmtNum(st.bestE1rm, digits: 1)} kg'),
                Text('Trainingstage: ${st.days.length}'),
                const SizedBox(height: 4),
                Text('Geschätztes Maximum = Gewicht × (1 + Wiederholungen ÷ 30); ein Schätzwert, kein Test.',
                    style: TextStyle(color: AppColors.textDim, fontSize: 12)),
              ]),
            ),
            const SizedBox(height: 12),
            SectionCard(
              title: 'Verlauf des geschätzten Maximums',
              child: SizedBox(
                height: 150,
                child: CustomPaint(
                  size: const Size(double.infinity, 150),
                  painter: _LinePainter([for (final d in st.days) d.e1rm], AppColors.petrol, AppColors.textDim),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SectionCard(
              title: 'Trainingstage',
              child: Column(children: [
                for (final d in shown)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(dateFmt.format(DateTime.parse(d.date))),
                    subtitle: Text('${d.sets} Sätze · Volumen ${fmtNum(d.volume, digits: 0)} kg'),
                    trailing: Text('${fmtNum(d.bestKg, digits: 2)} kg · ≈ ${fmtNum(d.e1rm, digits: 1)} kg',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    onTap: () => openKraftDay(context, d.date),
                  ),
              ]),
            ),
          ]);
        },
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.values, this.color, this.dim);
  final List<double> values;
  final Color color, dim;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final lo = values.reduce((a, b) => a < b ? a : b);
    final hi = values.reduce((a, b) => a > b ? a : b);
    final span = hi - lo < 1 ? 1.0 : hi - lo;
    const pad = 8.0;
    Offset at(int i) {
      final x = values.length == 1 ? size.width / 2 : pad + (size.width - 2 * pad) * i / (values.length - 1);
      final y = size.height - pad - (size.height - 2 * pad) * (values[i] - lo) / span;
      return Offset(x, y);
    }

    final axis = Paint()
      ..color = dim.withValues(alpha: 0.4)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, size.height - 1), Offset(size.width, size.height - 1), axis);
    final line = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas.drawPath(path, line);
    final dot = Paint()..color = color;
    for (var i = 0; i < values.length; i++) {
      canvas.drawCircle(at(i), 3, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) => old.values != values || old.color != color;
}
