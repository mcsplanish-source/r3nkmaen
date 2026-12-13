import 'package:eigene_app/data/db.dart';
import 'package:eigene_app/logic/leistung.dart';
import 'package:flutter_test/flutter_test.dart';

// Alle Daten in diesen Tests sind erfunden.

SportRun lauf(String d, double km, int sec) => SportRun(
    id: '$d$km', updatedAt: 1, updatedBy: 'x', deleted: false, createdAt: 1, date: d, km: km, seconds: sec, state: 'erledigt');

SportMetric bz(String art, String d, double sek, String quelle) => SportMetric(
    id: '$art$d$quelle', updatedAt: 1, updatedBy: 'x', deleted: false, createdAt: 1, date: d, kind: art, value: sek, source: quelle);

void main() {
  // 10,2 km in 60:00 (mit Ein- und Auslaufen): anteilig 10 km = 58:49
  final laeufe = [lauf('2026-12-01', 10.2, 3600)];
  const tag = '2026-12-13';

  test('Automatisch: Trainingszeit aus dem Lauf', () {
    final s = leistungsstand(tag: tag, profil: const Profil(), werte: const [], laeufe: laeufe);
    expect(s.bestzeitTraining['bestzeit_10']!.sekunden, closeTo(3529.4, 0.5));
  });

  test('Von Hand eingetragene Trainingszeit ersetzt die automatische, auch wenn sie langsamer ist', () {
    final s = leistungsstand(
        tag: tag, profil: const Profil(), werte: [bz('bestzeit_10', '2026-12-05', 2700, 'Training')], laeufe: laeufe);
    expect(s.bestzeitTraining['bestzeit_10']!.sekunden, 2700);
    expect(s.bestzeitWettkampf, isEmpty);
    expect(s.bestzeiten['bestzeit_10']!.sekunden, 2700);
  });

  test('Automatik aus: nur Handeinträge zählen', () {
    const aus = Profil(trainingAuto: false);
    final ohne = leistungsstand(tag: tag, profil: aus, werte: const [], laeufe: laeufe);
    expect(ohne.bestzeitTraining, isEmpty);
    final mit = leistungsstand(tag: tag, profil: aus, werte: [bz('bestzeit_10', '2026-12-05', 2700, 'Training')], laeufe: laeufe);
    expect(mit.bestzeitTraining['bestzeit_10']!.sekunden, 2700);
  });

  test('Wettkampf und Training getrennt, die schnellere gilt insgesamt', () {
    final s = leistungsstand(
        tag: tag,
        profil: const Profil(),
        werte: [bz('bestzeit_10', '2026-10-01', 2640, 'Wettkampf'), bz('bestzeit_10', '2026-12-05', 2700, 'Training')],
        laeufe: laeufe);
    expect(s.bestzeitWettkampf['bestzeit_10']!.sekunden, 2640);
    expect(s.bestzeitTraining['bestzeit_10']!.sekunden, 2700);
    expect(s.bestzeiten['bestzeit_10']!.sekunden, 2640);
  });

  test('Profil liest den Schalter aus den Einstellungen', () {
    expect(Profil.fromSettings(const {}).trainingAuto, isTrue);
    expect(Profil.fromSettings(const {Profil.keyTrainingAuto: '0'}).trainingAuto, isFalse);
  });
}
