// ignore_for_file: prefer_initializing_formals
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:path/path.dart' as p;

import 'db.dart';
import 'security.dart';
import 'vault.dart';

/// Passwortschutz: Zustand der Sperre, Hauptschlüssel, Einstellungen.
///
/// Die Datei `schutz.json` neben der Datenbank enthält den passwortgeschützten
/// Hauptschlüssel und die Sperr-Einstellungen. Existiert sie nicht, ist das Programm
/// ungeschützt (wie bisher).
class Protection extends ChangeNotifier {
  Protection({required this.dir, Map<String, Object?>? file, KeyVault? vault, bool? phone})
      : _file = file,
        vault = vault ?? const NoVault(),
        phone = phone ?? Platform.isAndroid;

  final Directory dir;
  final KeyVault vault;
  final bool phone;

  Map<String, Object?>? _file;
  Uint8List? _master;
  bool _locked = false;
  DateTime? _away;

  static File fileIn(Directory dir) => File(p.join(dir.path, 'schutz.json'));

  static Future<Protection> load(Directory dir, {KeyVault? vault, bool? phone}) async {
    final f = fileIn(dir);
    Map<String, Object?>? m;
    if (await f.exists()) {
      try {
        m = (jsonDecode(await f.readAsString()) as Map).cast<String, Object?>();
      } catch (_) {
        m = null;
      }
    }
    return Protection(dir: dir, file: m, vault: vault, phone: phone);
  }

  /// Ist ein Passwort eingerichtet?
  bool get enabled => _file != null;

  /// Hauptschlüssel, solange entsperrt (sonst null).
  Uint8List? get masterKey => _master;

  /// Liegt der Schlüssel im Speicher? Beim Start ist das Programm gesperrt.
  bool get unlocked => _master != null;

  bool get locked => _locked;

  /// Minuten im Hintergrund bis zur Sperre (0 = sofort).
  int get lockMinutes => (_file?['lockMinutes'] as int?) ?? (phone ? 2 : 15);

  bool get bioEnabled => (_file?['bio'] as bool?) ?? false;

  static const lockChoices = [0, 1, 2, 5, 15, 30, 60];

  Future<void> _write(Map<String, Object?> m) async {
    final f = fileIn(dir);
    final tmp = File('${f.path}.neu');
    await tmp.writeAsString(jsonEncode(m), flush: true);
    await tmp.rename(f.path);
    _file = m;
  }

  // ------------------------------------------------------------- Entsperren

  Future<bool> unlockWithPassword(String password) async {
    final f = _file;
    if (f == null) return true;
    final k = await Security.unwrap(f, password);
    if (k == null) return false;
    _master = k;
    _locked = false;
    notifyListeners();
    return true;
  }

  /// Entsperren mit dem Wiederherstellungsschlüssel. [dbFile] dient beim Start der
  /// Prüfung gegen die Datenbank; bei schon entsperrtem Programm wird verglichen.
  bool unlockWithRecovery(String text, {File? dbFile}) {
    final k = Security.parseRecovery(text);
    if (k == null) return false;
    final ok = _master != null
        ? Security.sameBytes(k, _master!)
        : (dbFile != null && Security.canOpen(dbFile.path, k));
    if (!ok) return false;
    _master = k;
    _locked = false;
    notifyListeners();
    return true;
  }

  Future<bool> unlockWithBiometrics() async {
    if (!bioEnabled || !phone) return false;
    final k = await vault.authenticateAndRead();
    if (k == null) return false;
    _master = k;
    _locked = false;
    notifyListeners();
    return true;
  }

  /// Neues Passwort nach dem Entsperren mit dem Wiederherstellungsschlüssel.
  Future<void> setNewPassword(String password) async {
    final k = _master!;
    await _write(await Security.wrap(k, password, keep: _keep()));
    notifyListeners();
  }

  Map<String, Object?> _keep() => {
        'lockMinutes': _file?['lockMinutes'],
        'bio': _file?['bio'] ?? false,
      }..removeWhere((k, v) => v == null);

  // ------------------------------------------------------------- Einrichten

  /// Schützt die Datenbank. Liefert den Wiederherstellungsschlüssel.
  /// Vorher sollte eine Sicherung angelegt werden.
  Future<String> enable(AppDatabase db, String password) async {
    final master = Security.randomBytes(32);
    // Erst die Schlüsseldatei schreiben, dann verschlüsseln: bricht es dazwischen ab,
    // erkennt der Start die noch offene Datenbank und verschlüsselt sie.
    await _write(await Security.wrap(master, password, keep: _keep()));
    await db.rekey(master);
    _master = master;
    _locked = false;
    notifyListeners();
    return Security.recoveryText(master);
  }

  /// Hebt den Schutz auf (nur mit Passwort).
  Future<bool> disable(AppDatabase db, String password) async {
    final f = _file;
    if (f == null) return true;
    if (await Security.unwrap(f, password) == null) return false;
    await db.rekey(null);
    final file = fileIn(dir);
    if (await file.exists()) await file.delete();
    await vault.delete();
    _file = null;
    _master = null;
    _locked = false;
    notifyListeners();
    return true;
  }

  Future<bool> changePassword(String oldPassword, String newPassword) async {
    final f = _file;
    if (f == null) return false;
    final k = await Security.unwrap(f, oldPassword);
    if (k == null) return false;
    await _write(await Security.wrap(k, newPassword, keep: _keep()));
    notifyListeners();
    return true;
  }

  Future<void> setLockMinutes(int minutes) async {
    if (_file == null) return;
    await _write({..._file!, 'lockMinutes': minutes});
    notifyListeners();
  }

  /// Fingerabdruck ein-/ausschalten (nur Handy, nur entsperrt).
  Future<bool> setBiometrics(bool on) async {
    if (_file == null || _master == null) return false;
    if (on) {
      if (!await vault.available()) return false;
      await vault.save(_master!);
    } else {
      await vault.delete();
    }
    await _write({..._file!, 'bio': on});
    notifyListeners();
    return true;
  }

  // ------------------------------------------------------------- Sperren

  void lock() {
    if (!enabled || _locked) return;
    _locked = true;
    notifyListeners();
  }

  /// Vom Betriebssystem gemeldete Zustände der App (Vordergrund/Hintergrund).
  void lifecycle(AppLifecycleState s, {DateTime? now}) {
    if (!enabled) return;
    final t = now ?? DateTime.now();
    if (s == AppLifecycleState.hidden || s == AppLifecycleState.paused) {
      _away ??= t;
    } else if (s == AppLifecycleState.resumed) {
      final away = _away;
      _away = null;
      if (away != null && t.difference(away).inMinutes >= lockMinutes) lock();
    }
  }
}
