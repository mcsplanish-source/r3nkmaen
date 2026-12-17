import '../data/db.dart';
import 'dates.dart';
import 'finance.dart';

/// Ein Vorschlag für das Buchungsformular: Kategorie mit Unterkategorie.
class KatVorschlag {
  const KatVorschlag(this.kategorie, this.unter, {this.anzahl = 0});
  final String kategorie;
  final String? unter;

  /// Wie oft die Kombination im letzten Jahr gebucht wurde.
  final int anzahl;

  String get text => unter == null || unter!.isEmpty ? kategorie : '$kategorie › $unter';

  @override
  bool operator ==(Object other) => other is KatVorschlag && other.kategorie == kategorie && other.unter == unter;
  @override
  int get hashCode => Object.hash(kategorie, unter);
}

/// Zuletzt und häufig benutzte Kategorien für eine neue Buchung der Art [kind]
/// (Ausgabe oder Einnahme): erst die [zuletzt] jüngsten verschiedenen Kombinationen,
/// dann die häufigsten der letzten 365 Tage, zusammen höchstens [max].
/// [sichtbar] sind die Kategorien, die in der Auswahlliste stehen (ausgeblendete fallen weg).
List<KatVorschlag> kategorieVorschlaege(
  List<Booking> buchungen, {
  required String kind,
  required DateTime heute,
  Set<String>? sichtbar,
  int zuletzt = 3,
  int max = 6,
}) {
  if (kind == kindTransfer) return const [];
  final passend = buchungen
      .where((b) =>
          b.kind == kind &&
          (b.category ?? '').isNotEmpty &&
          (sichtbar == null || sichtbar.contains(b.category)))
      .toList()
    ..sort((a, b) {
      final d = (b.date ?? '').compareTo(a.date ?? '');
      return d != 0 ? d : (b.at ?? '').compareTo(a.at ?? '');
    });
  final heuteIso = _iso(heute);
  final abIso = _iso(addDays(heute, -365));
  final zaehler = <KatVorschlag, int>{};
  for (final b in passend) {
    if ((b.date ?? '').compareTo(abIso) < 0 || (b.date ?? '').compareTo(heuteIso) > 0) continue;
    final k = KatVorschlag(b.category!, _leer(b.subcategory));
    zaehler[k] = (zaehler[k] ?? 0) + 1;
  }
  final out = <KatVorschlag>[];
  void add(KatVorschlag k) {
    if (out.length < max && !out.contains(k)) out.add(KatVorschlag(k.kategorie, k.unter, anzahl: zaehler[k] ?? 0));
  }

  // Zuletzt: nur Buchungen bis heute (keine vorausgeplanten Regelbuchungen).
  for (final b in passend) {
    if (out.length >= zuletzt) break;
    if ((b.date ?? '').compareTo(heuteIso) > 0) continue;
    add(KatVorschlag(b.category!, _leer(b.subcategory)));
  }
  final haeufig = zaehler.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  for (final e in haeufig) {
    add(e.key);
  }
  return out;
}

String? _leer(String? s) => s == null || s.trim().isEmpty ? null : s;

String _iso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
