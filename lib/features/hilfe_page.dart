import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

import '../ui/theme.dart';
import '../ui/figuren.dart';

class HelpTopic {
  const HelpTopic(this.title, this.intro, this.points);
  final String title;
  final String intro;
  final List<String> points;
}

/// Anleitungen zu den einzelnen Rubriken.
const helpTopics = <HelpTopic>[
  HelpTopic('Erste Schritte', 'So ist das Programm aufgebaut.', [
    'Links (am Handy unten: Start, Finanzen, Arbeit, Sport; alles andere im Menü „Mehr“) stehen die Rubriken in derselben Reihenfolge wie am Handy: Start, Finanzen, Arbeit, Sport, Reiten, Kalender, Aufgaben, Notizen, Haushalt, Auswertungen, Einstellungen und zuletzt Hilfe.',
    'Alle Daten liegen auf Ihrem Gerät. Das Programm funktioniert ohne Internet.',
    'Die ausführliche Bedienungsanleitung (PDF) können Sie hier in der Hilfe oben speichern.',
    'Eingabefelder sind gelb mit blauer Schrift. Alles, was berechnet wird, ist nicht bearbeitbar.',
    'Auf dem Start-Bildschirm sehen Sie, was heute ansteht, und kommen mit einem Tipp direkt zu den wichtigsten Eingaben.',
    'Die Übernahme-Reiter in den Rubriken lesen Ihre bisherigen Excel-Dateien ein. Das ist nur beim Umstieg nötig.',    'Auswahllisten (ab 2.42.0, Einstellungen → „Auswahllisten und Personen bearbeiten“): Unter jedem Begriff steht, in wie vielen Einträgen er vorkommt. Umbenennen ändert den Namen auch in allen bisherigen Einträgen (Buchungen, wiederkehrende Buchungen, Budgets, Fixkosten, Reiteinheiten, Pferdekalender, Aufgaben, Wissen). Gibt es den neuen Namen schon, werden beide zusammengeführt. Löschen (über „⋮“ oder langes Drücken) nimmt einen Begriff nur aus der Auswahl; bisherige Einträge behalten ihren Namen. Wahlweise hängt Löschen alle bisherigen Einträge auf einen anderen Begriff um. Ausblenden versteckt einen Begriff nur in der Auswahl. Begriffe, die nur noch in alten Einträgen stehen, erscheinen unten in der Liste und lassen sich dort umbenennen oder wieder aufnehmen. Liegen betroffene Einträge vor dem Abschlusstag, fragt die App vorher; Beträge und Daten bleiben immer unverändert.',
  ]),
  HelpTopic('Start', 'Der Tagesüberblick.', [
    'Suche: Die Lupe oben (auf jeder Seite) und das Suchfeld der Startseite durchsuchen Buchungen, Notizen, Pferde (auch Gesundheit, Pferdekalender und weitere Stammdaten), Reiteinheiten (auch Übungen und Details), Tagesnotizen, Reit-Checklisten, Sport, Arbeitstage, Fahrzeug- und Arztdaten, Wissen, Aufgaben und die Hilfe. Die Chips oben begrenzen auf einen Bereich. Auch Datum („12.03.2026“, „März 2026“) und Beträge („45,90“) werden gefunden; „Archiv einbeziehen“ nimmt archivierte Notizen mit. Ein Tipp öffnet den Eintrag, bei Übungen den Verlauf, bei Hilfe das Thema. Zuletzt gesuchte Begriffe stehen zum Antippen bereit.',
    'Startseite einrichten: Unter Design → Startseite (bis 2.42.0: Einstellungen) schalten Sie jede Karte (Heute, Die nächsten 7 Tage, Hinweise, Zuletzt, Schnell, Finanzen) ein oder aus und ordnen sie mit den Pfeilen. Das gilt nur für das Gerät, an dem Sie es einstellen, Handy und PC dürfen also verschieden aussehen. Suche und Sicherungs-Erinnerung bleiben immer sichtbar. „Zurücksetzen“ stellt die Standardansicht wieder her.',
    'Die nächsten 7 Tage: Je Tag der Dienst und was ansteht (Aufgaben, TÜV/HU-Fristen, Pferdetage, Feiertage, geplante wiederkehrende Buchungen).',
    'Zeigt Dienst, Termine, offene Aufgaben und Hinweise für heute.',
    'Die Schnellknöpfe öffnen direkt die Eingabe für einen Ritt, eine Buchung oder einen Lauf.',
  ]),
  HelpTopic('Reiten', 'Tagebuch, Pferde, Kalender, Turniere, Wissen und Auswertung.', [
    'Tagebuch: Jeden Ritt oder jede Einheit mit „+“ eintragen (Datum, Pferd, Dauer, Art, Notiz). Die Liste lässt sich filtern.',
    'Pferde: Der „Name“ dient für die Zuordnung zu Reiteinheiten, Buchungen und Übersichten; zusätzlich gibt es ein Feld für den vollständigen Zuchtnamen. Je Pferd gibt es Stammdaten, Gesundheit (Impfungen, Hufschmied, Termine), Gewicht und eine Einheitenübersicht.',
    'Bild je Pferd (ab 2.40.0): Oben in den Stammdaten wählt „Bild wählen“ ein Bild aus der Galerie (am PC über die Dateiauswahl), „Foto aufnehmen“ öffnet am Handy die Kamera. „Bild ändern“ ersetzt es, „Bild entfernen“ nimmt es weg; ein Tipp auf das Bild zeigt es groß. Bei einem gespeicherten Pferd gilt das Bild sofort, bei einem neuen Pferd mit „Speichern“. Die App verkleinert jedes Bild auf höchstens 512 Pixel und speichert es ohne Ort (GPS), Aufnahmezeit und Kameradaten in der verschlüsselten Datenbank. Es ist in den Sicherungen enthalten und wird beim Abgleich übertragen, wenn es neu oder geändert ist. Der Excel-Export enthält keine Bilder.',
    'Pferdeliste sortieren (ab 2.41.0): Über der Liste wählt ein Tipp die Sortierung: Name A–Z, erster Ritt (älteste oder neueste zuerst), zuletzt geritten oder Anzahl Ritte. Die Wahl bleibt gespeichert. Als erster Ritt gilt das frühere Datum aus „Erstmals geritten“ und dem ältesten erfassten Ritt. Die Nummer links zählt die Liste so, wie sie gerade angezeigt wird, und zählt nach jeder Änderung neu. Der Stern (in der Liste oder oben im Steckbrief) heftet ein Pferd als Favorit oben an; Favoriten stehen immer zuerst. Mit „mit ehemaligen“ werden ehemalige Pferde mitsortiert und mitgezählt.',
    'Kalender: Zeigt alle Reittage des Monats mit Hufeisen. Ein Tipp auf einen Tag öffnet die Einträge.',
    'Turniere: Geplante und absolvierte Turniere mit Ergebnis.',
    'Wissen: Eigene Notizen und Merkblätter, durchsuchbar.',
    'Auswertung: Einheiten und Stunden je Pferd und Zeitraum.',
    'Pferd umbenennen: Ändern Sie den Namen in den Stammdaten des Pferdes, erscheint der neue Name sofort in allen Einträgen dieses Pferdes (Reiteinheiten, Pferdekalender, Turniere, Gesundheit, Gewichte, Buchungen und Auswertungen). Auch dort, wo der Name als Text gespeichert ist (Aufgaben, das Feld „Pferd“ bei Grundsätzen & Tipps), wird er ersetzt. Alles andere in den Einträgen bleibt unverändert, auch Freitext in Bemerkungen, in dem der alte Name steht. Beim Abgleich mit dem anderen Gerät gilt dasselbe.',
    'Reitstunde und Longenstunde: Wählen Sie bei einer Einheit den Rahmen „Reitstunde“ oder „Longenstunde“, erscheint das Feld „Nr. der Reitstunde“ bzw. „Nr. der Longenstunde“. Die App schlägt die letzte Nummer + 1 vor (Reitstunden und Longenstunden werden getrennt gezählt); Sie können die Nummer ändern. Bei einer neuen Einheit trägt die App „Reitstunde 58“ bzw. „Longenstunde 15“ in die Bemerkung ein, solange dort nichts Eigenes steht. In der Liste steht die Nummer hinter dem Pferd.',
    'Stundennummern aus den Bemerkungen übernehmen: Im Tagebuch erscheint der Knopf „Stundennummern übernehmen“, solange ältere Einheiten noch keine Nummer haben. Gelesen wird „Reitstunde 57“ bzw. „Longenstunde 15“ in der Bemerkung, wenn der Rahmen dazu passt und genau eine Nummer dort steht. Die Bemerkung bleibt unverändert, der Abschlusstag spielt keine Rolle (nur die Nummer wird ergänzt). Nicht eindeutige Fälle (Rahmen passt nicht, mehrere Nummern, dieselbe Nummer mehrfach) werden nicht geraten, sondern als Liste gezeigt; ein Tipp öffnet die Einheit, dort tragen Sie die Nummer von Hand ein. „Unklare ausblenden“ nimmt sie aus dem Knopf.',
    'Vorlagen für Reiteinheiten: In einer Einheit (mit gewähltem Pferd) speichern Sie mit dem Lesezeichen oben „Als Vorlage“ Pferd, Art, Dauer und Schwerpunkt. Im Tagebuch öffnet „Aus Vorlage“ eine neue Einheit mit diesen Angaben für heute; Datum, Kosten, Bewertungen und Notizen tragen Sie wie gewohnt ein. Vorlagen werden beim Geräteabgleich mit übertragen.',
  ]),
  HelpTopic('Kalender', 'Alles in einem Kalender.', [
    'Der Gesamtkalender vereint Dienste, Reiten, Sport, Aufgaben und Termine.',
    'Die Hintergrundfarbe eines Tages zeigt den Dienst (Früh, Spät, Nacht, Urlaub …), kleine Punkte zeigen weitere Einträge.',
    'Ein Tipp auf einen Tag öffnet eine Übersicht. Dort können Sie den Dienst ändern oder einen Termin, Ritt, Lauf, Kraft- oder Sporteintrag anlegen.',
    'Ansichten (ab 2.18.0): Oben wählen Sie Monat, Woche, Tag oder Jahr. Die Pfeile blättern, „Heute“ springt zurück; am Handy können Sie auch nach links oder rechts wischen. Woche und Tag zeigen einen Zeitstrahl von 0 bis 24 Uhr: Termine mit Uhrzeit liegen als farbige Blöcke im Raster (überschneiden sie sich, stehen sie nebeneinander), darüber stehen je Tag der Dienst, ganztägige Termine und die übrigen Einträge. Ein Tipp auf eine leere Stelle legt dort einen Termin an, ein Tipp auf einen Block öffnet ihn. In der Wochenansicht öffnet ein Tipp auf den Tageskopf die Tagesansicht. Das Jahr zeigt zwölf Mini-Monate mit dem Dienst als Hintergrund und einem Punkt unter Tagen mit Einträgen; ein Tipp auf den Monatsnamen öffnet den Monat.',
    'Dienstplan im Druck (ab 2.23.0): Im Druck-Fenster schaltet „Dienstplan mitdrucken“ Dienstkürzel, Dienstfarbe und Feiertage im Raster ein. Am Handy stehen die Knöpfe von „Heute“ bis „Drucken“ in der Monatsansicht unter der Legende, damit der Monat gleich auf dem Schirm ist.',
    'Drucken und Auswerten (ab 2.22.0): Im Kalender unter „Drucken“ erstellen Sie ein PDF vom ganzen Jahr (ein Monat je Seite, A4 quer), von einem Monat, einer Woche oder einem Tag. Im Raster stehen Uhrzeit und Titel; darunter folgt die vollständige Liste aller Termine des Monats, damit an vollen Tagen nichts verloren geht. Drucken Sie die Datei aus Ihrem PDF-Programm. Darunter steht die Terminauswertung je Kategorie (Anzahl, Stunden, ganztägige Tage) für ein Jahr oder einen Monat, als Tabelle, PDF oder Excel. Kategorien, die Sie von der Auswertung ausgenommen haben, fehlen dort. Der Excel-Export unter Einstellungen enthält jetzt auch die Blätter „Termine“ und „Terminkategorien“.',
    'Abschlusstag und Termine (ab 2.22.0): Einzeltermine bis zum Abschlusstag sind gesperrt wie Buchungen. Laufende Serien bleiben änderbar.',
    'Aus Kal3nder übernehmen (ab 2.20.0): Im Kalender unter „Import“ → „Aus Kal3nder übernehmen“ wählen Sie eine Sicherungsdatei (.skbak) aus Kal3nder (dort unter Einstellungen → Sicherung erstellt) und geben das Kal3nder-Passwort oder den Wiederherstellungsschlüssel ein. Übernommen werden alle Termine einschließlich Serien und Ausnahmen sowie die Terminkategorien; Kategorien mit gleichem Namen werden zusammengeführt. Das Passwort wird nicht gespeichert, Kal3nder bleibt unverändert. Die Übernahme ist wiederholbar: nichts wird doppelt angelegt, gelöschte Termine bleiben gelöscht. Abweichungen vom Rhythmus, Urlaubsplanungen, Zeitbuchungen und Tagesregeln werden nicht übernommen, weil Dienst und Konten in R3nkMän geführt werden; die App nennt Ihnen, wie viele davon in der Sicherung stehen.',
    'Import (ab 2.19.0): Im Kalender unter „Import“ übernehmen Sie Termine aus einer .ics-Datei oder einer ZIP-Datei, etwa dem Export aus dem Google Kalender (Google → Einstellungen → Importieren & Exportieren → Exportieren). Sie wählen die Kalender aus der Datei und eine Kategorie für neue Termine. Wiederkehrende Termine werden als Serien übernommen, besondere Regeln (zum Beispiel „jeden ersten Montag“) als Einzeltermine bis zwei Jahre voraus. Ein erneuter Import ist gefahrlos: bekannte Termine werden aktualisiert, nichts wird doppelt angelegt, gelöschte bleiben gelöscht, die Kategorie bleibt.',
    'Sicherheitsabfrage und Mehrfachauswahl (ab 2.47.0): Vor jedem Löschen fragt die App „Wirklich löschen?“; mit „Abbrechen“ bleibt alles, wie es ist. In Finanzen → Buchungen wählen Sie mit „Auswählen“ (am Handy auch langes Drücken) mehrere Buchungen und ändern deren Kategorie oder löschen sie auf einmal; Buchungen vor dem Abschlusstag bleiben unverändert, Transfers bleiben beim Umkategorisieren unverändert.',
    'Regelbuchungen (ab 2.47.0): Löschen Sie eine einzelne Regelbuchung, fällt nur dieser Termin weg; die Serie läuft weiter. Künftige Termine lassen Sie in der Vorlage (Finanzen → Budget → Wiederkehrende Buchungen) mit „Termin auslassen“ aus; das Kreuz am Chip nimmt den Termin zurück. Die ganze Serie beenden Sie mit „Löschen“ in der Vorlage.',
    'Suche (ab 2.47.0): Die Suche findet zusätzlich Körperwerte im Sport sowie Regelbuchungen, Fixkosten und Budgets in Finanzen; ein Tipp öffnet den Wert beziehungsweise Finanzen → Budget.',
    'Kopieren (ab 2.45.0): In Buchung, Termin, Reiteinheit, Lauf, anderem Sport, Fahrzeugkosten und Aufgabe gibt es beim Bearbeiten den Knopf „Kopieren“. Er öffnet einen neuen Eintrag mit denselben Werten, das Datum steht auf heute; Sie ändern nur, was anders ist, und speichern. Das Original bleibt unverändert. Bei Läufen und Sport bleiben Dauer, Puls, Anstrengung, Wetter und Bemerkung leer, bei Fahrzeugkosten der Kilometerstand, bei Reiteinheiten Bewertungen und Bemerkung. Ein kopierter Termin ist immer ein Einzeltermin, eine kopierte Aufgabe ist offen.',
    'Suche (ab 2.44.0): Die Suche findet zusätzlich Pferde-Gesundheit, Pferdekalender, Tagesnotizen, Übungen und Details der Reiteinheiten, Turnier-Checklisten und weitere Pferdefelder (Zuchtname, Rasse, Eltern, Tierarzt, Schmied, Versicherung, Chip, Ziele). Das Suchfeld oben ist in hellen Farbschemen jetzt gut lesbar.',
    'Suche (ab 2.19.0): Die Suche findet jetzt auch Termine nach Titel, Ort und Notiz (Filter „Kalender“); ein Tipp auf den Treffer öffnet den Termin.',
    'Monatsansicht (ab 2.18.1): Die Kalenderwoche steht klein in der Montagskachel, die Zellen sind dadurch breiter und etwas flacher.',
    'Ebenen (ab 2.18.0): Unter „Ebenen“ blenden Sie Dienst, Termine, Reiten / Pferd, Sport, Aufgaben und Fristen einzeln ein oder aus, zum Beispiel nur die Termine, wenn der Dienst gerade stört. Das gilt in allen Ansichten und wird nur für dieses Gerät gemerkt.',
    'Neu (ab 2.18.0): Der Knopf „Neu“ legt einen Termin an, ändert den Dienst des gewählten Tages oder legt eine Aufgabe an.',
    'Termine (ab 2.17.0): Mit „Neu“ → „Termin“ über dem Kalender, im Tagesblatt oder unter Start → Schnell legen Sie einen Termin an: Titel, Beginn und Ende (oder ganztägig), Kategorie, Ort und Notiz. Die Uhrzeit tippen Sie einfach ein („930“ ergibt 9:30); das Uhr-Symbol daneben öffnet auf Wunsch die Uhr. Ist das Ende nicht nach dem Beginn, setzt die App es eine Stunde später. Links im Monat steht die Kalenderwoche. Ein Termin kann über mehrere Tage gehen. Termine erscheinen im Monat als farbiger Balken mit Titel (Farbe der Kategorie; passen nicht alle in den Tag, steht „+n“ darunter), im Tagesblatt mit Uhrzeit und auf der Startseite unter „Nächste Termine“ und „Die nächsten 7 Tage“. Antippen öffnet den Termin zum Ändern oder Löschen.',
    'Serien: Unter „Wiederholen“ wählen Sie täglich, wöchentlich (an einem oder mehreren Wochentagen), monatlich oder jährlich, dazu „alle n …“ und optional ein Ende der Serie. Ändern oder löschen Sie einen Termin einer Serie, fragt die App: „Nur dieser Termin“, „Dieser und alle folgenden“ oder „Alle Termine der Serie“. Monatliche Serien am 31. fallen in Monaten ohne 31. aus, jährliche am 29.02. gibt es nur in Schaltjahren.',
    'Kategorien: Mit „Kategorien“ über dem Monat legen Sie Kategorien mit Name und Farbe an, ändern oder löschen sie. Vorgegeben sind Privat, Arzt / Gesundheit, Familie, Lehrgang / Fortbildung, Urlaub und Sonstiges. Wird eine Kategorie gelöscht, bleiben ihre Termine erhalten und erscheinen grau.',
    'Termine und Kategorien werden wie alles andere zwischen Handy und PC abgeglichen. Beide Geräte müssen dafür 2.17.0 oder neuer haben; eine ältere Version lehnt Abgleich-Dateien der neuen Version mit einem Hinweis ab. Darum am besten beide Geräte am selben Tag aktualisieren.',
  ]),
  HelpTopic('Aufgaben', 'Einfache To-do-Listen.', [
    'Aufgaben mit „+“ anlegen, optional mit Fälligkeit und Liste.',
    'Erledigte Aufgaben abhaken; sie bleiben sichtbar, bis Sie sie löschen.',
    'Die Listen (Kategorien) bearbeiten Sie in den Einstellungen unter „Auswahllisten und Personen“.',
  ]),
  HelpTopic('Sport', 'Laufen, Kraft und anderer Sport. Es gibt kein Wochenziel.', [
    'Übersicht: Summen je Monat und Jahr (Kilometer, Läufe, Krafttage, Sätze).',
    'Vergleich (ab 2.48.0): Der Reiter „Vergleich“ stellt zwei Jahre oder zwei Monate gegenüber: Einheiten, Sporttage, Stunden, Läufe, Laufkilometer, Ø Pace, Krafttage, Sätze, Volumen, Reiten und anderer Sport, jeweils mit Unterschied und Prozent (bei der Pace ist schneller besser). Bei Jahren zeigt das Diagramm die Monate beider Jahre; oben wählen Sie das Maß (Einheiten, Läufe, Laufkilometer, Krafttage, Volumen, Reiten, anderer Sport, Stunden). Bei Monaten zeigt es die Einheiten nach Art. Unten fasst „Alle Jahre“ jedes Jahr mit Daten in einer Zeile zusammen. Es zählen nur erledigte Einheiten; es werden keine Daten verändert.',
    'Laufen: Datum, Strecke, Zeit. Tempo wird berechnet. Zeiten dürfen als mm:ss oder h:mm:ss eingegeben werden.',
    'Filter: Laufen filtert nach Einheit (z. B. Dauerlauf), Strecke von/bis in km sowie Jahr und Monat; oben stehen Anzahl, Kilometer und Zeit der gefilterten Läufe. Krafttraining: Tippen Sie eine Übung ein (der Namensteil genügt), dann erscheinen alle Trainingstage mit dieser Übung, jeweils mit den Sätzen der Übung (Gewicht × Wiederholungen); dazu Jahr und Monat. Anderer Sport filtert nach Jahr und Monat. „Filter zurücksetzen“ löscht alles; der Filter bleibt beim Wechsel der Reiter erhalten.',
    'Kraft: Pro Tag mehrere Sätze mit Übung, Gewicht und Wiederholungen.',
    'Satz kopieren: Das Kopier-Symbol rechts an einem Satz legt einen neuen Satz mit denselben Werten an. Die Reihenfolge zählt hoch, die Satznummer bleibt; vor dem Speichern können Sie alles ändern. Das Volumen ist die Summe aus Gewicht × Wiederholungen je Eintrag.',
    'Verlauf einer Übung: Im Krafttag öffnet das Diagramm-Symbol an einem Satz den Verlauf dieser Übung: Bestgewicht, geschätztes Maximum (Gewicht × (1 + Wiederholungen ÷ 30), nur ein Schätzwert), Volumen je Trainingstag und ein Diagramm. Wenn Sie beim Speichern eines Satzes ein höheres Gewicht als je zuvor (mit mindestens 1 Wiederholung) schaffen, meldet die App „Neuer Bestwert“.',
    'Neue Übungen tippen Sie einfach ein. In Auswahllisten (Kategorie, Konto, Person …) gibt es ganz unten „＋ Neu anlegen …“.',
    'Anderer Sport: Alles, was nicht Laufen oder Kraft ist, mit Dauer und Notiz.',
    'So wird gerechnet – Kraft: Volumen = Gewicht × Wiederholungen je Eintrag, addiert über alle Einträge des Tages. Ein Eintrag ist ein Satz; drei gleiche Sätze legen Sie als drei Einträge an (am schnellsten mit dem Kopier-Symbol). Die Satz Nr. ist nur eine Beschriftung und geht nicht in die Rechnung ein, die Reihenfolge ist nur die Reihenfolge der Übungen am Tag. Ein Krafttag ist ein Tag mit mindestens einem Satz.',
    'So wird gerechnet – Laufen: Tempo = Zeit ÷ Strecke (min/km). Monats- und Jahressummen addieren Kilometer und Zeit; das Durchschnittstempo ist Gesamtzeit ÷ Gesamtstrecke, nicht der Mittelwert der Einzeltempi.',
    'Vorlagen für Krafttage: Öffnen Sie einen Tag mit Sätzen und tippen Sie oben auf das Lesezeichen mit Plus („Als Vorlage speichern“). Die Vorlage merkt sich Übungen, Reihenfolge, Sätze und Wiederholungen, aber keine Gewichte. An einem neuen Tag legt „Aus Vorlage“ (Lesezeichen-Symbol) alle Sätze auf einmal an, und zwar mit den zuletzt benutzten Gewichten jeder Übung. Alles bleibt danach einzeln änderbar. Liegen am Tag schon Sätze, zählt die Reihenfolge dahinter weiter. Vorlagen löschen Sie in der Auswahl mit dem Papierkorb; schon angelegte Tage bleiben.',
    'Leistungen (ab 2.26.0): Der Reiter „Leistungen“ sammelt Profil (Geburtsdatum, Größe, Geschlecht; das Alter rechnet sich selbst), Gewicht, Pulswerte, Pulszonen, VO2max und Bestzeiten. Jeder Wert wird mit Datum, Quelle und Notiz abgelegt; eine Änderung legt einen neuen Wert an, der alte bleibt im „Verlauf und Ablage“ (mit Vorher → Nachher). Unten vergleichen Sie zwei beliebige Tage.',
    'Pulszonen (ab 2.26.0): Vier Spalten nebeneinander: Berechnet (Karvonen: Ruhepuls + Anteil × (Maximalpuls − Ruhepuls), Zonen ab 50, 60, 70, 80, 90 %; Maximalpuls ein Messwert, sonst Tanaka 208 − 0,7 × Alter), Test (LTHR nach Friel), Labor (LT1/LT2 oder eingetragene Zonengrenzen) und Frei (Ihre eigenen Grenzen). Gültig ist automatisch Labor vor Test vor Frei vor Berechnet, oder die Spalte, die Sie bei „Gültig“ wählen; ein Haken markiert sie. Weicht eine Spalte um 5 Schläge oder mehr von der Berechnung ab, steht ein Hinweis. „So wird gerechnet“ zeigt die Formeln.',
    'VO2max und Bestzeiten (ab 2.26.0): Gültig ist ein gemessener Wert (Labor vor Test vor Uhr vor Eigene), sonst die Schätzung aus der besten Wettkampfzeit nach Daniels (VDOT), sonst grob aus dem Puls (15,3 × Maximalpuls ÷ Ruhepuls). Bestzeiten über 5, 10, 21,1 und 42,2 km: „Wettkampf“ aus Ihren Einträgen, „Training“ aus dem schnellsten erledigten Lauf der Streckenlänge bis 3 % darüber (anteilig umgerechnet), dazu eine Prognose nach Riegel.',
    'Bestzeit von Hand (ab 2.29.2): Unter Leistungen → Bestzeiten trägt „Bestzeit eintragen“ eine Zeit als Wettkampf oder als Training ein. Eine von Hand eingetragene Trainingszeit ersetzt die automatische Trainingszeit der Strecke. Die automatische Zeit aus den Läufen enthält Ein- und Auslaufen und ist deshalb eher zu langsam; der Schalter „Trainingsläufe automatisch auswerten“ schaltet sie ganz ab.',
    'Alte Laufliste einlesen (ab 2.39.0): Unter Sport → Import liest „Excel-Datei wählen“ auch die Laufliste der Jahre vor 2026 ein (Blatt „Laufen“, Spalten Datum, Strecke, Zeit, Bemerkung, Wetter, Ø HF, HF max, Schuhe, Uhr; die Kopfzeile darf weiter unten stehen). Der Lauftyp ergibt sich aus der Bemerkung: Intervall → Intervalllauf, Regeneration → Regenerationslauf, langsam, gemütlich, Zone 1-2 oder Zone 2 → lockerer Dauerlauf, schnell, zügig oder Tempoläufe → Tempolauf, Testlauf → Wettkampf Testlauf, alles andere und ohne Bemerkung → Dauerlauf. Die Bemerkung bleibt vollständig als Notiz erhalten (z. B. „Puls ungenau“). Ein Strich oder „def.“ beim Puls bleibt leer, „Suunti“ wird zu „Suunto“. Ein Lauf ist an Datum, Strecke und Zeit erkannt: Zweimal einlesen legt nichts doppelt an, auch wenn in der Liste Zeilen gestrichen wurden. Das Ergebnis nennt die Zahl der Läufe je Lauftyp.',
    'Geplante Einheiten (ab 2.26.0): In Laufen, Kraft und Anderer Sport legt „Planen“ eine Einheit mit Zustand „Geplant“ an. Sie ist gekennzeichnet und zählt in keiner Statistik, Bestzeit und Auswertung. Nach der Einheit antippen, auf „Erledigt“ stellen und die tatsächlichen Werte anpassen; dann zählt sie. „Ausgefallen“ bleibt sichtbar, zählt nie. Geplante Einheiten lassen sich löschen. Im Krafttag gilt der Zustand für den ganzen Tag („Als erledigt eintragen“). Der Filter „Zustand“ zeigt nur geplante oder erledigte Einheiten. Im Excel-Export stehen sie auf dem eigenen Blatt „Geplante Einheiten“.',
    'Geplante Einheiten anzeigen (ab 2.29.0): Geplante Sporteinheiten erscheinen nur dort, wo Sie es einschalten, und sind überall aus. Im Kalender: Ebenen → „Geplante Sporteinheiten“ (dezent, mit „Geplant:“ davor, auch in Woche, Tag und Jahr). Auf der Startseite: Einstellungen → Startseite → „In Heute und den nächsten Tagen“ (Heute und die nächsten 7 Tage) und „In den Hinweisen“ (eine Zeile für vergangene, nicht nachgetragene Einheiten). Ausgefallene und erledigte Einheiten erscheinen dort nie als geplant.',
    'Trainingsbelastung (ab 2.27.0): Auf der Seite „Leistungen“ rechnet die Karte „Trainingsbelastung“ aus Dauer und Durchschnittspuls jeder Einheit eine Belastungszahl (TRIMP nach Banister, mit Ruhe- und Maximalpuls des jeweiligen Tages und je nach Geschlecht im Profil). Ohne Puls gilt Dauer × Anstrengung (1–10) × 0,3; die Anstrengung tragen Sie bei Läufen und anderem Sport ein. Gezeigt werden die Wochenbelastung der letzten 12 Wochen (geplante Einheiten als heller Aufsatz), das Verhältnis Akut : Chronisch (letzte 7 Tage ÷ Wochenschnitt der letzten 28 Tage; 0,8 bis 1,3 grün, bis 1,5 gelb, darüber rot, darunter Trainingsrückstand), Fitness, Ermüdung und Form sowie die Zeit je Pulszone. Krafttraining zählt mit, sobald Sie am Krafttag oben auf die Karte „Dauer und Anstrengung“ tippen und Dauer (dazu Anstrengung 1–10 oder Ø Puls) eintragen; die Angaben gelten für den ganzen Tag. Geplante Einheiten zählen nie in die Belastung.',
  ]),
  HelpTopic('Finanzen', 'Konten, Buchungen, Budget und Berichte.', [
    'Kategorien und Unterkategorien (ab 2.42.0): Unter Einstellungen → Auswahllisten → „Kategorien (Finanzen)“ öffnet ein Tipp auf eine Kategorie ihre Unterkategorien. Eine Unterkategorie umbenennen ändert sie in allen bisherigen Buchungen dieser Kategorie, in wiederkehrenden Buchungen und Fixkosten. „In andere Kategorie verschieben“ hängt alle ihre Buchungen in eine andere Kategorie um. Eine Kategorie umbenennen nimmt Budget, Fixkosten, wiederkehrende Buchungen und die Unterkategorien mit. Auswertungen rechnen immer aus den Buchungen und zeigen die neuen Namen deshalb auch für vergangene Jahre.',
    'Konten: Girokonten, Sparkonten, Depot. Kontostände ergeben sich aus den Buchungen.',
    'Buchungen: Neue Buchung mit „+“. Kategorie und Konto wählen. Umbuchungen zwischen Konten sind möglich.',
    'Übersicht, Jahresbericht und Verlauf zeigen Einnahmen, Ausgaben und Sparquote.',
    'Vergleich (ab 2.48.0): Der Reiter „Vergleich“ stellt zwei Jahre oder zwei Monate nebeneinander. Oben wählen Sie „Jahre“ oder „Monate“ und mit A und B die beiden Zeiträume (zuerst das laufende Jahr gegen das Vorjahr, bei Monaten derselbe Monat im Vorjahr). Optional wählen Sie ein Konto und schalten einmalige Posten ein oder aus. Die Tabelle zeigt Einnahmen, Ausgaben, Überschuss, Sparquote und Buchungen mit Unterschied und Prozent; grün ▲/▼ heißt besser, rot schlechter (mehr Ausgaben sind schlechter, mehr Überschuss besser). Darunter zeigt ein Diagramm bei Jahren die Monate beider Jahre (Ausgaben, Einnahmen oder Überschuss), bei Monaten Einnahmen, Ausgaben und Überschuss; danach folgen die Ausgaben (oder Einnahmen) je Kategorie als Doppelbalken. Es gelten dieselben Regeln wie in Übersicht und Jahresbericht (Transfers, geplante Buchungen). Es werden keine Daten verändert.',
    'Budget: Monatsziele je Kategorie; Ampel grün/gelb/rot zeigt den Stand.',
    'Prüfung: Findet Auffälligkeiten wie doppelte Buchungen oder fehlende Kategorien.',
    'Kredit und Löschen (ab 2.21.0): Ein negativer Startsaldo (z. B. -5000, das Minuszeichen gibt es jetzt auch auf der Handy-Tastatur) legt ein Konto als Kredit an; es erscheint rot und mit dem Hinweis „im Minus“. „Konto löschen“ steht im Konto-Dialog ganz unten, auch am Handy. Hat das Konto noch Buchungen, bleibt es erhalten und die App erklärt, dass Sie es stattdessen ausblenden können.',
    'Transfers in der Übersicht (ab 2.21.0): Ist ein Konto gewählt, zeigt die Übersicht „Transfers aus“ für das Quellkonto (mindert dessen Überschuss) und beim Zielkonto zählt der eingehende Transfer zu den Einnahmen („davon … Transfer von …“). Ohne Kontoauswahl heben sich Transfers auf. Die Sparquote rechnet nur mit echten Einnahmen und Ausgaben.',
    'Monatsabschluss (ab 2.24.0): Einstellungen → „Monatsabschluss starten“ führt in vier Schritten durch das Monatsende: 1. Kontostände zum Monatsende ansehen und mit der Bank abgleichen, 2. Auffälligkeiten prüfen (Datenprüfung und Finanz-Prüfung, mit Zähler), 3. Sicherung anlegen, 4. Abschlusstag auf den Monatsletzten setzen. Standard ist der letzte abgeschlossene Monat. Die Sperre lässt sich in den Einstellungen wieder aufheben.',
    'Erinnerungen und Widget (ab 2.25.0, nur Android): Einstellungen → „Erinnerungen und Widget“. Mit „Erinnerungen als Benachrichtigung“ meldet sich das Handy vor Terminen mit Uhrzeit (Vorlauf einstellbar), um 8:00 Uhr bei ganztägigen Terminen und fälligen Aufgaben sowie eine Woche vorher und am Tag bei TÜV/HU. Geplant wird für die nächsten drei Wochen und bei jeder Änderung und jedem Öffnen der App neu. Das Widget fügen Sie auf dem Startbildschirm hinzu (Widgets → R3nkMän – Heute); es zeigt Datum, Dienst, Termine, Aufgaben und Fristen von heute, wenn „Inhalte im Handy-Widget“ an ist. Beides ist zunächst aus, weil die Texte dafür unverschlüsselt in der App liegen müssen; Ausschalten löscht sie wieder. Mit „Test-Erinnerung“ prüfen Sie, ob Benachrichtigungen ankommen.',
    'Widget „Übersicht“ (ab 2.28.0, nur Android): Zweites, größeres Widget (Widgets → R3nkMän – Übersicht). Einschalten unter Einstellungen → Erinnerungen und Widget → „Widget Übersicht“; darunter wählen Sie einzeln Heute (Dienst und Termine), Finanzen des Monats (zunächst aus, weil die Beträge sonst auf dem Startbildschirm sichtbar sind), Hinweise (überfällige und bald fällige Aufgaben, TÜV/HU in 30 Tagen) und Schnellknöpfe. Die Knöpfe ＋ Termin, ＋ Aufgabe und ＋ Buchung öffnen die App direkt mit dem leeren Formular. Auch hier liegen die gezeigten Texte unverschlüsselt in der App; Ausschalten löscht sie.',
    'Abend vorher und Ruhezeit (ab 2.35.0): Unter Einstellungen → Erinnerungen, sobald „Erinnerungen als Benachrichtigung“ an ist. „Abend vorher“ schickt am Vorabend (Uhrzeit einstellbar, zunächst 20:00) eine Übersicht über den nächsten Tag: Dienst, Termine, Aufgaben und TÜV/HU. Tage ohne Eintrag und ohne Dienst bleiben still. Mit „Ruhezeit“ (zunächst 22:00 bis 7:00 Uhr) erscheint in diesem Zeitraum nichts; was hineinfällt, kommt am Ende der Ruhezeit. Ein Termin mit Uhrzeit meldet sich trotzdem noch vor seinem Beginn. Beides ist zunächst aus und gilt nur für das Gerät, an dem Sie es einstellen.',
    'Erinnerungen am PC (ab 2.35.0): Auch am PC lassen sich Erinnerungen einschalten (Einstellungen → Erinnerungen). Sie erscheinen als Fenster mit „OK“ und „In 10 Minuten erneut“, solange R3nkMän läuft; die App prüft alle 30 Sekunden. War sie geschlossen, holt sie beim Start nach, was in den letzten 12 Stunden fällig wurde, aber nichts aus der Zeit vor dem Einschalten. Ist die App durch Passwort oder Fingerabdruck gesperrt, erscheint nichts. Am PC liegt nichts außerhalb der verschlüsselten Datenbank. „Test-Erinnerung jetzt zeigen“ prüft das Fenster.',
    'Erinnerung je Termin und Aufgabe (ab 2.38.0): Im Formular eines Termins und einer Aufgabe gibt es das Feld „Erinnerung“. „Standard laut Einstellungen“ lässt alles wie bisher. „Keine Erinnerung“ schaltet sie für diesen Eintrag aus. „Eine Zeit vor dem Beginn“ (nur Termine mit Uhrzeit) erinnert zum Beginn oder 5 Minuten bis 2 Tage vorher. „Am Tag oder Tage vorher, um …“ erinnert am Tag selbst oder 1, 2, 3 oder 7 Tage vorher zu einer wählbaren Uhrzeit; so geht es auch bei ganztägigen Terminen und bei Aufgaben, bei denen es sich auf die Frist bezieht (ohne Frist wirkt es nicht). Bei einer Terminserie gilt die Wahl für jeden Termin der Serie. Die Ruhezeit gilt weiter: Fällt die Erinnerung hinein, kommt sie an deren Ende. Die Erinnerungen müssen dafür unter Einstellungen eingeschaltet sein. Die Wahl wird mit dem Termin bzw. der Aufgabe gespeichert und zwischen den Geräten abgeglichen.',
    'Widgets gestalten (ab 2.30.0, nur Android): Unter Einstellungen → Erinnerungen und Widget → „Darstellung der Widgets“ wählen Sie die Schriftgröße (Klein, Normal, Groß, Sehr groß) und den Hintergrund (Petrol wie die App, Dunkel, Hell, Durchsichtig). Beides gilt für die Widgets „Heute“ und „Übersicht“. Bei der Übersicht ändern die Pfeile neben Heute, Finanzen und Hinweisen die Reihenfolge; die Schnellknöpfe bleiben unten. Die Beträge der Finanzen stehen fett: Einnahmen grün, Ausgaben rot, der Überschuss grün im Plus und rot im Minus. Bei großer Schrift passen weniger Zeilen hinein; ziehen Sie das Widget dann auf dem Startbildschirm größer.',
    'Morgen und nächste 7 Tage im Widget (ab 2.39.0, nur Android): Das Widget „Übersicht“ hat zwei weitere Teile, jeder mit eigenem Haken unter Einstellungen → Erinnerungen und Widget und mit den Pfeilen verschiebbar: „Morgen“ zeigt Dienst, Termine und Aufgaben des nächsten Tages, „Nächste 7 Tage“ eine Zeile je Tag, z. B. „Mi 17.12.: Dienst: F · 18:00 Zahnarzt · Aufgabe: Steuer“. Tage ohne Dienst und ohne Eintrag fehlen. Ist „Morgen“ auch an, beginnen die 7 Tage übermorgen. Beide Teile sind zunächst aus. Das Widget zeigt höchstens 20 Zeilen und blättert nicht; ziehen Sie es dafür auf dem Startbildschirm größer (etwa 4 × 4 Felder). Heute, Morgen und die 7 Tage stellen sich kurz nach Mitternacht von selbst auf den neuen Tag um, auch wenn die App nicht geöffnet wurde.',
    'Übersichtlicheres Widget (ab 2.32.0, nur Android): Im Widget „Übersicht“ steht zwischen den Teilen ein kleiner Abstand, die Überschriften der Teile sind fett und unterstrichen.',
    'Farbschemen aus Kal3nder (ab 2.24.0): Unter Design → Aussehen (bis 2.42.0: Einstellungen) gibt es zusätzlich elf Schemen aus Kal3nder (Hell, Blau, Sand, Rose, Sand-Petrol, Kontrast hell, Dunkel, Wald, Violett, Nacht, Kontrast dunkel). Ampelfarben und Dienstfarben bleiben in allen Schemen gleich.',
    'Urlaubsplanung (ab 2.23.0): Unter Arbeit → Urlaub und Konten steht „Urlaubsplanung“. Mit „Neue Planung“ geben Sie Name, Zeitraum, Art und Wochentage an. Die Vorschau zeigt Tage, Stunden nach Dienstplan, den Stand PLAN und den Verfall vorher und nachher und warnt, wenn der Urlaub überzogen wäre. Tage, die schon geplant sind, werden nicht doppelt belegt. „Planen“ trägt „Urlaub geplant“ ein (IST-Konto unverändert). „Als genommen eintragen“ macht daraus echte Urlaubstage; „Plan löschen“ gibt die geplanten Tage wieder frei.',
    'Navigation einstellen (ab 2.23.0): Unter Design → Navigation (bis 2.42.0: Einstellungen) ordnen Sie die Rubriken mit den Pfeilen. Die ersten vier stehen am Handy unten in der Leiste, die übrigen im Menü „Mehr“; am PC gilt dieselbe Reihenfolge im Seitenmenü. Das gilt nur für dieses Gerät.',
    'Konten: Unter Konten legen Sie Konten mit „＋ Konto“ an. Tippen Sie auf ein Konto, um es umzubenennen (Buchungen ziehen mit), den Startsaldo zu setzen, es auszublenden (verschwindet aus Listen) oder zu löschen (nur ohne Buchungen). „Nicht berücksichtigen“ nimmt die Buchungen des Kontos aus Auswertung, Budget und Gesamtsumme heraus.',
    'Geplante Buchungen: Buchungen mit Datum nach heute zählen standardmäßig erst, wenn sie fällig sind. Auf der Übersicht oder unter Konten schalten Sie „Geplante Buchungen mitrechnen“ ein, dann zählen sie sofort. Beide Schalter sind dieselbe Einstellung: sie stehen immer beide an oder beide aus.',
    'Budget: Mit „Budget verwenden“ schalten Sie das ganze Budget aus (Werte bleiben gespeichert). Unter „Budgets bearbeiten“ hat jede Kategorie einen eigenen Schalter.',
    'Budget monatlich: Im Reiter Budget wählen Sie neben dem Jahr einen Monat. Dann zeigt Budget Soll / Ist nur diesen Monat (Soll = ein Monatsbudget), ebenso die größten Ausgaben und die Fixkostenquote. Ohne Monat gilt das ganze Jahr.',
    'Fixkosten bearbeiten: „Fixkosten bearbeiten“ öffnet die Liste aller Fixkostenzeilen. Der Schalter links nimmt eine Zeile aus Liste, Summe und Quote heraus, zum Beispiel Reitbeteiligung, Reitunterricht oder Autokredit, wenn Sie sie selbst steuern können und sie keine zwingenden Fixkosten sind. Ein Tipp auf die Zeile legt einen Zeitraum fest (von/bis): Dann zählt die Zeile nur für Buchungen in dieser Zeit, etwa bei einem Kredit, der nur bis zu einem Datum läuft. Der Papierkorb entfernt die Zeile aus der Liste; Buchungen bleiben immer erhalten. Neue Zeilen kommen mit „Fixkosten ergänzen“.',
    'Übersicht: Die Übersicht öffnet mit dem aktuellen Monat. Mit den Filtern oben wählen Sie Jahr, Monat oder „alle“.',
    'Diagramme: Am Ende der Übersicht zeigt ein Tortendiagramm die Verteilung der angezeigten Ausgaben nach Kategorie (die sieben größten einzeln, der Rest als „Übrige“, mit Prozent und Betrag). Es folgt den Filtern oben, auch dem Monat. Am Ende des Jahresberichts stellt ein Balkendiagramm Einnahmen und Ausgaben je Monat des gewählten Jahres gegenüber.',
    'Tabellen: Jahresspalten stehen links mit dem neuesten Jahr, nach rechts folgen die Vorjahre.',
    'Mit Bank abgleichen: Unter Konten tippen Sie auf „Mit Bank abgleichen“. Wählen Sie Konto und Stichtag und tragen Sie den Kontostand laut Bank ein. Die App zeigt den Saldo im Programm (alle Buchungen bis einschließlich zum Stichtag), die Differenz und die letzten Buchungen. Bei einer Differenz nennt sie mögliche Ursachen: eine Buchung in genau der Höhe der Differenz, doppelt erfasste Buchungen, einen fehlenden Startsaldo oder Buchungen nach dem Stichtag. Es wird nichts automatisch geändert. Stimmt alles, merken Sie mit „Als abgestimmt merken“ den Tag; er steht dann am Konto („abgestimmt am …“).',
    'Budget in der Monatsansicht: Wählen Sie oben einen Monat, zeigt die Fixkosten-Tabelle nur diesen Monat und die zwei Monate davor zum Vergleich, und die Fixkostenquote bezieht sich auf den Monat. „Größte Einzelausgaben“ nennt dann nur die größten Ausgaben dieses Monats. Mit „Alle“ sehen Sie wieder das ganze Jahr.',
    'Wiederkehrende Buchungen: Im Reiter Budget unter „Wiederkehrende Buchungen“ legen Sie mit „Vorlage“ regelmäßige Buchungen an (Miete, Versicherung, Abo, Gehalt, Umbuchung). Sie wählen Art, Betrag, Konto, Kategorie, Rhythmus (monatlich, vierteljährlich, jährlich oder alle X Wochen), den ersten Termin und optional ein Ende. Die App legt daraus beim Start und nach jeder Änderung die Buchungen des laufenden Monats an, schon ab dem Monatsersten, nichts doppelt. Die Buchungen späterer Monate erscheinen erst in ihrem Monat. Liegt der Termin nach heute, ist die Buchung „geplant“ und zählt erst bei Fälligkeit, außer Sie schalten auf der Übersicht oder unter Konten „Geplante Buchungen mitrechnen“ ein. In der Buchungsliste trägt sie den Zusatz „↻ Regel“. Oben im Kasten „Wiederkehrende Buchungen“ steht, was in diesem Monat noch offen ist (Anzahl, Summe, Antippen öffnet die Buchung). Fällt die echte Buchung auf einen anderen Tag, öffnen Sie die Buchung und ändern das Datum (oder „Auf heute setzen“, „Auf Regeltag zurück“) und bei Bedarf den Betrag. Die nächsten Termine bleiben nach der Regel, nicht nach dem verschobenen Tag. Bereits gebuchte, verschobene, geänderte oder von Ihnen gelöschte Buchungen bleiben bei einer Änderung der Vorlage unberührt und werden nie doppelt angelegt; die App ersetzt nur unveränderte Buchungen, die noch nicht fällig sind. Diese Anpassungen gelten ab Version 2.13.0. Fällt ein Monatstermin (z. B. der 31.) auf einen Tag, den es im Monat nicht gibt, gilt der letzte Tag des Monats.',
    'Vorlage ändern oder löschen: Eine Änderung ersetzt nur die künftigen, noch nicht fälligen Buchungen der Vorlage. Was schon gebucht ist, bleibt unverändert. Einzelne erzeugte Buchungen dürfen Sie in den Buchungen ändern oder löschen, die Vorlage legt sie nicht neu an. Beim Löschen der Vorlage verschwinden die künftigen Buchungen daraus.',
    'In der Prüfung (hier und unter Einstellungen → Datenprüfung): Auf einen Befund tippen springt direkt zum Eintrag, den Sie dann ändern. Mit dem durchgestrichenen Auge „Kein Plausifehler“ wird der Befund künftig nicht mehr gemeldet; unter „Als Kein Plausifehler gemerkt“ holen Sie ihn mit „Wieder prüfen“ zurück.',
  ]),
  HelpTopic('Arbeit', 'Dienste, Arbeitszeit, Urlaub.', [
    'Heute: Dienst des Tages, Beginn/Ende und Pausen eintragen. Die Arbeitszeit wird berechnet.',
    'Kalender: Dienste je Tag zuweisen (Früh, Spät, Nacht, Urlaub, Sonstiges).',
    'Urlaub & Konten: Urlaubstage, Resturlaub und Gleitzeit-/Überstundenkonto.',
    'Urlaub eintragen: Echten Urlaub setzen Sie im Kalender am Tag (Dienst „Urlaub“) oder für mehrere Tage über den Zeitraum. Geplanten Urlaub tragen Sie über das Feld „Urlaub geplant (nur Planung)“ am Tag oder mit dem Schalter „Geplant“ im Zeitraum ein; er ändert den Dienst des Tages nicht. Geplanten Urlaub wieder entfernen: am Tag das Feld „Urlaub geplant“ auf „nicht geplant“ stellen, oder im Zeitraum „Plan löschen“ wählen – das löscht die Planung aller Tage des Zeitraums. Tage mit Dienst sind im Kalender farbig hinterlegt, der heutige Tag hat einen Rahmen.',
    'Darstellung: Unter Urlaub & Konten zeigt das Urlaubskonto je Monat zwei Reihen: IST (nur echter Urlaub) und PLAN (echter plus geplanter Urlaub). Warnungen erscheinen, wenn geplanter Urlaub das Konto übersteigt oder Urlaub zu verfallen droht.',
    'So wird Urlaub gerechnet: Jeder Urlaubstag zählt mit der Sollzeit des Tages (nach Rhythmus) und wird nacheinander verbraucht von: Resturlaub Vorjahr, Zusatzurlaub Vorjahr, Jahresurlaub, aktuellem Zusatzurlaub. Was darüber hinausgeht, steht als „über“ im Konto. Im Stichmonat (Einstellung, meist Oktober, Verfall am Monatsende) wird gekappt: Resturlaub plus Jahresurlaub auf die Urlaubsgrenze (Voreinstellung 240:00), Zusatzurlaub Vorjahr plus aktueller Zusatzurlaub auf die Zusatzurlaubsgrenze (Voreinstellung 44:00). Gekürzt wird immer zuerst der Rest aus dem Vorjahr, erst danach der aktuelle Zusatzurlaub (ab Version 2.14.0). Die Grenzen tragen Sie je Jahr ein; sind sie leer, gilt die Voreinstellung aus Dienste & Einstellungen → Allgemein. Zum Jahreswechsel wird der Stand als Übertrag ins nächste Jahr übernommen. Zusatzurlaub kann manuell oder automatisch aus den Nachtstunden berechnet werden (Dienste & Einstellungen).',
    'Konten von Hand korrigieren (ab 2.31.0): Unter Urlaub & Konten zeigt die Karte „Konten im IST-Zustand“ Stundenkonto, Urlaub (Rest + Jahresurlaub), Zusatzurlaub, AZV, Langzeit- und Mehrarbeitskonto am heutigen Tag (in früheren Jahren am 31.12.), nur mit genommenen Tagen. „Korrektur eintragen“ bucht einen Betrag mit Vorzeichen (z. B. -2:30) ab einem Datum, die Bemerkung ist Pflicht. Die Korrektur zählt ab diesem Tag und wird ins Folgejahr übernommen; beim Urlaub wirkt sie auf den Jahresurlaub, beim Zusatzurlaub auf den aktuellen Zusatzurlaub. Korrekturen werden nie überschrieben: Eine falsche stornieren Sie mit Grund, sie bleibt durchgestrichen im Verlauf.',
    'Mit Zeitnachweis abgleichen (ab 2.31.0): Wie beim Kontenabgleich der Finanzen wählen Sie Konto und Stichtag und tragen den Stand laut Zeitnachweis ein. Die App zeigt ihren eigenen Stand am Ende des Stichtags, die Differenz und mögliche Ursachen: vertauschtes Vorzeichen, Zeitnachweis vom Vormonat, volles Monatssoll schon abgezogen, Urlaub und Zusatzurlaub in einer Zahl, ein Dienst, Urlaubstag, eine Zuführung oder Korrektur in genau der Höhe der Differenz, nur geplante Urlaubstage und große Abweichungen. Stimmt alles, merkt „Als abgestimmt merken“ den Stichtag. Sonst bucht „Differenz als Korrektur buchen“ den Unterschied als Korrektur, mit Stand laut Zeitnachweis und Programm im Verlauf. Vor dem Speichern warnt die App, wenn ein Konto ins Minus ginge, eine Korrektur doppelt wäre, eine frühere nur aufhebt, ungewöhnlich groß ist oder in der Zukunft liegt. Auch eine Zuführung, die größer ist als das Stundenkonto am Tag, fragt vorher nach.',
    'Auswertung: Soll/Ist je Monat.',
    'Stunden abzüglich Monatssoll (ab 2.32.0): Die Karte „Konten im IST-Zustand“ unter Urlaub & Konten zeigt unter dem Stundenkonto zusätzlich „Stunden abzgl. Monatssoll“. Das ist der Stand, wenn das volle Monatssoll des laufenden Monats (laut Dienstplan und Einstellungen) schon am Monatsersten abgezogen ist, so wie es manche Zeitnachweise zeigen: Stundenkonto heute minus das Soll der restlichen Tage des Monats. Am Monatsende ist es dieselbe Zahl. Beim Abgleich mit dem Zeitnachweis stehen beim Stundenkonto beide Stände und beide Differenzen; stimmt der Zeitnachweis mit dem Stand abzüglich Monatssoll überein, ist keine Korrektur nötig. Die übrige Rechnung bleibt unverändert.',
    'Überstunden aus dem Vormonat (ab 2.33.0): Im Kalender unter Arbeit steht über dem Monat als erstes Feld „Überstunden aus [Vormonat]“, zum Beispiel „Überstunden aus November: +12:30“. Das ist der Stand des Stundenkontos am Ende des Vormonats, mit dem der angezeigte Monat beginnt (dieselbe Zahl wie „Konto Monatsende“ im Vormonat, mit Korrekturen, Zuführungen und Kappung), grün im Plus und rot im Minus. Im Januar ist es der Übertrag aus dem Vorjahr. Der Knopf „Heute“ springt zum aktuellen Monat und zeigt den heutigen Tag, auch wenn der Monat schon angezeigt wird; beim Blättern beginnt die Liste wieder beim 1. An der Rechnung ändert sich nichts.',
    'Tagesaktuelles Stundenkonto (ab 2.36.0): Im Kalender unter Arbeit steht über dem Monat statt „Monatsbeginn nach vollem Soll“ jetzt „Tagesaktuelles Stundenkonto“. Das ist der Stand zum Monatsbeginn nach Abzug des vollen Monatssolls plus die bis gestern geleisteten Stunden; der heutige Tag zählt noch nicht mit (dieselbe Rechnung wie „Stunden abzgl. Monatssoll“, am Vortag gemessen). In vergangenen Monaten zählt der ganze Monat („ganzer Monat“, gleich dem Stand am Monatsende), in künftigen Monaten ist noch nichts geleistet („Monat noch nicht begonnen“), dann steht dort der Monatsbeginn nach vollem Soll. Grün im Plus, rot im Minus. Die übrige Rechnung bleibt unverändert.',
    'Stand nach vollem Monatssoll (ab 2.14.0): In der Auswertung steht die Spalte „Beginn n. Soll“ und auf Heute unter „Stundenkonto heute“ der Wert „Nach vollem Monatssoll“. Gemeint ist der Stand, wenn das ganze Monatssoll schon am Monatsersten abgezogen wäre (Übertrag minus Monatssoll, im Monat steigend um das Geleistete). Die bisherigen Werte (Konto Monatsende, Stundenkonto heute) bleiben unverändert; am Monatsende ist es dieselbe Zahl.',
    'Angezeigte Zeiten einstellen (ab 2.37.0): Im Kalender unter Arbeit öffnet der Knopf „Zeiten“ neben „Heute“ eine Liste aller Stundenwerte. Über dem Monat: Überstunden aus dem Vormonat, Soll, Ist, Mehr/Minder, Konto Monatsende, Tagesaktuelles Stundenkonto und Verfall Kappung. In jeder Tageszeile: Ist und Soll je Tag. Jeder Haken blendet den Wert ein oder aus; der Knopf zeigt, wie viele aus sind, zum Beispiel „Zeiten (2 aus)“. „Alle zeigen“ stellt alles wieder her. Die Auswahl merkt sich jedes Gerät für sich (Handy und PC können verschieden sein). An der Rechnung ändert sich nichts.',
    'Krank (ab 2.14.0): Die Dienstart „Krank“ wählen Sie im Kalender wie Urlaub, auch für einen Zeitraum. Sie gilt nur an Diensttagen (an freien Tagen gibt es nichts), schreibt die Stunden des Plan-Dienstes gut und zieht nichts vom Urlaub oder einem anderen Konto ab. Die Nachtstunden des Plan-Dienstes zählen für den Zusatzurlaub mit, wie beim Urlaub. Die Krankheitstage stehen in der Auswertung. Die Dienstart legt die App beim ersten Start von 2.14.0 selbst an, falls es sie nicht schon gibt; Sie können sie wie jede andere Dienstart ändern oder löschen.',
    'Feiertage bearbeiten (ab 2.15.0): Unter Arbeit → Dienste & Einstellungen → Karte „Feiertage“ stehen alle Feiertage des gewählten Jahres. Vorbelegt sind die bundesweiten Feiertage sowie der 24.12. und der 31.12. (nur Soll-frei); Landesfeiertage wie Fronleichnam oder Allerheiligen ergänzen Sie mit „Feiertag hinzufügen“. Tippen Sie einen Eintrag an, um Name, Datum (fest oder Abstand zu Ostersonntag), „Soll-frei“ und „In Kalendern als Feiertag zeigen“ zu ändern, mit dem Papierkorb streichen Sie ihn, mit „Feiertag hinzufügen“ ergänzen Sie einen. Beim Speichern fragt die App: „Nur [Jahr]“ (davor und danach gilt die bisherige Regel) oder „Ab [Jahr]“ (gilt ab diesem Jahr dauerhaft). Frühere Jahre ändern sich nie, damit bleiben Soll und Stundenkonto abgeschlossener Jahre gleich. Die Änderung gilt auch für Start, Reiten-Kalender und Gesamtkalender. Ist „Soll-frei“ aus, bleibt der Tag ein normaler Arbeitstag mit Soll, trägt aber den Namen.',
    'Zusatzurlaub monatlich (ab 2.16.0): Ab dem eingestellten Jahr (Voreinstellung 2027) wird der Zusatzurlaub aus den Nachtstunden nicht mehr als Jahreswert gerechnet, sondern jeden Monat gutgeschrieben. Die Gutschrift eines Monats kommt immer erst am 1. des Folgemonats und ist erst ab dann nutzbar: die Januar-Gutschrift am 1. Februar, die Juni-Gutschrift am 1. Juli, die Oktober-Gutschrift am 1. November (also nach dem Verfall am Monatsende Oktober), die Dezember-Gutschrift am 1. Januar des Folgejahres. Es zählen immer alle zwölf Monate; höchstens 56 Std. im Jahr. Unter Urlaub & Konten steht in der Karte „Zusatzurlaub (Nachtdienst)“ je Monat verdient, Buchungstag und Gutschrift. Den Startwert am 1. Januar (im ersten Jahr der Umstellung 0) oder eine Korrektur tragen Sie je Jahr unter Dienste & Einstellungen ein. Das Jahr der Umstellung (0 = aus, dann Jahreswert wie bisher) stellen Sie unter Allgemein → Ändern ein. Frühere Jahre rechnen weiter mit dem Jahreswert.',
    'AZV-Verfall (ab 2.14.0): Der AZV-Anfangsbestand wird wie bisher von Hand je Jahr eingetragen. Was zum 31.12. noch im AZV-Konto steht, verfällt; das Folgejahr beginnt bei 0, außer Sie tragen dort einen Anfangsbestand ein. Unter Urlaub & Konten steht der verfallende Betrag, ab Oktober warnt Heute davor. Das gilt erstmals für das Ende 2026 (einstellbar unter Dienste & Einstellungen → Allgemein).',
    'Kappung des Stundenkontos (ab 2.14.0): Der Stand des Stundenkontos wird ins Folgejahr übernommen. Am Stichtag (Voreinstellung 31.12.) darf das Konto höchstens die Grenze haben (Voreinstellung 100:00), alles darüber verfällt. Voreinstellung: erstmals 2027 und dann in jedem zweiten Jahr (ungerade Jahre). Grenze, erstes Jahr, Rhythmus (alle … Jahre) und Stichtag stellen Sie unter Dienste & Einstellungen → Allgemein → Ändern ein, ebenso das Ausschalten. Übertragungen ins Langzeitkonto (Urlaub & Konten → Zuführung) mindern das Stundenkonto und damit den Verfall. Ab etwa 100 Tage vor dem Stichtag zeigt Heute, wie viel mit dem jetzigen Plan verfällt. Die Auswertung zeigt die Zeile „Kappung“.',
    'Dienste & Einstellungen: Dienstarten, Sollzeiten, Zuschläge und Jahreswerte festlegen.',
    'Dienste eintragen: Tippen auf einen Tag zeigt die Dienste zum Antippen (dazu Zurück auf Plan, Tauschen/kopieren, Weitere Angaben). Einen Tag lange drücken und weitere antippen wählt mehrere Tage aus (nochmal lange drücken = alle dazwischen); oben ändern Sie sie gemeinsam. „Zeitraum“ bietet Genommen, Geplant, Plan löschen, Zurück auf Plan, Wochentage und eine Vorschau der Tageszahl. Nach jeder Änderung erscheint kurz „Rückgängig“.',
    'Schalttag-Ausgleich beim neuen Rhythmus: Ein = der 29.02. zählt immer mit und wird in Jahren ohne 29.02. übersprungen (wie der bisherige 10-Tage-Rhythmus). Aus = der Rhythmus läuft mit den echten Kalendertagen.',
    'Zeitumstellung bei Nachtdiensten (ab 2.31.0): Unter Dienste & Einstellungen → Allgemein schaltet „Zeitumstellung bei Nachtdiensten berücksichtigen“ die Umstellungsnacht ein. Dann zählt ein Nachtdienst, der in der Nacht der Umstellung läuft, Ende März 1 Std. weniger und Ende Oktober 1 Std. mehr, bei Ist- und Nachtstunden. Gemeint sind Dienste mit mindestens 6 Nachtstunden, gerechnet am Tag ihres Beginns (dem Samstag vor der Umstellung). Sind für den Tag Stunden von Hand eingetragen, gelten diese. Ausgeschaltet (Voreinstellung) zählt jeder Dienst mit seinen festen Stunden wie bisher. Die Rechnung der Konten zählt immer reine Kalendertage; die Umstellung lässt keinen Tag aus und zählt keinen doppelt.',
    'Sommer- und Winterzeit: Der Rhythmus zählt reine Kalendertage, die Zeitumstellung Ende März und Ende Oktober verschiebt ihn nicht. (Bis Version 2.11.0 stand der 10-Tage-Rhythmus zwischen Umstellung im März und Ende Oktober einen Tag zurück: Am Tag nach der Umstellung erschien nochmals der Dienst des Vortags. Ab 2.11.1 behoben; auch Gesamtkalender, Jahresübersicht, Kalenderwochen und Fristen-Tage rechnen jetzt richtig.)',
    'Schichtrhythmus ändern, wenn er sich ändert: Arbeit → Dienste & Einstellungen → Karte „Neuer Rhythmus ab Stichtag“ → „Neuer Rhythmus“. Dort „Gültig ab“ wählen, die Länge in Tagen eingeben (z. B. 21, auch 5 oder 7 sind möglich) und festlegen, mit welchem Tag der Rhythmus am Stichtag beginnt. Dann für jeden Tag den Dienst und die Stunden einstellen und speichern. Bis zum Vortag gilt der bisherige Rhythmus, vergangene Zeiten und Auswertungen ändern sich nicht. Mehrere Wechsel nacheinander sind möglich. Zum Ändern oder Löschen den Eintrag in der Karte antippen.',
    'Den alten 10-Tage-Rhythmus (Karte „Rhythmus (10 Tage)“) ändern Sie nur, wenn sich dessen Inhalt rückwirkend ändern soll. Für einen neuen Rhythmus ab einem Datum immer „Neuer Rhythmus“ nehmen. Einzelne Tage ändern Sie im Kalender oder mit „Heute ändern“.',
  ]),
  HelpTopic('Haushalt', 'PKW, Arzt, Versicherungen und Haushaltsaufgaben.', [
    'PKW: Fahrzeuge, Tankvorgänge, Wartung, TÜV-Termin.',
    'Arzt & Versicherung: Termine, Medikamente, Verträge mit Fälligkeiten.',
    'Aufgaben: Wiederkehrende Haushaltsaufgaben mit Intervall.',
  ]),
  HelpTopic('Auswertungen', 'Berichte zum Drucken und Weitergeben.', [
    'Monatsdruck: Arbeitszeitübersicht für einen Monat als PDF und/oder Excel.',
    'Jahresübersicht: Alle Monate eines Jahres; Sport lässt sich ein- oder ausblenden.',
    'Vorjahresvergleich: Vergleich mit dem Vorjahr. Vorjahreswerte können Sie von Hand überschreiben.',
    'Jahreswechsel: Checkliste mit allen Schritten zum Jahresende, inklusive Übertrag von Urlaub und Gleitzeit.',
    'Jahreswechsel-Erinnerung: Im Dezember und Januar zeigt die Startseite oben eine Karte mit dem Stand der Checkliste und „Checkliste öffnen“. In der Checkliste springt der Pfeil neben einem Punkt direkt an die passende Stelle. „Ausblenden“ versteckt die Karte für dieses Jahr; sie verschwindet auch, wenn alle Punkte abgehakt sind.',
    'Jahresmappe: Wählen Sie das Jahr. Die Mappe fasst Arbeitszeit, Finanzen, Sport, Reiten, PKW und Arzt zusammen, jeweils mit dem Vorjahr, dazu die Ausgaben nach Kategorie und das Reiten je Pferd. Sie sehen sie gleich auf dem Bildschirm und speichern sie als PDF zum Ablegen oder als Excel-Datei mit denselben Zahlen. Die Zahlen sind dieselben wie in den anderen Reitern.',
    'Pferdekosten: Je Pferd die Ausgaben des Jahres nach Kategorie, mit Vorjahr, dazu Kosten je Reiteinheit und je Monat. Grundlage sind Buchungen, denen ein Pferd zugeordnet ist. Die Pferdekosten stehen auch in der Jahresmappe.',
    'Exportformat (PDF, Excel oder beides) wählen Sie oben im Reiter.',
  ]),
  HelpTopic('Notizen', 'Freie Notizen und Checklisten.', [
    'Die Rubrik „Notizen“ (am Handy im Menü „Mehr“) nimmt Notizen und Checklisten auf, die mit den anderen Bereichen nichts zu tun haben, etwa Einkaufs- oder Packlisten.',
    'Neu: unten rechts „Neu“, dann Notiz oder Checkliste. Gespeichert wird beim Zurückgehen. In Checklisten haken Sie Punkte ab, fügen Punkte hinzu, löschen sie mit dem Kreuz und sortieren sie um (lange drücken und ziehen, am PC am Griff rechts).',
    'Übersicht: Suchfeld (durchsucht auch die Punkte), Filter Alle, Notizen, Checklisten und Archiv. Farbe und Anheften helfen bei der Ordnung. Im Menü des Eintrags: Archivieren, Alle Haken entfernen (für wiederkehrende Listen), Erledigte entfernen, Löschen.',
    'Sortieren (ab 2.34.0): Der Knopf „Sortieren“ bietet Zuletzt geändert, Erstellt am, Name A bis Z und Eigene Reihenfolge. Angeheftete Notizen stehen immer oben. „Diese Sortierung als Standard merken“ bestimmt, womit die Übersicht beim Öffnen beginnt. Bei der eigenen Reihenfolge ziehen Sie Einträge lange gedrückt an die gewünschte Stelle (am PC am Griff rechts); die Reihenfolge wird abgeglichen. Verschobene Notizen gelten dabei als geändert.',
    'Kacheln (ab 2.34.0): „Kacheln“ zeigt die Notizen als Quadrate, am Handy drei nebeneinander, am PC mehr. Jede Kachel zeigt Symbol, Titel, Textanfang oder bei Checklisten „x von y“ mit Balken, in der Notizfarbe. „Liste“ schaltet zurück. Ansicht und Standardsortierung merkt sich jedes Gerät für sich.',
    'Drucken: „Als PDF“ in der Übersicht speichert die angezeigten Einträge, im Menü eines Eintrags nur diesen. Alle PDF-Ausgaben der App tragen oben rechts das Logo.',
    'Notizen werden zwischen den Geräten abgeglichen, gesichert und stehen im Excel-Export auf dem Blatt „Notizen“.',
  ]),
  HelpTopic('Geräteabgleich und Sicherung', 'Mehrere Geräte, gleiche Daten.', [
    'Unter Einstellungen → Abgleich zwischen Geräten bringen Sie PC und Handy auf denselben Stand: Am Gerät mit Änderungen eine Abgleich-Datei erstellen (z. B. auf einen USB-Stick), am anderen Gerät einlesen und dort die Gegendatei erstellen.',
    'Wurde derselbe Eintrag auf beiden Geräten geändert, gewinnt die neuere Änderung. Die überschriebene Fassung bleibt als Konflikt erhalten. In der Konfliktliste sehen Sie beide Fassungen nebeneinander (mit Gerät und Zeit) und wählen „Diese behalten“ oder „Andere übernehmen“.',
    'Excel-Export: Unter Einstellungen → „Daten exportieren“ speichern Sie alle Daten als Excel-Datei, für alle Jahre oder ein Jahr. Das Blatt „Buchungen“ hat genau den Aufbau des Money-Manager-Exports (Datum, Konto, Kategorie, Unterkategorie, Notiz, EUR, Einnahmen/Ausgaben, Etikett, Beschreibung, Betrag, Währung); die App kann diese Datei selbst wieder einlesen. Weitere Blätter: Konten, Wiederkehrende Buchungen, Pferde, Reiteinheiten, Läufe, Kraft, Anderer Sport, Arbeitstage, Aufgaben. Die Excel-Datei ist nicht verschlüsselt, auch wenn die App ein Passwort hat. Bewahren Sie sie sicher auf.',
    'WLAN-Abgleich: Das anbietende Gerät zeigt einen 6-stelligen Code, den das andere Gerät eingeben muss: beim ersten Mal und immer, wenn der letzte Abgleich länger als 30 Minuten her ist. Nach jeder Kopplung erscheint automatisch ein neuer Code.',
    'Neu aufsetzen: Der Excel-Export ist eine lesbare Kopie, keine vollständige Sicherung. Für eine Neuinstallation nehmen Sie eine Sicherung („Wiederherstellen“, auch ältere werden auf den neuen Stand gebracht) oder eine Abgleich-Datei. Aus einem älteren Excel-Export holen Sie die Buchungen über Finanzen → Übernahme (Money-Manager-Import) zurück.',
    'Sicherungen entstehen täglich automatisch (die letzten 30 bleiben). Unter Einstellungen → Sicherung können Sie jederzeit selbst sichern oder eine Sicherung zurückspielen.',
    'Datenbank-Update: Braucht eine neue Version eine erweiterte Datenbank (zuletzt 2.17.0 für die Termine), sichert die App beim ersten Start zuerst den bisherigen Stand („sicherung_…_vor-update-schema-10“). Gelingt diese Sicherung nicht, startet die App ohne Update und meldet das; Ihre Daten bleiben dann unverändert.',
  ]),
  HelpTopic('Abschlusstag: Vergangenheit sperren', 'Was vergangen ist, bleibt, wie es war.', [
    'Wozu: Buchungen, Dienste, Sport- und Reiteinträge sind so geschehen, wie sie eingetragen sind. Mit dem Abschlusstag sperren Sie die Vergangenheit, damit sie nicht versehentlich geändert wird.',
    'Setzen: Einstellungen → Abschlusstag → „Abschlusstag setzen“. Wählen Sie den letzten Tag, der gesperrt sein soll, zum Beispiel den 31.12. des Vorjahres, und bestätigen Sie die Rückfrage. Die Sperre gilt dann auf diesem Gerät und über den Abgleich auch auf Ihren anderen Geräten.',
    'Was gesperrt ist: Alles, was ein Datum bis einschließlich dem Abschlusstag hat: Buchungen, Arbeitstage und Dienste, Läufe, Kraftsätze, anderer Sport, Reiteinheiten und Pferdegewichte. Sie lassen sich weder anlegen, ändern noch löschen. Das gilt auch für Importe aus Excel und für Eingaben, die rückwirkend wirken würden. Die App zeigt dann „Gesperrt: Vor dem Abschlusstag lässt sich nichts ändern“.',
    'Was weiter geht: Ansehen, Auswerten, Berichte, Suche und Sichern. Alles ab dem Tag nach dem Abschlusstag ist normal änderbar. Einrichtung und Stammdaten bleiben änderbar, zum Beispiel Konten anlegen, Startsalden, Kategorien, Budget, Vorlagen für wiederkehrende Buchungen (die erzeugen aber nur Buchungen nach dem Abschlusstag) und Pferdestammdaten.',
    'Schichtrhythmus: Ein neuer Rhythmus darf nur ab einem Stichtag nach dem Abschlusstag beginnen. So kann kein Rhythmus rückwirkend die gesperrten Dienste ändern.',
    'Umbenennen (Konten, Kategorien, Auswahllisten): Betrifft ein neuer Name Einträge vor dem Abschlusstag, fragt die App, ob diese den neuen Namen trotzdem bekommen sollen. Nur der Name ändert sich, Beträge und Daten nicht. Die Schalter „Nicht berücksichtigen“ und „Geplante Buchungen mitrechnen“ ändern keine Buchungen, wirken aber auf Auswertungen auch für vergangene Jahre. Darauf weist die App hin.',
    'Aufheben: Wenn Sie wirklich etwas Vergangenes korrigieren müssen, wählen Sie „Sperre aufheben“, ändern Sie, und setzen Sie den Abschlusstag danach wieder. Beides fragt zur Sicherheit nach. Alle Änderungen stehen im Änderungsprotokoll. Wird der Abschlusstag vor den bisherigen gelegt, fragt die App noch einmal nach.',
    'Abgleich: Beim Abgleich zwischen Geräten werden Änderungen aus der Vergangenheit, die ein anderes Gerät noch vor der Sperre gemacht hat, trotzdem übernommen, damit alle Geräte denselben Stand haben.',
  ]),
  HelpTopic('Aussehen', 'Farbschemen.', [
    'Unter Design → Aussehen (ab 2.43.0; vorher in den Einstellungen): Standard (hell, creme), Hell-Kühl, Dunkel, Schwarz (spart bei OLED-Displays Akku), sieben Wolken-Schemen (Hell, Morgenrot, Lavendel, Gold, Dunkel, Abendrot, Mondgold) oder „System folgen“.',
    'Schriftgröße (ab 2.50.0): Unter Design → Schriftgröße stellen Sie „Klein“, „Normal“, „Groß“ oder „Sehr groß“ ein. Sie gilt für die ganze App auf diesem Gerät (PC und Handy getrennt) und wirkt zusätzlich zur Schriftgröße von Windows oder Android. Auswahlfelder, Kacheln, Tabellen und das Seitenmenü wachsen mit. Das Widget auf dem Startbildschirm hat weiter seine eigene Schriftgröße unter Einstellungen → Erinnerungen und Widget.',
    'Form (ab 2.43.0): Unter Design → Form wählen Sie „Klassisch“ (wie bisher) oder „Rund“ (größere Rundungen, weiche Titelzeilen, mehr Luft). Die Form gilt für alle Farbschemen und nur für das Gerät, an dem Sie sie einstellen.',
    'Wolken-Schemen und Figuren (ab 2.43.0): In den Wolken-Schemen erscheinen auf Wunsch Mädchen, Wolkenmännchen, Bär und Pferd als Bilder auf der Startseite, in leeren Listen und auf dem Sperrbildschirm. Unter Design → Aussehen lassen sie sich mit „Figuren aus den Bildern zeigen“ abschalten. Ab 2.49.0 erscheinen sie zusätzlich in allen leeren Listen (Reiten mit dem Pferd, sonst mit dem Bären), oben im Bereich Design, in der Hilfe und im Seitenmenü am PC. Das Kopfbild ist am PC auf eine feste Breite begrenzt und am Handy so hoch wie breit angepasst, damit die Figuren nicht vergrößert und angeschnitten werden. Die Figuren sind nur Bilder und verändern keine Daten.',
    'Design und Anordnung (ab 2.43.0): Farbschema, Form, Startseite und Navigation stehen im Bereich „Design“ direkt hinter den Einstellungen (Handy: Menü „Mehr“). Die Einstellungen sind dadurch kürzer; die Widget-Optionen bleiben unter Einstellungen → Erinnerungen und Widget.',
    'Die Einstellung gilt nur für dieses Gerät.',
  ]),
  HelpTopic('Passwortschutz und Wiederherstellungsschlüssel', 'Daten verschlüsseln und im Notfall wieder öffnen.', [
    'Einrichten: Einstellungen → Schutz und Verschlüsselung → „Passwortschutz einrichten“. Ein Passwort mit mindestens 8 Zeichen wählen, am besten einen Satz. Die App sichert vorher alles und verschlüsselt dann die Datenbank (AES-256-Verfahren). Alle neuen Sicherungen sind ebenfalls verschlüsselt.',
    'Wiederherstellungsschlüssel: Nach dem Einrichten zeigt die App einen Schlüssel aus 64 Zeichen (8 Gruppen zu je 8). Drucken Sie ihn aus oder schreiben Sie ihn ab und legen Sie ihn getrennt vom Gerät ab, z. B. im Ordner mit wichtigen Unterlagen. Ohne Passwort UND ohne diesen Schlüssel kann niemand die Daten lesen, auch ich nicht. Der Schlüssel bleibt gleich, wenn Sie das Passwort ändern.',
    'Passwort vergessen: Auf dem Sperrbildschirm „Passwort vergessen?“ antippen, den Wiederherstellungsschlüssel eingeben (Striche und Groß-/Kleinschreibung sind egal) und ein neues Passwort vergeben. Die Daten bleiben erhalten.',
    'Neues Gerät oder Neuinstallation: App installieren, in den Einstellungen unter Sicherung „Aus Datei wiederherstellen“ wählen (Sicherungsdatei vom USB-Stick). Die App fragt nach dem Wiederherstellungsschlüssel. Danach starten Sie die App neu und richten dort ein neues Passwort ein.',
    'Fingerabdruck (nur Handy): In den Einstellungen „Mit Fingerabdruck entsperren“ einschalten. Das Passwort funktioniert immer zusätzlich, auch wenn der Fingerabdruck nicht erkannt wird.',
    'Sperre: In den Einstellungen wählen Sie, nach wie vielen Minuten im Hintergrund die App wieder nach dem Passwort fragt (Handy 2, PC 15 Minuten voreingestellt, auch „sofort“ ist möglich). „Jetzt sperren“ sperrt sofort.',
    'Ausschalten: „Schutz ausschalten“ entschlüsselt die Daten wieder (Passwort nötig). Die Sicherungen, die vor dem Schutz entstanden sind, sind unverschlüsselt. Löschen Sie sie über „Unverschlüsselte Sicherungen löschen“, wenn der Schutz läuft und Sie sich vom Ergebnis überzeugt haben.',
    'Abgleich-Dateien: Unter Einstellungen → Abgleich zwischen Geräten → „Abgleich-Passwort“ ein eigenes Passwort festlegen und am anderen Gerät dasselbe eintragen (oder beim ersten Einlesen eingeben und merken lassen). Danach sind die Dateien auf dem USB-Stick verschlüsselt. Der Abgleich im WLAN ist immer verschlüsselt. Ältere, unverschlüsselte Dateien lassen sich weiter einlesen.',
  ]),
  HelpTopic('Datenprüfung und Änderungsprotokoll', 'Zu finden unter Einstellungen.', [
    'Datenprüfung: Prüft alle Rubriken auf Unstimmigkeiten (z. B. Ritt ohne Pferd, doppelte Läufe, Dienst ohne Zeit). Ein Tipp auf einen Befund springt zur Stelle.',
    'Änderungsprotokoll: Zeigt, was wann geändert, angelegt oder gelöscht wurde, 180 Tage lang. Ein älterer Stand kann wiederhergestellt werden.',
  ]),
];

