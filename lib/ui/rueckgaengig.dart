import 'package:material_ui/material_ui.dart';

import '../data/repo.dart';
import '../data/rueckgaengig.dart';
import 'services.dart';

/// Wie lange der Knopf „Rückgängig“ unten sichtbar bleibt.
const rueckgaengigDauer = Duration(seconds: 10);

/// Führt [aktion] aus. Hat sie Daten geändert, erscheint unten eine Leiste mit [meldung]
/// und dem Knopf „Rückgängig“. Ergänzt die Sicherheitsabfrage, ersetzt sie nicht.
/// [meldungAus] bildet den Text aus dem Ergebnis (statt [meldung]).
Future<T> mitRueckgaengig<T>(BuildContext context, String meldung, Future<T> Function() aktion,
    {String Function(T ergebnis)? meldungAus}) async {
  final punkt = await RueckgaengigPunkt.setzen(context);
  final r = await aktion();
  await punkt.anbieten(meldungAus?.call(r) ?? meldung);
  return r;
}

/// Merkpunkt für Abläufe, die über mehrere Schritte speichern (zum Beispiel eine Kopie
/// mit Unterzeilen): vorher [setzen], danach [anbieten].
class RueckgaengigPunkt {
  RueckgaengigPunkt._(this.repo, this.messenger, this.marke);
  final Repo repo;
  final ScaffoldMessengerState? messenger;
  final int marke;

  static Future<RueckgaengigPunkt> setzen(BuildContext context) async {
    final repo = Services.of(context).repo;
    final messenger = ScaffoldMessenger.maybeOf(context);
    return RueckgaengigPunkt._(repo, messenger, await repo.rueckMarke());
  }

  /// Zeigt die Leiste, wenn seit dem Merkpunkt etwas geändert wurde.
  Future<void> anbieten(String meldung) async {
    final m = messenger;
    if (m == null || !m.mounted || await repo.aenderungenSeit(marke) == 0) return;
    zeigeRueckgaengig(m, repo, meldung, marke);
  }
}

/// Zeigt die Leiste „[meldung] · Rückgängig“ für alles, was seit [marke] geändert wurde.
void zeigeRueckgaengig(ScaffoldMessengerState messenger, Repo repo, String meldung, int marke) {
  if (!messenger.mounted) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      key: const ValueKey('rueckgaengigLeiste'),
      content: Text(meldung, maxLines: 2, overflow: TextOverflow.ellipsis),
      duration: rueckgaengigDauer,
      persist: false,
      behavior: SnackBarBehavior.floating,
      width: _breite(messenger),
      margin: _rand(messenger),
      action: SnackBarAction(
        label: 'Rückgängig',
        onPressed: () async {
          String text;
          try {
            final n = await repo.rueckgaengigSeit(marke);
            text = n == 0 ? 'Nichts mehr rückgängig zu machen.' : 'Rückgängig gemacht.';
          } catch (e) {
            text = e.toString().contains('Abschlusstag')
                ? 'Rückgängig nicht möglich: Der Abschlusstag sperrt diese Einträge.'
                : 'Rückgängig nicht möglich.';
          }
          if (messenger.mounted) {
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(
                content: Text(text),
                behavior: SnackBarBehavior.floating,
                width: _breite(messenger),
                margin: _rand(messenger),
              ));
          }
        },
      ),
    ));
}

/// Am Handy über dem runden Knopf unten rechts (zum Beispiel „＋ Buchung“), damit er frei bleibt.
EdgeInsets? _rand(ScaffoldMessengerState m) => _breite(m) == null ? const EdgeInsets.fromLTRB(12, 0, 12, 84) : null;

/// Am PC (breites Fenster) eine schmale Leiste mittig statt über die ganze Breite.
double? _breite(ScaffoldMessengerState m) {
  final w = MediaQuery.maybeSizeOf(m.context)?.width ?? 0;
  return w > 700 ? 560 : null;
}
