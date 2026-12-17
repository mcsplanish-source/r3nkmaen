import 'dart:io';

import 'package:flutter/services.dart';

import '../logic/erinnerung.dart';

/// Verbindung zum Android-Teil: Erinnerungen (Benachrichtigungen) und Handy-Widget.
/// Am PC und in Tests macht die Verbindung nichts.
class PhoneBridge {
  const PhoneBridge();

  static const _channel = MethodChannel('de.eigeneapp.eigene_app/phone');

  /// Gibt es Erinnerungen und Widget auf diesem Gerät?
  bool get available => Platform.isAndroid;

  /// Gibt es Erinnerungen als Fenster in der laufenden App (Windows)?
  bool get desktop => Platform.isWindows;

  Future<T?> _call<T>(String method, [Object? args]) async {
    if (!available) return null;
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// Darf die App Benachrichtigungen zeigen?
  Future<bool> notificationsAllowed() async => await _call<bool>('allowed') ?? false;

  /// Fragt (ab Android 13) nach der Erlaubnis; Ergebnis: erlaubt oder nicht.
  Future<bool> requestNotifications() async => await _call<bool>('request') ?? false;

  /// Übergibt die Erinnerungen und die Widget-Zeilen (je Tag); `null` löscht die jeweilige Seite.
  /// `overview` ist das zweite Widget („Übersicht“); `null` löscht seine Texte.
  /// `format` (Schriftgröße, Hintergrund) gilt für beide Widgets.
  /// `privat`: Inhalt der Erinnerungen auf dem gesperrten Bildschirm verbergen.
  Future<void> sync({
    List<Erinnerung>? reminders,
    Map<String, List<String>>? widget,
    Map<String, Object?>? overview,
    Map<String, String>? format,
    bool privat = false,
  }) =>
      _call<void>('sync', {
        'reminders': [for (final r in reminders ?? const <Erinnerung>[]) r.toMap()],
        'an': reminders != null,
        'privat': privat,
        'widget': widget,
        'overview': overview,
        'format': format,
      });

  /// Welcher Schnellknopf des Übersichts-Widgets hat die App geöffnet? (`termin`, `aufgabe`, `buchung`)
  /// Der Wert wird dabei gelöscht, ein zweiter Abruf liefert `null`.
  Future<String?> takeTarget() => _call<String>('takeTarget');

  /// Zeigt in wenigen Sekunden eine Test-Erinnerung.
  Future<void> test() => _call<void>('test');
}
