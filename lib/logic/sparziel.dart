import 'dart:convert';

import '../data/db.dart';
import 'dates.dart';
import 'finance.dart';

/// Sparziele (ab 2.50): ein Ziel mit Betrag und Datum; der Fortschritt kommt aus den Buchungen.
///
/// Zwei Arten, den Stand zu messen:
/// * [SparQuelle.ueberschuss]: Überschuss (Einnahmen − Ausgaben, über alle oder ein Konto)
///   seit dem Startdatum, plus einem Startbetrag, der schon gespart war.
/// * [SparQuelle.konto]: der aktuelle Kontostand eines Kontos (z. B. Sparkonto oder Tagesgeld).
///
/// Gespeichert als Eintrag vom Typ [sparzielType] (keine neue Tabelle, geht mit dem Abgleich).
const sparzielType = 'sparziel';

enum SparQuelle { ueberschuss, konto }

class Sparziel {
  const Sparziel({
    required this.id,
    required this.name,
    required this.betrag,
    required this.ziel,
    required this.start,
    this.quelle = SparQuelle.ueberschuss,
    this.konto,
    this.startbetrag = 0,
    this.erledigt = false,
  });

  final String id, name;

  /// Zielbetrag in Euro.
  final double betrag;

  /// Bis wann (JJJJ-MM-TT).
  final String ziel;

  /// Ab wann gezählt wird (JJJJ-MM-TT); bei [SparQuelle.konto] nur für das Tempo.
  final String start;
  final SparQuelle quelle;

  /// Bei [SparQuelle.konto] das Konto, sonst optional: nur der Überschuss dieses Kontos zählt.
  final String? konto;

  /// Schon vor dem Start gespart (nur bei [SparQuelle.ueberschuss]).
  final double startbetrag;

  /// Vom Nutzer als erledigt abgelegt (bleibt sichtbar, zählt nicht mehr in den Übersichten).
  final bool erledigt;

  static Sparziel? parse(String id, String title, String data) {
    try {
      final m = jsonDecode(data) as Map<String, dynamic>;
      final betrag = (m['betrag'] as num?)?.toDouble();
      final ziel = m['ziel'] as String?;
      final start = m['start'] as String?;
      if (betrag == null || ziel == null || start == null) return null;
      return Sparziel(
        id: id,
        name: title,
        betrag: betrag,
        ziel: ziel,
        start: start,
        quelle: m['quelle'] == 'konto' ? SparQuelle.konto : SparQuelle.ueberschuss,
        konto: (m['konto'] as String?)?.isEmpty ?? true ? null : m['konto'] as String,
        startbetrag: (m['startbetrag'] as num?)?.toDouble() ?? 0,
        erledigt: m['erledigt'] == true,
      );
    } catch (_) {
      return null;
    }
  }

  String toJson() => jsonEncode({
        'betrag': betrag,
        'ziel': ziel,
        'start': start,
        'quelle': quelle.name,
        if (konto != null) 'konto': konto,
        if (startbetrag != 0) 'startbetrag': startbetrag,
        if (erledigt) 'erledigt': true,
      });
}

/// Ampel für das Tempo.
enum SparKurs { erreicht, aufKurs, knapp, zurueck, vorbei }

/// Stand eines Sparziels an einem Tag.
class SparStand {
  const SparStand({
    required this.gespart,
    required this.betrag,
    required this.monateRest,
    required this.proMonatNoetig,
    required this.proMonatBisher,
    required this.kurs,
    required this.tageRest,
  });

  final double gespart, betrag;

  /// Verbleibende Monate bis zum Zieldatum (mit Bruchteilen, mindestens 0).
  final double monateRest;

  /// So viel muss ab jetzt je Monat dazukommen (null = schon erreicht oder Ziel vorbei).
  final double? proMonatNoetig;

  /// So viel kam seit dem Start im Schnitt je Monat dazu (null = Start erst heute).
  final double? proMonatBisher;
  final SparKurs kurs;
  final int tageRest;

  double get rest => (betrag - gespart) < 0 ? 0 : betrag - gespart;

  /// Fortschritt 0 bis 1 (für den Balken).
  double get anteil => betrag <= 0 ? 1 : (gespart / betrag).clamp(0.0, 1.0);
}

