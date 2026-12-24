# AGENTS.md

Anweisungen für Coding-Agenten in diesem Repo.

## Stand

**Phase 1 (Planung).** Es gibt noch keinen App-Code. Lege kein Flutter-Projekt an und schreibe keinen Code, bevor der Nutzer die Feature-Liste ausdrücklich freigegeben hat. Danach beginnt M0 aus der Roadmap, und dieser Abschnitt wird angepasst.

## Ziel

FitTODO ist eine Offline-First-App für Android: Tasks, Activity-Tracking und Belohnungen für Power-User. Mächtigkeit und Konfigurierbarkeit gehen vor Einfachheit für Einsteiger. Häufige Aktionen müssen trotzdem schnell gehen.

## Dokumente

| Datei | Wann lesen |
|---|---|
| [docs/ROADMAP.md](docs/ROADMAP.md) | Immer zuerst: aktueller Meilenstein und Abnahmekriterien |
| [docs/FEATURES.md](docs/FEATURES.md) | Vor jedem Feature: Umfang, Rang, Abhängigkeiten |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Vor Änderungen an Daten, Schichten, Android oder Sync |
| [docs/REFERENCES.md](docs/REFERENCES.md) | Vor Übernahme von Ideen: Lizenzen und Verworfenes |

## Begriffe

Im Code Englisch, in der App Deutsch. Vollständige Liste in ARCHITECTURE.md, Abschnitt 1.

- **Task**, **Subtask** (Task mit Elternteil), **Template** (inaktive Vorlage), **Instanz** (aus Template entstanden)
- **Activity** (Ausführbares), **Metrik** (Größe), **Eintrag** (getrackte Ausführung), **Sitzung** (läuft gerade)
- **Task-Ziel** (Zielwert im Task), **Goal** (Zielwert ohne Task, mit Zeitraum)

## Architekturregeln

1. `packages/core` ist reines Dart: kein Flutter, keine Datenbank, keine Plattform-Pakete.
2. Jede Änderung läuft über einen Anwendungsfall und `apply(ChangeSet)`. Zeilen und Änderungsprotokoll landen in einer Transaktion. Kein direktes Schreiben aus UI oder Hintergrundcode.
3. Fortschritt, Guthaben, Level, Inventar und „verpasst“ werden berechnet, nie als eigener Wert gepflegt.
4. Laufende Zeit wird aus Zeitstempeln berechnet, nie hochgezählt.
5. Nutzerdaten werden nie stillschweigend verworfen, ersetzt oder gekürzt. Bei Lesefehlern abbrechen und melden. Unbekannte Elementtypen bleiben unverändert erhalten.
6. Eingespielte Sync-Änderungen lösen keine Benachrichtigungen aus. Buchungen und Instanzen haben berechnete IDs, damit nichts doppelt entsteht.
7. Alarme und Geofences setzt nur der Abgleich, nie ein Feature direkt.
8. Android-Pakete stehen hinter einer Schnittstelle in `app/lib/platform/`.
9. Neue Elementtypen, Metriken, Auslöser und Provider kommen über das Register, nicht über Sonderfälle in der UI.

## Code

- Format und Analyse ohne Warnungen. Regeln nicht per `ignore` umgehen, außer mit Begründung in derselben Zeile.
- Bezeichner und Kommentare auf Englisch. Kommentare erklären das Warum.
- Sichtbare Texte nur über die Übersetzungsdateien.
- Uhrzeit nur über die injizierte Uhr, nie `DateTime.now()` in Regeln.
- Werte in Basiseinheiten speichern: Sekunden, Meter, Stück, Kilogramm.
- Jede Geste braucht einen sichtbaren zweiten Weg.
- Generierte Dateien nicht von Hand ändern.
- Neue Abhängigkeit nur mit Begründung. Erlaubt sind MIT, BSD und Apache-2.0, alles andere vorher fragen.
- Kein Code aus dem Prototyp kopieren.

## Tests

- Regeln in `packages/core`: Unit-Tests, bei Terminen, Kurzsyntax und Belohnungen als Tabellentests mit Randfällen.
- Datenbank: Test je Migration, mit Daten der Vorgängerversion.
- UI: Widget-Tests für die Hauptwege eines Features.
- Alarme, Geofence, Hintergrund: auf echtem Gerät prüfen und im Ergebnis nennen, was geprüft wurde und was nicht.
- Fehlerbehebung beginnt mit einem Test, der den Fehler zeigt.

## Befehle

Gelten ab M0. Vorher gibt es nichts auszuführen.

```powershell
flutter pub get                    # im Hauptordner
dart run tool/check.dart           # Format, Analyse, alle Tests
```

```powershell
# im Ordner app/
dart run build_runner build        # nach Änderungen an Tabellen oder Datenklassen
flutter run                        # auf angeschlossenem Gerät
flutter build apk --release
```

Flutter Stable 3.50.x verwenden, nicht den Master-Kanal.

## Git

- Nur committen oder pushen, wenn der Nutzer darum bittet.
- Ein Commit pro abgeschlossener Änderung, Format `feat(tracking): add overflow timer (TRK-04)`.
- Typen: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`. Feature-ID nennen, wenn es eine gibt.
- Keine Schlüssel, Backups oder echten Nutzerdaten einchecken.

## Definition of Done

- [ ] Verhalten entspricht Feature-Liste und Abnahmekriterien.
- [ ] `dart run tool/check.dart` ist grün.
- [ ] Neue Regeln und behobene Fehler sind getestet.
- [ ] Datenbankänderung hat Migration und Migrationstest.
- [ ] Hell, Dunkel und große Schrift geprüft.
- [ ] App startet, bestehende Daten bleiben erhalten.
- [ ] Betroffene Dokumente sind aktualisiert. Abweichungen vom Plan sind benannt, nicht stillschweigend umgesetzt.
