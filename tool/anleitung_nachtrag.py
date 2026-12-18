#!/usr/bin/env python3
"""Hängt den Nachtrag „Neu seit 2.16.0“ an assets/doc/anleitung.pdf an und setzt die Version auf dem Deckblatt.

Quelle ist immer die unveränderte 2.16.0-Anleitung: git show 2bd9a89:assets/doc/anleitung.pdf > /tmp/anleitung_216.pdf
(sonst würde der Nachtrag doppelt angehängt). Bei neuen Versionen VERSION und INHALT hier anpassen.

Aufruf (aus dem Projektordner):  python3 tool/anleitung_nachtrag.py <Quelle.pdf> <Ziel.pdf>
Braucht reportlab, pypdf und die Schrift DejaVu Sans. Der Nachtrag enthält nur erfundene bzw. allgemeine Angaben.
"""
import io
import sys

from pypdf import PdfReader, PdfWriter
from reportlab.lib import colors
from reportlab.lib.enums import TA_LEFT
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle
from reportlab.lib.units import mm
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfgen import canvas
from reportlab.platypus import BaseDocTemplate, Frame, KeepTogether, PageTemplate, Paragraph, Spacer, Table, TableStyle

VERSION = '2.58.0'
KAPITEL = 32
TEAL = colors.HexColor('#1a6a72')
HINT_BG = colors.HexColor('#e3f1f3')

pdfmetrics.registerFont(TTFont('DV', '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'))
pdfmetrics.registerFont(TTFont('DVB', '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'))
pdfmetrics.registerFontFamily('DV', normal='DV', bold='DVB', italic='DV', boldItalic='DVB')

H1 = ParagraphStyle('h1', fontName='DVB', fontSize=14, leading=18, textColor=TEAL, spaceBefore=4, spaceAfter=8)
H2 = ParagraphStyle('h2', fontName='DVB', fontSize=10, leading=13, textColor=TEAL, spaceBefore=9, spaceAfter=3)
BODY = ParagraphStyle('b', fontName='DV', fontSize=8.5, leading=12.2, textColor=colors.HexColor('#222222'), alignment=TA_LEFT, spaceAfter=3)
BUL = ParagraphStyle('bul', parent=BODY, leftIndent=11, bulletIndent=2, spaceAfter=1.5)
HINT = ParagraphStyle('hint', parent=BODY, fontSize=8, leading=11)

