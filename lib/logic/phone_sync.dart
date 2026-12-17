import '../data/db.dart';
import '../data/finance_repo.dart';
import '../data/repo.dart';
import '../data/work_repo.dart';
import '../features/arbeit/work_scope.dart';
import '../platform/phone_bridge.dart';
import 'erinnerung.dart';
import 'kalender/day.dart';
import 'kalender/termin.dart';
import 'uebersicht.dart';
import '../data/kalender_repo.dart';

/// Schlüssel der Einstellungen (gelten nur auf diesem Gerät).
const kErinnerungen = 'erinnerungen';
const kErinnerungVorlauf = 'erinnerung_vorlauf';
const kWidgetInhalt = 'widget_inhalt';
const kErinnerungAbend = 'erinnerung_abend';
const kErinnerungAbendUm = 'erinnerung_abend_um';
const kErinnerungRuhe = 'erinnerung_ruhe';
const kErinnerungRuheVon = 'erinnerung_ruhe_von';
const kErinnerungRuheBis = 'erinnerung_ruhe_bis';

/// Sperrbildschirm-Schutz (Android): Erinnerungen auf dem gesperrten Handy ohne Inhalt.
const kErinnerungPrivat = 'erinnerung_privat';

/// Zeitpunkt (Millisekunden), seit dem die Erinnerungen am PC eingeschaltet sind; davor liegende werden nicht nachgeholt.
const kErinnerungAb = 'erinnerung_ab';

/// Schon gezeigte Erinnerungen am PC (Kennung → Zeitpunkt), damit nichts doppelt kommt.
const kErinnerungGezeigt = 'erinnerung_gezeigt';

/// Vorlauf-Auswahl für Termine mit Uhrzeit, in Minuten.
const erinnerungVorlaeufe = [10, 15, 30, 60, 120];

/// Gleicht Erinnerungen und Widget des Handys mit den Daten ab.
/// Beides ist aus, solange es nicht eingeschaltet wurde: Dann verlässt nichts die verschlüsselte Datenbank.
class PhoneSync {
  PhoneSync(this.repo, {this.bridge = const PhoneBridge()});
  final Repo repo;
  final PhoneBridge bridge;

  Future<bool> get erinnerungenAn async => await repo.localValue(kErinnerungen) == '1';
  Future<bool> get widgetAn async => await repo.localValue(kWidgetInhalt) == '1';
  Future<bool> get privatAn async => await repo.localValue(kErinnerungPrivat) == '1';
  Future<bool> get uebersichtAn async => await repo.localValue(kUebersicht) == '1';
  Future<int> get vorlauf async {
    final v = int.tryParse(await repo.localValue(kErinnerungVorlauf) ?? '');
    return v != null && erinnerungVorlaeufe.contains(v) ? v : erinnerungVorlaufStandard;
  }

  /// „Abend vorher“: Uhrzeit in Minuten ab Mitternacht, oder `null`, wenn aus.
  Future<int?> get abendMin async {
    if (await repo.localValue(kErinnerungAbend) != '1') return null;
    return _minute(await repo.localValue(kErinnerungAbendUm), erinnerungAbendStandard);
  }

  /// Ruhezeit, oder `null`, wenn aus.
  Future<Ruhezeit?> get ruhezeit async {
    if (await repo.localValue(kErinnerungRuhe) != '1') return null;
    final r = Ruhezeit(
      vonMin: _minute(await repo.localValue(kErinnerungRuheVon), ruhezeitVonStandard),
      bisMin: _minute(await repo.localValue(kErinnerungRuheBis), ruhezeitBisStandard),
    );
    return r.leer ? null : r;
  }

  static int _minute(String? v, int standard) {
    final m = int.tryParse(v ?? '');
    return m != null && m >= 0 && m < 24 * 60 ? m : standard;
  }

