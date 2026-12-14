/// Erinnerung für einen einzelnen Termin oder eine einzelne Aufgabe.
///
/// Gespeichert als kurzer Text in der Spalte `reminder`:
/// `null` = Standard laut Einstellungen, `aus` = keine Erinnerung,
/// `v:<Minuten>` = so viele Minuten vor dem Beginn (nur Termine mit Uhrzeit),
/// `t:<Tage>:<Minute>` = so viele Tage vorher (0 = am Tag selbst) zur Uhrzeit (Minuten ab Mitternacht).
sealed class ErinnerungWahl {
  const ErinnerungWahl();

  /// Wählbare Vorläufe vor dem Beginn in Minuten.
  static const vorlaufMinuten = [0, 5, 10, 15, 30, 60, 120, 180, 1440, 2880];

  /// Wählbare Tage vorher.
  static const vorlaufTage = [0, 1, 2, 3, 7];

  /// Uhrzeit, die für „Tage vorher“ zunächst vorgeschlagen wird (8:00).
  static const standardMinute = 8 * 60;

  static const standard = ErinnerungStandard();
  static const aus = ErinnerungAus();

  /// Liest den gespeicherten Text; Unbekanntes oder Kaputtes gilt als Standard.
  static ErinnerungWahl parse(String? s) {
    if (s == null || s.isEmpty) return standard;
    if (s == 'aus') return aus;
    final p = s.split(':');
    if (p.length == 2 && p[0] == 'v') {
      final m = int.tryParse(p[1]);
      if (m != null && m >= 0 && m <= 60 * 24 * 60) return ErinnerungVorher(m);
    }
    if (p.length == 3 && p[0] == 't') {
      final d = int.tryParse(p[1]), m = int.tryParse(p[2]);
      if (d != null && m != null && d >= 0 && d <= 60 && m >= 0 && m < 24 * 60) return ErinnerungTage(d, m);
    }
    return standard;
  }

  /// Text zum Speichern; Standard ist `null`.
  String? get encoded;

  /// Der Zeitpunkt der Erinnerung für einen Termin, der um [start] beginnt;
  /// `null` bei Standard und bei „aus“. Bei ganztägigen Terminen zählt „Minuten vorher“ ab 0:00 Uhr.
  DateTime? zeit(DateTime start, {required bool ganztaegig});

  /// Kurzer Text für Anzeige und Listen, zum Beispiel „15 Min. vorher“.
  String get kurz;
}

class ErinnerungStandard extends ErinnerungWahl {
  const ErinnerungStandard();
  @override
  String? get encoded => null;
  @override
  DateTime? zeit(DateTime start, {required bool ganztaegig}) => null;
  @override
  String get kurz => 'Standard';
  @override
  bool operator ==(Object other) => other is ErinnerungStandard;
  @override
  int get hashCode => 1;
}

class ErinnerungAus extends ErinnerungWahl {
  const ErinnerungAus();
  @override
  String? get encoded => 'aus';
  @override
  DateTime? zeit(DateTime start, {required bool ganztaegig}) => null;
  @override
  String get kurz => 'Keine';
  @override
  bool operator ==(Object other) => other is ErinnerungAus;
  @override
  int get hashCode => 2;
}

/// Eine bestimmte Zahl Minuten vor dem Beginn.
class ErinnerungVorher extends ErinnerungWahl {
  const ErinnerungVorher(this.minuten);
  final int minuten;
  @override
  String? get encoded => 'v:$minuten';
  @override
  DateTime? zeit(DateTime start, {required bool ganztaegig}) {
    final b = ganztaegig ? DateTime(start.year, start.month, start.day) : start;
    return b.subtract(Duration(minutes: minuten));
  }

  @override
  String get kurz => minuten == 0 ? 'Zum Beginn' : 'Vorlauf ${minutenText(minuten)}';
  @override
  bool operator ==(Object other) => other is ErinnerungVorher && other.minuten == minuten;
  @override
  int get hashCode => Object.hash(3, minuten);
}

/// Einen oder mehrere Tage vorher (0 = am Tag selbst) zu einer festen Uhrzeit.
class ErinnerungTage extends ErinnerungWahl {
  const ErinnerungTage(this.tage, this.minute);
  final int tage;
  final int minute;
  @override
  String? get encoded => 't:$tage:$minute';
  @override
  DateTime? zeit(DateTime start, {required bool ganztaegig}) =>
      DateTime(start.year, start.month, start.day - tage, minute ~/ 60, minute % 60);

  @override
  String get kurz => '${tage == 0 ? 'Am Tag' : tage == 1 ? '1 Tag vorher' : '$tage Tage vorher'} um ${uhrzeit(minute)}';
  @override
  bool operator ==(Object other) => other is ErinnerungTage && other.tage == tage && other.minute == minute;
  @override
  int get hashCode => Object.hash(4, tage, minute);
}

/// „15 Min.“, „2 Std.“, „1 Tag“.
String minutenText(int m) {
  if (m % 1440 == 0) return m == 1440 ? '1 Tag' : '${m ~/ 1440} Tage';
  if (m % 60 == 0) return '${m ~/ 60} Std.';
  return '$m Min.';
}

String uhrzeit(int minute) =>
    '${(minute ~/ 60).toString().padLeft(2, '0')}:${(minute % 60).toString().padLeft(2, '0')}';
