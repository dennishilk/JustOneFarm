# Alpha 2 · Ursachen, Änderungen und Nachweise

Version 1.0.0-alpha.2, 10. Dezember 2026. Entwicklung auf dem vorhandenen Alpha-1-Code und lokal ausschließlich auf `main`. Keine Veröffentlichung. Dennis' unveränderter Diagnosebericht steht in `ALPHA1-CLIENT-DIAGNOSIS.txt`.

## Beobachteter Alpha-1-Stand

Dennis meldete erfolgreiche Installation und grundsätzliche UI-/Timer-/Speicher-/Exportfunktion auf Forever 1.60.1 / Build 71346 / Interface 16001. Der Flusslande-Test zeigte 03:54 Laufzeit, 01:57 Kampfzeit, 16s 89k Rohgold, 19.562 Schaden, 1.545 natives HealingDone, 1.607 erlittenen und 343 absorbierten Schaden. Die berichteten einzelnen Schadens-/Heilungszeilen summieren sich rechnerisch auf diese Gesamtsummen. Das bestätigt nicht, dass alle Kämpfe erfasst wurden.

`run.missingSegment=true` und `run.reload=true` waren Hinweise, keine bewiesene spezifische Fehlerursache. Externe Preis-APIs waren erwartungsgemäß nicht vorhanden, weil für den AH-Test andere Addons deaktiviert waren. Der Händlerpreis von 5k für ein Pikantes Deviat-Supreme war korrekt; nur Stück-/Stapelbeschriftung war missverständlich.

## Reproduzierte Ursachen im alten Code

| Problem | Nachgewiesener Codepfad | Änderung und Beweisgrenze |
|---|---|---|
| Erfasster Itemname, aber Farmmenge 0 | `LootMessage` verlangte zum Zeitpunkt der Chatnachricht `lootOpen=true`. Nach `LOOT_CLOSED` wurden korrekt geparste eigene Lootnachrichten als externe Zugänge verbucht: held=0, external=Menge. | Offizielle eigene LOOT-Vorlage genügt unabhängig vom aktuellen Fensterzustand. Crafting/Transfers bleiben separat. Deutsche 3+5, Autoloot-Reihenfolge und Vorbestand sind regressionsgeprüft. Dass genau diese Ereignisfolge Dennis' Screenshot erzeugte, bleibt ohne Original-Eventtrace unbewiesen. |
| Phantomabgänge/auseinanderfallende Links | Der gesamte Linkpayload einschließlich Unique-ID, Linklevel und Spezialisierungsanzeige wurde als Schlüssel verwendet. Chat-/Taschenlinks konnten dadurch für dieselbe wirtschaftliche Variante auseinanderfallen. | Kanonischer Schlüssel entfernt Felder 8/9/10 und unnötige Nullenden; Suffix, Verzauberung, Gems, Bonus-/Variantenfelder bleiben erhalten. Tests sichern Trennung und Anzeigelevel-Gleichheit. Reale Forever-Sondervarianten weiter prüfen. |
| AH-Abbruch ohne Erklärung | `ReadScan` rief bei nil/0 oder zu großer Zeilenzahl direkt `Cancel` auf; die Nutzer-Abbruchmeldung verdeckte den technischen Grund. Fehlende Linkdaten wurden nicht nachgeladen/abgewartet. | Leere Antworten warten bis Timeout; bereits empfangene Cachezeilen werden begrenzt erneut gelesen. Statusgründe, Ereignisse und Mengen sind getrennt. Kein automatischer neuer Serverrequest. Der konkrete native Grund der damaligen leeren/unlesbaren Antwort ist weiterhin offen. |
| Potenziell falscher Markt bei Abschluss | Der Markt wurde beim Commit erneut aus der aktuellen Einstellung gelesen. | Request bindet einen Markt. Eine Änderung vor Commit bricht ab und schreibt nicht in den anderen Markt. |
| Dauerhaftes missingSegment | Jeder fehlgeschlagene Kategorie-Read setzte ein dauerhaftes Boolean. Auch eine Kategorie ohne lokalen Eintrag konnte das auslösen; spätere erfolgreiche Reads löschten es nicht. | Kategoriegründe pro Segment, bounded retries, bereinigte transiente Warnung. Keine nicht gemeldete Kategorie als gemessene Null ausgeben. Erwartete vollständige Segmentzahl bleibt unbekannt. |
| Letzte Daten nach Pause/Beenden | Verzögerter Callback setzte `status=running` voraus; Pause ersetzte die Baseline und konnte letzte Reads verwerfen. | Abgeschlossene Segmente dürfen über gebundene Callbacks auch nach Pause/Stop revidiert werden. Unfertige Kämpfe über Grenzen bleiben ausgeschlossen. Alte Run-Callbacks dürfen keine neuen Kämpfe beanspruchen. |
| Unverständliche Sortierbuttons/Kästchen | Sortierung änderte intern den Schlüssel, aber nicht die Beschriftung. Richtung/Selektion verwendeten Zeichen wie Pfeile/Häkchen. | Tabbezogene, beschriftete Sortierung; native Checkboxen; einfache Steuerzeichen. Kein Claim über reales Font-/4K-Rendering. |
| Positionsdaten beim Einstellungsimport | Export konnte X/Y/Breite/Höhe enthalten, Import akzeptierte nur Defaults und verwarf solche Strings. | JOF2 validiert Positionen und Providerlisten, JOF1 bleibt kompatibel. Atomare Importe, keine Lua-Auswertung. |

