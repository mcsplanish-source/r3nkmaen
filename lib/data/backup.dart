import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sql;

import 'db.dart';
import 'security.dart';

/// Sicherungen der Datenbank: täglich automatisch, vor jeder Übernahme,
/// auf Knopfdruck, als Datei für den USB-Stick, und Wiederherstellen.
class BackupService {
  BackupService(this.db, this.dbFile, {this.keyProvider});

  final AppDatabase db;
  final File dbFile;

  /// Liefert den aktuellen Datenbankschlüssel (null = Datenbank unverschlüsselt).
  final Uint8List? Function()? keyProvider;
  Uint8List? get _key => keyProvider?.call();

  static const keepCount = 30;

  Directory get dir => Directory(p.join(dbFile.parent.path, 'sicherungen'));

  static String _stamp(DateTime t) =>
      '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}_'
      '${t.hour.toString().padLeft(2, '0')}${t.minute.toString().padLeft(2, '0')}${t.second.toString().padLeft(2, '0')}';

  /// Legt eine Sicherung an. [reason] steht im Dateinamen
  /// (z. B. „auto“, „manuell“, „vor-uebernahme“).
  Future<File> create(String reason) async {
    await dir.create(recursive: true);
    final path = p.join(dir.path, 'sicherung_${_stamp(DateTime.now())}_$reason.sqlite');
    await db.copyTo(path);
    await prune();
    return File(path);
  }

  /// Täglich einmal automatisch sichern.
  Future<File?> autoDaily() async {
    final today = _stamp(DateTime.now()).substring(0, 10);
    final existing = await list();
    final hasToday = existing.any((f) => p.basename(f.path).startsWith('sicherung_$today'));
    return hasToday ? null : create('auto');
  }

  /// Alle Sicherungen, neueste zuerst.
  Future<List<File>> list() async {
    if (!await dir.exists()) return [];
    final files = await dir
        .list()
        .where((e) => e is File && e.path.endsWith('.sqlite'))
        .cast<File>()
        .toList();
    files.sort((a, b) => p.basename(b.path).compareTo(p.basename(a.path)));
    return files;
  }

  Future<void> prune() async {
    final all = await list();
    for (final f in all.skip(keepCount)) {
      await f.delete();
    }
  }

  /// Prüft, ob die Datei eine Sicherung dieses Programms ist
  /// (mit [key]; null = unverschlüsselte Datei).
  static bool isValidBackup(String path, {Uint8List? key}) {
    try {
      final d = sql.sqlite3.open(path, mode: sql.OpenMode.readOnly);
      try {
        if (key != null) d.execute(Security.keyPragma(key));
        final res = d.select(
            "SELECT name FROM sqlite_master WHERE type='table' AND name IN ('app_settings','choices','tasks','local_meta')");
        return res.length == 4;
      } finally {
        d.close();
      }
    } catch (_) {
      return false;
    }
  }

  /// Passt die Sicherung zum aktuellen Schutz (gleicher Schlüssel oder beide unverschlüsselt)?
  /// Wenn nicht, braucht man für sie den Wiederherstellungsschlüssel.
  bool needsRecoveryKey(String path) =>
      !isValidBackup(path, key: _key) && !isValidBackup(path);

  File get _pendingFile => File('${dbFile.path}.wiederherstellen');

  /// Merkt eine Sicherung zur Wiederherstellung vor. Sie wird beim nächsten
  /// Programmstart eingespielt, vorher wird der aktuelle Stand gesichert.
  /// Stammt die Sicherung von einem anderen Schlüssel (z. B. anderes Gerät), gibt man
  /// deren Wiederherstellungsschlüssel als [backupKey] an; sie wird dann auf den
  /// aktuellen Schutz umgestellt.
  Future<bool> stageRestore(String path, {Uint8List? backupKey}) async {
    final cur = _key;
    Uint8List? use;
    if (isValidBackup(path, key: cur)) {
      use = cur;
    } else if (isValidBackup(path)) {
      use = null;
    } else if (backupKey != null && isValidBackup(path, key: backupKey)) {
      use = backupKey;
    } else {
      return false;
    }
    await File(path).copy(_pendingFile.path);
    final same = (use == null && cur == null) || (use != null && cur != null && Security.sameBytes(use, cur));
    if (!same) {
      try {
        Security.rekeyFile(_pendingFile.path, from: use, to: cur);
      } catch (_) {
        await _pendingFile.delete();
        return false;
      }
    }
    return true;
  }

