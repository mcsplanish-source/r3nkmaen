/// Auswahllisten, die beim ersten Start angelegt werden (aus dem Reittagebuch,
/// der Haushaltsmappe und den Stammdaten übernommen). Alle sind erweiterbar.
/// Listen, die sich nur aus den Einträgen ergeben (Krafttraining-Übungen, Sportarten).
const sportUebungListe = 'sportUebung';
const sportartListe = 'sportart';
const abgeleiteteListen = {sportUebungListe, sportartListe};

class ListDef {
  const ListDef(this.key, this.title, this.values);
  final String key;
  final String title;
  final List<String> values;
}

const bereiche = [
  'Allgemein',
  'Reiten',
  'Sport',
  'Finanzen',
  'Arbeit',
  'Haushalt',
  'PKW',
  'Arzt',
  'Sicherung',
  'Sonstiges',
];

const defaultLists = <ListDef>[
  ListDef('personen', 'Personen (Pferdekalender)',
      ['Ich', 'Andere']),
  ListDef('prioritaet', 'Priorität', ['hoch', 'mittel', 'niedrig']),
  ListDef('aufgabenStatus', 'Aufgaben-Status', ['offen', 'in Arbeit', 'erledigt']),
  ListDef('art', 'Art der Einheit', [
    'Dressur', 'Springen', 'Gelände', 'Ausritt', 'Longieren', 'Doppellonge',
    'Bodenarbeit', 'Freiarbeit', 'Stangenarbeit', 'Caprilli', 'Freistil',
    'Halsring', 'Probereiten', 'Sitzschulung', 'Sitzlonge', 'Equikinetik',
    'Trail', 'Dreieckbahn', 'Sonstiges',
  ]),
  ListDef('rahmen', 'Rahmen',
      ['Reitstunde', 'Eigenes Training', 'Beritt', 'Lehrgang', 'Turnier', 'Reha']),
  ListDef('intensitaet', 'Intensität',
      ['Sehr leicht', 'Leicht', 'Mittel', 'Anspruchsvoll', 'Sehr anspruchsvoll']),
  ListDef('wetter', 'Wetter',
      ['Trocken', 'Regen', 'Wind', 'Hitze', 'Kälte', 'Schnee', 'Halle']),
  ListDef('taetigkeit', 'Kalender-Tätigkeit', [
    'Reiten', 'Longieren', 'Bodenarbeit', 'Beritt', 'Unterricht', 'Ausritt',
    'Turnier', 'frei', 'Besuch', 'Schmied', 'Tierarzt', 'Sonstiges',
  ]),
  ListDef('pferdeStatus', 'Pferde-Status', [
    'eigenes Pferd', 'fest betreut', 'Schulpferd', 'Beritt', 'einmalig', 'ehemalig',
  ]),
  ListDef('geschlecht', 'Geschlecht', ['Stute', 'Wallach', 'Hengst']),
  ListDef('ausbildungsstand', 'Ausbildungsstand',
      ['roh', 'angeritten', 'Basis', 'E', 'A', 'L', 'M', 'S']),
  ListDef('termin', 'Termin-Art', [
    'Impfung', 'Wurmkur', 'Hufschmied', 'Tierarzt', 'Zahnarzt',
    'Osteopath / Physio', 'Sattler', 'Röntgen', 'Sonstiges',
  ]),
  ListDef('abschnitt', 'Trainingsabschnitt', [
    'Aufwärmen', 'Grundlagen', 'Schwerpunkt', 'Übergänge', 'Abschluss', 'Cool-down',
  ]),
  ListDef('bereichUebung', 'Übungsbereich', [
    'Takt', 'Losgelassenheit', 'Anlehnung', 'Schwung', 'Geraderichtung',
    'Versammlung', 'Sitz', 'Einwirkung', 'Seitengänge', 'Übergänge', 'Stangen',
    'Sprünge', 'Gelände', 'Kondition', 'Balance', 'Sonstiges',
  ]),
  ListDef('trainer', 'Trainer', []),
  ListDef('ausgabeKategorie', 'Ausgaben-Kategorie', [
    'Equipment Pferd', 'Equipment Reiter', 'Reitbeteiligung', 'Stallmiete', 'Futter',
    'Tierarzt & Gesundheit', 'Schmied', 'Transport', 'Verein & Beiträge',
    'Unterricht & Lehrgänge', 'Versicherung', 'Turnier', 'Sonstiges',
  ]),
  ListDef('thema', 'Themenbereich (Grundsätze)', []),
  ListDef('ort', 'Orte / Ställe', []),
  ListDef('buchStand', 'Buch-Stand',
      ['gelesen', 'teilweise gelesen', 'am Lesen', 'geplant']),
  ListDef('linkKategorie', 'Link-Kategorie', ['Informationen', 'Sonstiges']),
  ListDef('ausrichtung', 'Ausrichtung',
      ['Sport', 'Freizeit', 'Zucht', 'Unterricht', 'Springen', 'Dressur']),
  ListDef('wiederHin', 'Wieder hin?', ['ja', 'vielleicht', 'nein']),
  ListDef('konto', 'Konten (Finanzen)', []),
  ListDef('finKategorie', 'Kategorien (Finanzen)', []),
  // Ab 2.58: aus den Einträgen gefüllt (kein eigener Listeneintrag), dient dem Sammel-Umbenennen.
  ListDef(sportUebungListe, 'Übungen (Krafttraining)', []),
  ListDef(sportartListe, 'Sportarten (Anderer Sport)', []),
];

/// Stunden-Skala 1 bis 5 für Bewertungen.
const bewertungen = ['1', '2', '3', '4', '5'];