  /// Berechnet die Erinnerungen nach den Einstellungen dieses Geräts; `null`, wenn sie aus sind.
  /// [seit] holt auch Erinnerungen nach, die seitdem fällig wurden (am PC, wenn die App geschlossen war).
  Future<List<Erinnerung>?> plane({DateTime? now, DateTime? seit}) async {
    if (!await erinnerungenAn) return null;
    final t = now ?? DateTime.now();
    final d = await _laden(t, mitDienst: true);
    return planErinnerungen(
      now: t,
      termine: d.termine,
      tasks: d.tasks,
      vehicles: d.fahrzeuge,
      vorlaufMin: await vorlauf,
      ruhe: await ruhezeit,
      abendMin: await abendMin,
      dienstAm: d.work?.day,
      seit: seit,
    );
  }

  Future<({List<Termin> termine, List<Task> tasks, List<Vehicle> fahrzeuge, WorkData? work})> _laden(
    DateTime t, {required bool mitDienst}) async {
    final termine = await repo.termine();
    final tasks = await (repo.db.select(repo.db.tasks)..where((x) => x.deleted.equals(false))).get();
    final fahrzeuge = await (repo.db.select(repo.db.vehicles)..where((x) => x.deleted.equals(false))).get();
    WorkData? work;
    if (mitDienst) {
      final es = await repo.watchWorkEntries().first;
      final ds = await repo.watchWorkDays().first;
      work = WorkData(buildWorkConfig(es), dayEntriesOf(ds), DateTime(t.year, t.month, t.day));
    }
    return (termine: termine, tasks: tasks, fahrzeuge: fahrzeuge, work: work);
  }

  Future<void> run({DateTime? now}) async {
    if (!bridge.available) return;
    final t = now ?? DateTime.now();
    final erinn = await erinnerungenAn;
    final widget = await widgetAn;
    final uebersicht = await uebersichtAn;
    final abend = erinn ? await abendMin : null;
    final d = await _laden(t, mitDienst: widget || uebersicht || abend != null);
    final termine = d.termine, tasks = d.tasks, fahrzeuge = d.fahrzeuge;
    List<Erinnerung>? reminders;
    if (erinn) {
      reminders = planErinnerungen(
        now: t,
        termine: termine,
        tasks: tasks,
        vehicles: fahrzeuge,
        vorlaufMin: await vorlauf,
        ruhe: await ruhezeit,
        abendMin: abend,
        dienstAm: d.work?.day,
      );
    }
    Map<String, List<String>>? tage;
    if ((widget || uebersicht) && d.work != null) {
      // 9 Tage: heute, morgen und die 7 Tage danach; so reicht es nach Mitternacht noch für „Nächste 7 Tage“.
      tage = widgetTage(
          now: t, termine: termine, tasks: tasks, vehicles: fahrzeuge, dienstAm: d.work!.day, tage: uebersicht ? 9 : 7);
    }
    Map<String, Object?>? uebers;
    if (uebersicht) {
      final einst = <String, String?>{
        for (final k in [kUebersichtHeute, kUebersichtMorgen, kUebersichtWoche, kUebersichtFinanzen, kUebersichtHinweise, kUebersichtSchnell, kUebersichtReihenfolge])
          k: await repo.localValue(k),
      };
      final tl = UebersichtTeile.aus((k) => einst[k]);
      final heute = DateTime(t.year, t.month, t.day);
      final buchungen = tl.finanzen ? await repo.watchAllBookings().first : const <Booking>[];
      uebers = uebersichtPayload(
        teile: tl,
        heute: tage?[Day.fromDateTime(t).toIso()] ?? const [],
        finanzen: tl.finanzen ? widgetFinanzen(buchungen, heute) : const [],
        hinweise: tl.hinweise ? widgetHinweise(tasks, fahrzeuge, heute) : const [],
        reihenfolge: uebersichtReihenfolge(einst[kUebersichtReihenfolge]),
        tage: tage ?? const {},
      );
    }
    final format = widgetFormat(schrift: await repo.localValue(kWidgetSchrift), farbe: await repo.localValue(kWidgetFarbe));
    await bridge.sync(
        reminders: reminders, widget: widget ? tage : null, overview: uebers, format: format, privat: await privatAn);
  }
}
