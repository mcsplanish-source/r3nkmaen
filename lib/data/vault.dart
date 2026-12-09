import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

import 'security.dart';

/// Hält den Hauptschlüssel für das Entsperren per Fingerabdruck bereit.
abstract class KeyVault {
  /// Gibt es auf diesem Gerät Fingerabdruck/Gesichtserkennung und ist die Funktion nutzbar?
  Future<bool> available();
  Future<void> save(Uint8List key);

  /// Fragt Fingerabdruck ab und liefert bei Erfolg den Schlüssel, sonst null.
  Future<Uint8List?> authenticateAndRead();
  Future<void> delete();
}

/// Kein Fingerabdruck (PC, Tests).
class NoVault implements KeyVault {
  const NoVault();
  @override
  Future<bool> available() async => false;
  @override
  Future<void> save(Uint8List key) async {}
  @override
  Future<Uint8List?> authenticateAndRead() async => null;
  @override
  Future<void> delete() async {}
}

/// Android: Schlüssel im Android-Tresor, Freigabe nach Fingerabdruck.
class DeviceVault implements KeyVault {
  DeviceVault();
  static const _name = 'hauptschluessel';
  final _auth = LocalAuthentication();
  final _store = const FlutterSecureStorage();

  @override
  Future<bool> available() async {
    if (!Platform.isAndroid) return false;
    try {
      if (!await _auth.isDeviceSupported()) return false;
      final types = await _auth.getAvailableBiometrics();
      return types.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> save(Uint8List key) => _store.write(key: _name, value: Security.hex(key));

  @override
  Future<Uint8List?> authenticateAndRead() async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: 'R3nkMän entsperren',
        biometricOnly: true,
      );
      if (!ok) return null;
      final v = await _store.read(key: _name);
      return v == null ? null : Security.fromHex(v);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> delete() async {
    try {
      await _store.delete(key: _name);
    } catch (_) {}
  }
}
