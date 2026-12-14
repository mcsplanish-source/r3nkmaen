import 'dates.dart';
import 'work.dart';

/// Abgleich eines Zeitkontos mit dem Zeitnachweis (wie der Kontenabgleich bei den Finanzen).
/// Es wird nichts verändert: Das Ergebnis nennt Stand, Differenz und mögliche Ursachen.
class KontoAbgleich {
  KontoAbgleich(this.konto, this.day, this.berechnet, this.zeitnachweis, this.causes, this.recent, [this.nachMonatssoll]);
  final String konto;
  final DateTime day;

  /// Stand laut Programm am Ende des Stichtags.
  final int berechnet;

  /// Stand laut Zeitnachweis, wie eingetragen.
  final int zeitnachweis;
  final List<String> causes;

  /// Letzte Bewegungen des Kontos bis zum Stichtag, neueste zuerst.
  final List<String> recent;

  /// Zeitnachweis minus Programm: Diesen Wert müsste eine Korrektur haben.
  int get diff => zeitnachweis - berechnet;
  bool get matches => diff == 0;

  /// Nur Stundenkonto: Stand am Stichtag, wenn das volle Monatssoll schon am Monatsersten abgezogen ist.
  /// Zusätzlicher Vergleichswert; [berechnet] und [diff] bleiben die maßgebliche Rechnung.
  final int? nachMonatssoll;

  /// Zeitnachweis minus Stand abzüglich Monatssoll, null bei anderen Konten.
  int? get diffNachMonatssoll => nachMonatssoll == null ? null : zeitnachweis - nachMonatssoll!;

  /// Der Zeitnachweis zeigt den Stand abzüglich Monatssoll, und der stimmt mit dem Programm überein.
  bool get matchesNachMonatssoll => !matches && diffNachMonatssoll == 0;
}

String _d(DateTime d) => '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

/// Ab dieser Abweichung gilt eine Differenz oder Korrektur als groß.
int grosseAbweichung(WorkConfig c, String konto) => konto == 'Stundenkonto' ? 40 * 60 : 3 * c.tagessoll;

