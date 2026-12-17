import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'security.dart';

part 'db.g.dart';

/// Abgleich-Felder, die JEDE Tabelle hat, die zwischen Geräten abgeglichen wird.
///
/// * [id]        eindeutige Kennung (UUID), entsteht beim Anlegen
/// * [updatedAt] Zeitstempel der letzten Änderung (hybride logische Uhr)
/// * [updatedBy] Gerät, das zuletzt geändert hat
/// * [deleted]   Löschkennzeichen: gelöscht wird nur markiert
/// * [createdAt] Zeitstempel der Anlage
/// * [origin]    Herkunft bei Datenübernahme (Datei, Blatt, Zeile), sonst leer
mixin SyncColumns on Table {
  TextColumn get id => text()();
  IntColumn get updatedAt => integer()();
  TextColumn get updatedBy => text()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  IntColumn get createdAt => integer()();
  TextColumn get origin => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Einstellungen (Name, Gerätename ...). Die Kennung ist der Schlüssel.
class AppSettings extends Table with SyncColumns {
  TextColumn get value => text()();
}

/// Auswahllisten (Art, Rahmen, Personen ...), je Eintrag eine Zeile.
class Choices extends Table with SyncColumns {
  TextColumn get listKey => text()();
  TextColumn get label => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get hidden => boolean().withDefault(const Constant(false))();
}

/// Gemeinsame Aufgabenliste aller Bereiche.
class Tasks extends Table with SyncColumns {
  TextColumn get title => text()();
  TextColumn get area => text().withDefault(const Constant('Allgemein'))();
  TextColumn get horse => text().nullable()();
  TextColumn get priority => text().withDefault(const Constant('mittel'))();
  TextColumn get status => text().withDefault(const Constant('offen'))();
  TextColumn get dueOn => text().nullable()(); // JJJJ-MM-TT
  TextColumn get doneOn => text().nullable()();
  TextColumn get note => text().nullable()();
  // Etappe 5: wiederkehrende Aufgaben
  TextColumn get repeat => text().nullable()(); // monatlich, alle 2 Monate, …
  IntColumn get dueDay => integer().nullable()(); // Tag im Monat der Frist
  IntColumn get startMonth => integer().nullable()(); // 1–12, ab wann der Turnus zählt
  TextColumn get reminder => text().nullable()(); // eigene Erinnerung, siehe ErinnerungWahl; leer = Standard
}

// ===================================================================== Reiten

/// Pferdearchiv und Steckbrief in einer Tabelle.
class Horses extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get breedingName => text().nullable()(); // vollständiger Zuchtname
  TextColumn get status => text().nullable()();
  TextColumn get since => text().nullable()(); // erstmals geritten, JJJJ-MM-TT
  TextColumn get place => text().nullable()(); // Ort / Stall
  TextColumn get breed => text().nullable()();
  TextColumn get sex => text().nullable()();
  IntColumn get birthYear => integer().nullable()();
  TextColumn get owner => text().nullable()();
  TextColumn get level => text().nullable()(); // Ausbildungsstand
  TextColumn get quirks => text().nullable()(); // Eigenarten & Hinweise
  TextColumn get father => text().nullable()();
  TextColumn get mother => text().nullable()();
  TextColumn get chip => text().nullable()();
  TextColumn get passport => text().nullable()();
  TextColumn get stable => text().nullable()();
  TextColumn get vet => text().nullable()();
  TextColumn get farrier => text().nullable()();
  TextColumn get insurance => text().nullable()();
  TextColumn get emergency => text().nullable()();
  TextColumn get goals => text().nullable()();
  TextColumn get photo => text().nullable()(); // ungenutzt; das Bild steht in [HorsePhotos]
  BoolColumn get favorite => boolean().withDefault(const Constant(false))(); // ab 2.41: oben angepinnt
}

/// Ein Bild je Pferd (ab 2.40, Schema 15). Kennung „foto-“ plus Pferdekennung, damit zwei
/// Geräte beim Abgleich dieselbe Zeile treffen. Das Bild ist ein verkleinertes JPEG
/// ohne Metadaten, als Base64-Text gespeichert (liegt so in der verschlüsselten
/// Datenbank und geht unverändert durch Abgleich-Datei und Konfliktliste).
class HorsePhotos extends Table with SyncColumns {
  TextColumn get horseId => text()();
  TextColumn get image => text()();
}

