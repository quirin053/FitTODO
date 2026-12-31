# Architektur

Stand: 29.12.2026. Freigegeben mit deinen Änderungen. Feature-IDs verweisen auf [FEATURES.md](FEATURES.md).

**Leitlinien**
- Alle Geräte (mehrere Android-Geräte, Windows und Browser) haben über Syncthing denselben Stand. Das gilt ab dem ersten Meilenstein.
- Der Code bleibt schlank: ein Flutter-Paket, ein Schreibweg, wenige Abhängigkeiten.
- Private App. Store-Regeln und Lizenzfragen spielen keine Rolle.

## 1. Begriffe

| Begriff | Bedeutung | Im Code |
|---|---|---|
| Task | Etwas zu Erledigendes, kann Subtasks und Ziele enthalten | `Task` |
| Subtask | Ein Task mit mindestens einem Elternteil, sonst ohne Unterschied | `Task.parentId`, `TaskParent`, `Tree.parentsOf` |
| Template | Inaktive Vorlage, mit oder ohne Wiederholungsregel. Ihr Name kann vom Titel ihrer Tasks abweichen | `Task.isTemplate`, `Task.label`, `Task.name` |
| Instanz | Normaler Task, der aus einem Template entstanden ist | `Task.templateId`, `Task.occurrence` |
| Activity | Etwas Ausführbares wie Laufen, auch ohne Task trackbar | `Activity` |
| Metrik | Messbare Größe wie Zeit oder Distanz | `Metric` |
| Ziel | Zielwert einer Activity in einem Task | `Target` |
| Goal | Unter- oder Obergrenze ohne Task, mit Zeitraum, für eine oder mehrere Activities | `Goal`, `Bounds`, `Period`, `Counted` |
| Auszeit | Freie Tage wie Urlaub oder Krankheit | `Break`, `Rest`, `Tree.restsOf` |
| Antwort | Benannter Wert einer Skala, Ja/Nein- oder Auswahl-Metrik, gespeichert als Zahl | `MetricKind`, `Answers` |
| Abfrage | Fragt zu festen Zeiten per Benachrichtigung nach einer Metrik | `Prompt`, `Slot` |
| Eintrag | Eine getrackte Ausführung mit einem oder mehreren Werten | `Entry`, `EntryValue` |
| Satz | Teil eines Eintrags mit eigenen Werten, etwa 12 Wdh. mit 20 kg | `EntryValue.setIndex` |
| Sitzung | Laufendes Tracking, wird beim Speichern zum Eintrag | `Session` |
| Routine | Mehrere Schritte nacheinander, mit Runden und Pausen. Läuft als eine Sitzung | `Routine`, `RoutineStep` |
| Phase | Abschnitt einer laufenden Routine: Vorlauf, Arbeit oder Pause | `Phase`, `Session.plan` |
| Berechneter Wert | Pace, Tempo, Volumen oder Maximalgewicht aus den Werten eines Eintrags | `Derived`, `DerivedMeasure` |
| Konto | Währung oder Skill, auf dem Buchungen landen | `Account`, `Booking` |
| Ertrag | Was ein Task, eine Activity oder ein Tag einbringt | `Yield` |
| Ansicht | Gespeicherter Filter | `SavedView`, `Filter` |
| Profil | Getrennter Bereich wie privat oder Arbeit | `Profile`, `Tree.within` |
| Auslöser | Ort, NFC-Tag, Code, Zeitplan oder Hand, startet ein Template. Ein Ort an einem Task erinnert nur | `Source`, `PlaceTrigger` |
| Code | QR- oder Barcode, der etwas auslöst | `Codes`, `CodeActions` |
| Vorgaben | Vorlage, die neue Tasks einer Liste ausfüllt | `TaskList.defaultsId`, `Tree.defaultsOf` |
| Standard Task | Vorlage, die alle übrigen neuen Tasks eines Profils ausfüllt | `Profile.defaultsId`, `Tree.standardIn` |
| Level-Up-Belohnung | Was neue Level bringen, mit Schritten und Skalierung | `LevelGain`, `LevelSteps`, `LevelLedger` |
| Eingang | Textdateien im Sync-Ordner, deren Zeilen Tasks werden | `Inbox` |
| Verbindung | Fest eingebaute Datenquelle, je Gerät verbunden | `Connector` |
| Messwert | Ein Training oder die Summen eines Tages, wie der Dienst sie liefert | `Reading` |
| Zuordnung | Welcher Metrik welcher Activity ein Wert einer Verbindung zählt | `Link` |
| Tag | Schlagwort an Task, Activity, Sitzung oder Eintrag | `Tag`, `Tagging` |
| Zeitachse | Einträge eines Tages mit Beginn und Ende, dazwischen die Lücken | `Slot`, `layOut`, `gapsIn`, `spanOf` |
| Vergleich | Zwei Werte gegeneinander, je Zeitraum ein Punkt | `Pairing`, `Point`, `Relation` |
| Kennzahl | Was die Task-Statistik zählt | `TaskFigure`, `TaskStats` |
| Abfrage in SQL | Gespeicherter Text, der nur liest | `SavedQuery` |
| Geteilter Bereich | Ordner mit Listen oder Profil, das mehrere Personen teilen. Seine ID ist die des Ordners oder Profils | `Space`, `Spaces`, Spalte `space` |
| Person | Wer an einem geteilten Bereich teilnimmt, mit beliebig vielen Geräten | `Person`, `Roles.me` |
| Beteiligung | Was eine Person mit einem Task zu tun hat: zugewiesen, erledigt, getrackte Zeit | `Involvement` |
| Platzhalter-Konto | Währung oder Skill eines geteilten Ordners, dem jede Person ein eigenes Konto zuordnet | `Account.standIn`, `Tree.purseOf` |
| Gemeinsame Kasse | Geteiltes Konto, bei dem die Summe aller zählt | `Account.pooled`, `pursesProvider` |
| Pack | Datei mit ausgewählten Elementen eines Profils zum Weitergeben | `Pack` |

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
        text aggregation "sum, max, avg, min, last"
        text kind "amount, scale, yesNo, choice"
        text answers "eine je Zeile"
    }
    ACTIVITY_METRIC {
        text mode "stopwatch, timer"
        text steps "Schnelltasten"
        bool overflow
        real raise "Steigern um, leer = ohne"
        int raiseSets "nach so vielen Sätzen"
        real raiseAt "mit mindestens"
    }
    ENTRY {
        int startedAt
        int endedAt
        text day
        text source "z. B. garmin:123, leer von Hand"
        text mergedInto "Eintrag, in dem dieser aufging"
    }
    ENTRY_VALUE {
        int setIndex
        real value "Basiseinheit"
    }
