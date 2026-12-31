# Roadmap

Stand: 31.12.2026. IDs verweisen auf [FEATURES.md](FEATURES.md).

- Jeder Meilenstein endet mit einer lauffähigen App und wird auf einem eigenen Branch entwickelt.
- **Base** umfasst M0 bis M5. Die Reihenfolge danach lässt sich tauschen.
- Abgehakt ist nur, was geprüft wurde.
- *Kursiv* sind geplante Meilensteine in der Reihenfolge der Umsetzung, siehe [Geplant](#geplant).

| Meilenstein | Inhalt |
|---|---|
| M0 | Gerüst, Datenbank, Sync-Kern |
| M1 | Tasks und Listen |
| M2 | Termine, Dringlichkeit, Quick Add |
| M3 | Activities und Tracking |
| M4 | Ziele in Tasks, Templates, Wiederholung |
| **M5** | Sync-Ordner, Backup, Platzhalter: **Base fertig** |
| M6 | Erinnerungen und Android |
| M7 | Belohnungen und Skills |
| M8 | Mächtige Bedienung |
| M9 | Goals und Statistik |
| M10 | Geofence, NFC, Sensor |
| M11 | Profile |
| M12 | Verbindungen: Health Connect, Garmin, Strava |
| M13 | Tags, Packs, Live Updates, Browser-Version |
| M14 | Tastatur, Eingangsdatei, Ort am Task, Grenzen für Goals |
| M18 | Schneller Zugriff auf Android |
| M16 | Training: Satzpausen, Routinen, Ansagen, Trainingsmodus |
| M22 | Änderungswünsche vom 28.12.2026 |
| M23 | Änderungswünsche vom 29.12.2026 |
| M17 | Goals und Motivation |
| M20 | Daten und Sicherheit |
| M24 | Änderungswünsche vom 30.12.2026 |
| M21 | Auswertung |
| M25 | Level-Up-Belohnungen und Standard Task |
| M26 | Geteilte Ordner und Profile |

## Base

### M0: Gerüst und Sync-Kern

**Features:** PLT-01, SYN-01, SYN-02, SYN-06, UIX-01, UIX-05, UIX-12

- [x] `dart run tool/check.dart` ist grün.
- [x] Die App startet auf Android in Hell und Dunkel.
- [x] Test: Drei simulierte Geräte mit zufälligen Änderungen enden bei beliebiger Reihenfolge im selben Zustand.
- [x] Test: Rückgängig stellt jede Änderung wieder her.

### M1: Tasks und Listen

**Features:** TSK-01, TSK-02, TSK-03, TSK-05, TSK-07, LST-01, LST-02, LST-03, LST-04, UIX-02, UIX-03, UIX-09, INP-07

- [x] Fünf Ebenen Subtasks lassen sich anlegen und umhängen. Ein Kreis wird verhindert.
- [x] Listen lassen sich verschachteln, ein Task kann in mehreren Listen liegen.
- [x] „Nicht zugeordnet“ zeigt Tasks ohne Liste, Subtasks sind per Filter einblendbar.
- [x] Swipe und langes Tippen wirken in allen Listen gleich, jede Änderung lässt sich rückgängig machen.
- [x] Langes Tippen auf ein Symbol öffnet die Symbolauswahl.
- [x] Die Beschreibung speichert ohne Knopf und zeigt Markdown formatiert.

### M2: Termine, Dringlichkeit, Quick Add

**Features:** DAT-01, DAT-02, DAT-03, DAT-05, DAT-08, DAT-09, LST-06, LST-07, INP-01

- [x] Beginn, geplanter Start, geplantes Ende und Fälligkeit sind unabhängig setzbar, mit und ohne Uhrzeit.
- [x] „Heute“ zeigt Geplantes, Fälliges und Überfälliges. Noch nicht begonnene Tasks fehlen dort.
- [x] Die Leiste am rechten Rand zeigt die Dringlichkeit, nach ihr lässt sich sortieren.
- [x] Mehrere Tasks lassen sich anlegen, ohne die Tastatur zu schließen.

### M3: Activities und Tracking

**Features:** ACT-01, ACT-02, ACT-03, ACT-06, TRK-01, TRK-02, TRK-03, TRK-04, TRK-06, TRK-08, TRK-09, TRK-10, PLT-02

- [x] „Laufen“ mit Zeit und Distanz und „Küche putzen“ mit Anzahl sind ohne Task trackbar.
- [x] Die Stoppuhr läuft bei beendeter App weiter.
- [x] Der Timer meldet sich bei beendeter App. Mit Überlauf zählt er über null weiter.
- [x] Schnelltasten, Modus und Anzeigeeinheit sind einstellbar, eigene Metriken anlegbar.
- [x] Einträge lassen sich nachtragen, ändern und löschen.

### M4: Ziele, Templates und Wiederholung

**Features:** ACT-05, ACT-09, TRK-05, TSK-04, TSK-06, TSK-10, TPL-01, TPL-02, TPL-03, TPL-04, TPL-05, TPL-08, TPL-10, DAT-04, LST-05, INP-02

- [x] „30 min laufen“ öffnet den Timer mit der Restzeit, auch wenn sonst die Stoppuhr eingestellt ist.
- [x] Fremde Einträge zählen nur bei eingeschaltetem Schalter. Mit „stapeln“ erscheint die Warnung.
- [x] Dein Beispiel funktioniert: wöchentlich, Beginn Montag, geplant Dienstag, fällig Freitag.
- [x] Ersetzen, Behalten und Stapeln verhalten sich wie in ARCHITECTURE.md beschrieben, auch nach Tagen ohne App-Start.
- [x] Tests decken Monatsende, Schaltjahr, n-ten Wochentag und Tageswechsel ab.
- [x] Die Kurzsyntax setzt Termin, Fälligkeit, Priorität, Liste und Wiederholung.

### M5: Sync-Ordner, Backup, Platzhalter

**Features:** SYN-03, SYN-05, SYN-07, PLT-05, INT-01

- [x] Zwei App-Installationen gleichen sich über einen Ordner ab.
- [x] Halbe Dateien und Konfliktkopien führen weder zu Absturz noch zu Datenverlust.
- [x] Verdichten verkleinert den Ordner, ein neues Gerät erreicht denselben Stand.
- [x] Ein Backup lässt sich vollständig wiederherstellen, eine beschädigte Datei wird abgelehnt.
- [ ] Die Windows-App startet und gleicht mit Android ab. **Offen:** Der Bau braucht Visual Studio mit C++ und den Entwicklermodus. Geprüft ist bisher nur der Abgleich selbst, zwischen Emulator und dem App-Kern unter Windows.
- [x] Verbindungen sind schaltbar und klar als Platzhalter erkennbar.

## Nach Base

### M6: Erinnerungen und Android

**Features:** DAT-06, DAT-07, PLT-03, PLT-04, PLT-09, INP-05, INP-10, TRK-11, TRK-18, ACT-11, SYN-15

- [x] Erinnerungen kommen auch nach einem Neustart, „Erledigt“ und „Schlummern“ wirken ohne App-Start.
- [x] Ein geteilter Link landet in „Nicht zugeordnet“, ohne dass die App in den Vordergrund kommt.
- [x] Das Widget zeigt „Heute“ und öffnet Quick Add.
- [x] Ein Task vom PC erinnert auf dem Handy, ohne dass die App dort geöffnet war. Den Lauf im Hintergrund habe ich am Emulator von Hand angestoßen, im Alltag bestimmt Android den Zeitpunkt.

### M7: Belohnungen und Skills

**Features:** RPG-01, RPG-02, RPG-03, RPG-04, RPG-05, RPG-06, RPG-07, RPG-08, RPG-09, RPG-10, RPG-11, RPG-12

- [x] Ein einzelner Slider pro Task bestimmt die XP.
- [x] Wieder geöffnete Tasks buchen alles zurück.
- [x] Mit 10 pro km und Exponent 1,2 bringen 5 km 68 und 10 km 158.
- [x] Mit Grundpreis 100 und Faktor 1,1 kosten vier Käufe 100, 110, 121 und 133.
- [x] Käufe landen im Inventar und werden dort eingelöst.

### M8: Mächtige Bedienung

**Features:** INP-03, INP-04, INP-08, INP-14, UIX-04, UIX-06, TSK-08, TSK-09, TSK-11, TSK-14, LST-08, LST-09, LST-10, LST-15, TRK-07, TPL-09, TPL-14

- [x] „Laufen 30min 5km“ legt einen Task mit beiden Zielen an.
- [x] Filter lassen sich als Ansicht speichern, die Suche findet Titel und Beschreibung.
- [x] Markdown ist beim Schreiben formatiert.

### M9: Goals und Statistik

**Features:** ACT-07, ACT-08, STA-01, STA-02, STA-03, SYN-04, SYN-12

- [x] Ein Lauf zählt zugleich für ein Wochen- und ein Monats-Goal.
- [x] 3 × 12 mit 20 kg ist ein Eintrag mit drei Sätzen.
- [x] Summen im Verlauf stimmen mit den Einträgen überein.

### M10: Geofence, NFC, Sensor

**Features:** TPL-06, TPL-07, TPL-12, TRK-21

- [x] Betreten eines Orts löst bei beendeter App aus, auch nach einem Neustart. Geprüft am Emulator mit simulierter Position.
- [x] Ein NFC-Tag öffnet das Tracking-Fenster oder löst ein Template aus. Geprüft mit simuliertem Lesen. **Offen:** das Beschreiben eines echten Tags, der Emulator hat kein NFC.
- [x] Der Näherungssensor zählt Liegestütze. Geprüft mit dem simulierten Sensor, noch nicht mit echten Liegestützen.

### M11: Profile

**Features:** PRF-01, PRF-02, PRF-03

- [x] Vorhandene Daten liegen unverändert im Standardprofil. Geprüft am Emulator mit einem Update über den Stand von M10.
- [x] Skills, Währungen und Activities lassen sich einzeln teilen. Rewards ebenso.

### M12: Verbindungen

**Features:** INT-02, INT-03, INT-04, INT-06, INT-07

- [x] Jede Statistik lässt sich von Hand einer Metrik zuordnen. Geprüft am Emulator mit echtem Health Connect und nachgestellten Servern für Garmin und Strava, mit echten Konten noch nicht.
- [x] Zweimaliger Import legt nichts doppelt an. Dasselbe Training aus mehreren Quellen oder von Hand ergibt einen Eintrag.

### M13: Tags, Packs, Live Updates, Browser

**Features:** RPG-14, LST-11, LST-14, LST-17, SYN-16, TRK-12, PLT-10

Der Branch baut auf M12 auf, weil sein Datenbankschema (Version 9) auf dem von M12 aufsetzt.

- [x] XP lassen sich je Skill anpassen, ohne den Verlauf zu ändern.
- [x] Eine Activity wie Lernen zeigt im Verlauf ihre Fächer einzeln. Vorhandene Daten überstehen das Update, geprüft am Emulator über den Stand von M12.
- [x] Ein Pack aus einem Profil lässt sich in ein anderes importieren, auch zweimal, ohne Doppeltes. Ein Import lässt sich zurücknehmen.
- [x] Die Browser-Version gleicht in beide Richtungen mit einem nativen Gerät ab. Geprüft mit einem Ordner im Speicher des Browsers und seinen Dateien.
- [ ] Der Ordnerdialog von Chrome oder Edge öffnet den echten Syncthing-Ordner und behält den Zugriff nach einem Neustart.
- [x] Die laufende Sitzung erscheint auf einem Gerät ab Android 16 als Chip. Geprüft auf einem Smartphone mit Android 17: laufend, pausiert und mit Fortschritt zum Ziel.
- [x] Listen, Activities, Rewards und Skills lassen sich in Ordner legen. Vorhandene Daten überstehen das Update auf Schema 10, geprüft am Emulator.
- [x] Ein von Hand in „Heute“ gelegter Task behält seine Termine und bleibt auch an den Folgetagen dort.

### M14: Tastatur, Eingang, Orte, Grenzen

**Features:** ACT-14, ACT-15, DAT-13, INP-15, UIX-13, UIX-14, UIX-15

- [x] „Höchstens 2 Kaffee“ und „7 bis 9 h Schlaf“ sind Goals mit Serie. Vorhandene Goals überstehen das Update auf Schema 12.
- [x] Verlauf, Goals und Ziele im Task zeigen bei Durchschnitt, Minimum und letztem Wert dieselbe Zahl.
- [x] Eine Zeile in `eingang/notiz.txt` wird auf zwei Geräten zu einem einzigen Task, auch wenn er auf dem einen schon erledigt ist.
- [x] Strg+K öffnet Listen, Activities und Tasks, startet Aktionen und legt Tasks an. Rechtsklick öffnet jedes Menü, das langes Tippen öffnet.
- [x] Ein offener Task erinnert beim Betreten eines Orts, auch bei beendeter App, und schweigt nach dem Erledigen. Am Emulator mit Android 15 geprüft.
- [x] Eine Datei im Eingang wird bei offener App und im Hintergrund gelesen. Am Emulator mit Android 15 geprüft.
- [ ] Beides auf einem echten Handy, die Datei kommt über Syncthing.

### M18: Schneller Zugriff auf Android

**Features:** INP-11, INP-16, INP-17, INP-18, DAT-16, ACT-16, ACT-21, INT-12

- [x] Ein Task entsteht über die Kachel, das App-Symbol und das Textfeld in der Benachrichtigung, jeweils mit Kurzsyntax. Am Emulator mit Android 15 geprüft, bei offener und beendeter App.
- [x] „Laufen 5km 30min gestern“ wird ein Eintrag von gestern.
- [x] Je ein Widget zeigt eine eigene Ansicht, den Stand eines Goals und den Schnellstart einer Activity. Sie stimmen auch nach einem Abgleich im Hintergrund. Am Emulator mit Android 15 geprüft.
- [x] Um 21 Uhr fragt eine Benachrichtigung nach der Stimmung. Die Antwort wird ein Eintrag, ohne dass die App aufgeht. Am Emulator mit Android 15 geprüft, mit einer anderen Uhrzeit.
- [x] Eine hartnäckige Erinnerung kommt wieder, bis der Task erledigt ist, auch nach dem Wegwischen und nach einem Neustart. Neustart nur am Emulator geprüft.
- [x] Die Nutzungszeit einer App zählt für ein Goal mit „Höchstens“. Zwei Handys zählen zusammen und nichts doppelt. Zwei Handys nur im Test geprüft.
- [x] Kachel, Schnelleingabe, Abfrage, hartnäckige Erinnerung und Bildschirmzeit auf einem echten Handy mit Android 17, das Update von Schema 12 ebenso.
- [ ] Widgets auf einem echten Handy, hartnäckige Erinnerung über Nacht ohne Ladekabel.

### M16: Training

**Features:** TRK-14, TRK-15, TRK-20, TRK-22, TRK-24, ACT-13, ACT-17

- [x] Nach „Satz fertig“ läuft der Pausen-Timer und meldet sich auch bei gesperrtem Bildschirm.
- [x] Ein Zirkel aus drei Activities mit 40 s Arbeit und 20 s Pause läuft ohne Berührung durch, sagt Wechsel an und speichert je Activity einen Eintrag.
- [x] Im Trainingsmodus zählt die Lautstärketaste, außerhalb regelt sie die Lautstärke.
- [x] 5 km in 25 min ergeben 5:00 min/km, 3 × 12 mit 20 kg ein Volumen von 720 kg.
- [x] Nach drei vollen Sätzen schlägt das Fenster 2,5 kg mehr vor. Übernommen wird der Wert erst mit einem Tipp.
- [x] Vorhandene Daten überstehen das Update auf Schema 14.

Geprüft am Emulator mit Android 15 und am 25.12.2026 mit „FitTODO Dev“ auf einem Handy mit Android 17. Dort sind die Ansagen auch mit gesperrtem Bildschirm und geschlossener App zu hören.

### Vorlagen beim Anlegen

**Features:** TPL-20. Von dir am 25.12.2026 vor M17 eingeschoben.

- [x] In der Einkaufsliste füllt der Knopf „Lidl“ neue Tasks aus, auch mit dem Ort. Eingegeben wird nur der Titel, mehrere hintereinander.
- [x] Eingetipptes geht vor der Vorlage. `/Lidl` wirkt in der Kurzsyntax überall.
- [x] Mehrere Tasks am selben Laden ergeben eine Benachrichtigung, auch bei geschlossener App. Am Emulator mit Android 15 geprüft.
- [x] Vorhandene Daten überstehen das Update auf Schema 15. Am Emulator über den Stand von M16 geprüft.
- [ ] Beides auf einem echten Handy.

### M22: Änderungswünsche vom 28.12.2026

**Features:** TSK-18, TSK-19, TSK-20, LST-12, LST-21, LST-22, ACT-23, INP-19, TPL-21, RPG-19, RPG-24, RPG-25, RPG-26

Von dir am 28.12.2026 vor alles andere gestellt. Gruppiert nach Thema und Aufwand, das Einfachste zuerst. Gruppe 1 bis 4 kommen in einem Pull Request, Garmin danach in einem eigenen.

**Gruppe 1: klein, ohne neue Daten, gemeinsam getestet**

- [x] An „Heute“ angeheftete Tasks tragen eine Sonne statt der Nadel.
- [x] Auf der Task-Seite steht „Belohnung“ unter Subtasks und Zeiterfassung.
- [x] Ein Tipp auf die XP-Zahl öffnet die Texteingabe, auch über 100.
- [x] Eine neue Farbe gilt sofort, ohne dass danach ein Symbol gewählt wird.
- [x] Wochen nennen ihre Kalenderwoche.
- [x] „In Sätzen tracken“ und die Satzpause erscheinen erst nach einem Tipp auf die Metrik.
- [x] Der Pfeil im Eingabefeld stellt um, ob neue Tasks oben oder unten in der Liste landen.

**Gruppe 2: mittel**

- [x] „Schlaf“ ist eine eigene Metrik und zählt immer für den Tag, an dem er endet.
- [x] Erträge wie 0,005 XP gehen nicht mehr verloren. Das Journal nennt sie, sobald 1 XP beisammen ist.
- [x] Neue Subtasks bekommen halb so viele XP wie ihr Elternteil.
- [x] Das Menü einer Liste bietet „Tasks hinzufügen“: Auswahl aus allen Tasks nach Listen, zusätzlich oder verschieben.
- [x] Jede Liste kann Vorgaben für neue Tasks haben.
- [x] Eine Währung kann einen Kreditrahmen haben.

**Gruppe 3: groß**

- [x] Ein Task kann mehrere Elternteile haben. Er wird erst mit dem letzten offenen von ihnen abgeschlossen.
- [x] Subtasks lassen sich aus vorhandenen Tasks wählen. Diese bleiben sichtbar, bis man sie ausblendet.
- [x] Ein erreichtes Goal bucht seine Belohnung genau einmal, auch wenn zwei Geräte es offline erreichen. Wird der Eintrag gelöscht, verschwindet die Buchung.
- [x] QR- und Barcodes lösen aus, was auch ein NFC-Tag auslöst.
- [x] Vorhandene Daten überstehen das Update auf Schema 17.

**Gruppe 4: Leistung nach langer Nutzung**

- [x] Gemessen mit fünf und zehn Jahren Daten, dazu eine Empfehlung, siehe [Architektur](ARCHITECTURE.md#10-leistung-nach-jahren).

**Auf dem Handy**

- [ ] Barcode einer Packung scannen, QR-Code speichern und wieder scannen.
- [ ] Das Update auf Schema 17 mit einer Kopie echter Daten.

**Eigener Pull Request**

- [x] Garmin Connect ruft seltener ab, wartet nach einem Fehler und meldet, wie lange. Vorher waren es im Hintergrund bis zu 384 Abrufe am Tag, jetzt etwa 32. Geprüft mit nachgestelltem Server.
- [ ] Mit echtem Garmin-Konto über mehrere Tage.

### M23: Änderungswünsche vom 29.12.2026

**Features:** LST-23, LST-12, TPL-21. Ohne neue Schema-Version.

- [x] Listen, Unterlisten, Ansichten, Activities und Routinen lassen sich am Griff ordnen, auch in Ordner hinein und heraus.
- [x] Eine verschobene Liste nimmt ihre Unterlisten mit, eine Unterliste bleibt in ihrer Liste.
- [x] „Code scannen“ steht auch in „Heute“.
- [x] Vorgaben einer Liste nennen beim Tippen auch Skills und Währungen und sind in der geöffneten Liste erreichbar. „Wiederholen“ gibt es dort nicht mehr, es hätte von selbst Tasks ohne Titel angelegt.
- [x] Unterlisten übernehmen die Vorgaben der nächsten Liste darüber, solange sie keine eigenen haben.
- [ ] Ziehen auf einem echten Handy.

### M17: Goals und Motivation

**Features:** ACT-18, ACT-19, ACT-20, DAT-17, STA-07, RPG-13, RPG-21

- [x] „3-mal pro Woche Sport“ zählt Tage mit Einträgen aus Laufen, Rad und Kraft zusammen.
- [x] „1000 km im Jahr“ nennt das voraussichtliche Datum. Eine Korrektur am Eintrag ändert es sofort.
- [x] Eine Woche Auszeit lässt die Serien von Vorlagen und Goals unverändert und legt danach nichts gesammelt an.
- [x] „Lernen“ mit dem Tag „Mathe“ bringt XP im Skill „Mathe“.
- [x] „1 h Zocken“ einlösen startet einen Timer über eine Stunde.
- [x] Update von Schema 17 auf 18, Auszeit über mehrere Tage, Zocken-Timer samt Meldung „Zeit ist um“ bei geschlossener App und das Goal-Widget für mehrere Activities am Emulator (Android 16).

So umgesetzt, ohne dass es vorher festgelegt war:
- Ein Zeitraum zählt schon mit einem Tag Auszeit als entschuldigt, falls das Goal darin verfehlt wurde. Eingehaltene zählen immer, Belohnungen gibt es weiterhin nur für sie.
- Eine Auszeit wirkt auch nachträglich auf Serien. Vorlagen lassen sich mit „Auch während einer Auszeit“ ausnehmen. „Ab Erledigung“ verschiebt sich auf den ersten Tag danach, statt auszufallen.
- Erträge eines Tags kommen zu denen der Activity dazu. Was schon gebucht ist, ändert sich erst, wenn der Eintrag gespeichert wird.
- Noch einmal einlösen, während die Zeit läuft, verlängert sie. Der Timer beendet sich nicht von selbst, er meldet sich und bleibt stehen.

### M20: Daten und Sicherheit

**Features:** TSK-16, SYN-13, SYN-17, SYN-18, SYN-19, PLT-11

- [x] Ein vor Wochen gelöschter Task kommt mit Subtasks, Zielen und Einträgen zurück.
- [x] Ein Task zeigt, wann welches Feld auf welchem Gerät geändert wurde.
- [x] Eine einzelne Liste kommt aus einem Backup zurück, ohne dass sich sonst etwas ändert.
- [x] Schweigt ein Gerät drei Tage oder hat es eine ältere Version, sagt die App das von sich aus.
- [x] Gemessen und festgehalten: Start, „Heute“, Verlauf und erster Abgleich mit 10.000 Tasks und 100.000 Einträgen auf einem echten Handy. Die Werte stehen in der [Architektur](ARCHITECTURE.md#10-leistung-nach-jahren).
- [x] Update von Schema 18 auf 19, Papierkorb, Verlauf, Einzelnes aus dem Backup, Export und die Meldung über ein schweigendes Gerät bei geschlossener App am Emulator (Android 16).

So umgesetzt, ohne dass es vorher festgelegt war:
- Der Papierkorb leert sich nie von selbst. Er zeigt alles, was sich löschen lässt, nicht nur Tasks. Was zusammen mit etwas anderem gelöscht wurde, steht nicht einzeln darin und kommt mit ihm zurück. Subtasks, die schon vorher gelöscht waren, bleiben gelöscht.
- Der Verlauf reicht bis zum Update auf Schema 19 zurück, davor kennt er nur den letzten Stand. Mehrere Änderungen an einem Feld innerhalb einer Minute gelten als eine. Jedes Gerät merkt sich selbst, was es gesehen hat, der Verlauf kann sich also zwischen den Geräten unterscheiden. Status, übergeordnete Tasks und Löschen lassen sich dort nicht zurücknehmen, dafür gibt es eigene Wege.
- Aus einem Backup kommt zuerst nur zurück, was fehlt. „Auch Geändertes zurücksetzen“ stellt zusätzlich Vorhandenes auf den Stand des Backups.
- Der Export schreibt immer in einen eigenen Unterordner `FitTODO`, damit er keine fremde Datei ersetzt.
- Meldungen zu einem Gerät lassen sich abschalten, etwa für ein altes Handy. Geräte mit Schema 18 oder älter gelten als veraltet, sobald eines auf 19 ist.

### M24: Änderungswünsche vom 30.12.2026

**Features:** INP-20, UIX-22, TSK-04. Ohne neue Schema-Version.

- [x] Auf der Task-Seite stehen Subtasks über den Zielen, darunter „Automatisch abschließen“ und „Außerhalb Erfasstes zählt mit“ als kleine Schalter in einer Zeile.
- [x] „Listen“, „Activities“ und „Belohnung“ lassen sich je einzeln zwischen locker und kompakt umschalten.
- [x] Ein Knopf im Eingabefeld öffnet den neuen Task mit allen Optionen. Ohne Titel oder nach „Verwerfen“ verschwindet er wieder.
- [x] Am Emulator mit Android 15 geprüft, auch nach einem Neustart der App.

So umgesetzt, ohne dass es vorher festgelegt war:
- Bis zur ersten Wahl sieht alles aus wie vorher: „Listen“ kompakt, „Activities“ und „Belohnung“ locker. Die Wahl gilt auf allen Geräten.
- Der Task wird schon beim Öffnen angelegt, damit Subtasks, Ziele und Erinnerungen wie gewohnt funktionieren. Ein verworfener kommt über „Rückgängig“ zurück. Ein leerer verschwindet ohne Meldung und steht nicht im Papierkorb.
- Was sonst ein Eintrag würde, etwa `= Laufen 5km`, wird über diesen Knopf ein Task mit Ziel.

### M21: Auswertung

**Features:** TRK-23, STA-06, STA-08, STA-09, STA-10. Ohne neue Schema-Version.

- [x] Die Zeitachse zeigt einen Tag lückenlos, ein Tipp auf eine Lücke öffnet das Nachtragen mit Anfang und Ende.
- [x] Die Jahresübersicht stimmt mit den Summen im Verlauf überein.
- [x] Schlaf und Trainingsleistung stehen in einem Diagramm. Es nennt die Zahl der Tage und warnt bei zu wenigen.
- [x] Eine eigene Abfrage lässt sich speichern und als Diagramm zeigen. Schreibende Abfragen lehnt die App ab.
- [x] Pünktlichkeit und geschätzte gegen getrackte Zeit sind je Liste und Tag sichtbar.
- [x] Alle sechs Teile am Emulator mit Android 15 geprüft.

So umgesetzt, ohne dass es vorher festgelegt war:
- Aus „Verlauf“ wurde die Seite „Auswertung“ mit sechs Teilen. Wischen wechselt dort den Zeitraum, nicht den Teil.
- Einträge ohne Ende reichen auf der Zeitachse so weit wie ihre Dauer. Wurden sie direkt danach eingetragen, gilt ihre Uhrzeit als Ende. Lücken unter 5 Minuten zeigt sie nicht an.
- „Verschoben“ zählt jedes Mal, wenn Planung oder Fälligkeit nach hinten rückt. Die Zahl kommt aus dem Verlauf der Änderungen, den jedes Gerät selbst führt. Sie beginnt also mit dem Update auf Schema 19 und kann sich zwischen Geräten unterscheiden.
- Verpasste Tasks zählen für den Tag, an dem sie fällig waren, nicht für den, an dem die App es bemerkt hat.
- Als zu wenig gelten im Vergleich weniger als 10 gemeinsame Tage, Wochen oder Monate. Der laufende zählt nicht mit.
- Gespeicherte Abfragen und die letzte Wahl im Vergleich gelten auf allen Geräten.
- Nebenbei behoben: Im CSV-Export der Tasks stand die geschätzte Dauer in Sekunden unter „Dauer in min“. Und die geöffnete App schrieb ohne Pause ihre Benachrichtigungen neu, auch ohne jede Änderung.

### M25: Level-Up-Belohnungen und Standard Task

**Features:** RPG-27, TPL-22. Schema-Version 20.

- [x] Ein neues Level bringt eine Währung oder einen Reward, für das Gesamtlevel, einen Skill oder jeden Skill. Faktor und Aufschlag lassen spätere Level mehr bringen.
- [x] Jedes Level zahlt genau einmal, auch bei mehreren Geräten. Ein wieder geöffneter Task nimmt die Belohnung mit zurück.
- [x] Der Standard Task füllt alle Eigenschaften neuer Tasks aus, nicht nur die XP.
- [x] Update von Schema 19 auf 20 und der Ablauf `level` am Emulator.
- [ ] Update auf Schema 20 mit echten Daten.

So umgesetzt, ohne dass es vorher festgelegt war:
- Eine neue Belohnung zählt ab dem Speichern, frühere Level zahlt sie nur auf Wunsch nach. Eine andere Levelkurve gibt und nimmt nichts.
- Vorlagen und Vorgaben einer Liste ersetzen den Standard Task ganz, statt sich mit ihm zu mischen. Neue beginnen als Kopie davon.
- In „Heute“ und in Listen geht die Ansicht vor.
- Jedes Profil kann einen eigenen Standard Task haben, sonst gilt der des Standardprofils.

### M26: Geteilte Ordner und Profile

**Features:** TSK-15, RPG-28, RPG-29, STA-11. Schema-Version 21.

- [x] Einen Ordner mit Listen oder ein ganzes Profil teilen, beitreten, verlassen und für alle löschen. Mehrere Geräte mit demselben Namen sind eine Person.
- [x] Tasks zuweisen, auch per Kurzsyntax, Auswahl und Filter. „Erledigt von“ lässt sich nachträglich ändern.
- [x] Die Belohnung bekommt, wer sie nach der Einstellung bekommen soll, auf jedem Gerät genau einmal.
- [x] In den geteilten Ordner gelangt nur, was geteilt ist. Fremde Zeilen ändern nichts Privates.
- [x] Beim Anlegen von Währungen, Skills und Rewards in einem geteilten Profil fragt die App, für wen sie sind.
- [x] Zwei Personen mit je zwei Geräten kommen nach zufälligen Änderungen in beliebiger Reihenfolge auf denselben Stand.
- [x] Update von Schema 20 auf 21 und der Ablauf `teilen` am Emulator.
- [ ] Zwei echte Geräte über Syncthing, eines davon bei einer anderen Person.
- [ ] Update auf Schema 21 mit echten Daten.

So umgesetzt, ohne dass es vorher festgelegt war:
- Das Standardprofil bleibt privat. Activities, Ziele, Einträge und Goals ebenso.
- Alle dürfen alles ändern, Rechte je Person gibt es nicht.
- Wer verlässt, steht bei den anderen als „Nicht mehr dabei“ und lässt sich nicht mehr zuweisen. Löscht jemand für alle, melden das die Geräte der anderen.
- „Heute“ und Erinnerungen zeigen nur, was dir oder niemandem zugewiesen ist. Je Ordner lässt sich das umstellen. Erinnerungen zu einem festen Zeitpunkt klingeln trotzdem bei allen, die sie eingestellt haben.
- Guthaben und Level gelten je Person. Preise steigen nur durch eigene Käufe, bei einer gemeinsamen Kasse durch alle.
- Eine Auszeit hält geteilte Wiederholungen nicht an, schont aber die eigene Serie.
- Ein eingespieltes Backup lässt Geteiltes in Ruhe, außer du schaltest „Auch Geteiltes zurücksetzen“ ein.
- Die Task-Statistik zeigt zuerst nur Eigenes, was andere erledigt haben erst unter „Alle“ oder dem Ordner.

## Geplant

Fokus ist die Android-App. Windows und Browser ruhen seit dem 25.12.2026, deshalb gibt es dafür keine Prüfungen und keine eigenen Features.

- **Reihenfolge:** M18, M16, M22, M23, M17, M20, M24, M21, M25 und M26, alle umgesetzt, von dir am 25., 28., 29., 30. und 31.12.2026 festgelegt. M15 (Ansichten und Anpassung) und M19 (Automatisierung) entfallen als Meilensteine, ihre Nummern bleiben frei. Ihre Features sind optional oder nicht geplant.
- **Datenbank:** Jede neue Schema-Version verlangt ein Update auf allen Geräten. Deshalb höchstens eine je Meilenstein.
- **Gesten:** Neue Gesten stehen im README, einen sichtbaren zweiten Weg brauchen sie nicht.
- Was keinem Meilenstein zugeordnet ist, steht in [FEATURES.md](FEATURES.md#noch-nicht-implementiert) unter „Optional“ oder „Nicht geplant“.

Zurzeit ist kein Meilenstein geplant.

## Noch auf Geräten zu prüfen

Sammelt die offenen Punkte der fertigen Meilensteine.

| Aus | Was |
|---|---|
| M10 | NFC-Tag beschreiben, Liegestütze per Näherungssensor zählen, Ort als Auslöser außerhalb des Emulators |
| M12 | Garmin und Strava mit echten Konten |
| M14 | Erinnerung am Ort, Eingangsdatei über Syncthing im Hintergrund |
| M16 | Die Tasten am Gehäuse im Trainingsmodus (geprüft per `adb`), Countdown und Knöpfe auf dem Sperrbildschirm mit Android 17, leisere Musik bei Ansagen |
| M22 | QR- und Barcodes mit der Kamera, Update auf Schema 17 mit echten Daten |
| M23 | Listen, Activities und Routinen am Griff ziehen |
| M17 | Update auf Schema 18 mit echten Daten |
| M20 | Update auf Schema 19 mit echten Daten |
| M21 | Zeitachse und Vergleich mit echten Daten |
| M25 | Update auf Schema 20 mit echten Daten |
| M26 | Teilen über Syncthing mit einer zweiten Person, Update auf Schema 21 mit echten Daten |
| Ruht | M5: Windows-App im Abgleich mit Android. M13: Ordnerdialog in Chrome und Edge |

## Von außen

Stand der Quellen: 25.12.2026.

- **Entwicklerprüfung von Android:** Ab 2027 lassen sich Apps nicht registrierter Entwickler weltweit nur noch über `adb` oder nach einer einmaligen Freigabe („Advanced Flow“, mit einem Tag Wartezeit) installieren und aktualisieren, [laut heise](https://www.heise.de/en/news/Starting-January-2027-Google-expands-Android-developer-verification-worldwide-11534186.html) beginnend im Januar und über mehrere Monate verteilt. Das trifft die APK von GitHub, wenn sie direkt auf dem Handy geöffnet wird. `adb install` und `flutter run` bleiben [laut Google](https://developer.android.com/developer-verification/guides/faq) unberührt. Alternative ohne Ausweis und Gebühr: ein Konto mit begrenzter Verteilung für bis zu 50 Geräte.
- **Strava:** Die Adresse der Schnittstelle ändert sich 2027. Der Stand ist widersprüchlich, siehe [REFERENCES.md](REFERENCES.md#garmin-strava-und-health-connect). Bis Strava ein Datum bestätigt, bleibt die bisherige.
