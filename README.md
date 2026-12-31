# FitTODO

Aufgaben, Activity-Tracking und Belohnungen in einer App, gebaut für Power-User. FitTODO läuft auf Android, Windows und im Browser, arbeitet offline und gleicht alle Geräte über einen Syncthing-Ordner ab. Es gibt keinen Server, kein Konto und keine Telemetrie.

Die App ist für den privaten Gebrauch gedacht und erscheint in keinem Store. Viele Aktionen liegen nur auf Swipe und langem Tippen. Die vollständige Liste steht unter [Gesten](#gesten).

**Inhalt**

- [Funktionen](#funktionen)
- [Plattformen](#plattformen)
- [Installieren und ausführen](#installieren-und-ausführen)
- [Erste Schritte](#erste-schritte)
- [Bedienung](#bedienung)
- [Abgleich und Backup](#abgleich-und-backup)
- [Verbindungen](#verbindungen)
- [Entwicklung](#entwicklung)
- [Fehlersuche](#fehlersuche)

## Funktionen

- **Tasks:** Subtasks in beliebiger Tiefe, auch unter mehreren Tasks zugleich, Beginn, Planung und Fälligkeit getrennt, Dringlichkeit, Erinnerungen, Beschreibung in Markdown
- **Vorlagen:** Knöpfe je Liste für vorausgefüllte Tasks, Wiederholung nach Kalender oder ab Erledigung, Auszeiten, Auslöser per Ort, NFC-Tag, QR- und Barcode
- **Schnelle Eingabe:** Kurzsyntax für Tasks und Einträge, Befehlspalette mit Strg+K, Kachel, Widgets, Textfeld in der Benachrichtigung, Textdateien im Sync-Ordner
- **Tracking:** Stoppuhr, Timer, Zähler, Sätze, Skalen und Auswahl, frei oder als Ziel eines Tasks, dazu Abfragen per Benachrichtigung
- **Training:** Satzpausen, Routinen für Zirkel, Intervalle und Pomodoro, Ansagen, Trainingsmodus mit großen Tasten, Vorschläge zum Steigern
- **Auswertung:** Verlauf, Zeitachse des Tages, Jahresübersicht, Task-Statistik, Zusammenhänge zweier Metriken, eigene SQL-Abfragen, Diagramme, Goals mit Prognose, Serien, Tags, Pace und Volumen, Export als Markdown, CSV und JSON, auch automatisch
- **Belohnungen:** XP, Skills, eigene Währungen, Shop mit steigenden Preisen, Kredit, Inventar, Rewards mit Timer, Belohnungen für Goals und Erträge je Tag
- **Ordnung:** Listen, Unterlisten, Ordner, gespeicherte Ansichten, getrennte Profile
- **Gemeinsam:** Ordner und ganze Profile über Syncthing teilen, Tasks zuweisen, geteilte Währungen und Rewards, Statistik je Person, ohne Konto und Server
- **Sicherheit:** Papierkorb ohne Ablauf, Verlauf der Änderungen je Task, Einzelnes aus einem Backup holen, Warnung bei schweigenden Geräten
- **Austausch:** Abgleich über einen Ordner, Backups, Packs, Import aus Health Connect, Garmin, Strava und der Bildschirmzeit

Jede Funktion mit Rang und Begründung steht in [docs/FEATURES.md](docs/FEATURES.md).

## Plattformen

| | Android ab 8.0 | Windows | Browser |
|---|---|---|---|
| Tasks, Tracking, Belohnungen | ja | ja | ja |
| Abgleich über einen Ordner | ja, auch im Hintergrund | solange die App offen ist | nur Chrome und Edge am PC, solange der Tab offen ist |
| Dynamische Farben | ab Android 12 aus dem Hintergrundbild | Akzentfarbe von Windows | nein |
| Erinnerungen und Timer-Ende | ja, auch bei geschlossener App | solange die App offen ist | solange der Tab offen ist |
| Widgets, Kachel, Schnelleingabe, Abfragen, Teilen-Menü, NFC, QR- und Barcodes, Orte als Auslöser und Erinnerung, Zählen per Sensor, Ansagen beim Training | ja | nein | nein |
| Health Connect, Bildschirmzeit | ja | nein | nein |
| Garmin und Strava | ja | ja | nein, Einträge kommen über den Abgleich |

Die Windows-Version ist noch nicht in der Praxis geprüft, siehe [ROADMAP](docs/ROADMAP.md).

## Installieren und ausführen

### Voraussetzungen

| Ziel | Benötigt |
|---|---|
| Alle | Git und Flutter vom **Master-Kanal** |
| Android | Android SDK mit Plattform 37, JDK 17, ein Gerät mit USB-Debugging oder ein Emulator |
| Windows | Visual Studio 2022 mit „Desktopentwicklung mit C++“ und der ATL-Komponente, dazu der Entwicklermodus von Windows |
| Browser | Chrome oder Edge |

Das stabile Flutter genügt nicht. Die zuletzt geprüfte Revision steht in [AGENTS.md](AGENTS.md#befehle) und lässt sich so festlegen:

```powershell
git clone https://github.com/flutter/flutter
git -C flutter checkout 34f1c24b35
# Danach flutter\bin in den PATH aufnehmen und prüfen:
flutter doctor
```

### Projekt holen

```powershell
git clone https://github.com/quirin053/FitTODO
cd FitTODO
flutter pub get
```

### Android

```powershell
flutter devices                    # zeigt angeschlossene Geräte und ihre ID
flutter run                        # „FitTODO Dev“ mit Hot Reload
flutter build apk --release        # APK für den Alltag
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

`flutter run` installiert „FitTODO Dev“ als eigene App mit eigenen Daten neben der Alltags-App. Ihr Icon trägt ein „dev“. Wähle in ihr nicht den Sync-Ordner mit deinen echten Daten.

Release-APKs tragen den Debug-Schlüssel des PCs, auf dem sie gebaut wurden. Android aktualisiert eine installierte App nur mit demselben Schlüssel. Kommt die neue APK von einem anderen PC, musst du die App vorher deinstallieren, und dabei gehen ihre Daten verloren. **Speichere vorher ein Backup.** Bewahre eine Kopie von `%USERPROFILE%\.android\debug.keystore` außerhalb des PCs auf, ohne sie sind nach einem Defekt keine Updates mehr möglich.

### Windows

```powershell
flutter run -d windows             # Testversion mit eigener Datenbank
flutter build windows              # Ergebnis: build\windows\x64\runner\Release\fittodo.exe
```

Zum Weitergeben gehört der ganze Ordner `Release` dazu, nicht nur die `.exe`.

### Browser

```powershell
dart run tool/web.dart --build     # bauen und starten
dart run tool/web.dart             # nur starten, Ende mit Strg+C
```

Die App läuft dann unter <http://localhost:8642>, erreichbar nur vom eigenen PC. Der Browser speichert die Daten je Adresse, deshalb muss der Port gleich bleiben. Öffne nur einen Tab, ein zweiter wartet, bis der erste geschlossen ist.

### Auf GitHub bauen

Unter **Actions** startest du Builds von Hand über „Run workflow“. Die Ergebnisse bleiben 14 Tage verfügbar.

| Workflow | Ergebnis |
|---|---|
| „Test und APK“ | Release-APK für arm64, Link in der Zusammenfassung des Laufs. Die Tests laufen zusätzlich bei jedem Push |
| „Windows-Build“ | ZIP mit der App und der Visual-C++-Laufzeit |

```powershell
gh workflow run android.yml --ref main
gh workflow run windows.yml --ref main
```

Damit die APK eine installierte App aktualisiert, muss das Secret `DEBUG_KEYSTORE` den Debug-Schlüssel deines PCs enthalten.

## Erste Schritte

1. **Beispiele laden:** „Mehr“ → „Packs“ → „Erste Schritte“. Das ist eine kurze Tour zum Abhaken. Lernen, Fitness und Haushalt gibt es ebenfalls fertig, dazu zwei Packs zum Testen. Diese beiden gehören am besten in ein eigenes Profil.
2. **Berechtigungen prüfen (Android):** „Mehr“ → „Berechtigungen“. Für zuverlässige Erinnerungen brauchst du „Benachrichtigungen“ und „Akku nicht einschränken“.
3. **Abgleich einrichten:** „Mehr“ → „Ordner wählen …“, siehe [Abgleich und Backup](#abgleich-und-backup).
4. **Backup einschalten:** „Mehr“ → „Automatisches Backup …“.

## Bedienung

### Aufbau

Unten, in breiten Fenstern links, liegen fünf Bereiche:

| Bereich | Inhalt |
|---|---|
| **Heute** | Geplantes, Fälliges, Überfälliges und von Hand Hinzugefügtes. Oben stehen Level und Guthaben |
| **Listen** | Demnächst, Alle offenen, Ohne Liste, Erledigt, Vorlagen, eigene Ansichten und Listen |
| **Activities** | Alles Trackbare mit den Werten von heute und Goals, darunter Goals über mehrere Activities und die Routinen, oben rechts der Zeitraum der Werte und die [Auswertung](#auswertung) |
| **Belohnung** | Inventar, Shop, Level-Up-Belohnungen, Skills und Währungen |
| **Mehr** | Abgleich, Daten, Einstellungen, Verbindungen, Berechtigungen, Diagnose |

Solange etwas getrackt wird, steht oben auf jeder Seite die Sitzungsleiste. Nach den meisten Änderungen erscheint unten kurz „Rückgängig“.

### Gesten

Swipe und langes Tippen haben oft keinen sichtbaren zweiten Weg. Ein Rechtsklick mit der Maus macht überall dasselbe wie langes Tippen.

**Swipe**

| Wo | Nach rechts | Nach links |
|---|---|---|
| Task | Zu heute hinzufügen oder wieder herausnehmen | Planen |
| Erledigter Task | Wieder öffnen | Planen |
| Vorlage | Auslösen | Planen |
| Activity | Tracken | Entfernen. Mit Einträgen wird sie nur archiviert |
| Routine | Starten | Löschen, Einträge bleiben |
| Reward im Shop | Kaufen | Löschen |
| Reward im Inventar | Einlösen, startet auch seine Laufzeit | – |
| Skill, Währung, Level-Up-Belohnung | – | Löschen |
| Eintrag, Goal, Abfrage, Schritt einer Routine, Auszeit, Ort, Ort als Auslöser an einer Vorlage, Profil | – | Löschen (das Standardprofil bleibt, ein geteiltes Profil fragt nach Verlassen oder Löschen) |
| Diagramm im Verlauf, unter „Tasks“ der [Auswertung](#auswertung) und in der Statistik je Person | Frühere Zeiträume | Spätere Zeiträume |
| Zeitachse, Jahresübersicht | Tag oder Jahr davor | Tag oder Jahr danach |
| Gespeicherte SQL-Abfrage | – | Löschen |

Beide Richtungen für Tasks und Vorlagen änderst du unter „Mehr“ → „Bedienung“. Zur Wahl stehen: Zu heute hinzufügen, Erledigen, Planen, Auf morgen, Tracken, Listen, Menü, Löschen und Nichts. Listen und Ansichten haben keine Swipe-Aktionen.

**Langes Tippen**

| Wo | Wirkung |
|---|---|
| Task, Vorlage | Aktionsmenü: Priorität, Planen, Listen, Tags, Zuweisen, Erledigt von, Wiederholen, Duplizieren, übergeordnete Tasks, Subtasks aus vorhandenen Tasks, [Verlauf](#papierkorb-und-verlauf), in Listen ausblenden und mehr |
| Task während einer Mehrfachauswahl | Task aus- oder abwählen |
| Liste | Umbenennen, Tasks hinzufügen, Unterliste, Vorlagen, Vorgaben für neue Tasks, Ordner, Verschieben, Löschen |
| Eigene Ansicht | Filter ändern, Umbenennen, Löschen |
| Ordner | Inhalt wählen, Umbenennen, [Teilen](#gemeinsam-nutzen), Löschen |
| „Neuer Ordner“ unter „Listen“ | Einem [geteilten Ordner oder Profil](#gemeinsam-nutzen) beitreten |
| Activity | Tracken, Nachtragen, Intervalle, Bearbeiten, Werte in der Liste, Ordner, Profile, Entfernen |
| Routine | Starten, Bearbeiten, Duplizieren, Profile, Löschen |
| Farbiges Symbol von Liste, Ansicht, Ordner, Activity, Routine, Reward, Skill, Währung oder Profil | Symbol und Farbe wählen |
| Schnelltaste im Tracking-Fenster, Feld im Trainingsmodus | Zieht den Wert ab, statt ihn zu addieren |
| Metrik auf der Seite einer Activity | Metrik selbst bearbeiten. Kurzes Tippen ändert Einheit, Modus und Tasten für diese Activity, dazu „In Sätzen tracken“ und die Satzpause |
| Tag | Überall umbenennen, umfärben oder löschen, dazu sein Ertrag |
| Reward im Shop | Bearbeiten, Ordner, Profile, in geteilten Profilen für alle freigeben |
| Reward im Inventar | Letzten Kauf zurückgeben. Geschenke aus einem Level Up lassen sich nicht zurückgeben |
| Level-Up-Belohnung | Bearbeiten, Profile |
| Standard Task unter „Mehr“ oder „Vorlagen“ | Zurücksetzen |
| Skill, Währung | Umbenennen, Profile, bei Skills auch Ordner, bei Währungen Kredit, in geteilten Profilen für alle freigeben, gemeinsame Kasse oder gemeinsames Level |
| Profilsymbol oben links | Zum nächsten Profil wechseln. Kurzes Tippen zeigt alle |
| Task oder Vorlage in der Befehlspalette | Aktionsmenü, statt zu öffnen |
| Knopf einer Vorlage über dem Eingabefeld | Aktionsmenü der Vorlage |
| Eintrag auf der Zeitachse | Ändern, Activity öffnen, Löschen. Kurzes Tippen ändert ihn |
| Gespeicherte SQL-Abfrage | Umbenennen, Duplizieren, Löschen |
| Plus links im Eingabefeld | Alle Vorlagen zur Auswahl, auch die anderer Listen |

**Weitere Griffe**

- **Ziehen am Griff** ordnet Subtasks, Tasks in Ansichten mit der Sortierung „Manuell“, Vorlagen, die Schritte einer Routine, die Bereiche des Tracking-Fensters und nach einem Tipp auf [„Sortieren“](#suchen-filtern-ordnen) alles unter „Listen“, „Activities“ und „Belohnung“.
- **Lautstärketasten** zählen im [Trainingsmodus](#training).
- **Tippen auf Zeit oder Wert** im Tracking-Fenster gibt ihn direkt ein.
- **Tippen auf den Pfad** oben auf einer Task-Seite öffnet den übergeordneten Task.
- **Tippen auf die XP-Zahl** neben dem Regler gibt sie direkt ein, auch über 100 oder mit Komma.
- **Tippen auf die Pfeile nach außen** im Eingabefeld öffnet den neuen Task gleich mit [allen Optionen](#tasks-anlegen-kurzsyntax).
- **Tippen auf den Pfeil** rechts im Eingabefeld legt fest, ob neue Tasks ganz oben oder ganz unten in die Liste kommen. Das merkt sich jede Ansicht, abgeschickt wird mit Enter.
- **Tippen auf einen Tag** in der Aufschlüsselung des Verlaufs zeigt nur dessen Einträge.
- **Tippen auf eine Lücke** der Zeitachse trägt sie nach, **Tippen auf das Datum** darüber springt zu einem anderen Tag.
- **Tippen auf einen Tag** der Jahresübersicht zeigt seine Einträge, **auf einen Punkt** im Vergleich seine Werte, **auf eine Liste oder ein Tag** der Task-Statistik nur deren Tasks.
- **Tippen auf das Plus** links im Eingabefeld zeigt die Kurzsyntax.
- **Tippen auf eine Erinnerung** auf der Task-Seite legt fest, wie oft sie wieder klingelt. **Tippen auf eine Abfrage** auf der Seite einer Activity ändert sie.

### Tastatur

| Taste | Wirkung |
|---|---|
| Strg+K | Befehlspalette öffnen oder schließen |
| Strg+N | Neuer Task in „Heute“. Browser behalten diese Taste für sich, dort hilft Strg+K |
| Strg+F | Suchen und filtern |
| Strg+1 bis Strg+5 | Heute, Listen, Activities, Belohnung, Mehr |
| Esc | Auswahl aufheben, Fenster schließen oder eine Seite zurück |

Die **Befehlspalette** findet Aktionen, Listen, Ansichten, Activities, Routinen, Vorlagen, Profile und offene Tasks. Es genügen Wortanfänge in beliebiger Reihenfolge, `abg ste` findet „Steuer abgeben“. Pfeiltasten wählen, Enter führt aus. Umschalt+Enter öffnet bei Tasks und Vorlagen das Aktionsmenü. Der letzte Eintrag legt den Text mit Kurzsyntax als Task an, mit Pfeil nach oben bist du sofort dort.

### Tasks anlegen: Kurzsyntax

Das Eingabefeld unten in jeder Ansicht bleibt offen, so legst du mehrere Tasks hintereinander an. Erkannte Teile werden farbig und erscheinen als Chip. Mit dem × am Chip bleibt der Teil normaler Text. Mehrere eingefügte Zeilen werden zu einzelnen Tasks.

Brauchst du mehr als einen Titel, tippe im Eingabefeld auf die Pfeile nach außen. Die ganze Task-Seite öffnet sich, auch bei leerem Feld. Was du getippt hast, die gewählte Vorlage und die Vorgaben der Liste sind schon übernommen. „Fertig“ oder Zurück behält den Task. „Verwerfen“ löscht ihn, ebenso das Verlassen ohne Titel. „Rückgängig“ holt ihn zurück, sofern schon etwas eingetragen war.

| Eingabe | Bedeutung |
|---|---|
| `@morgen 18:00` | Geplant. Auch `@heute`, `@fr`, `@3t`, `@2w`, `@24.12.`, `@2026-12-24`, `@18:00` |
| `!fr` | Fällig, gleiche Schreibweise |
| `p1` `p2` `p3` | Priorität hoch, mittel, niedrig |
| `#Name` | In eine Liste legen oder mit einem Tag versehen. Der Anfang des Namens genügt |
| `*täglich` | Wiederholen. Auch `*werktags`, `*wöchentlich`, `*mo,mi`, `*2w`, `*6m`, `*1j` |
| `*3t!` | Mit `!` zählt der Abstand ab Erledigung |
| `>Projekt` | Als Subtask eines vorhandenen Tasks anlegen |
| `/Lidl` | Alles andere aus dieser [Vorlage](#vorlagen-beim-anlegen) übernehmen |
| `~45min` | Erwartete Dauer. Auch `~1,5h` |
| `Laufen 30min 5km` | Ziele, sobald der Name einer Activity im Text steht |
| `&Anna` `&ich` | In geteilten Listen zuweisen |
| `+20xp` `+5 Münzen` `+Fitness` | XP, Betrag einer Währung oder Skill |

Beispiel: `Laufen 30min 5km @morgen 18:00 p2 #Sport +20xp`

Listen, Tags, Vorlagen, Activities, Währungen und Skills müssen schon existieren. In „Heute“ angelegte Tasks sind ohne eigene Angabe für heute geplant. Tasks mit Uhrzeit bekommen automatisch eine Erinnerung, abschaltbar unter „Mehr“.

### Einträge per Kurzsyntax

Dasselbe Eingabefeld speichert auch, was du schon getan hast. Dafür braucht es den Namen einer Activity, mindestens einen Wert und einen vergangenen Tag oder ein `=` am Anfang. Vor dem Speichern steht am Feld, was erkannt wurde.

| Eingabe | Bedeutung |
|---|---|
| `Laufen 5km 30min gestern` | Eintrag von gestern. Auch `vorgestern` und `gestern 18:30` |
| `= Kaffee 1` | Eintrag von heute. Ohne `=` entsteht ein Task mit Zielen |
| `= Laufen 5km @mo 18:00` | Eintrag vom letzten Montag. Auch `@20.12.` und `@2026-12-20` |
| `= Stimmung 4` | Antwort einer Skala oder Auswahl, nach Namen oder Stelle. Bei Ja/Nein `= Schmerz ja` |
| `#Tag` | Tag am Eintrag |

Was sonst noch dasteht, wird zur Notiz. Gehört eine Zahl ohne Einheit eindeutig zu einer Metrik, etwa die Anzahl, genügt die Zahl. Soll doch ein Task daraus werden, entferne den Chip „Eintrag: …“. Umgekehrt macht der Chip „Als Eintrag speichern“ aus `Laufen 5km` einen Eintrag von heute. Die Kurzsyntax für Einträge gilt auch in der Befehlspalette und in der [Schnelleingabe](#außerhalb-der-app-android), nicht in Textdateien.

### Tasks aus Textdateien

Lege im Sync-Ordner einen Unterordner `eingang` an. Jede Zeile einer `.txt`- oder `.md`-Datei darin wird zu einem Task, mit der ganzen Kurzsyntax. Danach löscht die App die Datei. So schreiben auch Skripte und andere Programme Tasks:

```powershell
Add-Content eingang\notiz.txt 'Steuer abgeben !31.12. #Büro ~2h'
```

- Bei offener App dauert es bis zu 15 Sekunden, auf Android im Hintergrund etwa 15 Minuten.
- `@morgen` zählt ab dem Tag, an dem die Datei gespeichert wurde.
- Heißt die Datei wie ein Profil, etwa `Arbeit.txt`, landen die Tasks dort. Sonst im Standardprofil.
- Lesen mehrere Geräte dieselbe Datei, entsteht trotzdem nur ein Task. Steht eine Zeile später noch einmal in einer gleichnamigen Datei, zählt sie erst wieder, wenn ihr erster Task erledigt oder gelöscht ist.
- Leere Zeilen und Aufzählungszeichen fallen weg. Dateien, deren Name mit `.` oder `~` beginnt, bleiben liegen.

### Tasks

- **Vier Termine:** „Beginn“ hält einen Task bis dahin aus „Heute“ heraus. „Geplant ab“ und „Geplant bis“ sagen, wann du ihn erledigen willst. „Fällig“ ist die Frist.
- **Zu heute hinzufügen** lässt die Termine unverändert. Der Task bleibt in „Heute“, bis er erledigt ist, du ihn herausnimmst oder für später planst.
- **Dringlichkeit:** Die Leiste am rechten Rand geht von Grün nach Rot. Sie ergibt sich je zur Hälfte aus Priorität und Nähe zur Fälligkeit.
- **Ring am Haken:** Zeigt den Anteil erledigter Subtasks und Ziele. Mit „Automatisch abschließen“ unter den Zielen schließt sich der Task, sobald alles erfüllt ist.
- **Ziele:** Lege unter „Ziele“ eine Activity mit Werten fest. „Außerhalb Erfasstes zählt mit“ rechnet auch Einträge an, die frei oder aus anderen Tasks getrackt wurden.
- **Ort (Android):** „Ort“ auf der Task-Seite erinnert dich beim Betreten, Verlassen oder Verweilen, zum Beispiel an Batterien beim Einkaufen. Das gilt bei jedem Besuch, bis der Task erledigt ist, und erst ab seinem „Beginn“. Warten mehrere Tasks am selben Ort, kommt nur eine Benachrichtigung mit allen. Einrichten geht auf jedem Gerät. Wiederholst du den Task oder speicherst ihn als Vorlage, bekommen auch die neuen Tasks den Ort.
- **Hartnäckige Erinnerung:** „Wieder klingeln, bis erledigt“ wiederholt sie im gewählten Abstand, auch nach dem Wegwischen und nach einem Neustart. Was klingeln sollte, während das Handy aus war, holt sie nicht nach, sondern macht beim nächsten Termin weiter. Erledigst du den Task auf einem anderen Gerät, kann es bis zum nächsten Abgleich noch klingeln.
- **Subtasks:** Das Symbol rechts im Feld „Subtask hinzufügen“ wählt vorhandene Tasks aus, nach Listen gruppiert. Ein Haken an der Liste nimmt alle. Neue Subtasks bekommen halb so viele XP wie ihr Elternteil.
- **Mehrere übergeordnete Tasks:** Über das Menü eines Tasks. Hakst du einen davon ab, bleibt der Subtask offen, bis der letzte erledigt ist. Der zuerst gewählte steht im Pfad und bestimmt das Profil.
- **„In Listen zeigen“** auf der Seite eines Subtasks legt fest, ob er auch einzeln in Listen und Übersichten steht. Bei vorhandenen Tasks, die zum Subtask werden, ist es an, bei neu getippten aus. „Alle Subtasks einzeln zeigen“ in der Ansicht zeigt auch die übrigen.
- **Beschreibung:** Markdown, speichert von selbst. Checklisten lassen sich direkt abhaken.
- **Verlauf:** Im Menü eines Tasks, siehe [Papierkorb und Verlauf](#papierkorb-und-verlauf).
- **Mehrere auswählen:** In einer Ansicht lange tippen und „Mehrere auswählen“ wählen. Danach genügt ein Tipp je Task.

### Vorlagen und Wiederholung

Eine Vorlage ist selbst kein offener Task. Beim Auslösen entsteht eine Kopie mit allen Subtasks, Zielen und Belohnungen. Eine Vorlage entsteht, wenn du einen Task wiederholst, ihn als Vorlage speicherst oder unter „Listen“ → „Vorlagen“ eine neue anlegst.

Ist beim nächsten Termin die letzte Instanz noch offen, gilt:

| Einstellung | Wirkung |
|---|---|
| **Ersetzen** (Standard) | Die neue kommt, die alte gilt als verpasst |
| **Behalten** | Keine neue, solange eine offen ist |
| **Stapeln** | Verpasste bleiben offen und müssen nachgeholt werden |

Mit „Ab Erledigung zählen“ beginnt der Abstand erst, wenn du fertig bist. Auf der Seite der Vorlage kannst du außerdem das nächste Mal überspringen, im Wiederholungsfenster die Serie pausieren.

#### Auszeit

Für Urlaub oder Krankheit legst du unter „Mehr“ → „Auszeiten“ einen Zeitraum an, auf Wunsch nur für einzelne Profile.

- Wiederholte Tasks entstehen in dieser Zeit nicht und werden danach auch nicht nachgeholt.
- Serien von Vorlagen und Goals reißen nicht. Ein verfehlter Zeitraum mit mindestens einem freien Tag wird übergangen. Das klappt auch nachträglich.
- „Heute“ zeigt die laufende Auszeit, „Beenden“ hört gestern auf. Ein Tipp darauf ändert sie.
- Was trotzdem weiterlaufen soll, etwa Medikamente, bekommt im Wiederholungsfenster „Auch während einer Auszeit“.

#### Vorlagen beim Anlegen

Vorlagen füllen neue Tasks aus. Beispiel Einkaufsliste mit einer Vorlage je Laden:

1. Halte die Liste gedrückt, wähle „Vorlagen …“ und lege mit dem Plus „Lidl“ an.
2. Stelle auf der Seite der Vorlage ein, was jeder Task bekommen soll: Priorität, Termine, Tags, Subtasks, Belohnung und unter „Ort“ den Laden. Lass den Titel leer.
3. Über dem Eingabefeld der Liste steht jetzt der Knopf „Lidl“. Tippe ihn an und gib nur noch die Titel ein. Darunter steht, was die Vorlage ausfüllt.

- Mit leerem Titel bleibt die Vorlage gewählt, bis du den Knopf noch einmal antippst. So legst du mehrere Tasks hintereinander an. Hat sie einen Titel, steht er im Eingabefeld, und sie gilt für einen Task.
- Was du eintippst, geht vor: `Milch p1 !morgen` ändert Priorität und Frist. Eine Liste mit `#` ersetzt die der Vorlage, Tags kommen dazu.
- Vorlagen ohne Liste erscheinen in „Heute“ und den anderen Ansichten. Wiederholte Vorlagen haben keinen Knopf. Über langes Tippen auf das Plus und mit `/Name` erreichst du alle, mit `/Name` auch in Befehlspalette, Benachrichtigung und Textdateien.
- Die Reihenfolge der Knöpfe änderst du durch Ziehen auf der Seite „Vorlagen“ der Liste. Ausblenden kannst du sie je Ansicht unter „Ansicht anpassen“.
- Der neue Task steht für sich. Änderst du die Vorlage später, bleibt er, wie er ist.
- Löst ein Ort, ein NFC-Tag oder ein Zeitplan eine Vorlage ohne Titel aus, heißt der Task wie die Vorlage.

#### Standard Task

Unter „Mehr“ → „Standard Task“ oder ganz oben unter „Vorlagen“ legst du einmal fest, womit jeder neue Task beginnt: Priorität, Termine, Dauer, Erinnerung, Ort, Liste, Tags, Subtasks, Ziele, XP, Skills und Währungen. Er ersetzt die frühere Einstellung „XP für neue Tasks“, dein Wert von dort ist übernommen.

- Was gilt, steht beim Tippen über dem Eingabefeld. Es zählt immer das Genauere: Eingetipptes, dann eine gewählte Vorlage, dann die Vorgaben der Liste, zuletzt der Standard Task. Vorlage und Vorgaben ersetzen ihn ganz.
- Neue Vorlagen und neue Vorgaben einer Liste beginnen als Kopie davon. Vorhandene ändern sich nicht.
- Die geöffnete Ansicht geht vor: In „Heute“ angelegte Tasks sind für heute geplant, und in einer Liste landen sie nur dort, auch wenn der Standard Task etwas anderes sagt.
- Subtasks bekommen weiterhin nur die halben XP ihres Elternteils.
- Jedes Profil kann einen eigenen haben. Bis dahin gilt der des Standardprofils, ohne Listen, Skills und Währungen, die es im anderen Profil nicht gibt.

#### Vorgaben je Liste

Sollen alle neuen Tasks einer Liste gleich beginnen, halte sie gedrückt und wähle „Vorgaben für neue Tasks …“. Was du auf der Seite einstellst, gilt ohne weiteren Knopf für jeden neuen Task dieser Liste: Priorität, Termine, Tags, Subtasks, Ziele, XP, Skills und Währungen. Was davon gilt, steht beim Tippen über dem Eingabefeld. Eingetipptes und eine gewählte Vorlage gehen vor. „Vorgaben entfernen“ steht danach im selben Menü. In der geöffneten Liste erreichst du die Vorgaben auch über „Ansicht anpassen“ (Regler oben rechts). Unterlisten übernehmen die Vorgaben der nächsten Liste darüber. Öffnest du die Vorgaben einer Unterliste, bekommt sie eine eigene Kopie davon, die du ändern kannst. Spätere Änderungen an der Elternliste gelten dort nicht mehr, bis du „Vorgaben entfernen“ wählst.

#### Auslöser

Nur auf Android. „Ort“ gibt den Tasks einen Ort mit, an dem sie erinnern. Etwas anderes ist „Ort als Auslöser“: Dort legt die Vorlage selbst einen Task an. Auf der Seite der Vorlage richtest du „Ort als Auslöser“ (Betreten, Verlassen, Verweilen) oder einen „NFC-Tag“ ein. Orte brauchen den Standortzugriff „Immer“ und reagieren meist erst nach 2 bis 6 Minuten. Ein NFC-Tag kann auch das Tracking-Fenster einer Activity öffnen oder eine Routine starten, über das NFC-Symbol auf ihrer Seite.

**QR- und Barcodes** lösen dasselbe aus wie NFC-Tags. Öffne „Code scannen“ oben in „Heute“ oder „Listen“, in der Befehlspalette oder mit langem Tippen auf das App-Symbol.

- **Nachkaufen:** Scanne den Barcode einer Packung. Beim ersten Mal tippst du ein, was passieren soll, etwa „Milch kaufen“, und wählst die Liste. Ab dann genügt der Scan. Ist der Task noch offen, entsteht kein zweiter. Du kannst mehrere Packungen hintereinander scannen.
- **Eigener QR-Code:** Auf der Seite einer Vorlage, Activity oder Routine zeigt das QR-Symbol einen Code zum Speichern und Ausdrucken. Dort ordnest du auch vorhandene Codes zu oder entfernst sie.
- Gescannt wird in FitTODO. Die Kamera-App des Handys löst nichts aus. Die Bilder bleiben auf dem Gerät.

### Tracking

1. Lege unter „Activities“ eine Activity an und wähle, was sie misst, etwa Zeit und Distanz.
2. Starte sie mit ▶ oder per Swipe nach rechts. Aus einem Task heraus zählt der Eintrag für dessen Ziele.
3. Erfasse Zeit und Werte und tippe auf „Speichern“. „Verwerfen“ löscht die Sitzung.

- **Zeit** läuft auch bei beendeter App richtig weiter. Ein Zeitziel im Task öffnet den Timer mit der Restzeit.
- **Fenster anpassen** (Regler oben rechts im Tracking-Fenster) ordnet Bereiche, blendet sie aus und ändert die Größe.
- **Sätze** schaltest du ein, indem du auf der Seite der Activity auf eine Metrik tippst und „In Sätzen tracken“ wählst. „Satz fertig“ schließt einen Satz ab.
- **Per Sensor zählen (Android):** Das Sensorsymbol an einer Zählmetrik zählt, sobald etwas dem Handy nahekommt, zum Beispiel die Brust bei Liegestützen.
- **Skala, Ja/Nein und Auswahl** sind weitere Arten von Metriken, zum Beispiel Stimmung 😣 bis 😀, Schmerz ja oder nein, Ort Halle oder Draußen. Die Antworten legst du unter „Mehr“ → „Metriken“ fest. Bei einer Skala zählt die Stelle: Der erste Wert ist 1. „Stimmung“ ist schon dabei.
- **Abfragen (Android)** auf der Seite der Activity fragen zu festen Zeiten nach einem Wert, etwa um 21:00 nach der Stimmung. Bei bis zu drei Antworten gibt es Tasten, sonst ein Textfeld mit Vorschlägen. Die Antwort wird zum Eintrag, ohne dass die App aufgeht. Ein Tipp auf die Frage öffnet stattdessen das Fenster zum Nachtragen.
- **Nachtragen** geht über langes Tippen auf die Activity oder über eine Lücke der [Zeitachse](#auswertung). „Ende“ stellt die Zeit ein, umgekehrt verschiebt die Zeit das Ende. Ein Tipp auf einen Eintrag ändert ihn.
- **Werte in der Liste:** Unter jeder Activity steht, was heute zusammenkam, etwa „8432 Schritte“. Das Kalendersymbol oben stellt für alle auf diese Woche, diesen Monat, dieses Jahr, insgesamt oder nur die Namen der Metriken um. Langes Tippen auf eine Activity → „Werte in der Liste“ gibt ihr einen eigenen Zeitraum und blendet Metriken aus. Eine laufende Sitzung zählt erst nach dem Speichern.
- **Goals** auf der Seite der Activity gelten pro Tag, Woche, Monat, Jahr oder insgesamt, ganz ohne Task. „Mindestens“ und „Höchstens“ gehen einzeln oder zusammen als Bereich: höchstens 2 Kaffee, 7 bis 9 h Schlaf. „Nur mit Tag …“ zählt nur Einträge mit diesem Tag.
- **Häufigkeit:** Statt einer Metrik zählt ein Goal auch „Einträge“ oder „Tage“, etwa 3 Tage pro Woche. Mehrere Einträge am selben Tag sind dort einer. Ein „Nein“ zählt nicht.
- **Goals über mehrere Activities** legst du im Bereich „Activities“ unter der Liste an: für einzelne Activities, einen ganzen Ordner, ein Tag oder eine Mischung. Sie stehen auch auf den Seiten der Activities, die dafür zählen. Ein Ordner nimmt später hinzugekommene Activities mit.
- **Prognose:** Unter dem Goal steht, wann es bei diesem Tempo erreicht ist, oder wie viel bis zum Ende zusammenkommt. Bei einer Obergrenze warnt sie, wann sie überschritten wird. Freie Tage zählen nicht mit.
- **Trend:** Die Linie im Diagramm ist der Durchschnitt über 7 Tage, 4 Wochen oder 3 Monate, ohne den laufenden Zeitraum.
- **Schlaf** ist eine eigene Metrik und zählt für den Tag, an dem du aufwachst. Trägst du die Nacht morgens nach, genügt die Dauer. Den Schalter „Zählt für den Tag, an dem es endet“ hat jede Zeit-Metrik unter „Mehr“ → „Metriken“. Eigene Schlaf-Metriken stellst du dort um, frühere Einträge wandern mit.
- **Belohnung für ein Goal:** Das Geschenk am Goal legt XP, Skills und Beträge je Zeitraum fest. Ohne Obergrenze kommen sie, sobald das Goal erreicht ist, mit Obergrenze am Ende des Zeitraums. Korrigierst du einen Eintrag, folgt die Belohnung. Sie gilt ab dem laufenden Zeitraum, nicht rückwirkend.
- **Serie mit Höchstwert:** Ein Tag zählt erst, wenn er vorbei ist. Wird die Grenze überschritten, reißt die Serie sofort. Tage ohne Eintrag gelten bei einer Summe als eingehalten, ab dem ersten Eintrag. „Höchstens 0“ zählt so die Tage seit dem letzten Mal.
- **Mehrere Werte einer Metrik** werden je nach Metrik zusammengefasst: Summe, Höchstwert, Durchschnitt, Minimum oder letzter Wert. Einstellbar unter „Mehr“ → „Metriken“. Der Durchschnitt einer Woche zählt jeden einzelnen Wert gleich, nicht die Tage. Beim Minimum ist der kleinste Wert der Rekord.

### Auswertung

Das Diagrammsymbol oben rechts unter „Activities“ öffnet sie. Jeder Teil und jede gespeicherte Abfrage steht auch in der Befehlspalette. „Jahresübersicht“ und „Zusammenhänge“ gibt es zusätzlich neben „Verlauf“ auf der Seite einer Activity.

- **Verlauf:** Zeiten und Werte nach Tag, Woche, Monat und Jahr.
- **Tag:** Alle Einträge und laufenden Sitzungen auf einer Achse, Gleichzeitiges nebeneinander. Lücken ab 5 Minuten stehen als „frei“ darin. Ein Tipp darauf fragt nach der Activity und trägt mit Anfang und Ende nach. Die Lupen ändern den Maßstab. Tageswerte ohne Uhrzeit, etwa Schritte von Garmin, stehen darüber und füllen keine Lücke.
- **Jahr:** Je dunkler ein Tag, desto mehr. Die Stufen richten sich nach dem Rang, ein einzelner Rekord macht also nicht alle anderen blass. Oben wählst du Activity und Wert.
- **Tasks:** Erledigt, verpasst (von der nächsten Wiederholung ersetzt), verworfen, verschoben, pünktlich und Dauer im Vergleich zur Schätzung. Jede Zahl gibt es je Zeitraum, Liste und Tag. Teilst du etwas, wählst du oben zwischen „Meine“, „Alle“ und dem geteilten Ordner, dann auch nach Personen.
- **Vergleich:** Zwei Werte gegeneinander, etwa Schlaf und Distanz beim Laufen, je Tag, Woche oder Monat. „Zweites am Tag danach“ vergleicht die Nacht mit dem nächsten Tag. „Ohne Eintrag zählt 0“ nimmt auch Tage auf, an denen nur eines erfasst ist. Unter 10 gemeinsamen Tagen warnt die App, statt etwas zu behaupten.
- **SQL:** Eigene Abfragen auf der Datenbank, siehe unten.

#### SQL-Abfragen

„Neue Abfrage“ oder ein Beispiel öffnet den Editor. „Ausführen“ geht auch mit Strg+Enter, der Knopf bricht eine laufende Abfrage ab. Das Symbol mit den Tabellen zeigt alle Namen, ein Tipp fügt einen ein. Das Kopiersymbol legt das Ergebnis so in die Zwischenablage, dass es in eine Tabellenkalkulation passt. Als Säulen oder Linie zeigt die App die erste Spalte als Beschriftung und die erste Zahlenspalte danach als Wert. Bei mehr als 1000 Zeilen fehlt der Rest.

- Eine Abfrage kann nur lesen. Alles andere lehnen die App und die Datenbank ab.
- Gelöschtes bleibt in den Tabellen. Schreib deshalb `deleted = 0` dazu, bei Tasks auch `is_template = 0`.
- Zeitpunkte sind Millisekunden seit 1970 in UTC, lesbar mit `datetime(closed_at / 1000, 'unixepoch', 'localtime')`. Tage wie `entries.day` sind Text der Form `2026-12-31`.
- Werte stehen in Sekunden, Metern, Gramm, Millilitern und Kilojoule.
- Ein Update der App kann Tabellen ändern. Welche es gibt, steht in der [Architektur](docs/ARCHITECTURE.md#2-datenmodell).

### Training

**Satzpause.** Stelle sie nach einem Tipp auf eine Metrik auf der Seite der Activity oder mit der Sanduhr neben „Satz fertig“ ein, zum Beispiel `90` Sekunden, `1:30` oder `2 min`, `0` schaltet sie aus. Nach „Satz fertig“ läuft die Pause, am Ende meldet sich das Handy auch bei gesperrtem Bildschirm. „+30 s“ verlängert sie. „Satz fertig“ gibt es auch in der Benachrichtigung.

**Trainingsmodus.** Das Symbol mit den vier Ecken im Tracking-Fenster zeigt die Sitzung bildschirmfüllend, und das Display bleibt an.

| Bedienung | Wirkung |
|---|---|
| Lauter-Taste | Zählt den ersten Schritt der Schnelltasten dazu |
| Leiser-Taste | „Satz fertig“, in der Satzpause beendet sie die Pause. In einer Routine geht es damit weiter, wenn der Schritt keine feste Zeit hat. Ohne offenen Satz zieht sie ab. Unter „Mehr“ lässt sie sich ganz auf Abziehen stellen |
| Tippen auf einen Wert | Zählt dazu, langes Tippen zieht ab, der Stift gibt ihn direkt ein |
| Tippen auf die Uhr | Start und Pause, bei der Satzpause beendet es sie |

Misst die Activity nichts Zählbares, und überall sonst in der App, regeln die Tasten die Lautstärke.

**Routinen** laufen von selbst durch mehrere Schritte und speichern am Ende je Activity einen Eintrag. Du findest sie unter den Activities.

1. „+ Routine“ öffnet die Auswahl: Zirkel (40 s Arbeit, 20 s Pause), Tabata, Sätze ohne Uhr oder Pomodoro. Tippe die Activities in ihrer Reihenfolge an.
2. Danach änderst du Runden, Vorlauf, Pausen und jeden Schritt. Ein Schritt ohne feste Zeit wartet auf „Weiter“.
3. Starte sie mit ▶, aus der Befehlspalette oder per NFC-Tag.

- Eine Routine läuft auch mit gesperrtem Bildschirm und geschlossener App weiter, sagt die Wechsel an und speichert sich am Ende selbst. In der Benachrichtigung stehen „Pause“ und „Weiter“.
- Wiederholungen und Gewichte trägst du währenddessen ein. In der Pause zählen sie noch für den Satz davor. Ein Gewicht gilt weiter, bis du es änderst.
- Die Zeit eines Schritts steht im Eintrag, wenn die Activity Zeit misst oder sonst nichts erfasst wurde.
- **Für einen Task:** langes Tippen auf den Task → „Routine starten“. Der Schritt „Nur Zeit“ zählt dann direkt für ihn, zum Beispiel als Pomodoro.
- **Intervalle:** langes Tippen auf eine Activity → „Intervalle“ legt eine Routine nur mit ihr an.
- Es spricht und speichert das Gerät, auf dem du gestartet hast. Die anderen zeigen den Stand nur an.

**Ansagen (Android)** nennen in Routinen und im Trainingsmodus Wechsel, Restzeit, das Ende der Pause und erreichte Ziele. Musik wird dafür kurz leiser. Unter „Mehr“ stellst du auf Töne um, schaltest sie ab, änderst die Zeitpunkte oder lässt auch das normale Tracking ansagen. Die Stimme ist die Sprachausgabe von Android.

**Steigern.** Tippe auf der Seite der Activity auf eine Metrik wie Gewicht und trage „Steigern um“ ein. Haben genug Sätze die nötigen Wiederholungen erreicht, schlägt das Tracking-Fenster beim nächsten Mal mehr vor, sonst den Wert vom letzten Mal. Er gilt erst, wenn du darauf tippst.

**Berechnete Werte.** Aus Zeit und Distanz entstehen Pace und auf Wunsch Tempo, aus Wiederholungen und Gewicht Volumen und geschätztes Maximalgewicht. Sie stehen an jedem Eintrag und im Verlauf und lassen sich auf der Seite der Activity unter „Berechnet“ einzeln abschalten. Das Maximalgewicht folgt der Formel von Epley und zählt nur Sätze bis 12 Wiederholungen.

### Belohnungen

1. Lege unter „Belohnung“ über das Plus Währungen, Skills und Rewards an.
2. Stelle bei Tasks unter „Belohnung“ XP, Skills und Beträge ein. Activities bekommen einen „Ertrag“ je Einheit. Ein Exponent über 1 belohnt große Mengen überproportional.
3. Kaufe Rewards im Shop. Sie liegen dann im Inventar, bis du sie einlöst.

Der Preis kann je Kauf um einen Faktor oder festen Aufschlag steigen und ohne Käufe über einige Tage wieder sinken. Öffnest du einen Task wieder, wird seine Belohnung zurückgebucht. Ein Reward kann mehrere Währungen kosten, „Weitere Währung“ fügt eine hinzu. Faktor, Aufschlag und Abkühlung gelten je Währung. Ein leerer Preis zählt nicht.

**Rewards mit Laufzeit:** Trägst du bei einem Reward eine Laufzeit ein, startet Einlösen gleich einen Timer. Am Ende meldet sich das Handy. Löst du ihn noch einmal ein, während er läuft, wird er länger. Mit einer Activity unter „Zeit zählt für“ entsteht beim Speichern ein Eintrag, sonst bleibt nichts zurück.

**Ertrag je Tag:** Halte ein Tag gedrückt, um ihm einen Ertrag zu geben, etwa 1 XP pro Minute für den Skill „Mathe“. Er kommt zum Ertrag der Activity dazu, wenn der Eintrag das Tag trägt. Tasks ohne eigenen Skill geben ihre XP den Skills ihrer Tags.

**Level-Up-Belohnungen:** Über das Plus unter „Belohnung“ oder langes Tippen auf einen Skill legst du fest, was ein neues Level bringt: einen Betrag einer Währung oder einen Reward, der dann im Inventar liegt.

- Sie gelten für das Gesamtlevel, für einen Skill oder für jeden Skill einzeln. Mehrere nebeneinander zählen zusammen.
- **Skalieren:** „Faktor“ und „Aufschlag“ wirken je Schritt. 10 Münzen mit Faktor 1,1 ergeben 10, 11, 12, 13 und so weiter. Die nächsten Beträge stehen im Fenster.
- „Ab Level“, „Alle … Level“ und „Bis Level“ schränken ein, etwa alle 5 Level ein Kinoabend. Mit gleichem „Ab“ und „Bis“ gibt es sie genau einmal.
- Sie zählt ab dem Speichern. „Auch für schon erreichte Level“ zahlt die früheren nach, jedes nur einmal.
- Fällt ein Level wieder, etwa weil du einen Task wieder öffnest, wird die Belohnung zurückgenommen. Eingelöste Rewards bleiben. Änderst du die Belohnung oder die Levelkurve, bleibt alles bisher Erhaltene.
- Geschenkte Rewards erhöhen den Preis im Shop nicht und verbrauchen keine Stückzahl.

**Kleine Beträge:** XP und Währungen gehen auch mit Nachkommastellen, etwa 0,005 XP je Schritt. Sie zählen sofort. Im Verlauf eines Skills oder einer Währung steht aber erst etwas, wenn 1 zusammengekommen ist.

**Kredit:** Halte eine Währung gedrückt und lege unter „Kredit …“ fest, wie weit sie beim Kaufen unter null fallen darf. Neue Erträge gleichen die Schulden aus. Zinsen gibt es nicht.

**Sortieren** (Pfeile oben rechts) zeigt überall Griffe:

- „Bereiche“ legt fest, in welcher Reihenfolge Inventar, Shop, Level Up, Skills und Währungen erscheinen.
- Rewards, Skills und Währungen ziehst du an ihren Platz. Das Inventar folgt derselben Reihenfolge wie der Shop.
- Unter einem Ordner abgelegt, landet ein Element darin, unter „Ohne Ordner“ verlässt es ihn. Ordner selbst lassen sich auch ziehen.
- Neben dem Level stehen nur die ersten drei Währungen.

### Gemeinsam nutzen

Einen Ordner unter „Listen“ oder ein ganzes Profil teilst du mit anderen über einen eigenen Syncthing-Ordner. Ein Konto oder Server ist nicht nötig, alle brauchen die App in derselben Version.

**Teilen**

1. Teile in Syncthing einen leeren Ordner mit der anderen Person. Nimm nicht deinen privaten Sync-Ordner.
2. Halte den Ordner unter „Listen“ gedrückt → „Teilen …“, oder öffne ein Profil → „Teilen …“. Gib deinen Namen ein und wähle den Syncthing-Ordner. Das Standardprofil bleibt privat.
3. Die andere Person wählt „Mehr“ → „Geteiltem Ordner beitreten …“ oder hält „Neuer Ordner“ unter „Listen“ gedrückt, wählt denselben Ordner und gibt ihren Namen ein.

Auf deinen weiteren Geräten erscheint alles über deinen privaten Abgleich von selbst. Wählst du auch dort den geteilten Ordner, gleicht jedes Gerät direkt ab. Ohne privaten Abgleich trittst du mit demselben Namen bei, dann zählen beide Geräte als eine Person.

**Zuweisen und erledigen:** Auf der Task-Seite, im Aktionsmenü, in der Mehrfachauswahl oder mit `&Anna`. „Heute“ und Erinnerungen zeigen nur, was dir oder niemandem zugewiesen ist. Wer abhakt, steht unter „Erledigt von“. Das lässt sich ändern, auch auf mehrere.

**Belohnung:** Die Seite des Ordners legt fest, ob nur die Erledigenden, die Zugewiesenen oder alle sie bekommen, ein Task kann davon abweichen. Jede Person bekommt sie ganz. Was vor deinem Beitritt erledigt war, zählt nicht.

**Währungen und Skills in geteilten Ordnern** ordnet jede Person eigenen zu, bei gleichem Namen von selbst. Das änderst du auf der Seite des Ordners unter „Nur für dich“, ebenso die Meldungen und ob die anderen deine getrackte Zeit sehen.

**In geteilten Profilen** können Währungen, Skills und Rewards für alle sein. Beim Anlegen fragt die App. Vorhandene gibst du mit langem Tippen frei, auf Wunsch ab null. Was privat bleibt, sieht niemand, auch wenn es an einem geteilten Task hängt. Jede Person hat ihren eigenen Stand. „Gemeinsame Kasse“ oder „Gemeinsames Level“ zählt alle zusammen. Ein Tipp auf die Währung zeigt den Stand jeder Person.

**Statistik je Person** öffnet das Diagrammsymbol auf der Seite des Ordners, auch über die Befehlspalette. Ein Tipp auf eine Person zeigt nur sie.

**Verlassen** geht auf der Seite des Ordners: mit einer privaten Kopie, ohne, oder für alle löschen. Die anderen sehen dich dann als „Nicht mehr dabei“. Löschst du für alle, bekommen sie eine Meldung und finden alles im Papierkorb. Activities, Einträge, Ziele und Goals werden nie geteilt.

### Suchen, filtern, ordnen

- **Suche:** Die Lupe findet Text in Titel und Beschreibung und filtert nach Status, Termin, Priorität, Listen, Tags und Activity. Das Lesezeichen speichert den Filter als Ansicht unter „Listen“.
- **Ansicht anpassen** (Regler oben rechts): Sortierung, Subtasks, Erledigte, kompakte Zeilen und welche Angaben sichtbar sind. Das gilt je Ansicht.
- **Lockere oder kompakte Ansicht** (Linien oben rechts unter „Listen“, „Activities“ und „Belohnung“): schaltet die Zeilen um, jeder Bereich für sich. Für die Tasks einer Liste gibt es „Kompakt“ unter „Ansicht anpassen“.
- **Sortieren** (Pfeile oben rechts unter „Listen“, „Activities“ und „Belohnung“) zeigt Griffe, an denen du Listen, eigene Ansichten, Activities, Routinen und Ordner an ihren Platz ziehst. Unter einem Ordner abgelegt, landet etwas darin, unter „Ohne Ordner“ verlässt es ihn. Eine Liste nimmt ihre Unterlisten mit. Eine Unterliste bleibt in ihrer Liste, zum Umhängen gibt es „Verschieben …“ beim langen Tippen.
- **Ordner** gibt es für Listen, Activities, Rewards und Skills. Ein Tipp klappt sie auf und zu.
- **Tags** gelten für Tasks, Activities und Einträge. Der Verlauf schlüsselt eine Activity danach auf, etwa Lernen nach Fächern.
- **Profile** trennen Bereiche wie privat und Arbeit. Tasks, Listen und Ansichten gehören zu einem Profil. Activities, Skills, Währungen und Rewards lassen sich teilen. Das Profilsymbol erscheint ab dem zweiten Profil.

### Außerhalb der App (Android)

- **Widgets „Heute“ und „Liste oder Ansicht“:** Der Kreis hakt ab, der Titel öffnet den Task, das Plus legt einen neuen darin an.
- **Widget „Goal“:** Stand, Balken und Serie. Ein Tipp öffnet die Activity, bei mehreren den Bereich „Activities“.
- **Widget „Activity“:** Startet, pausiert und speichert, ohne die App zu öffnen. Ohne Zeitmessung zählt die Taste den ersten Schritt der Schnelltasten. Ein Tipp daneben öffnet das Tracking-Fenster.
- Was ein Widget zeigt, wählst du beim Ablegen. Ab Android 12 änderst du es später mit langem Tippen auf das Widget.
- **Kachel „Neuer Task“** in den Schnelleinstellungen öffnet das Eingabefeld. Du musst sie dort einmal über „Bearbeiten“ hinzufügen.
- **Langes Tippen auf das App-Symbol** bietet „Neuer Task“, „Code scannen“ und die drei zuletzt getrackten Activities.
- **Schnelleingabe** („Mehr“ → „Schnelleingabe“): eine stille, dauerhafte Benachrichtigung mit Textfeld für Tasks und Einträge. Ab Android 14 lässt sie sich wegwischen und kommt beim nächsten Lauf im Hintergrund oder beim Öffnen der App wieder.
- **App-Icon:** Schaltest du im Launcher „Themen-Icons“ ein (ab Android 13), nimmt es die Farben des Hintergrundbilds an.
- **Teilen-Menü:** „Als Task ablegen“ legt Text oder Links unter „Ohne Liste“ ab, ohne die App zu öffnen.
- **Erinnerungen** haben die Taste „Erledigt“ und eine oder zwei Schlummerzeiten, ab Werk 10 min und 1 h.
- **Laufende Sitzung:** Die Benachrichtigung bietet Pause, Speichern und bei Zählmetriken eine Plus-Taste, mit Sätzen auch „Satz fertig“. Bei einer Routine zeigt sie den Schritt und seine Restzeit. Ab Android 16 erscheint sie als Live Update in der Statusleiste und auf dem Sperrbildschirm.

### Wichtige Einstellungen

| Unter „Mehr“ | Standard |
|---|---|
| Neuer Tag beginnt um | 0:00, bis 6:00 einstellbar |
| Offene Subtasks beim Abhaken | Fragen |
| Erledigte archivieren nach | 7 Tagen, danach nur noch in „Erledigt“ und der Suche |
| Uhrzeit für ganze Tage (Erinnerungen) | 09:00 |
| Schlummerzeiten | 10 min und 1 h |
| Ansagen | Sprache, in Routinen und im Trainingsmodus |
| Restzeit ansagen bei | 1 min und 10 s |
| Leiser-Taste im Trainingsmodus | Satz fertig |
| Schnelleingabe (Android) | Aus, gilt nur für dieses Gerät |
| Standard Task | 10 XP, sonst leer. Langes Tippen setzt ihn zurück |
| Belohnungen → Erweitert | Levelkurve ändern, XP von Hand anpassen |

## Abgleich und Backup

**Einrichten**

1. Teile mit [Syncthing](https://syncthing.net) einen leeren Ordner zwischen deinen Geräten.
2. Wähle ihn auf jedem Gerät unter „Mehr“ → „Ordner wählen …“. Android fragt dabei nach dem Zugriff auf alle Dateien.
3. Gib den Geräten unter „Name dieses Geräts“ verständliche Namen.

Im selben Ordner kannst du [Tasks aus Textdateien](#tasks-aus-textdateien) anlegen.

Jedes Gerät schreibt nur in seinen eigenen Unterordner, deshalb gibt es keine Dateikonflikte. Ändern zwei Geräte dasselbe Feld, gewinnt die jüngere Änderung. Bei offener App wird alle 15 Sekunden gelesen, auf Android im Hintergrund etwa alle 15 Minuten. Halte die App auf allen Geräten auf demselben Stand: Daten einer neueren Version liest eine ältere erst nach dem Update ein.

**Backup**

- „Backup speichern …“ schreibt den Gesamtstand in eine `.jsonl`-Datei. „Automatisches Backup …“ erledigt das täglich, wöchentlich oder monatlich und behält die letzten 3 bis 30 Dateien.
- „Backup einspielen …“ setzt **alle abgeglichenen Geräte** auf den Stand der Datei zurück. Ein Backup einer leeren App leert sie alle.
- [Geteiltes](#gemeinsam-nutzen) bleibt dabei, wie es ist. „Auch Geteiltes zurücksetzen“ setzt es bei allen Personen zurück.
- Zugangsschlüssel der Verbindungen stehen in keinem Backup und werden nicht abgeglichen.
- „Einzelnes aus Backup holen …“ bringt eine Liste, einen Task, eine Activity oder anderes zurück, mit allem, was darin ist. Alles andere bleibt, wie es ist. Zuerst kommt nur, was fehlt. „Auch Geändertes zurücksetzen“ stellt zusätzlich Vorhandenes auf den Stand des Backups.

### Papierkorb und Verlauf

- **Papierkorb** („Mehr“ → „Papierkorb“): alles Gelöschte, das jüngste zuerst. Er leert sich nie. Ein Tipp holt etwas zurück, einen Task mit Subtasks, Zielen und Einträgen, eine Liste mit den Tasks, die darin lagen.
- **Verlauf** (langes Tippen auf einen Task oder das Menü auf seiner Seite): welches Feld wann auf welchem Gerät geändert wurde. Der Pfeil rechts nimmt genau diese Änderung zurück, auch wenn danach andere kamen. Mehrere Änderungen an einem Feld innerhalb einer Minute gelten als eine.

### Export

- „Exportieren …“ schreibt eine Datei zum Auswerten (CSV, JSON, Markdown). Sie lässt sich nicht wieder einspielen.
- „Automatischer Export …“ hält Dateien in einem Ordner aktuell, stündlich, täglich oder wöchentlich und nur nach einer Änderung. Sie liegen im Unterordner `FitTODO`. Änderungen darin überschreibt der nächste Export.

| Format | Dateien |
|---|---|
| Markdown | `Tasks.md` mit allen offenen Tasks nach Listen, lesbar für das [Tasks-Plugin von Obsidian](https://publish.obsidian.md/tasks/), und `Tagebuch/2026-12.md` je Monat mit Erledigtem und Einträgen |
| CSV | `Tasks.csv` und `Einträge.csv`, für Excel |
| JSON | `fittodo.json` mit Tasks und Einträgen |

### Geräte

Unter „Mehr“ → „Geräte“ steht, wann jedes Gerät zuletzt da war, welche Version seine Daten haben und welche Dateien noch nicht gelesen sind. Schweigt eines drei Tage oder passt die Version nicht, meldet FitTODO das in „Heute“ und mit einer Benachrichtigung. Die Zahl der Tage ist einstellbar. „Probleme melden“ schaltest du bei Geräten aus, die du nicht mehr nutzt.

**Packs** geben ausgewählte Listen, Vorlagen, Activities, Routinen, Skills und Rewards als Datei weiter. Einträge, Guthaben und Orte sind nie dabei. Ein zweiter Import legt nichts doppelt an.

## Verbindungen

Unter „Mehr“ → „Verbindungen“. Nach dem Verbinden ordnest du jeden Wert von Hand einer Activity und Metrik zu, erst dann entstehen Einträge. Dasselbe Training aus mehreren Quellen wird zusammengeführt. Garmin und Strava brauchst du nur auf einem Gerät zu verbinden.

| Dienst | Zugang |
|---|---|
| **Health Connect** | Freigabe auf dem Handy |
| **Garmin** | Persönlicher API-Schlüssel aus Garmin Connect, 30 Tage bis ein Jahr gültig |
| **Bildschirmzeit** | „Nutzungsdatenzugriff“ in den Einstellungen von Android |
| **Strava** | Eigene API-Anwendung mit Client-ID und Client-Secret. Als „Authorization Callback Domain“ `localhost` eintragen. Neue Entwickler brauchen ein Strava-Abo |

**Bildschirmzeit** liefert je Tag, wie lange jede App vorne war, dazu „Alle Apps“. Ordnest du mehrere Apps derselben Activity zu, etwa „Social Media“, zählen sie zusammen. Mit einem Goal „Höchstens 1 h“ misst sich das Limit selbst. Verbinde jedes Handy einzeln, ihre Zeiten werden addiert. Android merkt sich die Nutzung nur etwa eine Woche, weiter zurück reicht der erste Abruf nicht. Startbildschirm und Systemoberfläche zählen nicht. Der Name einer App und ihre Zeit gelangen nur bei zugeordneten Apps in den Abgleich.

**Abruf:** FitTODO fragt beim Öffnen und im Hintergrund nach, bei Garmin höchstens alle drei Stunden, bei den anderen alle zehn Minuten. Der Pfeil bei „Verbunden“ holt sofort, was neu ist. **Lange drücken** ruft alles seit „Daten ab“ noch einmal ab. Meldet ein Dienst zu viele Abrufe, steht dort, ab wann FitTODO es wieder versucht. Bis dahin ist der Pfeil gesperrt, denn weitere Versuche verlängern die Sperre meist nur.

Mit echten Garmin- und Strava-Konten ist der Import noch nicht geprüft.

**Was ins Netz geht:** Abrufe der verbundenen Dienste und Kartenkacheln von OpenStreetMap beim Bearbeiten von Orten. Im Browser werden zusätzlich Emojis nachgeladen.

## Entwicklung

```powershell
dart run tool/check.dart           # Format, Analyse und alle Tests
dart run tool/emulator.dart        # Abläufe am laufenden Emulator, braucht Maestro
flutter test test/load.dart        # Leistung mit 10.000 Tasks und 100.000 Einträgen
dart run build_runner build        # nach Änderungen an lib/data/db.dart
```

```text
lib/
├─ core/       Reines Dart: Termine, Wiederholung, Einheiten, Kurzsyntax
├─ data/       Datenbank (drift/SQLite), Schreibweg, Abgleich, Anwendungsfälle
├─ platform/   Benachrichtigungen, Widgets, Orte, Verbindungen, Hintergrund
└─ ui/         Seiten und Widgets (Riverpod)
assets/packs/  Mitgelieferte Packs
assets/icon/   Vorlagen der App-Icons
test/          Unit- und Widget-Tests
tool/          check.dart, web.dart und die Abläufe für den Emulator
```

| Dokument | Inhalt |
|---|---|
| [AGENTS.md](AGENTS.md) | Regeln für Code, Tests und Git, Befehle, geprüfte Flutter-Revision |
| [docs/ROADMAP.md](docs/ROADMAP.md) | Meilensteine und offene Punkte |
| [docs/FEATURES.md](docs/FEATURES.md) | Umfang und Rang jedes Features |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | Begriffe, Datenmodell, Abgleich |
| [docs/REFERENCES.md](docs/REFERENCES.md) | Erkenntnisse aus Vorbildern und Diensten |

## Fehlersuche

| Problem | Abhilfe |
|---|---|
| Erinnerungen fehlen oder kommen zu spät | „Mehr“ → „Berechtigungen“ prüfen, „Akku nicht einschränken“ erlauben. Herstellertipps stehen auf [dontkillmyapp.com](https://dontkillmyapp.com) |
| Der Sperrbildschirm zeigt „Pause vorbei“, aber keine laufende Sitzung | Bis Android 15 blendet er lautlose Benachrichtigungen je nach Einstellung aus. Erlaube sie in den Einstellungen von Android unter „Benachrichtigungen“ → „Benachrichtigungen auf dem Sperrbildschirm“ |
| Beim Training wird nichts angesagt | „Mehr“ → „Ansagen“ prüfen und die Medienlautstärke erhöhen. In den Einstellungen von Android muss unter „Text-in-Sprache“ eine deutsche Stimme installiert sein |
| Unklar, was im Hintergrund passiert | „Mehr“ → „Diagnose“ zeigt geplante Benachrichtigungen, überwachte Orte und das Protokoll |
| Ein Widget bleibt bei „Wird geladen …“ | Die App einmal öffnen, danach aktualisiert es sich selbst |
| APK lässt sich nicht über die alte installieren | Anderer Signaturschlüssel. Backup speichern, App deinstallieren, neu installieren, Backup einspielen |
| „Seit 3 Tagen nichts von …“ | Auf beiden Geräten prüfen, ob Syncthing läuft und den Ordner abgleicht. Dann FitTODO dort einmal öffnen |
| „… hat eine ältere Version“ | Die App auf diesem Gerät aktualisieren. Bis dahin liest es neuere Daten nicht ein |
| Etwas ist verschwunden | „Mehr“ → „Papierkorb“, sonst „Einzelnes aus Backup holen …“ |
| Browser zeigt nach einem Neustart keinen Abgleich | Einmal in die App klicken und den Ordnerzugriff erneut erlauben |
| Browserdaten gelöscht | Den Ordner erneut wählen, der Abgleich holt alles zurück. Ohne Ordner hilft nur ein Backup |
| Pub oder Analyse scheitert nach einem Flutter-Update | Auf die geprüfte Revision aus [AGENTS.md](AGENTS.md#befehle) zurückgehen |
