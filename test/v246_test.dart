import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/logic/finance.dart';
import 'package:eigene_app/logic/vergleich.dart';
import 'package:eigene_app/ui/theme.dart';
import 'package:eigene_app/ui/vergleich_widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// Alle Daten in diesen Tests sind erfunden.

Booking b(String id, String date, double amt, String kind, {String acc = 'Giro', String cat = 'Essen', bool oneOff = false}) => Booking(
      id: id, updatedAt: 0, updatedBy: '', deleted: false, createdAt: 0, origin: '',
      date: date, year: int.parse(date.substring(0, 4)), account: acc, toAccount: null, category: cat,
      subcategory: '', note: null, amount: amt, kind: kind, source: 'app', oneOff: oneOff, at: null, description: null,
      horseId: null, // ignore: avoid_redundant_argument_values
    );

SportRun run(String d, double km, int sec) => SportRun(
    id: 'r$d$km', updatedAt: 1, updatedBy: 'x', deleted: false, createdAt: 1, state: 'erledigt', date: d, km: km, seconds: sec);
SportSet set(String d, double kg, int reps) => SportSet(
    id: 's$d$kg', updatedAt: 1, updatedBy: 'x', deleted: false, createdAt: 1, state: 'erledigt', date: d, exercise: 'Kreuzheben', kg: kg, reps: reps);