INHALT = [
    ('h1', f'{KAPITEL} Nachtrag: Neu seit Version 2.16.0'),
    ('p', f'Dieser Nachtrag beschreibt alles, was seit Version 2.16.0 dazugekommen ist, bis <b>Version {VERSION}</b>. '
          'Die Kapitel davor gelten weiter. Wo sie etwas anderes sagen, gilt dieser Nachtrag.'),

    ('h2', f'{KAPITEL}.1 Kalender mit Terminen'),
    ('p', 'Unter <b>Kalender</b> gibt es jetzt eigene Termine, auch mit Wiederholung (täglich, wöchentlich, monatlich, jährlich) '
          'und mit Kategorien in eigenen Farben. Die Zeit tippen Sie ein oder stellen sie am Zifferblatt ein.'),
    ('b', 'Ansichten: <b>Monat, Woche, Tag und Jahr</b>. Die Monatsansicht ist breit angelegt, die Kalenderwoche steht klein in der Montagskachel.'),
    ('b', 'Dienst erscheint als Hintergrund bzw. Kopfzeile, Termine als farbige Balken oder Blöcke in der Farbe ihrer Kategorie, '
          'dazu Reiten, Sport, Aufgaben und Fristen (TÜV/HU).'),
    ('b', '<b>Ebenen</b> schalten ein, was zu sehen ist. Die Auswahl gilt nur für dieses Gerät.'),
    ('b', 'Das Menü <b>Neu</b> legt Termine, Aufgaben und weitere Einträge an. Am Handy stehen die Knöpfe von „Heute“ bis „Drucken“ '
          'in der Monatsansicht unter der Legende, damit der Monat ganz auf dem Schirm bleibt.'),
    ('b', 'Termine stehen auch in der Suche (Filter „Kalender“) und werden zwischen den Geräten abgeglichen.'),

    ('h2', f'{KAPITEL}.2 Import und Übernahme aus Kal3nder'),
    ('p', '<b>Kalender → Import → Google-Kalender</b> liest eine .ics-Datei oder die ZIP-Datei des Google-Exports ein. '
          'Dieselben Termine werden bei einem zweiten Import nicht doppelt angelegt.'),
    ('p', '<b>Kalender → Import → Aus Kal3nder übernehmen</b> holt Termine und Kategorien aus einer Kal3nder-Sicherung (.skbak). '
          'Die Sicherung wird mit dem Kal3nder-Passwort oder dem Wiederherstellungsschlüssel geöffnet. '
          'Das Passwort geben Sie nur in der App ein; es wird nirgends gespeichert.'),
    ('b', 'Kategorien werden nach Namen zusammengeführt. Eine zweite Übernahme legt nichts doppelt an, und was Sie gelöscht haben, bleibt gelöscht.'),
    ('b', 'Nicht übernommen, nur gezählt, werden Abweichungen, Urlaubsplanungen, Zeitbuchungen und Tagesregeln: '
          'Dienst und Konten führt R3nkMän selbst.'),

    ('h2', f'{KAPITEL}.3 Finanzen'),
    ('b', '<b>Minus-Taste:</b> Beträge und Startsalden dürfen negativ sein (z. B. -5000 bei einem Kreditkonto). Ein Konto „im Minus (Kredit)“ wird als solches gekennzeichnet.'),
    ('b', '<b>Konto löschen:</b> im Konto-Dialog, auch am Handy. Konten ohne Startsaldo und ohne Buchung verschwinden aus der Liste.'),
    ('b', '<b>Transfers:</b> Ist ein Konto gewählt, mindert ein Transfer von diesem Konto den Überschuss, und das Zielkonto zählt ihn als Einnahme. '
          'Die Sparquote rechnet nur mit echten Beträgen. Ohne Kontofilter ändert sich nichts.'),
    ('b', '<b>Konflikte beim Abgleich</b> stehen in Klartext: zwei Spalten „Gilt jetzt“ und „Andere Fassung“, darunter „Diese behalten“ oder „Andere übernehmen“.'),

    ('h2', f'{KAPITEL}.4 Kalender drucken, Auswertung, Excel, Abschlusstag'),
    ('p', '<b>Kalender → Drucken</b> erzeugt eine PDF-Datei: <b>Jahr</b> (zwölf Seiten quer), <b>Monat</b>, <b>Woche</b> oder <b>Tag</b>, jeweils mit Raster und darunter der vollständigen Liste. '
          'Der Schalter „Dienstplan mitdrucken“ nimmt die Dienste in hellen Druckfarben mit auf. '
          'Die PDF-Datei speichern Sie und drucken sie aus Ihrem PDF-Programm; die App druckt nicht selbst.'),
    ('b', '<b>Terminauswertung</b> auf derselben Seite: Anzahl, Stunden bzw. Tage je Kategorie für einen Zeitraum, als Tabelle, PDF und Excel.'),
    ('b', 'Die Excel-Ausgabe hat zwei neue Blätter: <b>Termine</b> und <b>Terminkategorien</b>.'),
    ('b', 'Der <b>Abschlusstag</b> sperrt jetzt auch Einzeltermine bis zu diesem Tag. Serien bleiben frei.'),

    ('h2', f'{KAPITEL}.5 Urlaubsplanung und Navigation'),
    ('p', 'Unter <b>Arbeit → Urlaub &amp; Konten</b> steht die <b>Urlaubsplanung</b>: Sie legen einen Plan mit Namen, Von und Bis an. '
          'Die Vorschau zeigt die Stunden nach Dienstplan, den Stand nach dem Plan und einen möglichen Verfall.'),
    ('b', 'Ein Plan schreibt die Tage als „Urlaub geplant“. Die Ist-Konten bleiben unverändert.'),
    ('b', 'Ein Tag lässt sich nur einmal verplanen. Doppelte Planung wird gemeldet und abgelehnt.'),
    ('b', '<b>Genommen:</b> wandelt die Tage in echten Urlaub um. <b>Löschen</b> nimmt die geplanten Tage wieder zurück; schon genommene Tage bleiben.'),
    ('p', '<b>Einstellungen → Navigation</b> stellt die Reihenfolge der Rubriken, die vier unteren Plätze am Handy und das Menü „Mehr“ ein (nur dieses Gerät).'),

    ('h2', f'{KAPITEL}.6 Monatsabschluss und Farbschemen'),
    ('p', '<b>Einstellungen → Monatsabschluss starten</b> führt in vier Schritten durch das Monatsende. Vorgabe ist der letzte abgeschlossene Monat.'),
    ('b', '1. Kontostände zum Monatsende ansehen und mit der Bank abgleichen.'),
    ('b', '2. Auffälligkeiten prüfen: Datenprüfung und Finanz-Prüfung, mit Zähler.'),
    ('b', '3. Sicherung anlegen.'),
    ('b', '4. Abschlusstag auf den Monatsletzten setzen (mit Rückfrage). Die Sperre lässt sich in den Einstellungen wieder aufheben.'),
    ('p', '<b>Einstellungen → Aussehen</b> hat zusätzlich die Gruppe „Farbschemen aus Kal3nder“ mit elf Schemen (hell, dunkel und Kontrast-Varianten). '
          'Die bisherigen Schemen bleiben erhalten.'),

    ('h2', f'{KAPITEL}.7 Erinnerungen und Handy-Widget (nur Android)'),
    ('p', '<b>Einstellungen → Erinnerungen und Widget.</b> Beides ist zunächst <b>aus</b>, denn damit das Handy auch bei geschlossener App etwas anzeigen kann, '
          'müssen die Texte der nächsten Tage unverschlüsselt in der App liegen. Ausschalten löscht sie sofort wieder.'),
    ('b', '<b>Erinnerungen als Benachrichtigung:</b> vor Terminen mit Uhrzeit (Vorlauf 10, 15, 30 Minuten, 1 oder 2 Stunden, Voreinstellung 30 Minuten), '
          'um 8:00 Uhr bei ganztägigen Terminen und fälligen Aufgaben, bei TÜV/HU eine Woche vorher und am Fälligkeitstag.'),
    ('b', 'Geplant wird für die nächsten drei Wochen, höchstens 60 Erinnerungen. Die App plant bei jeder Änderung und bei jedem Öffnen neu; nach einem Neustart des Handys werden sie wiederhergestellt.'),
    ('b', 'Beim ersten Einschalten fragt Android nach der Erlaubnis für Benachrichtigungen. Mit <b>Test-Erinnerung in 10 Sekunden</b> prüfen Sie, ob sie ankommt.'),
    ('b', '<b>Widget:</b> Auf dem Startbildschirm lange drücken → Widgets → „R3nkMän – Heute“. Es zeigt Datum, Dienst, Termine, Aufgaben und Fristen von heute, '
          'wenn „Inhalte im Handy-Widget“ eingeschaltet ist, und aktualisiert sich nach Mitternacht. Antippen öffnet die App.'),
    ('h2', f'{KAPITEL}.8 Sport: Leistungen und geplante Einheiten (ab 2.26.0)'),
    ('p', 'Im Bereich <b>Sport</b> gibt es den neuen Reiter <b>Leistungen</b>. Er sammelt Profil (Geburtsdatum, Körpergröße, Geschlecht; das Alter rechnet sich selbst weiter), '
          'Gewicht, Pulswerte, Pulszonen, VO2max und Bestzeiten.'),
    ('b', '<b>Ablage und Verlauf:</b> Jeder Wert wird mit Datum, Quelle (Labor, Test, Uhr, Wettkampf, Eigene) und Notiz abgelegt. Eine Änderung legt einen neuen Wert an, der alte bleibt stehen. '
          'Unter „Verlauf und Ablage“ sehen Sie alle Werte mit „vorher → nachher“. Der <b>Vergleich zweier Zeitpunkte</b> stellt den Stand an zwei Tagen nebeneinander, mit Änderung.'),
    ('b', '<b>Pulszonen in vier Spalten:</b> Berechnet, Test, Labor und Frei. <b>Berechnet</b> nach Karvonen (Herzfrequenzreserve): Zielpuls = Ruhepuls + Anteil × (Maximalpuls − Ruhepuls), '
          'Zonen ab 50, 60, 70, 80 und 90 % der Reserve. Ist kein Maximalpuls gemessen, gilt Tanaka: 208 − 0,7 × Alter. <b>Test</b> nach Friel aus dem Schwellenpuls LTHR '
          '(Zone 1 unter 85 %, Zone 2 85–89 %, Zone 3 90–94 %, Zone 4 95–99 %, Zone 5 ab 100 % des LTHR). '
          '<b>Labor</b>: entweder fertige Zonengrenzen aus dem Befund oder die Schwellenpulse LT1 und LT2; daraus leitet die App ab: Zone 1 bis 90 % LT1, Zone 2 bis LT1, '
          'Zone 3 bis zur Mitte von LT1 und LT2, Zone 4 bis LT2, Zone 5 ab LT2. <b>Frei</b>: Ihre eigenen Grenzen.'),
    ('b', '<b>Welche Spalte gilt:</b> automatisch Labor vor Test vor Frei vor Berechnet, oder die Spalte, die Sie bei „Gültig“ wählen (mit Haken markiert). '
          'Weicht eine Spalte um 5 Schläge oder mehr von der Berechnung ab, steht ein Hinweis. Labor- und Testwerte älter als 12 Monate bekommen den Hinweis „neu messen?“. '
          'Der Kasten „So wird gerechnet“ zeigt die Formeln in der App.'),
    ('b', '<b>VO2max:</b> gültig ist ein gemessener Wert (Labor vor Test vor Uhr vor Eigene), sonst die Schätzung aus der besten Wettkampfzeit nach Daniels (VDOT), '
          'sonst grob aus dem Puls (15,3 × Maximalpuls ÷ Ruhepuls).'),
    ('b', '<b>Bestzeiten</b> über 5 km, 10 km, Halbmarathon und Marathon: „Wettkampf“ aus Ihren Einträgen, „Training“ aus dem schnellsten erledigten Lauf der Streckenlänge bis 3 % darüber '
          '(anteilig umgerechnet). Dazu eine Prognose nach Riegel: T2 = T1 × (D2 ÷ D1)^1,06.'),
    ('b', 'Der höchste Puls Ihrer Läufe der letzten 12 Monate wird als Hinweis angeboten und nur auf Knopfdruck als Maximalpuls übernommen.'),
    ('p', '<b>Geplante Einheiten:</b> In Laufen, Kraft und Anderer Sport legt der Knopf <b>Planen</b> eine Einheit mit dem Zustand „Geplant“ an. '
          'Sie ist gekennzeichnet (GEPLANT) und zählt in keiner Statistik, keiner Bestzeit und keiner Auswertung.'),
    ('b', 'Nach der Einheit tippen Sie sie an, stellen auf <b>Erledigt</b> und tragen die tatsächlichen Werte ein oder passen sie an. Ab dann zählt sie.'),
    ('b', '<b>Ausgefallen</b> bleibt zur Nachvollziehbarkeit sichtbar und zählt nie. Geplante Einheiten lassen sich auch löschen.'),
    ('b', 'Im Krafttag gilt der Zustand für den ganzen Tag: „Als erledigt eintragen“ übernimmt die geplanten Sätze, danach passen Sie Gewichte und Wiederholungen an.'),
    ('b', 'Der Filter „Zustand“ zeigt nur geplante, erledigte oder ausgefallene Einheiten. Im Excel-Export stehen die Leistungswerte und die geplanten Einheiten auf eigenen Blättern.'),
    ('h2', f'{KAPITEL}.9 Sport: Trainingsbelastung (ab 2.27.0)'),
    ('p', 'Auf der Seite <b>Leistungen</b> zeigt die Karte <b>Trainingsbelastung</b>, wie viel Sie trainiert haben und wie sich das entwickelt.'),
    ('b', '<b>Belastung je Einheit</b> (TRIMP nach Banister): Dauer in Minuten × x × a · e<super>b·x</super>, dabei ist x = (Durchschnittspuls − Ruhepuls) ÷ (Maximalpuls − Ruhepuls). '
          'Männer a = 0,64 und b = 1,92, Frauen a = 0,86 und b = 1,67 (Angabe im Profil; ohne Angabe gelten die Werte für Männer). '
          'Ruhe- und Maximalpuls gelten so, wie sie am Tag der Einheit eingetragen waren.'),
    ('b', '<b>Ohne Puls:</b> Dauer in Minuten × Anstrengung (1–10) × 0,3. Die Anstrengung tragen Sie bei Läufen und anderem Sport ein. Fehlt beides, zählt die Einheit nur in der Anzahl. '
          'Krafttraining fließt ein, wenn am Krafttag Dauer und Anstrengung oder Puls eingetragen sind (Karte oben am Krafttag).'),
    ('b', '<b>Wochenbelastung</b> der letzten 12 Wochen als Balken (Laufen, Anderer Sport, Kraft). Geplante Einheiten erscheinen nur als heller Aufsatz und zählen nie.'),
    ('b', '<b>Akut : Chronisch</b> = Belastung der letzten 7 Tage ÷ Wochenschnitt der letzten 28 Tage. 0,8 bis 1,3 grün, bis 1,5 gelb, darüber rot (erhöhtes Verletzungsrisiko), '
          'darunter Trainingsrückstand. Das ist ein Richtwert, keine Diagnose.'),
    ('b', '<b>Fitness, Ermüdung, Form:</b> gleitende Mittel der Tagesbelastung über 42 und 7 Tage; Form = Fitness − Ermüdung. Vor einem Wettkampf sollte die Form eher positiv sein.'),
    ('b', '<b>Zeit je Zone:</b> Von jeder Einheit ist nur der Durchschnittspuls bekannt, sie wird deshalb ganz der Zone dieses Pulses zugeordnet. Das ist eine Näherung.'),
    ('h2', f'{KAPITEL}.10 Widget „Übersicht“ (ab 2.28.0, nur Android)'),
    ('p', 'Neben dem Widget „Heute“ gibt es ein zweites, größeres: Startbildschirm lange drücken → Widgets → <b>R3nkMän – Übersicht</b>.'),
    ('b', 'Einschalten unter <b>Einstellungen → Erinnerungen und Widget → Widget „Übersicht“</b>. Darunter wählen Sie die Teile einzeln: <b>Heute</b> (Dienst und Termine), <b>Finanzen des Monats</b> '
          '(Einnahmen, Ausgaben, Überschuss), <b>Hinweise</b> (überfällige und bald fällige Aufgaben, TÜV/HU in den nächsten 30 Tagen) und <b>Schnellknöpfe</b>.'),
    ('b', '<b>Finanzen sind zunächst aus:</b> Die Beträge stehen sonst für jeden sichtbar auf dem Startbildschirm. Wie beim Widget „Heute“ liegen die gezeigten Texte unverschlüsselt in der App; Ausschalten löscht sie.'),
    ('b', 'Die <b>Schnellknöpfe</b> ＋ Termin, ＋ Aufgabe und ＋ Buchung öffnen die App direkt mit dem leeren Formular. Ein Tipp auf den Rest des Widgets öffnet die App.'),
    ('b', 'Das Widget aktualisiert sich bei jeder Änderung in der App, beim Öffnen und nach Mitternacht.'),
    ('h2', f'{KAPITEL}.11 Geplante Sporteinheiten anzeigen (ab 2.29.0)'),
    ('p', 'Geplante Einheiten erscheinen nur dort, wo Sie es einschalten. Zunächst ist überall alles aus, damit nichts überladen wirkt.'),
    ('b', '<b>Kalender:</b> Ebenen → <b>Geplante Sporteinheiten</b>. Sie stehen dezent und mit „Geplant:“ davor in Monat (heller Punkt), Woche, Tag und Jahr.'),
    ('b', '<b>Startseite:</b> Einstellungen → Startseite → <b>In „Heute“ und den nächsten Tagen</b> zeigt geplante Einheiten der nächsten 7 Tage in „Heute“ und „Die nächsten 7 Tage“.'),
    ('b', '<b>Hinweise:</b> Einstellungen → Startseite → <b>In den Hinweisen</b> meldet in einer Zeile, wie viele vergangene Einheiten noch auf „geplant“ stehen und nicht nachgetragen sind.'),
    ('b', 'Die Schalter gelten nur für das jeweilige Gerät. Erledigte und ausgefallene Einheiten gelten nie als geplant.'),
    ('h2', f'{KAPITEL}.12 Bestzeiten von Hand eintragen (ab 2.29.2)'),
    ('p', 'Die automatische Trainingszeit rechnet die ganze Länge eines Laufs mit, also auch Ein- und Auslaufen, und ist deshalb zu langsam.'),
    ('b', 'Leistungen → Bestzeiten → <b>Bestzeit eintragen</b>: Strecke, Datum und Zeit wählen und oben angeben, ob es ein <b>Wettkampf</b> oder eine <b>Trainingszeit</b> ist.'),
    ('b', 'Eine von Hand eingetragene Trainingszeit <b>ersetzt</b> die automatische Zeit dieser Strecke. Der Schalter <b>Trainingsläufe automatisch auswerten</b> schaltet die automatische Zeit für alle Strecken ab; dann zeigt „Training“ nur Ihre eigenen Einträge.'),
    ('b', 'Prognose und geschätzte VO2max nutzen weiter zuerst die Wettkampfzeiten, sonst die Trainingszeiten.'),
    ('h2', f'{KAPITEL}.13 Widgets gestalten (ab 2.30.0, nur Android)'),
    ('p', 'Einstellungen → Erinnerungen und Widget → <b>Darstellung der Widgets</b>. Die Auswahl gilt für beide Widgets, „Heute“ und „Übersicht“.'),
    ('b', '<b>Schriftgröße:</b> Klein, Normal, Groß oder Sehr groß. Bei großer Schrift passen weniger Zeilen hinein; ziehen Sie das Widget dann auf dem Startbildschirm größer.'),
    ('b', '<b>Hintergrund:</b> Petrol (wie die App), Dunkel, Hell oder Durchsichtig.'),
    ('b', '<b>Reihenfolge:</b> Die Pfeile neben Heute, Finanzen und Hinweisen schieben den Teil nach oben oder unten. Die Schnellknöpfe bleiben immer unten.'),
    ('b', '<b>Finanzen:</b> Die Beträge stehen fett. Einnahmen grün, Ausgaben rot, der Überschuss grün im Plus und rot im Minus.'),
    ('h2', f'{KAPITEL}.14 Zeitkonten von Hand korrigieren und abgleichen (ab 2.31.0)'),
    ('p', 'Arbeit → Urlaub &amp; Konten → Karte <b>Konten im IST-Zustand</b>: Stundenkonto, Urlaub (Rest + Jahresurlaub), Zusatzurlaub, AZV, '
          'Langzeit- und Mehrarbeitskonto am heutigen Tag, nur mit genommenen Tagen, dazu die Summe der Korrekturen und der Tag des letzten stimmigen Abgleichs.'),
    ('b', '<b>Korrektur eintragen:</b> Konto, „Gilt ab“-Datum, Betrag mit Vorzeichen (z. B. <b>-2:30</b>) und eine <b>Bemerkung (Pflicht)</b>. '
          'Die App zeigt den Stand vorher und nachher. Beim Urlaub wirkt die Korrektur auf den Jahresurlaub, beim Zusatzurlaub auf den aktuellen Zusatzurlaub. '
          'Sie zählt ab dem Datum und geht mit in das Folgejahr.'),
    ('b', '<b>Nachvollziehbar:</b> Korrekturen werden nie überschrieben. Eine falsche stornieren Sie mit Grund; sie bleibt durchgestrichen im <b>Verlauf</b> stehen, mit Eingabe- und Stornozeit.'),
    ('b', '<b>Mit Zeitnachweis abgleichen:</b> Konto, Stichtag und den Stand laut Zeitnachweis eintragen. Die App zeigt ihren Stand am Ende des Stichtags, '
          'die Differenz (Zeitnachweis minus Programm) und mögliche Ursachen, zum Beispiel vertauschtes Vorzeichen, Zeitnachweis vom Vormonat, volles Monatssoll schon abgezogen, '
          'Urlaub und Zusatzurlaub in einer Zahl, ein Dienst oder eine Zuführung in genau der Höhe der Differenz, nur geplante Urlaubstage oder eine große Abweichung.'),
    ('b', 'Stimmt der Stand, merkt <b>Als abgestimmt merken</b> den Stichtag. Sonst bucht <b>Differenz als Korrektur buchen</b> den Unterschied; im Verlauf stehen dann beide Stände.'),
    ('b', '<b>Prüfung vor dem Speichern:</b> Die App warnt, wenn ein Konto ins Minus ginge, eine gleiche Korrektur schon da ist, eine Korrektur eine frühere nur aufhebt, '
          'ungewöhnlich groß ist oder in der Zukunft liegt. Eine Zuführung, die größer ist als das Stundenkonto am Tag, fragt ebenfalls nach. Gespeichert wird erst mit „Trotzdem speichern“.'),
    ('h2', f'{KAPITEL}.15 Zeitumstellung bei Nachtdiensten (ab 2.31.0)'),
    ('p', 'Dienste &amp; Einstellungen → Allgemein → Schalter <b>Zeitumstellung bei Nachtdiensten berücksichtigen</b> (Voreinstellung aus).'),
    ('b', 'Ein: Ein Nachtdienst in der Umstellungsnacht zählt Ende März <b>1 Std. weniger</b> und Ende Oktober <b>1 Std. mehr</b>, bei Ist- und Nachtstunden. '
          'Das gilt für Dienste mit mindestens 6 Nachtstunden, gerechnet am Tag ihres Beginns (Samstag vor der Umstellung). Von Hand eingetragene Stunden gehen vor.'),
    ('b', 'Aus: Jeder Dienst zählt mit seinen festen Stunden wie bisher.'),
    ('b', 'Konten und Rhythmus rechnen immer mit Kalendertagen; durch die Umstellung fehlt kein Tag und keiner zählt doppelt.'),
    ('h2', f'{KAPITEL}.16 Stunden abzüglich Monatssoll und übersichtlicheres Widget (ab 2.32.0)'),
    ('p', 'Manche Zeitnachweise ziehen das <b>volle Monatssoll schon am Monatsersten</b> ab und zählen dann im Monat das Geleistete dazu. '
          'Damit Sie den Wert direkt vergleichen können, zeigt die Karte <b>Konten im IST-Zustand</b> unter dem Stundenkonto die zusätzliche Zeile '
          '<b>Stunden abzgl. Monatssoll</b>. Darunter steht, wie groß das Monatssoll des laufenden Monats ist und wie viel davon noch abzuziehen wäre.'),
    ('b', 'Rechnung: Stundenkonto heute minus das Soll der restlichen Tage des Monats, laut Dienstplan und Einstellungen. '
          'Am letzten Tag des Monats sind beide Zahlen gleich. Das Stundenkonto selbst und alle anderen Werte rechnen unverändert.'),
    ('b', '<b>Mit Zeitnachweis abgleichen</b> zeigt beim Stundenkonto beide Stände und beide Differenzen. Stimmt der Zeitnachweis mit dem Stand abzüglich Monatssoll überein, '
          'sagt die App, dass keine Korrektur nötig ist, und bietet nur „Als abgestimmt merken“ an.'),
    ('b', 'Widget <b>Übersicht</b> (Android): Zwischen den Teilen (Heute, Finanzen, Hinweise) steht ein kleiner Abstand, die Überschriften sind <b>fett und unterstrichen</b>.'),
    ('h2', f'{KAPITEL}.17 Überstunden aus dem Vormonat und Knopf „Heute“ im Arbeitskalender (ab 2.33.0)'),
    ('p', 'Arbeit → Kalender zeigt über dem Monat als erstes Feld <b>Überstunden aus [Vormonat]</b>, zum Beispiel „Überstunden aus November: +12:30“. '
          'Das ist der Stand des Stundenkontos am Ende des Vormonats, mit dem der angezeigte Monat beginnt, mit Vorzeichen: grün im Plus, rot im Minus.'),
    ('b', 'Die Zahl ist dieselbe wie „Konto Monatsende“ im Vormonat (mit Korrekturen, Zuführungen und Kappung). Im Januar ist es der Übertrag aus dem Dezember des Vorjahres. '
          'Beim Blättern wandert das Feld mit dem Monat mit. An der Rechnung ändert sich nichts.'),
    ('b', 'Der Knopf <b>Heute</b> springt zum aktuellen Monat und zeigt den heutigen Tag in der Liste, auch wenn der aktuelle Monat schon angezeigt wird. '
          'Beim Wechsel in einen anderen Monat beginnt die Liste wieder oben beim 1.'),
    ('h2', f'{KAPITEL}.18 Notizen: Sortieren und Kachelansicht (ab 2.34.0)'),
    ('p', 'In der Rubrik Notizen wählen Sie über den Knopf <b>Sortieren</b>: Zuletzt geändert, Erstellt am (neueste zuerst), Name A bis Z oder Eigene Reihenfolge. '
          'Angeheftete Notizen bleiben bei jeder Sortierung oben. Mit „Diese Sortierung als Standard merken“ legen Sie fest, womit die Übersicht beim Öffnen beginnt.'),
    ('b', '<b>Eigene Reihenfolge:</b> Eintrag lange drücken und an die gewünschte Stelle ziehen (am PC am Griff rechts). Die Reihenfolge wird mit den Notizen abgeglichen und gilt auf allen Geräten. '
          'Dabei gelten die verschobenen Notizen als geändert.'),
    ('b', '<b>Kacheln:</b> Der Knopf „Kacheln“ / „Liste“ schaltet um. Am Handy stehen 3 quadratische Kacheln nebeneinander, am PC mehr. Jede Kachel zeigt Symbol, Titel, die ersten Zeilen Text '
          'bzw. „x von y“ mit Balken bei Checklisten, in der Farbe der Notiz. Ansicht und Standardsortierung merkt sich jedes Gerät für sich.'),
    ('h2', f'{KAPITEL}.19 Erinnerungen: Abend vorher, Ruhezeit und PC (ab 2.35.0)'),
    ('p', 'Unter Einstellungen → <b>Erinnerungen</b> gibt es, sobald „Erinnerungen als Benachrichtigung“ eingeschaltet ist, zwei neue Schalter. Beide sind zunächst aus und gelten nur für das Gerät, an dem sie eingestellt werden.'),
    ('b', '<b>Abend vorher:</b> Am Vorabend, zur gewählten Uhrzeit (zunächst 20:00), kommt eine Übersicht über den nächsten Tag mit Dienst, Terminen, Aufgaben und TÜV/HU. Tage ohne Eintrag und ohne Dienst bleiben still.'),
    ('b', '<b>Ruhezeit:</b> Von/bis einstellbar (zunächst 22:00 bis 7:00 Uhr, auch über Mitternacht). Was in diese Zeit fällt, kommt am Ende der Ruhezeit. Ein Termin mit Uhrzeit meldet sich trotzdem noch vor seinem Beginn.'),
    ('b', '<b>Am PC</b> gibt es Erinnerungen jetzt auch. Sie erscheinen als Fenster mit „OK“ und „In 10 Minuten erneut“, solange R3nkMän läuft (Prüfung alle 30 Sekunden). '
          'Wurde die App geschlossen, holt sie beim Start nach, was in den letzten 12 Stunden fällig wurde, nicht aber, was vor dem Einschalten lag. Bei gesperrter App erscheint nichts. '
          'Am PC liegt nichts außerhalb der verschlüsselten Datenbank. „Test-Erinnerung jetzt zeigen“ prüft das Fenster.'),
    ('b', 'Am Handy zeigt die Benachrichtigung den Text der Abend-Übersicht mehrzeilig, wenn Sie sie aufziehen.'),
    ('h2', f'{KAPITEL}.20 Tagesaktuelles Stundenkonto im Arbeitskalender (ab 2.36.0)'),
    ('p', 'Arbeit → Kalender zeigt über dem Monat statt „Monatsbeginn nach vollem Soll“ jetzt das <b>Tagesaktuelle Stundenkonto</b>: '
          'den Stand zum Monatsbeginn nach Abzug des vollen Monatssolls plus die Stunden, die bis gestern geleistet sind. Der heutige Tag zählt noch nicht mit.'),
    ('b', 'Rechnung: Überstunden aus dem Vormonat minus das ganze Monatssoll des Monats, plus das Ist vom 1. bis gestern (mit Korrekturen und Zuführungen). '
          'Es ist dieselbe Zahl wie „Stunden abzgl. Monatssoll“ unter Urlaub &amp; Konten, nur am Vortag gemessen. Am 1. des Monats ist es der Stand nach vollem Soll.'),
    ('b', '<b>Vergangene Monate</b> zählen ganz („ganzer Monat“): Der Wert ist dann der Stand am Monatsende. '
          '<b>Künftige Monate</b> („Monat noch nicht begonnen“) zeigen den Monatsbeginn nach vollem Soll, weil noch nichts geleistet ist; der Übertrag rechnet dabei wie bisher mit dem Dienstplan der Monate davor.'),
    ('b', 'Grün im Plus, rot im Minus. Soll, Ist, Mehr/Minder und Konto Monatsende bleiben unverändert; die Spalte „Beginn n. Soll“ der Auswertung und „Nach vollem Monatssoll“ auf Heute ebenfalls.'),
    ('h2', f'{KAPITEL}.21 Arbeitskalender: Angezeigte Zeiten einstellen (ab 2.37.0)'),
    ('p', 'Unter Arbeit → Kalender steht neben „Heute“ der Knopf <b>Zeiten</b>. Er öffnet eine Liste aller Stundenwerte, die der Kalender zeigen kann; jeder Haken blendet einen Wert ein oder aus.'),
    ('b', '<b>Über dem Monat:</b> Überstunden aus dem Vormonat, Soll, Ist, Mehr/Minder, Konto Monatsende, Tagesaktuelles Stundenkonto und Verfall Kappung (erscheint ohnehin nur, wenn Stunden verfallen).'),
    ('b', '<b>In jeder Tageszeile:</b> Ist je Tag und Soll je Tag rechts in der Zeile.'),
    ('b', 'Sind Werte ausgeblendet, zeigt der Knopf ihre Zahl, zum Beispiel „Zeiten (2 aus)“. „Alle zeigen“ stellt alles wieder her. '
          'Die Auswahl gilt nur für das Gerät, an dem sie eingestellt wird. An der Rechnung ändert sich nichts.'),
    ('h2', f'{KAPITEL}.22 Erinnerung je Termin und Aufgabe (ab 2.38.0)'),
    ('p', 'Im Formular eines Termins und einer Aufgabe gibt es das Feld <b>Erinnerung</b>. Damit legen Sie fest, wann gerade dieser Eintrag erinnert, unabhängig von der Voreinstellung unter Einstellungen → Erinnerungen. Die Erinnerungen selbst müssen dort eingeschaltet sein.'),
    ('b', '<b>Standard laut Einstellungen:</b> alles wie bisher. <b>Keine Erinnerung:</b> dieser Eintrag erinnert nie.'),
    ('b', '<b>Eine Zeit vor dem Beginn</b> (nur Termine mit Uhrzeit): zum Beginn oder 5, 10, 15, 30 Minuten, 1, 2, 3 Stunden, 1 oder 2 Tage vorher.'),
    ('b', '<b>Am Tag oder Tage vorher, um …:</b> am Tag selbst oder 1, 2, 3 oder 7 Tage vorher zu einer Uhrzeit Ihrer Wahl. Das gilt für ganztägige Termine und für Aufgaben (bezogen auf die Frist; ohne Frist wirkt es nicht).'),
    ('b', 'Bei einer Terminserie gilt die Wahl für jeden Termin der Serie. Die Ruhezeit gilt weiter: Was hineinfällt, kommt am Ende der Ruhezeit. '
          'Die Wahl wird mit dem Eintrag gespeichert und beim Abgleich auf die anderen Geräte übernommen; ältere Versionen auf anderen Geräten sollten vorher ebenfalls aktualisiert werden.'),
    ('h2', f'{KAPITEL}.23 Alte Laufliste einlesen (ab 2.39.0)'),
    ('p', 'Unter <b>Sport → Übernahme → Excel-Datei wählen</b> (ab 2.53.0: <b>Einstellungen → Datenübernahme → Sport</b>, siehe 32.35) lässt sich auch die Laufliste der Jahre vor 2026 einlesen (Blatt <b>Laufen</b> mit den Spalten '
          'Datum, Strecke, Zeit, Bemerkung, Wetter, Ø HF, HF max, Schuhe und Uhr). Vorher sichert die App automatisch.'),
    ('b', 'Der <b>Lauftyp</b> ergibt sich aus der Bemerkung: Intervall → Intervalllauf, Regeneration → Regenerationslauf, langsam, gemütlich, Zone 1-2 oder Zone 2 → lockerer Dauerlauf, '
          'schnell, zügig oder Tempoläufe → Tempolauf, Testlauf → Wettkampf Testlauf. Alles andere und Läufe ohne Bemerkung werden Dauerlauf.'),
    ('b', 'Die Bemerkung bleibt vollständig als Notiz erhalten. Ein Strich oder „def.“ beim Puls bleibt leer.'),
    ('b', 'Ein Lauf wird an Datum, Strecke und Zeit erkannt. Ein zweites Einlesen legt nichts doppelt an. Das Ergebnis nennt die Zahl der Läufe je Lauftyp.'),
    ('h2', f'{KAPITEL}.24 Widget: Morgen und nächste 7 Tage (ab 2.39.0)'),
    ('p', 'Das Widget <b>Übersicht</b> hat zwei weitere Teile. Sie schalten sie unter Einstellungen → Erinnerungen und Widget einzeln ein und verschieben sie mit den Pfeilen.'),
    ('b', '<b>Morgen:</b> Dienst, Termine und Aufgaben des nächsten Tages.'),
    ('b', '<b>Nächste 7 Tage:</b> eine Zeile je Tag mit Dienst, Terminen und Aufgaben, zum Beispiel „Mi 17.12.: Dienst: F · 18:00 Zahnarzt“. '
          'Freie Tage ohne Eintrag fehlen. Ist „Morgen“ auch an, beginnt die Liste übermorgen.'),
    ('b', 'Das Widget zeigt höchstens 20 Zeilen und blättert nicht. Ziehen Sie es auf dem Startbildschirm größer, etwa auf 4 × 4 Felder. '
          'Kurz nach Mitternacht stellt es sich von selbst auf den neuen Tag um, auch ohne dass die App geöffnet wurde.'),
    ('h2', f'{KAPITEL}.25 Bild je Pferd (ab 2.40.0)'),
    ('p', 'Unter <b>Reiten → Pferde</b> hat jedes Pferd ein eigenes Bild. Es steht klein in der Pferdeliste und größer oben in den Stammdaten; ein Tipp darauf zeigt es ganz.'),
    ('b', '<b>Bild wählen</b> nimmt ein Bild aus der Galerie (am PC über die Dateiauswahl), <b>Foto aufnehmen</b> öffnet am Handy die Kamera. '
          '<b>Bild ändern</b> ersetzt es, <b>Bild entfernen</b> nimmt es weg. Bei einem gespeicherten Pferd gilt das neue Bild sofort, bei einem neuen Pferd mit „Speichern“.'),
    ('b', 'Die App verkleinert jedes Bild auf höchstens 512 Pixel (meist 30 bis 60 KB) und speichert es neu. Dabei fallen Ort (GPS), Aufnahmezeit und Kameradaten weg.'),
    ('b', 'Das Bild liegt in der verschlüsselten Datenbank, nicht als Datei im Ordner. Es ist in jeder Sicherung enthalten und wird beim Abgleich mit dem anderen Gerät übertragen, '
          'aber nur, wenn es neu ist oder geändert wurde. Der Excel-Export enthält keine Bilder.'),
    ('b', 'Für den Abgleich müssen Handy und PC beide auf 2.40.0 sein. Für die Fotoauswahl braucht die App keine Berechtigung, sie sieht nur das gewählte Bild.'),
    ('h2', f'{KAPITEL}.26 Pferdeliste sortieren, Nummern und Favoriten (ab 2.41.0)'),
    ('p', 'Unter <b>Reiten → Pferde</b> steht über der Liste die Sortierung. Ein Tipp darauf bietet: <b>Name A–Z</b>, <b>Erster Ritt, älteste zuerst</b>, '
          '<b>Erster Ritt, neueste zuerst</b>, <b>Zuletzt geritten</b> und <b>Anzahl Ritte</b>. Die Wahl bleibt gespeichert.'),
    ('b', 'Als erster Ritt gilt das frühere Datum aus „Erstmals geritten“ im Steckbrief und dem ältesten erfassten Ritt. „Zuletzt geritten“ und „Anzahl Ritte“ '
          'zählen die erfassten Reiteinheiten. Unter dem Namen steht jeweils der Wert, nach dem sortiert wird; Pferde ohne Datum stehen hinten.'),
    ('b', 'Jedes Pferd trägt links eine laufende Nummer (1, 2, 3 …). Sie zeigt die Stelle in der Liste, wie sie gerade angezeigt wird, und wird nicht gespeichert: '
          'nach Anlegen, Ändern, Löschen, Umsortieren oder Suchen zählt die Liste sofort lückenlos neu.'),
    ('b', 'Der <b>Stern</b> rechts in der Liste oder oben im Steckbrief heftet ein Pferd als Favorit an. Favoriten stehen immer oben, untereinander in der gewählten Sortierung. '
          'Ein zweiter Tipp löst es wieder.'),
    ('b', 'Ehemalige Pferde erscheinen mit „mit ehemaligen“ und werden dann ganz normal mitsortiert und mitgezählt.'),
    ('b', 'Der Favorit ist in den Sicherungen enthalten und wird beim Abgleich übertragen. Vor dem Update auf 2.41.0 legt die App wie immer eine Sicherung an. '
          'Für den Abgleich sollten Handy und PC beide auf 2.41.0 sein.'),
    ('h2', f'{KAPITEL}.27 Auswahllisten: Umbenennen, Zusammenführen, Löschen (ab 2.42.0)'),
    ('p', 'Unter <b>Einstellungen → Auswahllisten und Personen bearbeiten</b> steht unter jedem Begriff, in wie vielen Einträgen er vorkommt. '
          'Rechts gibt es Ausblenden, Umbenennen und das Menü „⋮“ mit weiteren Aktionen.'),
    ('b', '<b>Umbenennen</b> ändert den Namen auch in allen bisherigen Einträgen: Buchungen, wiederkehrende Buchungen, Budgets und Fixkosten, '
          'Reiteinheiten, Pferdekalender, Pferde, Aufgaben und die Wissenslisten (Bücher, Links, Turnierorte, Stallungen). Gelöscht wird dabei nichts.'),
    ('b', 'Gibt es den neuen Namen schon, fragt die App und <b>führt beide zusammen</b>: Alle Einträge tragen danach den gemeinsamen Namen.'),
    ('b', '<b>Löschen</b> (über „⋮“ oder langes Drücken) bietet zwei Wege: „Nur aus der Auswahl entfernen“ lässt alle bisherigen Einträge unverändert, '
          'der Name steht nur nicht mehr zur Wahl. „Umhängen“ gibt allen bisherigen Einträgen einen anderen Begriff der Liste. '
          '<b>Ausblenden</b> ist der einfachste Weg, wenn ein Begriff nicht mehr gebraucht wird.'),
    ('b', 'Begriffe, die nur noch in alten Einträgen stehen, erscheinen unten unter „Nur in bisherigen Einträgen“. Dort lassen sie sich umbenennen, '
          'mit einem anderen Begriff zusammenführen oder wieder in die Auswahl aufnehmen.'),
    ('p', '<b>Finanzen:</b> In „Kategorien (Finanzen)“ öffnet ein Tipp auf eine Kategorie ihre <b>Unterkategorien</b>. Eine Unterkategorie umbenennen ändert sie in allen '
          'Buchungen dieser Kategorie, in wiederkehrenden Buchungen und Fixkosten. „In andere Kategorie verschieben“ hängt alle ihre Buchungen in eine andere Kategorie um. '
          'Eine Kategorie umbenennen nimmt Budget, Fixkosten, wiederkehrende Buchungen und ihre Unterkategorien mit. Ein Konto umbenennen nimmt Startsaldo und Abstimmung mit.'),
    ('b', 'Auswertungen und Berichte rechnen immer aus den Buchungen. Sie zeigen den neuen Namen deshalb auch für vergangene Monate und Jahre; die Beträge bleiben gleich.'),
    ('b', 'Liegen betroffene Einträge vor dem <b>Abschlusstag</b>, fragt die App vorher. Nur der Name ändert sich, nie Betrag oder Datum. Danach gilt die Sperre wieder.'),
    ('b', 'Die Listen „Ausgaben-Kategorie“ und „Themenbereich (Grundsätze)“ wurden nicht mehr verwendet und stehen nicht mehr in der Übersicht.'),
    ('b', 'Umbenennungen werden wie jede Änderung zwischen Handy und PC abgeglichen. Für den Abgleich sollten beide Geräte auf 2.42.0 sein.'),
    ('h2', f'{KAPITEL}.28 Design: Form, Wolken-Schemen, Figuren (ab 2.43.0)'),
    ('p', 'Farbschema, Form, Startseite und Navigation stehen jetzt im eigenen Bereich <b>Design</b> direkt hinter den Einstellungen '
          '(am Handy im Menü „Mehr“). Die Einstellungen sind dadurch kürzer. Alle bisherigen Werte bleiben erhalten.'),
    ('b', '<b>Form:</b> „Klassisch“ ist die bisherige Darstellung. „Rund“ nutzt größere Rundungen, weiche Titelzeilen statt farbiger Balken und mehr Luft. '
          'Die Form gilt für alle Farbschemen und nur für das Gerät, an dem sie eingestellt wird.'),
    ('b', '<b>Wolken-Schemen:</b> Wolke (hell), Wolke (dunkel) und Wolke (Gold) mit den Farben der Bilder: Himmelblau, Lavendel, Wolkenrosa, Creme, Mondgelb und Gold.'),
    ('b', '<b>Figuren:</b> Nur in den Wolken-Schemen erscheinen Mädchen, Wolkenmännchen, Bär und Pferd als Bilder auf der Startseite, in leeren Listen und auf dem '
          'Sperrbildschirm. Unter Design → Aussehen lassen sie sich abschalten. Es sind nur Bilder, Daten ändern sich nicht.'),
    ('h2', f'{KAPITEL}.29 Sicherheitsabfrage, Mehrfachauswahl, Regelbuchungen, Suche (ab 2.47.0)'),
    ('b', '<b>Wirklich löschen?</b> Vor jedem Löschen fragt die App nach: Buchung, Termin, Reiteinheit, Lauf, Sport, Pferd, Gesundheitseintrag, Gewicht, '
          'Pferdekalender, Stichwort und alle weiteren. Abfragen zum Löschen sehen überall gleich aus (Titel „Wirklich löschen?“, roter Knopf). Mit „Abbrechen“ bleibt alles, wie es ist.'),
    ('b', '<b>Mehrere Buchungen auf einmal:</b> Finanzen → Buchungen → „Auswählen“ (am Handy auch langes Drücken auf eine Buchung). Tippen Sie die Buchungen an, '
          'dann „Kategorie ändern“ oder „Löschen“. „Alle sichtbaren“ wählt die angezeigte Liste. Buchungen vor dem Abschlusstag werden nicht angefasst; '
          'die App sagt, wie viele das waren. Transfers haben keine Kategorie und bleiben beim Umkategorisieren unverändert.'),
    ('b', '<b>Regelbuchungen:</b> Löschen Sie eine einzelne Regelbuchung, fällt nur dieser Termin weg; die Serie läuft weiter, der nächste Termin entsteht wie gewohnt. '
          'Der Dialog sagt das jetzt. Soll ein künftiger Termin ausfallen, öffnen Sie unter Finanzen → Budget → Wiederkehrende Buchungen die Vorlage und wählen „Termin auslassen“. '
          'Ausgelassene Termine stehen als Chips in der Vorlage; mit dem Kreuz am Chip kommt der Termin wieder. Die Serie beenden Sie mit „Löschen“ in der Vorlage.'),
    ('b', '<b>Suche:</b> Die Suche findet zusätzlich Körperwerte (Gewicht, Ruhepuls, Schwellen und weitere; Filter „Sport“) sowie Regelbuchungen, Fixkosten und Budgets '
          '(Filter „Finanzen“). Ein Tipp auf einen Körperwert öffnet ihn zum Bearbeiten, ein Tipp auf Regelbuchung, Fixkosten oder Budget öffnet Finanzen → Budget.'),
    ('h2', f'{KAPITEL}.30 Vergleiche in Finanzen und Sport (ab 2.48.0)'),
    ('p', 'In <b>Finanzen</b> und in <b>Sport</b> gibt es einen neuen Reiter <b>Vergleich</b>. Er stellt zwei Jahre oder zwei Monate nebeneinander. '
          'Es werden keine Daten verändert; die Rechenregeln sind dieselben wie in Übersicht und Jahresbericht.'),
    ('b', 'Oben wählen Sie „Jahre“ oder „Monate“ und mit <b>A</b> und <b>B</b> die beiden Zeiträume. Zuerst steht das laufende Jahr gegen das Vorjahr, '
          'bei Monaten der laufende Monat gegen denselben Monat des Vorjahres. Die Farbpunkte vor A und B sind die Farben im Diagramm; '
          'sie passen sich dem gewählten Farbschema an und bleiben in hellen und dunklen Schemen lesbar.'),
    ('b', '<b>Finanzen:</b> Tabelle mit Einnahmen, Ausgaben, Überschuss, Sparquote und Buchungen, mit Unterschied und Prozent. ▲ und ▼ zeigen die Richtung, '
          'grün heißt besser, rot schlechter (mehr Ausgaben sind schlechter, mehr Überschuss besser). Optional ein Konto wählen und einmalige Posten ein- oder ausschalten. '
          'Das Diagramm zeigt bei Jahren die zwölf Monate beider Jahre (Ausgaben, Einnahmen oder Überschuss), bei Monaten Einnahmen, Ausgaben und Überschuss. '
          'Darunter stehen die Ausgaben oder Einnahmen je Kategorie als Doppelbalken, mit Tabelle.'),
    ('b', '<b>Sport:</b> Einheiten, Sporttage, Stunden, Läufe, Laufkilometer, Ø Pace (schneller ist besser), Krafttage, Sätze, Volumen, Reiten und anderer Sport. '
          'Bei Jahren zeigt das Diagramm die Monate beider Jahre für ein wählbares Maß, bei Monaten die Einheiten nach Art. '
          'Die Tabelle „Alle Jahre“ fasst jedes Jahr mit Daten in einer Zeile zusammen. Es zählen nur erledigte Einheiten.'),
    ('b', 'Fehlen Daten in einem der Zeiträume, steht „–“ und es gibt keine Veränderung; ein Prozentwert erscheint nur, wenn der Vergleichswert B nicht 0 ist.'),
    ('h2', f'{KAPITEL}.31 Figuren überall, Kopfbild am PC (ab 2.49.0)'),
    ('p', 'In den Wolken-Schemen erscheinen die Figuren jetzt an mehr Stellen. Sie lassen sich weiter unter <b>Design → Aussehen</b> abschalten; '
          'in den anderen Farbschemen sieht man sie nie. Es sind nur Bilder, Daten ändern sich nicht.'),
    ('b', 'Leere Listen zeigen eine Figur über dem Hinweistext: im Bereich Reiten das Pferd, sonst den Bären (zum Beispiel Notizen, Auswahllisten, Änderungsprotokoll, Kategorien).'),
    ('b', 'Der Bereich <b>Design</b> und „Noch kein Fahrzeug“ haben ein Kopfbild, die Hilfe und das Seitenmenü am PC zeigen den Bären.'),
    ('b', '<b>Größe am PC:</b> Das Kopfbild ist am PC nicht mehr über die ganze Breite gezogen, sondern höchstens 480 Punkte breit und mittig. '
          'Seine Höhe folgt der Breite, so bleiben die Figuren ganz im Bild und es sieht nicht mehr nur ihren Rücken. Am Handy füllt es die Breite.'),
    ('h2', f'{KAPITEL}.32 Rückgängig, Kategorien-Schnellwahl, Schlummern (ab 2.50.0)'),
    ('b', '<b>Rückgängig:</b> Nach dem Löschen, nach Kategorie ändern oder Löschen mehrerer Buchungen und nach dem Speichern einer Kopie erscheint unten '
          'für 10 Sekunden eine Leiste mit <b>Rückgängig</b>. Ein Tipp stellt den Stand davor wieder her, auch für mitgelöschte Einträge (etwa die Kosten eines Fahrzeugs). '
          'Die Abfrage „Wirklich löschen?“ bleibt davor bestehen. Vor dem Abschlusstag geht Rückgängig nicht; ältere Änderungen holt das Änderungsprotokoll zurück.'),
    ('b', '<b>Zuletzt und häufig:</b> Eine neue Buchung zeigt über dem Feld Kategorie bis zu sechs Knöpfe: die drei zuletzt benutzten Kombinationen aus Kategorie und '
          'Unterkategorie, dann die häufigsten des letzten Jahres, passend zu Ausgabe oder Einnahme. Ein Tipp setzt beides auf einmal.'),
    ('b', '<b>Kurzbefehl „Neue Buchung“</b> (Android): Langes Drücken auf das App-Symbol und „Neue Buchung“ öffnet die App direkt mit dem leeren Buchungsformular. '
          'Den Kurzbefehl können Sie auch auf den Startbildschirm ziehen.'),
    ('b', '<b>Schlummern:</b> Benachrichtigungen haben die Knöpfe „10 Min. später“ und „1 Std. später“, das Fenster am PC „In 10 Minuten erneut“ und „In 1 Stunde erneut“.'),
    ('b', '<b>Sperrbildschirm-Schutz</b> (Android, zunächst aus): Einstellungen → Erinnerungen und Widget → „Inhalt auf dem Sperrbildschirm verbergen“. '
          'Auf dem gesperrten Handy steht nur „R3nkMän – Erinnerung“; Titel und Text erscheinen nach dem Entsperren.'),
    ('h2', f'{KAPITEL}.33 Mehr Wolken-Schemen, Schriftgröße, nichts mehr abgeschnitten (ab 2.49.1 und 2.51.0)'),
    ('p', '<b>Fehler behoben (2.49.1):</b> In den Auswahlfeldern für Jahr und Monat, zum Beispiel bei Finanzen und Sport → Vergleich (A und B), wurde die Jahreszahl am PC '
          'nicht ganz angezeigt. Die Felder hatten eine feste Breite. Sie wachsen jetzt mit ihrem Inhalt und mit der Schriftgröße, bleiben aber nie breiter als die Zeile.'),
    ('b', '<b>Vier neue Wolken-Schemen</b> unter Design → Aussehen: <b>Morgenrot</b> (hell, Rosa), <b>Lavendel und Fuchsbraun</b> (hell, nach dem Pferdebild), '
          '<b>Abendrot</b> (dunkel) und <b>Mondgold</b> (dunkel, goldene Monde). Mit den bisherigen drei sind es sieben Wolken-Schemen. '
          'Die Figuren erscheinen wie bisher nur in Wolken-Schemen und lassen sich abschalten; auf der Startseite zeigt Lavendel das Pferd, Mondgold das Abendlicht.'),
    ('b', '<b>Schriftgröße</b> unter Design → Schriftgröße: Klein, Normal, Groß, Sehr groß. Sie gilt für die ganze App auf diesem Gerät und wirkt zusätzlich zur Einstellung von Windows oder Android. '
          'Das Seitenmenü am PC wird bei größerer Schrift breiter.'),
    ('b', '<b>Durchgang über die ganze App:</b> Alle Bereiche und Reiter wurden bei PC- und Handybreite und mit größerer Schrift geprüft. '
          'Abgeschnittene Monate, Jahre, Beschriftungen („km von“, „Suchen (Notiz)“), Tabellenköpfe in Sport → Leistungen und die Datumsfelder „Früher“ und „Später“ wurden behoben. '
          'Ein automatischer Test wiederholt diese Prüfung bei jeder Änderung.'),
    ('h2', f'{KAPITEL}.34 Rückblick, Sparziele und Beleg-Fotos (ab 2.52.0)'),
    ('p', '<b>Rückblick.</b> Die Seite „Rückblick“ zeigt eine Woche oder einen Monat auf einen Blick. Sie öffnen sie über die Karte „Rückblick“ auf der Startseite, den Knopf unter „Schnell“ oder in <b>Auswertungen</b> (erster Reiter). '
          'Oben wählen Sie Woche oder Monat und blättern mit den Pfeilen. Vier Kacheln fassen den Zeitraum zusammen und nennen den Vergleich mit der Vorwoche bzw. dem Vormonat:'),
    ('b', '<b>Überschuss:</b> Einnahmen, Ausgaben und größter Ausgabenposten nach denselben Regeln wie die Finanz-Übersicht.'),
    ('b', '<b>Sport:</b> Einheiten, Läufe mit Kilometern und Ø Pace, Krafttage, anderer Sport und Trainingszeit (nur erledigte Einheiten).'),
    ('b', '<b>Ritte:</b> Zahl, Stunden im Sattel und Ritte je Pferd.'),
    ('b', '<b>Arbeitszeit:</b> Ist-Stunden, Soll und Saldo nach Dienstplan und Eingaben, bis heute.'),
    ('p', 'Darunter stehen die offenen Sparziele. Gezählt wird nur bis heute. Am PC stehen die vier Kacheln nebeneinander, am Handy zwei mal zwei; Texte brechen um und werden nicht abgeschnitten. Der Rückblick verändert keine Daten.'),
    ('p', '<b>Sparziele.</b> In <b>Finanzen → Sparziele</b> legen Sie ein Ziel mit Betrag und Datum an. Der Stand wird entweder als <b>Überschuss seit dem Start</b> gemessen '
          '(auf Wunsch nur für ein Konto, mit einem Startbetrag) oder als <b>Kontostand eines Sparkontos</b>. Die Karte zeigt Balken, gespart und fehlend, die Restzeit, den nötigen und den bisherigen Betrag je Monat sowie eine Ampel '
          '(auf Kurs, knapp, hinter dem Plan, erreicht, Zieldatum vorbei). Ziele lassen sich ändern, ablegen und löschen; die Buchungen bleiben unberührt. Ziele werden wie alles andere abgeglichen.'),
    ('p', '<b>Beleg-Fotos.</b> Beim Bearbeiten einer Buchung hängen Sie bis zu <b>drei</b> Belege an (Kassenbon, Rechnung): aus der Galerie, am PC über die Dateiauswahl, am Handy auch mit der Kamera. '
          'Ein Tipp auf das Vorschaubild zeigt den Beleg groß mit Zoom; das Kreuz entfernt ihn; gespeichert wird mit „Speichern“. In der Buchungsliste zeigt eine Büroklammer die Belege, der Filter „Mit Beleg“ zeigt nur diese Buchungen.'),
    ('b', 'Jedes Bild wird auf höchstens 1600 Pixel verkleinert und ohne Ort, Aufnahmezeit und Kameradaten in der verschlüsselten Datenbank gespeichert.'),
    ('b', 'Belege sind in den Sicherungen enthalten und gehen beim Abgleich mit, wenn sie neu oder geändert sind. Löscht man eine Buchung, bleiben ihre Belege erhalten, damit „Rückgängig“ alles zurückholt. Der Excel-Export enthält keine Bilder.'),
    ('b', 'Beim Money-Manager-Import wandern die Belege auf die neue Fassung einer ersetzten Buchung (gleicher Tag, Betrag und Art).'),
    ('b', '<b>Beide Geräte aktualisieren:</b> Die Datenbank bekommt eine neue Tabelle (Schema 17). Vor dem Update legt die App wie immer eine Sicherung an; eine ältere Version lehnt Abgleich-Dateien dieser Version mit einem Hinweis ab.'),
    ('h2', f'{KAPITEL}.35 Sportjahr und Datenübernahme in den Einstellungen (ab 2.53.0)'),
    ('p', '<b>Sportjahr.</b> In <b>Sport</b> und in <b>Reiten</b> gibt es den neuen Reiter <b>Jahr</b>. Er zeigt ein Kästchen je Tag des Jahres. '
          'Die Farbe richtet sich nach der Dauer an diesem Tag: blass ohne Sport, dann vier Stufen (unter 30 Minuten oder ohne eingetragene Dauer, ab 30 Minuten, ab 1 Stunde, ab 1,5 Stunden). '
          'Die Farben kommen aus dem gewählten Farbschema, auch in den Wolken-Schemen und den dunklen Schemen. Eine Legende steht unter den Kästchen.'),
    ('b', 'Oben wählen Sie das <b>Jahr</b> (Pfeile) und die <b>Art</b>: Alles, Laufen, Kraft, Reiten oder Anderer Sport. In Reiten startet der Reiter mit „Reiten“, in Sport mit „Alles“.'),
    ('b', '<b>Am PC</b> steht das ganze Jahr in einer Fläche: eine Spalte je Woche, Montag oben, Monatsnamen darüber. <b>Am Handy</b> stehen die Monate untereinander (zwei nebeneinander), '
          'jeder als kleine Wochenansicht mit der Zahl der aktiven Tage. Der heutige Tag ist orange umrandet.'),
    ('b', 'Ein <b>Tipp auf ein Kästchen</b> öffnet den Eintrag (Lauf, Krafttag, Reiteinheit, anderer Sport). Gibt es an dem Tag mehrere Einheiten, wählen Sie ihn aus einer kurzen Liste. Am PC zeigt das Darüberfahren mit der Maus Datum, Einheit und Dauer.'),
    ('b', 'Darunter vier Kacheln: <b>aktive Tage</b> (mit Anteil an den bisherigen Tagen), <b>längste Serie</b> (Tage in Folge mit Sport, dazu die laufende Serie), '
          '<b>längste Pause</b> (Tage in Folge ohne Sport, im laufenden Jahr nur bis heute) und <b>Gesamtzeit</b> der Einheiten mit Dauer.'),
    ('b', 'Gezählt werden nur erledigte Einheiten, keine geplanten oder ausgefallenen. Kraft zählt je Tag als eine Einheit. Das Sportjahr rechnet nur und ändert keine Daten; die Datenbank bleibt unverändert.'),
    ('p', '<b>Datenübernahme in den Einstellungen.</b> Die Reiter <b>Übernahme</b> aus Finanzen, Arbeit, Sport, Reiten und Haushalt sind aus den Bereichen verschwunden. '
          'Sie stehen jetzt gesammelt unter <b>Einstellungen → Datenübernahme</b>, damit sie bei einem Neuaufbau weiter zur Verfügung stehen. '
          'Jeder Bereich hat eine kurze Erklärung, welche Datei er einliest; ein Tipp öffnet die bekannte Übernahme-Seite. Funktion und Daten sind unverändert:'),
    ('b', '<b>Finanzen:</b> Money-Manager-Export (Buchungen mit Vergleich Datei gegen Programm), Budgets und Fixkosten aus der Auswertung, und die <b>Pferd-Zuordnung</b> (Stichwörter, die Reiten-Buchungen einem Pferd zuordnen).'),
    ('b', '<b>Arbeit:</b> Einstellungen, Dienstarten, Urlaubskonto, Feiertage und Kalender aus „Haushalt 2026 NEU“.'),
    ('b', '<b>Sport:</b> Lauftraining, Krafttraining, Anderer Sport und die alte Laufliste (Blatt „Laufen“).'),
    ('b', '<b>Reiten:</b> das Reittagebuch mit Pferden, Einheiten, Pferdekalender, Ausgaben, Aufgaben, Checklisten und Wissen.'),
    ('b', '<b>Haushalt:</b> PKW, „Arzt &amp; Vers.“ und Aufgaben.'),
    ('b', '<b>Kalender aus Kal3nder:</b> dieselbe Übernahme wie unter Kalender → Import, die dort auch bleibt.'),
    ('p', 'Wie bisher wird vor jedem Einlesen automatisch gesichert, und was schon übernommen ist, wird weder doppelt angelegt noch überschrieben. '
          'Für einen kompletten Neuaufbau ist die <b>Sicherung</b> (Einstellungen → Sicherung → Wiederherstellen) der bessere Weg, weil sie auch alles enthält, was Sie seit der Übernahme eingetragen haben. '
          'Wo bisher ein Hinweis auf „Übernahme“ stand (zum Beispiel bei leeren Listen), steht jetzt der neue Weg.'),
    ('h2', f'{KAPITEL}.36 Reiter anordnen, Excel-Blatt Arbeitstage, Vorgaben (ab 2.54.0)'),
    ('p', '<b>Reiter anordnen.</b> In <b>Finanzen, Arbeit, Sport, Haushalt und Reiten</b> steht am Ende der Reiterleiste (dort, wo früher „Übernahme“ stand) der Reiter <b>Reiter anordnen</b>. '
          'Er zeigt alle Reiter der Rubrik in ihrer Reihenfolge. Mit den <b>Pfeilen</b> verschieben Sie einen Reiter nach vorn oder hinten, mit dem <b>Schalter</b> blenden Sie ihn aus oder wieder ein. '
          'Ausgeblendete Reiter verlieren keine Daten; sie sind nur nicht mehr in der Leiste. Mindestens ein Reiter bleibt immer sichtbar, und „Reiter anordnen“ selbst steht immer am Ende und lässt sich nicht ausblenden. '
          '<b>Zurücksetzen</b> stellt die Standardreihenfolge her.'),
    ('b', 'Die Einstellung gilt nur für das Gerät, an dem Sie sie vornehmen, und geht nicht in den Abgleich. Am PC und am Handy können Sie also verschiedene Reihenfolgen wählen.'),
    ('b', '<b>Neue Standardreihenfolge in Sport:</b> Übersicht, Laufen, Kraft, Anderer Sport, Leistungen, Jahr, Vergleich.'),
    ('b', 'Springt die App von außen zu einem Reiter (zum Beispiel aus der Suche zu „Budget“), wird er angezeigt, sofern er nicht ausgeblendet ist.'),
    ('p', '<b>Excel-Blatt „Arbeitstage“.</b> Der Export (Einstellungen → Daten exportieren) hat im Blatt „Arbeitstage“ eine neue zweite Spalte <b>Dienst laut Plan</b>. '
          'Sie steht für <b>jeden Tag</b> des Zeitraums, nicht nur für geänderte Tage. Wählen Sie ein Jahr, stehen alle Tage dieses Jahres darin, sonst alle Tage ab 1. Januar des laufenden Jahres (oder ab dem ersten geänderten Tag, wenn der früher liegt) bis zum Jahresende. '
          'Daneben stehen wie bisher Ihre Änderungen (Dienstart, Urlaub geplant, abweichende Minuten, Nachtminuten, Notiz). Die Spalte rechnet den Dienst aus Zyklus, Rhythmus und Feiertagen, wie der Kalender in Arbeit.'),
    ('p', '<b>Vorgaben und Abgleich.</b> Die Standardwerte der Arbeit (Dienstarten, Zyklus, Einstellungen, Feiertage) werden auf einem frischen Gerät jetzt so angelegt, dass <b>Ihre echten Daten immer gewinnen</b>, wenn Sie eine Abgleich-Datei einlesen. '
          'Früher konnten die Vorgaben eines frisch geöffneten Geräts die eingelesenen Werte überschreiben. Bereits eingerichtete Geräte sind nicht betroffen.'),
    ('p', '<b>Fahrzeuge.</b> Unter Haushalt → PKW lassen sich beliebig viele Fahrzeuge anlegen (Chip „Fahrzeug“); es gibt keine Obergrenze.'),
    ('h2', f'{KAPITEL}.37 Excel-Export mit PKW, Arzt &amp; Versicherung und allen übrigen Daten (ab 2.55.0)'),
    ('p', 'Die Excel-Datei aus <b>Einstellungen → Daten exportieren</b> enthält jetzt auch den Bereich <b>Haushalt</b> lückenlos und alle Daten, die bisher fehlten. Neue Blätter:'),
    ('b', '<b>Fahrzeuge:</b> alle Felder eines Fahrzeugs (Erstzulassung, Kauf, Kaufpreise, km, TÜV / HU, Verkauf, Notizen) und die Kennzahlen aus Haushalt → PKW: Gesamtausgaben, Monate in Besitz, Kosten pro Monat und pro km, Kilometerstand, gefahrene km, Ø Verbrauch, gezahlte Raten, gesparte Zinsen, Wertverlust.'),
    ('b', '<b>PKW-Kosten:</b> jede Kostenzeile mit Datum, Fahrzeugname, Art (Raten, Werkstatt, Sonstige Kosten, Versicherung / Steuer, Kraftstoff), Kategorie bzw. Kraftstoffart, Betrag, Liter und Kommentar.'),
    ('b', '<b>PKW-Kilometer:</b> alle Kilometerstände. <b>PKW je Jahr:</b> Kosten je Art, Summe, km und € / km je Fahrzeug und Jahr.'),
    ('b', '<b>Arztrechnungen:</b> jede Rechnung mit Betrag, Rechnungsdatum, Überwiesen am, Beihilfe und Versicherung (beantragt, Betrag, erhalten), dazu Erstattung gesamt, Eigenanteil, Status und Frist wie in der App (mit Ihrer Frist-Einstellung), Abgeschlossen und Notiz. <b>Arzt je Jahr:</b> die Jahresübersicht.'),
    ('b', '<b>Reiten:</b> „Pferde“ und „Reiteinheiten“ haben jetzt alle Felder (zum Beispiel Chip, Pass, Hufschmied, Notfallkontakt, Bewertungen, Gefühl, Turnierdaten, Puls). Neu: <b>Reit-Übungen</b> (Trainingsdetails je Einheit), <b>Pferde-Gesundheit</b> mit nächstem Termin, <b>Pferdegewicht</b> und <b>Pferdekalender</b> mit Tagesnotizen.'),
    ('b', '<b>Sparziele</b> mit dem Stand von heute, <b>Auswahllisten</b> und <b>Weitere Einträge</b>: Wissen, Checklisten, Vorlagen, Budgets, Fixkosten, Regeln, Einstellungen der Arbeit und Urlaubspläne, jeweils mit lesbarem Inhalt. „Aufgaben“ hat zusätzlich Pferd, Wiederholung, Frist-Tag und Startmonat.'),
    ('p', 'Wählen Sie ein Jahr, enthalten die Blätter mit Datum nur dieses Jahr; Stammdaten wie Fahrzeuge, Pferde, Gesundheit und Sparziele stehen immer vollständig darin. '
          'Bilder (Pferdebilder, Beleg-Fotos) sind nicht in der Excel-Datei; sie stecken in der Sicherung. Die Excel-Datei ist weiterhin nicht verschlüsselt.'),
    ('h2', f'{KAPITEL}.38 Sportlisten sortieren (ab 2.56.0)'),
    ('p', 'Wie die Pferdeliste lassen sich jetzt auch <b>Laufen</b>, <b>Kraft</b> und <b>Anderer Sport</b> sortieren. Der Knopf mit dem Sortier-Symbol steht über der Liste vor der Anzahl. '
          'Sortiert wird immer das, was der Filter gerade zeigt: Filter und Sortierung lassen sich frei kombinieren, zum Beispiel nur Dauerläufe von 9 bis 11 km im Jahr 2026, schnellste Pace zuerst.'),
    ('b', '<b>Laufen:</b> Datum, Zeit (schnellste oder langsamste Gesamtzeit), Pace, Ø HF, HF max., Strecke und Anstrengung, jeweils in beide Richtungen.'),
    ('b', '<b>Kraft:</b> die Trainingstage nach Datum, Gewicht (schwerster Satz), Wiederholungen (meiste in einem Satz), Volumen, Anzahl Sätze, Dauer, Ø HF oder Anstrengung. Ist eine Übung eingetippt, zählen Gewicht, Wiederholungen, Volumen und Sätze nur für diese Übung.'),
    ('b', '<b>Anderer Sport:</b> Datum, Sportart A–Z, Dauer, Strecke, Tempo (km/h), Ø HF, HF max., Anstrengung und Kosten.'),
    ('p', 'Einträge ohne den Wert, nach dem sortiert wird (zum Beispiel ohne Puls), stehen am Ende; bei Gleichstand steht der neuere zuerst. Wo der Sortierwert sonst nicht zu sehen ist, steht er in der Zeile (etwa „schwerster Satz 110 kg“). '
          'Die Wahl bleibt je Bereich gespeichert und wird mit abgeglichen; „Filter zurücksetzen“ lässt sie stehen.'),
    ('h2', f'{KAPITEL}.39 Jahresrückblick, Rückblick als PDF und Bestleistungen im Sport (ab 2.57.0)'),
    ('p', '<b>Jahresrückblick.</b> Der Rückblick (Startseite → „Ganzer Rückblick“, Knopf „Rückblick“ unter „Schnell“ oder Auswertungen → erster Reiter) kennt jetzt neben <b>Woche</b> und <b>Monat</b> auch das <b>Jahr</b>. '
          'Er sieht genauso aus: ein Satz zum Jahr und die vier Kacheln Überschuss, Sport, Ritte und Arbeitszeit, jeweils mit dem Wert des <b>Vorjahrs</b>. Die Sport-Kachel nennt beim Jahr zusätzlich die Zahl der Sporttage. '
          'Darunter steht die Tabelle <b>Monate</b>: je Monat Überschuss, Sporteinheiten, Ritte und Arbeitszeit, unten die Jahressumme. Mit den Pfeilen blättern Sie von Jahr zu Jahr, „Dieses Jahr“ springt zurück. Beim laufenden Jahr wird bis heute gezählt.'),
    ('p', '<b>Neue Bestleistungen.</b> Haben Sie im gewählten Zeitraum eine Bestleistung im Sport verbessert (siehe unten), steht sie im Rückblick unter „Neue Bestleistungen“, mit dem bisherigen Bestwert. Werte, die es vorher noch gar nicht gab (zum Beispiel die erste Einheit einer neuen Übung), zählen dort nicht.'),
    ('p', '<b>Rückblick als PDF.</b> Der Knopf <b>Als PDF</b> oben im Rückblick speichert genau den gewählten Zeitraum (Woche, Monat oder Jahr) als PDF im Stil der übrigen Auswertungen, mit Logo, Datum und Seitenzahlen. Inhalt:'),
    ('b', 'der Satz zum Zeitraum und eine Tabelle <b>Überblick</b> mit den vier Bereichen, ihren Einzelheiten und dem Vergleich (grün bzw. rot hinterlegt wie in der App);'),
    ('b', 'beim Jahr die Tabelle <b>Monate</b> mit Einnahmen, Ausgaben, Überschuss, Sporteinheiten, Laufkilometern, Ritten und Arbeitszeit;'),
    ('b', '<b>Ritte je Pferd</b> (wenn es mehr als drei Pferde waren), <b>neue Bestleistungen</b> und Ihre offenen <b>Sparziele</b>.'),
    ('p', 'Die PDF entsteht nur auf dem Gerät, nichts wird verschickt. Sie wählen, wo sie gespeichert wird; der Dateiname nennt den Zeitraum (zum Beispiel Rueckblick-2026.pdf).'),
    ('p', '<b>Bestleistungen im Sport.</b> In <b>Sport</b> gibt es den neuen Reiter <b>Bestleistungen</b> (Standardreihenfolge jetzt: Übersicht, Laufen, Kraft, Anderer Sport, Leistungen, Bestleistungen, Jahr, Vergleich). '
          'Er sammelt Ihre persönlichen Rekorde, jeweils mit Datum und Platz 2 und 3. Ein Tipp auf einen Rekord öffnet den Lauf, den Krafttag oder die Einheit.'),
    ('b', '<b>Laufen, Bestzeiten je Strecke:</b> 3 km, 5 km, 10 km, 15 km, Halbmarathon und Marathon. Ein Lauf zählt ab der Streckenlänge bis 3 % darüber, die Zeit wird anteilig auf die Strecke gerechnet (wie die Trainings-Bestzeit in Leistungen). Die in <b>Leistungen</b> eingetragenen Wettkampf- und Trainingszeiten zählen mit.'),
    ('b', '<b>Laufen, Rekorde:</b> längster Lauf, längste Laufzeit, schnellstes Tempo (Läufe ab 3 km) und die meisten Kilometer in einer Woche, einem Monat und einem Jahr.'),
    ('b', '<b>Kraft je Übung</b> (zum Aufklappen): schwerstes Gewicht, meiste Wiederholungen in einem Satz, geschätztes Maximum für eine Wiederholung nach Epley (Gewicht × (1 + Wiederholungen ÷ 30), aus Sätzen mit 1 bis 12 Wiederholungen) und die größte Last an einem Tag (Summe Gewicht × Wiederholungen).'),
    ('b', '<b>Anderer Sport je Sportart:</b> längste Strecke, längste Dauer und schnellster Schnitt in km/h.'),
    ('p', 'Oben wählen Sie <b>Alle Jahre</b> oder ein einzelnes Jahr (dann die Bestwerte dieses Jahres). Es zählen nur erledigte Einheiten, geplante und ausgefallene nie; bei Gleichstand gilt der frühere Tag. '
          'Die Bestzeiten-Tabelle mit Prognose in <b>Leistungen</b> bleibt wie bisher. Rückblick, PDF und Bestleistungen verändern keine Daten; ein Datenbank-Update ist nicht nötig.'),
    ('h2', f'{KAPITEL}.40 Übungen und Sportarten umbenennen (ab 2.58.0)'),
    ('p', 'Die Namen der Übungen im Krafttraining und der Sportarten in „Anderer Sport“ sind freie Texte je Eintrag. Wer einen Namen ändert (etwa „Kniebeuge“ zu „Kniebeugen“), hat deshalb bisher nur diesen einen Satz geändert, und Bestleistungen, Verlauf und Filter führten beide Schreibweisen getrennt. '
          'Unter <b>Einstellungen → Auswahllisten und Personen bearbeiten</b> gibt es dafür zwei neue Listen:'),
    ('b', '<b>Übungen (Krafttraining)</b> und <b>Sportarten (Anderer Sport)</b>. Sie füllen sich aus Ihren Einträgen; unter jedem Namen steht, in wie vielen Einträgen er vorkommt. Eigene Listeneinträge gibt es hier nicht.'),
    ('b', 'Der <b>Stift</b> neben einem Namen schreibt alle Sätze bzw. Einheiten mit diesem Namen auf den neuen Namen um. Die App nennt vorher die Zahl der betroffenen Einträge und legt eine Sicherung an.'),
    ('b', 'Gibt es den neuen Namen schon, fragt die App, ob beide <b>zusammengeführt</b> werden sollen; danach heißen alle Einträge so.'),
    ('b', 'Liegen betroffene Einträge vor dem Abschlusstag, fragt die App vorher, ob sie trotzdem mitgeändert werden sollen. Datum, Gewicht, Wiederholungen und alle anderen Werte bleiben unverändert.'),
    ('p', 'Bestleistungen, Verlauf einer Übung, Filter und Suche zeigen danach nur noch den neuen Namen. Die Übungen im Reittagebuch (Reiten) sind eine eigene Sache und bleiben unberührt. Es ist kein Datenbank-Update nötig.'),
]

