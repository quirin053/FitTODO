# Architektur

Stand: 24.12.2026. Freigegeben mit deinen Änderungen. Feature-IDs verweisen auf [FEATURES.md](FEATURES.md).

**Leitlinien**
- Alle Geräte (mehrere Android-Geräte und Windows) haben über Syncthing denselben Stand. Das gilt ab dem ersten Meilenstein.
- Der Code bleibt schlank: ein Flutter-Paket, ein Schreibweg, wenige Abhängigkeiten.
- Private App. Store-Regeln und Lizenzfragen spielen keine Rolle.

## 1. Begriffe

| Begriff | Bedeutung | Im Code |
|---|---|---|
| Task | Etwas zu Erledigendes, kann Subtasks und Ziele enthalten | `Task` |
| Subtask | Ein Task mit Elternteil, sonst ohne Unterschied | `Task.parentId` |
| Template | Inaktive Vorlage mit Wiederholungsregel | `Task.isTemplate` |
| Instanz | Normaler Task, der aus einem Template entstanden ist | `Task.templateId`, `Task.occurrence` |
| Activity | Etwas Ausführbares wie Laufen, auch ohne Task trackbar | `Activity` |
| Metrik | Messbare Größe wie Zeit oder Distanz | `Metric` |
| Ziel | Zielwert einer Activity in einem Task | `Target` |
| Goal | Zielwert einer Activity ohne Task, mit Zeitraum | folgt mit ACT-07 |
| Eintrag | Eine getrackte Ausführung mit einem oder mehreren Werten | `Entry`, `EntryValue` |
| Sitzung | Laufendes Tracking, wird beim Speichern zum Eintrag | `Session` |
| Verbindung | Fest eingebaute Datenquelle, abschaltbar | `Connector` |

## 2. Datenmodell

Jede synchronisierte Zeile hat `id`, `deleted` und `meta` (Zeitstempel je Feld, siehe Abschnitt 5).

```mermaid
erDiagram
    TASK |o--o{ TASK : "Elternteil von"
    TASK |o--o{ TASK : "Template von"
    TASK_LIST |o--o{ TASK_LIST : "Oberliste von"
    TASK ||--o{ LIST_ENTRY : "liegt in"
    TASK_LIST ||--o{ LIST_ENTRY : ordnet
    TASK ||--o{ TARGET : hat
    ACTIVITY ||--o{ TARGET : "ist Ziel in"
    ACTIVITY ||--|{ ACTIVITY_METRIC : misst
    METRIC ||--o{ ACTIVITY_METRIC : ""
    ACTIVITY |o--o{ ENTRY : "wurde ausgeführt"
    TASK |o--o{ ENTRY : "getrackt aus"
    ENTRY ||--|{ ENTRY_VALUE : enthält
    METRIC ||--o{ ENTRY_VALUE : bemisst

    TASK {
        text title
        text notes "Markdown"
        int priority "0 bis 3"
        text status "open, done, missed, dropped"
        text start "Beginn"
        text plannedStart
        text plannedEnd
        text due
        bool autoComplete
        bool countExternal "fremde Einträge zählen"
        bool isTemplate
        text rrule
        text backlog "replace, keep, stack"
        text occurrence
    }
    LIST_ENTRY {
        real sort
    }
    TARGET {
        real value "Basiseinheit"
    }
    METRIC {
        text dimension "time, distance, mass, ..."
        text unit "Anzeige, z. B. km"
        text aggregation "sum, max"
    }
    ACTIVITY_METRIC {
        text mode "stopwatch, timer"
        text steps "Schnelltasten"
        bool overflow
    }
    ENTRY {
        int startedAt
        int endedAt
        text day
    }
    ENTRY_VALUE {
        int setIndex
        real value "Basiseinheit"
    }
```

Weitere synchronisierte Tabellen: `session` (laufendes Tracking) und `setting`. Nur lokal: `local` (Geräte-ID, Ordnerpfad), `outbox` (noch nicht geschriebene Änderungen), `imported` (gelesene Dateien).