```

| Weitere Tabellen | Inhalt |
|---|---|
| `sessions`, `settings` | Laufendes Tracking mit Ende der Satzpause, `reward_id` bei der Zeit eines Rewards, gemeinsame Einstellungen |
| `routines`, `routine_steps` | Runden, Vorlauf und Rundenpause, dazu je Schritt Activity (leer = nur Zeit), Sätze, Sekunden (leer = bis man weitertippt) und Pause |
| `profiles` | Name, Symbol, Farbe und mit `defaults_id` der Standard Task. Das Standardprofil `main` gibt es immer |
| `links` | Zuordnung mit der ID `garmin:running.distance` zu Activity und Metrik |
| `task_parents` | Weitere Elternteile neben `parent_id`, die ID `<Task>:<Elternteil>` verhindert doppelte |
| `codes` | Die ID ist der Inhalt des Codes, `target` das Ziel wie `start/<template>` |
| `reminders` | Eigener Zeitpunkt oder Minuten vor einem Termin des Tasks, `every` = Minuten bis zum nächsten Klingeln |
| `prompts` | Activity, Metrik, Uhrzeiten und Wochentage einer Abfrage |
| `views`, `triggers` | Gespeicherte Filter, Auslöse-Protokoll je Gerät |
| `accounts`, `yields`, `bookings` | Währungen und Skills, Erträge, Buchungen |
| `rewards`, `prices`, `purchases` | Shop und Inventar. `seconds` ist die Laufzeit eines Rewards, `activity_id` die Activity, für die sie zählt |
| `level_gains` | Level-Up-Belohnung für das Gesamtlevel, jeden Skill (`kind`) oder einen (`skill_id`). Bringt `amount` einer Währung (`account`) oder Stück eines Rewards (`reward_id`). `since` ist der Zeitpunkt, ab dem erreichte Level zählen |
| `goals` | `value` (mindestens, 0 = ohne) und `most` (höchstens, leer = ohne) je Activity, Metrik und Zeitraum. `xp` und Erträge mit der ID des Goals als Träger sind die Belohnung, `reward_from` der erste Tag, ab dem sie gilt. `counts` zählt statt einer Menge Einträge oder Tage, dann ist `metric_id` leer. Ohne `activity_id` gilt das Goal für `activities` (IDs mit Leerzeichen) und den Ordner in `folder_id` und hat ein eigenes `profile`. `tag_id` lässt nur Einträge mit diesem Tag zählen |
| `breaks` | Auszeiten: erster und letzter Tag (beide zählen mit), Name, Profile |
| `places`, `place_triggers` | Orte und was an ihnen passiert. `template_id` ist ein Template, das ausgelöst wird, oder ein Task, der erinnert. Mit `pass_on` löst das Template nicht aus, sondern gibt den Ort an seine Tasks weiter |
| `tags`, `taggings` | Name und Farbe, dazu wer welches Tag trägt. Die ID `<Träger>:<Tag>` verhindert doppelte |
| `folders` | Ordner für genau eine Art: Listen, Activities, Rewards oder Skills. Die Elemente verweisen mit `folder_id` darauf |
| `people` | Name und Farbe einer Person in einem geteilten Bereich, `left_at` = wann sie ihn verlassen hat. Die ID folgt aus Bereich und Name, deshalb sind gleiche Namen dieselbe Person |
| `involvements` | Die ID ist `<Task>:<Person>`. `assigned` = zugewiesen, `done_at` = wann erledigt, `seconds` = getrackte Zeit, falls die Person sie zeigt |
| `shared_bookings`, `shared_purchases` | Buchungen auf geteilten Konten und Käufe geteilter Rewards, je Person veröffentlicht |
| Spalte `space` | An allem, was sich teilen lässt: leer = privat, `<ID>` = in diesem Bereich, `-<ID>` = verlassen und als Kopie behalten |
| Nur lokal: `space_outbox` | Änderungen, die noch in einen geteilten Ordner müssen |
| Nur lokal: `versions` | Ersetzte Werte von Tasks und dem, was an ihnen hängt, mit ihrem Zeitstempel (Verlauf) |
| Nur lokal: `locals`, `outbox`, `imported`, `logs` | Geräte-ID und Ordner, noch nicht geschriebene Änderungen, gelesene Dateien, Diagnose, Zugangsschlüssel der Verbindungen |

**Schema erweitern.** Tabellen wachsen nur. Beim Update legt die App alles an, was in der Datei noch fehlt. Es genügt, die Tabelle zu ändern und `schemaVersion` zu erhöhen. Mitgelieferte Metriken und das Standardprofil sind auf allen Geräten gleich und werden erst mitgeschrieben, wenn sie geändert sind. Ein Backup setzt sie deshalb auf ihren Ausgangswert zurück, statt sie zu löschen.

## 3. Regeln für die Daten

**Ableiten statt speichern.** Fortschritt, Dringlichkeit, Guthaben, Level, Preise, Goals und Serien werden berechnet.

**Welche Einträge für ein Ziel zählen**
- Immer: Einträge, die aus diesem Task getrackt wurden.
- Zusätzlich, wenn `countExternal` an ist: alle Einträge derselben Activity seit Beginn des Tasks, egal ob frei oder aus einem anderen Task getrackt.
- Ist zugleich „stapeln“ gewählt, warnt die App: Ein einziger Eintrag kann dann mehrere gestapelte Instanzen erfüllen.

**Mehrere Elternteile**
- Der erste Elternteil steht in `tasks.parent_id`, weitere in `task_parents`. Er bestimmt Profil und Pfad. Fällt er weg, rückt der nächste nach.
- Beim Abschließen eines Elternteils gehen nur Subtasks mit, deren andere Elternteile alle zu sind oder mit abgeschlossen werden (`Tree.onlyIn`). Löschen folgt derselben Regel, dort zählen alle Elternteile.
- Wird ein Subtask wieder geöffnet und ein Elternteil ist noch offen, öffnen sich von den anderen nur die mit „Automatisch abschließen“.
- `listed` sagt, ob ein Subtask auch einzeln in Listen steht. Der Schalter der Ansicht zeigt zusätzlich alle anderen.
- Teile von Vorlagen behalten einen Elternteil, denn Auslösen kopiert einen Baum.

**Löschen** setzt nur eine Markierung. Wann und auf welchem Gerät, sagt der Zeitstempel der Spalte `deleted`, daraus entsteht der Papierkorb. Zurück kommt mit einem Task, was gleichzeitig oder später mit ihm gelöscht wurde. Früher Gelöschtes bleibt gelöscht.

**Verlauf.** Überschreibt ein neuer Wert einen alten, legt `Store` den alten in `versions` ab, auch wenn die Änderung von einem anderen Gerät kommt. Zusammen mit den Zeitstempeln in der Zeile ergibt das, wer wann was geändert hat. Die Tabelle bleibt auf dem Gerät und steht in keinem Backup.

**Schlaf.** Metriken mit `end_day` zählen für den Tag, an dem sie enden: Beginn plus erfasste Zeit. Läge das in der Zukunft, wurde morgens nachgetragen, und die Uhrzeit des Eintrags ist das Ende. Importierte Tageswerte behalten den Tag, den der Dienst nennt.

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
- **Auszeit:** Vorkommen darin entstehen nicht und werden nicht nachgeholt, außer das Template hat `restless`. Bei „Ab Erledigung“ gibt es keinen festen Rhythmus, dort rückt das Vorkommen auf den ersten Tag danach.
- Kurze Monate nehmen ihren letzten Tag: „am 31.“ wird im Februar zum 28. oder 29. Das RRULE-Paket ließe den Monat aus, deshalb die eigene Klasse.

- Ändert sich ein Template, bietet es an, offene Instanzen anzupassen. Felder, die danach an der Instanz geändert wurden, bleiben.

**Vorlagen beim Anlegen**
- Ein Task, der über einen Knopf oder `/Name` entsteht, ist eine Kopie ohne Verbindung zur Vorlage. Als Instanz würde er zum Rhythmus und zur Serie zählen, ein offener würde Ort und NFC-Tag blockieren, und zwei Tasks derselben Minute wären einer.
- Eingetipptes geht vor der Vorlage, sie geht vor der Ansicht. Listen der Ansicht und der Vorlage gelten zusammen, eine mit `#` genannte ersetzt beide.
- Ein leerer Titel heißt „beim Anlegen eingeben“. Entsteht der Task ohne Eingabe, wird der Name der Vorlage sein Titel.

