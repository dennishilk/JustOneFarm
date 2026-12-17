> Historical pre-publication document. See [current release scope](../RELEASE-1.0.2.md).

# Darstellung ab 1.0.2

Der Gegenstandstooltip zeigt Preise und mögliche Entzauberungsmaterialien. Hinweise zur Classic-Datenbasis, Schätzung, eigenen Stichproben und Quellen stehen im Entzauberungstab. Die bestehenden Berechnungen und Einstellungen bleiben erhalten.

# Tooltip-Anpassung 1.0.1

Im normalen Itemtooltip stehen nur Händler- und Auktionswert **je Stück**, mit Gold-/Silber-/Kupfersymbolen. Entzauberbare Items zeigen zusätzlich mögliche Materialien mit Chancen und Mengen. Preisdetails und zusätzliche DE-Werte werden unter Einstellungen → Tooltips → „Zusätzliche Details im Gegenstandstooltip“ ausdrücklich aktiviert. Alte Einzeloptionen bleiben gespeichert, erweitern den normalen Tooltip aber nicht automatisch.

# Just One Farm · Handbuch · 1.0.0

Item ansehen genügt: Die Entzauberungsmaterialien erscheinen automatisch im normalen Tooltip. Standarddaten sind Classic-Referenzen mit bekannten Forever-Ausnahmen und als Schätzung gekennzeichnet. Die Entzauberungsansicht bietet zusätzlich freiwillige Expertenfunktionen für eigene Beobachtungen und Imports.

Die Über-Seite verwendet Dennis' Originalavatar. Alle vier URLs einschließlich freiwilligem Support lassen sich anklicken und im markierten Textfenster kopieren. Der normale Fußtext zeigt nur Produkt, Metadatenversion und Forever.

Die Beuteliste zeigt vorhandene Mengen. Mit „Auch nicht mehr vorhandene Beute anzeigen“ lassen sich historische Eingänge weiterhin ansehen. Bei nachgewiesener Bindung wird kein regulärer AH-Wert angesetzt. Händler-/AH-/DE-Alternativen werden getrennt verglichen und nicht als drei Einnahmen addiert. Alte Berichte bleiben eingefroren.

[Releasebericht](../RELEASE-1.0.0.md) · [Daten/Lizenzen](../DISENCHANT-SOURCES.md) · [Preisquellen](../PRICE-SOURCES.md) · [Ingame-Test](../RELEASE-ABNAHME.de.md).

Die folgenden Abschnitte dokumentieren die bewährte Bedienung aus den vorherigen Versionen. Für neue DE-/Bild-/Release-Details gelten die obigen aktuellen Dokumente; eigene Tabellen sind keine Voraussetzung mehr.

# Current scanner note · Alpha 2.1

For the immediate AH test use [this short checklist](../ALPHA21-ABNAHME.de.md). The Prices page now offers Automatic (browse preferred), Browse and Replication. Browse quotes are minimum unit prices by native key, not measured medians. Current state and last actual failure are separate; local waiting time has a live countdown. Optional Auctionator prices come from its existing public API with known whole-day or unknown age. All previous farming/widget controls below remain intact. Historical Alpha-2 scanner descriptions are superseded by the [hotfix explanation](../ALPHA21-HOTFIX.md).

# Alpha 2 handbook / Benutzerhandbuch

The existing session/economic model remains. Alpha 1 was observed by Dennis on build 71346; Alpha-2 UI/controls/durability were partially observed, with an own replication timeout. Alpha 2.1 needs its new AH test. **GRÜN** in reports always states its test scope, not a blanket client guarantee.

## Everyday workflow / Normaler Ablauf

Open `/jof`, press **New run / Neuer Lauf**, choose a type, target and end behaviour, then Start. The dialog offers free farming, time presets 10/15/20/30/45/60/90/120 minutes plus custom duration, looted-gold goal, estimated-net goal, item quantity by link/ID, or manually confirmed instance runs. Click the goal-type button to cycle through types. Gold input is in gold, time input in minutes; quantity is a count. Decimal comma and point are accepted. Item goals identify a numeric item ID; prior stock is not progress. All economic variants of that item ID count toward its quantity goal.

`Neuer Lauf` fragt auch nach Speichern/Verwerfen des vorherigen Laufs. Eine ausdrückliche Speicherentscheidung bewahrt den Bericht auch bei deaktivierter automatischer Historie. Kein versehentliches Verwerfen durch einen gewöhnlichen Klick auf Reset. Expertenbefehle `/jof start` und `/jof reset` bleiben verfügbar und starten einen freien Lauf entsprechend den dokumentierten Resetregeln.

