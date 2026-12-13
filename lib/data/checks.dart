import 'db.dart';

/// Ein Befund der Datenprüfung.
class Finding {
  const Finding({
    required this.check,
    required this.text,
    required this.level,
    required this.dest,
    this.table,
    this.rowId,
  });

  /// Kurzer Name der Prüfung.
  final String check;
  final String text;

  /// 1 = Hinweis (gelb), 2 = Fehler (rot).
  final int level;

  /// Ziel in der Navigation (Index in der Shell).
  final int dest;

  /// Betroffener Eintrag (Tabelle und Kennung), falls es einen einzelnen gibt.
  final String? table, rowId;

  /// Stabile Kennung für „Kein Plausifehler“.
  String get key => table != null && rowId != null ? '$check|$table|$rowId' : '$check|$text';
}

class _Check {
  const _Check(this.name, this.level, this.dest, this.table, this.sql);
  final String name;
  final int level;
  final int dest;
  final String table;

  /// Liefert je Befund eine Zeile mit den Spalten `msg` und `rid` (Kennung der Zeile);
  /// optional `tbl`, wenn die Tabelle je Zeile verschieden ist.
  final String sql;
}

/// Plausibilitätsprüfung über alle Rubriken. Es wird nichts verändert.
class DataChecks {
  DataChecks(this.db);
  final AppDatabase db;

  static const _d = "substr(%s,9,2)||'.'||substr(%s,6,2)||'.'||substr(%s,1,4)";
  static String _date(String c) => _d.replaceAll('%s', c);