/// Beleg-Fotos zu Buchungen (ab 2.50, Schema 17): bis zu drei je Buchung ([slot] 1 bis 3).
/// Kennung „beleg-Buchung-Platz“, damit zwei Geräte beim Abgleich dieselbe Zeile treffen.
/// Wie die Pferdebilder ein verkleinertes JPEG ohne Metadaten als Base64-Text in der
/// verschlüsselten Datenbank.
class BookingReceipts extends Table with SyncColumns {
  TextColumn get bookingId => text()();
  IntColumn get slot => integer()();
  TextColumn get image => text()();
}

/// Gesundheitstermine mit Intervall (Impfung, Wurmkur, Hufschmied ...).
class HorseHealth extends Table with SyncColumns {
  TextColumn get horseId => text()();
  TextColumn get kind => text()();
  TextColumn get lastOn => text().nullable()();
  IntColumn get intervalWeeks => integer().nullable()();
  TextColumn get note => text().nullable()();
}

class HorseWeights extends Table with SyncColumns {
  TextColumn get horseId => text()();
  TextColumn get on => text()();
  RealColumn get kg => real()();
}

/// Eine Reiteinheit (Reittagebuch).
class Rides extends Table with SyncColumns {
  TextColumn get date => text()(); // JJJJ-MM-TT
  TextColumn get horseId => text()();
  TextColumn get rider => text().nullable()();
  TextColumn get kind => text().nullable()(); // Art
  TextColumn get frame => text().nullable()(); // Rahmen
  TextColumn get trainer => text().nullable()();
  TextColumn get place => text().nullable()();
  IntColumn get minutes => integer().nullable()();
  RealColumn get cost => real().nullable()();
  TextColumn get intensity => text().nullable()();
  TextColumn get focus => text().nullable()(); // Schwerpunkt
  IntColumn get rateSeat => integer().nullable()();
  IntColumn get rateLoose => integer().nullable()();
  IntColumn get rateThrough => integer().nullable()();
  IntColumn get rateSatisfied => integer().nullable()();
  TextColumn get weather => text().nullable()();
  TextColumn get remark => text().nullable()();
  TextColumn get feeling => text().nullable()();
  TextColumn get nextFocus => text().nullable()();
  TextColumn get tournamentPlace => text().nullable()(); // Turnierort
  TextColumn get exam => text().nullable()(); // Prüfung
  TextColumn get tournamentClass => text().nullable()();
  TextColumn get placing => text().nullable()(); // Platzierung als Text
  IntColumn get placeNo => integer().nullable()();
  IntColumn get fieldSize => integer().nullable()();
  RealColumn get grade => real().nullable()();
  IntColumn get pulseAvg => integer().nullable()();
  IntColumn get pulseMax => integer().nullable()();
  // 2.12.0: laufende Nummer der Reit- bzw. Longenstunde (je Rahmen getrennt gezählt)
  IntColumn get lessonNo => integer().nullable()();
}

/// Einzelne Übung innerhalb einer Einheit (Trainingsdetails).
class RideDetails extends Table with SyncColumns {
  TextColumn get rideId => text()();
  IntColumn get orderNo => integer().withDefault(const Constant(0))();
  TextColumn get section => text().nullable()();
  TextColumn get area => text().nullable()();
  TextColumn get exercise => text().nullable()();
  IntColumn get minutes => integer().nullable()();
  TextColumn get reps => text().nullable()();
  IntColumn get quality => integer().nullable()();
  IntColumn get difficulty => integer().nullable()();
  TextColumn get reaction => text().nullable()();
  TextColumn get wentWell => text().nullable()();
  TextColumn get wasHard => text().nullable()();
  TextColumn get nextHint => text().nullable()();
}

/// Pferdekalender: wer hat sich an welchem Tag um welches Pferd gekümmert.
class HorseDays extends Table with SyncColumns {
  TextColumn get date => text()();
  TextColumn get horseId => text()();
  TextColumn get activity => text().nullable()();
  TextColumn get who => text().nullable()();
  TextColumn get note => text().nullable()();
}