/// Vergleicht den Stand laut Zeitnachweis mit dem Programm und nennt mögliche Ursachen.
KontoAbgleich kontoAbgleich(WorkCalc calc, String konto, DateTime day, int zeitnachweis) {
  final c = calc.config;
  final y = calc.year(day.year);
  final berechnet = calc.standAm(konto, day);
  final diff = zeitnachweis - berechnet;
  final abs = diff.abs();
  final causes = <String>[];
  final from = addDays(day, -62);
  bool inWindow(DateTime d) => !d.isAfter(day) && !d.isBefore(from);
  final days = [for (final x in y.days) if (inWindow(x.date)) x].reversed.toList();
  if (day.month <= 2 && day.year > 2000) {
    // Fenster reicht ins Vorjahr
    final py = calc.year(day.year - 1);
    days.addAll([for (final x in py.days) if (inWindow(x.date)) x].reversed);
  }
  bool urlaubKonto = konto == 'Urlaub' || konto == 'Zusatzurlaub';
  String bucketOf(String k) => urlaubKonto ? 'Urlaub' : k;

  final recent = <String>[];
  if (konto == 'Stundenkonto') {
    for (final x in days) {
      if (x.ist == 0 && x.soll == 0) continue;
      recent.add('${_d(x.date)}  ${x.dienst}  Ist ${hhmm(x.ist)} · Soll ${hhmm(x.soll)} · ${hhmm(x.ist - x.soll, sign: true)}');
      if (recent.length >= 10) break;
    }
  } else {
    for (final x in days) {
      if (x.bucket == bucketOf(konto)) recent.add('${_d(x.date)}  ${x.dienst}  ${hhmm(-x.bucketMin, sign: true)}');
      if (recent.length >= 10) break;
    }
  }

  if (diff != 0) {
    if (berechnet != 0 && zeitnachweis == -berechnet) {
      causes.add('Vorzeichen vertauscht? Eingetragen ist ${hhmm(zeitnachweis)}, das Programm rechnet ${hhmm(berechnet)}.');
    }
    // Anderer Stichtag?
    final monatsEnde = DateTime(day.year, day.month, 0);
    if (monatsEnde.year == day.year && calc.standAm(konto, monatsEnde) == zeitnachweis) {
      causes.add('Der Wert entspricht genau dem Stand am ${_d(monatsEnde)}. Ist der Zeitnachweis vom Vormonat? Dann bitte den Stichtag ändern.');
    }
    if (konto == 'Stundenkonto') {
      final rest = calc.restSollImMonat(day);
      if (rest > 0 && berechnet - rest == zeitnachweis) {
        causes.add('Der Wert entspricht dem Stand, wenn das volle Monatssoll schon zum Monatsbeginn abgezogen ist '
            '(${hhmm(berechnet - rest)}). So zeigen manche Zeitnachweise den laufenden Monat; dann ist keine Korrektur nötig.');
      }
    }
    if (konto == 'Urlaub' || konto == 'Zusatzurlaub') {
      final u = calc.urlaubAm(day);
      if (u.$1 + u.$2 == zeitnachweis) {
        causes.add('Der Wert entspricht Urlaub und Zusatzurlaub zusammen (${hhmm(u.$1)} + ${hhmm(u.$2)}). Zeigt der Zeitnachweis beides in einer Zahl?');
      }
      final pending = days.where((x) => x.plannedBucket == 'Urlaub').toList();
      final pendingMin = pending.fold(0, (a, x) => a + x.plannedMin);
      if (pending.isNotEmpty) {
        causes.add(pendingMin == -diff
            ? 'Die ${pending.length} als geplant eingetragenen Urlaubstage bis zum Stichtag ergeben genau die Differenz (${hhmm(pendingMin)}). Sind sie schon genommen? Dann im Kalender auf „Urlaub“ umstellen.'
            : 'Bis zum Stichtag sind ${pending.length} Urlaubstage nur als geplant eingetragen (${hhmm(pendingMin)}). Im Zeitnachweis sind sie vielleicht schon abgezogen.');
      }
    }
    // Einzelne Tage, die genau der Differenz entsprechen
    var hits = 0;
    for (final x in days) {
      if (hits >= 3) break;
      if (konto == 'Stundenkonto') {
        final v = x.ist - x.soll;
        if (x.ist != 0 && (x.ist == abs || (v != 0 && v.abs() == abs))) {
          causes.add('Der Tag ${_d(x.date)} (${x.dienst}, Ist ${hhmm(x.ist)}) entspricht genau der Differenz. Fehlt er im Zeitnachweis oder ist er dort anders eingetragen?');
          hits++;
        }
      } else if (x.bucket == bucketOf(konto) && x.bucketMin == abs) {
        causes.add('Der Tag ${_d(x.date)} (${x.dienst}, ${hhmm(x.bucketMin)}) entspricht genau der Differenz. Ist er im Zeitnachweis schon abgezogen?');
        hits++;
      }
    }
    // Zuführungen
    for (final t in c.transfers) {
      if (t.date.year != day.year || t.date.isAfter(day) || t.minutes.abs() != abs) continue;
      if (konto == 'Stundenkonto' || t.konto == konto) {
        causes.add('Die Zuführung vom ${_d(t.date)} (${t.konto}, ${hhmm(t.minutes)}) entspricht genau der Differenz. Ist sie im Zeitnachweis schon gebucht?');
      }
    }
    // Frühere Korrekturen
    for (final k in c.aktiveKorrekturen) {
      if (k.konto != konto || k.date.year != day.year || k.date.isAfter(day)) continue;
      if (k.minutes.abs() == abs) {
        causes.add('Die Korrektur vom ${_d(k.date)} über ${hhmm(k.minutes, sign: true)} („${k.note}“) entspricht genau der Differenz. Doppelt gebucht oder schon im Zeitnachweis enthalten?');
      } else if (2 * k.minutes.abs() == abs) {
        causes.add('Die Differenz ist doppelt so groß wie die Korrektur vom ${_d(k.date)} über ${hhmm(k.minutes, sign: true)}. Falsches Vorzeichen?');
      }
    }
    if (konto == 'Stundenkonto' && y.kappung > 0 && y.kappungDate != null && !day.isBefore(y.kappungDate!) && y.kappung == abs) {
      causes.add('Die Kappung am ${_d(y.kappungDate!)} über ${hhmm(y.kappung)} entspricht genau der Differenz. Rechnet der Zeitnachweis die Kappung anders?');
    }
    if (day.isAfter(DateTime.now())) {
      causes.add('Der Stichtag liegt in der Zukunft. Das Programm rechnet dann mit dem Dienstplan, nicht mit tatsächlichen Zeiten.');
    }
    if (abs >= grosseAbweichung(c, konto)) {
      causes.add('Große Abweichung (${hhmm(abs)}). Bitte Stichtag, Konto und Vorzeichen prüfen, bevor Sie eine Korrektur buchen.');
    }
    if (causes.isEmpty) {
      causes.add('Keine eindeutige Ursache gefunden. Vergleichen Sie die letzten Einträge unten mit dem Zeitnachweis.');
    }
  }
  return KontoAbgleich(konto, day, berechnet, zeitnachweis, causes, recent,
      konto == 'Stundenkonto' ? calc.stundenNachMonatssollAm(day) : null);
}

