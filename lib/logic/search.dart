import '../data/db.dart';

/// Zu welchem Bereich (Filter) eine Trefferart gehört.
const searchAreas = ['Kalender', 'Finanzen', 'Reiten', 'Sport', 'Arbeit', 'Haushalt', 'Aufgaben', 'Notizen', 'Hilfe'];

const _areaOfGroup = {
  'Buchungen': 'Finanzen',
  'Pferde': 'Reiten',
  'Pferde-Gesundheit': 'Reiten',
  'Pferdekalender': 'Reiten',
  'Tagesnotizen': 'Reiten',
  'Checklisten': 'Reiten',
  'Reiteinheiten': 'Reiten',
  'Wissen': 'Reiten',
  'Aufgaben': 'Aufgaben',
  'Übungen': 'Sport',
  'Läufe': 'Sport',
  'Körperwerte': 'Sport',
  'Regelbuchungen': 'Finanzen',
  'Fixkosten': 'Finanzen',
  'Budgets': 'Finanzen',
  'Anderer Sport': 'Sport',
  'Arbeitstage': 'Arbeit',
  'Termine': 'Kalender',
  'Fahrzeug': 'Haushalt',
  'Arzt & Versicherung': 'Haushalt',
  'Notizen': 'Notizen',
  'Hilfe': 'Hilfe',
};

class SearchHit {
  const SearchHit(this.group, this.title, this.subtitle, this.table, this.id);
  final String group; // Trefferart
  final String title, subtitle;
  final String table, id; // für „Eintrag öffnen“
  String get area => _areaOfGroup[group] ?? group;
}

/// Ein durchsuchbarer Eintrag aus einem Bereich ohne eigene Suchlogik.
class SearchDoc {
  const SearchDoc(this.group, this.title, this.subtitle, this.table, this.id, this.text, {this.date, this.amount});
  final String group, title, subtitle, table, id;
  final String text; // Volltext
  final String? date; // JJJJ-MM-TT (für die Datumssuche)
  final double? amount; // Betrag (für die Betragssuche)
}

const _monthNames = [
  'januar', 'februar', 'märz', 'april', 'mai', 'juni', 'juli', 'august', 'september', 'oktober', 'november', 'dezember'
];

/// Erkennt Datumsangaben („12.03.2026“, „12.3.“, „03.2026“, „März 2026“, „2026-03“)
/// und liefert das Bruchstück des ISO-Datums, das im Datum vorkommen muss.
String? dateNeedle(String q) {
  q = q.trim().toLowerCase();
  String two(int n) => n.toString().padLeft(2, '0');
  var m = RegExp(r'^(\d{1,2})\.(\d{1,2})\.(\d{4})$').firstMatch(q);
  if (m != null) return '${m[3]}-${two(int.parse(m[2]!))}-${two(int.parse(m[1]!))}';
  m = RegExp(r'^(\d{1,2})\.(\d{1,2})\.?$').firstMatch(q);
  if (m != null && int.parse(m[2]!) <= 12 && int.parse(m[1]!) <= 31 && q.endsWith('.')) return '-${two(int.parse(m[2]!))}-${two(int.parse(m[1]!))}';
  m = RegExp(r'^(\d{1,2})\.(\d{4})$').firstMatch(q);
  if (m != null) return '${m[2]}-${two(int.parse(m[1]!))}';
  m = RegExp(r'^(\d{4})-(\d{2})(-\d{2})?$').firstMatch(q);
  if (m != null) return q;
  m = RegExp(r'^([a-zäöü]+)\.? (\d{4})$').firstMatch(q);
  if (m != null) {
    final i = _monthNames.indexWhere((n) => n == m![1] || (m[1]!.length >= 3 && n.startsWith(m[1]!)));
    if (i >= 0) return '${m[2]}-${two(i + 1)}';
  }
  return null;
}

/// Erkennt Beträge mit Dezimalstellen („45,90“, „45.9“); sonst null.
double? amountQuery(String q) {
  final m = RegExp(r'^[-+]?\d+[.,]\d{1,2}$').firstMatch(q.trim());
  return m == null ? null : double.tryParse(q.trim().replaceAll(',', '.'));
}

