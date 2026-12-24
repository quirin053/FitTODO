# Architektur

Stand: 24.12.2026. **Entwurf, wartet auf Freigabe.** Feature-IDs verweisen auf [FEATURES.md](FEATURES.md), Belege und Links stehen in [REFERENCES.md](REFERENCES.md#technische-quellen-zu-den-risiken).

## 1. Begriffe und Änderungen am Domänenmodell

### Begriffe

| Begriff | Bedeutung | Im Code |
|---|---|---|
| Task | Etwas zu Erledigendes. Kann Subtasks und Elemente enthalten | `Task` |
| Subtask | Ein Task mit gesetztem Elternteil, sonst ohne Unterschied | `Task.parentId` |
| Template | Inaktiver Task, der als Vorlage dient | `Task.role = template` |
| Instanz | Normaler Task, der aus einem Template entstanden ist | `Task.templateId` |
| Vorkommen | Der Zeitpunkt oder das Ereignis, zu dem eine Instanz gehört | `Task.occurrenceKey` |
| Element | Baustein innerhalb eines Tasks, z. B. ein Task-Ziel | `TaskElement` |
| Activity | Etwas Ausführbares wie Laufen, auch ohne Task trackbar | `Activity` |
| Metrik | Messbare Größe wie Zeit, Distanz, Wiederholungen | `Metric` |
| Eintrag | Eine getrackte Ausführung mit einem oder mehreren Werten | `TrackingEntry` |
| Sitzung | Gerade laufendes Tracking, wird beim Stoppen zum Eintrag | `RunningSession` |
| Task-Ziel | Zielwert einer Activity innerhalb eines Tasks | `ActivityTarget` |
| Goal | Zielwert einer Activity ohne Task, mit Zeitraum | `Goal` |
| Provider | Quelle für Messwerte, z. B. manuell oder Health Connect | `MetricProvider` |

### Vorgeschlagene Änderungen an deinem Entwurf

Diese Punkte weichen von deinen Notizen ab oder füllen Lücken. Sie gelten erst mit deiner Freigabe.

| Nr. | Dein Entwurf | Problem | Vorschlag |
|---|---|---|---|
| 1 | Ein Task ist einmalig **oder** ein Template | Was beim Auslösen entsteht, fehlt | Dritter Begriff **Instanz**: ein normaler, einmaliger Task mit Verweis auf sein Template |
| 2 | Eine Metrik **hat** einen Provider | Getippte und importierte Kilometer wären zwei Metriken, die sich nicht summieren lassen | Der Provider hängt an der **Verknüpfung** von Activity und Metrik und an jedem Wert |
| 3 | Provider liefern nur Metriken, keine Activities | Eine Uhr liefert Trainings: eine Art mit mehreren Werten. Ohne die Art ist unklar, ob 10 km zu Laufen oder Radfahren gehören | Es bleibt dabei, dass Provider keine Activities anlegen. Sie liefern aber die Trainingsart mit, und **Zuordnungsregeln** wählen die Activity |
| 4 | Der Tracking-Typ bestimmt Erfassung **und** Belohnung | Stoppuhr und Timer messen beide Zeit und sollten gleich viel bringen | Trennung in **Größe** (Zeit, Distanz) und **Bedienart** (Timer, +10). Belohnungen hängen an Metrik und Einheit |
| 5 | Goal = Zielwert ohne Task | „50 km“ ist ohne Zeitraum nicht auswertbar | Goals haben einen Zeitraum: Tag, Woche, Monat oder insgesamt |
| 6 | Nicht festgelegt | Zählt ein Lauf für drei gestapelte Lauf-Tasks, ist das Nachholen wertlos | Ein Eintrag zählt für **höchstens einen Task**, aber für **alle passenden Goals** |
| 7 | Geplanter Start, geplantes Ende, Fälligkeit | Dein Beispiel nennt zusätzlich „Beginn Montag“, das ist keiner der drei | Viertes Feld **Beginn**: ab dann gilt der Task als aktiv |
| 8 | „Immer nur eine aktive Instanz“ | Offen, was mit der alten geschieht | Drei Regeln: **ersetzen** (alte gilt als verpasst), **behalten** (keine neue, solange eine offen ist), **stapeln** |
| 9 | Zeittracker für Tasks **und** Activities | Zwei Zeiterfassungen würden Zeit doppelt zählen | Ein gemeinsamer Eintrag mit optionaler Activity und optionalem Task |
| 10 | Nur Skills sind teilbar | Getrennte Währungen und Activities je Profil führen zu Doppelungen | Dieselbe Freigabe-Technik für Skills, Währungen und Activities |
| 11 | Activities haben Metriken | „Küche putzen“ hat keine natürliche Messgröße | Standard ist die Metrik **Anzahl** mit einem „Erledigt“-Knopf |

**Weitere Festlegungen**
- Ein Template umfasst den ganzen Baum. Subtasks darin haben keinen eigenen Auslöser.
- Eine Liste ist für Subtasks optional. Ohne eigene Liste gilt die des Elternteils. „Nicht zugeordnet“ zeigt Tasks ohne eigene und ohne geerbte Liste.
- Tasks können technisch von Anfang an in mehreren Listen liegen. Die Bedienung dafür folgt mit LST-03.

## 2. Datenmodell

Alle synchronisierten Entitäten tragen zusätzlich `id`, `createdAt` und `deletedAt`. Entitäten eines Bereichs tragen `profileId`.

### Tasks, Listen und Auslöser

```mermaid
erDiagram
    PROFILE ||--o{ TASK : enthaelt
    PROFILE ||--o{ TASK_LIST : enthaelt
    TASK |o--o{ TASK : "Elternteil von"
    TASK |o--o{ TASK : "Template von"
    TASK_LIST |o--o{ TASK_LIST : "Oberliste von"
    TASK ||--o{ TASK_LIST_ENTRY : "liegt in"
    TASK_LIST ||--o{ TASK_LIST_ENTRY : ordnet
    TASK ||--o{ TASK_ELEMENT : besteht_aus
    TASK ||--o{ REMINDER : erinnert
    TASK ||--o| TEMPLATE_RULE : "regelt Instanzen"
    TASK ||--o{ TRIGGER : "wird ausgeloest durch"
    TRIGGER ||--o{ TRIGGER_EVENT : protokolliert
    PLACE |o--o{ TRIGGER : verortet

    TASK {
        text id PK
        text profileId FK
        text parentId FK
        text role "regular, template"
        text templateId FK
        text occurrenceKey
        text title
        text notes "Markdown"
        text status "open, done, dropped"
        int priority
        text startsOn "Beginn"
        text plannedStart
        text plannedEnd
        text due
        bool autoComplete
        text sortKey
    }
    TASK_LIST_ENTRY {
        text taskId FK
        text listId FK
        text sortKey
        bool isPrimary
    }
    TASK_ELEMENT {
        text id PK
        text taskId FK
        text type "z. B. core.activity_target"
        text refId "z. B. Activity"
        text payload "JSON"
        int schemaVersion
    }
    TEMPLATE_RULE {
        text taskId FK
        text recurrence "RRULE"
        text anchor "calendar, completion"
        text backlog "replace, keep, stack"
        int stackLimit
        text dateOffsets "JSON"
        text pausedUntil
    }
```

### Activities, Tracking und Goals

`TASK` und `TASK_ELEMENT` sind die Tabellen aus dem ersten Diagramm.

```mermaid
erDiagram
    PROFILE ||--o{ ACTIVITY : enthaelt
    PROFILE ||--o{ PROFILE_LINK : "sieht geteilte"
    ACTIVITY ||--|{ ACTIVITY_METRIC : misst
    METRIC ||--o{ ACTIVITY_METRIC : "wird gemessen in"
    ACTIVITY_METRIC ||--o{ METRIC_BINDING : "bezieht Werte aus"
    ACTIVITY |o--o{ TASK_ELEMENT : "ist Ziel in"
    ACTIVITY ||--o{ GOAL : hat
    METRIC ||--o{ GOAL : bemisst
    ACTIVITY |o--o{ TRACKING_ENTRY : "wurde ausgefuehrt"
    TASK |o--o{ TRACKING_ENTRY : "bekommt gutgeschrieben"
    TRACKING_ENTRY ||--|{ ENTRY_VALUE : enthaelt
    METRIC ||--o{ ENTRY_VALUE : bemisst

    ACTIVITY_METRIC {
        text activityId FK
        text metricId FK
        text controls "JSON, Modus und Tasten"
        text sortKey
    }
    METRIC {
        text id PK
        text dimension "duration, distance, count, mass"
        text displayUnit
        text aggregation "sum, max, last, avg"
    }
    METRIC_BINDING {
        text id PK
        text activityId FK
        text metricId FK
        text providerId
        text filter "z. B. Trainingsart"
    }
    TRACKING_ENTRY {
        text id PK
        text activityId FK
        text taskId FK
        int startedAt "UTC"
        int endedAt "UTC"
        int utcOffset
        text localDay
        text source
        text externalId
    }
    ENTRY_VALUE {
        text entryId FK
        text metricId FK
        int setIndex
        real value "Basiseinheit"
    }
    GOAL {
        text id PK
        real target
        text period "day, week, month, total"
    }
```

### Belohnungen

```mermaid
erDiagram
    PAYOUT_RULE }o--o| CURRENCY : zahlt
    PAYOUT_RULE }o--o| SKILL : steigert
    PAYOUT_RULE |o--o{ LEDGER_ENTRY : verursacht
    CURRENCY |o--o{ LEDGER_ENTRY : bucht
    SKILL |o--o{ LEDGER_ENTRY : bucht
    REWARD ||--|{ REWARD_PRICE : kostet
    CURRENCY ||--o{ REWARD_PRICE : in
    REWARD ||--o{ PURCHASE : "wurde gekauft"
    PURCHASE |o--|{ LEDGER_ENTRY : belastet
    PURCHASE ||--o{ REDEMPTION : "wird eingeloest"

    PAYOUT_RULE {
        text id PK
        text ownerType "task, activity"
        text ownerId
        text metricId "leer bei Tasks"
        real rate
        real perAmount
        real exponent
    }
    LEDGER_ENTRY {
        text id PK "aus Ursache und Regel berechnet"
        text causeType "task, entry, purchase"
        text causeId
        int amount
        bool voided
    }
    REWARD {
        text id PK
        text title
        text priceMode "factor, fixed"
        real priceStep
        int stock "leer = unbegrenzt"
    }
    PURCHASE {
        text id PK
        text rewardId FK
        int quantity
        int purchasedAt
    }
```

Eine Buchung stammt entweder aus einer Ertragsregel oder aus einem Kauf. Ertragsregeln gehören zu einem Task oder einer Activity.

Weitere Tabellen: `running_session` (nur auf diesem Gerät), `op` und `device` (Synchronisation), Einstellungen.

## 3. Regeln für die Daten

**Ableiten statt speichern.** Zielfortschritt, Guthaben, Level, Inventar, aktueller Reward-Preis und „verpasst“ werden berechnet. So bleiben sie nach Korrekturen, Rückgängig und Sync richtig. Wo es zu langsam wird, kommt ein Zwischenspeicher hinzu, den man jederzeit löschen darf.

**Einträge zuordnen.** Wer aus einem Task heraus trackt, schreibt den Eintrag diesem Task gut. Freie und importierte Einträge gehen ab ACT-09 an den ältesten passenden offenen Task, sofern eingestellt.

**Einheiten.** Gespeichert wird in Basiseinheiten: Sekunden, Meter, Stück, Kilogramm. Umgerechnet wird nur bei Ein- und Ausgabe.

**Termine.**
- Jedes Terminfeld ist ein Tag **oder** ein Tag mit Uhrzeit in Ortszeit. 7 Uhr bleibt auch auf Reisen 7 Uhr.
- Tatsächliche Zeitpunkte (Einträge) stehen in UTC, dazu Zeitversatz und zugehöriger Tag.
- Relative Termine sind ein Versatz zum Vorkommen. Dein Beispiel: Vorkommen Montag, Beginn +0, geplant +1, fällig +4 Tage.

**Instanzen.**
- Die ID einer Instanz wird aus Template und Vorkommen berechnet. Erzeugen zwei Geräte dieselbe Instanz, ist es ein Task und kein Duplikat.
- Fehlende Instanzen werden beim App-Start, beim Tageswechsel und durch Alarme erzeugt. Alle drei nutzen dieselbe Funktion und dürfen beliebig oft laufen.
- „Verpasst“ heißt: Regel „ersetzen“, noch offen und eine neuere Instanz existiert.

**Belohnungen.**
- Ertrag = `abrunden(rate × (wert / einheit) ^ exponent)`. Beispiel mit 10 Münzen pro km und Exponent 1,2: 5 km bringen 68, 10 km bringen 158. Exponent 1 ist linear.
- Preis = `runden(grundpreis × faktor ^ käufe)`. Beispiel 100 mit Faktor 1,1: 100, 110, 121, 133.
- Pro Ursache und Regel gibt es genau eine Buchung. Wird ein Task wieder geöffnet, wird sie ungültig gesetzt. Guthaben darf dadurch negativ werden, Käufe sind dann gesperrt.
- Geänderte Regeln gelten nur für neue Buchungen.

**Löschen.** Gelöschtes wird markiert, nicht entfernt. Activities mit Einträgen werden archiviert.

## 4. Schichten

```mermaid
flowchart TD
    UI["UI: Widgets"] --> State["Zustand: Riverpod"]
    State --> UseCases["Anwendungsfälle"]
    Background["Hintergrund: Alarm, Geofence, Teilen, Widget"] --> UseCases
    UseCases --> Domain["Domäne: Regeln, reines Dart"]
    UseCases --> Ports["Schnittstellen"]
    Data["Daten: drift, Änderungsprotokoll"] -. erfüllt .-> Ports
    Platform["Plattform: Alarme, Orte, Health Connect"] -. erfüllt .-> Ports
    Data -- "Streams" --> State
```

**Ein Schreibweg.** Jede Änderung läuft über einen Anwendungsfall und endet in `apply(ChangeSet)`. Dort werden in **einer** Transaktion die Zeilen geändert und das Protokoll geschrieben. Das gilt auch für Hintergrundcode und Import.

**Abgleich statt Einzelbefehle.** Alarme und Geofences werden nie einzeln „mitgepflegt“. Ein Abgleich berechnet aus der Datenbank, was beim System angemeldet sein soll, und korrigiert die Unterschiede. Das repariert auch den Zustand nach einem Neustart.

## 5. Projektstruktur

```text
FitTODO/
├─ AGENTS.md
├─ docs/
├─ pubspec.yaml              Workspace
├─ tool/check.dart           Format, Analyse, Tests in einem Befehl
├─ packages/core/            Reines Dart, kein Flutter
│  ├─ lib/src/task/          Tasks, Baumregeln, automatischer Abschluss
│  ├─ lib/src/schedule/      Termine, Wiederholung, Instanzen
│  ├─ lib/src/list/
│  ├─ lib/src/activity/      Activities, Metriken, Goals
│  ├─ lib/src/tracking/      Sitzungen, Einträge
│  ├─ lib/src/reward/        Buchungen, Level, Preise
│  ├─ lib/src/profile/
│  ├─ lib/src/quickadd/      Kurzsyntax
│  ├─ lib/src/extension/     Register, Pakete
│  └─ lib/src/sync/          Uhr, Protokoll, Zusammenführen
└─ app/                      Flutter-App
   ├─ lib/bootstrap/
   ├─ lib/data/              drift-Tabellen, Migrationen, Repositories
   ├─ lib/platform/          Alarme, Benachrichtigungen, Orte, Teilen
   ├─ lib/design/            Theme, gemeinsame Widgets
   ├─ lib/features/<name>/   ui/ und state/ je Bereich
   ├─ android/
   └─ integration_test/
```

Die Paketgrenze erzwingt, dass Regeln nichts von Flutter, Datenbank oder Android wissen. Sie sind dadurch schnell und ohne Gerät testbar.

## 6. Technologieentscheidungen

Paketstände geprüft am 24.12.2026 auf pub.dev.

| Bereich | Wahl | Warum | Alternative |
|---|---|---|---|
| Flutter | Stable 3.50.x mit `material_ui` | Seit 3.50 der Standard für neue Projekte. Installiert ist bei dir der Master-Kanal, der ist für ein langes Projekt zu unruhig | Bisheriges `flutter/material.dart`, veraltet, aber breiter unterstützt |
| Zustand | Riverpod 3 (3.5.0) | Datenbank-Streams lassen sich direkt verbinden, gut testbar ohne Widgets | Bloc 9: strenger, mehr Schreibarbeit |
| Datenbank | drift auf SQLite (2.36.0) | Beziehungen, Bäume, Transaktionen, beobachtbare Abfragen und geprüfte Migrationen | `sqlite_async` mit eigenem SQL: schlanker, weniger Prüfung |
| Architektur | Domänenpaket plus App nach Features | Regeln und Oberfläche wachsen getrennt | Ein Paket nach Schichten: einfacher, Grenzen nur per Absprache |
| Navigation | go_router (18.2.1) | Deep Links aus Benachrichtigung und Widget | Navigator direkt |
| Datenklassen | freezed (4.0.3) | Unveränderliche Objekte mit Vergleich | Handgeschriebene Klassen |
| Wiederholung | RRULE-Format, Paket `rrule` (0.2.18) | Verbreiteter Standard, deckt n-ten Wochentag und Monatsende ab | Eigene Regeln |
| IDs | UUIDv7, für berechnete IDs UUIDv5 | Ohne Absprache zwischen Geräten eindeutig | ULID |
| Benachrichtigung | flutter_local_notifications (23.2.0) | Exakte Alarme, Aktionen, laufende Zeitanzeige | Eigener Kotlin-Code |
| Geofence | native_geofence (1.5.1) | Nutzt die Google-Schnittstelle, meldet nach Neustart neu an. Noch wenig verbreitet, daher hinter eigener Schnittstelle | Eigener Kotlin-Code über pigeon |
| Gesundheitsdaten | health (14.0.0) | Zugang zu Health Connect | Eigener Kotlin-Code |
| Markdown | Text als Quelle, Anzeige mit flutter_markdown_plus (1.1.0) | Kein Umwandeln, kein Datenverlust. Für INP-08 eigene Formatierung im Textfeld | flutter_quill: fertiger Editor, aber eigenes Format mit verlustbehafteter Umwandlung |

**Mindestversion Android 9 (API 28).** Health Connect ist erst ab dort nutzbar, und ältere Geräte brächten viel Sonderbehandlung.

## 7. Erweiterungen

**Was möglich ist.** Flutter übersetzt eine Android-App vorab in Maschinencode. Neuer Dart-Code lässt sich zur Laufzeit nicht offiziell nachladen. „Deferred Components“ sind nur ausgelagerte Teile **derselben** App. Google Play verbietet außerdem ausführbaren Code von außerhalb des Stores. Skripte in einem Interpreter sind mit Einschränkungen erlaubt.

| Ansatz | Kann | Kann nicht | Entscheidung |
|---|---|---|---|
| Module zur Kompilierzeit | Alles, mit eigener UI und Android-Zugriff | Ohne neuen Build erweitern | **Stufe 1, ab Base** (PLG-01) |
| Deklarative Pakete (JSON) | Metriken, Activities, Templates, Fensteraufbau, Ertragsregeln | Neue Logik oder neue Geräteanbindungen | **Stufe 2, geplant** (PLG-03) |
| Skriptsprache | Eigene Rechenregeln und Bedingungen | Neue Oberfläche ohne zusätzliche Technik. Braucht Schutz und Pflege | **Stufe 3, optional** (PLG-04) |

**Stufe 1: Register.** Ein Modul meldet an, was es mitbringt: Elementtypen, Größen, Bedienarten, Auslöser, Provider, Kurzsyntax. Die eingebauten Typen nutzen denselben Weg, damit das Register nicht nur Theorie ist.

**Elementtypen.** Ein Element speichert `type`, `payload` und `schemaVersion`. Der Typ liefert dazu Prüfung, Fortschritt, Anzeige und Umwandlung alter Versionen. **Unbekannte Typen bleiben unverändert gespeichert** und erscheinen als nicht bearbeitbarer Platzhalter. Das schützt Daten, wenn ein Gerät eine ältere Version hat.

**Stufe 2: Pakete.** Beispiel für ein Paket, das nur Daten enthält:

```json
{
  "format": 1,
  "id": "example.climbing",
  "metrics": [
    { "id": "routes", "name": "Routen", "dimension": "count", "aggregation": "sum" }
  ],
  "activities": [
    {
      "id": "bouldering",
      "name": "Bouldern",
      "metrics": [
        { "ref": "core.duration", "mode": "stopwatch" },
        { "ref": "routes", "steps": [1, 5] }
      ]
    }
  ]
}
```

Pakete werden beim Einlesen gegen ein Schema geprüft. Der Import zeigt vorher, was angelegt wird.

## 8. Android

### Zeiterfassung

Eine laufende Sitzung ist ein gespeicherter Startzeitpunkt plus bereits gesammelte Zeit. Es läuft kein Zähler. Android zeigt die Zeit in der Benachrichtigung selbst weiter an, und das Timer-Ende ist ein exakter Alarm. Das Beenden der App durch das System ändert deshalb nichts am Ergebnis.

Ob dafür ganz ohne Vordergrunddienst alles zuverlässig läuft, sagt die Doku nicht ausdrücklich. Das ist meine Schlussfolgerung und wird in **Versuch S1** geprüft. Ausweichlösung ist ein Vordergrunddienst vom Typ `specialUse`, der bei Google Play begründet werden muss.

Seit Android 14 lassen sich solche Benachrichtigungen wegwischen. Die Sitzung läuft trotzdem weiter und bleibt in der App sichtbar.

### Berechtigungen

Gefragt wird erst, wenn ein Feature sie braucht.

| Berechtigung | Für | Ohne sie |
|---|---|---|
| Benachrichtigungen | Timer, Erinnerungen | Anzeige nur in der App |
| Exakte Alarme (`SCHEDULE_EXACT_ALARM`) | Timer-Ende, Erinnerungen | Ungenauer Alarm mit Hinweis. Ab Android 14 standardmäßig verweigert |
| Standort genau und „immer“ | Geofence | Auslöser inaktiv, manuell weiter möglich. „Immer“ nur über die Systemeinstellungen |
| Health Connect, je Datentyp | Import | Manuelle Eingabe |
| Health Connect im Hintergrund, ältere Daten | Automatischer Import, mehr als 30 Tage | Import beim Öffnen der App, letzte 30 Tage |

`USE_EXACT_ALARM` würde ohne Nachfrage gelten. Google Play erlaubt es aber nur Weckern, Timern und Kalendern. Ob FitTODO darunter fällt, ist unsicher, deshalb planen wir ohne.

### Geofence

- Höchstens 100 Orte pro App, Radius mindestens 100 bis 150 m.
- Auslösung im Hintergrund meist nach 2 bis 3 Minuten, bei ruhendem Gerät bis etwa 6. „Beim Betreten“ ist nie sofort.
- Braucht Google-Play-Dienste und meist eingeschaltetes WLAN.
- Verschwindet nach Neustart oder dem Löschen von Daten und wird durch den Abgleich neu angemeldet.
- Bei Verbreitung über Google Play kommen Formular, Video, Hinweisdialog und Datenschutzerklärung hinzu. Standort im Hintergrund darf dort nur mit einem Kernfeature begründet werden.

## 9. Synchronisation

Kommt mit M10. Vorbereitet wird sie ab M0, weil sich das Protokoll nur mit großem Aufwand nachrüsten lässt.

**Grundsatz.** Nie die SQLite-Datei synchronisieren und nie zwei Geräte in dieselbe Datei schreiben lassen. Jedes Gerät schreibt nur eigene Dateien, Syncthing überträgt sie.

```text
FitTODO-Sync/
└─ devices/<deviceId>/
   ├─ manifest.json          Name, Formatversion, bestätigte Stände
   ├─ ops/000001.jsonl       Unveränderlich, mit Prüfsumme am Ende
   ├─ ops/000002.jsonl
   └─ snapshots/000120.json  Verdichteter Stand
```

**Regeln**
- Jede Änderung trägt eine Hybrid Logical Clock: Uhrzeit plus Zähler, damit falsch gehende Uhren die Reihenfolge nicht zerstören.
- Zusammengeführt wird **pro Feld**, die jüngere Änderung gewinnt. Einträge, Käufe und Buchungen sind eigene Datensätze und gehen dadurch nie verloren.
- Dateien sind unveränderlich. Ohne gültige Prüfsumme werden sie übersprungen und später erneut gelesen. Temporäre Dateien und Konfliktkopien von Syncthing werden ignoriert.
- Verdichtet wird erst, wenn alle bekannten Geräte den Stand bestätigt haben.
- Nach dem Einspielen eines Backups bekommt das Gerät eine neue `deviceId`.
- Eingespielte Änderungen lösen keine Benachrichtigungen aus.

**Schwierige Fälle**

| Fall | Lösung |
|---|---|
| Beide Geräte erzeugen dieselbe Instanz, auf einem wurde sie schon abgehakt | Automatisch erzeugte Felder tragen den Zeitstempel des Vorkommens. Eine echte Eingabe ist immer jünger und gewinnt |
| Jedes Gerät erledigt offline einen der letzten zwei Subtasks | Nach dem Einspielen prüft der Abgleich betroffene Eltern-Tasks und schließt sie |
| Beide Geräte schließen denselben Task | Die Buchung hat eine berechnete ID, es gibt nur eine Belohnung |
| Zwei Tasks werden gegenseitig zum Elternteil | Der Kreis wird beim Lesen auf allen Geräten nach derselben Regel aufgetrennt |
| Beide Geräte kaufen offline, das Guthaben reicht nur einmal | Beide Käufe bleiben, das Guthaben wird negativ |

**Abweichungen von der Analyse im Prototyp:** Dort wird eine Monatsdatei pro Gerät fortgeschrieben, und Guthaben sind Differenzwerte. Unveränderliche Dateien sind sicherer, weil Syncthing nie eine halb geschriebene Fassung überträgt. Einzelne Buchungen sind nachvollziehbar und umkehrbar.

**Ordnerzugriff.** Über Androids Ordnerauswahl (SAF). Der oberste Speicherordner und „Download“ selbst sind gesperrt, ein Unterordner ist nötig. Voller Dateizugriff ist bei Google Play praktisch nur Dateimanagern erlaubt.

**Nicht synchronisiert:** laufende Sitzungen, Zugangsschlüssel, angemeldete Alarme und Geofences.

**Syncthing auf Android.** Die offizielle App ist eingestellt. Der Fork wird gepflegt, hatte aber einen Wechsel der Betreuer. Unser Format hängt deshalb nicht an Syncthing. Jedes Werkzeug, das einen Ordner abgleicht, funktioniert.

## 10. Garmin und Health Connect

| | Health Connect | Garmin Personal API | Garmin Starter/Enterprise |
|---|---|---|---|
| Zugang | Freigabe durch dich am Gerät | Selbst erzeugter Schlüssel, ohne Prüfung | Antrag als Organisation |
| Server nötig | Nein | Nein | Ja, Daten kommen per Push |
| Wessen Daten | Deine | Nur deine | Alle Nutzer |
| Aufwand für dich | Einmal in Garmin Connect einschalten | Schlüssel läuft nach spätestens einem Jahr ab | Betrieb und Vertrag |
| Distanz, Zeit, Puls, Schritte | Ja | Ja | Ja |
| Wiederholungen je Übung | **Unklar**, nicht auf der veröffentlichten Liste | Ja, laut Garmin-Forum als Summen | Nicht geprüft |
| Andere Uhren | Ja | Nein | Nein |

**Entscheidung:** Health Connect zuerst (INT-02). Die Personal API bleibt optional (INT-04), falls Versuch S3 zeigt, dass dort Wiederholungen fehlen. Das Firmenprogramm scheidet aus.

**Unsicher:** Die Liste der Garmin-Daten stammt aus Presseberichten von Mitte 2025. Garmins eigene Hilfeseite war für mich nicht abrufbar.

## 11. Risiken

| Risiko | Folge | Gegenmaßnahme |
|---|---|---|
| Exakte Alarme verweigert oder vom Hersteller gebremst | Timer und Erinnerungen kommen zu spät | S1 auf deinem Gerät, Statusseite, klarer Hinweis (PLT-02, PLT-04, PLT-09) |
| Geofence unzuverlässig | Auslöser fehlt oder kommt spät | S4 vor M11, manuelles Auslösen immer möglich, Protokoll (TPL-14) |
| Pakete unterstützen `material_ui` noch nicht | Darstellungsfehler, Typkonflikte | S5 in M0. Notfalls bisheriges Material, solange es unterstützt wird |
| Syncthing-Ordner über SAF langsam oder nicht lesbar | Sync unbrauchbar | S2 vor M10 |
| Garmin schreibt weniger als erwartet | Fehlende Wiederholungen | S3 vor M13, sonst INT-04 |
| Kleine Pakete werden aufgegeben | Umbau nötig | Jedes Plattform-Paket hinter eigener Schnittstelle |
| Kurzsyntax erkennt Falsches | Verfälschte Titel | Hervorhebung, Abwahl per Tipp, umfangreiche Testfälle |
| Wiederholung, Zeitumstellung, Tageswechsel | Fehlende oder doppelte Instanzen | Reines Dart mit einstellbarer Uhr und Tabellentests |
| Umfang wächst | Keine nutzbare Version | Base ist fest, jeder Meilenstein ist für sich lauffähig |
| Entwicklerverifizierung ab 2027 | Installation außerhalb des Stores wird umständlicher | Kostenloses Konto für wenige Geräte oder Installation per ADB |

## 12. Versuche vor der Umsetzung

Kleine Wegwerf-Prototypen auf einem echten Gerät. Das Ergebnis wird hier eingetragen.

| Nr. | Frage | Bis | Ergebnis |
|---|---|---|---|
| S1 | Bleiben Zeitanzeige und Timer-Ende ohne Vordergrunddienst zuverlässig, auch bei gesperrtem Gerät über eine Stunde? | M0 | offen |
| S2 | Liest und schreibt die App einen Syncthing-Ordner über SAF zuverlässig und schnell genug? | M10 | offen |
| S3 | Welche Werte schreibt deine Garmin-Uhr in Health Connect, insbesondere Sätze und Wiederholungen? | M13 | offen |
| S4 | Löst ein Geofence bei beendeter App aus, und kann der Hintergrundcode sicher in die Datenbank schreiben? | M11 | offen |
| S5 | Laufen alle vorgesehenen UI-Pakete mit `material_ui`? | M0 | offen |
