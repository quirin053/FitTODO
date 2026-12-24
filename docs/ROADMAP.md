# Roadmap

Stand: 24.12.2026. **Entwurf, wartet auf Freigabe.** IDs verweisen auf [FEATURES.md](FEATURES.md), Versuche (S1 bis S5) auf [ARCHITECTURE.md](ARCHITECTURE.md#12-versuche-vor-der-umsetzung).

## Regeln

- Jeder Meilenstein endet mit einer App, die auf dem Handy läuft und benutzbar ist.
- Ein Meilenstein ist fertig, wenn alle Abnahmekriterien erfüllt und die Prüfungen aus [AGENTS.md](../AGENTS.md) grün sind.
- **Base** umfasst M0 bis M4. Die Reihenfolge ab M6 ist ein Vorschlag und lässt sich tauschen, solange die Abhängigkeiten passen.
- Optionale Features sind nicht eingeplant.

## Übersicht

| Meilenstein | Inhalt | Ergebnis für dich |
|---|---|---|
| M0 | Gerüst | App startet, Technik ist abgesichert |
| M1 | Tasks und Listen | Einfache TODO-App mit Verschachtelung |
| M2 | Termine und Quick Add | Tägliche Planung |
| M3 | Activities und Tracking | Training erfassen |
| **M4** | Ziele in Tasks, Backup | **Base fertig, alltagstauglich** |
| M5 | Templates und Wiederholung | Routinen |
| M6 | Erinnerungen und Android | Widget, Teilen, Benachrichtigungen |
| M7 | Belohnungen und Skills | RPG-Ebene |
| M8 | Mächtige Bedienung | Filter, Suche, Mehrfachauswahl, Live-Markdown |
| M9 | Goals und Statistik | Fortschritt sehen |
| M10 | Sync | Mehrere Geräte |
| M11 | Geofence | Auslösen per Ort |
| M12 | Profile | Privat und Arbeit getrennt |
| M13 | Health Connect | Daten von Garmin und anderen |
| M14 | Deklarative Pakete | Erweiterung ohne neuen Build |

## Base

### M0: Gerüst

**Features:** PLT-01, SYN-01, SYN-02, PLG-01, UIX-01, UIX-05, UIX-07
**Versuche:** S1, S5

Abnahme:
- [ ] `dart run tool/check.dart` führt Format, Analyse und alle Tests aus und ist grün.
- [ ] Die App startet auf deinem Handy und zeigt die leeren Hauptbereiche in Hell und Dunkel.
- [ ] Test: Eine Änderung über `apply` schreibt Zeile und Protokoll. Schlägt eines fehl, ist keines gespeichert.
- [ ] Test: Eine leere Datenbank, gefüllt nur aus dem Protokoll, entspricht dem Original.
- [ ] Test: Ein Element mit unbekanntem Typ übersteht Lesen und Schreiben unverändert.
- [ ] Kein sichtbarer Text steht fest im Widget-Code.
- [ ] S1 und S5 sind auf dem Gerät durchgeführt, die Ergebnisse stehen in ARCHITECTURE.md.

### M1: Tasks und Listen

**Features:** TSK-01, TSK-02, TSK-03, TSK-05, TSK-07, LST-01, LST-02, LST-04, UIX-02, UIX-03, UIX-10, INP-07

Abnahme:
- [ ] Ein Task mit fünf Ebenen Subtasks lässt sich anlegen, bearbeiten und nach App-Neustart unverändert öffnen.
- [ ] Ein bestehender Task lässt sich unter einen anderen hängen und wieder lösen. Ein Kreis wird verhindert.
- [ ] Listen lassen sich mindestens drei Ebenen tief verschachteln und umhängen.
- [ ] „Nicht zugeordnet“ zeigt Tasks ohne Liste. Subtasks sind zunächst aus- und per Filter einblendbar.
- [ ] Abhaken, Löschen und Verschieben lassen sich rückgängig machen, auch mit Subtasks.
- [ ] Jede Swipe- und Langdruck-Aktion ist auch über einen sichtbaren Weg erreichbar.
- [ ] Die Beschreibung speichert ohne Knopf. Überschrift, Liste, Fett und Link werden formatiert angezeigt.
- [ ] 2.000 Tasks scrollen im Profile-Build ohne sichtbares Ruckeln.

### M2: Termine und Quick Add

**Features:** DAT-01, DAT-02, DAT-05, LST-06, LST-07, INP-01, INP-02

Abnahme:
- [ ] Geplanter Start, geplantes Ende und Fälligkeit sind unabhängig setzbar, jeweils mit und ohne Uhrzeit.
- [ ] „Heute“ zeigt heute Geplantes, heute Fälliges und Überfälliges und aktualisiert sich nach Mitternacht.
- [ ] Die Kurzsyntax setzt Termin, Fälligkeit, Priorität und Liste, auf Deutsch und Englisch. Mindestens 80 Testfälle sind grün, darunter 20 Titel, in denen **nichts** erkannt werden darf.
- [ ] Erkanntes ist hervorgehoben und lässt sich antippen, um es als normalen Text zu behalten.
- [ ] Drei Tasks lassen sich nacheinander anlegen, ohne die Tastatur zu schließen.
- [ ] Die von Hand sortierte Reihenfolge bleibt nach Neustart erhalten, getrennt je Liste.

### M3: Activities und Tracking

**Features:** ACT-01, ACT-02, ACT-06, TRK-01, TRK-02, TRK-03, TRK-04, TRK-06, TRK-09, TRK-10, PLT-02

Abnahme:
- [ ] „Laufen“ mit Zeit und Distanz und „Küche putzen“ mit Anzahl lassen sich anlegen und ohne Task tracken.
- [ ] Die Stoppuhr läuft 60 Minuten bei beendeter App weiter und weicht höchstens eine Sekunde ab.
- [ ] Der Timer meldet sich bei gesperrtem Gerät pünktlich. Ohne Berechtigung erscheint ein Hinweis auf mögliche Verspätung.
- [ ] Mit Überlauf zählt der Timer über null weiter, ohne Überlauf endet er bei null.
- [ ] Schnelltasten und Standardmodus sind je Activity und Metrik einstellbar.
- [ ] Ein Eintrag lässt sich nachtragen, ändern und löschen, der Verlauf stimmt danach.
- [ ] Eine Activity mit Einträgen wird beim Löschen archiviert, die Einträge bleiben.

### M4: Ziele in Tasks und Backup

**Features:** ACT-05, TRK-05, TRK-08, TSK-04, TSK-06, SYN-03

Abnahme:
- [ ] Ein Task mit „30 min laufen“ öffnet den Timer mit 30 Minuten, auch wenn Laufen sonst die Stoppuhr nutzt.
- [ ] Nach 10 getrackten Minuten öffnet er mit 20 Minuten Restzeit.
- [ ] Das Tracking-Fenster ist aus Task und Activity-Tab dasselbe Widget.
- [ ] Mit automatischem Abschluss schließt der Task genau dann, wenn alle Subtasks und Ziele erfüllt sind. Wird ein Eintrag korrigiert, stimmt der Fortschritt wieder.
- [ ] Zwei offene Lauf-Tasks: Ein Lauf aus dem einen zählt nicht für den anderen.
- [ ] Zeit lässt sich auf einen Task ohne Activity buchen.
- [ ] Ein Backup lässt sich nach Neuinstallation vollständig einspielen. Eine beschädigte Datei wird abgelehnt, ohne vorhandene Daten zu ändern.

**Danach:** Du nutzt Base im Alltag, und wir passen die weitere Reihenfolge an.

## Nach Base

### M5: Templates und Wiederholung

**Features:** TPL-01, TPL-02, TPL-03, TPL-04, TPL-05, TPL-08, TPL-09, TPL-10, TPL-14, DAT-03, DAT-04, DAT-08, LST-05, TSK-10

Abnahme:
- [ ] Dein Beispiel funktioniert: wöchentlich, Beginn Montag, geplant Dienstag, fällig Freitag.
- [ ] War nichts offen und sind drei tägliche Vorkommen ohne App-Start aufgelaufen, liefert das Template bei „ersetzen“ eine offene und zwei verpasste Instanzen, bei „behalten“ eine offene, bei „stapeln“ drei offene.
- [ ] Mehrfaches Erzeugen legt keine Duplikate an.
- [ ] Tests decken Monatsende, Schaltjahr, Zeitumstellung und Tageswechsel um 4 Uhr ab.
- [ ] Subtasks, Ziele und Beschreibung werden in die Instanz übernommen. Frühere Instanzen bleiben unverändert.
- [ ] Templates erscheinen nur in ihrem eigenen Bereich.

### M6: Erinnerungen und Android

**Features:** DAT-06, DAT-07, PLT-03, PLT-04, PLT-09, INP-05, INP-10, TRK-11, TRK-18

Abnahme:
- [ ] Erinnerungen kommen auch nach einem Neustart des Handys, ohne die App zu öffnen.
- [ ] „Erledigt“ und „Schlummern“ wirken aus der Benachrichtigung bei beendeter App.
- [ ] Ein geteilter Link landet in „Nicht zugeordnet“, ohne dass die App in den Vordergrund kommt.
- [ ] Das Widget zeigt „Heute“, hakt ab und öffnet Quick Add.
- [ ] Die Diagnoseseite listet alle beim System angemeldeten Alarme.
- [ ] Eine Sitzung über der eingestellten Höchstdauer führt zu einer Nachfrage mit Kürzungsvorschlag.

### M7: Belohnungen und Skills

**Features:** RPG-01, RPG-02, RPG-03, RPG-04, RPG-05, RPG-06, RPG-07, RPG-08, RPG-10, RPG-12

Abnahme:
- [ ] Ein Task zahlt in zwei Währungen und auf zwei Skills. Wieder geöffnet ist alles zurückgebucht.
- [ ] Mit 10 pro km und Exponent 1,2 bringen 5 km 68 und 10 km 158.
- [ ] Mit Grundpreis 100 und Faktor 1,1 kosten vier Käufe 100, 110, 121 und 133.
- [ ] Ein Kauf liegt im Inventar und wird erst beim Einlösen verbraucht.
- [ ] Test: Nach 1.000 zufälligen Aktionen inklusive Rückgängig entspricht jedes Guthaben der Summe seiner Buchungen.

### M8: Mächtige Bedienung

**Features:** INP-03, INP-04, INP-08, INP-14, UIX-04, UIX-06, UIX-09, TSK-08, TSK-09, TSK-11, TSK-14, LST-03, LST-08, LST-09, LST-10, LST-15, TRK-07

Abnahme:
- [ ] „Laufen 30min 5km jeden Dienstag“ legt ein Template mit beiden Zielen an.
- [ ] Ein Filter aus Liste, Priorität und Zeitraum lässt sich als Ansicht speichern und anpinnen.
- [ ] Die Suche findet Text aus Titel und Beschreibung in 10.000 Tasks in unter 200 ms.
- [ ] Markdown ist beim Schreiben formatiert. Der gespeicherte Text bleibt Zeichen für Zeichen das Eingegebene.
- [ ] Zehn markierte Tasks lassen sich in einem Schritt verschieben und in einem Schritt zurücknehmen.
- [ ] Reihenfolge und Sichtbarkeit der Bereiche im Tracking-Fenster sind je Activity einstellbar.

### M9: Goals und Statistik

**Features:** ACT-03, ACT-07, ACT-08, ACT-09, STA-01, STA-02, STA-03

Abnahme:
- [ ] Ein Lauf zählt für einen Task und zugleich für ein Wochen- und ein Monats-Goal.
- [ ] Eine eigene Metrik mit eigener Einheit erscheint im Tracking-Fenster und in der Statistik.
- [ ] 3 × 12 mit 20 kg lässt sich als ein Eintrag mit drei Sätzen erfassen.
- [ ] Ein freier Lauf wird bei Einstellung „automatisch“ dem ältesten offenen Lauf-Task gutgeschrieben.
- [ ] Summen im Verlauf stimmen mit den Einzeleinträgen überein, auch über Mitternacht.

### M10: Sync

**Features:** SYN-04, SYN-05, SYN-06, SYN-07, SYN-12
**Versuch vorab:** S2

Abnahme:
- [ ] Zwei Geräte ändern offline verschiedene Felder desselben Tasks. Danach haben beide beide Änderungen.
- [ ] Test: Drei simulierte Geräte mit zufälligen Änderungen enden bei beliebiger Reihenfolge im selben Zustand.
- [ ] Alle schwierigen Fälle aus ARCHITECTURE.md, Abschnitt 9, sind als Tests vorhanden.
- [ ] Halbe Dateien und Konfliktkopien führen weder zu Absturz noch zu Datenverlust.
- [ ] Verdichten verkleinert den Ordner, und ein neues Gerät erreicht denselben Stand.
- [ ] Automatische Backups laufen nach Zeitplan, alte werden begrenzt.

### M11: Geofence

**Features:** TPL-06, TPL-07
**Versuch vorab:** S4

Abnahme:
- [ ] Betreten eines Orts löst bei beendeter App in fünf von fünf Versuchen im Freien aus, jeweils unter 10 Minuten.
- [ ] Nach einem Neustart funktioniert es ohne Öffnen der App.
- [ ] Mehrfaches Auslösen am Rand des Radius erzeugt nur eine Instanz je eingestellter Sperrzeit.
- [ ] Ohne Berechtigung ist der Auslöser sichtbar inaktiv und manuell nutzbar.

### M12: Profile

**Features:** PRF-01, PRF-02, PRF-03

Abnahme:
- [ ] Vorhandene Daten liegen nach dem Update unverändert im Standardprofil.
- [ ] Ein Task aus „Arbeit“ erscheint in keiner Ansicht von „Privat“.
- [ ] Der geteilte Skill „Coding“ zeigt in beiden Profilen denselben Stand.

### M13: Health Connect

**Features:** INT-01, INT-02, INT-03, INT-06
**Versuch vorab:** S3

Abnahme:
- [ ] Ein Lauf der Uhr erscheint als Eintrag bei „Laufen“, mit Zeit und Distanz.
- [ ] Zweimaliger Import legt nichts doppelt an und belohnt nicht doppelt.
- [ ] Ein Training ohne Regel landet im Import-Eingang. Die dort getroffene Wahl lässt sich als Regel speichern.
- [ ] Ein manuell und ein per Uhr erfasster Lauf zur selben Zeit wird als mögliches Duplikat gemeldet.

### M14: Deklarative Pakete

**Features:** PLG-03

Abnahme:
- [ ] Das Beispielpaket aus ARCHITECTURE.md lässt sich importieren und die Activity sofort tracken.
- [ ] Vor dem Import ist sichtbar, was angelegt wird.
- [ ] Ein fehlerhaftes Paket wird mit verständlicher Meldung abgelehnt und ändert nichts.
- [ ] Nach dem Entfernen eines Pakets bleiben erfasste Einträge erhalten.