/// Tagesnotiz im Pferdekalender.
class CalendarDays extends Table with SyncColumns {
  TextColumn get date => text()();
  TextColumn get note => text().nullable()();
}

/// Wissen, Turnierorte, Lektionen, Stallungen, Checklisten ...
/// Je Art ([type]) gelten feste Felder, die Werte stehen als JSON in [data].
class Entries extends Table with SyncColumns {
  TextColumn get type => text()();
  TextColumn get title => text()();
  TextColumn get data => text().withDefault(const Constant('{}'))();
  BoolColumn get flag => boolean().withDefault(const Constant(false))();
}

/// Buchungen. In Etappe 2 nur für die Pferdekosten, Etappe 4 baut Finanzen aus.
class Bookings extends Table with SyncColumns {
  TextColumn get date => text().nullable()(); // JJJJ-MM-TT, kann fehlen
  IntColumn get year => integer()();
  TextColumn get account => text().nullable()();
  TextColumn get category => text().nullable()();
  TextColumn get subcategory => text().nullable()();
  TextColumn get note => text().nullable()();
  RealColumn get amount => real()();
  TextColumn get kind => text().withDefault(const Constant('Ausgabe'))();
  TextColumn get horseId => text().nullable()();
  TextColumn get source => text().withDefault(const Constant('app'))();
  // Etappe 4
  TextColumn get toAccount => text().nullable()(); // Zielkonto bei einem Transfer
  TextColumn get at => text().nullable()(); // Uhrzeit HH:MM:SS (Reihenfolge am Tag)
  TextColumn get description => text().nullable()();
  BoolColumn get oneOff => boolean().withDefault(const Constant(false))(); // einmaliger Posten
}

// ===================================================================== Haushalt

/// Fahrzeuge (PKW).
class Vehicles extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get firstReg => text().nullable()(); // Erstzulassung, Text (z. B. 03 / 2018)
  TextColumn get boughtOn => text().nullable()();
  RealColumn get priceNoInterest => real().nullable()();
  RealColumn get priceWithInterest => real().nullable()();
  IntColumn get kmAtPurchase => integer().nullable()();
  IntColumn get kmNow => integer().nullable()(); // manuell, sonst letzter Kilometerstand
  TextColumn get tuvDue => text().nullable()(); // TÜV/HU fällig bis, JJJJ-MM-TT
  TextColumn get sellDate => text().nullable()();
  RealColumn get sellPrice => real().nullable()();
  IntColumn get sellKm => integer().nullable()();
  TextColumn get notes => text().nullable()();
}

/// Kostenzeilen und Kilometerstände eines Fahrzeugs.
/// kind: rate, werkstatt, sonstige, versicherung, kraftstoff, km
class CarItems extends Table with SyncColumns {
  TextColumn get vehicleId => text()();
  TextColumn get kind => text()();
  TextColumn get date => text().nullable()(); // JJJJ-MM-TT
  TextColumn get category => text().nullable()(); // Art / Kategorie / Kraftstoffart
  TextColumn get comment => text().nullable()();
  RealColumn get amount => real().withDefault(const Constant(0))();
  RealColumn get liters => real().nullable()();
  IntColumn get km => integer().nullable()(); // nur bei kind = km
}

/// Arztrechnungen mit Beihilfe und Versicherung.
class MedBills extends Table with SyncColumns {
  TextColumn get title => text()();
  RealColumn get amount => real().withDefault(const Constant(0))();
  TextColumn get billDate => text().nullable()();
  TextColumn get paidOn => text().nullable()();
  TextColumn get aidApplied => text().nullable()(); // Beihilfe beantragt am
  RealColumn get aidAmount => real().nullable()();
  TextColumn get aidReceived => text().nullable()();
  TextColumn get insApplied => text().nullable()(); // Versicherung beantragt am
  RealColumn get insAmount => real().nullable()();
  TextColumn get insReceived => text().nullable()();
  BoolColumn get closed => boolean().withDefault(const Constant(false))();
  TextColumn get note => text().nullable()();
}

// ===================================================================== Arbeit

