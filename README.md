# R3nkMän

Ein persönliches Programm für Windows und Android (Flutter, lokale verschlüsselbare SQLite-Datenbank,
Abgleich zwischen Geräten per Datei oder WLAN). Bereiche: Reiten, Sport, Finanzen, Arbeit (Schichtdienst,
Urlaubs- und Stundenkonten), Haushalt, Aufgaben, Notizen und ein Gesamtkalender.

Alle Daten bleiben auf den eigenen Geräten. Das Programm sendet nichts an fremde Server.

## Bauen

- Android: `flutter build apk --release --split-per-abi` (für die meisten Handys `app-arm64-v8a-release.apk`)
- Windows: `flutter build windows --release` (auf Windows) oder über GitHub Actions (Reiter „Actions“)
- Prüfen: `flutter analyze` und `flutter test` (mit `TZ=Europe/Berlin`, wie in der CI)
- Datenbankcode neu erzeugen nach Änderungen an `lib/data/db.dart`: `dart run build_runner build`

## Android-Signatur – bitte lesen

Android installiert eine neue Version nur dann über eine vorhandene, wenn **Paketname und Signaturschlüssel
gleich** sind und der `versionCode` höher ist. Sonst muss die alte App deinstalliert werden, und **die Daten
auf dem Handy gehen verloren**.

- Paketname: `de.eigeneapp.eigene_app` – nicht ändern.
- `versionCode`: kommt aus `pubspec.yaml` (`version: x.y.z+N`). Mit `--split-per-abi` rechnet Flutter für
  arm64 automatisch `2000 + N` (Beispiel: `2.16.0+44` ergibt 2044). Jede neue Version braucht ein höheres `N`
  und muss auf dieselbe Weise gebaut werden.
- Schlüssel: Der Release-Build liest `android/key.properties` (mit `storeFile`, `storePassword`, `keyAlias`,
  `keyPassword`) und die Schlüsseldatei, auf die `storeFile` zeigt. **Beide Dateien gehören niemals ins
  Repository** (sie stehen in `.gitignore`) und dürfen nirgends veröffentlicht werden. Wer den Schlüssel hat,
  kann Updates für die installierte App bauen.
- **Ohne `key.properties` wird der Release-Build mit dem Debug-Schlüssel des jeweiligen Rechners signiert.**
  So eine APK ist nur zum Testen gedacht: Sie lässt sich nicht über eine mit dem echten Schlüssel signierte
  App installieren, und jeder Rechner (auch jeder GitHub-Actions-Lauf) hat einen anderen Debug-Schlüssel.

### APKs aus GitHub Actions

Die CI baut die Android-App immer. Ohne hinterlegte Signatur-Secrets heißt das Artefakt
`android-TESTBUILD-debug-signiert` und ist **keine installierbare Update-Version**. Nur wenn die Secrets
`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` und `ANDROID_KEY_PASSWORD`
gesetzt sind, wird bei Läufen auf `main` (nicht bei Pull Requests) mit dem echten Schlüssel signiert; dann
heißt das Artefakt `android-app-release`. Die CI legt keine GitHub-Releases an.

## Tests

Die Tests arbeiten ausschließlich mit erfundenen Daten. Die Übernahme aus den früheren Excel-Dateien wird mit
kleinen, im Test erzeugten Mappen geprüft (`test/support/`). Einige Tests prüfen auf Wunsch zusätzlich eine
eigene Datei, ohne deren Inhalte ins Repository zu schreiben, zum Beispiel
`HAUSHALT_XLSX=/pfad/mappe.xlsx flutter test test/work_test.dart`. Ohne diese Variablen werden sie übersprungen.
Echte Daten, Exporte und Sicherungen gehören nicht ins Repository.