def hinweis():
    t = Table([[Paragraph('<b>Hinweis</b><br/>Erinnerungen kommen als „ungefähre“ Alarme von Android und können sich bei Energiesparen um einige Minuten verschieben. '
                          'Erscheint keine Erinnerung, prüfen Sie unter Handy-Einstellungen → Apps → R3nkMän → Benachrichtigungen, ob sie erlaubt sind.', HINT)]],
              colWidths=[170 * mm])
    t.setStyle(TableStyle([
        ('BACKGROUND', (0, 0), (-1, -1), HINT_BG),
        ('LINEBEFORE', (0, 0), (0, -1), 2.2, TEAL),
        ('LEFTPADDING', (0, 0), (-1, -1), 7), ('RIGHTPADDING', (0, 0), (-1, -1), 7),
        ('TOPPADDING', (0, 0), (-1, -1), 5), ('BOTTOMPADDING', (0, 0), (-1, -1), 6),
    ]))
    return t


def nachtrag(first_page_no):
    buf = io.BytesIO()
    w, h = A4

    def seite(c, doc):
        c.saveState()
        c.setFont('DV', 7.5)
        c.setFillColor(TEAL)
        c.drawString(20 * mm, h - 14 * mm, 'R3nkMän · Bedienungsanleitung')
        c.drawRightString(w - 20 * mm, h - 14 * mm, f'{KAPITEL} Nachtrag')
        c.setStrokeColor(TEAL)
        c.setLineWidth(0.6)
        c.line(20 * mm, h - 16 * mm, w - 20 * mm, h - 16 * mm)
        c.setFillColor(colors.HexColor('#aaaaaa'))
        c.setFont('DV', 7)
        c.drawCentredString(w / 2, 12 * mm, f'Seite {first_page_no + doc.page - 1}')
        c.restoreState()

    doc = BaseDocTemplate(buf, pagesize=A4, leftMargin=20 * mm, rightMargin=20 * mm, topMargin=24 * mm, bottomMargin=20 * mm)
    doc.addPageTemplates([PageTemplate(id='n', frames=[Frame(20 * mm, 20 * mm, w - 40 * mm, h - 44 * mm, id='f', leftPadding=0, rightPadding=0, topPadding=0, bottomPadding=0)], onPage=seite)])
    story = []
    block = []
    for art, text in INHALT:
        if art == 'h1':
            story.append(Paragraph(text, H1))
        elif art == 'h2':
            if block:
                story.extend(block)
            block = [Paragraph(text, H2)]
        elif art == 'p':
            block.append(Paragraph(text, BODY)) if block else story.append(Paragraph(text, BODY))
        else:
            block.append(Paragraph(text, BUL, bulletText='•'))
    story.extend(block)
    story.append(Spacer(1, 8))
    story.append(KeepTogether([hinweis()]))
    doc.build(story)
    buf.seek(0)
    return PdfReader(buf)


def deckblatt_stempel():
    buf = io.BytesIO()
    c = canvas.Canvas(buf, pagesize=A4)
    c.setFillColorRGB(20 / 255, 80 / 255, 88 / 255)
    c.rect(150, 103, 296, 17, stroke=0, fill=1)
    c.setFillColorRGB(1, 1, 1)
    c.setFont('DV', 8.6)
    c.drawCentredString(A4[0] / 2, 108, f'Version {VERSION} · Stand Dezember 2026')
    c.save()
    buf.seek(0)
    return PdfReader(buf).pages[0]


def main(src, dst):
    r = PdfReader(src)
    first = len(r.pages) + 1
    w = PdfWriter()
    for i, p in enumerate(r.pages):
        if i == 0:
            p.merge_page(deckblatt_stempel())
        w.add_page(p)
    for p in nachtrag(first).pages:
        w.add_page(p)
    w.add_metadata({'/Title': 'R3nkMän – Bedienungsanleitung', '/Subject': f'Bedienungsanleitung Version {VERSION}', '/Author': 'R3nkMän'})
    with open(dst, 'wb') as f:
        w.write(f)


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