/// Eingaben zu einem Arbeitstag. Nur Tage mit Eingaben haben eine Zeile; alles andere
/// rechnet das Programm aus dem Schichtrhythmus. Kennung: wd-JJJJ-MM-TT.
class WorkDays extends Table with SyncColumns {
  TextColumn get date => text()(); // JJJJ-MM-TT
  TextColumn get change => text().nullable()(); // Änderung: Dienstart
  TextColumn get planned => text().nullable()(); // Urlaub geplant (Art)
  IntColumn get hours => integer().nullable()(); // abweichende Stunden in Minuten
  IntColumn get nightMin => integer().nullable()(); // abweichende Nachtminuten
  TextColumn get note => text().nullable()();
}


// ===================================================================== Sport

/// Eine Laufeinheit (Blatt „Lauftraining“).
class SportRuns extends Table with SyncColumns {
  TextColumn get date => text()();
  TextColumn get kind => text().nullable()(); // Einheit: Dauerlauf, Intervalllauf …
  RealColumn get km => real().nullable()();
  IntColumn get seconds => integer().nullable()(); // Dauer
  IntColumn get pulseAvg => integer().nullable()();
  IntColumn get pulseMax => integer().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get weather => text().nullable()();
  TextColumn get shoes => text().nullable()();
  TextColumn get watch => text().nullable()();
  TextColumn get state => text().withDefault(const Constant('erledigt'))(); // erledigt, geplant, ausgefallen
  IntColumn get effort => integer().nullable()(); // Anstrengung 1 bis 10 (ab 2.27)
}

/// Ein Kraftsatz (Blatt „Krafttraining“, jede Zeile ein Satz).
class SportSets extends Table with SyncColumns {
  TextColumn get date => text()();
  IntColumn get ord => integer().nullable()(); // Übungsreihenfolge
  TextColumn get goal => text().nullable()(); // Trainingsziel
  TextColumn get exercise => text()();
  TextColumn get device => text().nullable()();
  TextColumn get variant => text().nullable()(); // Ausführungsart
  TextColumn get side => text().nullable()();
  IntColumn get setNo => integer().nullable()();
  RealColumn get kg => real().nullable()();
  IntColumn get reps => integer().nullable()();
  TextColumn get art => text().nullable()(); // Dropsatz, Supersatz …
  TextColumn get note => text().nullable()();
  // Angaben zum ganzen Trainingstag (ab 2.27), auf allen Sätzen des Tages gleich gespeichert
  IntColumn get seconds => integer().nullable()();
  IntColumn get pulseAvg => integer().nullable()();
  IntColumn get effort => integer().nullable()();
  TextColumn get state => text().withDefault(const Constant('erledigt'))(); // erledigt, geplant, ausgefallen
}

/// Anderer Sport (Radfahren, Schwimmen …).
class SportOther extends Table with SyncColumns {
  TextColumn get date => text()();
  TextColumn get sport => text()();
  RealColumn get km => real().nullable()();
  IntColumn get seconds => integer().nullable()();
  IntColumn get pulseAvg => integer().nullable()();
  IntColumn get pulseMax => integer().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get weather => text().nullable()();
  RealColumn get cost => real().nullable()();
  TextColumn get watch => text().nullable()();
  TextColumn get state => text().withDefault(const Constant('erledigt'))(); // erledigt, geplant, ausgefallen
  IntColumn get effort => integer().nullable()(); // Anstrengung 1 bis 10 (ab 2.27)
}

/// Leistungswerte (Etappe 2.26): jede Messung ist eine eigene Zeile, nichts wird überschrieben.
/// [kind]: gewicht, ruhepuls, hfmax, lthr, lt1, lt2, vo2max, bestzeit_5/10/21/42 (Sekunden), zonen.
/// [source]: Labor, Test, Uhr, Wettkampf, Eigene, Frei. [extra]: bei Zonen die Grenzen als JSON.
class SportMetrics extends Table with SyncColumns {
  TextColumn get date => text()();
  TextColumn get kind => text()();
  RealColumn get value => real().nullable()();
  TextColumn get source => text().withDefault(const Constant('Eigene'))();
  TextColumn get note => text().nullable()();
  TextColumn get extra => text().nullable()();
}

// ===================================================================== Kalender

