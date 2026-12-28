# Referenzen

Stand: 24.12.2026. Dieses Dokument hält fest, was wir aus den Vorbildern lernen, was wir übernehmen oder verwerfen. Feature-IDs verweisen auf [FEATURES.md](FEATURES.md).

## Was ich lesen konnte

| Quelle | Grundlage | Lücken |
|---|---|---|
| Prototyp `Todo_test` | Vollständiger Quellcode, Commit `f313d33` | App nicht gestartet, Gestaltung nur aus dem Code beurteilt |
| Super Productivity | Quellcode und Doku, Version 20.4.0, Commit `5a871a8` vom 24.12.2026 | App nicht gestartet |
| LifeRPG | Deine 10 Screenshots, dazu der Store-Text über [APKPure](https://apkpure.net/liferpg/com.jayvant.liferpgmissions) | Play-Store-Seite liefert 404. Karte, Statistik, Profil, Shop und Hilfe sind auf den Screenshots nur als Menüpunkt zu sehen |
| Microsoft To Do | [Hilfeseiten](https://support.microsoft.com/en-us/todo/create-edit-delete-and-restore-tasks) und [Play-Store-Text](https://play.google.com/store/apps/details?id=com.microsoft.todos&hl=en_US) | App nicht bedient. Das Verhalten des Beschreibungsfelds ist auf den Hilfeseiten nicht beschrieben |

Lizenzen sind für diese private App nicht relevant (deine Entscheidung vom 24.12.2026).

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
| Sync-Analyse: Protokoll pro Gerät, Hybrid Logical Clock, Zusammenführen pro Feld, SQLite nie direkt synchronisieren | Im Kern richtig. Verfeinerungen stehen in [ARCHITECTURE.md](ARCHITECTURE.md#5-synchronisation) |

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
| Ein Eintrag zählt immer für jedes passende Ziel | `todo_repository.dart:357` | Bei uns pro Task einstellbar (ACT-09), mit Warnung beim Stapeln |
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
| „Heute“ ist berechnet, dazu kommt nur, was von Hand hineingelegt ist | `ARCHITECTURE-DECISIONS.md` Nr. 2 | LST-06 |
| Teilen öffnet nicht die App, sondern legt in einen Eingang ab | `docs/plans/2026-10-24-android-share-capture.md` | INP-05 |
| Geteilter Text wird nicht als Kurzsyntax gelesen | `docs/wiki/3.04-Short-Syntax.md` | INP-05 |

### Lehren aus deren Problemen

- **Verschachtelung:** Mehr als eine Ebene ist dort der meistgewünschte offene Punkt. Er war schwer nachzurüsten, weil alte Versionen zwei Ebenen annehmen (`docs/plans/2026-12-18-nested-tasks.md`). Wir erlauben beliebige Tiefe ab der ersten Version.
- **Reihenfolge:** Listen, die ihre Kinder aufzählen, laufen beim Sync auseinander. Die dort bevorzugte Langfristlösung ist ein Sortierschlüssel am Kind (`order-and-membership-options.md`, Option C). Wir beginnen damit.
- **Konflikte:** „Der ganze Datensatz gewinnt“ hat dort getrackte Zeit und Haken gelöscht (`lww-field-level-resolution.md`). Wir führen pro Feld zusammen und speichern Zeit als einzelne Einträge.
- **Ordner-Sync:** Eine gemeinsame Datei hat bei Syncthing ein unvermeidbares Zeitfenster für Datenverlust. Deren eigener Zielentwurf ist „jedes Gerät schreibt nur eigene, unveränderliche Dateien“ (`multi-client-file-sync-reliability.md`, Level 3). Das ist unser Format.
- **Seiteneffekte:** Eingespielte fremde Änderungen dürfen nie erneut Belohnungen oder Benachrichtigungen auslösen (`contributor-sync-model.md`).
- **Leeren eines Felds:** Muss ausdrücklich als `null` übertragen werden, sonst geht es verloren.
- **Plugins:** JavaScript-Plugins laufen dort laut eigener Doku ohne echte Sandbox im Hauptprogramm (`docs/plugin-development.md`). FitTODO verzichtet ganz auf Plugins.

### Nicht übernehmen

Issue-Tracker-Anbindungen, Leerlauferkennung am PC, lokale REST-Schnittstelle, Rechnungen und die Zwei-Stufen-Archivierung. Das löst Probleme von Schreibtischarbeit oder eines Zustands im Arbeitsspeicher, die wir nicht haben.

## LifeRPG

Aus den Screenshots ablesbar:

| Beobachtung | Bewertung |
|---|---|
| Kopfbereich mit Profil, Punktestand, Level, XP-Balken (0/1.000) und Energiebalken (71/100, Restzeit) | Kopfbereich ja (RPG-12), Energie nein (DAT-12) |
| Mission mit Schwierigkeit, Dringlichkeit, Angst in Prozent, daraus 2.347 XP | Bei uns ein einzelner XP-Slider (RPG-11). Dringlichkeit wird aus Priorität und Fälligkeit berechnet (DAT-09) |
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
| „Mein Tag“ leert sich jede Nacht, Unerledigtes wird vorgeschlagen | Übernommen als Markierung in „Heute“, die über Nacht bleibt (LST-06, LST-14) |
| Wischen von rechts nach links löscht, mit Rückfrage | Swipe mit Rückgängig statt Rückfrage (UIX-03, TSK-07) |
| Schritte sind einfache Checklisten | Bei uns vollwertige Subtasks (TSK-02) |
| Widget für Erinnerungen, Aufgaben, Listen | INP-10 |

**Beschreibungsfeld:** „Bediengefühl wie in Microsoft To Do“ lege ich so aus: Das Feld steht direkt in der Detailansicht. Ein Tipp setzt den Cursor, es gibt keinen Bearbeiten-Modus und keinen Speichern-Knopf, und Formatierung ist beim Schreiben sichtbar. Falls du etwas anderes meinst, sag es bitte vor INP-08.

## Garmin, Strava und Health Connect

| | Health Connect | Garmin Personal API | Strava API |
|---|---|---|---|
| Zugang | Freigabe am Gerät | Selbst erzeugter Schlüssel, 30 Tage bis ein Jahr gültig | Eigene API-Anwendung und Anmeldung im Browser. Für neue Entwickler seit Juni 2026 nur mit Abo |
| Plattform | Nur Android ab Version 8 | Alle | Alle |
| Trainings | Zeit, Distanz, Kalorien, Schritte, Ø Puls | Zeit, Distanz, Kalorien, Schritte, Höhenmeter, Puls | Zeit, Distanz, Höhenmeter, Puls. Kalorien nur mit einem Abruf je Training, deshalb nicht dabei |
| Übungen im Krafttraining | Nein | Summen je Übung: Wiederholungen, Zeit, höchstes Gewicht | Nein |
| Tageswerte | Schritte, Distanz, Kalorien, Ruhepuls, Schlaf, Gewicht, Wasser | Dazu Stockwerke und Intensitätsminuten | Nein |

Eigenheiten:

- **Garmin:** Der Schlüssel wird gegen ein Token getauscht, das 24 Stunden gilt. Schlafdaten gibt es für höchstens 31 Tage je Abruf, Tageswerte und Gewicht für ein Jahr. Wie viele Abrufe erlaubt sind, veröffentlicht Garmin nicht. Andere Projekte berichten Widersprüchliches: eine Ablehnung nach [etwa 47 Abrufen am Tag](https://github.com/tanhtruong/makerundev/issues/249), anderswo keine nach 300. Der Tausch des Schlüssels sei [strenger begrenzt](https://github.com/EnriqueNeyra/syntropy-health/pull/108), und eine Ablehnung nenne die Wartezeit als `retryInSeconds`. Das Gewicht ist in Kilogramm dokumentiert, andere Garmin-Schnittstellen senden Gramm. Der Import versteht beides.
- **Strava:** Mit jedem neuen Token kann das alte ungültig werden, deshalb wird immer das neueste gespeichert. Die Adresse soll sich 2027 ändern. Das [Änderungsprotokoll](https://developers.strava.com/docs/changelog/) nennt `api-v3.strava.com` ab dem 4. Januar. [Apps for Strava](https://appsforstrava.com/developers) berichtet, Strava habe das am 21. Dezember per E-Mail zurückgezogen und plane `v3.api.strava.com` ohne festes Datum. Bis das geklärt ist, bleibt `www.strava.com`, einstellbar an einer Stelle in `connectors.dart`. Nach dem 1. Juni 2027 können IDs 64 Bit lang sein.
- **Health Connect:** Ohne Zusatzfreigabe gibt es nur Daten ab 30 Tage vor der ersten Freigabe. Tagessummen zählen nur Apps, die dort in der Prioritätenliste stehen.

Das Garmin-Programm für Firmen (Starter, Enterprise) scheidet aus: Es richtet sich an Organisationen und liefert per Push an einen Server.

## Technische Quellen zu den Risiken

**Flutter**
- [Flutter 3.50](https://flutter.dev/blog/whats-new-in-flutter-3-50) und [Umstieg auf material_ui](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui)

**Garmin, Strava und Health Connect**
- [Garmin Personal API](https://developer.garmin.com/gc-developer-program/personal/swagger-docs), [Schlüssel erzeugen](https://connect.garmin.com/app/settings/personalApiToken)
- [Strava: Anmeldung](https://developers.strava.com/docs/authentication/), [Schnittstelle](https://developers.strava.com/docs/reference/), [Änderungen](https://developers.strava.com/docs/changelog/)
- [Paket health](https://pub.dev/packages/health)
- [Garmin-Programm, Überblick](https://developer.garmin.com/gc-developer-program/overview), [Personal API FAQ](https://developer.garmin.com/gc-developer-program/personal/personal-faq/)
- [Garmin-Forum: Kraftsätze in der Personal API](https://forums.garmin.com/developer/fit-sdk/f/discussion/449359/personal-api-edited-strength-sets-missing-from-activity-fit-file-and-no-per-set-endpoint)
- [Was Garmin an Health Connect gibt](https://www.androidcentral.com/wearables/garmin/heres-everything-garmin-will-and-wont-share-with-google-health-connect) (Presse, Juni 2025. Garmins eigene Seite war für mich gesperrt)
- [Health Connect Datentypen](https://developer.android.com/health-and-fitness/health-connect/data-types), [ExerciseSegment](https://developer.android.com/reference/androidx/health/connect/client/records/ExerciseSegment)

**Android**
- [Geofencing](https://developer.android.com/develop/sensors-and-location/location/geofencing)
- [Alarme](https://developer.android.com/develop/background-work/services/alarms)
- [Typen von Vordergrunddiensten](https://developer.android.com/develop/background-work/services/fgs/service-types)
- [Entlassbare Dauerbenachrichtigungen ab Android 14](https://developer.android.com/about/versions/14/behavior-changes-all), [Live Updates](https://developer.android.com/develop/ui/views/notifications/live-update)

**Browser**
- [drift im Browser](https://drift.simonbinder.eu/platforms/web/), [Ordner öffnen: showDirectoryPicker](https://developer.mozilla.org/en-US/docs/Web/API/Window/showDirectoryPicker), [File System Access](https://wicg.github.io/file-system-access/)

**Syncthing**
- [Ende der offiziellen Android-App](https://github.com/syncthing/syncthing-android), [Syncthing-Fork bei F-Droid](https://f-droid.org/en/packages/com.github.catfriend1.syncthingfork)