class HilfePage extends StatefulWidget {
  const HilfePage({super.key, this.initialQuery = ''});
  final String initialQuery;

  @override
  State<HilfePage> createState() => _HilfePageState();
}

class _HilfePageState extends State<HilfePage> {
  late String query = widget.initialQuery;
  late final ctl = TextEditingController(text: widget.initialQuery);

  @override
  void dispose() {
    ctl.dispose();
    super.dispose();
  }

  bool _match(HelpTopic t) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return t.title.toLowerCase().contains(q) ||
        t.intro.toLowerCase().contains(q) ||
        t.points.any((p) => p.toLowerCase().contains(q));
  }

  @override
  Widget build(BuildContext context) {
    final shown = helpTopics.where(_match).toList();
    final searching = query.trim().isNotEmpty;
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (!searching) const Padding(padding: EdgeInsets.only(bottom: 10), child: FigurBild(Figur.baer, hoehe: 90)),
          TextField(
            controller: ctl,
            style: inputTextStyle,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              labelText: 'In der Hilfe suchen',
            ),
            onChanged: (v) => setState(() => query = v),
          ),
          const SizedBox(height: 12),
          if (!searching) const _ManualCard(),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Nichts gefunden.', style: TextStyle(color: AppColors.textDim)),
            ),
          for (final t in shown)
            Card(
              color: AppColors.card,
              child: ExpansionTile(
                key: PageStorageKey('hilfe-${t.title}-$searching'),
                initiallyExpanded: searching,
                title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(t.intro, style: TextStyle(color: AppColors.textDim)),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final p in t.points)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('•  '),
                          Expanded(child: Text(p)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Die ausführliche Bedienungsanleitung als PDF zum Speichern.
class _ManualCard extends StatefulWidget {
  const _ManualCard();
  @override
  State<_ManualCard> createState() => _ManualCardState();
}

class _ManualCardState extends State<_ManualCard> {
  bool busy = false;

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => busy = true);
    try {
      final bytes = (await rootBundle.load('assets/doc/anleitung.pdf')).buffer.asUint8List();
      final uri = await FilePicker.saveFile(
        dialogTitle: 'Bedienungsanleitung speichern',
        fileName: 'R3nkMaen-Bedienungsanleitung.pdf',
        bytes: bytes,
        mimeType: 'application/pdf',
      );
      if (uri != null) messenger.showSnackBar(SnackBar(content: Text('Gespeichert: ${uri.scheme == 'file' ? uri.toFilePath() : 'R3nkMaen-Bedienungsanleitung.pdf'}')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Die Anleitung konnte nicht gespeichert werden: $e')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.card,
      child: ListTile(
        leading: const Icon(Icons.picture_as_pdf),
        title: const Text('Bedienungsanleitung als PDF', style: TextStyle(fontWeight: FontWeight.bold)),
        subtitle: const Text('Die ausführliche Anleitung mit Inhaltsverzeichnis, Warnungen und Empfehlungen zum Speichern und Ausdrucken.'),
        trailing: FilledButton(onPressed: busy ? null : _save, child: Text(busy ? '…' : 'Speichern')),
      ),
    );
  }
}
