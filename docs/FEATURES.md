# Feature-Liste

Stand: 24.12.2026. **Entwurf, wartet auf Freigabe.** Begriffe sind in [ARCHITECTURE.md](ARCHITECTURE.md#1-begriffe-und-änderungen-am-domänenmodell) definiert, die Reihenfolge steht in [ROADMAP.md](ROADMAP.md).

## Legende

**Rang**
- **Base:** für die erste nutzbare Version nötig
- **Geplant:** kommt sicher, aber später
- **Optional:** sinnvoll, noch offen
- **Nicht geplant:** derzeit kein Bedarf
- **Aktiv dagegen:** aktiv dagegen entschieden, passt bewusst nicht zum Konzept

**Quelle:** N = deine Notizen, P = Prototyp, L = LifeRPG, S = Super Productivity, M = Microsoft To Do, **E = meine eigene Idee**

**Aufwand:** S = eine kleine, abgeschlossene Änderung. M = mehrere zusammenhängende Änderungen. L = eigener Teil-Meilenstein mit Risiken.

**Abhängigkeiten** nennt nur direkte Voraussetzungen. PLT-01 und SYN-01 gelten für alles und stehen nicht überall.

**Zuschnitt von Base:** Tasks mit Subtasks, Listen mit Unterlisten, Termine, Quick Add, Activities, das Tracking-Fenster und Activity-Ziele in Tasks. Wiederholung, Belohnungen, Profile, Geofence, Sync und Integrationen sind **Geplant**. Ihr Platz im Datenmodell ist ab Base vorgesehen.

## 1. Tasks und Subtasks

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| TSK-01 | Tasks verwalten | Anlegen, bearbeiten, abhaken, löschen, Detailansicht | N, P | Base | M | SYN-01, SYN-02 | Kern der App |
| TSK-02 | Verschachtelte Subtasks | Beliebige Tiefe, jeder Subtask ist ein vollwertiger Task | N, P | Base | M | TSK-01 | Nachrüsten war bei Super Productivity sehr teuer |
| TSK-03 | Elternteil ändern | Nachträglich setzen, wechseln oder lösen, mit Schutz vor Kreisen | N | Base | S | TSK-02 | Ausdrücklich gefordert |
| TSK-04 | Automatischer Abschluss | Pro Task: schließt, wenn alle Subtasks und Ziele erfüllt sind | N, P | Base | S | TSK-02, ACT-05 | Verbindet Tracking mit Tasks |
| TSK-05 | Subtasks ausblenden | In Übersichten standardmäßig aus, pro Ansicht umschaltbar | N, S | Base | S | TSK-02 | Ausdrücklich gefordert |
| TSK-06 | Fortschrittsring | Anteil erledigter Subtasks und Ziele am Haken | P | Base | S | TSK-02, ACT-05 | Macht den automatischen Abschluss nachvollziehbar |
| TSK-07 | Rückgängig | Nach Abhaken, Löschen und Verschieben | M, S | Base | S | TSK-01 | Voraussetzung für gefahrloses Swipen |
| TSK-08 | Verhalten bei offenen Kindern | Beim Abhaken des Elternteils: fragen, mit abschließen oder offen lassen | E | Geplant | S | TSK-02 | Base fragt immer, später einstellbar |
| TSK-09 | Task duplizieren | Mit Subtasks, Zielen und Belohnungen | S | Geplant | S | TSK-02 | Spart Tipparbeit |
| TSK-10 | Weitere Endzustände | „Wird nicht erledigt“ und „Verpasst“ neben „Erledigt“ | S | Geplant | S | TSK-01 | Nötig für ehrliche Statistik und TPL-04 |
| TSK-11 | Mehrfachauswahl | Mehrere Tasks verschieben, planen, abhaken | S | Geplant | M | UIX-02 | Häufige Aktion von Power-Usern |
| TSK-12 | Anhänge | Bilder, Dateien und Links am Task | M, S | Optional | M | TSK-01 | Dateien machen den Ordner-Sync deutlich schwerer |
| TSK-13 | Abhängigkeiten | Task ist blockiert, bis ein anderer fertig ist | S | Optional | M | TSK-01 | Reihenfolge und Subtasks decken viel ab |
| TSK-14 | Zeitschätzung | Erwartete Dauer, Vergleich mit getrackter Zeit | S, L | Geplant | S | TRK-08 | Kleine Ergänzung mit Planungsnutzen, kein Zielwert |
| TSK-15 | Zusammenarbeit | Geteilte Listen, Zuweisung an Personen | M | Aktiv dagegen | L | – | Bräuchte Konten, Rechte und Server. Ordner-Sync kennt keine Personen |

## 2. Templates, Auslöser und Wiederholung

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| TPL-01 | Templates und Instanzen | Template ist inaktiv. Auslösen kopiert den ganzen Baum als neue Instanz | N | Geplant | M | TSK-02, ACT-05 | Grundlage aller Auslöser, bewahrt die Historie |
| TPL-02 | Manuell auslösen | Ein Tipp auf das Template | N, P | Geplant | S | TPL-01 | Ausdrücklich gefordert |
| TPL-03 | Zeitliche Wiederholung | Täglich bis jährlich, Intervalle, Wochentage, n-ter Wochentag, letzter Tag | N, P, S | Geplant | L | TPL-01, DAT-08 | Direkt nach Base. Viele Sonderfälle, deshalb nicht in Base |
| TPL-04 | Verhalten bei Rückstand | Pro Template: eine aktive Instanz (alte ersetzen oder behalten) oder stapeln | N, S | Geplant | M | TPL-03, TSK-10 | Ausdrücklich gefordert. „Eine aktive“ hat zwei Lesarten |
| TPL-05 | Ab Erledigung | Nächster Termin zählt ab Abschluss statt nach Kalender | S | Geplant | S | TPL-03 | Typisch für Haushalt und Pflege |
| TPL-06 | Geofence-Auslöser | Beim Betreten, Verlassen oder Verweilen | N, P, L | Geplant | L | TPL-01, TPL-07, PLT-02, PLT-03 | Ausdrücklich gefordert, größtes Android-Risiko |
| TPL-07 | Orte verwalten | Name, Punkt, Radius ab 100 m, Karte | P, L | Geplant | M | – | Orte werden mehrfach verwendet |
| TPL-08 | Aussetzen und pausieren | Einzelnes Vorkommen überspringen, Serie bis Datum pausieren | S | Geplant | S | TPL-03 | Urlaub und Krankheit kommen immer |
| TPL-09 | Template-Änderung übertragen | Frage, ob offene Instanzen angepasst werden | S | Geplant | S | TPL-01 | Sonst wirkt eine Änderung scheinbar nicht |
| TPL-10 | Umwandeln | Task zu Template und zurück | E | Geplant | S | TPL-01 | So entstehen Templates in der Praxis |
| TPL-11 | Vorschau | Kommende Instanzen in Ansichten zeigen | S | Optional | M | TPL-03 | Lohnt erst mit Zeitplan (DAT-11) |
| TPL-12 | NFC-Auslöser | NFC-Tag löst Template aus oder öffnet ein Tracking-Fenster | E | Optional | M | TPL-01, TRK-01 | Sehr schneller Einstieg, z. B. Tag an der Klimmzugstange |
| TPL-13 | Verkettung | Abschluss eines Tasks löst ein Template aus | P | Optional | S | TPL-01 | Mächtig, braucht Schutz vor Schleifen |
| TPL-14 | Auslöse-Protokoll | Wann, wodurch und auf welchem Gerät ausgelöst wurde | P | Geplant | S | TPL-01 | Nötig, um Hintergrundprobleme zu verstehen |
| TPL-15 | Instanz unter festem Elternteil | Neue Instanz wird Subtask eines laufenden Projekts | E | Optional | S | TPL-01, TSK-03 | Nützlich, aber selten |

## 3. Termine, Priorität und Erinnerung

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| DAT-01 | Fälligkeit | Tag oder Tag mit Uhrzeit | N, P, M | Base | S | TSK-01 | Ausdrücklich gefordert |
| DAT-02 | Geplanter Start und geplantes Ende | Getrennt von der Fälligkeit | N, S | Base | S | TSK-01 | Ausdrücklich gefordert |
| DAT-03 | Beginn | Ab wann ein Task aktiv ist. Davor bleibt er aus „Heute“ heraus | N | Geplant | S | DAT-02 | Dein Beispiel „Beginn Montag“ braucht dieses vierte Feld |
| DAT-04 | Relative Termine | Versatz zum Vorkommen, z. B. geplant +1 Tag, fällig +4 Tage | N, S | Geplant | M | TPL-03, DAT-01, DAT-02, DAT-03 | Ausdrücklich gefordert |
| DAT-05 | Priorität | Vier Stufen: keine, niedrig, mittel, hoch | N, P, S | Base | S | TSK-01 | Ausdrücklich gefordert |
| DAT-06 | Erinnerungen | Mehrere pro Task, absolut oder relativ zu einem Termin | M, S, L | Geplant | M | DAT-01, DAT-02, PLT-02, PLT-03 | Wichtig, braucht aber verlässliche Alarme |
| DAT-07 | Aktionen in der Erinnerung | Erledigt und Schlummern ohne App-Start | S | Geplant | S | DAT-06 | Häufige Aktion muss schnell gehen |
| DAT-08 | Tageswechsel einstellen | Neuer Tag beginnt z. B. um 4 Uhr | S | Geplant | S | – | Verhindert falsche Serien nach Mitternacht |
| DAT-09 | Vorschlagsreihenfolge | Sortierung aus Priorität, Fälligkeit und Alter, mit einstellbaren Gewichten | L | Optional | M | DAT-01, DAT-05 | Reizvoll, aber nur gut mit echter Nutzungserfahrung |
| DAT-10 | Gerätekalender anzeigen | Termine lesend in „Heute“ | S | Optional | M | LST-06 | Weitere Berechtigung, kein Kernnutzen |
| DAT-11 | Zeitplan | Tagesansicht mit Zeitblöcken | S | Optional | L | DAT-02 | Großer Aufwand auf kleinem Bildschirm |
| DAT-12 | Energiestand | Energiebalken beeinflusst die Sortierung | L | Nicht geplant | M | DAT-09 | Zusätzlicher Pflegeaufwand, in deinen Notizen nicht erwähnt |

## 4. Listen und Ansichten

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| LST-01 | Listen verwalten | Name, Farbe, Symbol, Reihenfolge | N, P, M | Base | S | TSK-01 | Kernstruktur |
| LST-02 | Unterlisten | Beliebig verschachtelt, umhängbar | N | Base | M | LST-01 | Ausdrücklich gefordert |
| LST-03 | Task in mehreren Listen | Zusätzlich zur Hauptliste in weiteren Listen zeigen | P | Geplant | S | LST-01 | Datenmodell kann es ab Base, die Bedienung folgt später |
| LST-04 | Nicht zugeordnet | Eigene Liste für Tasks ohne Liste, mit Filter für Subtasks | N, P | Base | S | LST-01, TSK-05 | Ausdrücklich gefordert, zugleich Ziel von Quick Add |
| LST-05 | Bereich für Templates | Eigener Bereich für inaktive Tasks, nach Auslöser gruppiert | N | Geplant | S | TPL-01 | Ausdrücklich gefordert |
| LST-06 | Feste Ansichten | Heute (inkl. überfällig), Demnächst, Alle, Erledigt | L, S, M | Base | M | DAT-01, DAT-02 | Ohne „Heute“ ist die App im Alltag nicht nutzbar |
| LST-07 | Sortieren | Manuell per Ziehen, nach Termin, nach Priorität | M, S | Base | M | LST-01, DAT-01, DAT-05 | Manuelle Ordnung gehört zu Listen |
| LST-08 | Filter und eigene Ansichten | Filter kombinieren und als Ansicht speichern | S, P | Geplant | M | LST-06 | Hoher Nutzen für Power-User |
| LST-09 | Volltextsuche | Titel und Beschreibung | P, S, M | Geplant | M | TSK-01, INP-07 | Wird mit wachsendem Bestand wichtig |
| LST-10 | Unterlisten einbeziehen | Elternliste zeigt auf Wunsch die Tasks aller Unterlisten | E | Geplant | S | LST-02 | Folgefrage aus LST-02 |
| LST-11 | Tags | Freie Schlagworte quer zu Listen | S, M | Optional | M | TSK-01 | Mehrere Listen pro Task (LST-03) decken das meiste ab |
| LST-12 | Vorgaben pro Liste | Neue Tasks erben Priorität, Belohnung und Ähnliches | E | Optional | S | LST-01, RPG-03 | Spart Eingaben, aber nicht dringend |
| LST-13 | Boards | Kanban oder Eisenhower-Matrix | S | Optional | L | LST-08 | Auf dem Handy wenig Platz |
| LST-14 | „Mein Tag“ | Täglich geleerte, von Hand gefüllte Liste | M | Nicht geplant | M | – | „Heute“ plus schnelles Planen auf heute leistet dasselbe ohne zweites Konzept |
| LST-15 | Erledigte archivieren | Alte erledigte Tasks aus Listen ausblenden, durchsuchbar lassen | S | Geplant | S | LST-06 | Hält Listen klein, reine Filterregel |
| LST-16 | Abschnitte | Überschriften innerhalb einer Liste | S | Optional | S | LST-01 | Unterlisten erfüllen den Zweck meist |

## 5. Activities, Metriken und Goals

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| ACT-01 | Activities verwalten | Name, Symbol, Notiz, eine oder mehrere Metriken. Löschen archiviert, wenn Einträge existieren | N, P | Base | M | SYN-01, SYN-02 | Kern der App. Historie darf nie mit verschwinden |
| ACT-02 | Standard-Metriken | Zeit, Distanz, Wiederholungen, Gewicht, Anzahl | N, P | Base | S | ACT-01, PLG-01 | Deckt Sport und Haushalt ab |
| ACT-03 | Eigene Metriken | Name, Einheit, Nachkommastellen, Art der Zusammenfassung | N | Geplant | S | ACT-02 | Ausdrücklich gefordert. In Base hilft „Anzahl“ |
| ACT-05 | Activity-Ziele im Task | Ein oder mehrere Zielwerte, z. B. 30 min und 5 km | N, P | Base | M | ACT-01, TSK-01, PLG-01 | Verbindet beide Welten |
| ACT-06 | Einträge | Verlauf je Activity, nachtragen, korrigieren, löschen | N, P | Base | M | ACT-01 | Ohne Korrektur sind Daten nach dem ersten Fehler wertlos |
| ACT-07 | Goals | Zielwert je Activity ohne Task, pro Tag, Woche, Monat oder insgesamt | N | Geplant | M | ACT-06, DAT-08 | Ausdrücklich gefordert. Braucht einen Zeitraum, der in den Notizen fehlt |
| ACT-08 | Sätze | Mehrere Sätze je Eintrag, z. B. 3 × 12 mit 20 kg | E | Geplant | M | TRK-01, ACT-06 | Für Krafttraining nötig. Datenmodell ab Base vorbereitet |
| ACT-09 | Freie Einträge zuordnen | Eintrag ohne Task dem ältesten passenden offenen Task zuweisen: automatisch, fragen oder nie | P, E | Geplant | M | ACT-05, ACT-06 | Nötig für Importe und gestapelte Instanzen |
| ACT-11 | Letztes Mal und Bestwert | Im Tracking-Fenster den vorigen Wert und den Rekord zeigen | E | Optional | S | TRK-01, ACT-06 | Kleiner Aufwand, spürbare Motivation |
| ACT-13 | Berechnete Metriken | Pace aus Zeit und Distanz, Volumen aus Sätzen | E | Optional | M | ACT-03, ACT-08 | Nützlich, aber erst mit Statistik |

## 6. Tracking

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| TRK-01 | Tracking-Fenster | Ein Bereich pro Metrik, identisch aus Task und Activity-Tab | N, P | Base | L | ACT-01, ACT-02 | Herzstück der App |
| TRK-02 | Stoppuhr | Läuft auch bei beendeter App korrekt weiter | N, P | Base | M | TRK-01 | Rechnet aus Zeitstempeln statt zu zählen |
| TRK-03 | Timer | Countdown mit Ton oder Vibration am Ende | N, P | Base | M | TRK-02, PLT-02 | Braucht exakte Alarme |
| TRK-04 | Überlauf | Timer läuft auf Wunsch über null hinaus | N, P | Base | S | TRK-03 | Ausdrücklich gefordert |
| TRK-05 | Automatischer Timer | Zeitvorgabe im Task öffnet den Timer mit der Restzeit | N, P | Base | S | TRK-03, ACT-05 | Ausdrücklich gefordert |
| TRK-06 | Schnelltasten | +1, +10 und eigene Schritte, Standardmodus je Metrik | N, P | Base | S | TRK-01 | Ausdrücklich gefordert |
| TRK-07 | Fensteraufbau anpassen | Bereiche ordnen, ausblenden, Größe wählen | N | Geplant | M | TRK-06 | Base deckt Modus und Tasten ab, der Aufbau folgt |
| TRK-08 | Zeit auf Tasks | Start und Stopp direkt am Task, auch ohne Activity | N, P, S | Base | S | TRK-02, TSK-01 | Ausdrücklich gefordert |
| TRK-09 | Sitzungsleiste | Laufende Sitzung ist überall in der App sichtbar | P, S | Base | S | TRK-02 | Verhindert vergessene Sitzungen |
| TRK-10 | Laufende Benachrichtigung | Zeigt die laufende Zeit, Tipp öffnet das Fenster | S | Base | M | TRK-02, PLT-02 | Ohne sie ist der Stand außerhalb der App unsichtbar |
| TRK-11 | Aktionen in der Benachrichtigung | Pause, Stopp, +1 | S | Geplant | M | TRK-10 | Schneller, braucht Code im Hintergrund |
| TRK-12 | Live Update | Laufzeit als Chip in der Statusleiste ab Android 16 | E | Optional | S | TRK-10 | Komfort auf neuen Geräten |
| TRK-13 | Parallele Sitzungen | Mehrere Stoppuhren gleichzeitig | E | Optional | M | TRK-02 | Standard ist eine Sitzung. Das Modell erlaubt mehr |
| TRK-14 | Intervalle | Pomodoro und Intervalltraining mit Runden | S | Optional | M | TRK-03 | Ein gemeinsamer Baustein für Fokus und Sport |
| TRK-15 | Satzpause | Pausen-Timer startet nach jedem Satz | E | Optional | S | ACT-08, TRK-03 | Sinnvoll, sobald Sätze da sind |
| TRK-16 | Pausenerinnerung | Hinweis nach langer Arbeitszeit | S | Nicht geplant | S | TRK-08 | Für Schreibtischarbeit gedacht |
| TRK-17 | Leerlauferkennung | Untätige Zeit herausrechnen | S | Nicht geplant | M | TRK-08 | Beruht auf Maus und Tastatur, am Handy ohne Aussage |
| TRK-18 | Vergessene Sitzung | Ungewöhnlich lange Sitzung erkennen und kürzen lassen | E | Geplant | S | TRK-02 | Häufigster Fehler bei Zeiterfassung |
| TRK-19 | Eigene GPS-Aufzeichnung | Strecke selbst messen | L | Aktiv dagegen | L | – | Kostet Akku, Dauerdienst und Rechte. Uhren liefern die Distanz besser über INT-02 |
| TRK-20 | Trainingsmodus | Große Tasten, Display bleibt an, Lautstärketaste zählt | E | Optional | S | TRK-06 | Bedienbar mit verschwitzten Händen |
| TRK-21 | Zählen per Sensor | Näherungssensor zählt Liegestütze, wenn das Handy unter der Brust liegt | E | Optional | M | TRK-20 | Freihändiges Zählen ohne Uhr, ohne Zusatzrechte |

## 7. Eingabe

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| INP-01 | Quick Add | Eingabezeile, bleibt für weitere Tasks offen | N, S | Base | S | TSK-01 | Häufigste Aktion |
| INP-02 | Kurzsyntax, Kern | Termin, Fälligkeit, Priorität und Liste im Titel, deutsch und englisch, mit Hervorhebung und Abwahl | N, S | Base | M | INP-01, DAT-01, DAT-02, DAT-05, LST-01 | Ausdrücklich gefordert. Abwahl verhindert falsche Erkennung |
| INP-03 | Kurzsyntax, erweitert | Wiederholung, Activity-Ziel („Laufen 30min 5km“), Elternteil, Belohnung | N, E | Geplant | M | INP-02, TPL-03, ACT-05, RPG-03 | Größter Unterschied zu anderen Apps |
| INP-04 | Vorschläge beim Tippen | Listen, Termine und Activities vervollständigen | S | Geplant | S | INP-02 | Macht die Syntax erlernbar |
| INP-05 | Teilen-Menü | Text und Links übernehmen, ohne die App zu öffnen | N, S | Geplant | M | INP-01 | Ausdrücklich gefordert, unabhängig von Base |
| INP-06 | Bilder und Dateien teilen | Als Anhang übernehmen | M | Optional | S | INP-05, TSK-12 | Hängt an der Entscheidung zu Anhängen |
| INP-07 | Beschreibung in Markdown | Direkt bearbeitbares Feld, formatiert angezeigt, speichert automatisch | N, M | Base | S | TSK-01 | Text ist von Anfang an Markdown |
| INP-08 | Formatierung beim Schreiben | Formatierung sichtbar während der Eingabe, antippbare Checklisten, Werkzeugleiste | N, M, S | Geplant | L | INP-07 | Volles Bediengefühl. Kein Paket passt ohne Kompromiss |
| INP-09 | Checkliste zu Subtasks | Zeilen einer Checkliste umwandeln | E | Optional | S | INP-08, TSK-02 | Aus Notiz wird Plan |
| INP-10 | Widgets | Quick Add und „Heute“ auf dem Startbildschirm | M, L, S | Geplant | M | INP-01, LST-06 | Schnellster Zugang auf Android |
| INP-11 | Schnellzugriffe | Kachel in den Schnelleinstellungen, App-Verknüpfungen | S | Optional | S | INP-01 | Netter Zusatz zum Widget |
| INP-12 | Spracheingabe | Eigene Spracherkennung | E | Nicht geplant | L | – | Die Tastatur bringt ein Mikrofon mit |
| INP-13 | KI-Erfassung | Tasks aus freiem Text erzeugen | S | Nicht geplant | L | – | Widerspricht Offline-First, solange sie einen Dienst braucht |
| INP-14 | Mehrzeilig einfügen | Eingefügte Zeilen werden einzelne Tasks | E | Geplant | S | INP-01 | Klein und oft nützlich |

## 8. Bedienung und Darstellung

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| UIX-01 | Navigation | Heute, Listen, Activities, Mehr. Weitere Bereiche kommen mit ihren Features | P, L | Base | S | PLT-01 | Grundgerüst |
| UIX-02 | Langes Tippen | Öffnet überall das Aktionsmenü des Elements | N | Base | S | TSK-01 | Durchgängiges Prinzip, muss von Anfang an gelten |
| UIX-03 | Swipe-Aktionen | Rechts erledigen, links planen und weitere Aktionen | N, M | Base | S | TSK-01, TSK-07 | Durchgängiges Prinzip |
| UIX-04 | Swipe anpassen | Aktionen je Richtung wählbar | E | Geplant | S | UIX-03 | Power-User-Wunsch, Vorgabe reicht zuerst |
| UIX-05 | Gestaltung | Hell und dunkel, angelehnt an den Prototyp | P | Base | S | PLT-01 | Gefällt dir bereits |
| UIX-06 | Dichte und Felder | Pro Ansicht wählen, welche Angaben eine Zeile zeigt | P, L | Geplant | M | LST-06 | Mächtigkeit ohne überladene Vorgabe |
| UIX-07 | Übersetzbare Texte | Deutsch zuerst, alle Texte ausgelagert, Englisch später ohne Umbau | E | Base | S | PLT-01 | Nachträgliches Auslagern ist teuer |
| UIX-08 | Klänge und Haptik | Eigene Töne für Abschluss, Level und Timer | L | Optional | S | TRK-03 | Geschmackssache |
| UIX-09 | Symbolauswahl | Symbole und Emojis, per Tipp auf das Symbol | L | Geplant | S | ACT-01, LST-01 | Base bringt eine kleine feste Auswahl |
| UIX-10 | Barrierefreie Alternativen | Jede Geste hat einen sichtbaren Weg, Beschriftungen, große Tippflächen | P | Base | S | UIX-02, UIX-03 | Gesten allein sind nicht auffindbar |
| UIX-11 | Suche in Einstellungen | Optionen per Text finden | S | Optional | S | – | Lohnt mit vielen Optionen |
| UIX-12 | Breites Layout | Zweispaltig auf Tablet und Desktop | P | Optional | M | UIX-01 | Hängt an PLT-05 |

## 9. Belohnungen und Erfahrung

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| RPG-01 | Mehrere Währungen | Name, Symbol, Farbe | N, P | Geplant | S | RPG-02 | Ausdrücklich gefordert |
| RPG-02 | Buchungsjournal | Jede Gutschrift und Ausgabe ist eine Buchung. Guthaben und Level werden berechnet | E | Geplant | M | SYN-02 | Nur so stimmen Stände nach Korrektur und Sync |
| RPG-03 | Ertrag für Tasks | Währung und Skill-Erfahrung beim Abschluss, Rücknahme beim Öffnen | N, P, L | Geplant | S | RPG-01, RPG-04, TSK-04 | Kern des Systems |
| RPG-04 | Skills | Erfahrung, Level, einstellbare Levelkurve | N, P, L | Geplant | M | RPG-02 | Ausdrücklich gefordert |
| RPG-05 | Ertrag für Activities | Pro Metrik und Einheit, mit Skalierung. Lange Strecken bringen überproportional mehr | N | Geplant | M | RPG-01, RPG-04, ACT-06 | Ausdrücklich gefordert |
| RPG-06 | Reward-Shop | Rewards anlegen und kaufen, Preis in einer oder mehreren Währungen | N, P, L | Geplant | M | RPG-01 | Ausdrücklich gefordert |
| RPG-07 | Inventar | Käufe landen dort und werden von dort eingelöst | N, L | Geplant | S | RPG-06 | Ausdrücklich gefordert |
| RPG-08 | Steigende Preise | Faktor pro Kauf, wahlweise fester Aufschlag | N, L | Geplant | S | RPG-06 | Ausdrücklich gefordert |
| RPG-09 | Preis-Abkühlung | Ohne Kauf sinkt der Preis langsam zum Grundpreis zurück | E | Optional | S | RPG-08 | Mit Faktor wird sonst jeder Reward irgendwann unbezahlbar |
| RPG-10 | Stückzahl | Begrenzt oder unbegrenzt kaufbar | L, P | Geplant | S | RPG-06 | Kleine Ergänzung |
| RPG-11 | XP aus Schwierigkeit und Angst | Regler schlagen den Ertrag vor | L | Optional | M | RPG-03 | Reizvoll, erhöht aber den Aufwand je Task |
| RPG-12 | Charakterkopf | Gesamtlevel, XP-Balken und Guthaben kompakt oben | L, P | Geplant | S | RPG-01, RPG-04 | Macht Fortschritt sichtbar, ausblendbar |
| RPG-15 | Strafen | Abzug für verpasste Tasks | E | Nicht geplant | S | RPG-02, TPL-04 | Bestraft Krankheit und Urlaub. Belohnen passt besser zu deinen Notizen |
| RPG-16 | Erfolge | Abzeichen für Meilensteine | E | Optional | M | STA-02 | Nett, trägt aber nicht |
| RPG-17 | Echtgeld-Käufe | Inhalte gegen Geld | E | Aktiv dagegen | L | – | Verfälscht ein System, das eigene Leistung belohnt |
| RPG-18 | Dauerhafte Items | Nicht verbrauchbar oder direkt im Inventar angelegt | L | Optional | S | RPG-07 | Vorbild vorhanden, Nutzen offen |

## 10. Profile

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| PRF-01 | Getrennte Profile | Bereiche wie privat und Arbeit, schneller Wechsel | N | Geplant | M | LST-06, ACT-01 | Datenmodell ab Base mit einem Standardprofil |
| PRF-02 | Skills teilen | Ein Skill gilt in mehreren Profilen | N | Geplant | S | PRF-01, RPG-04 | Ausdrücklich gefordert |
| PRF-03 | Währungen und Activities teilen | Gleiche Technik wie bei Skills | E | Geplant | S | PRF-01, RPG-01 | Ohne dies entstehen Doppelungen |
| PRF-04 | Alle Profile zugleich | Gemeinsame „Heute“-Ansicht | E | Optional | S | PRF-01 | Praktisch, weicht die Trennung aber auf |
| PRF-05 | Automatischer Wechsel | Profil nach Uhrzeit oder Ort | E | Optional | S | PRF-01, TPL-07 | Komfort |

## 11. Integrationen

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| INT-01 | Provider-Schnittstelle | Liefert Messwerte mit Quelle und externer ID, nie Activities | N, P | Geplant | M | PLG-01, ACT-06 | Ausdrücklich gefordert |
| INT-02 | Health Connect | Trainings, Distanz, Schritte, Puls und Kalorien lesen, auch von Garmin | P, N | Geplant | L | INT-01, PLT-02 | Ein Weg für viele Uhren, ohne Server |
| INT-03 | Zuordnungsregeln | Trainingsart bestimmt die Activity. Unbekanntes landet in einem Import-Eingang | E | Geplant | M | INT-01 | Sonst zählt Radfahren als Laufen |
| INT-04 | Garmin Personal API | Eigene Daten direkt abrufen, mit selbst erzeugtem Schlüssel | N | Optional | M | INT-01, INT-03 | Garmin kommt schon über INT-02. Die API lohnt nur, falls dort Wiederholungen fehlen |
| INT-05 | Garmin-Programm für Firmen | Starter oder Enterprise mit Push | P | Aktiv dagegen | L | – | Nur für Organisationen, liefert per Push an einen Server. Beides passt nicht zu uns |
| INT-06 | Doppelte erkennen | Manueller und importierter Eintrag zur gleichen Zeit werden zusammengeführt | P, E | Geplant | M | INT-02 | Sonst doppelte Belohnung |
| INT-07 | Strava | Eigene Anbindung | P | Nicht geplant | L | INT-01 | Kein genannter Bedarf |
| INT-08 | In Health Connect schreiben | Eigene Trainings weitergeben | E | Optional | M | INT-02 | Erst nützlich, wenn andere Apps mitlesen sollen |
| INT-09 | Import aus anderen Apps | Microsoft To Do, Todoist, Super Productivity | S | Optional | M | TSK-02, LST-01 | Einmaliger Nutzen beim Umstieg |
| INT-10 | Issue-Tracker und CalDAV | Jira, GitHub, Kalenderserver | S | Nicht geplant | L | – | Anderes Einsatzgebiet |
| INT-11 | Schnittstelle für Automatisierung | Tasker und ähnliche Apps dürfen Templates auslösen und Einträge anlegen | E | Optional | M | TPL-02, ACT-06 | Ersetzt viele Spezialauslöser |

## 12. Erweiterbarkeit

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| PLG-01 | Erweiterungsregister | Elementtypen, Metriken, Auslöser und Provider melden sich als Module an. Unbekannte Typen bleiben erhalten | N | Base | M | PLT-01 | Ausdrücklich gefordert. Eingebaute Typen nutzen denselben Weg |
| PLG-03 | Deklarative Pakete | JSON-Dateien mit Metriken, Activities, Templates, Fensteraufbau und Ertragsregeln | N, E | Geplant | M | PLG-01, ACT-03, TRK-07, RPG-05, TPL-01 | Erweiterung zur Laufzeit ohne Codeausführung |
| PLG-04 | Skripte | Eigene Regeln in einer Skriptsprache | E | Optional | L | PLG-03 | Erst wenn Pakete nachweislich nicht reichen |
| PLG-05 | Kompilierten Code nachladen | Fremde Dart- oder native Module zur Laufzeit | N | Aktiv dagegen | L | – | Von Flutter nicht unterstützt, bei Google Play verboten |
| PLG-06 | Plugin-Verzeichnis | Öffentlicher Katalog | E | Nicht geplant | L | PLG-03 | Kein Bedarf für eine persönliche App |

## 13. Daten, Backup und Sync

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| SYN-01 | Lokale Datenbank | SQLite über drift, geprüfte Migrationen | N | Base | M | PLT-01 | Offline-First |
| SYN-02 | Änderungsprotokoll | Jede Änderung wird in derselben Transaktion protokolliert | N, P, S | Base | M | SYN-01 | Hält den Sync offen. Nachrüsten beträfe jeden Schreibweg |
| SYN-03 | Backup und Wiederherstellung | Eine Datei exportieren und einspielen | L, S | Base | S | SYN-01 | Ohne Sicherung keine ernsthafte Nutzung |
| SYN-04 | Automatisches Backup | Zeitgesteuert, mit begrenzter Anzahl | S | Geplant | S | SYN-03 | Menschen vergessen Backups |
| SYN-05 | Ordner-Sync | Jedes Gerät schreibt eigene Dateien in einen Ordner, Syncthing überträgt | N, P, S | Geplant | L | SYN-02 | Ausdrücklich vorgesehen |
| SYN-06 | Konflikte | Zusammenführen pro Feld, unklare Fälle einsehbar | P, S | Geplant | M | SYN-05 | Folgt aus Ordner-Sync |
| SYN-07 | Verdichten | Alte Protokolle zu Ständen zusammenfassen | P, S | Geplant | M | SYN-05 | Sonst wächst der Ordner endlos |
| SYN-08 | Verschlüsselte Sync-Dateien | Schutz bei fremdem Speicher | P | Optional | M | SYN-05 | Syncthing verschlüsselt den Transport bereits |
| SYN-09 | WebDAV, Cloud-APIs, IPFS | Weitere Transportwege | P, S | Nicht geplant | L | SYN-05 | Syncthing ist gesetzt. Das Dateiformat lässt es offen |
| SYN-10 | Datenbankdatei synchronisieren | SQLite-Datei direkt in den Sync-Ordner legen | P | Aktiv dagegen | S | – | Gefahr beschädigter Daten |
| SYN-11 | Eigener Server und Konto | Zentraler Dienst | S, M | Aktiv dagegen | L | – | Widerspricht Offline-First und verursacht Kosten |
| SYN-12 | Export | CSV und JSON zur Auswertung | S | Geplant | S | ACT-06 | Deine Daten bleiben nutzbar |
| SYN-13 | Änderungsverlauf | Frühere Stände eines Tasks ansehen | E | Optional | S | SYN-02 | Fällt fast nebenbei ab |
| SYN-14 | Nutzungsdaten sammeln | Telemetrie oder Werbung | E | Aktiv dagegen | S | – | Gesundheits- und Standortdaten bleiben auf deinen Geräten |

## 14. Statistik und Rückblick

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| STA-01 | Verlauf | Einträge und Zeiten nach Tag, Woche und Monat | S | Geplant | M | ACT-06, TRK-08 | Ohne Rückblick ist Tracking zwecklos |
| STA-02 | Diagramme | Verlauf je Activity und Metrik | L, S | Geplant | M | STA-01 | Fortschritt erkennen |
| STA-03 | Serien | Aufeinanderfolgende Erfüllung bei Templates und Goals | S, E | Geplant | S | TPL-04, ACT-07 | Starke Motivation bei wenig Aufwand |
| STA-04 | Skill-Radar | Netzdiagramm der Skills | L | Optional | S | RPG-04 | Schön, wenig Aussage |
| STA-05 | Tagesabschluss | Kurzer Rückblick mit Notiz | S, M | Optional | M | STA-01 | Braucht eine feste Gewohnheit |
| STA-06 | Jahresübersicht | Kalenderraster nach Intensität | E | Optional | S | STA-01 | Netter Zusatz |

## 15. Plattform und Technik

| ID | Feature | Kurzbeschreibung | Quelle | Rang | Aufwand | Abhängigkeiten | Begründung |
|---|---|---|---|---|---|---|---|
| PLT-01 | Projektgerüst | Workspace, Prüfregeln, Tests, ein Prüfbefehl | N | Base | S | – | Voraussetzung für alles |
| PLT-02 | Berechtigungen | Erst bei Bedarf fragen, mit Erklärung, Ersatzverhalten und Statusseite | E | Base | S | PLT-01 | Android verweigert exakte Alarme standardmäßig |
| PLT-03 | Neustart und Update | Alarme und Geofences wiederherstellen | S | Geplant | S | PLT-02 | Android löscht beide beim Neustart |
| PLT-04 | Hinweis zur Akkuoptimierung | Anleitung je Hersteller | E | Geplant | S | PLT-02 | Häufige Ursache ausbleibender Alarme |
| PLT-05 | Windows-Version | Desktop als zweites Gerät | P | Optional | M | SYN-05, UIX-12 | Offene Frage an dich, Sync braucht ein Gegenüber |
| PLT-06 | iOS, Web, macOS, Linux | Weitere Plattformen | P, S | Nicht geplant | L | – | Primär Android |
| PLT-07 | Uhren-App | Eigene App für Wear OS oder Garmin | E | Nicht geplant | L | – | Health Connect liefert die Uhrdaten |
| PLT-08 | Play-Store-Tauglichkeit | Erklärungen, Videos und Datenschutzseite für die Prüfung | E | Optional | M | – | Hängt von deiner Entscheidung zur Verbreitung ab |
| PLT-09 | Diagnoseseite | Anstehende Alarme, Geofences, letzte Importe, Fehler | E | Geplant | S | PLT-03 | Macht Hintergrundverhalten sichtbar und testbar |

## Anforderungen, die ich nicht als Base oder Geplant einstufe

Nur zwei Punkte aus deinen Notizen fallen darunter, beide teilweise:

- **Garmin direkt (INT-04, Optional):** Garmin-Daten kommen geplant über Health Connect. Die direkte Schnittstelle ist nur ein Zusatz, falls Wiederholungen fehlen.
- **Plugins mit nachgeladenem Code (PLG-05, Aktiv dagegen):** Technisch nicht vorgesehen und im Play Store verboten. Neue Typen kommen über Module (PLG-01, Base) und Pakete (PLG-03, Geplant).