**Vorgaben je Liste** sind eine Vorlage, auf die nur die Liste verweist. Sie erscheint in keiner Auswahl und gilt, wenn weder Vorlage noch Elternteil angegeben ist. Verschwindet die Liste, verschwindet sie mit. Unterlisten ohne eigene nutzen die der nächsten Liste darüber (`Tree.defaultsOf`). Eigene ersetzen diese ganz und beginnen als Kopie davon.

**Standard Task** ist dasselbe für ein ganzes Profil. Er gilt, wenn es weder Vorlage noch Vorgaben noch Elternteil gibt (`Tree.fillerOf`). Ohne eigenen gilt der des Standardprofils. Weil er am wenigsten über den Task weiß, gehen Tag und Liste der Ansicht vor, anders als bei Vorlagen und Vorgaben. Vor dem ersten Standard Task zählt noch die alte Einstellung `defaultXp`.

**Auslöser**
- Ein Ort legt nichts an, solange eine Instanz offen ist (außer bei „stapeln“) oder der Ort in den letzten 15 Minuten schon ausgelöst hat. An der Grenze eines Umkreises springt die Position hin und her.
- Kommen zwei Handys gemeinsam an, entsteht trotzdem ein Task: Seine ID hängt an der angefangenen Viertelstunde, und er wird als automatische Änderung geschrieben. Nur wenn beide knapp vor und nach einer Viertelstunde auslösen, ohne sich abzugleichen, werden es zwei.
- Ein NFC-Tag oder Code zeigt bei offener Instanz diese an.
- Eigene QR-Codes tragen dieselbe Adresse wie NFC-Tags. Fremde Codes stehen mit ihrem Inhalt in `codes` und gelten damit auf allen Geräten.
- Android überwacht höchstens 100 Orte je App. Tasks mit demselben Ort, Ereignis und derselben Dauer teilen sich deshalb eine Überwachung und eine Benachrichtigung (`fenceOf`).
- Ein Ort an einem Task erinnert, solange der Task offen ist und begonnen hat. Jedes Gerät erinnert für sich und merkt sich lokal, wann. Innerhalb von 15 Minuten erinnert es nicht noch einmal.

**Belohnungen**
- Jede Gutschrift und Ausgabe ist eine Buchung. Ihre ID besteht aus Quelle und Konto, doppeltes Abschließen auf zwei Geräten bucht also einmal.
- Wieder öffnen, Eintrag löschen oder ändern nimmt die Buchung zurück oder ersetzt sie.
- Activities: `Menge × Einheiten ^ Exponent`. Preise: Grundpreis mal Faktor je Kauf plus Aufschlag, mit Abkühlung über Tage. Diese drei Werte stehen seit Schema 16 an jedem Preis (`prices`). Fehlt dort der Faktor, gelten alle drei vom Reward, so behalten ältere Rewards und Packs ihre Preise.
- XP und Beträge haben Nachkommastellen, auf ein Millionstel gerundet. Bei Tasks steht der Bruchteil in `xp_part`, weil `xp` schon eine ganze Zahl war. Gebucht wird immer sofort, nur das Journal sammelt: Buchungen unter 1 erscheinen, sobald ihre Summe die nächste ganze Zahl erreicht.
- **Tags** haben Erträge wie Activities, mit der ID des Tags als Träger. Sie kommen bei einem Eintrag zu denen der Activity dazu. Gezählt werden die Tags des Eintrags, nicht die an der Activity angebotenen.
- **Rewards mit Laufzeit:** Einlösen schreibt den Verbrauch und eine laufende Sitzung mit `reward_id` in einer Änderung, „Rückgängig“ nimmt beides zurück. Ohne Activity hinterlässt die Sitzung keinen Eintrag.
- **Goals** buchen je eingehaltenem Zeitraum unter `<Goal>@<erster Tag>`. Ohne Obergrenze sofort, wenn der Wert nur wachsen kann (Summe, Höchstwert), sonst nach Ende des Zeitraums. Ändert sich ein Eintrag, folgt die Buchung. Ändert sich das Goal oder seine Belohnung, gilt das ab dem laufenden Zeitraum, Früheres bleibt.
- **Level-Up-Belohnungen** buchen je Level unter `<Belohnung>@<Skill oder Profil>@<Level>`, ein Reward liegt als Kauf mit dieser ID und einer Nummer im Inventar. So gibt es jedes Level auch auf mehreren Geräten nur einmal. Gezählt werden die Level zwischen dem Stand bei `since` (Summe der Buchungen bis dahin) und dem jetzigen. Fällt das Level darunter, folgt die Buchung. Jede Änderung an der Belohnung oder an der Levelkurve setzt `since` neu, Früheres bleibt dann, wie es ist. Gelesen wird alles in einem Zug aus der Datenbank, denn halb geladene Daten sähen aus wie verlorene Level.
- **Kredit** ist nur eine Grenze beim Kaufen. Der Stand bleibt die Summe der Buchungen und darf negativ sein. Zinsen gibt es nicht.
- Die XP eines Tasks teilen sich seine Skills gleichmäßig. Ohne eigenen gelten die Skills, für die seine Tags etwas einbringen, sonst zählen sie nur für das Gesamtlevel.
- Shop und Inventar teilen sich die Reihenfolge (`rewards.sort`). Beim Umsortieren ändert sich nur das bewegte Element, solange zwischen den Nachbarn Platz ist (`resort`). So überschreiben sich zwei Geräte kaum. Listen, Ansichten, Activities, Routinen und Ordner machen es mit ihrem `sort` genauso.

