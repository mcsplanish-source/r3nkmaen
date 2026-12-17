import 'package:material_ui/material_ui.dart';

import '../../ui/theme.dart';
import '../../ui/widgets.dart';
import '../../ui/rueckgaengig.dart';

/// Textfeld mit Vorschlägen aus bisherigen Einträgen (freie Eingabe bleibt möglich).
class SuggestField extends StatefulWidget {
  const SuggestField({super.key, required this.controller, required this.label, required this.options, this.onPicked});
  final TextEditingController controller;
  final String label;
  final List<String> options;
  final ValueChanged<String>? onPicked;

  @override
  State<SuggestField> createState() => _SuggestFieldState();
}

class _SuggestFieldState extends State<SuggestField> {
  final focus = FocusNode();

  @override
  void dispose() {
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<String>(
      textEditingController: widget.controller,
      focusNode: focus,
      optionsBuilder: (v) {
        final q = v.text.trim().toLowerCase();
        final all = widget.options;
        if (q.isEmpty) return all.take(8);
        return all.where((o) => o.toLowerCase().contains(q) && o.toLowerCase() != q).take(8);
      },
      onSelected: (v) => widget.onPicked?.call(v),
      fieldViewBuilder: (context, c, f, onSubmit) => TextField(
        controller: c,
        focusNode: f,
        style: inputTextStyle,
        decoration: InputDecoration(labelText: widget.label),
      ),
      optionsViewBuilder: (context, onSelected, options) => Align(
        alignment: Alignment.topLeft,
        child: Material(
          elevation: 4,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 220, maxWidth: 400),
            child: ListView(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              children: [
                for (final o in options)
                  ListTile(dense: true, title: Text(o), onTap: () => onSelected(o)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Formular als Dialog. [save] liefert eine Fehlermeldung oder null bei Erfolg.
Future<void> showForm(
  BuildContext context,
  String title,
  Widget Function(StateSetter setS) body, {
  required Future<String?> Function() save,
  Future<void> Function()? delete,
  VoidCallback? onCopy,
  String? rueckgaengig,
}) {
  return showDialog<void>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setS) => AlertDialog(
        title: Text(title),
        content: SizedBox(width: 460, child: SingleChildScrollView(child: body(setS))),
        actions: [
          if (delete != null)
            TextButton(
              onPressed: () async {
                if (!await confirmDelete(c, 'Diesen Eintrag')) return;
                if (c.mounted) await mitRueckgaengig(c, 'Eintrag gelöscht.', delete);
                if (c.mounted) Navigator.pop(c);
              },
              child: const Text('Löschen'),
            ),
          if (onCopy != null)
            TextButton(
              onPressed: () {
                Navigator.pop(c);
                onCopy();
              },
              child: const Text('Kopieren'),
            ),
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
          FilledButton(
            onPressed: () async {
              final punkt = rueckgaengig == null ? null : await RueckgaengigPunkt.setzen(c);
              final err = await save();
              if (!c.mounted) return;
              if (err != null) {
                ScaffoldMessenger.of(c)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(err)));
              } else {
                Navigator.pop(c);
                await punkt?.anbieten(rueckgaengig!);
              }
            },
            child: const Text('Speichern'),
          ),
        ],
      ),
    ),
  );
}

/// Häufigste Werte zuerst, ohne Leerwerte.
List<String> topValues(Iterable<String?> values) {
  final n = <String, int>{};
  for (final v in values) {
    final t = v?.trim() ?? '';
    if (t.isNotEmpty) n[t] = (n[t] ?? 0) + 1;
  }
  final k = n.keys.toList()..sort((a, b) => n[b]!.compareTo(n[a]!));
  return k;
}

/// Zustand einer Einheit: Geplante und ausgefallene Einheiten zählen in keiner Statistik.
const zustandNamen = {'erledigt': 'Erledigt', 'geplant': 'Geplant', 'ausgefallen': 'Ausgefallen'};

class ZustandWahl extends StatelessWidget {
  const ZustandWahl({super.key, required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: 8, children: [
        for (final e in zustandNamen.entries)
          ChoiceChip(label: Text(e.value), selected: value == e.key, onSelected: (_) => onChanged(e.key)),
      ]),
      if (value != 'erledigt')
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            value == 'geplant'
                ? 'Geplant: zählt nicht in Statistik, Bestzeiten und Auswertung. Nach der Einheit auf „Erledigt“ stellen und die tatsächlichen Werte eintragen.'
                : 'Ausgefallen: bleibt zur Nachvollziehbarkeit sichtbar, zählt aber nie.',
            style: const TextStyle(fontSize: 12),
          ),
        ),
    ]);
  }
}

/// Kleines Kennzeichen „GEPLANT“ oder „AUSGEFALLEN“ in den Listen.
class ZustandMarke extends StatelessWidget {
  const ZustandMarke(this.state, {super.key});
  final String state;

  @override
  Widget build(BuildContext context) {
    if (state == 'erledigt') return const SizedBox.shrink();
    final geplant = state == 'geplant';
    final c = geplant ? AppColors.petrol : Colors.grey.shade700;
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(border: Border.all(color: c), borderRadius: BorderRadius.circular(4)),
      child: Text(geplant ? 'GEPLANT' : 'AUSGEFALLEN', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: c)),
    );
  }
}

/// Zwei Knöpfe unten rechts: „Einheit planen“ (klein) und die normale Eingabe.
class PlanFabs extends StatelessWidget {
  const PlanFabs({super.key, required this.label, required this.onAdd, required this.onPlan});
  final String label;
  final VoidCallback onAdd;
  final VoidCallback onPlan;

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
      FloatingActionButton.extended(
        heroTag: null,
        onPressed: onPlan,
        icon: const Icon(Icons.event_available),
        label: const Text('Planen'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.petrol,
      ),
      const SizedBox(height: 10),
      FloatingActionButton.extended(
        heroTag: null,
        onPressed: onAdd,
        icon: const Icon(Icons.add),
        label: Text(label),
        backgroundColor: AppColors.petrol,
        foregroundColor: Colors.white,
      ),
    ]);
  }
}
