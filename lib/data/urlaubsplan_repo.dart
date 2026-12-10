import 'package:drift/drift.dart';

import '../logic/urlaubsplan.dart';
import 'db.dart';
import 'reiten_repo.dart';
import 'repo.dart';
import 'work_repo.dart';

class PlanErgebnis {
  const PlanErgebnis(this.geaendert, this.uebersprungen);
  final int geaendert, uebersprungen;
}

/// Urlaubspläne: benannte Zeiträume, die Tage als „Urlaub geplant“ eintragen.
extension UrlaubsplanRepo on Repo {
  Stream<List<UrlaubsPlan>> watchUrlaubsplaene() => watchEntries(urlaubsplanType).map((rows) => [
        for (final e in rows) ?UrlaubsPlan.parse(e.id, e.title, e.data)
      ]..sort((a, b) => a.from.compareTo(b.from)));

  Future<WorkDay?> _workDay(String iso) =>
      (db.select(db.workDays)..where((t) => t.date.equals(iso) & t.deleted.equals(false))).getSingleOrNull();

  Future<void> _setDay(String iso, {required String? Function(WorkDay?) planned, String? Function(WorkDay?)? change}) async {
    final e = await _workDay(iso);
    await saveWorkDay(iso,
        change: change != null ? change(e) : e?.change,
        planned: planned(e),
        hours: e?.hours,
        night: e?.nightMin,
        note: e?.note);
  }

  /// Legt den Plan an und trägt „Urlaub geplant“ an allen Tagen ein. Die IST-Konten bleiben unverändert.
  /// Wirft einen [StateError], wenn Tage schon geplant sind (keine Doppelplanung).
  Future<void> urlaubsplanAnlegen({
    required String name,
    required DateTime from,
    required DateTime to,
    required String art,
    required List<String> tage,
  }) async {
    for (final d in tage) {
      final e = await _workDay(d);
      if (e?.planned != null) throw StateError('Am $d ist schon Urlaub geplant.');
    }
    for (final d in tage) {
      await _setDay(d, planned: (_) => art);
    }
    String iso(DateTime x) => '${x.year.toString().padLeft(4, '0')}-${x.month.toString().padLeft(2, '0')}-${x.day.toString().padLeft(2, '0')}';
    final p = UrlaubsPlan(id: '', name: name, from: iso(from), to: iso(to), art: art, days: tage);
    await saveEntry(type: urlaubsplanType, title: name, data: p.toJson());
  }

  /// Löscht den Plan. Bei einem geplanten Plan werden seine Tage wieder frei (nur dort, wo noch seine Art geplant ist);
  /// bei einem schon genommenen Plan bleiben die Tage als genommen stehen.
  Future<PlanErgebnis> urlaubsplanLoeschen(UrlaubsPlan p) async {
    var n = 0, skipped = 0;
    if (!p.genommen) {
      for (final d in p.days) {
        final e = await _workDay(d);
        if (e?.planned == p.art) {
          await _setDay(d, planned: (_) => null);
          n++;
        } else {
          skipped++;
        }
      }
    }
    await softDelete(db.entries, p.id);
    return PlanErgebnis(n, skipped);
  }

  /// Wandelt „geplant“ in „genommen“: Die Tage werden als Dienstart eingetragen, die Planung entfällt.
  /// Tage, an denen inzwischen ein anderer Dienst eingetragen wurde, bleiben unberührt.
  Future<PlanErgebnis> urlaubsplanNehmen(UrlaubsPlan p) async {
    var n = 0, skipped = 0;
    for (final d in p.days) {
      final e = await _workDay(d);
      if (e?.change != null && e!.change != p.art) {
        skipped++;
        continue;
      }
      await _setDay(d, planned: (_) => null, change: (_) => p.art);
      n++;
    }
    await saveEntry(id: p.id, type: urlaubsplanType, title: p.name, data: p.copyWith(status: planGenommen).toJson());
    return PlanErgebnis(n, skipped);
  }
}