bool _amountIs(double? a, double? q) => a != null && q != null && (a.abs() - q.abs()).abs() < 0.005;

bool _has(String? text, String q) => text != null && text.toLowerCase().contains(q);

/// Sucht (ohne Groß-/Kleinschreibung) in Buchungen, Pferden, Aufgaben, Übungen und Einheiten.
List<SearchHit> searchAll(
  String query, {
  required Iterable<Booking> bookings,
  required Iterable<Horse> horses,
  required Iterable<Task> tasks,
  required Iterable<SportSet> sets,
  required Iterable<Ride> rides,
  Iterable<SearchDoc> extra = const [],
  int perGroup = 25,
}) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return const [];
  final out = <SearchHit>[];
  final horseName = {for (final h in horses) h.id: h.name};
  final dn = dateNeedle(q), aq = amountQuery(q);
  bool dateHit(String? d) => dn != null && d != null && d.contains(dn);

  for (final b in bookings.where((b) => !b.deleted).where((b) =>
      dateHit(b.date) || _amountIs(b.amount, aq) || _has(b.note, q) || _has(b.category, q) || _has(b.subcategory, q) || _has(b.description, q) || _has(b.account, q)).take(perGroup)) {
    out.add(SearchHit('Buchungen', [b.category, b.note].where((x) => (x ?? '').isNotEmpty).join(' · '),
        '${b.date ?? 'ohne Datum'} · ${b.amount.toStringAsFixed(2)} €', 'bookings', b.id));
  }
  for (final h in horses.where((h) => !h.deleted).where((h) =>
      _has(h.name, q) || _has(h.owner, q) || _has(h.place, q) || _has(h.stable, q) || _has(h.quirks, q) ||
      _has(h.breedingName, q) || _has(h.breed, q) || _has(h.father, q) || _has(h.mother, q) || _has(h.vet, q) || _has(h.farrier, q) ||
      _has(h.insurance, q) || _has(h.chip, q) || _has(h.goals, q) || _has(h.level, q)).take(perGroup)) {
    out.add(SearchHit('Pferde', h.name, [h.place, h.owner].where((x) => (x ?? '').isNotEmpty).join(' · '), 'horses', h.id));
  }
  for (final t in tasks.where((t) => !t.deleted).where((t) => _has(t.title, q) || _has(t.note, q)).take(perGroup)) {
    out.add(SearchHit('Aufgaben', t.title, '${t.status}${t.dueOn == null ? '' : ' · fällig ${t.dueOn}'}', 'tasks', t.id));
  }
  final seen = <String>{};
  for (final s in sets.where((s) => !s.deleted).where((s) => _has(s.exercise, q) || _has(s.device, q) || _has(s.note, q))) {
    if (seen.length >= perGroup) break;
    if (seen.add(s.exercise)) {
      out.add(SearchHit('Übungen', s.exercise, 'Verlauf öffnen', 'exercise', s.exercise));
    }
  }
  for (final r in rides
      .where((r) => !r.deleted)
      .where((r) => dateHit(r.date) || _has(r.remark, q) || _has(r.focus, q) || _has(r.nextFocus, q) || _has(r.trainer, q) || _has(horseName[r.horseId], q) ||
          _has(r.place, q) || _has(r.rider, q) || _has(r.tournamentPlace, q) || _has(r.exam, q) || _has(r.weather, q) || _has(r.feeling, q) || _has(r.kind, q))
      .take(perGroup)) {
    out.add(SearchHit('Reiteinheiten', '${horseName[r.horseId] ?? 'Pferd'} · ${r.kind ?? ''}', '${r.date}${(r.remark ?? '').isEmpty ? '' : ' · ${r.remark}'}', 'rides', r.id));
  }
  final counts = <String, int>{};
  for (final d in extra) {
    if (!(_has(d.text, q) || _has(d.title, q) || dateHit(d.date) || _amountIs(d.amount, aq))) continue;
    if ((counts[d.group] = (counts[d.group] ?? 0) + 1) > perGroup) continue;
    out.add(SearchHit(d.group, d.title, d.subtitle, d.table, d.id));
  }
  return out;
}
