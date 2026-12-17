import '../logic/sparziel.dart';
import 'reiten_repo.dart';
import 'repo.dart';

/// Sparziele beobachten (als Liste von [Sparziel]), neueste Zieldaten zuletzt.
extension SparzielRepo on Repo {
  Stream<List<Sparziel>> watchSparziele() => watchEntries(sparzielType).map((rows) => [
        for (final e in rows) ?Sparziel.parse(e.id, e.title, e.data),
      ]..sort((a, b) => a.erledigt == b.erledigt ? a.ziel.compareTo(b.ziel) : (a.erledigt ? 1 : -1)));

  Future<void> saveSparziel(Sparziel z) =>
      saveEntry(id: z.id.isEmpty ? null : z.id, type: sparzielType, title: z.name, data: z.toJson());

  Future<void> deleteSparziel(String id) => softDelete(db.entries, id);
}
