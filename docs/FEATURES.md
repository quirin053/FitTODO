# Feature-Liste

Stand: 01.01.2027. Begriffe sind in [ARCHITECTURE.md](ARCHITECTURE.md#1-begriffe) definiert, die Reihenfolge steht in [ROADMAP.md](ROADMAP.md).

1. [Fertig](#fertig): umgesetzt
2. [Aktiv dagegen entschieden](#aktiv-dagegen-entschieden): kommt bewusst nicht
3. [Noch nicht implementiert](#noch-nicht-implementiert): geplant, optional oder derzeit ohne Bedarf

Jeder Teil hat dieselben Kapitel mit denselben Nummern, Kapitel ohne Eintrag fehlen. Wird ein Feature fertig, wandert seine Zeile nach „Fertig“ und behält ihre ID.

## Legende

**Rang**
- **Base:** für die erste nutzbare Version nötig, umgesetzt
- **Fertig:** nach Base umgesetzt
- **Aktiv dagegen:** aktiv dagegen entschieden, passt bewusst nicht zum Konzept
- **Geplant (M16):** von dir freigegeben und diesem Meilenstein der Roadmap zugeordnet
- **Optional:** sinnvoll, noch offen
- **Nicht geplant:** derzeit kein Bedarf, aber nicht ausgeschlossen

**Quelle:** N = deine Notizen, P = Prototyp, L = LifeRPG, S = Super Productivity, M = Microsoft To Do, **E = meine eigene Idee**

**Aufwand:** S = eine kleine, abgeschlossene Änderung. M = mehrere zusammenhängende Änderungen. L = eigener Teil-Meilenstein mit Risiken.

**Abhängigkeiten** nennt nur direkte Voraussetzungen. PLT-01 und SYN-01 gelten für alles und stehen nicht überall.

**Zuschnitt von Base:** Tasks mit Subtasks, Listen mit Unterlisten, Termine mit Dringlichkeit, Quick Add, Templates und Wiederholung, Activities mit Tracking-Fenster und Zielen in Tasks, Abgleich über Syncthing für Android und Windows. Belohnungen, Goals, Auslöser, Profile und echte Verbindungen kamen danach.

## Fertig

Die Versionen für Windows und den Browser (PLT-05, PLT-10) ruhen seit dem 25.12.2026, der Fokus ist Android.

### 1. Tasks und Subtasks

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| TSK-01 | Tasks verwalten | Anlegen, bearbeiten, abhaken, löschen, Detailansicht | N, P | Base | M | SYN-01, SYN-02 | Kern der App |
| TSK-02 | Verschachtelte Subtasks | Beliebige Tiefe, jeder Subtask ist ein vollwertiger Task | N, P | Base | M | TSK-01 | Nachrüsten war bei Super Productivity sehr teuer |
| TSK-03 | Elternteil ändern | Nachträglich setzen, wechseln oder lösen, mit Schutz vor Kreisen | N | Base | S | TSK-02 | Ausdrücklich gefordert |
| TSK-04 | Automatischer Abschluss | Pro Task: schließt, wenn alle Subtasks und Ziele erfüllt sind | N, P | Base | S | TSK-02, ACT-05 | Verbindet Tracking mit Tasks |
| TSK-05 | Subtasks ausblenden | In Übersichten standardmäßig aus, pro Ansicht umschaltbar | N, S | Base | S | TSK-02 | Ausdrücklich gefordert |
| TSK-06 | Fortschrittsring | Anteil erledigter Subtasks und Ziele am Haken | P | Base | S | TSK-02, ACT-05 | Macht den automatischen Abschluss nachvollziehbar |
| TSK-07 | Rückgängig | Nach Abhaken, Löschen und Verschieben | M, S | Base | S | TSK-01 | Voraussetzung für gefahrloses Swipen |
| TSK-08 | Verhalten bei offenen Kindern | Beim Abhaken des Elternteils: fragen, mit abschließen oder offen lassen | E | Fertig | S | TSK-02 | Base fragt immer, später einstellbar |
| TSK-09 | Task duplizieren | Mit Subtasks, Zielen und Belohnungen | S | Fertig | S | TSK-02 | Spart Tipparbeit |
| TSK-10 | Weitere Endzustände | „Wird nicht erledigt“ und „Verpasst“ neben „Erledigt“ | S | Base | S | TSK-01 | Nötig für TPL-04 und ehrliche Statistik |
| TSK-11 | Mehrfachauswahl | Mehrere Tasks verschieben, planen, abhaken | S | Fertig | M | UIX-02 | Häufige Aktion von Power-Usern |
| TSK-14 | Zeitschätzung | Erwartete Dauer, Vergleich mit getrackter Zeit („12 / 30 min“). Tasks mit Dauer oder getrackter Zeit haben die Tracken-Taste | S, L | Fertig | S | TRK-08 | Kleine Ergänzung mit Planungsnutzen, kein Zielwert |
| TSK-15 | Zusammenarbeit | Ordner und ganze Profile über einen eigenen Syncthing-Ordner teilen, mit Namen je Ordner, Zuweisung, „Erledigt von“ und Meldungen | N, M | Fertig | L | SYN-05, LST-08, PRF-01 | Ausdrücklich gefordert. Früher abgelehnt, weil es Konten und Server zu brauchen schien. Personen stehen jetzt im geteilten Ordner |
| TSK-16 | Papierkorb | Gelöschtes aller Art ansehen, durchsuchen und auch Monate später zurückholen, mit allem, was dazugehört | E | Fertig | S | TSK-07, SYN-02 | Die Daten bleiben ohnehin markiert erhalten, erreichbar war bisher nur das kurze „Rückgängig“ |
| TSK-18 | Mehrere Elternteile | Ein Task gehört zu mehreren Projekten. Abgeschlossen wird er mit dem letzten offenen von ihnen | N | Fertig | L | TSK-02, TSK-08 | Ausdrücklich gefordert |
| TSK-19 | Subtasks aus vorhandenen Tasks | Auswahl nach Listen, auch ganze Listen auf einmal | N | Fertig | M | TSK-03 | Ausdrücklich gefordert |
| TSK-20 | Subtask in Listen zeigen | Schalter je Subtask. An, wenn ein vorhandener Task zum Subtask wird, sonst aus | N | Fertig | S | TSK-05 | Ausdrücklich gefordert. Ergänzt den Schalter der Ansicht |

### 2. Templates, Auslöser und Wiederholung

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| TPL-01 | Templates und Instanzen | Template ist inaktiv. Auslösen kopiert den ganzen Baum als neue Instanz | N | Base | M | TSK-02, ACT-05 | Grundlage der Wiederholung, bewahrt die Historie |
| TPL-02 | Manuell auslösen | Ein Tipp auf das Template | N, P | Base | S | TPL-01 | Ausdrücklich gefordert |
| TPL-03 | Zeitliche Wiederholung | Täglich bis jährlich, Intervalle, Wochentage, n-ter Wochentag, letzter Tag | N, P, S | Base | L | TPL-01, DAT-08 | Von dir als Base festgelegt |
| TPL-04 | Verhalten bei Rückstand | Pro Template: eine aktive Instanz (alte ersetzen oder behalten) oder stapeln | N, S | Base | M | TPL-03, TSK-10 | Ausdrücklich gefordert. „Eine aktive“ hat zwei Lesarten |
| TPL-05 | Ab Erledigung | Nächster Termin zählt ab Abschluss statt nach Kalender | S | Base | S | TPL-03 | Typisch für Haushalt und Pflege |
| TPL-06 | Geofence-Auslöser | Beim Betreten, Verlassen oder Verweilen | N, P, L | Fertig | L | TPL-01, TPL-07, PLT-02, PLT-03 | Ausdrücklich gefordert, größtes Android-Risiko |
| TPL-07 | Orte verwalten | Name, Punkt, Radius ab 100 m, Karte | P, L | Fertig | M | – | Orte werden mehrfach verwendet |
| TPL-08 | Aussetzen und pausieren | Einzelnes Vorkommen überspringen, Serie bis Datum pausieren | S | Base | S | TPL-03 | Urlaub und Krankheit kommen immer |
| TPL-09 | Template-Änderung übertragen | Frage, ob offene Instanzen angepasst werden | S | Fertig | S | TPL-01 | Sonst wirkt eine Änderung scheinbar nicht |
| TPL-10 | Umwandeln | Task zu Template und zurück | E | Base | S | TPL-01 | So entstehen Templates in der Praxis |
| TPL-12 | NFC-Auslöser | NFC-Tag löst Template aus oder öffnet ein Tracking-Fenster | E | Fertig | M | TPL-01, TRK-01 | Auf deinen Wunsch aufgenommen. Training startet mit einer Berührung |
| TPL-14 | Auslöse-Protokoll | Wann, wodurch und auf welchem Gerät ausgelöst wurde | P | Fertig | S | TPL-01 | Nötig, um Hintergrundprobleme zu verstehen |
| TPL-20 | Vorlagen beim Anlegen | Knöpfe über dem Eingabefeld, eigene je Liste, und `/Name` in der Kurzsyntax füllen einen neuen Task aus. Offen bleibt nur, was in der Vorlage leer ist, etwa der Titel. Die Vorlage hat einen eigenen Namen und gibt auch Orte weiter | N | Fertig | M | TPL-01, INP-02, LST-01, DAT-13 | Ausdrücklich gefordert. Einkaufsliste mit einer Vorlage je Laden |
| TPL-22 | Standard Task | Eine Vorlage je Profil füllt jeden neuen Task aus, für den es keine genauere gibt. Ersetzt die Einstellung für XP | N | Fertig | M | TPL-20, LST-12 | Ausdrücklich gefordert |
| TPL-21 | QR- und Barcodes | Ein Scan löst aus, was auch ein NFC-Tag auslöst, erreichbar in „Heute“ und „Listen“. Eigene QR-Codes zum Ausdrucken, vorhandene Codes lassen sich beim ersten Scan zuordnen | N | Fertig | M | TPL-12 | Ausdrücklich gefordert, etwa zum Nachkaufen über den Barcode der Packung |

### 3. Termine, Priorität und Erinnerung

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| DAT-01 | Fälligkeit | Tag oder Tag mit Uhrzeit | N, P, M | Base | S | TSK-01 | Ausdrücklich gefordert |
| DAT-02 | Geplanter Start und geplantes Ende | Getrennt von der Fälligkeit | N, S | Base | S | TSK-01 | Ausdrücklich gefordert |
| DAT-03 | Beginn | Ab wann ein Task aktiv ist. Davor bleibt er aus „Heute“ heraus | N | Base | S | DAT-02 | Dein Beispiel „Beginn Montag“ braucht dieses vierte Feld |
| DAT-04 | Relative Termine | Versatz zum Vorkommen, z. B. geplant +1 Tag, fällig +4 Tage | N, S | Base | M | TPL-03, DAT-01, DAT-02, DAT-03 | Ausdrücklich gefordert |
| DAT-05 | Priorität | Vier Stufen: keine, niedrig, mittel, hoch | N, P, S | Base | S | TSK-01 | Ausdrücklich gefordert |
| DAT-06 | Erinnerungen | Mehrere pro Task, absolut oder relativ zu einem Termin | M, S, L | Fertig | M | DAT-01, DAT-02, PLT-02, PLT-03 | Wichtig, braucht aber verlässliche Alarme |
| DAT-07 | Aktionen in der Erinnerung | Erledigt und Schlummern ohne App-Start | S | Fertig | S | DAT-06 | Häufige Aktion muss schnell gehen |
| DAT-08 | Tageswechsel einstellen | Neuer Tag beginnt z. B. um 4 Uhr | S | Base | S | – | Verhindert falsche Serien nach Mitternacht |
| DAT-09 | Dringlichkeit | Score aus Priorität und Fälligkeit. Farbige Leiste am rechten Rand jeder Zeile, auch als Sortierung | N, L | Base | S | DAT-01, DAT-05 | Von dir festgelegt |
| DAT-13 | Erinnerung am Ort | Ein offener Task erinnert beim Betreten, Verlassen oder Verweilen, bei jedem Besuch bis er erledigt ist. Mehrere Tasks am selben Ort teilen sich eine Benachrichtigung | E | Fertig | S | DAT-06, TPL-06, TPL-07 | „Batterien kaufen“ hat keine Uhrzeit, aber einen Ort. Nutzt die Überwachung der Vorlagen mit |
| DAT-16 | Hartnäckige Erinnerungen | Klingeln im gewählten Abstand wieder, bis der Task erledigt ist. Eine oder zwei Schlummerzeiten frei wählbar | E | Fertig | S | DAT-06, DAT-07 | Eine weggewischte Erinnerung ist sonst verloren |
| DAT-17 | Auszeit | Zeitraum für Urlaub oder Krankheit: Wiederholungen ruhen, Serien von Vorlagen und Goals reißen nicht. Je Vorlage abschaltbar, etwa für Medikamente | E | Fertig | M | TPL-08, STA-03, ACT-07 | TPL-08 pausiert nur einzelne Vorlagen, Goals lassen sich gar nicht pausieren |

### 4. Listen und Ansichten

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| LST-01 | Listen verwalten | Name, Farbe, Symbol, Reihenfolge | N, P, M | Base | S | TSK-01 | Kernstruktur |
| LST-02 | Unterlisten | Beliebig verschachtelt, umhängbar | N | Base | M | LST-01 | Ausdrücklich gefordert |
| LST-03 | Task in mehreren Listen | Zusätzlich zur Hauptliste in weiteren Listen zeigen | P | Base | S | LST-01 | Kostet kaum mehr als eine Liste pro Task |
| LST-04 | Ohne Liste | Eigene Liste für Tasks ohne Liste, mit Filter für Subtasks | N, P | Base | S | LST-01, TSK-05 | Ausdrücklich gefordert, zugleich Ziel von Quick Add |
| LST-05 | Bereich für Templates | Eigener Bereich für inaktive Tasks, nach Auslöser gruppiert | N | Base | S | TPL-01 | Ausdrücklich gefordert |
| LST-06 | Feste Ansichten | Heute (inkl. überfällig), Demnächst, Alle, Erledigt | L, S, M | Base | M | DAT-01, DAT-02 | Ohne „Heute“ ist die App im Alltag nicht nutzbar |
| LST-07 | Sortieren | Manuell per Ziehen, nach Termin, nach Priorität | M, S | Base | M | LST-01, DAT-01, DAT-05 | Manuelle Ordnung gehört zu Listen |
| LST-08 | Filter und eigene Ansichten | Filter kombinieren und als Ansicht speichern | S, P | Fertig | M | LST-06 | Hoher Nutzen für Power-User |
| LST-09 | Volltextsuche | Titel und Beschreibung | P, S, M | Fertig | M | TSK-01, INP-07 | Wird mit wachsendem Bestand wichtig |
| LST-10 | Unterlisten einbeziehen | Elternliste zeigt auf Wunsch die Tasks aller Unterlisten | E | Fertig | S | LST-02 | Folgefrage aus LST-02 |
| LST-11 | Tags | Freie Schlagworte mit Farbe für Tasks, Activities und Einträge. Ein Tag am Task gilt auch für seine Subtasks. Der Verlauf schlüsselt eine Activity danach auf, etwa Lernen nach Fächern | N, S, M | Fertig | M | TSK-01, ACT-06, STA-01 | Ausdrücklich gefordert. Listen ordnen Tasks, Tags werten zusätzlich Einträge aus |
| LST-12 | Vorgaben pro Liste | Eine Vorlage je Liste füllt neue Tasks aus: Priorität, Termine, Tags, Subtasks, Ziele, Skills und andere Belohnungen. Unterlisten übernehmen sie, bis sie eigene bekommen. Beim Tippen stehen sie über dem Eingabefeld | N | Fertig | M | LST-01, TPL-20 | Ausdrücklich gefordert |
| LST-14 | „Mein Tag“ | Tasks von Hand in „Heute“ legen, ohne ihre Termine zu ändern. Sie bleiben, bis sie erledigt oder herausgenommen sind | M, N | Fertig | S | LST-06 | Ausdrücklich gefordert, anders als im Vorbild ohne tägliches Leeren |
| LST-15 | Erledigte archivieren | Alte erledigte Tasks aus Listen ausblenden, durchsuchbar lassen | S | Fertig | S | LST-06 | Hält Listen klein, reine Filterregel |
| LST-17 | Ordner | Listen, Activities, Rewards und Skills in auf- und zuklappbare Ordner legen, mit Symbol und Farbe | N | Fertig | M | LST-01, ACT-01, RPG-01 | Ausdrücklich gefordert. Eine Ebene, darunter ordnen bei Listen die Unterlisten |
| LST-21 | Tasks zu einer Liste hinzufügen | Aus allen Tasks nach Listen wählen, zusätzlich oder verschieben | N | Fertig | S | LST-03 | Ausdrücklich gefordert |
| LST-22 | Kalenderwochen | Wochen im Verlauf und bei den Werten nennen ihre KW | N | Fertig | S | STA-01 | Ausdrücklich gefordert |
| LST-23 | Listen und Activities sortieren | Listen, Unterlisten, eigene Ansichten, Activities, Routinen und Ordner am Griff ordnen, auch in Ordner hinein und heraus | N | Fertig | S | LST-17, RPG-23 | Ausdrücklich gefordert, gleiche Bedienung wie bei den Belohnungen |

### 5. Activities, Metriken und Goals

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| ACT-01 | Activities verwalten | Name, Symbol, Notiz, eine oder mehrere Metriken. Löschen archiviert, wenn Einträge existieren | N, P | Base | M | SYN-01, SYN-02 | Kern der App. Historie darf nie mit verschwinden |
| ACT-02 | Standard-Metriken | Zeit, Distanz, Wiederholungen, Gewicht, Anzahl | N, P | Base | S | ACT-01 | Deckt Sport und Haushalt ab |
| ACT-03 | Eigene Metriken und Einheiten | Feste metrische Größen (Zeit, Distanz, Masse, Volumen, Energie, Anzahl), Anzeige in wählbarer Größenordnung wie m oder km. Eigene Metriken frei anlegbar | N | Base | S | ACT-02 | Ausdrücklich gefordert, kein imperiales System |
| ACT-05 | Activity-Ziele im Task | Ein oder mehrere Zielwerte, z. B. 30 min und 5 km | N, P | Base | M | ACT-01, TSK-01 | Verbindet beide Welten |
| ACT-06 | Einträge | Verlauf je Activity, nachtragen, korrigieren, löschen | N, P | Base | M | ACT-01 | Ohne Korrektur sind Daten nach dem ersten Fehler wertlos |
| ACT-07 | Goals | Zielwert je Activity ohne Task, pro Tag, Woche, Monat oder insgesamt | N | Fertig | M | ACT-06, DAT-08 | Ausdrücklich gefordert. Braucht einen Zeitraum, der in den Notizen fehlt |
| ACT-08 | Sätze | Mehrere Sätze je Eintrag, z. B. 3 × 12 mit 20 kg | E | Fertig | M | TRK-01, ACT-06 | Für Krafttraining nötig. Datenmodell ab Base vorbereitet |
| ACT-09 | Fremde Einträge zählen | Schalter pro Task: passende Einträge zählen mit, auch wenn sie frei oder aus einem anderen Task getrackt wurden. Warnung, wenn zugleich gestapelt wird | N | Base | S | ACT-05, ACT-06, TPL-04 | Von dir festgelegt |
| ACT-11 | Letztes Mal und Bestwert | Im Tracking-Fenster den vorigen Wert und den Rekord zeigen | E | Fertig | S | TRK-01, ACT-06 | Auf deinen Wunsch aufgenommen. Motiviert im richtigen Moment |
| ACT-13 | Berechnete Metriken | Pace und Tempo aus Zeit und Distanz, Volumen und geschätztes Maximalgewicht aus Sätzen, je Activity abschaltbar | E | Fertig | M | ACT-03, ACT-08 | Statistik und Sätze waren fertig, es fehlte nur die Rechnung |
| ACT-14 | Höchstens und Bereiche | Goals mit Untergrenze, Obergrenze oder beidem, samt Serie | E | Fertig | S | ACT-07, STA-03 | „Höchstens 2 Kaffee“ und „7 bis 9 h Schlaf“ ließen sich nicht ausdrücken |
| ACT-15 | Durchschnitt, Minimum, letzter Wert | Weitere Arten, mehrere Werte einer Metrik zusammenzufassen | E | Fertig | S | ACT-03 | Körpergewicht, Ruhepuls und Rundenzeit sind weder Summe noch Höchstwert |
| ACT-16 | Skala, Ja/Nein und Auswahl | Weitere Arten von Metriken: Stimmung 1 bis 5, Schmerz ja oder nein, Anstrengung je Satz | E | Fertig | M | ACT-03 | Nicht alles Trackbare ist eine Menge |
| ACT-17 | Steigerung vorschlagen | Das nächste Training schlägt Werte nach deiner Regel vor, etwa +2,5 kg nach drei vollen Sätzen | E | Fertig | M | ACT-08, ACT-11 | Der letzte Wert stand schon da, der nächste Schritt fehlte |
| ACT-18 | Häufigkeits-Goals | „3-mal pro Woche“: zählt Einträge oder Tage statt einer Menge | E | Fertig | S | ACT-07 | Goals brauchen bisher eine Metrik, die häufigste Art von Gewohnheit fehlt damit |
| ACT-19 | Goals über mehrere Activities | Ein Goal für mehrere Activities, einen Ordner, ein Tag oder beides zusammen | E | Fertig | M | ACT-07, LST-11, LST-17 | „5 h Sport pro Woche“ verteilt sich auf Laufen, Rad und Kraft |
| ACT-20 | Zeitraum Jahr | Goals und Verlauf auch pro Jahr | E | Fertig | S | ACT-07, STA-01 | „1000 km im Jahr“. Bisher Tag, Woche, Monat und insgesamt |
| ACT-21 | Abfrage per Benachrichtigung | Fragt zu festen Zeiten und Wochentagen einen Wert ab, die Antwort wird ohne App-Start zum Eintrag. Bis drei Antworten als Tasten, sonst als Textfeld mit Vorschlägen | E | Fertig | M | ACT-16, DAT-07 | Stimmung oder Gewicht trägt man nur ein, wenn es eine Sekunde dauert |
| ACT-22 | Werte in der Liste | Jede Activity zeigt in der Liste, was heute, diese Woche, diesen Monat oder insgesamt zusammenkam. Zeitraum für alle oder einzeln, Metriken ausblendbar | N | Fertig | S | ACT-06, ACT-15 | Ausdrücklich gefordert. Schritte und Zeiten sieht man so ohne Öffnen |
| ACT-23 | Schlaf | Eigene Metrik, die für den Tag zählt, an dem sie endet. Für jede Zeit-Metrik einschaltbar | N | Fertig | S | ACT-03 | Ausdrücklich gefordert. Die Nacht gehört zum Morgen danach |

### 6. Tracking

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| TRK-01 | Tracking-Fenster | Ein Bereich pro Metrik, identisch aus Task und Activity-Tab | N, P | Base | L | ACT-01, ACT-02 | Herzstück der App |
| TRK-02 | Stoppuhr | Läuft auch bei beendeter App korrekt weiter | N, P | Base | M | TRK-01 | Rechnet aus Zeitstempeln statt zu zählen |
| TRK-03 | Timer | Countdown mit Ton oder Vibration am Ende | N, P | Base | M | TRK-02, PLT-02 | Braucht exakte Alarme |
| TRK-04 | Überlauf | Timer läuft auf Wunsch über null hinaus | N, P | Base | S | TRK-03 | Ausdrücklich gefordert |
| TRK-05 | Automatischer Timer | Zeitvorgabe im Task öffnet den Timer mit der Restzeit | N, P | Base | S | TRK-03, ACT-05 | Ausdrücklich gefordert |
| TRK-06 | Schnelltasten | +1, +10 und eigene Schritte, Standardmodus je Metrik | N, P | Base | S | TRK-01 | Ausdrücklich gefordert |
| TRK-07 | Fensteraufbau anpassen | Bereiche ordnen, ausblenden, Größe wählen | N | Fertig | M | TRK-06 | Base deckt Modus und Tasten ab, der Aufbau folgt |
| TRK-08 | Zeit auf Tasks | Start und Stopp direkt am Task, auch ohne Activity | N, P, S | Base | S | TRK-02, TSK-01 | Ausdrücklich gefordert |
| TRK-09 | Sitzungsleiste | Laufende Sitzung ist überall in der App sichtbar | P, S | Base | S | TRK-02 | Verhindert vergessene Sitzungen |
| TRK-10 | Laufende Benachrichtigung | Zeigt die laufende Zeit, Tipp öffnet das Fenster | S | Base | M | TRK-02, PLT-02 | Ohne sie ist der Stand außerhalb der App unsichtbar |
| TRK-11 | Aktionen in der Benachrichtigung | Pause, Stopp, +1 | S | Fertig | M | TRK-10 | Schneller, braucht Code im Hintergrund |
| TRK-12 | Live Update | Laufende Sitzung als Chip in der Statusleiste und oben auf dem Sperrbildschirm ab Android 16. Zählt Zeit, Timer und Wiederholungen, mit Balken bis zum Ziel des Tasks | N, E | Fertig | S | TRK-10 | Ausdrücklich gefordert. Ältere Versionen zeigen dieselbe Benachrichtigung ohne Chip |
| TRK-14 | Intervalle | Pomodoro und Intervalltraining mit Runden, als Routine mit Vorgaben für Zirkel, Tabata, Sätze und Pomodoro, auch für einen Task | S | Fertig | M | TRK-03 | Ein gemeinsamer Baustein für Fokus und Sport |
| TRK-15 | Satzpause | Pausen-Timer startet nach jedem Satz, meldet sein Ende und lässt sich verlängern | E | Fertig | S | ACT-08, TRK-03 | Sätze gab es seit M9, der Pausen-Timer fehlte |
| TRK-18 | Vergessene Sitzung | Ungewöhnlich lange Sitzung erkennen und kürzen lassen | E | Fertig | S | TRK-02 | Häufigster Fehler bei Zeiterfassung |
| TRK-20 | Trainingsmodus | Große Tasten, Display bleibt an, Lautstärketasten zählen und schließen den Satz ab | E | Fertig | S | TRK-06 | Bedienbar mit verschwitzten Händen |
| TRK-21 | Zählen per Sensor | Näherungssensor zählt Liegestütze, wenn das Handy unter der Brust liegt | E | Fertig | M | TRK-06 | Auf deinen Wunsch aufgenommen. Freihändiges Zählen ohne Uhr |
| TRK-22 | Routinen | Mehrere Activities laufen nacheinander ab, etwa ein Zirkel oder die Morgenroutine, auf Zeit oder bis man weitertippt | E | Fertig | M | TRK-14 | Ein Start statt vieler, jede Activity bekommt ihren Eintrag |
| TRK-23 | Zeitachse des Tages | Alle Einträge eines Tages auf einer Achse. Ein Tipp auf eine Lücke trägt nach | E | Fertig | M | ACT-06, TRK-08 | Vergessene Zeiten fallen nur auf, wenn man die Lücke sieht |
| TRK-24 | Ansagen | Sprachausgabe oder Töne für Intervalle, Restzeit, Satzpause und erreichte Ziele, auch bei gesperrtem Bildschirm | E | Fertig | S | TRK-14 | Das Handy liegt beim Training selten im Blick |

### 7. Eingabe

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| INP-01 | Quick Add | Eingabezeile, bleibt für weitere Tasks offen | N, S | Base | S | TSK-01 | Häufigste Aktion |
| INP-02 | Kurzsyntax, Kern | Termin, Fälligkeit, Priorität, Liste und Wiederholung im Titel, mit Hervorhebung und Abwahl | N, S | Base | M | INP-01, DAT-01, DAT-02, DAT-05, LST-01, TPL-03 | Ausdrücklich gefordert. Feste Zeichen (`@ ! # * p1`) verhindern falsche Erkennung |
| INP-03 | Kurzsyntax, erweitert | Activity-Ziel („Laufen 30min 5km“), Elternteil, Belohnung | N, E | Fertig | M | INP-02, ACT-05, RPG-03 | Größter Unterschied zu anderen Apps |
| INP-04 | Vorschläge beim Tippen | Listen, Termine und Activities vervollständigen | S | Fertig | S | INP-02 | Macht die Syntax erlernbar |
| INP-05 | Teilen-Menü | Text und Links übernehmen, ohne die App zu öffnen | N, S | Fertig | M | INP-01 | Ausdrücklich gefordert, unabhängig von Base |
| INP-07 | Beschreibung in Markdown | Direkt bearbeitbares Feld, formatiert angezeigt, speichert automatisch | N, M | Base | S | TSK-01 | Text ist von Anfang an Markdown |
| INP-08 | Formatierung beim Schreiben | Formatierung sichtbar während der Eingabe, antippbare Checklisten, Werkzeugleiste | N, M, S | Fertig | L | INP-07 | Volles Bediengefühl. Kein Paket passt ohne Kompromiss |
| INP-10 | Widget „Heute“ | Quick Add und „Heute“ auf dem Startbildschirm | M, L, S | Fertig | M | INP-01, LST-06 | Schnellster Zugang auf Android |
| INP-11 | Schnellzugriffe | Kachel in den Schnelleinstellungen, App-Verknüpfungen für einen neuen Task und die drei zuletzt getrackten Activities | S | Fertig | S | INP-01 | Ein Wisch von überall, auch ohne freien Platz auf dem Startbildschirm |
| INP-14 | Mehrzeilig einfügen | Eingefügte Zeilen werden einzelne Tasks | E | Fertig | S | INP-01 | Klein und oft nützlich |
| INP-15 | Eingangsdatei | Zeilen von Textdateien im Unterordner `eingang` des Sync-Ordners werden Tasks, mit Kurzsyntax | E | Fertig | M | INP-02, SYN-05 | Skripte und fremde Programme legen Tasks an, ohne Dienst und Schnittstelle |
| INP-16 | Einträge per Kurzsyntax | „Laufen 5km 30min gestern“ direkt als Eintrag speichern, mit `=` am Anfang auch für heute und jeden früheren Tag | E | Fertig | M | INP-03, ACT-06 | Der schnellste Weg zum Nachtragen |
| INP-17 | Weitere Widgets | Jede Liste und Ansicht, Goals mit Fortschritt, Schnellstart für Activities | E | Fertig | M | INP-10, LST-08, ACT-07 | Jeder braucht etwas anderes auf dem Startbildschirm |
| INP-18 | Eingabe in der Benachrichtigung | Dauerhafte Benachrichtigung mit Textfeld, legt Tasks und Einträge mit Kurzsyntax an | E | Fertig | S | INP-02, DAT-07 | Erfassen aus jeder App heraus, ohne sie zu verlassen |
| INP-19 | Oben oder unten anfügen | Der Pfeil im Eingabefeld legt je Ansicht fest, wo neue Tasks landen | N | Fertig | S | INP-01, LST-07 | Ausdrücklich gefordert |
| INP-20 | Neuer Task mit allen Optionen | Ein Knopf im Eingabefeld öffnet die ganze Task-Seite, bevor der Task fertig ist. Text, Kurzsyntax, Vorlage und Vorgaben der Liste sind übernommen, ohne Titel bleibt nichts zurück | N | Fertig | S | INP-01, INP-02 | Ausdrücklich gefordert. Vorher musste der Task erst angelegt und dann geöffnet werden |

### 8. Bedienung und Darstellung

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| UIX-01 | Navigation | Heute, Listen, Activities, Mehr. Weitere Bereiche kommen mit ihren Features | P, L | Base | S | PLT-01 | Grundgerüst |
| UIX-02 | Langes Tippen | Öffnet überall das Aktionsmenü des Elements | N | Base | S | TSK-01 | Durchgängiges Prinzip, muss von Anfang an gelten |
| UIX-03 | Swipe-Aktionen | Tasks: rechts zu heute hinzufügen oder wieder herausnehmen, links planen, weitere Aktionen wählbar. Listen und Ansichten haben keine | N, M | Base | S | TSK-01, TSK-07 | Durchgängiges Prinzip |
| UIX-04 | Swipe anpassen | Aktionen je Richtung wählbar | E | Fertig | S | UIX-03 | Power-User-Wunsch, Vorgabe reicht zuerst |
| UIX-05 | Gestaltung | Hell und dunkel, angelehnt an den Prototyp | P | Base | S | PLT-01 | Gefällt dir bereits |
| UIX-06 | Dichte und Felder | Pro Ansicht wählen, welche Angaben eine Zeile zeigt | P, L | Fertig | M | LST-06 | Mächtigkeit ohne überladene Vorgabe |
| UIX-09 | Symbolauswahl | Langes Tippen auf ein Symbol öffnet die Auswahl | N, L | Base | S | LST-01 | Von dir als Beispiel für Gesten genannt |
| UIX-12 | Breites Layout | Zweispaltig auf Tablet und Desktop | P | Base | S | UIX-01 | Seitliche Navigation für Windows und Tablet |
| UIX-13 | Tastenkürzel | Bereiche, Suche, neuer Task und zurück per Tastatur | E | Fertig | S | UIX-01 | Am PC schneller als die Maus |
| UIX-14 | Befehlspalette | Strg+K findet Aktionen, Listen, Activities, Vorlagen und Tasks nach Namen und legt neue an | E | Fertig | M | INP-02, UIX-13 | Ein Weg zu allem, ohne ihn zu kennen |
| UIX-15 | Rechtsklick | Macht überall dasselbe wie langes Tippen | E | Fertig | S | UIX-02 | Lange zu drücken ist mit der Maus umständlich |
| UIX-16 | Dynamische Farben | App, Widget und Themen-Icon in den Farben des Systems: Hintergrundbild ab Android 12, Akzentfarbe unter Windows, sonst Teal. Gewählte Farben und die mit Bedeutung (Priorität, Dringlichkeit, Swipes) bleiben | N | Fertig | S | UIX-05 | Von dir festgelegt |
| UIX-22 | Lockere und kompakte Bereiche | Umschalter oben rechts in „Listen“, „Activities“ und „Belohnung“, jeder Bereich merkt sich seine Wahl | N | Fertig | S | UIX-06 | Ausdrücklich gefordert |

### 9. Belohnungen und Erfahrung

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| RPG-01 | Mehrere Währungen | Name, Symbol, Farbe | N, P | Fertig | S | RPG-02 | Ausdrücklich gefordert |
| RPG-02 | Buchungsjournal | Jede Gutschrift und Ausgabe ist eine Buchung. Guthaben und Level werden berechnet | E | Fertig | M | SYN-02 | Nur so stimmen Stände nach Korrektur und Sync |
| RPG-03 | Ertrag für Tasks | Währung und Skill-Erfahrung beim Abschluss, Rücknahme beim Öffnen | N, P, L | Fertig | S | RPG-01, RPG-04, TSK-04 | Kern des Systems |
| RPG-04 | Skills | Erfahrung, Level, einstellbare Levelkurve | N, P, L | Fertig | M | RPG-02 | Ausdrücklich gefordert |
| RPG-05 | Ertrag für Activities | Pro Metrik und Einheit, mit Skalierung. Lange Strecken bringen überproportional mehr | N | Fertig | M | RPG-01, RPG-04, ACT-06 | Ausdrücklich gefordert |
| RPG-06 | Reward-Shop | Rewards anlegen und kaufen, Preis in einer oder mehreren Währungen | N, P, L | Fertig | M | RPG-01 | Ausdrücklich gefordert |
| RPG-07 | Inventar | Käufe landen dort und werden von dort eingelöst | N, L | Fertig | S | RPG-06 | Ausdrücklich gefordert |
| RPG-08 | Steigende Preise | Faktor pro Kauf, wahlweise fester Aufschlag, je Währung einstellbar | N, L | Fertig | S | RPG-06 | Ausdrücklich gefordert |
| RPG-09 | Preis-Abkühlung | Ohne Kauf sinkt der Preis langsam zum Grundpreis zurück, je Währung einstellbar | E | Fertig | S | RPG-08 | Auf deinen Wunsch aufgenommen. Mit Faktor wird sonst jeder Reward irgendwann unbezahlbar |
| RPG-10 | Stückzahl | Begrenzt oder unbegrenzt kaufbar | L, P | Fertig | S | RPG-06 | Kleine Ergänzung |
| RPG-11 | XP-Slider | Ein einzelner Regler pro Task bestimmt die XP, keine getrennten Faktoren | N, L | Fertig | S | RPG-03 | Von dir festgelegt, statt Schwierigkeit, Dringlichkeit und Angst |
| RPG-12 | Charakterkopf | Gesamtlevel, XP-Balken und Guthaben der ersten drei Währungen kompakt oben | L, P | Fertig | S | RPG-01, RPG-04 | Macht Fortschritt sichtbar, ausblendbar |
| RPG-13 | Erträge nach Tag | Eigener Skill oder Betrag je Tag, etwa XP für Mathe. Tasks ohne eigenen Skill geben ihre XP den Skills ihrer Tags | E | Fertig | M | LST-11, RPG-02 | Tags gibt es seit M13. So bekommt jedes Fach einen eigenen Skill |
| RPG-14 | XP anpassen | XP je Skill und ohne Skill von Hand setzen, unter „Erweitert“ in den Einstellungen | N | Fertig | S | RPG-02 | Ausdrücklich gefordert. Gebucht wird nur der Unterschied, der Verlauf bleibt |
| RPG-19 | Goals belohnen | XP, Skills und Währungen je eingehaltenem Zeitraum, mit Rücknahme nach Korrekturen wie bei Tasks | N | Fertig | M | ACT-07, RPG-02 | Ausdrücklich gefordert |
| RPG-21 | Rewards mit Laufzeit | Einlösen von „1 h Zocken“ startet gleich den Timer, auf Wunsch zählt die Zeit für eine Activity | E | Fertig | S | RPG-07, TRK-03 | Eine gekaufte Stunde endet dann auch nach einer Stunde |
| RPG-23 | Belohnungen sortieren | Bereiche, Ordner, Rewards, Inventar, Skills und Währungen am Griff ordnen, auch in Ordner hinein und heraus | N | Fertig | S | RPG-06, LST-17 | Ausdrücklich gefordert. Bestimmt auch, welche drei Währungen oben stehen |
| RPG-24 | Kredit | Je Währung ein Rahmen, bis zu dem der Stand unter null fallen darf | N | Fertig | S | RPG-01, RPG-06 | Ausdrücklich gefordert |
| RPG-25 | Kleine Beträge | XP und Währungen mit Nachkommastellen. Das Journal sammelt Beträge unter 1, bis ein ganzer zusammenkommt | N | Fertig | M | RPG-02 | Ausdrücklich gefordert |
| RPG-26 | Halbe XP für Subtasks | Neue Subtasks bekommen halb so viele XP wie ihr Elternteil | N | Fertig | S | RPG-11 | Ausdrücklich gefordert |
| RPG-27 | Level-Up-Belohnungen | Währung oder Reward für neue Level, für das Gesamtlevel, einen oder jeden Skill, skalierbar mit Faktor und Aufschlag, auch nur alle paar Level | N | Fertig | M | RPG-02, RPG-04, RPG-07 | Ausdrücklich gefordert |
| RPG-28 | Belohnung in geteilten Listen | Je Ordner oder Task einstellbar, ob alle, die Zugewiesenen oder nur die Erledigenden sie bekommen. Fremde Währungen ordnet jeder einer eigenen zu | N | Fertig | M | TSK-15, RPG-02 | Ausdrücklich gefordert |
| RPG-29 | Geteilte Währungen, Skills und Rewards | In einem geteilten Profil je Element privat oder für alle. Jede Person hat ihren eigenen Stand, auf Wunsch gibt es eine gemeinsame Kasse oder ein gemeinsames Level | N | Fertig | L | TSK-15, PRF-02, PRF-03 | Ausdrücklich gefordert |

### 10. Profile

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| PRF-01 | Getrennte Profile | Bereiche wie privat und Arbeit, Wechsel mit einem Tipp oder langem Tippen | N | Fertig | M | LST-06, ACT-01 | Datenmodell ab Base mit einem Standardprofil |
| PRF-02 | Skills teilen | Ein Skill gilt in mehreren Profilen | N | Fertig | S | PRF-01, RPG-04 | Ausdrücklich gefordert |
| PRF-03 | Währungen und Activities teilen | Gleiche Technik wie bei Skills, auch für Rewards | N | Fertig | S | PRF-01, RPG-01 | Ausdrücklich gefordert |

### 11. Integrationen

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| INT-01 | Feste Verbindungen | Health Connect, Garmin und Strava in den Einstellungen, einzeln verbunden und getrennt | N, P | Base | S | PLT-01 | Von dir festgelegt |
| INT-02 | Health Connect | Trainings, Distanz, Schritte, Puls und Kalorien lesen, auch von Garmin | P, N | Fertig | L | INT-01, INT-03, PLT-02 | Ein Weg für viele Uhren, ohne Server |
| INT-03 | Statistiken zuordnen | Jede abrufbare Statistik wird einzeln eingebunden und von Hand einer Metrik zugeordnet | N | Fertig | M | INT-01, ACT-03 | Von dir festgelegt |
| INT-04 | Garmin Personal API | Eigene Daten direkt abrufen, mit selbst erzeugtem Schlüssel | N | Fertig | M | INT-01, INT-03 | Von dir gewünscht |
| INT-06 | Doppelte erkennen | Manueller und importierter Eintrag zur gleichen Zeit werden zusammengeführt | P, E | Fertig | M | INT-02 | Sonst doppelte Belohnung |
| INT-07 | Strava | Eigene Anbindung | P | Fertig | L | INT-01, INT-03 | Von dir als Verbindung genannt |
| INT-12 | Bildschirmzeit | Nutzungszeit einzelner Apps oder aller zusammen als Quelle, Zuordnung wie bei anderen Statistiken | E | Fertig | M | INT-03, ACT-14, PLT-02 | „Höchstens 1 h Social Media“ misst sich selbst. Braucht den Nutzungszugriff von Android |

### 13. Daten, Backup und Sync

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| SYN-01 | Lokale Datenbank | SQLite über drift, geprüfte Migrationen | N | Base | M | PLT-01 | Offline-First |
| SYN-02 | Änderungsprotokoll | Jede Änderung wird in derselben Transaktion protokolliert | N, P, S | Base | M | SYN-01 | Hält den Sync offen. Nachrüsten beträfe jeden Schreibweg |
| SYN-03 | Backup und Wiederherstellung | Eine Datei exportieren und einspielen | L, S | Base | S | SYN-01 | Ohne Sicherung keine ernsthafte Nutzung |
| SYN-04 | Automatisches Backup | Zeitgesteuert, mit begrenzter Anzahl | S | Fertig | S | SYN-03 | Menschen vergessen Backups |
| SYN-05 | Ordner-Sync | Jedes Gerät schreibt eigene Dateien in einen Ordner, Syncthing überträgt | N, P, S | Base | L | SYN-02 | Von dir festgelegt: alle Geräte haben immer den gleichen Stand |
| SYN-06 | Konflikte | Zusammenführen pro Feld, die jüngere Änderung gewinnt | P, S | Base | S | SYN-02 | Folgt aus Ordner-Sync |
| SYN-07 | Verdichten | Viele eigene Dateien durch einen Gesamtstand ersetzen | P, S | Base | S | SYN-05 | Sonst wächst der Ordner endlos |
| SYN-12 | Export | CSV und JSON zur Auswertung | S | Fertig | S | ACT-06 | Deine Daten bleiben nutzbar |
| SYN-13 | Änderungsverlauf | Je Task: welches Feld wann auf welchem Gerät geändert wurde, jede Änderung lässt sich einzeln zurücknehmen | E | Fertig | S | SYN-02 | Fällt fast nebenbei ab |
| SYN-15 | Abgleich im Hintergrund | Android liest den Ordner auch bei geschlossener App ein | E | Fertig | M | SYN-05 | Base gleicht beim Öffnen und im Vordergrund ab. Für Erinnerungen auf mehreren Geräten reicht das nicht |
| SYN-16 | Packs | Ausgewählte Listen, Tasks, Vorlagen, Activities, Skills, Rewards, Ansichten und Tags eines Profils als Datei weitergeben und importieren. Sechs sind dabei, vier zum Einstieg und zwei zum Testen | N | Fertig | L | SYN-02, PRF-01 | Ausdrücklich gefordert, macht fertige Konfigurationen austauschbar |
| SYN-17 | Automatischer Export | Tasks und Einträge stündlich, täglich oder wöchentlich als Markdown, CSV oder JSON in einen Ordner schreiben | E | Fertig | S | SYN-04, SYN-12 | Für Obsidian, Excel oder eigene Skripte. Gegenstück zur Eingangsdatei |
| SYN-18 | Einzelnes aus dem Backup holen | Eine Liste, einen Task, eine Activity oder anderes zurückholen, statt alles zurückzusetzen | E | Fertig | M | SYN-03, SYN-16 | Ein Backup setzt sonst immer alle Geräte zurück |
| SYN-19 | Status der Geräte | Je Gerät: zuletzt da, Version der Daten, offene Dateien. Hinweis in „Heute“ und als Benachrichtigung, wenn eines tagelang schweigt oder eine andere Version hat | E | Fertig | S | SYN-05, PLT-09 | Eine ältere App hält das Einlesen an. Bisher merkte man das nur an fehlenden Daten |

### 14. Statistik und Rückblick

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| STA-01 | Verlauf | Einträge und Zeiten nach Tag, Woche und Monat | S | Fertig | M | ACT-06, TRK-08 | Ohne Rückblick ist Tracking zwecklos |
| STA-02 | Diagramme | Verlauf je Activity und Metrik | L, S | Fertig | M | STA-01 | Fortschritt erkennen |
| STA-03 | Serien | Aufeinanderfolgende Erfüllung bei Templates und Goals | S, E | Fertig | S | TPL-04, ACT-07 | Starke Motivation bei wenig Aufwand |
| STA-06 | Jahresübersicht | Kalenderraster nach Intensität | E | Fertig | S | STA-01 | Lücken und starke Phasen eines Jahres auf einen Blick |
| STA-07 | Prognose und Trend | „Bei diesem Tempo am 27. erreicht“, dazu ein gleitender Durchschnitt im Diagramm | E | Fertig | S | STA-02, ACT-07 | Macht aus dem Rückblick eine Hilfe für heute |
| STA-08 | Zusammenhänge | Zwei Metriken gegeneinander, etwa Schlaf und Trainingsleistung | E | Fertig | M | STA-02, ACT-15 | Der eigentliche Lohn für jahrelanges Tracken |
| STA-09 | SQL-Konsole | Eigene Abfragen auf der Datenbank, nur lesend, speicherbar und als Diagramm darstellbar | E | Fertig | M | SYN-01, STA-02 | Beantwortet jede Frage, für die es keine Seite gibt |
| STA-10 | Task-Statistik | Erledigte, verpasste und verschobene Tasks nach Zeitraum, Liste und Tag, Pünktlichkeit, geschätzte gegen getrackte Zeit | E | Fertig | M | TSK-10, TSK-14, STA-01 | Der Verlauf kennt bisher nur Getracktes |
| STA-11 | Statistik je Person | Für jeden geteilten Ordner: wer was erledigt, nach Liste und Wochentag, für andere übernommen, Pünktlichkeit, Offenes, wer zuletzt dran war, Zeit, Guthaben und Käufe | N | Fertig | M | TSK-15, STA-10 | Ausdrücklich gefordert |

### 15. Plattform und Technik

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| PLT-01 | Projektgerüst | Ein Flutter-Paket, Prüfregeln, Tests, ein Prüfbefehl | N | Base | S | – | Voraussetzung für alles |
| PLT-02 | Berechtigungen | Erst bei Bedarf fragen, mit Erklärung, Ersatzverhalten und Statusseite | E | Base | S | PLT-01 | Android verweigert exakte Alarme standardmäßig |
| PLT-03 | Neustart und Update | Alarme und Geofences wiederherstellen | S | Fertig | S | PLT-02 | Android löscht beide beim Neustart |
| PLT-04 | Hinweis zur Akkuoptimierung | Anleitung je Hersteller | E | Fertig | S | PLT-02 | Häufige Ursache ausbleibender Alarme |
| PLT-05 | Windows-Version | Desktop als zweites Gerät | N, P | Base | M | SYN-05, UIX-12 | Von dir festgelegt: mehrere Android-Geräte und Windows |
| PLT-09 | Diagnoseseite | Anstehende Alarme, Geofences, letzte Importe, Fehler | E | Fertig | S | PLT-03 | Macht Hintergrundverhalten sichtbar und testbar |
| PLT-10 | Browser-Version | Dieselbe App im Browser. Chrome und Edge gleichen über denselben Ordner ab, andere Browser über Backups | N | Fertig | L | SYN-05, PLT-05 | Ausdrücklich gefordert. Läuft am PC auch ohne Visual Studio |
| PLT-11 | Große Datenmengen | Start, Listen, Verlauf und Abgleich mit 10.000 Tasks und 100.000 Einträgen messen und Engpässe beheben | E | Fertig | M | SYN-05, STA-01 | Die Werte vom Handy stehen in der [Architektur](ARCHITECTURE.md#10-leistung-nach-jahren) |

## Aktiv dagegen entschieden

### 6. Tracking

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| TRK-19 | Eigene GPS-Aufzeichnung | Strecke selbst messen | L | Aktiv dagegen | L | – | Von dir bestätigt: FitTODO ist kein GPS-Tracker |

### 8. Bedienung und Darstellung

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| UIX-10 | Sichtbarer Zweitweg für Gesten | Zu jeder Geste zusätzlich ein Menüpunkt | P | Aktiv dagegen | S | – | Deine Vorgabe: Gesten dürfen der einzige Weg sein |

### 9. Belohnungen und Erfahrung

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| RPG-17 | Echtgeld-Käufe | Inhalte gegen Geld | E | Aktiv dagegen | L | – | Verfälscht ein System, das eigene Leistung belohnt |

### 11. Integrationen

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| INT-05 | Garmin-Programm für Firmen | Starter oder Enterprise mit Push | P | Aktiv dagegen | L | – | Nur für Organisationen, liefert per Push an einen Server. Beides passt nicht zu uns |

### 12. Erweiterbarkeit

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| PLG-01 | Plugins | Module, Pakete, Skripte oder nachgeladener Code | N | Aktiv dagegen | L | – | Von dir gestrichen. Verbindungen sind fest eingebaut und abschaltbar (INT-01) |

### 13. Daten, Backup und Sync

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| SYN-10 | Datenbankdatei synchronisieren | SQLite-Datei direkt in den Sync-Ordner legen | P | Aktiv dagegen | S | – | Gefahr beschädigter Daten |
| SYN-11 | Eigener Server und Konto | Zentraler Dienst | S, M | Aktiv dagegen | L | – | Widerspricht Offline-First und verursacht Kosten |
| SYN-14 | Nutzungsdaten sammeln | Telemetrie oder Werbung | E | Aktiv dagegen | S | – | Gesundheits- und Standortdaten bleiben auf deinen Geräten |

### 15. Plattform und Technik

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| PLT-08 | Play-Store-Tauglichkeit | Erklärungen, Videos und Datenschutzseite für die Prüfung | E | Aktiv dagegen | M | – | Nur für den Privatgebrauch, Store-Regeln spielen keine Rolle |

## Noch nicht implementiert

### 1. Tasks und Subtasks

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| TSK-12 | Anhänge | Bilder, Dateien und Links am Task | M, S | Optional | M | TSK-01 | Dateien machen den Ordner-Sync deutlich schwerer |
| TSK-13 | Abhängigkeiten | Task ist blockiert, bis ein anderer fertig ist | S | Optional | M | TSK-01 | Reihenfolge und Subtasks decken viel ab |
| TSK-17 | Verweise | `[[Titel]]` in der Beschreibung verlinkt Tasks, Listen und Activities. Das Ziel zeigt, wo es erwähnt wird | E | Optional | M | INP-08 | Zusammenhänge, die kein Elternteil und keine Liste ausdrückt |
| TSK-21 | Nächster Schritt | Schalter „Der Reihe nach“ am Elternteil: Nur der erste offene Subtask erscheint in „Heute“ und in Listen, der nächste rückt nach dem Abhaken nach | E | Optional | M | TSK-02, TSK-20 | Ein Projekt zeigt, was jetzt dran ist. Deckt den häufigsten Fall der Abhängigkeiten (TSK-13) ab, ohne sie zu pflegen |
| TSK-22 | Warten auf | Ein Task wartet auf eine Person oder Sache, mit Tag zum Nachfassen. Bis dahin fehlt er in „Heute“, eine feste Ansicht sammelt alles Wartende | E | Optional | M | DAT-03, LST-06 | „Beginn“ blendet auch aus, sagt aber nicht, worauf man wartet |
| TSK-23 | Projekt ruhen lassen | Ein Task ruht mit allen Subtasks, bis zu einem Tag oder auf unbestimmte Zeit. Termine bleiben stehen, Erinnerungen schweigen | E | Optional | M | TSK-02, DAT-06 | Ein „Beginn“ am Projekt wirkt bisher nicht auf seine Subtasks |
| TSK-24 | Projekttagebuch | Datierte Notizen am Task. In geteilten Ordnern stehen sie mit Namen da und dienen als Kommentare | E | Optional | M | INP-07, TSK-15 | Die Beschreibung zeigt den Stand, aber nicht, wie es dazu kam |
| TSK-25 | Gliederung | Ein Projekt mit allen Ebenen auf einer Seite: auf- und zuklappen, per Swipe ein- und ausrücken, Enter legt die nächste Zeile an | E | Optional | L | TSK-02, UIX-03 | Bei beliebiger Tiefe öffnet man sonst jede Ebene einzeln |

### 2. Templates, Auslöser und Wiederholung

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| TPL-11 | Vorschau | Kommende Instanzen in Ansichten zeigen | S | Optional | M | TPL-03 | Lohnt erst mit Zeitplan (DAT-11) |
| TPL-13 | Verkettung | Abschluss eines Tasks löst ein Template aus | P | Optional | S | TPL-01 | Mächtig, braucht Schutz vor Schleifen |
| TPL-15 | Instanz unter festem Elternteil | Neue Instanz wird Subtask eines laufenden Projekts | E | Optional | S | TPL-01, TSK-03 | Nützlich, aber selten |
| TPL-16 | Dauer aus Erfahrung | Vorlagen schlagen die Dauer aus den getrackten Zeiten früherer Instanzen vor | E | Optional | S | TPL-01, TSK-14 | Schätzungen werden von selbst besser |
| TPL-17 | Mehrmals am Tag | Wiederholung zu mehreren Uhrzeiten, etwa 8, 14 und 20 Uhr | E | Optional | M | TPL-03, TPL-04 | Medikamente und kurze Übungen. Bisher gibt es nur ganze Tage |
| TPL-18 | Platzhalter | `{Datum}`, `{KW}` und `{Nr}` im Titel, dazu Felder, die beim Auslösen abgefragt werden | E | Optional | M | TPL-01 | Instanzen lassen sich unterscheiden, ohne sie umzubenennen |
| TPL-19 | Bluetooth-Auslöser | Verbinden oder Trennen eines Geräts löst eine Vorlage aus oder öffnet ein Tracking-Fenster, etwa Auto oder Kopfhörer | E | Nicht geplant | M | TPL-01, TRK-01, PLT-02 | Von dir als nicht geplant festgelegt. Orte und NFC-Tags lösen schon aus (TPL-06, TPL-12) |
| TPL-23 | Projektvorlage mit Zieltag | Fragt beim Auslösen nach dem Zieltag und rechnet von ihm zurück, etwa „14 Tage vor dem Umzug“ | E | Optional | M | TPL-02, DAT-04 | Relative Termine zählen bisher nur vorwärts ab dem Auslösen |
| TPL-24 | Reihum | Jede Wiederholung nimmt den nächsten Titel einer Reihe (Bad, Küche, Fenster) oder weist die nächste Person zu | E | Optional | M | TPL-03, TSK-15 | Ein Putzplan braucht sonst mehrere versetzte Vorlagen |
| TPL-25 | Saison und Ende | Wiederholung nur in gewählten Monaten, bis zu einem Tag oder für eine feste Anzahl | E | Optional | S | TPL-03 | Rasenmähen von April bis Oktober, zehn Termine Physiotherapie. Bisher endet keine Wiederholung von selbst |
| TPL-26 | Feiertage | Feiertage des gewählten Bundeslands offline berechnen. Wiederholungen lassen sie aus oder rücken auf den nächsten Werktag | E | Optional | M | TPL-03 | `*werktags` heißt bisher Montag bis Freitag, auch an Weihnachten |

### 3. Termine, Priorität und Erinnerung

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| DAT-10 | Gerätekalender anzeigen | Termine lesend in „Heute“ | S | Optional | M | LST-06 | Weitere Berechtigung, kein Kernnutzen |
| DAT-11 | Zeitplan | Tagesansicht mit Zeitblöcken | S | Optional | L | DAT-02 | Großer Aufwand auf kleinem Bildschirm |
| DAT-12 | Energiestand | Energiebalken beeinflusst die Sortierung | L | Nicht geplant | M | DAT-09 | Zusätzlicher Pflegeaufwand, in deinen Notizen nicht erwähnt |
| DAT-14 | Dringlichkeit einstellen | Gewicht von Priorität und Frist sowie den Vorlauf wählen | E | Optional | S | DAT-09 | Halb und halb und 14 Tage sind bisher fest |
| DAT-15 | Tagesbudget | „Heute“ zeigt die Summe der erwarteten Dauern gegen deine verfügbare Zeit | E | Optional | S | TSK-14, LST-06 | Zeigt morgens, ob der Tag überladen ist |
| DAT-18 | Termine mitziehen | Verschiebst du ein Projekt, rücken die Termine seiner offenen Subtasks auf Nachfrage um gleich viele Tage mit | E | Optional | S | TSK-02, DAT-02 | Eine verschobene Abgabe heißt sonst, jeden Subtask einzeln anzufassen |
| DAT-19 | Spätester Beginn | Fälligkeit minus verbleibende Dauer, samt offenen Subtasks. Fließt in die Dringlichkeit ein und meldet „heute anfangen“ | E | Optional | M | DAT-09, TSK-14 | Zwei Aufgaben mit derselben Frist sind nicht gleich dringend, wenn eine 10 Minuten und die andere 10 Stunden braucht |
| DAT-20 | Wochenplanung | Sieben Tage mit ihrer Auslastung untereinander. Überfälliges und Tasks ohne Termin lassen sich auf die Tage ziehen | E | Optional | M | DAT-15, LST-07 | Zwischen „Heute“ und dem Zeitplan (DAT-11) fehlt die Ebene, auf der man eine Woche verteilt |

### 4. Listen und Ansichten

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| LST-13 | Boards | Kanban oder Eisenhower-Matrix | S | Optional | L | LST-08 | Auf dem Handy wenig Platz |
| LST-16 | Abschnitte | Überschriften innerhalb einer Liste | S | Optional | S | LST-01 | Unterlisten erfüllen den Zweck meist |
| LST-18 | Filter mit UND, ODER, NICHT | Bedingungen frei verknüpfen, dazu Dauer, Status und „nicht angefasst seit“ | E | Optional | M | LST-08 | „#Arbeit, aber nicht #Warten, unter 30 min“ geht bisher nicht |
| LST-19 | Gruppieren und mehrstufig sortieren | Zwischenüberschriften nach Liste, Tag, Termin oder Priorität, mehrere Sortierungen nacheinander | E | Optional | M | LST-07 | Bisher drei feste Sortierungen. Deckt Abschnitte (LST-16) weitgehend ab |
| LST-20 | Suche über alles | Findet auch Notizen von Einträgen, Activities und Rewards | E | Optional | S | LST-09 | Einträge haben Notizen, die bisher keine Suche findet |
| LST-24 | Durchsicht | Tasks einer Ansicht einzeln als Karten durchgehen und per Swipe planen, einordnen, verwerfen oder behalten. Listen und Projekte bekommen auf Wunsch einen Abstand, nach dem „Heute“ an ihre Durchsicht erinnert | E | Optional | M | UIX-03, LST-08 | Räumt „Ohne Liste“ auf und verhindert, dass alte Tasks unbemerkt liegen bleiben |
| LST-25 | Projektübersicht | Alle Tasks mit offenen Subtasks auf einer Seite: Fortschritt, verbleibende Dauer, nächster Schritt, Frist, letzte Änderung. Projekte ohne nächsten Schritt fallen auf | E | Optional | M | TSK-06, TSK-14, SYN-13 | Der Stand aller Projekte ist bisher nur einzeln zu sehen |
| LST-26 | Was jetzt? | Verfügbare Zeit und Tag wählen, die App schlägt drei passende Tasks vor, auf Wunsch per Zufall | E | Optional | S | DAT-09, TSK-14, LST-11 | Nutzt Dauer und Dringlichkeit, wenn 20 Minuten frei sind |
| LST-27 | Notiz und Archiv für Listen | Notiz in Markdown oben in der Liste. Abgeschlossene Listen ins Archiv legen, statt sie zu löschen | E | Optional | S | LST-01, INP-07 | Listen haben bisher keine Notiz, und fertige bleiben stehen oder müssen gelöscht werden |

### 5. Activities, Metriken und Goals

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| ACT-24 | Goals in „Heute“ | Heute noch offene Goals stehen unter den Tasks, mit Stand und Taste zum Tracken. Je Goal abschaltbar | E | Optional | S | ACT-07, LST-06 | „Heute“ zeigt dann alles, was heute ansteht, nicht nur Tasks |

### 6. Tracking

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| TRK-13 | Parallele Sitzungen | Mehrere Stoppuhren gleichzeitig | E | Optional | M | TRK-02 | Standard ist eine Sitzung. Das Modell erlaubt mehr |
| TRK-16 | Pausenerinnerung | Hinweis nach langer Arbeitszeit | S | Nicht geplant | S | TRK-08 | Für Schreibtischarbeit gedacht |
| TRK-17 | Leerlauferkennung | Untätige Zeit herausrechnen | S | Nicht geplant | M | TRK-08 | Beruht auf Maus und Tastatur, am Handy ohne Aussage |
| TRK-25 | Nicht stören | Schaltet beim Tracken „Bitte nicht stören“ ein und danach wieder aus, je Activity und für Zeit auf Tasks wählbar | E | Optional | S | TRK-02, PLT-02 | Fokuszeit ohne einen zweiten Handgriff. Braucht den Zugriff auf „Bitte nicht stören“ von Android |

### 7. Eingabe

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| INP-06 | Bilder und Dateien teilen | Als Anhang übernehmen | M | Optional | S | INP-05, TSK-12 | Hängt an der Entscheidung zu Anhängen |
| INP-09 | Checkliste zu Subtasks | Zeilen einer Checkliste umwandeln | E | Optional | S | INP-08, TSK-02 | Aus Notiz wird Plan |
| INP-12 | Spracheingabe | Eigene Spracherkennung | E | Nicht geplant | L | – | Die Tastatur bringt ein Mikrofon mit |
| INP-13 | KI-Erfassung | Tasks aus freiem Text erzeugen | S | Nicht geplant | L | – | Widerspricht Offline-First, solange sie einen Dienst braucht |
| INP-21 | Liste als Text bearbeiten | Eine Liste oder ein Projekt als Text mit Kurzsyntax öffnen, umschreiben und übernehmen. Davor zeigt die App, was sich ändert | E | Optional | L | INP-02, INP-14, TSK-02 | Zwanzig Tasks auf einmal umbenennen, umordnen und datieren. Braucht eine sichere Zuordnung der Zeilen |
| INP-22 | Kurzsyntax für vorhandene Tasks | `p2 @mo #Büro` auch im Titel eines vorhandenen Tasks und für eine ganze Mehrfachauswahl | E | Optional | S | INP-02, TSK-11 | Bisher gilt die Kurzsyntax nur beim Anlegen |
| INP-23 | Eigene Kürzel | Selbst gewählte Kürzel stehen für ein Stück Kurzsyntax, etwa `;e` für `#Einkauf @sa p2` | E | Optional | S | INP-02 | Kürzer als eine Vorlage und mit anderem kombinierbar |
| INP-24 | Eingerückt einfügen | Eingerückte Zeilen werden beim Einfügen zu Subtasks | E | Optional | S | INP-14, TSK-02 | Ganze Projekte aus einer Notiz übernehmen. Bisher geht die Einrückung verloren |
| INP-25 | Text aus Fotos | Handzettel, Tafel oder Brief fotografieren, erkannte Zeilen auswählen und als Tasks anlegen. Die Erkennung läuft auf dem Gerät | E | Optional | M | INP-14 | Papier ist die letzte Quelle, die man noch abtippen muss |
| INP-26 | Markierten Text übernehmen | „Als Task ablegen“ im Menü für markierten Text, in Apps mit dem üblichen Textmenü von Android | E | Optional | S | INP-05 | Ein Schritt weniger als über das Teilen-Menü |
| INP-27 | Erinnerung und Ort in der Kurzsyntax | Eigene Zeichen für „30 min vorher erinnern“ und für einen gespeicherten Ort | E | Optional | S | INP-02, DAT-06, DAT-13 | Die letzten häufigen Angaben, für die man die Task-Seite öffnen muss |

### 8. Bedienung und Darstellung

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| UIX-07 | Übersetzbare Texte | Deutsch zuerst, alle Texte ausgelagert, Englisch später ohne Umbau | E | Nicht geplant | S | PLT-01 | Private App auf Deutsch. Ausgelagerte Texte würden den Code nur aufblähen |
| UIX-08 | Klänge und Haptik | Eigene Töne für Abschluss, Level und Timer | L | Optional | S | TRK-03 | Geschmackssache |
| UIX-11 | Suche in Einstellungen | Optionen per Text finden | S | Optional | S | – | Lohnt mit vielen Optionen |
| UIX-17 | Navigation anpassen | Bereiche ordnen und ausblenden, Startbereich wählen, eine eigene Ansicht als Bereich ablegen | E | Optional | S | UIX-01, LST-08 | Nicht jeder Bereich wird täglich gebraucht |
| UIX-18 | Eigene Startseite | Bausteine frei anordnen: Goals, Ansichten, Diagramme, Schnellstart | E | Optional | M | UIX-17, STA-02 | Lohnt, wenn eine eigene Ansicht als Startbereich nicht reicht |
| UIX-19 | Aktionsmenü anpassen | Einträge beim langen Tippen ordnen und ausblenden, Doppeltipp frei belegen | E | Optional | S | UIX-02 | Swipes sind anpassbar, das Menü noch nicht |
| UIX-20 | Farbschema | Eigene Leitfarbe statt der dynamischen, reines Schwarz für OLED, je Profil eine andere Farbe | E | Optional | S | UIX-16, PRF-01 | Das Profil ist dann auf einen Blick erkennbar |
| UIX-21 | Befehlspalette per Geste | Die Palette aus UIX-14 auch ohne Tastatur öffnen, etwa durch langes Tippen auf die Suche | E | Optional | S | UIX-14 | Auf dem Handy ist sie bisher nur mit angeschlossener Tastatur erreichbar |
| UIX-23 | Zuletzt geöffnet | Die letzten Tasks, Listen und Activities per Geste auf die Navigation und ganz oben in der Befehlspalette | E | Optional | S | UIX-02, UIX-14 | Schneller Wechsel zwischen zwei Projekten, ohne den Weg über die Listen |

### 9. Belohnungen und Erfahrung

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| RPG-15 | Strafen | Abzug für verpasste Tasks | E | Nicht geplant | S | RPG-02, TPL-04 | Bestraft Krankheit und Urlaub. Belohnen passt besser zu deinen Notizen |
| RPG-16 | Erfolge | Abzeichen für Meilensteine | E | Optional | M | STA-02 | Nett, trägt aber nicht |
| RPG-18 | Dauerhafte Items | Nicht verbrauchbar oder direkt im Inventar angelegt | L | Optional | S | RPG-07 | Vorbild vorhanden, Nutzen offen |
| RPG-20 | Boni und Multiplikatoren | Mehr Ertrag für pünktliches Erledigen, lange Serien oder Aktionstage | E | Optional | M | RPG-02, STA-03 | Reizvoll, macht Erträge aber schwerer nachvollziehbar |
| RPG-22 | Währungen tauschen | Eigener Wechselkurs, wahlweise mit Verlust | E | Optional | S | RPG-01, RPG-02 | Ersparnisse stecken sonst in einer Währung fest |
| RPG-30 | Etappen | Ein Projekt zahlt einen Teil seiner Belohnung schon bei 25, 50 und 75 % Fortschritt aus | E | Optional | S | RPG-03, TSK-06 | Große Projekte belohnen sonst erst ganz am Ende |
| RPG-31 | Sparziel | Einen Reward als Ziel anheften: Balken im Kopf und „bei diesem Tempo in 6 Tagen“ | E | Optional | S | RPG-06, RPG-12, STA-07 | Die Prognose gibt es für Goals, für das Sparen noch nicht |

### 10. Profile

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| PRF-04 | Alle Profile zugleich | Gemeinsame „Heute“-Ansicht | E | Optional | S | PRF-01 | Praktisch, weicht die Trennung aber auf |
| PRF-05 | Automatischer Wechsel | Profil nach Uhrzeit oder Ort | E | Optional | S | PRF-01, TPL-07 | Komfort |

### 11. Integrationen

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| INT-08 | In Health Connect schreiben | Eigene Trainings weitergeben | E | Optional | M | INT-02 | Erst nützlich, wenn andere Apps mitlesen sollen |
| INT-09 | Import aus anderen Apps | Microsoft To Do, Todoist, Super Productivity | S | Optional | M | TSK-02, LST-01 | Einmaliger Nutzen beim Umstieg |
| INT-10 | Issue-Tracker und CalDAV | Jira, GitHub, Kalenderserver | S | Nicht geplant | L | – | Anderes Einsatzgebiet |
| INT-11 | Schnittstelle für Automatisierung | Tasker und ähnliche Apps dürfen Templates auslösen und Einträge anlegen | E | Nicht geplant | M | TPL-02, ACT-06 | Von dir als nicht geplant festgelegt. Skripte legen Tasks über die Eingangsdatei an (INP-15) |
| INT-13 | Aufruf durch Gemini | Tasks und Einträge über AppFunctions von Android anlegen | E | Nicht geplant | M | INP-02 | Google verlangt eine Anmeldung und ein Bundle in einem Testkanal, dazu ist die Schnittstelle noch experimentell |
| INT-14 | In den Gerätekalender schreiben | Geplante Tasks mit Uhrzeit erscheinen in einem eigenen Kalender auf dem Handy, bei Änderungen zieht er nach | E | Optional | M | DAT-02, PLT-02 | Termine und Tasks nebeneinander in jeder Kalender-App. Gegenstück zu DAT-10 |

### 12. Erweiterbarkeit

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| PLG-02 | Wenn-dann-Regeln | Ereignisse wie „Goal erreicht“, „10 Tage nicht trainiert“ oder „Level gestiegen“ starten Vorlagen, Buchungen oder Hinweise | E | Optional | L | TPL-13, RPG-02, ACT-07 | Fest eingebaute Bausteine zum Kombinieren, kein fremder Code wie bei PLG-01 |

### 13. Daten, Backup und Sync

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| SYN-08 | Verschlüsselte Sync-Dateien | Schutz bei fremdem Speicher | P | Optional | M | SYN-05 | Syncthing verschlüsselt den Transport bereits |
| SYN-09 | WebDAV, Cloud-APIs, IPFS | Weitere Transportwege | P, S | Nicht geplant | L | SYN-05 | Syncthing ist gesetzt. Das Dateiformat lässt es offen |
| SYN-20 | Markdown in beide Richtungen | Ausgewählte Listen liegen als Markdown-Datei in einem Ordner, auch Änderungen an der Datei kommen zurück in die App | E | Optional | L | INP-15, SYN-17 | Tasks direkt in Obsidian abhaken. Bisher geht es nur getrennt: Eingang hinein, Export hinaus. Gleichzeitige Änderungen sind das Risiko |
| SYN-21 | Als Text weitergeben | Liste oder Projekt als eingerückte Checkliste kopieren oder über das Teilen-Menü senden | E | Optional | S | TSK-02 | Für Menschen ohne FitTODO. Der Export schreibt immer alles |

### 14. Statistik und Rückblick

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| STA-04 | Skill-Radar | Netzdiagramm der Skills | L | Optional | S | RPG-04 | Schön, wenig Aussage |
| STA-05 | Tagesabschluss | Kurzer Rückblick mit Notiz | S, M | Optional | M | STA-01 | Braucht eine feste Gewohnheit |
| STA-12 | Projektbericht | Je Projekt oder Liste und Zeitraum: Erledigtes, getrackte Zeit samt Subtasks, Verschobenes, als Markdown oder CSV | E | Optional | M | STA-10, TRK-08, SYN-12 | Wochenbericht und Stundenzettel. Die Zeit eines Projekts verteilt sich bisher auf seine Subtasks |
| STA-13 | Projektverlauf | Offene und erledigte Subtasks oder Stunden über die Zeit, mit voraussichtlichem Ende | E | Optional | M | STA-07, STA-10 | Zeigt, ob ein Projekt schrumpft oder schneller wächst, als man abarbeitet |

### 15. Plattform und Technik

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| PLT-06 | iOS, macOS, Linux | Weitere Plattformen | P, S | Nicht geplant | L | – | Android, Windows und Browser reichen |
| PLT-07 | Uhren-App | Eigene App für Wear OS oder Garmin | E | Nicht geplant | L | – | Health Connect liefert die Uhrdaten |
| PLT-12 | App-Sperre | Öffnen mit Fingerabdruck, wahlweise nur für einzelne Profile | E | Optional | S | PRF-01 | Schützt, wenn das Handy herumgereicht wird |
| PLT-13 | Update über den Sync-Ordner | Liegt eine neuere APK im Ordner, bietet die App die Installation an | E | Optional | M | SYN-05, SYN-19 | Alle Geräte kommen gemeinsam auf denselben Stand. Hängt an der Entwicklerprüfung von Android, siehe Roadmap |
