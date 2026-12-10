import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/data/repo.dart';
import 'package:eigene_app/data/urlaubsplan_repo.dart';
import 'package:eigene_app/data/work_repo.dart';
import 'package:eigene_app/features/arbeit/work_scope.dart';
import 'package:eigene_app/logic/urlaubsplan.dart';
import 'package:eigene_app/logic/nav_layout.dart';
import 'package:flutter_test/flutter_test.dart';

// Alle Daten in diesen Tests sind erfunden.

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<WorkData> lade(Repo repo) async {
    final es = await repo.watchWorkEntries().first;
    final ds = await repo.watchWorkDays().first;
    return WorkData(buildWorkConfig(es), dayEntriesOf(ds), DateTime(2026, 6, 1), es);
  }

  test('Urlaubsplan: Vorschau, Anlegen, keine Doppelplanung, Nehmen, Löschen', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    var data = await lade(repo);
    final tage = planTage(data, DateTime(2026, 7, 6), DateTime(2026, 7, 10), {1, 2, 3, 4, 5, 6, 7}, false);
    expect(tage, hasLength(5));
    final v = planVorschau(data, tage, 'Urlaub');
    expect(v.belegt, isEmpty);
    expect(v.jahre.single.year, 2026);
    expect(v.jahre.single.standNachher, lessThanOrEqualTo(v.jahre.single.standVorher));
    expect(v.jahre.single.minuten, greaterThan(0));
    // Ohne Urlaubsanspruch im Jahr wäre der Urlaub überzogen (Konto bleibt bei 0, die Überziehung wird gemeldet).
    expect(v.ueberzogen, isTrue);

    await repo.urlaubsplanAnlegen(name: 'Sommer', from: DateTime(2026, 7, 6), to: DateTime(2026, 7, 10), art: 'Urlaub', tage: tage);
    data = await lade(repo);
    expect(tage.every((d) => data.entries[d]?.planned == 'Urlaub'), isTrue);
    final plaene = await repo.watchUrlaubsplaene().first;
    expect(plaene.single.name, 'Sommer');
    expect(plaene.single.days, tage);

    // Doppelplanung wird gemeldet und abgelehnt
    expect(planVorschau(data, tage, 'Urlaub').belegt, tage);
    await expectLater(repo.urlaubsplanAnlegen(name: 'Nochmal', from: DateTime(2026, 7, 6), to: DateTime(2026, 7, 10), art: 'Urlaub', tage: tage), throwsStateError);

    // Genommen: Tage werden zu Dienstart, Planung entfällt
    final r = await repo.urlaubsplanNehmen(plaene.single);
    expect(r.geaendert, 5);
    data = await lade(repo);
    expect(data.entries[tage.first]?.change, 'Urlaub');
    expect(data.entries[tage.first]?.planned, isNull);
    expect((await repo.watchUrlaubsplaene().first).single.genommen, isTrue);

    // Genommenen Plan löschen lässt die Tage stehen
    await repo.urlaubsplanLoeschen((await repo.watchUrlaubsplaene().first).single);
    data = await lade(repo);
    expect(data.entries[tage.first]?.change, 'Urlaub');
    expect(await repo.watchUrlaubsplaene().first, isEmpty);
    await db.close();
  });

  test('Geplanten Plan löschen nimmt die Tage zurück', () async {
    final db = AppDatabase.memory();
    final repo = await Repo.open(db);
    var data = await lade(repo);
    final tage = planTage(data, DateTime(2026, 8, 3), DateTime(2026, 8, 7), {1, 2, 3, 4, 5}, true);
    await repo.urlaubsplanAnlegen(name: 'Kurz', from: DateTime(2026, 8, 3), to: DateTime(2026, 8, 7), art: 'Urlaub', tage: tage);
    await repo.urlaubsplanLoeschen((await repo.watchUrlaubsplaene().first).single);
    data = await lade(repo);
    expect(tage.any((d) => data.entries[d]?.planned != null), isFalse);
    await db.close();
  });

  test('Navigationsreihenfolge: lesen, ordnen, Fehler abfangen', () {
    expect(NavLayout.parse(null).order, NavLayout.standardOrder);
    final l = NavLayout.parse('5,5,99,x,0');
    expect(l.order.take(2), [5, 0]);
    expect(l.order.toSet(), {for (var i = 0; i < NavLayout.count; i++) i});
    expect(l.unten, hasLength(4));
    final m = NavLayout.standard.moved(5, 1); // Sport rutscht aus der unteren Leiste ins Menü „Mehr“
    expect(m.unten, [0, 6, 7, 1]);
    expect(m.mehr.first, 5);
    expect(NavLayout.parse(m.encode()).order, m.order);
    expect(NavLayout.standard.moved(0, -1).order, NavLayout.standardOrder);
  });
}