Während der Entwicklung gefundene Regressionen – darunter Lua-Mehrfachrückgabe von `gsub` an `tonumber` bei UI-Zahlen – wurden ebenfalls vor Auslieferung korrigiert und gezielt getestet. Sie werden nicht Dennis' ursprünglichem Client zugeschrieben.

## Dateien und Module

Bestehende Model-/Session-/Loot-/Price-/Combat-/Export-/UI-Module weiterentwickelt. Neu: `Modules/Goals.lua` für validierte Ziele und lokale Benachrichtigungen, `Modules/Repairs.lua` für beobachtete Reparaturvorschläge und ausdrücklich bestätigte Zuordnung. TOC lädt jetzt 16 Lua-Dateien. Lokalisierung, Schema, Dokumentation, Tests und Paketwerkzeuge aktualisiert.

Buchhaltungsgrundmodell, Ganzkupferrechnung, Warenumwandlung, Freeze historischer Preise, Save/Export/Stop, optionale Preisadapter und Geheimwertprüfungen bleiben erhalten. Bestehende gespeicherte wirtschaftliche Werte werden nicht automatisch neu bewertet. Nur optische Änderungen pausieren den Run nicht; Änderungen messender Module können weiterhin eine Pause benötigen.

## Neue Funktionen

- Einfache/erweiterte Farmübersicht; passende Buttons je Laufzustand; Kennzahlen und Reparaturstatus vor Netto.
- Einzelziele für Zeit, Rohgold, geschätztes Netto, neue Itemmenge und bestätigte Instanzdurchläufe. Freies Farmen bleibt Standard.
- Unaufdringliche lokale Meldungen, adaptierte Schwellen, Zielzeit/Überlauf und Bestätigung des letzten Loots.
- Verschiebbarer Münz-Minimapbutton; Widget mit X, separater Konfiguration und erneutem Anzeigen; keine Aufzeichnungsunterbrechung durch Schließen.
- Eingaben für Markt, Providerreihenfolge, Skala/Transparenz, Ziele, Entzauberung und Reparaturen direkt in der UI.
- Native API-Basis-IDs für optionale Fähigkeitsbündelung. Gleich benannte Fähigkeiten allein bleiben getrennt.
- Ausführlichere Historie, Vergleiche, Exporte und kategorisierte Diagnose.

## Verbleibende Grenzen und mögliche Regressionen

Alpha 2 ist noch nicht im echten Forever-Client getestet. Insbesondere tatsächliche Lootformate/-reihenfolge, Scanner-Antworten/Commodities, große AH-Datenmengen, Itemvarianten, Shiftklick/Droppen, Minimap-Formen, Taint, Font-/Auflösungsdarstellung und AoE-Leistung müssen geprüft werden.