  /// Schemaversion der Datenbankdatei (PRAGMA user_version) oder null, wenn die Datei fehlt
  /// oder mit [key] nicht lesbar ist.
  static int? schemaOf(File dbFile, {Uint8List? key}) {
    if (!dbFile.existsSync()) return null;
    sql.Database? d;
    try {
      d = sql.sqlite3.open(dbFile.path);
      if (key != null) d.execute(Security.keyPragma(key));
      return d.select('PRAGMA user_version').first.values.first as int;
    } catch (_) {
      return null;
    } finally {
      d?.close();
    }
  }

  /// Beim Start VOR dem Öffnen der Datenbank aufrufen: Hat die Datei eine ältere
  /// Schemaversion als [target], wird sie zuerst vollständig gesichert
  /// („sicherung_…_vor-update-schema-10.sqlite“). Ohne gültige Sicherung kein Update:
  /// dann wird eine [StateError] geworfen und die Datenbank bleibt unverändert.
  /// Liefert die Sicherung oder null, wenn kein Update ansteht.
  static Future<File?> beforeSchemaUpgrade(File dbFile, {Uint8List? key, required int target}) async {
    // Nach einem Abbruch beim Einrichten des Schutzes kann die Datei noch unverschlüsselt sein.
    Uint8List? use = key;
    var from = schemaOf(dbFile, key: key);
    if (from == null && key != null) {
      from = schemaOf(dbFile);
      use = null;
    }
    if (from == null || from == 0 || from >= target) return null;
    final dir = Directory(p.join(dbFile.parent.path, 'sicherungen'));
    final path = p.join(dir.path, 'sicherung_${_stamp(DateTime.now())}_vor-update-schema-$from.sqlite');
    sql.Database? d;
    try {
      await dir.create(recursive: true);
      d = sql.sqlite3.open(dbFile.path);
      if (use != null) d.execute(Security.keyPragma(use));
      d.execute('VACUUM INTO ?', [path]);
    } catch (e) {
      throw StateError('Die Sicherung vor dem Datenbank-Update ist fehlgeschlagen ($e). '
          'Das Update wurde nicht ausgeführt, Ihre Daten sind unverändert.');
    } finally {
      d?.close();
    }
    if (!isValidBackup(path, key: use) || schemaOf(File(path), key: use) != from) {
      throw StateError('Die Sicherung vor dem Datenbank-Update ließ sich nicht prüfen. '
          'Das Update wurde nicht ausgeführt, Ihre Daten sind unverändert.');
    }
    return File(path);
  }

  /// Beim Start VOR dem Öffnen der Datenbank aufrufen.
  static Future<bool> applyPendingRestore(File dbFile) async {
    final pending = File('${dbFile.path}.wiederherstellen');
    if (!await pending.exists()) return false;
    if (await dbFile.exists()) {
      final dir = Directory(p.join(dbFile.parent.path, 'sicherungen'));
      await dir.create(recursive: true);
      await dbFile.copy(p.join(dir.path, 'sicherung_${_stamp(DateTime.now())}_vor-wiederherstellung.sqlite'));
      await dbFile.delete();
    }
    for (final ext in ['-wal', '-shm']) {
      final f = File('${dbFile.path}$ext');
      if (await f.exists()) await f.delete();
    }
    await pending.rename(dbFile.path);
    return true;
  }
}
