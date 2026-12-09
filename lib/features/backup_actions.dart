import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import '../ui/services.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

/// Nur auf diesem Gerät gemerkt (nicht im Abgleich): letzte Sicherung in einen Ordner,
/// Erinnerungsabstand und „Später“.
class BackupPrefs {
  static const _kLast = 'backup.letzte';
  static const _kEvery = 'backup.abstandTage';
  static const _kLater = 'backup.spaeter';
  static const defaultDays = 30;

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static Future<DateTime?> last() async {
    final s = (await SharedPreferences.getInstance()).getString(_kLast);
    return s == null ? null : DateTime.tryParse(s);
  }

  static Future<void> setLast(DateTime d) async =>
      (await SharedPreferences.getInstance()).setString(_kLast, d.toIso8601String());

  /// Abstand in Tagen; 0 = keine Erinnerung.
  static Future<int> every() async => (await SharedPreferences.getInstance()).getInt(_kEvery) ?? defaultDays;

  static Future<void> setEvery(int days) async => (await SharedPreferences.getInstance()).setInt(_kEvery, days);

  static Future<void> postpone(DateTime now) async =>
      (await SharedPreferences.getInstance()).setString(_kLater, _iso(now));

  /// Ist eine Erinnerung fällig? Ohne bisherige Sicherung zählt der erste Start nicht sofort
  /// als fällig, sondern erst nach dem Abstand (der Beginn wird dann gemerkt).
  static Future<bool> due(DateTime now) async {
    final days = await every();
    if (days <= 0) return false;
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_kLater) == _iso(now)) return false;
    var ref = await last();
    if (ref == null) {
      final first = prefs.getString('backup.beobachtetSeit');
      if (first == null) {
        await prefs.setString('backup.beobachtetSeit', now.toIso8601String());
        return false;
      }
      ref = DateTime.tryParse(first);
    }
    if (ref == null) return false;
    return now.difference(ref).inDays >= days;
  }
}

const backupIntervals = <(int, String)>[
  (7, 'wöchentlich'),
  (14, 'alle 14 Tage'),
  (30, 'monatlich'),
  (90, 'alle 3 Monate'),
  (0, 'aus'),
];

/// Legt eine Sicherung an und lässt Sie den Ordner oder das Laufwerk wählen
/// (z. B. Festplatte oder USB-Stick). Gibt true zurück, wenn gespeichert wurde.
Future<bool> saveBackupToFolder(BuildContext context, Services s) async {
  final messenger = ScaffoldMessenger.of(context);
  final file = await s.backup.create('ordner');
  final saved = await FilePicker.saveFile(
    fileName: p.basename(file.path),
    bytes: await file.readAsBytes(),
    dialogTitle: 'Sicherung speichern (Ordner, Festplatte oder USB-Stick wählen)',
  );
  if (saved != null) await BackupPrefs.setLast(DateTime.now());
  messenger.showSnackBar(SnackBar(content: Text(saved == null ? 'Nicht gespeichert.' : 'Sicherung gespeichert.')));
  return saved != null;
}

/// Hinweis oben auf der Startseite, wenn die Sicherung länger her ist als eingestellt.
class BackupReminder extends StatefulWidget {
  const BackupReminder({super.key});
  @override
  State<BackupReminder> createState() => _BackupReminderState();
}

class _BackupReminderState extends State<BackupReminder> {
  late Future<bool> due = BackupPrefs.due(DateTime.now());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: due,
      builder: (context, snap) {
        if (snap.data != true) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: SectionCard(
            title: 'Sicherung fällig',
            accent: AppColors.yellowText,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              FutureBuilder<DateTime?>(
                future: BackupPrefs.last(),
                builder: (context, l) => Text(l.data == null
                    ? 'Es wurde noch keine Sicherung in einen Ordner gespeichert.'
                    : 'Die letzte Sicherung in einen Ordner ist vom ${dateFmt.format(l.data!)}.'),
              ),
              const SizedBox(height: 8),
              Wrap(spacing: 8, children: [
                FilledButton.icon(
                  icon: const Icon(Icons.save),
                  label: const Text('Jetzt sichern'),
                  onPressed: () async {
                    final s = Services.of(context);
                    if (await saveBackupToFolder(context, s) && mounted) {
                      setState(() => due = Future.value(false));
                    }
                  },
                ),
                TextButton(
                  onPressed: () async {
                    await BackupPrefs.postpone(DateTime.now());
                    if (mounted) setState(() => due = Future.value(false));
                  },
                  child: const Text('Später'),
                ),
              ]),
            ]),
          ),
        );
      },
    );
  }
}
