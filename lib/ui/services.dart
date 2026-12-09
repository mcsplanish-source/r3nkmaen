import 'package:material_ui/material_ui.dart';

import '../data/backup.dart';
import '../data/repo.dart';
import '../data/sync.dart';
import '../data/protection.dart';
import 'theme.dart';

/// Stellt Datenbank-Zugriff und Sicherung allen Bildschirmen bereit.
class Services extends InheritedWidget {
  const Services({
    super.key,
    required this.repo,
    required this.backup,
    this.portable = false,
    this.theme,
    this.protection,
    required super.child,
  });

  /// true = Daten liegen neben dem Programm (portable Version).
  final bool portable;

  final Repo repo;

  /// Farbschema (nur in der laufenden App vorhanden).
  final ThemeController? theme;

  /// Passwortschutz (nur in der laufenden App vorhanden).
  final Protection? protection;
  final BackupService backup;

  /// Abgleich zwischen Geräten.
  SyncService get sync => SyncService(repo);

  static Services of(BuildContext context) {
    final s = context.dependOnInheritedWidgetOfExactType<Services>();
    assert(s != null, 'Services fehlt im Widget-Baum');
    return s!;
  }

  @override
  bool updateShouldNotify(Services old) =>
      repo != old.repo || backup != old.backup || theme != old.theme;
}
