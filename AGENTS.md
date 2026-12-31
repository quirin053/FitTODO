# AGENTS.md

Anweisungen für Coding-Agenten in diesem Repo.

## Ziel

FitTODO ist eine private Offline-First-App für Android, Windows und den Browser: Tasks, Activity-Tracking und Belohnungen für Power-User. Mächtigkeit geht vor Einfachheit, häufige Aktionen müssen schnell gehen. Alle Geräte haben über einen Syncthing-Ordner denselben Stand.

## Dokumente

- [docs/ROADMAP.md](docs/ROADMAP.md): Meilensteine und Abnahmekriterien. Zuerst lesen.
- [docs/FEATURES.md](docs/FEATURES.md): Umfang und Rang jedes Features, geteilt in fertig, aktiv dagegen und noch nicht implementiert.
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md): Begriffe, Datenmodell, Sync-Regeln.
- [docs/REFERENCES.md](docs/REFERENCES.md): Erkenntnisse aus den Vorbildern.

## Regeln

1. **Schlank bleiben.** Kein Code auf Vorrat, keine Schicht ohne Nutzen, keine Plugins.
2. Jede Änderung an Daten geht durch `Store.write`. Nie direkt in Tabellen schreiben, sonst fehlt sie auf den anderen Geräten.
3. Automatische Änderungen (Instanzen, automatischer Abschluss) mit `auto: true` schreiben, damit echte Eingaben anderer Geräte gewinnen.
4. Tabellen nur erweitern: neue Spalten mit Standardwert, nie umbenennen oder umdeuten. Die Schema-Version erhöhen.
5. Fortschritt und Dringlichkeit werden berechnet, nie gespeichert. Laufende Zeit wird aus Zeitstempeln berechnet.
6. Nutzerdaten nie stillschweigend verwerfen oder ersetzen.
7. `lib/core` ist reines Dart ohne Flutter und Datenbank.
8. Langes Tippen und Swipen sind durchgängige Bedienprinzipien. Gesten brauchen keinen sichtbaren zweiten Weg.
9. Nur metrische Einheiten, gespeichert in der Basiseinheit.
10. Pakete dürfen ohne Rückfrage ergänzt werden, wenn sie Code sparen.

## Code

- Bezeichner und Kommentare Englisch, sichtbare Texte Deutsch direkt im Widget.
- `material_ui` statt `flutter/material.dart`.
- Uhrzeit in Regeln als Parameter übergeben.
- `isAndroid` statt `Platform.isAndroid`, denn im Browser gibt es kein `Platform`. Dateien außerhalb der App über `Folder`.
- Generierte Dateien (`*.g.dart`) einchecken, nicht von Hand ändern.

## Tests

