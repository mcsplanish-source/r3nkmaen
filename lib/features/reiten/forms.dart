import 'package:material_ui/material_ui.dart';

import '../../data/db.dart';
import '../../ui/services.dart';
import '../../ui/figuren.dart';
import '../../ui/theme.dart';
import '../../ui/widgets.dart';

/// Auswahlfeld aus einer Auswahlliste; der aktuelle Wert bleibt auch dann
/// sichtbar, wenn er nicht mehr in der Liste steht.
const _newKey = '\u0000neu';

Future<String?> _askNewName(BuildContext context, String label) async {
  final c = TextEditingController();
  final r = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Neu: $label'),
      content: TextField(controller: c, autofocus: true, decoration: const InputDecoration(labelText: 'Name'), onSubmitted: (v) => Navigator.pop(ctx, v)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Abbrechen')),
        FilledButton(onPressed: () => Navigator.pop(ctx, c.text), child: const Text('Anlegen')),
      ],
    ),
  );
  c.dispose();
  final t = r?.trim();
  return (t == null || t.isEmpty) ? null : t;
}

class ChoiceField extends StatelessWidget {
  const ChoiceField({
    super.key,
    required this.label,
    required this.listKey,
    required this.value,
    required this.onChanged,
    this.allowEmpty = true,
  });
  final String label;
  final String listKey;
  final String? value;
  final ValueChanged<String?> onChanged;
  final bool allowEmpty;

  @override
  Widget build(BuildContext context) {
    final repo = Services.of(context).repo;
    return StreamBuilder<List<Choice>>(
      stream: repo.watchChoices(listKey, withHidden: false),
      builder: (context, snap) {
        final labels = [for (final c in snap.data ?? const <Choice>[]) c.label];
        if (value != null && value!.isNotEmpty && !labels.contains(value)) labels.add(value!);
        return DropdownButtonFormField<String>(
          initialValue: (value != null && labels.contains(value)) ? value : null,
          isExpanded: true,
          decoration: InputDecoration(labelText: label),
          items: [
            if (allowEmpty) const DropdownMenuItem<String>(value: '', child: Text('–')),
            for (final l in labels) DropdownMenuItem(value: l, child: Text(l)),
            const DropdownMenuItem<String>(value: _newKey, child: Text('＋ Neu anlegen …')),
          ],
          onChanged: (v) async {
            if (v == _newKey) {
              final name = await _askNewName(context, label);
              if (name == null) return;
              await repo.addChoice(listKey, name);
              onChanged(name);
              return;
            }
            onChanged(v == null || v.isEmpty ? null : v);
          },
        );
      },
    );
  }
}

/// Datumsfeld mit Auswahldialog.
class DateField extends StatelessWidget {
  const DateField({super.key, required this.label, required this.value, required this.onChanged, this.firstYear = 2000, this.startDate});
  final String label;
  /// Frühestes wählbares Jahr (Geburtsdaten brauchen weiter zurück).
  final int firstYear;
  /// Vorgabe, wenn noch kein Datum gesetzt ist (sonst heute).
  final DateTime? startDate;
  final String? value; // JJJJ-MM-TT
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final d = parseIso(value);
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.event),
            label: Align(
              alignment: Alignment.centerLeft,
              child: Text(d == null ? label : '$label: ${dateFmt.format(d)}'),
            ),
            onPressed: () async {
              final p = await showDatePicker(
                context: context,
                initialDate: d ?? startDate ?? DateTime.now(),
                firstDate: DateTime(firstYear),
                lastDate: DateTime(2060),
              );
              if (p != null) onChanged(isoDate(p));
            },
          ),
        ),
        if (d != null)
          IconButton(
              tooltip: 'Datum entfernen',
              icon: const Icon(Icons.clear),
              onPressed: () => onChanged(null)),
      ],
    );
  }
}

/// Bewertung 1 bis 5 als Sterne; erneutes Tippen auf den gleichen Stern löscht.
class StarsRow extends StatelessWidget {
  const StarsRow({super.key, required this.label, required this.value, required this.onChanged});
  final String label;
  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(width: 150, child: Text(label)),
        for (var i = 1; i <= 5; i++)
          InkWell(
            onTap: () => onChanged(value == i ? null : i),
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: Icon((value ?? 0) >= i ? Icons.star : Icons.star_border,
                  color: AppColors.petrol, size: 26),
            ),
          ),
      ],
    );
  }
}

/// Einfaches Textfeld mit gelbem Eingabestil.
class TextBox extends StatelessWidget {
  const TextBox(this.controller, this.label,
      {super.key, this.lines = 1, this.number = false, this.autofocus = false, this.onChanged});
  final TextEditingController controller;
  final String label;
  final int lines;
  final bool number;
  final bool autofocus;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: autofocus,
      onChanged: onChanged,
      minLines: lines,
      maxLines: lines == 1 ? 1 : lines + 3,
      keyboardType: number
          // „signed“: Am Handy bietet die Zifferntastatur sonst kein Minuszeichen (z. B. für einen Kredit).
          ? const TextInputType.numberWithOptions(decimal: true, signed: true)
          : (lines > 1 ? TextInputType.multiline : TextInputType.text),
      style: inputTextStyle,
      decoration: InputDecoration(labelText: label),
    );
  }
}

String? nullIfEmpty(String s) => s.trim().isEmpty ? null : s.trim();
double? parseNum(String s) => double.tryParse(s.trim().replaceAll(',', '.'));
String fmtNum(num? n, {int digits = 1}) {
  if (n == null) return '';
  final s = n.toStringAsFixed(n == n.roundToDouble() ? 0 : digits);
  return s.replaceAll('.', ',');
}

String fmtEuro(num n) => '${n.toStringAsFixed(2).replaceAll('.', ',')} €';

/// Kleines Hinweisfeld in der Mitte, wenn eine Liste leer ist.
class EmptyNote extends StatelessWidget {
  const EmptyNote(this.text, {super.key, this.figur = Figur.baer});
  final String text;

  /// Welche Figur über dem Hinweis erscheint (Reiten: Pferd, sonst Bär).
  final Figur figur;
  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (AppStil.figurenSichtbar) ...[
              FigurBild(figur, hoehe: 96),
              const SizedBox(height: 12),
            ],
            Text(text, textAlign: TextAlign.center, style: TextStyle(color: AppColors.textDim)),
          ]),
        ),
      );
}