Belohnungen, Goals und Profile kommen als neue Tabellen hinzu, vorhandene Daten bleiben unverändert.

## 3. Regeln für die Daten

**Ableiten statt speichern.** Fortschritt, Dringlichkeit und später Guthaben und Level werden berechnet.

**Welche Einträge für ein Ziel zählen**
- Immer: Einträge, die aus diesem Task getrackt wurden.
- Zusätzlich, wenn `countExternal` an ist: alle Einträge derselben Activity seit Beginn des Tasks, egal ob frei oder aus einem anderen Task getrackt.
- Ist zugleich „stapeln“ gewählt, warnt die App: Ein einziger Eintrag kann dann mehrere gestapelte Instanzen erfüllen.

**Dringlichkeit.** `score = 50 × priorität/3 + 50 × nähe`. Die Nähe steigt in den letzten 14 Tagen vor der Fälligkeit gleichmäßig von 0 auf 1 und bleibt danach bei 1. Ohne Fälligkeit ist sie 0. Der Score färbt die Leiste am rechten Rand von Grün über Gelb nach Rot.

**Einheiten.** Alles metrisch. Gespeichert wird in der Basiseinheit (s, m, g, ml, kJ, Stück), angezeigt und eingegeben in der gewählten Größenordnung.

**Termine**
- Text in Ortszeit: `2026-12-28` oder `2026-12-28T18:00`.
- In Templates auch relativ zum Vorkommen: `+4` oder `+4T18:00`. Beispiel: wöchentlich ab Montag, Beginn `+0`, geplant `+1`, fällig `+4`.
- Der Tageswechsel ist einstellbar.

**Instanzen**
- Die ID wird aus Template und Vorkommen berechnet. Erzeugen zwei Geräte dieselbe Instanz, ist es ein Task.
- **Ersetzen** (Standard): Die neue Instanz kommt, eine noch offene gilt als verpasst.
- **Behalten:** Keine neue, solange eine offen ist. Danach geht es mit dem ersten Vorkommen nach dem Tag des Abschlusses weiter.
- **Stapeln:** Jedes Vorkommen wird angelegt, nach langer Pause höchstens die letzten 30.
- **Ab Erledigung:** Der Abstand zählt ab dem Tag des Abschlusses.
- Von Hand ausgelöste Instanzen ändern den Rhythmus nicht. Übersprungene Vorkommen werden als gelöschte Instanz gespeichert, damit alle Geräte sie kennen.
- Kurze Monate nehmen ihren letzten Tag: „am 31.“ wird im Februar zum 28. oder 29. Das RRULE-Paket ließe den Monat aus, deshalb die eigene Klasse.

**Löschen** setzt nur eine Markierung. Rückgängig schreibt die vorherigen Werte zurück.

## 4. Aufbau

```text
lib/
├─ core/       Reines Dart: Uhr, Einheiten, Termine, Wiederholung, Quick Add
├─ data/       Datenbank, Schreibweg, Sync, Anwendungsfälle
├─ platform/   Benachrichtigungen, Berechtigungen
└─ ui/         Theme, Seiten, Widgets
```

**Ein Schreibweg.** Jede Änderung geht durch `Store.write`. In einer Transaktion werden Zeile, Zeitstempel und Ausgang für den Sync geschrieben. Zurück kommt eine Änderung, die sich rückgängig machen lässt.

| Bereich | Wahl | Alternative |
|---|---|---|
| Flutter | Master-Kanal, `material_ui` | Stable |
| Zustand | Riverpod 3 ohne Codegenerierung | Bloc |
| Datenbank | drift auf SQLite | `sqlite_async` mit eigenem SQL |
| Wiederholung | Eigene Klasse, gespeichert als RRULE-Text | Paket `rrule` |
| Benachrichtigung | flutter_local_notifications | Eigener Kotlin-Code |

## 5. Synchronisation

Syncthing überträgt nur Dateien. Die App sorgt dafür, dass nie zwei Geräte dieselbe Datei schreiben.

```text
<Sync-Ordner>/
└─ <geräte-id>/
   ├─ <zeitstempel>.jsonl
   └─ <zeitstempel>.jsonl
```

