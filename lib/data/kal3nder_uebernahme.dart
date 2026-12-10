import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:sqlite3/sqlite3.dart';

import '../logic/kalender/day.dart';
import '../logic/kalender/recurrence.dart';
import '../logic/kalender/termin.dart';
import 'kalender_repo.dart';
import 'repo.dart';

/// Übernahme der Daten aus einer Kal3nder-Sicherung (`.skbak`).
///
/// Die Sicherung enthält die verschlüsselte Datenbank und die Schlüsseldatei
/// (Datenschlüssel, geschützt durch Passwort und Wiederherstellungsschlüssel).
/// Das Passwort wird nur im Speicher benutzt und nirgends gespeichert.

/// Falsches Passwort bzw. falscher Wiederherstellungsschlüssel.
class FalschesGeheimnis implements Exception {
  const FalschesGeheimnis();
}

/// Die Datei ist keine (vollständige) Kal3nder-Sicherung.
class KeineSicherung implements Exception {
  const KeineSicherung(this.meldung);
  final String meldung;
  @override
  String toString() => meldung;
}

class Kal3nderSicherung {
  Kal3nderSicherung(this.keyJson, this.datenbank);

  static final _magic = utf8.encode('SKBAK1\n');

  final Map<String, dynamic> keyJson;
  final Uint8List datenbank;

  /// Liest den Aufbau: Kennung `SKBAK1\n`, 4 Byte Länge der Schlüsseldatei, Schlüsseldatei (JSON), Datenbank.
  static Kal3nderSicherung lesen(Uint8List bytes) {
    if (bytes.length < _magic.length + 4 || !List.generate(_magic.length, (i) => bytes[i] == _magic[i]).every((e) => e)) {
      throw const KeineSicherung('Das ist keine Sicherungsdatei von Kal3nder (.skbak).');
    }
    final len = ByteData.sublistView(bytes, _magic.length, _magic.length + 4).getUint32(0);
    final start = _magic.length + 4;
    if (start + len >= bytes.length) throw const KeineSicherung('Die Sicherungsdatei ist unvollständig.');
    try {
      final json = jsonDecode(utf8.decode(bytes.sublist(start, start + len))) as Map<String, dynamic>;
      return Kal3nderSicherung(json, Uint8List.sublistView(bytes, start + len));
    } catch (_) {
      throw const KeineSicherung('Die Schlüsseldatei in der Sicherung ist nicht lesbar.');
    }
  }

  /// Entschlüsselt den Datenschlüssel mit dem Passwort, oder mit dem Wiederherstellungsschlüssel
  /// ([wiederherstellung] = true).
  Future<Uint8List> entsperren(String geheimnis, {bool wiederherstellung = false}) async {
    final entry = keyJson[wiederherstellung ? 'recovery' : 'password'];
    if (entry is! Map<String, dynamic>) throw const KeineSicherung('Die Schlüsseldatei in der Sicherung ist nicht lesbar.');
    final secret = wiederherstellung ? geheimnis.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '') : geheimnis;
    final salt = base64Decode(entry['salt'] as String);
    final memory = entry['memoryKiB'] as int, iterations = entry['iterations'] as int, parallelism = entry['parallelism'] as int;
    final kek = await Isolate.run(() async {
      final key = await Argon2id(parallelism: parallelism, memory: memory, iterations: iterations, hashLength: 32)
          .deriveKey(secretKey: SecretKey(utf8.encode(secret)), nonce: salt);
      return key.extractBytes();
    });
    try {
      final clear = await AesGcm.with256bits().decrypt(
        SecretBox(base64Decode(entry['cipherText'] as String),
            nonce: base64Decode(entry['nonce'] as String), mac: Mac(base64Decode(entry['mac'] as String))),
        secretKey: SecretKey(kek),
      );
      return Uint8List.fromList(clear);
    } on SecretBoxAuthenticationError {
      throw const FalschesGeheimnis();
    }
  }
}

class Kal3nderKategorie {
  const Kal3nderKategorie(this.id, this.name, this.color, this.inStats, this.sort);
  final String id, name;
  final int color, sort;
  final bool inStats;
}

/// Was in der Kal3nder-Sicherung steht. Übernommen werden Termine und Kategorien;
/// alles andere wird nur gezählt.
class Kal3nderDaten {
  const Kal3nderDaten({
    required this.kategorien,
    required this.termine,
    required this.abweichungen,
    required this.urlaubsplanungen,
    required this.zeitbuchungen,
    required this.tagesregeln,
  });
  final List<Kal3nderKategorie> kategorien;
  final List<Termin> termine;
  final int abweichungen, urlaubsplanungen, zeitbuchungen, tagesregeln;

