// Klartext für die Konfliktliste: Feldnamen und Werte so, wie man sie liest.

const _labels = <String, String>{
  'amount': 'Betrag',
  'date': 'Datum',
  'note': 'Notiz',
  'category': 'Kategorie',
  'subcategory': 'Unterkategorie',
  'account': 'Konto',
  'to_account': 'Zielkonto',
  'kind': 'Art',
  'title': 'Titel',
  'name': 'Name',
  'label': 'Bezeichnung',
  'start': 'Beginn',
  'start_at': 'Beginn',
  'end': 'Ende',
  'end_at': 'Ende',
  'all_day': 'ganztägig',
  'place': 'Ort',
  'location': 'Ort',
  'description': 'Beschreibung',
  'status': 'Status',
  'horse_id': 'Pferd',
  'value': 'Wert',
  'year': 'Jahr',
  'done': 'Erledigt',
  'deleted': 'Gelöscht',
  'one_off': 'Einmalig',
  'hidden': 'Ausgeblendet',
  'sort_order': 'Reihenfolge',
  'category_id': 'Kategorie',
  'minutes': 'Minuten',
  'distance': 'Strecke',
  'weight': 'Gewicht',
  'image': 'Bild',
};

/// Lesbarer Name einer Spalte; unbekannte werden aus dem Spaltennamen gebildet.
String conflictFieldLabel(String key) {
  final l = _labels[key];
  if (l != null) return l;
  final words = key.split('_').where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return key;
  final s = words.join(' ');
  return s[0].toUpperCase() + s.substring(1);
}

String _money(num v) {
  final s = v.abs().toStringAsFixed(2);
  final parts = s.split('.');
  final i = parts[0].replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.');
  return '${v < 0 ? '−' : ''}$i,${parts[1]} €';
}

/// Wert für die Anzeige: Beträge als Euro, Ja/Nein, leer als „–“.
String conflictValue(String key, Object? v) {
  if (v == null || (v is String && v.isEmpty)) return '–';
  if (key == 'image' && v is String) return 'Bild (${(v.length * 3 / 4 / 1024).round()} KB)';
  if (v is bool) return v ? 'ja' : 'nein';
  if (key == 'amount' && v is num) return _money(v);
  if (v is double) return v.toString().replaceAll('.', ',');
  if (key == 'deleted' && v is num) return v == 0 ? 'nein' : 'ja';
  if (v is int && (key.startsWith('is_') || key == 'all_day' || key == 'done' || key == 'one_off' || key == 'hidden')) {
    return v == 0 ? 'nein' : 'ja';
  }
  return v.toString();
}

/// Eine Zeile wie „Betrag: 45,00 € → 54,00 €“ (alt → neu aus Sicht der gewählten Fassung).
String conflictChange(String key, Object? from, Object? to) =>
    '${conflictFieldLabel(key)}: ${conflictValue(key, from)} → ${conflictValue(key, to)}';