  List<_Check> _checks(int year) {
    final r = _date('r.date');
    final b = _date('b.date');
    final lo = '2000-01-01';
    final hi = '${year + 1}-12-31';
    return [
      _Check('Ritt ohne Pferd', 2, 1, 'rides',
          "SELECT 'Ritt am ' || $r || ' gehört zu keinem vorhandenen Pferd.' AS msg, r.id AS rid FROM rides r "
          'WHERE r.deleted = 0 AND NOT EXISTS (SELECT 1 FROM horses h WHERE h.id = r.horse_id AND h.deleted = 0)'),
      _Check('Reitdauer unplausibel', 1, 1, 'rides',
          "SELECT 'Ritt am ' || $r || ': ' || r.minutes || ' Minuten.' AS msg, r.id AS rid FROM rides r "
          'WHERE r.deleted = 0 AND r.minutes IS NOT NULL AND (r.minutes <= 0 OR r.minutes > 480)'),
      _Check('Doppelter Ritt', 1, 1, 'rides',
          "SELECT 'Ritt am ' || $r || ' ist ' || COUNT(*) || '-mal mit gleichem Pferd, Art und Dauer erfasst.' AS msg, MIN(r.id) AS rid "
          'FROM rides r WHERE r.deleted = 0 GROUP BY r.date, r.horse_id, IFNULL(r.kind, char(1)), IFNULL(r.minutes,-1) HAVING COUNT(*) > 1'),
      _Check('Reitdatum unplausibel', 2, 1, 'rides',
          "SELECT 'Ritt mit Datum „' || r.date || '“.' AS msg, r.id AS rid FROM rides r "
          "WHERE r.deleted = 0 AND (r.date < '$lo' OR r.date > '$hi' OR length(r.date) <> 10)"),
      _Check('Buchung ohne Betrag', 1, 6, 'bookings',
          "SELECT 'Buchung ' || IFNULL($b,'ohne Datum') || ' (' || IFNULL(b.category,'ohne Kategorie') || ') hat den Betrag 0.' AS msg, b.id AS rid "
          'FROM bookings b WHERE b.deleted = 0 AND b.amount = 0'),
      _Check('Sehr hohe Buchung', 1, 6, 'bookings',
          "SELECT 'Buchung ' || IFNULL($b,'ohne Datum') || ' (' || IFNULL(b.category,'ohne Kategorie') || '): ' || printf('%.2f', b.amount) || ' €.' AS msg, b.id AS rid "
          'FROM bookings b WHERE b.deleted = 0 AND abs(b.amount) >= 50000'),
      _Check('Buchung ohne Kategorie', 1, 6, 'bookings',
          "SELECT 'Buchung ' || IFNULL($b,'ohne Datum') || ' über ' || printf('%.2f', b.amount) || ' € hat keine Kategorie.' AS msg, b.id AS rid "
          "FROM bookings b WHERE b.deleted = 0 AND b.kind <> 'Transfer' AND IFNULL(trim(b.category),'') = ''"),
      _Check('Buchungsjahr passt nicht zum Datum', 2, 6, 'bookings',
          "SELECT 'Buchung ' || $b || ': Jahr ' || b.year || ' passt nicht zum Datum.' AS msg, b.id AS rid "
          "FROM bookings b WHERE b.deleted = 0 AND b.date IS NOT NULL AND length(b.date) = 10 AND CAST(substr(b.date,1,4) AS INTEGER) <> b.year"),
      _Check('Dienst doppelt erfasst', 2, 7, 'work_days',
          "SELECT 'Am ' || ${_date('w.date')} || ' gibt es ' || COUNT(*) || ' Einträge für den Arbeitstag.' AS msg, MIN(w.id) AS rid "
          'FROM work_days w WHERE w.deleted = 0 GROUP BY w.date HAVING COUNT(*) > 1'),
      _Check('Arbeitszeit unplausibel', 1, 7, 'work_days',
          "SELECT 'Arbeitstag ' || ${_date('w.date')} || ': abweichende Stunden ' || w.hours / 60 || ' h.' AS msg, w.id AS rid "
          'FROM work_days w WHERE w.deleted = 0 AND w.hours IS NOT NULL AND (w.hours < 0 OR w.hours > 1440)'),
      _Check('Lauf: Zeit oder Strecke fehlt', 1, 5, 'sport_runs',
          "SELECT 'Lauf am ' || ${_date('s.date')} || ': ' || CASE WHEN s.km IS NULL OR s.km <= 0 THEN 'Strecke fehlt' ELSE 'Zeit fehlt' END || '.' AS msg, s.id AS rid "
          'FROM sport_runs s WHERE s.deleted = 0 AND s.state = \'erledigt\' AND (s.km IS NULL OR s.km <= 0 OR s.seconds IS NULL OR s.seconds <= 0)'),
      _Check('Lauf: Tempo unplausibel', 1, 5, 'sport_runs',
          "SELECT 'Lauf am ' || ${_date('s.date')} || ': ' || printf('%.1f', s.km) || ' km in ' || (s.seconds/60) || ' min.' AS msg, s.id AS rid "
          'FROM sport_runs s WHERE s.deleted = 0 AND s.state = \'erledigt\' AND s.km > 0 AND s.seconds > 0 AND (s.seconds / s.km < 150 OR s.seconds / s.km > 900 OR s.km > 100)'),
      _Check('Lauf: Pulsmaximum unter Durchschnitt', 1, 5, 'sport_runs',
          "SELECT 'Lauf am ' || ${_date('s.date')} || ': Maximalpuls ' || s.pulse_max || ' ist kleiner als Durchschnitt ' || s.pulse_avg || '.' AS msg, s.id AS rid "
          'FROM sport_runs s WHERE s.deleted = 0 AND s.state = \'erledigt\' AND s.pulse_max IS NOT NULL AND s.pulse_avg IS NOT NULL AND s.pulse_max < s.pulse_avg'),
      _Check('Doppelter Lauf', 1, 5, 'sport_runs',
          "SELECT 'Lauf am ' || ${_date('s.date')} || ' ist ' || COUNT(*) || '-mal gleich erfasst.' AS msg, MIN(s.id) AS rid "
          'FROM sport_runs s WHERE s.deleted = 0 AND s.state = \'erledigt\' GROUP BY s.date, IFNULL(s.km,-1), IFNULL(s.seconds,-1) HAVING COUNT(*) > 1'),
      _Check('Kraftsatz unplausibel', 1, 5, 'sport_sets',
          "SELECT 'Kraft am ' || ${_date('s.date')} || ' (' || s.exercise || '): ' || IFNULL(s.kg,'–') || ' kg, ' || IFNULL(s.reps,'–') || ' Wdh.' AS msg, s.id AS rid "
          'FROM sport_sets s WHERE s.deleted = 0 AND ((s.kg IS NOT NULL AND (s.kg < 0 OR s.kg > 500)) OR (s.reps IS NOT NULL AND (s.reps <= 0 OR s.reps > 200)))'),
      _Check('Sport: Dauer unplausibel', 1, 5, 'sport_other',
          "SELECT s.sport || ' am ' || ${_date('s.date')} || ': ' || (s.seconds/3600.0) || ' Stunden.' AS msg, s.id AS rid "
          'FROM sport_other s WHERE s.deleted = 0 AND s.seconds IS NOT NULL AND (s.seconds <= 0 OR s.seconds > 86400)'),
      _Check('Sportdatum unplausibel', 2, 5, 'sport_runs',
          "SELECT 'Sporteintrag mit Datum „' || s.date || '“.' AS msg, s.id AS rid, s.t AS tbl FROM ("
          'SELECT id, date, \'sport_runs\' AS t FROM sport_runs WHERE deleted = 0 UNION ALL SELECT id, date, \'sport_sets\' AS t FROM sport_sets WHERE deleted = 0 '
          "UNION ALL SELECT id, date, 'sport_other' AS t FROM sport_other WHERE deleted = 0) s WHERE s.date < '$lo' OR s.date > '$hi' OR length(s.date) <> 10"),
      _Check('Aufgabe lange überfällig', 1, 3, 'tasks',
          "SELECT 'Aufgabe „' || t.title || '“ war fällig am ' || ${_date('t.due_on')} || '.' AS msg, t.id AS rid "
          "FROM tasks t WHERE t.deleted = 0 AND t.status <> 'erledigt' AND t.due_on IS NOT NULL AND length(t.due_on) = 10 AND t.due_on < date('now','-60 day')"),
      _Check('Gewicht unplausibel', 1, 1, 'horse_weights',
          "SELECT 'Gewicht am ' || ${_date('w."on"')} || ': ' || w.kg || ' kg.' AS msg, w.id AS rid "
          'FROM horse_weights w WHERE w.deleted = 0 AND (w.kg < 100 OR w.kg > 1200)'),
    ];
  }

  Future<List<Finding>> run({DateTime? now, Set<String> dismissed = const {}}) async {
    final year = (now ?? DateTime.now()).year;
    final out = <Finding>[];
    final checks = _checks(year);
    final results = await Future.wait(checks.map((c) => db.customSelect(c.sql).get()));
    for (var i = 0; i < checks.length; i++) {
      for (final r in results[i]) {
        final f = Finding(
          check: checks[i].name,
          text: r.read<String>('msg'),
          level: checks[i].level,
          dest: checks[i].dest,
          table: r.data.containsKey('tbl') ? r.read<String>('tbl') : checks[i].table,
          rowId: r.read<String>('rid'),
        );
        if (!dismissed.contains(f.key)) out.add(f);
      }
    }
    final conflicts = await (db.select(db.conflicts)..where((t) => t.resolved.equals(false))).get();
    if (conflicts.isNotEmpty) {
      out.add(Finding(
        check: 'Offene Konflikte',
        text: '${conflicts.length} Konflikte aus dem Geräteabgleich warten auf Ihre Entscheidung (Einstellungen → Abgleich).',
        level: 1,
        dest: 4,
      ));
    }
    out.sort((a, b) => b.level.compareTo(a.level));
    return out;
  }
}