**Profile**
- Tasks, Listen und Ansichten gehören zu genau einem Profil. Activities, Skills, Währungen und Rewards gibt es in beliebig vielen, mindestens in einem.
- Metriken, Tags, Orte und Einstellungen gelten überall.
- Subtasks folgen immer ihrem obersten Elternteil. Liegt ein Task noch in der Liste eines anderen Profils, ruht diese Zuordnung und gilt wieder, sobald er zurückkommt.
- Fehlt ein Profil, weil es gelöscht wurde, erscheint sein Inhalt im Standardprofil. Es geht nichts verloren.
- Jedes Profil hat sein eigenes Gesamtlevel. Geteilte Skills und Währungen haben überall denselben Stand.
- Welches Profil zu sehen ist, merkt sich jedes Gerät für sich. Erinnerungen, Wiederholungen und Auslöser arbeiten für alle Profile. Öffnet man einen Task aus einer Benachrichtigung, wechselt die App in sein Profil.

**Ordner**
- Ein gelöschter Ordner wird in den Elementen nicht ausgetragen. Fehlt der Ordner, stehen sie wieder für sich. So genügt eine Änderung, auch beim Rückgängigmachen.
- Bei Listen zählt nur der Ordner der obersten Liste, Unterlisten folgen ihr.
- Ein Ordner erscheint in seinem Profil und überall, wo er etwas Geteiltes enthält. Auf- und zugeklappt ist er auf allen Geräten gleich.

**Tags**
- Die Tags einer Activity sind ihre Auswahl im Tracking-Fenster. Beim Tracken aus einem Task sind dessen Tags vorgewählt.
- Ein Eintrag hat eigene Tags. Ändert sich später der Task oder die Activity, bleibt der Eintrag, wie er war.
- Trägt ein Eintrag zwei Tags, zählt er in der Aufschlüsselung bei beiden. Die Anteile können zusammen also über 100 % liegen.

**Packs**
- Ein Pack ist eine JSON-Datei mit Zeilen der Tabellen, ohne Zeitstempel und ohne Zustand. Einträge, Buchungen, Orte und Verbindungen sind nie dabei.
- Was ein gewähltes Element braucht, kommt mit: zu einem Ziel die Activity, zu ihr Metriken, Skills und Tags. Ebenso sein Ordner. Eine Liste nicht, sie muss selbst gewählt sein.
- Vorlagen behalten ihre relativen Termine, normale Tasks verlieren ihre. Wiederholungen beginnen am Tag des Imports, holen also nichts nach.
- Die neuen IDs folgen aus Pack, Profil und alter ID. Ein zweiter Import legt nichts doppelt an, auch nicht auf einem anderen Gerät. Gleichnamige Elemente derselben Art werden verwendet, nicht überschrieben.
- Ein Import ist eine einzige Änderung und lässt sich am Stück zurücknehmen. Dateien werden vorher geprüft: unbekannte Tabellen, Felder und falsche Werte lehnt die App ab.
- Mitgelieferte Packs liegen in `assets/packs` und erscheinen dort ohne weiteren Code.

**Sätze, Goals und Verlauf**
- Jeder Satz hat eigene Werte. Die Zeit gilt für alle zusammen und steht beim ersten.
- Mehrere Werte einer Metrik werden je nach Metrik zusammengefasst: Summe, Höchstwert (Gewicht), Durchschnitt, Minimum oder letzter Wert. Das gilt für Ziele, Goals und Verlauf gleich.
- Zusammengefasst werden immer die einzelnen Werte, von früh nach spät. Ein Durchschnitt aus Tagesdurchschnitten wäre falsch, deshalb fasst die Datenbank nur Summe, Höchstwert und Minimum schon je Tag zusammen.
- Ein Ziel im Task ist immer ein Mindestwert, auch bei Minimum und Durchschnitt.
- Wochen beginnen am Montag. Ein Eintrag zählt für jedes passende Goal.
- Eine Serie reißt erst, wenn der laufende Zeitraum vorbei ist. Mit Obergrenze zählt er auch erst dann, und bei Summe oder Höchstwert reißt sie sofort, wenn die Grenze überschritten ist. Durchschnitt, Minimum und letzter Wert können sich noch ändern.
- Ein Zeitraum ohne Eintrag hält eine Obergrenze nur bei einer Summe ein, und nur nach dem ersten Eintrag. Sonst ist nichts bekannt, und die Serie reißt. Bei Templates beendet eine verpasste Instanz die Serie, übersprungene zählen nicht.
- **Auszeit und Serien:** Ein verfehlter Zeitraum mit mindestens einem freien Tag wird übergangen, er zählt nicht und reißt nichts. Dasselbe gilt für eine verpasste Instanz, wenn zwischen ihr und dem nächsten Vorkommen ein freier Tag liegt. Weil Serien berechnet werden, wirkt eine Auszeit auch nachträglich.
- **Goals über mehrere Activities** filtern in derselben Abfrage wie alle anderen (`daysOf`). Einträge, die nur aus „Nein“ oder 0 bestehen, zählen weder als Eintrag noch als Tag.
- **Prognose:** bisherige Menge durch vergangene Tage ohne Auszeit, ab dem Beginn des Zeitraums oder dem ersten Eintrag. Nur für Summen und Anzahlen, denn nur sie wachsen mit jedem Tag. Liegt das Ziel hinter dem Ende, steht dort die erwartete Menge, beim Jahr zusätzlich das Datum.
- **Trend:** Mittel aus 7 Tagen, 4 Wochen oder 3 Monaten. Der laufende Zeitraum fehlt darin, er würde die Linie jedes Mal nach unten ziehen.