Automatischer Abschluss setzt eine bewusste Loot-fertig-Bestätigung außerhalb des Kampfes voraus. Mehrfachziele sind nicht implementiert. Normale Gegnerzählung, exakte Vermeidungs-/Proc-/Aura-Uptime-Statistik, Talentextraktion sowie Bank/Gildenbank fehlen weiterhin. Reparaturvorschläge können bei unpassender Eventfolge ausbleiben; die manuelle UI bleibt verfügbar. Keine automatische Aufteilung mehrerer Runs. Keine neue verbindliche Forever-DE-Tabelle, keine pauschale Herkunftszuordnung aus gleichnamigen Effekten.

Ein offener Alpha-1-Lauf wird beim Upgrade archiviert statt mit neuen Live-Schlüsseln weitergeführt. Historische Preisschlüssel bleiben erhalten; mehrdeutige Aliase werden nicht still auf einen Preis reduziert. Ein Buildwechsel trennt lokale DE-Beobachtungen wie bisher. Die echten Alpha-2-Korrekturen können erst durch den nächsten Clienttest bestätigt werden.

## Ergänzungsauftrag in derselben Alpha 2

Sichtbarer Produktname durchgehend **Just One Farm**, einschließlich TOC, Hauptfenster, Widget, Minimap, Gegenstandstooltips, Über-Seite, Bericht und privater CurseForge-Texte. Technische Namen und Schema 2 bleiben unverändert; dafür gibt es keine Datenmigration.

Das neue Modul `Modules/Durability.lua` kapselt den temporären Ereigniscache, die drei unabhängig schaltbaren Widgetzeilen (Haupthand, Nebenhand/Schild, Gesamtmittel/Minimum), Balken, Einzeltooltips und Warnungen. `Modules/Repairs.lua` bleibt für Reparaturkostenbeobachtung und Zuordnung zuständig. Keine periodischen Ausrüstungsabfragen durch den Widgetticker.

Die Farbgrenzen sind entsprechend dem erweiterten Auftrag korrigiert: >50 grün, >25 bis 50 gelb, 10 bis einschließlich 25 orange, positiv unter 10 rot und genau 0 rot mit explizitem Beschädigt-Text. Drei validierte ganzzahlige Grenzen sind einstellbar. Der Durchschnitt gewichtet alle lesbaren haltbaren Teile gleich; Warnungen verwenden einzelne Teile. Haupt-/Nebenhand sind unabhängig von der Gesamtreihe. Leere Slots, nicht haltbare Objekte und unlesbare Daten werden unterschieden.

Lokaler Chat, kurzer Sound und dezenter nicht interaktiver Bildschirmtext sind getrennte optionale Kanäle. Der Hauptschalter bleibt standardmäßig aus, Sound/Bildschirm ebenfalls. Meldungen werden pro Teil und Stufe dedupliziert, gleichzeitig betroffene Teile zusammengefasst und mit mindestens 15 Sekunden Abstand ausgegeben. Verzögerte Hinweise entfallen nach Reparatur, Entfernung oder Deaktivierung. Keine modalen Popups, automatischen Ausrüstungswechsel oder Reparaturen.

Beobachtete Waffen-/Schildwechsel erscheinen mit Kalenderzeit, aktiver Laufzeit, Status, alten/neuen Gegenständen und letzter lesbarer Haltbarkeit im Farmbericht. Der Lauf behält seine bestehenden Statistiken und seinen Status. Auch bei ausgeschalteten Anzeigen oder deaktiviertem optionalen Gear-Modul bleibt dieses Protokoll aktiv; maximal 200 Einträge und ausdrücklich markierte Beobachtungslücken. Historie und alle Exportformate enthalten die Einträge. Neue Baseline nach Reload statt erfundener Offlinewechsel.

Alle Funktionen/Einstellungen sind DE/EN. 34 erste Ergänzungstests wurden an die erweiterten Grenz-/Anzeigevorgaben angepasst, weitere 43 Fälle prüfen das neue Monitoring. Zusammen bestehen 322 unterschiedliche Fälle unter Mocks; vorherige Anforderungen bleiben erhalten. Die tatsächliche Alpha-2-Darstellung und Events müssen weiterhin im Forever-Client bestätigt werden.