/// Hinweise vor dem Speichern einer Korrektur. Leere Liste: unauffällig.
List<String> korrekturPruefen(WorkCalc calc, String konto, DateTime day, int minutes, {DateTime? heute}) {
  final c = calc.config;
  final out = <String>[];
  final today = heute ?? DateTime.now();
  if (minutes.abs() >= grosseAbweichung(c, konto)) {
    out.add('Die Korrektur ist ungewöhnlich groß (${hhmm(minutes, sign: true)}).');
  }
  if (DateTime(day.year, day.month, day.day).isAfter(DateTime(today.year, today.month, today.day))) {
    out.add('Das Datum liegt in der Zukunft. Die Korrektur zählt erst ab diesem Tag.');
  }
  final vorher = calc.standAm(konto, day);
  final nachher = vorher + minutes;
  if (konto != 'Stundenkonto' && nachher < 0) {
    out.add('Das Konto stünde danach im Minus (${hhmm(nachher)} statt ${hhmm(vorher)}).');
  }
  if (vorher != 0 && minutes == -2 * vorher) {
    out.add('Die Korrektur dreht nur das Vorzeichen des Stands um (${hhmm(vorher)} → ${hhmm(nachher)}). Ist das gewollt?');
  }
  for (final k in c.aktiveKorrekturen) {
    if (k.konto != konto) continue;
    if (k.minutes == minutes && k.date == day) {
      out.add('Am ${_d(k.date)} gibt es schon eine gleiche Korrektur („${k.note}“). Doppelt?');
    } else if (k.minutes == -minutes) {
      out.add('Die Korrektur hebt die Korrektur vom ${_d(k.date)} („${k.note}“) auf. Wäre Stornieren dort klarer?');
    }
  }
  return out;
}

/// Hinweise vor dem Speichern einer Zuführung aus dem Stundenkonto in ein anderes Konto.
/// [ohne]: Minuten einer bisherigen Fassung derselben Zuführung (beim Ändern), sonst 0.
List<String> zufuehrungPruefen(WorkCalc calc, DateTime day, String konto, int minutes, {int ohne = 0, DateTime? ohneAm}) {
  final out = <String>[];
  var stunden = calc.standAm('Stundenkonto', day);
  if (ohne != 0 && ohneAm != null && ohneAm.year == day.year && !ohneAm.isAfter(day)) stunden += ohne;
  if (minutes < 0) {
    out.add('Eine negative Zuführung bucht ${hhmm(-minutes)} aus „$konto“ zurück ins Stundenkonto. Ist das gewollt?');
  } else if (minutes > stunden) {
    out.add('Die Zuführung (${hhmm(minutes)}) ist größer als das Stundenkonto am ${_d(day)} (${hhmm(stunden)}). '
        'Danach stünde das Stundenkonto bei ${hhmm(stunden - minutes)}.');
  }
  if (minutes.abs() >= grosseAbweichung(calc.config, 'Stundenkonto') * 2) {
    out.add('Die Zuführung ist ungewöhnlich groß (${hhmm(minutes)}).');
  }
  return out;
}