**Auswertung**
- Verlauf, Jahresübersicht und Vergleich lesen dieselben Einträge (`shownSpanProvider`) und fassen sie mit derselben Funktion zusammen (`amountOf`). Deshalb stimmen ihre Summen überein.
- **Zeitachse:** Ein nachgetragener Eintrag hat oft nur eine Dauer, sein Ende folgt daraus. Läge es nach dem Zeitpunkt, zu dem er geschrieben wurde, war die Uhrzeit das Ende. Eingelesene Tageswerte ohne Uhrzeit füllen keine Lücke.
- **Verschoben** steht in keiner Spalte. Es folgt aus `versions`, der Tabelle des Änderungsverlaufs, die jedes Gerät für sich führt. Rücken Planung und Fälligkeit zugleich, ist das einmal verschoben.
- **Zusammenhang:** Korrelation nach Pearson. Als klar gilt sie erst ab 10 Punkten und über 2/√n, dem doppelten üblichen Fehler.
- **SQL:** Abfragen laufen auf einer zweiten Verbindung, die SQLite nur lesend öffnet, und in einem eigenen Isolate. Sie können deshalb nichts ändern und halten die App nicht auf. Die Prüfung des ersten Worts sorgt nur für eine verständliche Meldung. Im Browser und in Tests ohne Datei läuft dasselbe auf der einzigen Verbindung mit `PRAGMA query_only`.
- Gespeicherte Abfragen (`query:<id>`) und der Vergleich (`pairing`) liegen in `settings`. So brauchten sie keine neue Schema-Version.

**Training**
- Berechnete Werte entstehen beim Anzeigen und werden nie gespeichert. Mehrere Einträge zusammen zählen gewichtet: Pace ist die ganze Zeit durch die ganze Distanz, nicht der Durchschnitt der Paces. Einträge, denen Zeit oder Distanz fehlt, bleiben außen vor.
- Die Steigerung vergleicht die Sätze des letzten Eintrags mit der Regel. Wie voll ein Satz war, sagt die gezählte Metrik daneben, etwa die Wiederholungen zum Gewicht. Vorgeschlagen wird vom höchsten Wert aus, den genug volle Sätze erreicht haben. Aufwärmsätze stören deshalb nicht.
- Die Satzpause ist ein Endzeitpunkt an der Sitzung (`restUntil`). Kein Zähler läuft.
- Beim Start wird aus der Routine ein fester Ablauf aus Phasen, der an der Sitzung steht. Änderungen an der Routine gelten erst beim nächsten Mal. Gespeichert ist nur, seit wann welche Phase läuft. Wo die Routine gerade steht, folgt aus der Uhrzeit. Sie läuft deshalb auch ohne App richtig weiter.
- Die ID jedes Eintrags folgt aus Sitzung und Activity. Speichern zwei Geräte dieselbe Routine, entsteht jeder Eintrag einmal.
- Ein Gerät **führt** die Routine: das, auf dem sie gestartet oder zuletzt bedient wurde. Nur dieses spricht und speichert am Ende von selbst. Das steht in `locals` unter `guided` und wird nicht abgeglichen. Im Trainingsmodus einer normalen Sitzung gilt dasselbe für die Ansagen.
- Zu einem Task gehören alle Einträge einer Routine, die für ihn gestartet wurde. Ein Schritt ohne Activity zählt nur dort, ohne Task entfällt er.

**Antworten**
- Eine Skala speichert die Stelle ab 1 und lässt sich mitteln, Ja/Nein speichert 1 und 0. Eine Auswahl speichert ebenfalls die Stelle, die Zahl hat dort aber keine Bedeutung. Deshalb gibt es für sie weder Goals noch Ziele. Neue Antworten gehören ans Ende, sonst ändern alte Einträge ihre Bedeutung.
- 0 zählt nur bei Ja/Nein als Wert, sonst heißt 0 „nichts erfasst“.
- Die ID der Antwort auf eine Abfrage folgt aus Abfrage und Zeitpunkt. Antworten zwei Handys auf dieselbe Frage, bleibt ein Eintrag. Eine geänderte Uhrzeit fragt erst ab der Änderung.

**Löschen** setzt nur eine Markierung. Rückgängig schreibt die vorherigen Werte zurück.

## 4. Aufbau

```text
lib/
├─ core/       Reines Dart: Uhr, Einheiten, Termine, Wiederholung, Quick Add
├─ data/       Datenbank, Schreibweg, Sync, Anwendungsfälle
├─ platform/   Benachrichtigungen, Widgets, Orte, Verbindungen, Arbeit im Hintergrund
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
| Hintergrund | workmanager, home_widget, native_geofence | Eigener Kotlin-Code |
| Karte | flutter_map mit OpenStreetMap | Google Maps, braucht einen Schlüssel |
| Diagramme | Eigene Painter für Säulen, Linien und Punkte | fl_chart |

## 5. Synchronisation

Syncthing überträgt nur Dateien. Die App sorgt dafür, dass nie zwei Geräte dieselbe Datei schreiben.

```text
<Sync-Ordner>/
├─ <geräte-id>/
│  ├─ <zeitstempel>.jsonl  Gesamtstand
│  ├─ <zeitstempel>.jsonl  Änderungen seitdem
│  └─ status.json          wann zuletzt da, Schema, was es gelesen hat
└─ eingang/
   └─ notiz.txt          von Hand oder einem Skript, wird gelesen und gelöscht
