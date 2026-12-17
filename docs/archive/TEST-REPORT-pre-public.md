> Historical pre-publication document. See [current release scope](../RELEASE-1.0.2.md).

# Aktueller Teststand · 1.0.2

**544 unterschiedliche Fälle bestanden** unter Lua 5.1 und 5.4, auch mit den entpackten Installationsdateien. 14 neue Fälle prüfen die entfernten Tooltip-Hinweise für alle drei Datenquellen in DE/EN mit und ohne Details sowie die weiterhin sichtbare Einordnung im Entzauberungstab. Die vorherigen Darstellungsfälle erwarten nun bewusst keine Quellen-/Referenzhinweise im Tooltip; ihre Preis-/Materialberechnungen bleiben erhalten. Versionsfixtures erwarten 1.0.2.

[Änderung und Grenzen](../HOTFIX-1.0.2.md). Die folgenden Abschnitte dokumentieren den bereits enthaltenen vorherigen Funktionsumfang.

# Tooltip-Hotfix 1.0.1 · aktueller Teststand

**530 unterschiedliche Fälle bestanden** unter Lua 5.1 und 5.4, auch mit dem entpackten Installationspaket. Zehn neue Tooltipfälle plus die 520 erhaltenen Funktionsfälle. Bisherige Mengen-/Quellen-/DE-Detailtests wählen jetzt ausdrücklich den neuen Detailmodus; ihre Berechnungsprüfungen bleiben erhalten. Die aktuelle Versionsfixture erwartet Metadatenversion 1.0.1.

Aktueller Umfang und Grenzen: [HOTFIX-1.0.1.md](../HOTFIX-1.0.1.md). Vollständige Ausgaben in `tests/latest-output.txt`, `tests/lua51-output.txt`, `tests/install-lua54-output.txt`, `tests/install-lua51-output.txt`. Die folgenden Abschnitte dokumentieren den bereits enthaltenen 1.0.0-Grundumfang.

# Testbericht · Release-Kandidat 1.0.0 · 17. Dezember 2026

**520 unterschiedliche automatisierte Fälle**, davon 440 erhaltene Fälle und 80 neue Releasefälle. Bestanden unter **Lua 5.1.5 und Lua 5.4**, jeweils auch gegen die aus dem installierbaren ZIP entpackten Addondateien. Mehrere Interpreter-/Paketläufe erhöhen nicht die Anzahl unterschiedlicher Fälle.

Vollständige Ausgaben: `tests/latest-output.txt`, `tests/lua51-output.txt`, `tests/install-lua54-output.txt`, `tests/install-lua51-output.txt`.

## Neuer Release-Umfang

- TOC als einzige Versionsquelle, saubere Fußzeile ohne Entwicklungshinweis, Schema-/Einstellungs-/Historienkompatibilität.
- Alle mitgelieferten Waffen-/Rüstungs-Qualitätsbänder an beiden Grenzen; Summe der Materialchancen. Referenz funktioniert ohne Import/Fremdaddon. Bekannte Nicht-DE-/Sonderloot-IDs und unbekanntes Rare-Levelband ausgeschlossen. Gemeldete Forever-Essenz-Ausnahme als Schätzung. Eigene aktuelle Ergebnisse haben Vorrang.
- Vollständige/unvollständige DE-Erwartung, Preis × Wahrscheinlichkeit × mittlere Menge, echte Null vs. fehlend, beste Alternative und AH-Gebühr, keine Addition alternativer Erlöse.
- Nachgewiesene Bindung ohne regulären AH-Wert, Verbrauchswert und erhaltene Rohquotes. Öffentliche Taschenfakten, konservative gemischte Varianten und dokumentierte native Ausrüstungsbindung. Test mit 1.000 Bindungsabfragen löst nach einmaligem Indexaufbau keine zusätzlichen nativen Ausrüstungsabfragen aus.
- Beuteliste mit tatsächlicher Menge: vergangene Eingänge bleiben erhalten, Nullbestand ist ausgeblendet oder ausdrücklich nicht mehr vorhanden. Unbekannte vs. tatsächliche Nullpreise. Späte Cacheereignisse verändern keinen beendeten Lauf.
- Normale DE-Tooltipzeilen ohne erweiterten Modus, lokalisierte native Materialnamen und Qualitätsfarben, doppelte Callback-Abwehr einschließlich angefügter Fremdaddon-Zeilen, einmalige Framehooks, begrenzter 1-Sekunden-Cache und Ereignisaktualisierung bei fehlenden Materialnamen.
- Automatisch neu gelesene Fremdaddonpreise ohne Scan; unbekanntes API-Alter bleibt unbekannt, veraltete Daten gesondert.
- Unterschiedliche Spell-IDs mit gleichen Namen und Werten bleiben getrennt. Native Absorptionsrevisionen ersetzen ältere Werte. Echte Abdeckungslücken bleiben partiell und erhalten verständliche Erklärungen.
- Originalavatar-Layout bei normalem und kleinstem vorgesehenem Viewport, DE/EN, allen vier kopierbaren Links, optionalen Expertenfunktionen. Der Geometrietest verwendet umbrechende Font-Mocks, keine echten WoW-Pixel.