The main window shows Pause/Finish/More while running, Resume/Finish/More while paused, and Save/Export/New run after finishing. More preserves Save/Export/New-run access during an active run. Closing either window never stops recording. Widget X hides only the widget; right-click the coin minimap button to show it again or open Settings. Drag the minimap button around the minimap; angle is saved. The widget can hide behind the main window by default.

Optische Änderungen wie Sprache, Größe und Transparenz pausieren nicht. Änderungen messender Module können pausieren, um gemischte Datenabdeckung zu vermeiden. Kontrolliere danach den sichtbaren Status. Die Aufzeichnung läuft bei geschlossenem Hauptfenster weiter. Historie-Ansichten ändern nicht den aktiven Lauf; „Zurück“ über die Übersicht kehrt zum aktuellen Bericht zurück.

## Equipment durability / Ausrüstungshaltbarkeit

Settings → Widget / Einstellungen → Widget provides three independent rows: **Main hand / Haupthand** (slot 16, one- or two-handed weapon), **Off hand / Nebenhand / Schild** (slot 17, shield or second weapon) and **Overall / Gesamtausrüstung** (average and minimum). All three default to on, also in the minimal widget and without an active run. General widget visibility rules still apply. The optional bar switch adds one bar below each enabled row; the overall bar and colour use the minimum. Bar and warnings default to off.

The average is the arithmetic mean of the individual readable current/max percentages: **every equipped item with durability has equal weight**. Empty slots and non-durable items are excluded; a broken item contributes 0%. The minimum and each hand remain visible separately so a healthy average cannot conceal a broken weapon. Hover any durability row to see all equipped pieces including weapon/shield, with percentages and current/max points. Empty hands say Empty / Leer, non-durable held objects say No durability / Keine Haltbarkeit. Unknown data never becomes 0 or 100; partial aggregate values carry `*`. Non-integer values display one decimal; very small positive values stay distinct from broken zero.

| Default colour / Standardfarbe | Whole percentages / ganze Prozentwerte | Exact comparison / genauer Vergleich |
|---|---|---|
| Green / Grün | 51–100% | >50% |
| Yellow / Gelb | 26–50% | >25% and ≤50% |
| Orange | 10–25% | ≥10% and ≤25% |
| Red / Rot | 1–9% | >0% and <10% |
| Red, broken / Rot, beschädigt | 0% | Exactly zero; explicit Broken! / Beschädigt! text |

Die drei Grenzen lassen sich als ganze Prozentwerte ändern: **Grün oberhalb von**, **Orange bis einschließlich**, **Rot unterhalb von**. Es gilt: 1 ≤ Rotgrenze ≤ Orangegrenze < Grüngrenze ≤ 100. Ungültige Eingaben oder Importe werden verworfen. Null bleibt unabhängig von der Konfiguration beschädigt. Die Standardgrenzen sind 50 / 25 / 10. Einstellungen, Importe und Profilwechsel für diese Anzeigen/Warnungen pausieren den Lauf nicht.

**Haltbarkeitswarnungen aktivieren** is the master switch. Local chat, small noninteractive screen text and sound are independent channels; only chat defaults to selected. Enabling sound permits the short UI sound in combat too. There are no modal popups, no main-window opening and no user-input interruption. Default warnings cover entry into yellow, orange, red and broken stages. Each piece rearms when a readable improvement or replacement is observed; an unknown sample never counts as repaired. Simultaneous affected pieces are combined, and notifications are **at least 15 seconds apart**. A worse stage arriving during the cooldown is deferred and checked against the cache before delivery. Repaired/removed items and disabled warnings cancel obsolete notifications. The zero-durability row itself updates immediately even during the cooldown.

Bei einem Waffen-/Schildwechsel aktualisiert `PLAYER_EQUIPMENT_CHANGED` sofort die Anzeige. Der aktive Lauf erhält einen Eintrag mit Slot, vorherigem/neuem Gegenstand, zuletzt lesbarer Haltbarkeit, Kalenderzeit mit Sekunden, aktiver Laufzeit und Status. Auch während einer Pause und bei ausgeschalteten Anzeigen oder deaktiviertem Gear-Snapshot-Modul wird protokolliert. Der Wechsel setzt keine Zeit, Beute, Kampfstatistik oder Bilanz zurück und pausiert/stoppt keinen Lauf. Ein Zweihänder mit entfernter Nebenhand kann zwei Einträge erzeugen; doppelte Events ohne veränderten Link erzeugen keinen erfundenen Wechsel. Im Überblick öffnet **Ausrüstungswechsel anzeigen** das Protokoll; Text-, Markdown-, CSV- und JSON-Berichte sowie gespeicherte Historie enthalten es ebenfalls.