```

**Schreiben.** Kurz nach einer Änderung schreibt das Gerät die neuen Änderungen in eine neue Datei: erst unter temporärem Namen, dann umbenannt. Vorhandene Dateien mit Änderungen ändern sich nie. Die letzte Zeile nennt die Anzahl der Zeilen. Fehlt sie, wird die Datei später erneut gelesen.

**Lesen.** Beim Start, beim Zurückkehren in die App und alle 15 Sekunden bei offener App liest das Gerät alle noch unbekannten Dateien der anderen.

**Zusammenführen.** Jedes Feld hat einen Zeitstempel (Hybrid Logical Clock: Uhrzeit, Zähler, Gerät). Der jüngere gewinnt, unabhängig von der Reihenfolge des Einlesens. Unbekannte Tabellen und Felder einer neueren Version halten den Import an, bis das Gerät aktualisiert ist.

**Verdichten.** Hat ein Gerät zu viele Dateien, fasst es alles seit seinem letzten Gesamtstand in einer neuen Datei zusammen und löscht danach die übrigen. Den Gesamtstand selbst schreibt es nur neu, wenn die Änderungen halb so groß sind wie er oder er älter als 90 Tage ist. So überträgt Syncthing ihn selten. Eine Abstimmung zwischen den Geräten ist nicht nötig, weil der Gesamtstand alle Feld-Zeitstempel enthält. Neue Geräte lesen denselben Weg ein.

**Status der Geräte.** Nach jedem Abgleich schreibt das Gerät `status.json`, wenn sich darin etwas ändert, sonst einmal je Stunde. Geräte mit Schema 18 oder älter haben keine, von ihnen zählt der Name der jüngsten Datei. Daraus entstehen die Seite „Geräte“ und die Hinweise.

**Eingang.** Nach einem Abgleich ohne neue Dateien, also mit aktuellen Listen und Namen, liest das Gerät die Textdateien im Unterordner `eingang`. Alle Geräte tun das, ohne sich abzustimmen:

- Die ID eines Tasks folgt aus Dateiname, Zeile und der wievielten gleichen Zeile der Datei. Geschrieben wird er als automatische Änderung. Was jemand mit dem Task gemacht hat, gewinnt also immer.
- Gibt es den Task schon, passiert nichts. Ist er erledigt oder gelöscht und die Datei danach gespeichert worden, ist die Zeile neu gemeint und bekommt die nächste ID.
- Dateien, die jünger als fünf Sekunden sind, warten. Wurde eine Datei während des Lesens geändert, bleibt sie für den nächsten Lauf liegen. Konfliktkopien von Syncthing gelten als dieselbe Datei.
- Gelesen wird UTF-8, UTF-16 (PowerShell 5) und sonst Latin-1.

| Schwieriger Fall | Lösung |
|---|---|
| Zwei Geräte erzeugen dieselbe Instanz, auf einem ist sie schon abgehakt | Automatische Änderungen tragen den kleinstmöglichen Zeitstempel. Eine echte Eingabe gewinnt immer |
| Beide erledigen offline je einen der letzten zwei Subtasks | Nach dem Import schließt die App den Elternteil |
| Sitzung auf dem Handy gestartet, am PC beendet | Sitzungen werden synchronisiert. Der Eintrag übernimmt die ID der Sitzung, doppeltes Speichern ergibt einen Eintrag |
| Zwei Tasks werden gegenseitig zum Elternteil | Der Kreis wird beim Lesen auf allen Geräten gleich aufgetrennt |

**Geteilte Bereiche.** Jeder hat einen eigenen Syncthing-Ordner im selben Format, neben dem privaten Sync-Ordner. Der private gleicht alles zwischen den eigenen Geräten ab, auch das Geteilte. Den geteilten Ordner braucht deshalb nur ein eigenes Gerät.

- **Was hinausgeht,** steht als Liste von Tabellen und Feldern in `spaces.dart`. Nur sie werden geschrieben und gelesen. Ein neues Feld muss dort eingetragen werden, sonst bleibt es privat. Buchungen, Einstellungen, Activities und Einträge fehlen darin, sind also auch für ein manipuliertes Gerät nicht erreichbar.
- **Wohin etwas gehört,** bestimmt der Ort: Alles in einem geteilten Ordner oder Profil bekommt bei jedem Schreiben dessen `space`, samt Subtasks und Vorlagen. Währungen, Skills und Rewards bleiben in einem Profil privat, bis jemand sie freigibt.
- **Was im Bereich fehlt,** etwa weil es verschoben wurde, wird für die anderen gelöscht und behält beim Besitzer alles.
- **Vorgehende Uhren.** Dateien mit Zeitstempeln mehr als einen Tag in der Zukunft bleiben liegen, die App nennt das Gerät. Sonst zöge die fremde Uhr die eigene mit.
- **Formatnummer.** Ein geteilter Ordner hat eine eigene. Nur Änderungen an geteilten Feldern verlangen ein Update bei allen.
- **Belohnungen** bucht jede Person auf ihren eigenen Geräten, mit festen IDs und daher nur einmal. Buchungen auf geteilten Konten werden zusätzlich als `shared_bookings` veröffentlicht. Fremde stehen nie in `bookings`, sonst stiegen dadurch eigene Level. War ein Konto vorher privat, geht das Alte nur als eine Summe hinaus.

**Android.** Die App greift direkt auf den Ordner zu (Berechtigung „Zugriff auf alle Dateien“). Bei geschlossener App liest sie ihn etwa alle 15 Minuten. Im Energiesparen fasst Android solche Läufe zusammen, dann dauert es länger. Ein Task vom PC sollte deshalb nicht erst Minuten vor seiner Erinnerung entstehen.

**Backup.** Eine Datei mit dem Gesamtstand im selben Format, von Hand oder regelmäßig in einen Ordner des Geräts. Automatisch gelöscht werden nur eigene, ältere Backups. Beim Wiederherstellen werden ihre Werte als neue Änderungen geschrieben, damit alle Geräte dem folgen. Für Einzelnes sucht `Backup.plan` das Gewählte, alles darin und das, ohne das es nicht auskommt, etwa die Activity eines Ziels.

**Export.** Läuft nach dem Backup, im Vordergrund und im Hintergrund. Einträge werden Monat für Monat gelesen, Monate ohne Änderung nicht neu geschrieben.

## 6. Android

- Eine laufende Sitzung ist ein Startzeitpunkt plus gesammelte Zeit. Es läuft kein Zähler. Android zeigt die Zeit in der Benachrichtigung selbst weiter, das Timer-Ende ist ein exakter Alarm.
- **Live Update.** Ab Android 16 bittet die Benachrichtigung der Sitzung um den Platz als Live Update. Android zählt auch im Chip selbst weiter. Bei Pause steht dort die gesammelte Zeit, ohne Zeitmessung die Anzahl. Einen Balken gibt es nur für Gezähltes: Für die Zeit müsste die App ihn laufend nachführen, und im Hintergrund stünde er still. Ob das Gerät es erlaubt, zeigt die Diagnose.
- Exakte Alarme laufen über `USE_EXACT_ALARM`, ohne Nachfrage beim Nutzer.
- **Kommandos.** Knöpfe in Benachrichtigungen, Widget, Teilen-Menü, Orte und NFC-Tags schicken alle ein kurzes Kommando wie `done:<id>` an `runCommand`. Läuft die App, erledigt sie es selbst. Sonst öffnet ein eigener Isolate die Datenbank, damit nie zwei zugleich daran arbeiten.
- **Benachrichtigungen.** `Publisher` berechnet, was sichtbar oder geplant sein soll. `Notifications` überträgt nur die Unterschiede. Jeder Hinweis bildet eine eigene Gruppe. Sonst fasst Android sie zusammen, und ein Tipp öffnet nur die App statt des Tasks. Nach einem Neustart stellt Android die Alarme wieder her.
- **Wiederholtes Klingeln** ist ein einziger wiederkehrender Alarm je Erinnerung, er läuft ohne die App weiter und ersetzt seine eigene Benachrichtigung. Einzeln geplante Wiederholungen kämen nach einem Neustart alle auf einmal, denn Android holt vergangene Alarme sofort nach. Abfragen stehen sieben Tage im Voraus.
- **Ansagen.** `coach.dart` plant im Voraus, was wann zu hören ist und wie die Benachrichtigung in jeder Phase aussieht. `Coach.kt` führt den Plan als Vordergrunddienst aus, mit Sprachausgabe, Tönen und gehaltenem Prozessor, auch bei gesperrtem Bildschirm und beendeter App. Am Ende schickt er das Kommando `over:<sitzung>`, das die Routine speichert. Fällt der Dienst aus, speichert die App beim nächsten Lauf mit den richtigen Zeiten.
  - Der Plan geht über die Einstellungen von `home_widget` und einen Broadcast an den Dienst. Ein eigener Kanal wäre in den Isolates des Hintergrunds nicht erreichbar.
  - Der Dienst hat den Typ `mediaPlayback`, denn [ab Android 17](https://developer.android.com/about/versions/17/changes/bg-audio) dürfen Apps im Hintergrund nur noch so Ton ausgeben. Er läuft nur, solange etwas zu sagen ist.
  - Der Dienst übernimmt die Benachrichtigung, die Android gerade zeigt. `Notifications.settled` wartet deshalb vor dem Broadcast, bis die neue Fassung dort angekommen ist. Sonst brächte er die alte samt ihren Tasten zurück.
  - Das Ende der Satzpause ist zusätzlich ein exakter Alarm wie beim Timer. Er kommt auch ohne Ansagen. Zur selben Zeit ersetzt eine geplante zweite Fassung (`Note.after`) die laufende Benachrichtigung, sonst zählte deren Uhr ins Minus.
- **Lautstärketasten** zählen nur, solange der Trainingsmodus vorne ist. Dann verbraucht die App den Tastendruck, sonst reicht sie ihn an Android weiter. `MainActivity` gibt ihn direkt an die Ansicht von Flutter, denn die hat erst nach einer Texteingabe den Fokus und bekäme ihn sonst nicht.
- **Schnelleingabe und Antworten** kommen als Kommandos `add:<text>` und `answer:<frage>:<text>` mit dem Text der Benachrichtigung.
- **Widgets.** `widgets.dart` legt für jede getroffene Auswahl den fertigen Inhalt ab, `ChosenWidget.kt` zeichnet ihn nur. `WidgetSetup.kt` ist die Auswahl beim Ablegen und braucht dafür keine laufende App. Neu geschrieben wird nur, was sich geändert hat. Die laufende Zeit zählt Android selbst.
- `RelayActivity` ist unsichtbar und nimmt geteilte Texte, Tipps auf das Widget und NFC-Tags an.
- **Orte** überwachen die Google-Play-Dienste, auch bei beendeter App. Sie lösen typischerweise erst nach 2 bis 6 Minuten aus. Android vergisst sie bei Neustart und App-Update, dann meldet ein Empfänger sie sofort neu an. Zusätzlich erneuert die App sie täglich.
- Die **Karte** lädt Kacheln von OpenStreetMap, der Server sieht also den gezeigten Ausschnitt. Sonst geht nur ins Netz, was eine verbundene Quelle abruft (Abschnitt 8).
- **NFC-Tags** tragen eine Adresse: `fittodo://start/<template>`, `fittodo://track/<activity>` oder `fittodo://routine/<routine>`. Sie gelten damit auf allen Geräten.
- Release-Builds laufen ohne Verkleinerung (`isMinifyEnabled = false`), sonst fehlen Klassen der Hintergrunddienste.
- **Windows** erinnert nur, solange die App offen ist. Widgets, Orte, NFC und Sensor gibt es dort nicht.