  /// Anzahl der Serientermine.
  int get serien => termine.where((t) => t.isSeries).length;
}

/// Liest die Daten aus der entschlüsselten Datenbank. Die Datenbank wird nur kurz als Datei im
/// Zwischenordner abgelegt (sie bleibt verschlüsselt) und danach gelöscht.
Kal3nderDaten kal3nderLesen(Uint8List datenbank, Uint8List datenschluessel, {Directory? zwischen}) {
  final dir = (zwischen ?? Directory.systemTemp).createTempSync('kal3nder_import');
  final file = File('${dir.path}/kalender.db');
  Database? db;
  try {
    file.writeAsBytesSync(datenbank, flush: true);
    db = sqlite3.open(file.path);
    final hex = datenschluessel.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    db.execute("PRAGMA hexkey = '$hex';");
    try {
      db.select('SELECT count(*) FROM sqlite_master;');
    } on SqliteException {
      throw const KeineSicherung('Die Datenbank in der Sicherung lässt sich mit diesem Schlüssel nicht öffnen.');
    }
    int count(String table) {
      try {
        return db!.select('SELECT COUNT(*) AS n FROM $table WHERE deleted = 0').first['n'] as int;
      } on SqliteException {
        return 0;
      }
    }

    final kategorien = [
      for (final r in db.select('SELECT id, name, color, in_stats, sort FROM categories WHERE deleted = 0 ORDER BY sort, name'))
        Kal3nderKategorie(r['id'] as String, r['name'] as String, r['color'] as int, (r['in_stats'] as int) != 0, r['sort'] as int),
    ];
    final cols = {for (final r in db.select('PRAGMA table_info(appointments)')) r['name'] as String};
    final termine = <Termin>[];
    for (final r in db.select('SELECT * FROM appointments WHERE deleted = 0 ORDER BY start_at')) {
      final rec = cols.contains('recurrence') ? r['recurrence'] as String? : null;
      final ex = cols.contains('exdates') ? r['exdates'] as String? : null;
      termine.add(Termin(
        id: r['id'] as String,
        title: r['title'] as String,
        start: DateTime.parse(r['start_at'] as String),
        end: DateTime.parse(r['end_at'] as String),
        allDay: (r['all_day'] as int) != 0,
        categoryId: r['category_id'] as String?,
        location: (r['location'] as String?) ?? '',
        note: (r['note'] as String?) ?? '',
        recurrence: rec == null || rec.isEmpty ? null : Recurrence.fromJson(jsonDecode(rec)),
        exdates: ex == null || ex.isEmpty ? const <Day>{} : {for (final s in (jsonDecode(ex) as List)) Day.parse('$s')},
      ));
    }
    return Kal3nderDaten(
      kategorien: kategorien,
      termine: termine,
      abweichungen: count('shift_exceptions'),
      urlaubsplanungen: count('vacation_plans'),
      zeitbuchungen: count('time_entries'),
      tagesregeln: count('day_rules'),
    );
  } finally {
    db?.close();
    try {
      dir.deleteSync(recursive: true);
    } catch (_) {}
  }
}

class UebernahmeErgebnis {
  const UebernahmeErgebnis({required this.kategorienNeu, required this.kategorienVorhanden, required this.termine});
  final int kategorienNeu, kategorienVorhanden;
  final ImportSummary termine;
}

/// Legt Kategorien (gleicher Name = vorhandene Kategorie) und Termine an. Die Kennungen der Termine
/// bleiben erhalten: Eine zweite Übernahme legt nichts doppelt an, gelöschte Termine bleiben gelöscht.
Future<UebernahmeErgebnis> kal3nderUebernehmen(Repo repo, Kal3nderDaten daten) async {
  final vorhanden = await repo.calCategories();
  final nachName = {for (final c in vorhanden) c.name.trim().toLowerCase(): c.id};
  final zuordnung = <String, String>{};
  var neu = 0, gleich = 0;
  for (final k in daten.kategorien) {
    final key = k.name.trim().toLowerCase();
    final id = nachName[key];
    if (id != null) {
      zuordnung[k.id] = id;
      gleich++;
    } else {
      final nid = await repo.saveCalCategory(name: k.name, color: k.color, inStats: k.inStats);
      nachName[key] = nid;
      zuordnung[k.id] = nid;
      neu++;
    }
  }
  final items = [for (final t in daten.termine) t.copyWith(categoryId: () => zuordnung[t.categoryId])];
  final r = await repo.importTermine(items);
  return UebernahmeErgebnis(kategorienNeu: neu, kategorienVorhanden: gleich, termine: r);
}