DateTime _tag(String iso) => DateTime.utc(int.parse(iso.substring(0, 4)), int.parse(iso.substring(5, 7)), int.parse(iso.substring(8, 10)));

/// Überschuss der zählenden Buchungen von [vonIso] bis [bisIso] (beide eingeschlossen), nach den
/// Regeln der Übersicht (Transfers heben sich auf, mit Konto zählen sie für dieses Konto).
double ueberschussZwischen(Iterable<Booking> all, String vonIso, String bisIso, DateTime today, {String? konto}) {
  final imZeitraum = [
    for (final b in all)
      if (b.date != null && b.date!.compareTo(vonIso) >= 0 && b.date!.compareTo(bisIso) <= 0) b
  ];
  return summarize(imZeitraum, FinFilter(account: konto), today).surplus;
}

/// Rechnet den Stand eines Ziels aus. [startsalden] = Startsalden der Konten (für [SparQuelle.konto]).
SparStand sparStand(Sparziel z, Iterable<Booking> all, Map<String, double> startsalden, DateTime today) {
  final heute = isoOf(today);
  final double gespart;
  if (z.quelle == SparQuelle.konto) {
    gespart = z.konto == null ? 0 : (balances(all, startsalden, today)[z.konto] ?? startsalden[z.konto] ?? 0);
  } else {
    gespart = z.startbetrag + (z.start.compareTo(heute) > 0 ? 0 : ueberschussZwischen(all, z.start, heute, today, konto: z.konto));
  }
  final t = DateTime.utc(today.year, today.month, today.day);
  final tageRest = daysBetween(t, _tag(z.ziel));
  final tageSeitStart = daysBetween(_tag(z.start), t);
  final monateRest = tageRest <= 0 ? 0.0 : tageRest / 30.4375;
  final rest = z.betrag - gespart;
  final double? noetig = rest <= 0 || tageRest <= 0 ? null : rest / (monateRest < 1 ? 1 : monateRest);
  // Tempo bisher: was seit dem Start dazukam (ohne Startbetrag), je Monat.
  final dazu = z.quelle == SparQuelle.konto ? null : gespart - z.startbetrag;
  final double? bisher = (dazu == null || tageSeitStart < 1) ? null : dazu / (tageSeitStart / 30.4375 < 1 ? 1 : tageSeitStart / 30.4375);
  final SparKurs kurs;
  if (rest <= 0) {
    kurs = SparKurs.erreicht;
  } else if (tageRest <= 0) {
    kurs = SparKurs.vorbei;
  } else if (bisher == null) {
    // Ohne Tempo (Kontostand oder Start heute): nach Zeitanteil beurteilen.
    final gesamt = daysBetween(_tag(z.start), _tag(z.ziel));
    final sollAnteil = gesamt <= 0 ? 1.0 : (tageSeitStart / gesamt).clamp(0.0, 1.0);
    final ist = z.betrag <= 0 ? 1.0 : gespart / z.betrag;
    kurs = ist >= sollAnteil ? SparKurs.aufKurs : (ist >= sollAnteil * 0.8 ? SparKurs.knapp : SparKurs.zurueck);
  } else {
    kurs = bisher >= noetig! ? SparKurs.aufKurs : (bisher >= noetig * 0.8 ? SparKurs.knapp : SparKurs.zurueck);
  }
  return SparStand(
    gespart: gespart,
    betrag: z.betrag,
    monateRest: monateRest,
    proMonatNoetig: noetig,
    proMonatBisher: bisher,
    kurs: kurs,
    tageRest: tageRest,
  );
}

/// Kurzer Text zum Kurs, für Ampel und Rückblick.
String kursText(SparKurs k) => switch (k) {
      SparKurs.erreicht => 'Ziel erreicht',
      SparKurs.aufKurs => 'auf Kurs',
      SparKurs.knapp => 'knapp',
      SparKurs.zurueck => 'hinter dem Plan',
      SparKurs.vorbei => 'Zieldatum vorbei',
    };

/// Ampelstufe wie [AmpelChip]: 0 grün, 1 gelb, 2 orange, 3 rot.
int kursStufe(SparKurs k) => switch (k) {
      SparKurs.erreicht || SparKurs.aufKurs => 0,
      SparKurs.knapp => 1,
      SparKurs.zurueck => 2,
      SparKurs.vorbei => 3,
    };