## 7. Browser

Dieselbe App, gebaut mit `flutter build web` und gestartet mit `dart run tool/web.dart`. Der Server lauscht nur auf dem eigenen PC unter `http://localhost:8642`. Browser speichern Daten je Adresse, deshalb bleibt der Port fest.

- **Datenbank.** SQLite als WebAssembly. Dafür liegen in `web/` zwei fertige Dateien aus dem Paket drift: `drift_worker.js` und `sqlite3.wasm` (aus `extension/devtools/build`). Nach einem Update von drift beide neu kopieren.
- **Abgleich.** `Folder` hat zwei Fassungen: Dateien (`folder_io.dart`) und die File System Access API (`folder_web.dart` mit `web/folders.js`). Diese gibt es nur in Chrome und Edge am PC. Nach einem Neustart kann der Browser den Zugriff erneut erfragen, die App bittet beim ersten Klick darum. Andere Browser haben nur Backup und Import.
- **Ein Tab.** Zwei Tabs wären dasselbe Gerät und würden sich in die Quere kommen. Der zweite wartet, bis der erste geschlossen ist.
- **Nur mit offenem Tab** erinnert und synchronisiert der Browser. Widget, Orte als Auslöser, NFC und Sensor fehlen wie unter Windows. Garmin und Strava beantworten keine Anfragen fremder Webseiten, ihre Einträge kommen über den Abgleich der anderen Geräte.
- **Ohne Netz.** Schriften und Laufzeit sind dabei. Nur Kartenkacheln und Emojis lädt der Browser nach.
- Wer die Browserdaten löscht, löscht auch die Datenbank. Mit gewähltem Ordner holt der nächste Abgleich alles zurück.

## 8. Verbindungen

