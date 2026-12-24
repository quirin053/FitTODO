# Referenzen

Stand: 24.12.2026. Dieses Dokument hält fest, was wir aus den Vorbildern lernen, was wir übernehmen oder verwerfen und welche Lizenzfolgen das hat. Feature-IDs verweisen auf [FEATURES.md](FEATURES.md).

## Was ich lesen konnte

| Quelle | Grundlage | Lücken |
|---|---|---|
| Prototyp `Todo_test` | Vollständiger Quellcode, Commit `f313d33` | App nicht gestartet, Gestaltung nur aus dem Code beurteilt |
| Super Productivity | Quellcode und Doku, Version 20.4.0, Commit `5a871a8` vom 24.12.2026 | App nicht gestartet |
| LifeRPG | Deine 10 Screenshots, dazu der Store-Text über [APKPure](https://apkpure.net/liferpg/com.jayvant.liferpgmissions) | Play-Store-Seite liefert 404. Karte, Statistik, Profil, Shop und Hilfe sind auf den Screenshots nur als Menüpunkt zu sehen |
| Microsoft To Do | [Hilfeseiten](https://support.microsoft.com/en-us/todo/create-edit-delete-and-restore-tasks) und [Play-Store-Text](https://play.google.com/store/apps/details?id=com.microsoft.todos&hl=en_US) | App nicht bedient. Das Verhalten des Beschreibungsfelds ist auf den Hilfeseiten nicht beschrieben |

## Lizenzen

| Quelle | Lizenz | Folge für uns |
|---|---|---|
| Prototyp | Keine Lizenzdatei, dein eigenes Repo | Rechtlich frei für dich. Laut Auftrag trotzdem kein direktes Kopieren |
| Super Productivity | MIT, © 2018 Johannes Millan | Ideen und Verhalten dürfen wir nachbauen. Wer Code oder Texte überträgt, muss Copyright-Hinweis und Lizenztext mitliefern. Teile der Doku-Werkzeuge stehen unter CC BY-SA und bleiben außen vor |
| LifeRPG | Keine offene Lizenz gefunden, als proprietär behandeln | Nur Funktionsideen. Keine Icons, Texte, Klänge oder den Namen übernehmen |
| Microsoft To Do | Proprietär | Nur Bedienideen. Keine Grafiken, Texte oder Marken |

**Pakete:** Alle vorgesehenen Pakete stehen unter MIT, BSD-3-Clause oder Apache-2.0. Hinweise dazu zeigt Flutters Lizenzseite automatisch an. `appflowy_editor` ist doppelt unter MPL-2.0 und AGPL-3.0 lizenziert und scheidet deshalb als einfache Wahl aus.

**Eigenes Repo:** FitTODO hat noch keine Lizenz. Ohne Lizenzdatei gilt „alle Rechte vorbehalten“. Das ist für eine private App in Ordnung und muss erst vor einer Veröffentlichung entschieden werden.

Das ist eine technische Einordnung, keine Rechtsberatung.

## Prototyp (Gemini)

### Übernehmen (als Idee, neu umgesetzt)

| Was | Warum |
|---|---|
| Trennung von Activity und Task, Subtasks als vollwertige Tasks | Trägt das ganze Modell und hat sich im Prototyp bewährt |
| Ein Tracking-Fenster mit einem Bereich pro Metrik, aus Task und Activity gleich (TRK-01) | Entspricht deiner Anforderung und ist gut bedienbar |
| Automatischer Wechsel in den Timer bei Zeitvorgabe, mit Restzeit statt Gesamtzeit (TRK-05) | Die Restzeit ist das richtige Verhalten bei Teilfortschritt |
| Schnelltasten und Überlauf je Metrik einstellbar (TRK-04, TRK-06) | Passt zum Power-User-Ziel |
| Gestaltung: Material 3, Teal als Leitfarbe, flache Karten mit feiner Kontur, Fortschrittsring, Chips für Ertrag und Listen, Leiste für die laufende Sitzung | Gefällt dir und trägt hohe Informationsdichte (UIX-05, TSK-06, TRK-09) |
| Externe ID an importierten Werten | Grundlage gegen Doppelimporte (INT-06) |
| Sync-Analyse: Protokoll pro Gerät, Hybrid Logical Clock, Zusammenführen pro Feld, SQLite nie direkt synchronisieren | Im Kern richtig. Verfeinerungen stehen in [ARCHITECTURE.md](ARCHITECTURE.md#9-synchronisation) |

### Verwerfen

| Was | Fundstelle | Warum |
|---|---|---|
| Laden mit Rückfall auf Beispieldaten | `todo_repository.dart:128-135` | Bei einem Lesefehler oder einer neuen Schemaversion werden Beispieldaten geladen und sofort gespeichert. **Alle Nutzerdaten sind dann überschrieben** |
| Gesamter Zustand in einer JSON-Datei | `todo_repository.dart`, `persist()` | Jede Änderung schreibt alles neu, und zwei Geräte überschreiben sich gegenseitig |
| Gekappte Verläufe (120 XP-Einträge, 100 Käufe) | `todo_repository.dart:166-173` | Ein Tracker darf keine Historie wegwerfen |
| Zeit durch Hochzählen im Fenster | `activity_tracking_sheet.dart:178-186` | Pausiert im Hintergrund und endet beim Schließen. Wir rechnen aus gespeicherten Zeitstempeln |
| Wiederholung setzt denselben Task zurück | `task.dart:282-293` | Frühere Durchläufe gehen verloren, und Stapeln ist unmöglich. Wir legen echte Instanzen an |
| Guthaben und XP als veränderlicher Zähler | `gamification.dart:22`, `:211` | Beim Zurücknehmen wird auf 0 geklemmt. Wer ausgibt und dann den Task wieder öffnet, behält Guthaben. Wir führen ein Buchungsjournal |
| Zielfortschritt als aufaddierter Wert | `task.dart:75`, `todo_repository.dart:346-357` | Lässt sich nach Korrektur eines Eintrags nicht zurückrechnen und summiert auch Gewicht oder Puls |
| Ein Eintrag zählt für jedes passende Ziel | `todo_repository.dart:357` | Ein Lauf würde drei gestapelte Lauf-Tasks auf einmal schließen |
| Metriken als Kopie in jeder Activity, Provider an der Metrik | `activity_metric.dart` | Keine Auswertung über Activities hinweg. Manuelle und importierte Distanz wären zwei Metriken |
| Monatliche Wiederholung aus dem letzten Datum | `task_trigger.dart:237` | Aus dem 31. wird nach dem Februar dauerhaft der 28. |
| Tasks als Objektbaum mit Kind-Liste | `task.dart` | Umhängen betrifft zwei Eltern und erzeugt beim Sync Konflikte. Bei uns kennt nur das Kind seinen Elternteil |
| Simulierte Provider und Beispielorte im Produktivcode | `activity_sync_provider.dart`, `trigger_engine.dart` | Gehören in Tests |
| Listen-Tab als eigene, ärmere Task-Ansicht | `todo_lists_view.dart` | Zeigt weder Termine noch Subtasks. Bei uns nutzt jede Liste dieselbe Task-Ansicht |

Langes Tippen und Swipen kommen im Prototyp nicht vor. Diese Bedienprinzipien entwerfen wir neu (UIX-02, UIX-03).

## Super Productivity

### Übernehmen (als Idee)

| Erkenntnis | Quelle im Repo | Bei uns |
|---|---|---|
| Kurzsyntax: `#Tag`, `+Projekt`, `@Datum`, `!Deadline`, `p1` bis `p3`, `30m/1h`, `@every friday`. Erkanntes wird im Feld hervorgehoben. Eine Auswahl per Knopf schlägt den Text | `docs/wiki/3.04-Short-Syntax.md` | INP-02, INP-03 |
| Geplanter Termin und Deadline sind getrennte Felder, jeweils Tag oder Tag mit Uhrzeit | `ARCHITECTURE-DECISIONS.md` Nr. 1 | DAT-01, DAT-02 |
| Drei Verhaltensweisen bei Rückstand: nachholen, überspringen, auf Abschluss warten | `task-repeat-cfg.model.ts` | TPL-04 |
| Ausnahmen, Pause und „ab Erledigung“ bei Serien | ebenda | TPL-05, TPL-08 |
| Eigene Uhrzeit für den Tageswechsel | `global-config.model.ts` | DAT-08 |
| „Heute“ ist berechnet und keine gespeicherte Zugehörigkeit | `ARCHITECTURE-DECISIONS.md` Nr. 2 | LST-06 |
| Teilen öffnet nicht die App, sondern legt in einen Eingang ab | `docs/plans/2026-10-24-android-share-capture.md` | INP-05 |
| Geteilter Text wird nicht als Kurzsyntax gelesen | `docs/wiki/3.04-Short-Syntax.md` | INP-05 |

### Lehren aus deren Problemen

- **Verschachtelung:** Mehr als eine Ebene ist dort der meistgewünschte offene Punkt. Er war schwer nachzurüsten, weil alte Versionen zwei Ebenen annehmen (`docs/plans/2026-12-18-nested-tasks.md`). Wir erlauben beliebige Tiefe ab der ersten Version.
- **Reihenfolge:** Listen, die ihre Kinder aufzählen, laufen beim Sync auseinander. Die dort bevorzugte Langfristlösung ist ein Sortierschlüssel am Kind (`order-and-membership-options.md`, Option C). Wir beginnen damit.
- **Konflikte:** „Der ganze Datensatz gewinnt“ hat dort getrackte Zeit und Haken gelöscht (`lww-field-level-resolution.md`). Wir führen pro Feld zusammen und speichern Zeit als einzelne Einträge.
- **Ordner-Sync:** Eine gemeinsame Datei hat bei Syncthing ein unvermeidbares Zeitfenster für Datenverlust. Deren eigener Zielentwurf ist „jedes Gerät schreibt nur eigene, unveränderliche Dateien“ (`multi-client-file-sync-reliability.md`, Level 3). Das ist unser Format.
- **Seiteneffekte:** Eingespielte fremde Änderungen dürfen nie erneut Belohnungen oder Benachrichtigungen auslösen (`contributor-sync-model.md`).
- **Leeren eines Felds:** Muss ausdrücklich als `null` übertragen werden, sonst geht es verloren.
- **Plugins:** JavaScript-Plugins laufen dort laut eigener Doku ohne echte Sandbox im Hauptprogramm (`docs/plugin-development.md`). Das spricht für unseren gestuften Ansatz.

### Nicht übernehmen

Issue-Tracker-Anbindungen, Leerlauferkennung am PC, lokale REST-Schnittstelle, Rechnungen und die Zwei-Stufen-Archivierung. Das löst Probleme von Schreibtischarbeit oder eines Zustands im Arbeitsspeicher, die wir nicht haben.

## LifeRPG

Aus den Screenshots ablesbar:

| Beobachtung | Bewertung |
|---|---|
| Kopfbereich mit Profil, Punktestand, Level, XP-Balken (0/1.000) und Energiebalken (71/100, Restzeit) | Kopfbereich ja (RPG-12), Energie nein (DAT-12) |
| Mission mit Schwierigkeit, Dringlichkeit, Angst in Prozent, daraus 2.347 XP | Interessant als XP-Vorschlag, aber offen (RPG-11) |
| Mission mit Skills, Elternmission, Fälligkeit, Wiederholung, Dauer, Ort, Belohnung in RP, Icon | Deckt sich weitgehend mit unserem Task |
| Reiter Plan, All, Next, Overdue, Today, Tomorrow | Vorbild für Smart-Ansichten (LST-06, DAT-09) |
| Reward: Stückzahl, „Unlimited“, „Adds to inventory“, Kosten, Kategorie | Stückzahl ja (RPG-10). Bei uns landet laut Auftrag jeder Kauf im Inventar |
| Option „Increase reward cost after every purchase“ mit **festem** Aufschlag | Du willst einen **Faktor**. Wir bieten den Faktor als Standard und den festen Aufschlag als Alternative (RPG-08) |
| Inventar: Item mit Anzahl, einlösen (Hand), bearbeiten, löschen, Schalter „Consumable“, direkt anlegbar | Einlösen ja (RPG-07), dauerhafte Items optional (RPG-18) |
| Skill mit eigenem Level und „1.000 XP to 2“ | RPG-04 |
| Farbbalken links für die Priorität, Buchstabe als Ersatz-Icon, aufklappbare Aktionszeile | Gute Lösung für dichte Listen (UIX-06, UIX-09) |
| Icon-Auswahl durch Tippen auf das Icon | UIX-09 |

Laut Store-Text kommen Radardiagramm der Skills, eigene Klänge, unbegrenzte Unter-Missionen und Widgets dazu.

## Microsoft To Do

| Beobachtung | Bei uns |
|---|---|
| Listen lassen sich gruppieren | Wir gehen weiter: echte Unterlisten (LST-02) |
| „Mein Tag“ leert sich jede Nacht, Unerledigtes wird vorgeschlagen | Ersetzt durch „Heute“ aus Plan und Fälligkeit (LST-06, LST-14) |
| Wischen von rechts nach links löscht, mit Rückfrage | Swipe mit Rückgängig statt Rückfrage (UIX-03, TSK-07) |
| Schritte sind einfache Checklisten | Bei uns vollwertige Subtasks (TSK-02) |
| Widget für Erinnerungen, Aufgaben, Listen | INP-10 |

**Beschreibungsfeld:** „Bediengefühl wie in Microsoft To Do“ lege ich so aus: Das Feld steht direkt in der Detailansicht. Ein Tipp setzt den Cursor, es gibt keinen Bearbeiten-Modus und keinen Speichern-Knopf, und Formatierung ist beim Schreiben sichtbar. Falls du etwas anderes meinst, sag es bitte vor INP-08.

## Technische Quellen zu den Risiken

**Flutter und Plugins**
- [Flutter 3.50](https://flutter.dev/blog/whats-new-in-flutter-3-50) und [Umstieg auf material_ui](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui)
- [Deferred Components](https://docs.flutter.dev/perf/deferred-components), [rfw](https://pub.dev/packages/rfw), [dart_eval](https://pub.dev/packages/dart_eval)
- [Google Play: Device and Network Abuse](https://support.google.com/googleplay/android-developer/answer/16559646?hl=en)

**Garmin und Health Connect**
- [Garmin-Programm, Überblick](https://developer.garmin.com/gc-developer-program/overview), [Personal API FAQ](https://developer.garmin.com/gc-developer-program/personal/personal-faq/)
- [Garmin-Forum: Kraftsätze in der Personal API](https://forums.garmin.com/developer/fit-sdk/f/discussion/449359/personal-api-edited-strength-sets-missing-from-activity-fit-file-and-no-per-set-endpoint)
- [Was Garmin an Health Connect gibt](https://www.androidcentral.com/wearables/garmin/heres-everything-garmin-will-and-wont-share-with-google-health-connect) (Presse, Juni 2025. Garmins eigene Seite war für mich gesperrt)
- [Health Connect Datentypen](https://developer.android.com/health-and-fitness/health-connect/data-types), [ExerciseSegment](https://developer.android.com/reference/androidx/health/connect/client/records/ExerciseSegment)

**Android**
- [Geofencing](https://developer.android.com/develop/sensors-and-location/location/geofencing), [Standort im Hintergrund, Play-Regeln](https://support.google.com/googleplay/android-developer/answer/9799150)
- [Alarme](https://developer.android.com/develop/background-work/services/alarms), [Play-Regel zu exakten Alarmen](https://support.google.com/googleplay/android-developer/answer/16558241)
- [Typen von Vordergrunddiensten](https://developer.android.com/develop/background-work/services/fgs/service-types), [geplante Play-Änderungen](https://support.google.com/googleplay/android-developer/answer/16965181)
- [Entlassbare Dauerbenachrichtigungen ab Android 14](https://developer.android.com/about/versions/14/behavior-changes-all), [Live Updates](https://developer.android.com/develop/ui/views/notifications/live-update)
- [Ordnerzugriff über SAF](https://developer.android.com/training/data-storage/shared/documents-files), [Regeln zum Zugriff auf alle Dateien](https://support.google.com/googleplay/android-developer/answer/10467955)
- [Entwicklerverifizierung](https://developer.android.com/developer-verification)

**Syncthing**
- [Ende der offiziellen Android-App](https://github.com/syncthing/syncthing-android), [Syncthing-Fork bei F-Droid](https://f-droid.org/en/packages/com.github.catfriend1.syncthingfork)