void main() {
  final today = DateTime(2026, 12, 17);
  final all = [
    b('1', '2025-03-01', 2000, kindIncome, cat: 'Gehalt'),
    b('2', '2025-03-05', 500, kindExpense, cat: 'Miete'),
    b('3', '2025-04-05', 100, kindExpense, cat: 'Essen'),
    b('4', '2026-03-01', 2200, kindIncome, cat: 'Gehalt'),
    b('5', '2026-03-05', 500, kindExpense, cat: 'Miete'),
    b('6', '2026-03-09', 300, kindExpense, cat: 'Essen'),
    b('7', '2026-05-09', 50, kindExpense, cat: 'Reisen'),
  ];

  group('Finanzen', () {
    test('Jahre gegeneinander', () {
      final a = finZeitraum(all, const Zeitraum(2026), today);
      final bb = finZeitraum(all, const Zeitraum(2025), today);
      final z = finanzZeilen(a, bb);
      final ausgaben = z.firstWhere((r) => r.label == 'Ausgaben');
      expect(ausgaben.a, 850);
      expect(ausgaben.b, 600);
      expect(ausgaben.diff, 250);
      expect(ausgaben.prozent, closeTo(250 / 600, 1e-9));
      expect(ausgaben.urteil, -1); // mehr Ausgaben = schlechter
      final ueber = z.firstWhere((r) => r.label == 'Überschuss');
      expect(ueber.a, 1350);
      expect(ueber.urteil, -1); // 1350 gegen 1400
    });

    test('Monate gegeneinander', () {
      final a = finZeitraum(all, const Zeitraum(2026, 3), today);
      final bb = finZeitraum(all, const Zeitraum(2025, 3), today);
      expect(a.expenses, 800);
      expect(bb.expenses, 500);
      expect(const Zeitraum(2026, 3).label, 'März 2026');
    });

    test('Kategorien: größte zuerst, fehlende Kategorie zählt 0', () {
      final a = finZeitraum(all, const Zeitraum(2026), today);
      final bb = finZeitraum(all, const Zeitraum(2025), today);
      final k = kategorienVergleich(a, bb);
      expect(k.map((r) => r.label).toList(), ['Miete', 'Essen', 'Reisen']);
      expect(k.last.b, 0);
      expect(k.last.prozent, isNull); // B = 0: keine Prozentangabe
    });

    test('Monatsreihe und leerer Zeitraum', () {
      final r = finMonate(all, 2026, 'Ausgaben', today);
      expect(r.length, 12);
      expect(r[2], 800);
      expect(r[4], 50);
      expect(finMonate(all, 2020, 'Überschuss', today), List.filled(12, 0.0));
      final leer = finanzZeilen(finZeitraum(all, const Zeitraum(2020), today), finZeitraum(all, const Zeitraum(2021), today));
      expect(leer, isEmpty);
    });

    test('Zeitraum ohne Buchungen hat keinen Wert, keine Veränderung', () {
      final z = finanzZeilen(finZeitraum(all, const Zeitraum(2026), today), finZeitraum(all, const Zeitraum(2024), today));
      final e = z.first;
      expect(e.b, isNull);
      expect(e.diff, isNull);
      expect(vergleichFazit(z, '2026', '2024'), contains('keine Daten'));
    });

    test('Fazit nennt die größten Veränderungen', () {
      final z = finanzZeilen(finZeitraum(all, const Zeitraum(2026), today), finZeitraum(all, const Zeitraum(2025), today));
      final t = vergleichFazit(z, '2026', '2025');
      expect(t, contains('Ausgaben'));
      expect(t, contains('mehr'));
    });
  });

  group('Sport', () {
    final runs = [run('2026-01-02', 10, 3600), run('2026-02-03', 5, 1500), run('2025-01-10', 8, 3000)];
    final sets = [set('2026-01-02', 50, 10), set('2025-01-10', 40, 10)];

    SportSumme sum(Zeitraum z) => sportZeitraum(z, runs: runs, sets: sets, others: const [], rides: const []);

    test('Jahr gegen Jahr', () {
      final a = sum(const Zeitraum(2026)), bb = sum(const Zeitraum(2025));
      expect(a.laeufe, 2);
      expect(a.laufKm, 15);
      expect(bb.laufKm, 8);
      final z = sportZeilen(a, bb);
      final km = z.firstWhere((r) => r.label == 'Laufkilometer');
      expect(km.diff, 7);
      expect(km.urteil, 1);
      final pace = z.firstWhere((r) => r.label == 'Ø Pace');
      expect(pace.a, closeTo(340, 0.01));
      expect(pace.b, closeTo(375, 0.01));
      expect(pace.urteil, 1); // schneller (kleinere Zahl) ist besser
    });

    test('Monat gegen Monat', () {
      final a = sum(const Zeitraum(2026, 1)), bb = sum(const Zeitraum(2026, 2));
      expect(a.laufKm, 10);
      expect(a.krafttage, 1);
      expect(bb.laufKm, 5);
      expect(bb.krafttage, 0);
    });

    test('Monatsreihe, Jahre und leer', () {
      final r = sportMonate(2026, 'Laufkilometer', runs: runs, sets: sets, others: const [], rides: const []);
      expect(r[0], 10);
      expect(r[1], 5);
      expect(sportJahre(runs, sets, const [], const []), [2025, 2026]);
      expect(sportZeilen(sum(const Zeitraum(2019)), sum(const Zeitraum(2018))), isEmpty);
    });
  });

  group('Farben', () {
    double kontrast(c1, c2) {
      final a = c1.computeLuminance() as double, b2 = c2.computeLuminance() as double;
      return ((a > b2 ? a : b2) + 0.05) / ((a > b2 ? b2 : a) + 0.05);
    }

    test('Beide Reihen sind in jedem Farbschema auf der Karte lesbar und unterscheidbar', () {
      final alt = AppColors.current;
      addTearDown(() => AppColors.use(alt));
      for (final p in Palette.alle) {
        AppColors.use(p);
        final f = vergleichFarben();
        expect(kontrast(f.a, p.card), greaterThan(2.5), reason: '${p.id}: A auf Karte');
        expect(kontrast(f.b, p.card), greaterThan(2.5), reason: '${p.id}: B auf Karte');
        expect(f.a == f.b, isFalse, reason: p.id);
        expect(kontrast(f.a, f.b), greaterThan(1.2), reason: '${p.id}: A gegen B');
      }
    });
  });
}