Health Connect und Bildschirmzeit (beide nur Android), Garmin und Strava sind fest eingebaut. Sie liefern nur Werte, keine Activities: Erst eine **Zuordnung** macht aus einem Wert einen Eintrag. Zugangswege und Eigenheiten der Dienste stehen in [REFERENCES.md](REFERENCES.md#garmin-strava-und-health-connect).

```mermaid
flowchart LR
    D["Dienst"] --> C["Connector"] --> R["Reading"]
    R --> I["Importer"]
    L["Zuordnungen"] --> I
    I --> E["Einträge und Buchungen"]
    M["Einträge von Hand"] --> Z["Zusammenführen"]
    E --> Z
```

**Zugang.** Schlüssel und Token liegen in `locals`. Sie werden nicht abgeglichen und stehen in keinem Backup. Ein verbundenes Gerät genügt, denn Zuordnungen und Einträge kommen über den Abgleich zu allen.

**Abruf.** Beim Öffnen der App und im Hintergrund, höchstens alle zehn Minuten (`Connector.pause`, bei Garmin drei Stunden), dazu von Hand. Abgerufen wird ab sieben Tage vor dem letzten Lauf, weil Uhren oft verspätet liefern. Eine geänderte Zuordnung gilt für alles seit „Daten ab“.
- **Nach einem Fehler** wartet die App 15 Minuten, danach jeweils doppelt so lange, höchstens einen Tag. Von Hand geht es früher, außer der Dienst hat mit 429 abgelehnt. Nennt er selbst eine längere Zeit, gilt diese. Ohne Netz und bei Quellen auf dem Handy (`Connector.local`) gibt es keine Wartezeit.
- **Lange Zeiträume** kommen in Teilen von 365 Tagen. Jeder Teil ist sofort gespeichert, nach einer Unterbrechung geht es dort weiter.
- **Garmin** bekommt immer nur eine Anfrage auf einmal, je Lauf mindestens vier: Trainings, Tageswerte, Gewicht, Schlaf.

**Import.**
- Die ID eines Eintrags folgt aus Dienst, Messwert und Activity. Deshalb ändert ein zweiter Import nichts, auch nicht auf einem anderen Gerät.
- Importierte Werte haben einen Zeitstempel ohne Datum. Daran erkennt der Import, was von Hand geändert wurde, und lässt es stehen. Gelöschte Importe kommen nicht wieder.
- Wird eine Zuordnung geändert oder entfernt, ziehen die Einträge um oder verschwinden. Löscht der Dienst selbst ein Training, bleibt der Eintrag.
- Tageswerte sind eigene Einträge ohne Uhrzeit und zählen zusätzlich zu Trainings. Liefern mehrere Dienste denselben Tageswert für dieselbe Metrik, zählt nur einer.

**Bildschirmzeit.** Android nennt nur Ereignisse wie „App vorne“ und „Bildschirm aus“, daraus rechnet `screen_time.dart` die Zeit je App und Tag, mit dem eingestellten Tageswechsel. Anders als bei den Diensten ist jedes Handy eine eigene Quelle: Sein Gerät steht in der ID des Messwerts, deshalb addieren sich zwei Handys. Vergangene Tage merkt sich die App lokal, denn Android vergisst sie. Ging das Handy ohne Herunterfahren aus, endet die Nutzung beim letzten Ereignis davor. Ein Tag, dessen Anfang schon fehlt, wird ausgelassen statt zu klein gezählt.

**Zusammenführen.** Zwei Einträge derselben Activity meinen dasselbe Training, wenn sie sich mindestens über die Hälfte des kürzeren überschneiden. Ein nachgetragener Eintrag ohne Dauer passt bis zu einer Stunde vor oder nach dem Training, und nur zu einem je Dienst.

- Rang: von Hand, Garmin, Strava, Health Connect. Der bessere Eintrag bleibt sichtbar, der andere wird mit `mergedInto` ausgeblendet, seine Buchungen werden zurückgenommen.
- Fehlende Werte des sichtbaren Eintrags kommen aus dem ausgeblendeten. Verliert der sichtbare seine Zuordnung, erscheint der andere wieder.
- Geprüft wird nach jedem Import und nach jedem Eintrag von Hand. Rückgängig nimmt beides zurück.
- Wer den sichtbaren Eintrag löscht, löscht das Training. Der ausgeblendete erscheint dann nicht wieder.

## 9. Risiken

| Risiko | Gegenmaßnahme |
|---|---|
| Hersteller bremst Alarme oder Benachrichtigungen | Auf deinen Geräten prüfen, Hinweis zur Akkuoptimierung (PLT-04) |
| Geräte mit falsch gehender Uhr | Die Uhr läuft nie hinter bereits Gesehenem zurück |
| Unterschiedliche App-Versionen | Neue Felder nur ergänzen, nie umdeuten |
| Browser räumt bei wenig Speicher auf | Die App bittet um dauerhaften Speicher, der Ordner hält eine zweite Kopie |
| Master-Kanal bricht etwas | Funktionierende Flutter-Revision in AGENTS.md festhalten |
| Geteilter Ordner landet bei Fremden | Zugriff regelt allein Syncthing. Vor dem Teilen nennt die App, wie viele Listen und Tasks sichtbar werden |
| Syncthing auf Android ist ein Fork mit neuem Betreuer | Das Format hängt nicht an Syncthing, jeder Ordnerabgleich genügt |

## 10. Leistung nach Jahren

Gemessen am 30.12.2026 mit `test/load.dart` und erfundenen Daten aus zehn Jahren: 10.000 Tasks, 100.000 Einträge mit je zwei Werten und einer Buchung. Die Datenbank ist 101 MB groß. Das Handy (A059, Android 17) lief im Profile-Modus, der Server rechnet im langsameren Debug-Modus.

| | Handy | Server | Server vor M20 |
|---|---|---|---|
| Erster Abgleich eines neuen Geräts | 17 s | 13 s | nach 4 min abgebrochen |
| Datenbank öffnen, dann „Heute“ zeigen | 0,3 s | 2,5 s | – |
| Neu laden nach jeder Änderung | 31 ms | 50 ms | – |
| Goal über alle Einträge | 67 ms | 30 bis 400 ms | – |
| Verlauf 14 Tage, 12 Wochen | 13 und 59 ms | 0,1 und 0,1 s | 0,13 und 0,26 s |
| Verlauf 12 Monate, 6 Jahre | 0,3 und 1,4 s | 0,5 und 2,6 s | 1,0 und 4,6 s |
| Suche in allem Erledigten | 0,3 s | 0,6 s | – |
| Papierkorb | 25 ms | 60 ms | – |
| Verdichten nach 200 Dateien | 0,2 s | 0,3 s | – |
| Gesamtstand schreiben (Backup, 64 MB) | 7 s | 8 s | – |
| Export in allen Formaten | 19 s | 20 s | – |

Die Teile der Auswertung aus M21, gemessen am 31.12.2026 auf einem Server im Debug-Modus, auf dem Handy noch nicht: Zeitachse 40 ms, Jahresübersicht 0,3 s, Zusammenhang über alle zehn Jahre 0,7 s, Task-Statistik 0,1 s, die mitgelieferten SQL-Abfragen je bis 0,1 s.

Mit einem Zehntel der Daten dauerte der erste Abgleich auf dem Server vorher 22 s und jetzt 1,9 s, das Verdichten 0,9 und 0,2 s.

**Was gebremst hat**
- Beim Einlesen ging jede Zeile einzeln zur Datenbank und zurück. Jetzt sind es 1000 auf einmal.
- Beim Verdichten wurde jedes Mal der ganze Gesamtstand geschrieben und übertragen. Jetzt bleibt er liegen (Abschnitt 5).
- Der Verlauf las jeden Eintrag so oft, wie er Werte hat, und fand Tage ohne Index. Jetzt gibt es eine Abfrage je Tabelle und den Index `entries_day`.
- Nach einer Änderung liest die App nur, was zu geladenen Tasks gehört. Geladen ist alles Offene und was in den letzten 14 Tagen erledigt wurde.

**Kein Verdichten der Einträge.** Einzelne Einträge zu Tageswerten zusammenzufassen spart wenig, nimmt aber viel: Korrekturen, Sätze, Tags, Bestwerte und zurückgenommene Buchungen brauchen das Original. Dazu müssten sich alle Geräte einig sein, was wann verdichtet wird.

**Falls es doch zäh wird,** Tagessummen je Activity und Metrik in einer lokalen Tabelle halten (Rollup). Sie wird nicht abgeglichen und lässt sich jederzeit aus den Einträgen neu berechnen. Davon hätten die langen Zeiträume im Verlauf am meisten.
