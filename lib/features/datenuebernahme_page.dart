import 'package:material_ui/material_ui.dart';

import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'arbeit/arbeit_page.dart' show WorkImportPage;
import 'finanzen/mm_import_page.dart';
import 'haushalt/haushalt_page.dart' show HaushaltImportPage;
import 'kalender/uebernahme_page.dart';
import 'reiten/import_page.dart';
import 'sport/sport_page.dart' show SportImportPage;

/// Ein Bereich der Datenübernahme: Name, Symbol, kurze Erklärung und die Seite, die einliest.
class UebernahmeBereich {
  const UebernahmeBereich(this.titel, this.icon, this.datei, this.erklaerung, this.seite, {this.eigeneSeite = false});
  final String titel;
  final IconData icon;
  final String datei;
  final String erklaerung;
  final Widget Function() seite;

  /// Seite bringt ihre eigene Titelleiste mit.
  final bool eigeneSeite;
}

/// Alle Übernahmen an einem Ort (ab 2.53.0). Früher hatte jeder Bereich einen eigenen Reiter „Übernahme“.
/// Die Seiten selbst sind unverändert; sie werden hier nur geöffnet.
final uebernahmeBereiche = <UebernahmeBereich>[
  UebernahmeBereich(
    'Finanzen',
    Icons.euro,
    'Money-Manager-Export (.xlsx) und „Haushalt 2026 NEU“',
    'Liest die Buchungen aus dem Excel-Export von Money Manager ein und vergleicht Anzahl und Summen mit dem Programm. '
        'Darunter: Budgets und Fixkosten aus der Auswertung übernehmen und die Pferd-Zuordnung (Stichwörter, die Reiten-Buchungen '
        'einem Pferd zuordnen). Auch zum Zurückholen von Buchungen aus einem älteren Excel-Export.',
    () => const FinImportPage(),
  ),
  UebernahmeBereich(
    'Arbeit',
    Icons.work_outline,
    '„Haushalt 2026 NEU“ (.xlsx)',
    'Liest Einstellungen, Dienstarten, Urlaubskonto, Feiertage und den Kalender (Dienständerungen, geplanter Urlaub, '
        'abweichende Stunden, Bemerkungen) ein.',
    () => const WorkImportPage(),
  ),
  UebernahmeBereich(
    'Sport',
    Icons.directions_run,
    '„Haushalt 2026 NEU“ oder Laufliste (.xlsx)',
    'Liest Lauftraining, Krafttraining und Anderer Sport ein, außerdem die Laufliste der Jahre davor (Blatt „Laufen“). '
        'Reiteinheiten kommen aus dem Reittagebuch.',
    () => const SportImportPage(),
  ),
  UebernahmeBereich(
    'Reiten',
    Icons.pets,
    'Reittagebuch (.xlsx)',
    'Liest das Reittagebuch ein: Auswahllisten, Pferde mit Steckbriefen, Reiteinheiten mit Trainingsdetails, Pferdekalender, '
        'Ausgaben (werden Buchungen), Aufgaben, Checklisten und das Wissen (Seitengänge, Bücher usw.).',
    () => const ReitenImportPage(),
  ),
  UebernahmeBereich(
    'Haushalt',
    Icons.home_outlined,
    '„Haushalt 2026 NEU“ (.xlsx)',
    'Liest die Blätter PKW (Fahrzeug, Kosten, Kilometerstände), „Arzt & Vers.“ (Rechnungen) und „Aufgaben“ ein.',
    () => const HaushaltImportPage(),
  ),
  UebernahmeBereich(
    'Kalender aus Kal3nder',
    Icons.event,
    'Kal3nder-Sicherung (.skbak)',
    'Übernimmt Termine (mit Serien und Ausnahmen) und Terminkategorien aus einer Kal3nder-Sicherung. '
        'Braucht das Kal3nder-Passwort oder den Wiederherstellungsschlüssel. Auch weiter erreichbar unter Kalender → Import.',
    () => const UebernahmePage(),
    eigeneSeite: true,
  ),
];

/// Einstellungen → Datenübernahme: Übersicht mit Erklärungen; Tippen öffnet die jeweilige Übernahme.
class DatenuebernahmePage extends StatelessWidget {
  const DatenuebernahmePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Datenübernahme')),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        SectionCard(
          title: 'Wofür ist das?',
          child: const Text(
            'Hier liegen die Übernahmen aus Ihren früheren Excel-Dateien und aus Kal3nder. Im Alltag brauchen Sie sie nicht. '
            'Nützlich sind sie, wenn Sie die App neu aufsetzen und Ihre alten Dateien noch einmal einlesen möchten.\n\n'
            'So funktioniert jede Übernahme: Vor dem Einlesen legt die App automatisch eine Sicherung an. Was schon übernommen ist, '
            'wird erkannt und weder doppelt angelegt noch überschrieben. Sie können eine Datei also gefahrlos mehrmals einlesen.\n\n'
            'Tipp: Für einen vollständigen Neuaufbau ist eine Sicherung (Einstellungen → Sicherung → Wiederherstellen) der bessere Weg. '
            'Sie enthält alles, auch was Sie nach der Übernahme in der App eingetragen haben.',
          ),
        ),
        for (final b in uebernahmeBereiche)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppStil.radius(12, 18)),
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => b.eigeneSeite
                    ? b.seite()
                    : Scaffold(appBar: AppBar(title: Text('Übernahme ${b.titel}')), body: b.seite()),
              )),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(b.icon, color: AppColors.petrol),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(b.titel, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      const SizedBox(height: 2),
                      Text('Datei: ${b.datei}', style: TextStyle(color: AppColors.textDim, fontSize: 12.5)),
                      const SizedBox(height: 4),
                      Text(b.erklaerung),
                    ]),
                  ),
                  const Icon(Icons.chevron_right),
                ]),
              ),
            ),
          ),
        const SizedBox(height: 40),
      ]),
    );
  }
}