The change log retains at most 200 entries per run and flags truncation instead of growing indefinitely. Restricted/missing identities are marked as a possible observation gap, never serialized as secrets. A reload establishes a fresh observed baseline; changes made outside observation are not reconstructed as known events. Durability points before a swap are the last readable sample, not a retroactive read of the removed item. Identical item links cannot prove distinct physical copies.

`Modules/Durability.lua` keeps a transient event cache. Initialisation, `UPDATE_INVENTORY_DURABILITY`, equipment changes and world entry read `GetInventoryItemDurability`. The widget ticker only renders cached values. A dormant equipment listener does no reads when all views/warnings are off and no run is active. Deferred warning timers also use the cache and never poll equipment. No automatic equip or repair action exists. Dennis confirmed API presence; actual events, UI/sound and layout still need a live client test.

The visible name remains **Just One Farm**. Technical folder/repository/SavedVariables/slash/release names and schema 2 are unchanged; no rename migration occurs.

## Goals and safe ending / Ziele und sicherer Abschluss

Progress shows current/target/remaining/percent. Item progress is new farm receipts, not current held quantity: selling an earned item does not undo progress. Raw goal includes only looted coin entries; an AH estimate is not raw gold. Net goal is explicitly estimated and flags missing repair/price coverage.

Time warnings use only thresholds shorter than the full run, and quantity/gold warnings can fire at 75/90/100%. Notification channels are separately configurable: local chat, small noninteractive screen line, optional sound and widget colour. No main window or modal confirmation is automatically opened in combat. Sound in combat is separately opt-in.

Die Abschlussmodi „nur benachrichtigen“ und „manuell beenden“ zeichnen weiter auf. „Nach Kampf/Loot beenden“ beziehungsweise „beenden und speichern“ markieren zunächst den Abschluss als ausstehend und erfassen weiter. **Weil das Spiel nicht beweist, ob alle Leichen geplündert sind, musst du außerhalb des Kampfes „Loot vollständig“ bestätigen.** Der reine Beenden-Modus kann ungespeichert bleiben; die Speichern-Variante legt die Historie an. Du kannst weiterhin ausdrücklich speichern. Überlaufzeit nach Zielerreichung steht im Bericht. Eine offene DE-Erfassung oder ein offenes Lootfenster blockiert die Loot-fertig-Bestätigung.

No ordinary enemy-count goal is enabled. Instance-run goal uses your explicit completed-run button; it never resets an instance. Multiple simultaneous ANY/ALL goals are not implemented in this build. Recent goal configurations are retained locally (latest five); the dialog reuses the most recent configuration, not a separate recent-goal picker.

## Economics / Wirtschaft

Simple view: duration/combat time, looted coins, held loot value, repairs, other costs, expected net/hour. Detailed view retains realized sales, vendor/AH split, fees, gross, realized cash balance, gaps and stock outflows. Repairs appear before net. **Not assigned** is distinct from a confirmed zero repair share.

Own loot messages remain valid even after AutoLoot closed the window. Only official localized self templates are recognized; crafting, mail, bank, vendor, trade and AH contexts remain excluded. Invalid quantities are diagnosed rather than silently made zero. Loot rows display new receipts; held/external counts and price provenance are available in details/tooltips. Transfers never independently become loot. Unassigned negative stock movements are conservatively quarantined.

## Alpha 3 · Über, Preisquellen und lokale Entzauberungsreferenzen

`/jof about` zeigt die neue Entwicklerkarte. Linkzeilen öffnen eine markierte vollständige URL; mit Strg+C kopieren. Das Addon öffnet keinen Browser und baut keine Verbindung zur Website auf.

In **Preise** oder **Einstellungen → Preise** lässt sich die Quelle umschalten: automatisch, Auctioneer bevorzugen, interne Daten bevorzugen, nur eigene Scans/manuelle Preise, eigene Reihenfolge. Alte Reihenfolgen bleiben unter „Eigene Quellenreihenfolge“ erhalten. „Erkannt“ bedeutet nur API-Präsenz. Die letzte Item-Abfrage und der Itemtooltip nennen die tatsächlich verwendete Quelle. [Alle Fallbacks](../PRICE-SOURCES.md).

