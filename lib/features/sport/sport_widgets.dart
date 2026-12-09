import 'package:material_ui/material_ui.dart';

import '../../ui/theme.dart';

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
                await delete();
                if (c.mounted) Navigator.pop(c);
              },
              child: const Text('Löschen'),
            ),
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Abbrechen')),
          FilledButton(
            onPressed: () async {
              final err = await save();
              if (!c.mounted) return;
              if (err != null) {
                ScaffoldMessenger.of(c)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(SnackBar(content: Text(err)));
              } else {
                Navigator.pop(c);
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