Die vorherigen 440 Fälle bleiben enthalten: Buchhaltungsinvarianten und 300 deterministische zufällige Buchungsfolgen je Ausführung, Loot-/Variantenerkennung, nativer Scanner einschließlich Verzögerung/Timeout/Drosselung, Module/Ziele, Kampfsegmente, Reparatur, eigene DE-Daten, Historie/Profile/Import/Export sowie erweiterte Haltbarkeit und Waffen-/Schildwechsel.

Notwendige Anpassungen vorhandener Fixtures: 21 statt 19 TOC-Lua-Dateien, Metadatenversion statt alter Alpha-Zeichenfolge, ausdrücklich fehlendes Testbanner im normalen Bericht. Keine Funktionsfälle entfernt.

## Statische, Lizenz- und Paketprüfung

Exakte TOC-Ladung der 21 Lua-Dateien, Forever-Interface 16001, sichtbarer Name, SavedVariables, Metadatenversion ohne doppelte Lua-Versionskonstante. Ausschluss unerwünschter automatischer Handels-/Spielhandlungen, öffentlicher Nachrichten und externer HTTP-Aufrufe. Die ausdrücklich angeforderte Support-URL ist ein reines kopierbares Textfeld.

Avatar: Original-WebP als Quelle, vollständiges Quadrat proportional nach 256 × 256 RGB-TGA unkomprimiert konvertiert. Keine kreative Bearbeitung; keine alte generierte Portraitdatei im aktuellen Installations-/Quellpaket. Drittanbieter-MIT-Lizenz liegt im Installationspaket.

ZIP-CRC, einzelner Ordner `JustOneFarm/`, vollständige TOC-Pfade, Avatar und Lizenz; keine Entwicklungsdateien im Installationspaket. `tools/check_install.py` vergleicht jeden ausgelieferten Dateibyte mit der Quelle und führt die vollständige Suite auf dem entpackten Paket aus. Werkzeuge beziehen den Paketnamen aus der TOC-Version.

## Nachweisgrenzen

Dies sind API-/Frame-Mocks und Quell-/Paketprüfungen. Kein durchgeführter Forever-Test, keine native Schrift-/Textur-, echte Server-/Secret-VM-/Taint- oder gemessene FPS-Zusage für diese Änderungen. Dennis berichtet intensive mehrtägige Nutzertests vorheriger Stände; die abschließende Abnahme dieses Kandidaten steht aus.

Offen: tatsächliche Tooltipflächen in Inventar/Bank/AH/Loot/Links, native Namensnachladung und Schrift/Skalierung; Preise der konkret installierten Auctioneer-Version; aktueller manueller AH-Scanner; schwierige AoE-Flüsse und Endabgleich mit dem nativen Meter. Classic-Referenzen sind keine gemessene aktuelle Forever-Serververteilung. Blocken/Parieren/Ausweichen und vollständige Proc-/Setbonus-Ursachen werden nicht als neue bewiesene Analyse ausgegeben.

Reproduzierbar: `python3 tools/run_lua.py`, `lua5.1 tests/suite.lua`, `python3 tools/check_static.py`, `python3 tools/package.py`, `python3 tools/check_install.py /pfad/zu/lua5.1`. Lua 5.1.5 wurde aus den offiziellen lua.org-Quellen für die Prüfung gebaut, nicht mit dem Addon ausgeliefert.