In **Entzauberung** bleiben eigene bestätigte Ergebnisse die erste Quelle. Lokale Referenztabellen werden über das mehrzeilige Importfenster übernommen und erst nach ausdrücklichem Aktivieren verwendet. Exakte Itemvariante, aktueller Build, Quellenangabe und begrenzte gültige Ausgänge sind erforderlich. Es ist kein fertiger bestätigter Forever-Datensatz enthalten. [Format und Grenzen](../DISENCHANT-DATA.md).

Die Entzauberungsalternative enthält nur vorhandene Farmitems mit vollständigem, beim ersten Erhalt außerhalb des Kampfes gespeichertem Schätzwert. Sie ist **nicht im Netto addiert**. Ein bestätigtes Entzaubern ersetzt das Quellitem durch tatsächliche Materialien. Fehlende Daten fallen in der normalen Farmbilanz weiter auf AH-/Händlerwerte oder unbekannt zurück.

Neue Installationen haben lokale Chat- und Versionshinweise beim Login ausgeschaltet. Bestehende Benachrichtigungseinstellungen bleiben erhalten. Öffentliche Berichte werden nie automatisch versandt.

## Price UI / Preise

In Settings → Prices or the Prices tab, choose detected/default region and explicitly select the ruleset once, then confirm. The addon does not infer a hidden realm/layer identity. Keep separate market labels for separate economies. Existing configured labels are preserved. The optional explicit market-label field supports separate faction/auction-house labels where applicable; automatic house/unified-market detection is not claimed. Never confirm the same label for distinct economies. Provider priority can move up/down in Settings. Manual > own > Auctionator > TSM > Auctioneer is the initial order; vendor estimate remains the fallback. Native APIs/optional addons may be missing without being bugs.

Enable Own scanner, open AH and press Scan. The small AH button opens the scanner panel. Automatic scan-method selection prefers the supported native browse path; replication remains selectable. Browse collects minimum prices and quantities per native auction key, requesting further pages only as part of your explicitly initiated scan. It does not invent medians from summary minima. Replication uses its own request and offer statistics. Empty intermediate responses wait; bounded item-data retries and chunked processing preserve responsiveness. Cancellation, timeout, unsupported API, market change or incomplete data keep the previous valid snapshot. A successful timestamp requires usable completed data. Method-specific local gates and server restrictions remain in effect; see the Alpha-2.1 scan-method documentation. No failed scan starts another method or automatic retry.

Der Scanner zeigt Warte-/Verarbeitungszustand, Dauer, empfangene/bewertete Angebote, Varianten, offene/übersprungene Zeilen und Gründe. Ein erfolgreicher Replikationssnapshot beweist nicht automatisch vollständige Commodity-/Marktabdeckung; das ist im Client zu prüfen. Preisstatistik: niedrigstes Angebot, Median pro Angebot oder robuster getrimmter Durchschnitt. Keine Preis- oder Verkaufswahrscheinlichkeitsgarantie.

Canonical item keys remove only instance identity/link-level/spec display fields and trailing zero padding. Suffix/enchant/gem/bonus fields stay distinct. Old-price aliases are read without rewriting stored data; conflicting aliases remain unknown. Third-party providers can return approximate base-item values or unknown age. Historical prices are not silently changed. Revalue copy is explicit; it keeps original ID and revaluation timestamp.

## Disenchanting / Entzauberung

Open Disenchant, focus the item field and Shift-click/paste a link or drop an item. A numeric ID is a fallback when it identifies a matching in-bag variant. Prepare observation, disenchant exactly that one item **yourself**, receive all materials and confirm within 120 seconds. You do not need a slash command. Shift-link hook/drop behaviour requires real-client verification.

Ein erfolgreicher lesbarer Spielerzauber 13262, genau ein fehlendes Quellitem und Materialbeute werden geprüft. Vor dem Cast eintreffende vorgemerkte Materialmeldungen werden bis zur Bestätigung gepuffert. Keine weiteren Items während derselben Erfassung plündern/handeln/entzaubern: die Zuordnung ist assistiert und manuell bestätigt, keine sichere automatische Target-Erkennung. Abbrechen lässt erhaltene Materialien ausgeschlossen. Vorgefundene identische alte/Farmitems verwenden die bisherige Farm-first-Buchungskonvention, keine Behauptung über physische Herkunft.

Farm input stock is removed and actual materials replace it. Pre-existing input materials stay outside farm gain and item-goal progress. Optional local statistics retain complete outcomes, sample count, quantity ranges, observed frequencies and Wilson 95% intervals per client build. Missing material prices make expected value incomplete. No authoritative or historical third-party DE table is redistributed. Tooltips show unknown when evidence is absent.

## Repairs / Reparaturen