**Schreiben.** Kurz nach einer Änderung schreibt das Gerät die neuen Änderungen in eine neue Datei: erst unter temporärem Namen, dann umbenannt. Vorhandene Dateien ändern sich nie. Die letzte Zeile nennt die Anzahl der Zeilen. Fehlt sie, wird die Datei später erneut gelesen.

**Lesen.** Beim Start, beim Zurückkehren in die App und alle 15 Sekunden bei offener App liest das Gerät alle noch unbekannten Dateien der anderen.

**Zusammenführen.** Jedes Feld hat einen Zeitstempel (Hybrid Logical Clock: Uhrzeit, Zähler, Gerät). Der jüngere gewinnt, unabhängig von der Reihenfolge des Einlesens. Unbekannte Tabellen und Felder einer neueren Version halten den Import an, bis das Gerät aktualisiert ist.

**Verdichten.** Hat ein Gerät zu viele Dateien, schreibt es seinen Gesamtstand als neue Datei und löscht danach die eigenen alten. Eine Abstimmung zwischen den Geräten ist nicht nötig, weil der Gesamtstand alle Feld-Zeitstempel enthält. Neue Geräte lesen denselben Weg ein.

| Schwieriger Fall | Lösung |
|---|---|
| Zwei Geräte erzeugen dieselbe Instanz, auf einem ist sie schon abgehakt | Automatische Änderungen tragen den kleinstmöglichen Zeitstempel. Eine echte Eingabe gewinnt immer |
| Beide erledigen offline je einen der letzten zwei Subtasks | Nach dem Import schließt die App den Elternteil |
| Sitzung auf dem Handy gestartet, am PC beendet | Sitzungen werden synchronisiert. Der Eintrag übernimmt die ID der Sitzung, doppeltes Speichern ergibt einen Eintrag |
| Zwei Tasks werden gegenseitig zum Elternteil | Der Kreis wird beim Lesen auf allen Geräten gleich aufgetrennt |

**Android.** Die App greift direkt auf den Ordner zu (Berechtigung „Zugriff auf alle Dateien“). Im Hintergrund liest sie noch nicht mit, das folgt mit SYN-15.

**Backup.** Eine Datei mit dem Gesamtstand im selben Format. Beim Wiederherstellen werden ihre Werte als neue Änderungen geschrieben, damit alle Geräte dem folgen.

## 6. Android

- Eine laufende Sitzung ist ein Startzeitpunkt plus gesammelte Zeit. Es läuft kein Zähler. Android zeigt die Zeit in der Benachrichtigung selbst weiter, das Timer-Ende ist ein exakter Alarm.
- Exakte Alarme laufen über `USE_EXACT_ALARM`, ohne Nachfrage beim Nutzer.
- Geofences (TPL-06) lösen im Hintergrund typischerweise erst nach 2 bis 6 Minuten aus und brauchen Google-Play-Dienste.

## 7. Verbindungen

Health Connect, Garmin und Strava sind fest eingebaut und in den Einstellungen schaltbar. Bis nach Base sind sie **Platzhalter ohne Daten**. Danach wird jede Statistik einzeln eingebunden und von Hand einer Metrik zugeordnet. Zugangswege und offene Punkte stehen in [REFERENCES.md](REFERENCES.md#garmin-und-health-connect).

## 8. Risiken

| Risiko | Gegenmaßnahme |
|---|---|
| Hersteller bremst Alarme oder Benachrichtigungen | Auf deinen Geräten prüfen, Hinweis zur Akkuoptimierung (PLT-04) |
| Geräte mit falsch gehender Uhr | Die Uhr läuft nie hinter bereits Gesehenem zurück |
| Unterschiedliche App-Versionen | Neue Felder nur ergänzen, nie umdeuten |
| Master-Kanal bricht etwas | Funktionierende Flutter-Revision in AGENTS.md festhalten |
| Syncthing auf Android ist ein Fork mit neuem Betreuer | Das Format hängt nicht an Syncthing, jeder Ordnerabgleich genügt |
