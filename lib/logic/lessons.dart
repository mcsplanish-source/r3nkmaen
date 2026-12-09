import '../data/db.dart';

/// Laufende Nummern für Reitstunden und Longenstunden (seit 2.12.0).
///
/// Die Art der Stunde ergibt sich aus dem Rahmen der Einheit. Reit- und Longenstunden
/// werden getrennt gezählt. Die Nummer steht in [Ride.lessonNo].
const lessonRiding = 'Reitstunde';
const lessonLunge = 'Longenstunde';
const lessonKinds = [lessonRiding, lessonLunge];

/// Art der Stunde aus dem Rahmen, oder null, wenn der Rahmen keine Stunde ist.
String? lessonKindOf(String? frame) {
  final f = (frame ?? '').trim().toLowerCase();
  if (f.contains('longenstunde')) return lessonLunge;
  if (f.contains('reitstunde')) return lessonRiding;
  return null;
}

/// Alle Nummern, die in [text] als „Reitstunde 57“ (bzw. „Longenstunde 12“) stehen.
/// Erlaubt sind auch „Reitstunde Nr. 202“, „Reitstunde: 202“ und „Reitstunde #202“.
List<int> lessonNosIn(String? text, String kind) {
  if (text == null || text.isEmpty) return const [];
  final re = RegExp('${RegExp.escape(kind)}\\s*(?:nr\\.?|nummer|:|#)?\\s*(\\d{1,5})(?![\\d,.]\\d)', caseSensitive: false);
  return [for (final m in re.allMatches(text)) int.parse(m.group(1)!)];
}

/// Text für die Bemerkung einer neuen Stunde, z. B. „Reitstunde 58“.
String lessonLabel(String kind, int no) => '$kind $no';

/// Vorschlag für die nächste Nummer: höchste bekannte Nummer dieser Art + 1.
/// Zählt die eingetragenen Nummern und, solange die Übernahme noch nicht gelaufen ist,
/// auch Nummern aus den Bemerkungen.
int nextLessonNo(Iterable<Ride> rides, String kind, {String? exceptId}) {
  var max = 0;
  for (final r in rides) {
    if (r.deleted || r.id == exceptId) continue;
    if (r.lessonNo != null && lessonKindOf(r.frame) == kind && r.lessonNo! > max) max = r.lessonNo!;
    for (final n in lessonNosIn(r.remark, kind)) {
      if (n > max) max = n;
    }
  }
  return max + 1;
}

/// Ein Eintrag, bei dem die Übernahme nicht eindeutig ist.
class LessonDoubt {
  const LessonDoubt(this.ride, this.reason);
  final Ride ride;
  final String reason;
}

/// Ergebnis der Prüfung vor der Übernahme aus den Bemerkungen.
class LessonTakeover {
  LessonTakeover(this.assign, this.doubts);

  /// Reiteinheit (id) → Nummer, eindeutig erkannt.
  final Map<String, int> assign;

  /// Nicht eindeutig: werden nicht übernommen, sondern angezeigt.
  final List<LessonDoubt> doubts;

  bool get isEmpty => assign.isEmpty && doubts.isEmpty;
}

/// Prüft alle Einheiten ohne Nummer: Steht in der Bemerkung genau eine Nummer der
/// passenden Art (laut Rahmen), wird sie übernommen. Alles andere wird nicht geraten:
/// Rahmen passt nicht, beide Arten genannt, mehrere Nummern oder dieselbe Nummer doppelt.
LessonTakeover planLessonTakeover(Iterable<Ride> rides) {
  final live = [for (final r in rides) if (!r.deleted) r];
  final cand = <String, (Ride, String, int)>{};
  final doubts = <LessonDoubt>[];
  for (final r in live) {
    if (r.lessonNo != null) continue;
    final riding = lessonNosIn(r.remark, lessonRiding).toSet();
    final lunge = lessonNosIn(r.remark, lessonLunge).toSet();
    if (riding.isEmpty && lunge.isEmpty) continue;
    final kind = lessonKindOf(r.frame);
    if (riding.isNotEmpty && lunge.isNotEmpty) {
      doubts.add(LessonDoubt(r, 'Bemerkung nennt Reitstunde und Longenstunde'));
      continue;
    }
    final named = riding.isNotEmpty ? lessonRiding : lessonLunge;
    final nums = riding.isNotEmpty ? riding : lunge;
    if (kind == null) {
      doubts.add(LessonDoubt(r, 'Bemerkung nennt $named ${nums.join(', ')}, Rahmen ist „${(r.frame ?? '').isEmpty ? 'leer' : r.frame}“'));
      continue;
    }
    if (kind != named) {
      doubts.add(LessonDoubt(r, 'Bemerkung nennt $named ${nums.join(', ')}, Rahmen ist „${r.frame}“'));
      continue;
    }
    if (nums.length > 1) {
      doubts.add(LessonDoubt(r, 'Mehrere Nummern: ${nums.join(', ')}'));
      continue;
    }
    cand[r.id] = (r, kind, nums.single);
  }
  // Dieselbe Nummer mehrfach (auch gegenüber schon eingetragenen Nummern): nicht raten.
  final used = <String, int>{};
  for (final r in live) {
    final k = lessonKindOf(r.frame);
    if (r.lessonNo != null && k != null) used.update('$k|${r.lessonNo}', (v) => v + 1, ifAbsent: () => 1);
  }
  for (final c in cand.values) {
    used.update('${c.$2}|${c.$3}', (v) => v + 1, ifAbsent: () => 1);
  }
  final assign = <String, int>{};
  for (final e in cand.entries) {
    final (r, kind, n) = e.value;
    if ((used['$kind|$n'] ?? 0) > 1) {
      doubts.add(LessonDoubt(r, '$kind $n kommt mehrfach vor'));
    } else {
      assign[e.key] = n;
    }
  }
  doubts.sort((a, b) => b.ride.date.compareTo(a.ride.date));
  return LessonTakeover(assign, doubts);
}
