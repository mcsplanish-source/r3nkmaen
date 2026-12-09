/// Beschreibung der Wissens- und Listenarten (Tabelle „Entries“).
/// Je Art gibt es feste Felder, die Werte stehen als JSON in der Tabelle.
enum FieldKind { text, long, number, date, stars, choice, link }

class EntryField {
  const EntryField(this.key, this.label, {this.kind = FieldKind.text, this.listKey});
  final String key;
  final String label;
  final FieldKind kind;
  final String? listKey; // bei kind == choice: Auswahlliste
}

class EntrySpec {
  const EntrySpec({
    required this.type,
    required this.title,
    required this.singular,
    required this.titleLabel,
    required this.fields,
    this.flagLabel,
    this.icon = 0,
  });

  final String type;
  final String title; // Überschrift der Liste
  final String singular; // „Neues …“
  final String titleLabel; // Name des Titelfeldes
  final List<EntryField> fields;
  final String? flagLabel; // z. B. „wichtig“
  final int icon;
}

const _stars = FieldKind.stars;

const entrySpecs = <EntrySpec>[
  EntrySpec(
    type: 'lektion',
    title: 'Lektionen & Übungen',
    singular: 'Lektion',
    titleLabel: 'Lektion / Übung',
    flagLabel: 'wichtige Lektion',
    fields: [
      EntryField('sitz', 'Sitz'),
      EntryField('bemerkung', 'Bemerkung / Tipps', kind: FieldKind.long),
      EntryField('takt', 'Takt', kind: _stars),
      EntryField('losgelassenheit', 'Losgelassenheit', kind: _stars),
      EntryField('anlehnung', 'Anlehnung', kind: _stars),
      EntryField('schwung', 'Schwung', kind: _stars),
      EntryField('geraderichtung', 'Geraderichtung', kind: _stars),
      EntryField('versammlung', 'Versammlung', kind: _stars),
      EntryField('hinterhand', 'Hinterhand aktivieren', kind: _stars),
      EntryField('koordination', 'Koordination', kind: _stars),
      EntryField('gymnastizierung', 'Gymnastizierung', kind: _stars),
    ],
  ),
  EntrySpec(
    type: 'seitengang',
    title: 'Seitengänge',
    singular: 'Seitengang',
    titleLabel: 'Seitengang',
    fields: [
      EntryField('ziel', 'Ziel', kind: FieldKind.long),
      EntryField('vorbereitung', 'Vorbereitende Übung', kind: FieldKind.long),
      EntryField('gewicht', 'Gewichtshilfe', kind: FieldKind.long),
      EntryField('schenkelInnen', 'Schenkelhilfe innen', kind: FieldKind.long),
      EntryField('schenkelAussen', 'Schenkelhilfe außen', kind: FieldKind.long),
      EntryField('zuegelInnen', 'Zügelhilfe innen', kind: FieldKind.long),
      EntryField('zuegelAussen', 'Zügelhilfe außen', kind: FieldKind.long),
      EntryField('bemerkung', 'Bemerkungen / weitere Beschreibung', kind: FieldKind.long),
    ],
  ),
  EntrySpec(
    type: 'grundsatz',
    title: 'Grundsätze & Tipps',
    singular: 'Grundsatz',
    titleLabel: 'Themenbereich',
    fields: [
      EntryField('beschreibung', 'Beschreibung', kind: FieldKind.long),
      EntryField('pferd', 'Pferd'),
      EntryField('zuletzt', 'Zuletzt gelesen', kind: FieldKind.date),
    ],
  ),
  EntrySpec(
    type: 'buch',
    title: 'Bücher',
    singular: 'Buch',
    titleLabel: 'Titel',
    fields: [
      EntryField('autor', 'Autor'),
      EntryField('isbn', 'ISBN'),
      EntryField('inhalt', 'Inhalt', kind: FieldKind.long),
      EntryField('bemerkung', 'Bemerkung', kind: FieldKind.long),
      EntryField('jahr', 'Jahr', kind: FieldKind.number),
      EntryField('stand', 'Stand', kind: FieldKind.choice, listKey: 'buchStand'),
    ],
  ),
  EntrySpec(
    type: 'link',
    title: 'Links',
    singular: 'Link',
    titleLabel: 'Beschreibung',
    fields: [
      EntryField('kategorie', 'Kategorie', kind: FieldKind.choice, listKey: 'linkKategorie'),
      EntryField('link', 'Link', kind: FieldKind.link),
      EntryField('ausrichtung', 'Ausrichtung', kind: FieldKind.choice, listKey: 'ausrichtung'),
    ],
  ),
  EntrySpec(
    type: 'turnierort',
    title: 'Turnierorte',
    singular: 'Turnierort',
    titleLabel: 'Turnierort',
    fields: [
      EntryField('entfernung', 'Entfernung'),
      EntryField('anfahrt', 'Anfahrt / Strecke', kind: FieldKind.long),
      EntryField('platz', 'Platz', kind: FieldKind.long),
      EntryField('parken', 'Parken (Hänger)', kind: FieldKind.long),
      EntryField('ambiente', 'Ambiente', kind: FieldKind.long),
      EntryField('wiederHin', 'Wieder hin?', kind: FieldKind.choice, listKey: 'wiederHin'),
    ],
  ),
  EntrySpec(
    type: 'stall',
    title: 'Stallungen',
    singular: 'Stall',
    titleLabel: 'Name',
    fields: [
      EntryField('ausrichtung', 'Ausrichtung', kind: FieldKind.choice, listKey: 'ausrichtung'),
      EntryField('entfernung', 'Entfernung'),
      EntryField('ort', 'Ort / Adresse'),
      EntryField('kontakt', 'Ansprechpartner / Telefon'),
      EntryField('preis', 'Preis (€ pro Monat)', kind: FieldKind.number),
      EntryField('haltung', 'Haltung'),
      EntryField('anlage', 'Anlage (Halle, Platz …)'),
      EntryField('bemerkung', 'Bemerkung', kind: FieldKind.long),
      EntryField('link', 'Link', kind: FieldKind.link),
    ],
  ),
];

EntrySpec specOf(String type) => entrySpecs.firstWhere((s) => s.type == type);

/// Checklisten (z. B. Turnier) haben ihre eigene Anzeige, siehe Tabelle Entries
/// mit type = 'checkliste'. data = {"groups":[{"title":..,"items":[..]}],"done":[..]}
const checklistType = 'checkliste';
