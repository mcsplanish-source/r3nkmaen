import '../data/db.dart';
import '../data/finance_repo.dart';
import '../data/repo.dart';
import '../data/work_repo.dart';
import '../features/arbeit/work_scope.dart';
import '../platform/phone_bridge.dart';
import 'erinnerung.dart';
import 'kalender/day.dart';
import 'uebersicht.dart';
import '../data/kalender_repo.dart';

/// Schlüssel der Einstellungen (gelten nur auf diesem Gerät).
const kErinnerungen = 'erinnerungen';
const kErinnerungVorlauf = 'erinnerung_vorlauf';
const kWidgetInhalt = 'widget_inhalt';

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
  Future<bool> get uebersichtAn async => await repo.localValue(kUebersicht) == '1';
  Future<int> get vorlauf async {
    final v = int.tryParse(await repo.localValue(kErinnerungVorlauf) ?? '');
    return v != null && erinnerungVorlaeufe.contains(v) ? v : erinnerungVorlaufStandard;
  }

  Future<void> run({DateTime? now}) async {
    if (!bridge.available) return;
    final t = now ?? DateTime.now();
    final erinn = await erinnerungenAn;
    final widget = await widgetAn;
    final uebersicht = await uebersichtAn;
    final termine = await repo.termine();
    final tasks = await (repo.db.select(repo.db.tasks)..where((x) => x.deleted.equals(false))).get();
    final fahrzeuge = await (repo.db.select(repo.db.vehicles)..where((x) => x.deleted.equals(false))).get();
    List<Erinnerung>? reminders;
    if (erinn) {
      reminders = planErinnerungen(now: t, termine: termine, tasks: tasks, vehicles: fahrzeuge, vorlaufMin: await vorlauf);
    }
    Map<String, List<String>>? tage;
    if (widget || uebersicht) {
      final es = await repo.watchWorkEntries().first;
      final ds = await repo.watchWorkDays().first;
      final data = WorkData(buildWorkConfig(es), dayEntriesOf(ds), DateTime(t.year, t.month, t.day));
      tage = widgetTage(now: t, termine: termine, tasks: tasks, vehicles: fahrzeuge, dienstAm: data.day);
    }
    Map<String, Object?>? uebers;
    if (uebersicht) {
      final einst = <String, String?>{
        for (final k in [kUebersichtHeute, kUebersichtFinanzen, kUebersichtHinweise, kUebersichtSchnell, kUebersichtReihenfolge])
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
      );
    }
    final format = widgetFormat(schrift: await repo.localValue(kWidgetSchrift), farbe: await repo.localValue(kWidgetFarbe));
    await bridge.sync(reminders: reminders, widget: widget ? tage : null, overview: uebers, format: format);
  }
}