After your own repair, a proposal may appear when the observed repair request, quote change and personal wallet change match; guild requests remain separately labelled. It is not automatically charged to a run. Open Assign repair share, select a current/archived run and either select a matching proposal or enter a manual copper amount. Confirm explicitly. One proposal can be assigned only once. There is no automatic apportionment of several runs. Clear a selected proposal through Manual before entering a different manual amount. A confirmed zero must be deliberately entered; an untouched field is not zero evidence.

Repair assignments clear an outstanding estimate so it is not counted twice. Guild-funded repair cost does not reduce personal net. Proposals can be absent if APIs or ordering differ; manual entry remains available. Do not book the same repair again manually. Durability is evidence, not an asserted gold-per-point formula.

## Commands retained / Expertenbefehle

Use full Shift-clicked links. Except goal-dialog gold/minute inputs, money commands use **whole copper** (1g=10,000; 1s=100).

| Command | Meaning / Bedeutung |
|---|---|
| `/jof start`, `pause`, `resume`, `stop`, `save`, `reset` | Existing run controls; reset autosaves unless explicitly discarded / Laufsteuerung |
| `/jof reset discard` | Explicitly discard prior active run / bewusst verwerfen |
| `/jof sale ITEMLINK COUNT TOTAL_COPPER` | Confirm a farm-stock sale; removes stock and adds proceeds |
| `/jof return ITEMLINK COUNT` | Restore quarantined farm stock after confirmed transfer |
| `/jof repair COPPER`, `/jof guildrepair COPPER` | Add personal or guild share to current run; UI can choose an archived run |
| `/jof estimate COPPER` | Set manual repair estimate |
| `/jof consume COPPER` | Assign confirmed pre-existing/external consumable cost; module enabled |
| `/jof use ITEMLINK COUNT` | Confirm farm-loot consumption without double expense |
| `/jof cost COPPER` | Other explicitly assigned cash expense |
| `/jof price ITEMLINK COPPER` | Manual unit price for future receipts |
| `/jof fee BASIS_POINTS` | Fee for new runs; 500=5%; default 0 |
| `/jof market EU-Normal-PvE` | Manual market fallback; use UI normally |
| `/jof providers manual,own,auctionator,tsm,auctioneer` | Ordered source list |
| `/jof method median` | `median`, `lowest`, `robust` |
| `/jof filter quality 2`, `/jof filter source lootSource` | Minimum quality / source; `all` clears |
| `/jof profile save NAME`, `/jof profile load NAME` | Named settings copies; existing history untouched |
| `/jof retention COUNT DAYS` | Current-character retention, hard max 500 runs |
| `/jof basis ITEMLINK COPPER` | Total cost basis for carried/equipped holdings |
| `/jof disenchant ITEMLINK`, `confirm`, `cancel` | Expert fallback for DE capture |
| `/jof export markdown`, `text`, `csv`, `json` | Copyable reports; JSON full object-keyed data, CSV compact |
| `/jof anonymous on` / `off` | Omit character name/notes from exported run |
| `/jof diagnostics` | Full copyable report; no names or raw error text |

Never double-book the same purchase/consumption/other cost. Explicit manual transactions are additive user confirmations. AH cut is an estimate; listing deposits, sale likelihood and actual sales outside confirmed disposition remain unknown. See ECONOMICS.md.

## History, comparison and settings / Historie, Vergleich, Einstellungen

History sorts newest first, with alternate duration/net/rate order. Rows include date/start, duration, zone, character, level, goal and data status. Open/export/revalue-copy/delete and native multi-selection checkboxes remain; Delete requires a second click within five seconds. Two-run comparison includes time, combat, raw/loot/net/costs, available native values, goals and differences. RNG, different enemies, prices and incomplete coverage matter; one pair is not proof of causal equipment superiority.

Settings categories: General, Farming, Notifications, Widget, Prices, Tooltips, Modules, Data/privacy. Profiles retain account/character settings and the six presets with enabled-module descriptions. Settings export/import is available in UI; JOF2 includes valid positions/provider order and escaped text. JOF1 remains accepted. Imports are atomic and never execute Lua. Character-data deletion removes current-character history/holdings after a two-click confirmation; shared settings/prices and the active run stay. Full data removal still requires deleting SavedVariables while the game is closed.

The holdings module still captures only carried/equipped items and retains current/prior snapshots with manual cost basis. Bank and guild bank are not read. No automatic movement or trading. Hard crash persistence is not guaranteed; Save updates in-memory history and the game normally flushes at logout or `/reload`. Early beta bug reports do not establish today's client behaviour. Test both reload and cold start.