- Regeln in `core` und `data` als Unit-Tests, mit Randfällen für Termine, Wiederholung und Sync.
- Widget-Tests für die Hauptwege.
- `schema_test.dart` prüft das Update von jeder Version in `test/schemas/`, beginnend mit 11. Nach dem Erhöhen von `schemaVersion` legt der erste Testlauf die neue Datei an, sie gehört in den Commit. Bestehende Dateien nie ändern. Wurde eine Version vor über einem Jahr abgelöst, darf ihre Datei weg.
- Alarme und Hintergrundverhalten auf einem Gerät prüfen und nennen, was nicht geprüft wurde.
- Wiederkehrende Prüfungen am Emulator als Ablauf für [Maestro](https://docs.maestro.dev) in `tool/emulator/` schreiben, statt sie von Hand durchzutippen. `dart run tool/emulator.dart` startet sie und nennt je Ablauf nur das Ergebnis, Bilder und Protokolle liegen danach in `build/maestro`.
  - Nach dem Erhöhen von `schemaVersion` gehört `--update <alte.apk>` dazu: Daten in der alten Version anlegen, die neue darüber installieren, Daten wiederfinden. Die alte APK vorher aus `main` bauen und beiseitelegen.
  - Jeder Ablauf beginnt mit leeren Daten in „FitTODO Dev“, das Skript nimmt deshalb nur einen Emulator.
  - Maestro findet Elemente über den Text oder den Tooltip, der ganze Text muss passen (regulärer Ausdruck). Ein Task heißt dort `Titel\nHeute`, sein Kästchen nur `Titel`.
  - Eingaben ohne Umlaute und mit Wörtern, die die Tastatur nicht verbessert: Aus „kaufen“ wurde „Laufen“.
  - Maestro und mobile-mcp können nicht gleichzeitig laufen. Das Skript beendet den Helfer von mobile-mcp auf dem Emulator.
- Auslöser am Emulator:
  - Ort: Google Maps im Vordergrund offen halten, sonst fragt der Emulator keine Position ab. Dann `adb emu geo fix <länge> <breite>` erst außerhalb, dann innerhalb.
  - NFC: `adb shell am start -a android.nfc.action.NDEF_DISCOVERED -d fittodo-dev://start/<id>`, bei der Release-Version `fittodo://`
  - Kachel: `adb shell cmd statusbar add-tile app.fittodo.dev/app.fittodo.AddTile`, dann `click-tile`
  - Näherungssensor: `adb emu sensor set proximity 0` (nah) oder `5` (fern)
- Garmin und Strava ohne Konto: mit `--dart-define=GARMIN=http://10.0.2.2:<port>` und `--dart-define=STRAVA=…` gegen einen eigenen Server auf dem PC bauen. Echte Schlüssel gibt nur der Nutzer selbst ein.

## Befehle

```powershell
dart run tool/check.dart           # Format, Analyse, Tests
dart run tool/emulator.dart        # Abläufe am Emulator, einzeln mit Namen: timer, auszeit, tasks, optionen, auswertung, level
dart run build_runner build        # nach Änderungen an lib/data/db.dart
flutter test test/load.dart        # Leistung mit vielen Daten, dauert einige Minuten und gehört nicht zu check.dart
flutter run --profile -t test/load.dart   # dasselbe auf dem Handy, mit eigenen Dateien
flutter run                        # auf angeschlossenem Gerät
flutter build apk --release
flutter build windows              # braucht Visual Studio mit C++ und den Entwicklermodus, oder auf GitHub: gh workflow run windows.yml
dart run tool/web.dart --build     # Browser-Version bauen und auf http://localhost:8642 zeigen
```

Flutter vom **Master-Kanal**. Zuletzt geprüft: 3.52.0-1.0.pre-376, Revision `34f1c24b35`.

Debug und Profile sind auf Android eine eigene App „FitTODO Dev“ (`app.fittodo.dev`) neben der Alltags-App, mit eigenen Daten und Adressen unter `fittodo-dev://`. Unter Windows und im Browser nutzen sie die Datenbank `fittodo_dev`. Nur `--release` arbeitet mit den echten Daten. Den Sync-Ordner mit echten Daten nie in der Dev-Version wählen.

Nach Tests auf dem Smartphone Testdaten nicht einzeln löschen, sondern in „FitTODO Dev“ ein leeres Backup einspielen. In der Alltags-App nie.

Die App-Icons sind nach den Vorlagen in `assets/icon/` gemacht. Nach einer Änderung dort anpassen: `ic_launcher_foreground.xml` in `android/app/src/main` und `src/dev`, `app_icon.ico` und `app_icon_dev.ico` unter `windows/runner/resources`, `web/favicon.png` und `web/icons/`.

In der Cloud installiert das Setup-Skript der Umgebung Flutter, `check.dart` läuft dort nach `flutter pub get`. Das Android SDK fehlt dort.

## GitHub Actions

[android.yml](.github/workflows/android.yml) führt bei jedem Push `check.dart` aus (außer bei reinen `.md`-Änderungen). Eine Release-APK für arm64 baut GitHub nur, wenn der Lauf von Hand gestartet wird: auf GitHub unter Actions → „Test und APK“ → „Run workflow“ oder mit `gh workflow run android.yml --ref <branch>`. Der Download steht 14 Tage in der Zusammenfassung des Laufs.

- Die Flutter-Revision steht fest in beiden Workflows und im Setup-Skript der Cloud-Umgebung. Nach einem Flutter-Update dort, oben und im README anpassen.
- Damit die APK eine installierte App aktualisiert, muss das Secret `DEBUG_KEYSTORE` den Debug-Schlüssel des PCs enthalten. Ohne das Secret hat jede APK einen neuen Schlüssel. Einmalig in PowerShell:

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("$HOME\.android\debug.keystore")) | gh secret set DEBUG_KEYSTORE --repo quirin053/FitTODO
```

- Das Secret lässt sich nicht wieder auslesen. Eine Kopie von `debug.keystore` gehört deshalb an einen Ort außerhalb des PCs, aber nie ins Repository.

## Git

- Ein Branch pro Meilenstein oder Feature, nach `main` erst, wenn `check.dart` grün ist.
- Commits an sinnvollen Zwischenständen, Format `feat(tracking): Überlauf für Timer (TRK-04)`.
- Keine Schlüssel, Backups oder echten Nutzerdaten einchecken.

## Fertig heißt

- [ ] Abnahmekriterien erfüllt und in ROADMAP.md abgehakt.
- [ ] Zeile des Features in FEATURES.md nach „Fertig“ verschoben, gleiches Kapitel, Rang „Fertig“.
- [ ] `dart run tool/check.dart` ist grün.
- [ ] App startet, bestehende Daten bleiben erhalten.
- [ ] Abweichungen vom Plan sind in `docs/` festgehalten.