/// Termin, einzeln oder als Serie. Zeiten sind lokale Uhrzeiten ohne Zeitzone
/// („JJJJ-MM-TTTHH:MM“). Bei ganztägigen Terminen ist [endAt] der letzte Tag (00:00).
class Appointments extends Table with SyncColumns {
  TextColumn get title => text()();
  TextColumn get startAt => text()();
  TextColumn get endAt => text()();
  BoolColumn get allDay => boolean().withDefault(const Constant(false))();
  TextColumn get categoryId => text().nullable()();
  TextColumn get location => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get recurrence => text().nullable()(); // Serienregel als JSON, leer = Einzeltermin
  TextColumn get exdates => text().nullable()(); // ausgenommene Serientage als JSON-Liste
  TextColumn get reminder => text().nullable()(); // eigene Erinnerung, siehe ErinnerungWahl; leer = Standard
}

/// Terminkategorie mit Farbe (ARGB).
class CalCategories extends Table with SyncColumns {
  TextColumn get name => text()();
  IntColumn get color => integer()();
  BoolColumn get inStats => boolean().withDefault(const Constant(true))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

/// Nur lokal, wird NICHT abgeglichen: Gerätekennung, letzter Zeitstempel,
/// Stand des letzten Abgleichs je Gerät.
class LocalMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Nur lokal: Fassungen, die beim Abgleich von einer neueren Änderung überschrieben
/// wurden. Von hier aus lässt sich die ältere Fassung zurückholen.
class Conflicts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get tbl => text()(); // Name der Datenbanktabelle
  TextColumn get rowId => text()();
  TextColumn get loser => text()(); // überschriebene Fassung als JSON
  IntColumn get loserStamp => integer()();
  TextColumn get loserBy => text()();
  IntColumn get createdAt => integer()(); // Millisekunden
  BoolColumn get resolved => boolean().withDefault(const Constant(false))();
}

/// Nur lokal: Änderungsprotokoll. Wird von Datenbank-Triggern gefüllt
/// (siehe [AppDatabase.installLogTriggers]) und nach 180 Tagen geleert.
class ChangeLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get at => integer()(); // Millisekunden
  TextColumn get tbl => text()();
  TextColumn get rowId => text()();
  TextColumn get action => text()(); // neu | geaendert | geloescht
  TextColumn get before => text().nullable()(); // Zeile vorher als JSON
  TextColumn get after => text().nullable()(); // Zeile nachher als JSON
  TextColumn get byDevice => text()();
}

@DriftDatabase(
  tables: [
    AppSettings,
    Choices,
    Tasks,
    LocalMeta,
    Horses,
    HorsePhotos,
    HorseHealth,
    HorseWeights,
    Rides,
    RideDetails,
    HorseDays,
    CalendarDays,
    Entries,
    Bookings,
    BookingReceipts,
    Vehicles,
    CarItems,
    MedBills,
    WorkDays,
    SportRuns,
    SportSets,
    SportOther,
    SportMetrics,
    Appointments,
    CalCategories,
    Conflicts,
    ChangeLog,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Öffnet (oder legt an) die Datenbankdatei.
  ///
  /// Mit [key] ist die Datei verschlüsselt (256-Bit-Schlüssel, SQLite3 Multiple Ciphers).
  /// Ist sie noch unverschlüsselt, obwohl ein Schlüssel angegeben wurde (z. B. nach
  /// einem Abbruch beim Einrichten des Schutzes), wird sie jetzt verschlüsselt.
  factory AppDatabase.file(File file, {Uint8List? key}) {
    if (key != null && file.existsSync() && !Security.canOpen(file.path, key) && Security.canOpen(file.path, null)) {
      Security.rekeyFile(file.path, to: key);
    }
    return AppDatabase(NativeDatabase.createInBackground(
      file,
      setup: key == null ? null : (raw) => raw.execute(Security.keyPragma(key)),
    ));
  }

  /// Verschlüsselt die geöffnete Datenbank neu: [key] null = Verschlüsselung entfernen.
  Future<void> rekey(Uint8List? key) => customStatement(
      key == null ? "PRAGMA rekey = ''" : Security.keyPragma(key, name: 'rekey'));

  /// Für Tests: Datenbank nur im Arbeitsspeicher.
  factory AppDatabase.memory() => AppDatabase(NativeDatabase.memory());

  /// Aktuelle Schemaversion. Vor jedem Anheben sichert [BackupService.beforeSchemaUpgrade]
  /// die Datei (siehe main.dart).
  static const currentSchema = 17;

  @override
  int get schemaVersion => currentSchema;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_rides_date ON rides (date)',
      );
      await customStatement('CREATE INDEX IF NOT EXISTS idx_sportruns_date ON sport_runs (date)');
      await customStatement('CREATE INDEX IF NOT EXISTS idx_sportsets_date ON sport_sets (date)');
      await customStatement('CREATE INDEX IF NOT EXISTS idx_sportother_date ON sport_other (date)');

      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_rides_horse ON rides (horse_id)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_horsedays_date ON horse_days (date)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_bookings_date ON bookings (date)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_caritems_vehicle ON car_items (vehicle_id)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_workdays_date ON work_days (date)',
      );
      await customStatement('CREATE INDEX IF NOT EXISTS idx_sportruns_date ON sport_runs (date)');
      await customStatement('CREATE INDEX IF NOT EXISTS idx_sportsets_date ON sport_sets (date)');
      await customStatement('CREATE INDEX IF NOT EXISTS idx_sportother_date ON sport_other (date)');
      await customStatement('CREATE INDEX IF NOT EXISTS idx_appointments_start ON appointments (start_at)');
      await customStatement('CREATE INDEX IF NOT EXISTS idx_sportmetrics_kind ON sport_metrics (kind, date)');
      await customStatement('CREATE INDEX IF NOT EXISTS idx_receipts_booking ON booking_receipts (booking_id)');
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        // Etappe 2: Reiten
        for (final TableInfo<Table, dynamic> t in <TableInfo<Table, dynamic>>[
          horses,
          horseHealth,
          horseWeights,
          rides,
          rideDetails,
          horseDays,
          calendarDays,
          entries,
          bookings,
        ]) {
          await m.createTable(t);
        }
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_rides_date ON rides (date)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_rides_horse ON rides (horse_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_horsedays_date ON horse_days (date)',
        );
      }
      if (from < 3) {
        await m.createTable(conflicts);
      }
      if (from < 4) {
        await m.addColumn(bookings, bookings.toAccount);
        await m.addColumn(bookings, bookings.at);
        await m.addColumn(bookings, bookings.description);
        await m.addColumn(bookings, bookings.oneOff);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_bookings_date ON bookings (date)',
        );
      }
      if (from < 5) {
        await m.addColumn(tasks, tasks.repeat);
        await m.addColumn(tasks, tasks.dueDay);
        await m.addColumn(tasks, tasks.startMonth);
        await m.createTable(vehicles);
        await m.createTable(carItems);
        await m.createTable(medBills);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_caritems_vehicle ON car_items (vehicle_id)',
        );
      }
      if (from < 7) {
        await m.createTable(sportRuns);
        await m.createTable(sportSets);
        await m.createTable(sportOther);
        await customStatement('CREATE INDEX IF NOT EXISTS idx_sportruns_date ON sport_runs (date)');
        await customStatement('CREATE INDEX IF NOT EXISTS idx_sportsets_date ON sport_sets (date)');
        await customStatement('CREATE INDEX IF NOT EXISTS idx_sportother_date ON sport_other (date)');
      }
      if (from < 8) {
        await m.createTable(changeLog);
      }
      if (from < 9) {
        final cols = await customSelect('PRAGMA table_info(horses)').get();
        if (!cols.any((r) => r.read<String>('name') == 'breeding_name')) {
          await m.addColumn(horses, horses.breedingName);
        }
      }
      if (from < 10) {
        final cols = await customSelect('PRAGMA table_info(rides)').get();
        if (!cols.any((r) => r.read<String>('name') == 'lesson_no')) {
          await m.addColumn(rides, rides.lessonNo);
        }
      }
      if (from < 11) {
        // Etappe 1 der Zusammenführung: Termine. Nur neue Tabellen, bestehende bleiben unberührt.
        await m.createTable(appointments);
        await m.createTable(calCategories);
        await customStatement('CREATE INDEX IF NOT EXISTS idx_appointments_start ON appointments (start_at)');
      }
      if (from < 12) {
        // Etappe 2.26: Leistungswerte und Zustand (erledigt/geplant) an den Sporteinheiten.
        for (final name in const ['sport_runs', 'sport_sets', 'sport_other']) {
          final cols = await customSelect('PRAGMA table_info($name)').get();
          if (!cols.any((r) => r.read<String>('name') == 'state')) {
            await customStatement("ALTER TABLE $name ADD COLUMN state TEXT NOT NULL DEFAULT 'erledigt'");
          }
        }
        await m.createTable(sportMetrics);
        await customStatement('CREATE INDEX IF NOT EXISTS idx_sportmetrics_kind ON sport_metrics (kind, date)');
      }
      if (from < 13) {
        // Etappe 2.27: Anstrengung (1 bis 10) für die Belastungsrechnung bei Läufen und anderem Sport.
        const neu = {
          'sport_runs': ['effort'],
          'sport_other': ['effort'],
          'sport_sets': ['seconds', 'pulse_avg', 'effort'],
        };
        for (final e in neu.entries) {
          final cols = await customSelect('PRAGMA table_info(${e.key})').get();
          for (final c in e.value) {
            if (!cols.any((r) => r.read<String>('name') == c)) {
              await customStatement('ALTER TABLE ${e.key} ADD COLUMN $c INTEGER');
            }
          }
        }
      }
      if (from < 14) {
        // Etappe 2.38: eigene Erinnerung je Termin und Aufgabe.
        for (final t in const ['tasks', 'appointments']) {
          final cols = await customSelect('PRAGMA table_info($t)').get();
          if (!cols.any((r) => r.read<String>('name') == 'reminder')) {
            await customStatement('ALTER TABLE $t ADD COLUMN reminder TEXT');
          }
        }
      }
      if (from < 15) {
        // Etappe 2.40: ein Bild je Pferd. Nur eine neue Tabelle.
        await m.createTable(horsePhotos);
      }
      if (from < 16) {
        // Etappe 2.41: Pferde als Favoriten oben anheften. Nur eine neue Spalte.
        final cols = await customSelect('PRAGMA table_info(horses)').get();
        if (!cols.any((r) => r.read<String>('name') == 'favorite')) {
          await m.addColumn(horses, horses.favorite);
        }
      }
      if (from < 17) {
        // Etappe 2.50: Beleg-Fotos an Buchungen. Nur eine neue Tabelle und ein Index.
        await m.createTable(bookingReceipts);
        await customStatement('CREATE INDEX IF NOT EXISTS idx_receipts_booking ON booking_receipts (booking_id)');
      }
      if (from < 6) {
        await m.createTable(workDays);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_workdays_date ON work_days (date)',
        );
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      await installLogTriggers();
      await installLockTriggers();
    },
  );

  /// Tabellen, die NICHT ins Änderungsprotokoll kommen.
  static const _notLogged = {'app_settings', 'horse_photos', 'booking_receipts'}; // Bilder: zu groß fürs Protokoll

  /// Legt je Datentabelle zwei Trigger an, die Anlegen und Ändern protokollieren.
  /// Gelöscht wird nur markiert (deleted = 1), das ist eine Änderung.
  /// Zeilen aus der Datenübernahme (origin gesetzt) werden beim Anlegen nicht
  /// einzeln protokolliert.
  Future<void> installLogTriggers() async {
    const now = "CAST(strftime('%s','now') AS INTEGER) * 1000";
    for (final t in allTables) {
      final name = t.actualTableName;
      final cols = [for (final c in t.$columns) c.$name];
      if (!cols.contains('updated_by') || _notLogged.contains(name)) continue;
      String obj(String row) =>
          "json_object(${cols.map((c) => "'$c', $row.\"$c\"").join(', ')})";
      final dataCols = cols.where((c) => !const {'updated_at', 'updated_by', 'created_at', 'origin'}.contains(c));
      final changed = dataCols.map((c) => 'OLD."$c" IS NOT NEW."$c"').join(' OR ');
      await customStatement('DROP TRIGGER IF EXISTS log_ins_$name');
      await customStatement('DROP TRIGGER IF EXISTS log_upd_$name');
      await customStatement(
        'CREATE TRIGGER log_ins_$name AFTER INSERT ON $name WHEN NEW.origin IS NULL BEGIN '
        'INSERT INTO change_log (at, tbl, row_id, action, before, after, by_device) '
        "VALUES ($now, '$name', NEW.id, 'neu', NULL, ${obj('NEW')}, NEW.updated_by); END",
      );
      await customStatement(
        'CREATE TRIGGER log_upd_$name AFTER UPDATE ON $name WHEN $changed BEGIN '
        'INSERT INTO change_log (at, tbl, row_id, action, before, after, by_device) '
        "VALUES ($now, '$name', NEW.id, "
        "CASE WHEN NEW.deleted = 1 AND OLD.deleted = 0 THEN 'geloescht' ELSE 'geaendert' END, "
        '${obj('OLD')}, ${obj('NEW')}, NEW.updated_by); END',
      );
    }
  }

  /// Tabellen mit Datum, die der Abschlusstag sperrt (Tabelle → Datumsspalte).
  static const lockedTables = {
    'bookings': 'date',
    'rides': 'date',
    'work_days': 'date',
    'sport_runs': 'date',
    'sport_sets': 'date',
    'sport_other': 'date',
    'horse_weights': 'on',
  };

  /// Sperre für die Vergangenheit: Ist in den Einstellungen ein Abschlusstag gesetzt,
  /// scheitert jedes Anlegen, Ändern oder Löschen mit Datum bis einschließlich diesem Tag.
  Future<void> installLockTriggers() async {
    const closing = "(SELECT NULLIF(value, '') FROM app_settings WHERE id = 'abschluss' AND deleted = 0)";
    const active = "IFNULL((SELECT value FROM local_meta WHERE key = 'lockBypass'), '0') <> '1' AND $closing IS NOT NULL";
    const msg = "RAISE(ABORT, 'Abschlusstag: Die Vergangenheit ist gesperrt.')";
    for (final e in lockedTables.entries) {
      final t = e.key, c = '"${e.value}"';
      await customStatement('DROP TRIGGER IF EXISTS lock_ins_$t');
      await customStatement('DROP TRIGGER IF EXISTS lock_upd_$t');
      await customStatement('DROP TRIGGER IF EXISTS lock_del_$t');
      await customStatement(
          'CREATE TRIGGER lock_ins_$t BEFORE INSERT ON $t WHEN $active AND NEW.$c IS NOT NULL AND NEW.$c <= $closing BEGIN SELECT $msg; END');
      await customStatement(
          'CREATE TRIGGER lock_upd_$t BEFORE UPDATE ON $t WHEN $active AND ((OLD.$c IS NOT NULL AND OLD.$c <= $closing) OR (NEW.$c IS NOT NULL AND NEW.$c <= $closing)) BEGIN SELECT $msg; END');
      await customStatement(
          'CREATE TRIGGER lock_del_$t BEFORE DELETE ON $t WHEN $active AND OLD.$c IS NOT NULL AND OLD.$c <= $closing BEGIN SELECT $msg; END');
    }

    // Termine: Einzeltermine mit Beginn bis zum Abschlusstag sind gesperrt. Serien bleiben änderbar
    // (sie laufen in die Zukunft); der Beginn steht als „JJJJ-MM-TTTHH:MM“ in start_at.
    String single(String r) => "(IFNULL($r.recurrence, '') = '' AND substr($r.start_at, 1, 10) <= $closing)";
    for (final n in ['ins', 'upd', 'del']) {
      await customStatement('DROP TRIGGER IF EXISTS lock_${n}_appointments');
    }
    await customStatement('CREATE TRIGGER lock_ins_appointments BEFORE INSERT ON appointments WHEN $active AND ${single('NEW')} BEGIN SELECT $msg; END');
    await customStatement(
        'CREATE TRIGGER lock_upd_appointments BEFORE UPDATE ON appointments WHEN $active AND (${single('OLD')} OR ${single('NEW')}) BEGIN SELECT $msg; END');
    await customStatement('CREATE TRIGGER lock_del_appointments BEFORE DELETE ON appointments WHEN $active AND ${single('OLD')} BEGIN SELECT $msg; END');
  }

  /// Konsistente Kopie der ganzen Datenbank in eine neue Datei.
  Future<void> copyTo(String path) async {
    final f = File(path);
    if (await f.exists()) await f.delete();
    await customStatement('VACUUM INTO ?', [path]);
  }
}
