# Alpha-2-Nachprüfung · 10.12.2026

Dennis liefert jetzt einen tatsächlichen Alpha-1-Test auf Build **71346**. Alpha 2 ist noch ungeprüft. Die nachstehende Konkurrenzmatrix bleibt Forschungsgrundlage; die wichtigen neuen Befunde sind:

- Der inspizierte [Auctioneer-Forever-Scanner](https://github.com/NoobyGains/Auctioneer-Forever/blob/main/Auctioneer/Modules/Scanner/Scanner.lua) verarbeitet Browse-/ItemKey-Daten und behandelt verzögert fehlende Iteminfos ausdrücklich. Dies belegt die Notwendigkeit asynchroner Verarbeitung, aber keinen speziellen Erfolg von ReplicateItems auf Dennis' Build. Kein Code wurde kopiert, kein zusätzlicher Ganzmarkt-Suchfallback behauptet.
- Die aktuellen [Blizzard-UI-AH-Signaturen](https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/AuctionHouseDocumentation.lua) enthalten weiterhin die geprüften Replikationsfunktionen und das Update-Event. Alpha-1-PRESENT ist nur Anwesenheit, kein Daten-/Erfolgstest. Nullantwort, fehlender Link, Timeout und Abbruch werden jetzt getrennt diagnostiziert.
- [C_SpellBook.FindBaseSpellByID](https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/SpellBookDocumentation.lua) liefert eine optionale Basis-ID. Nur diese erlaubt die neue Familienbündelung; gleiche Namen allein nicht. Der Primärquelltext war direkt abrufbar, die Webansicht zeitweise nicht.
- [ForeverDisenchanter](https://www.curseforge.com/wow/addons/foreverdisenchanter), Stand 19.11.2026, und [Disenchanting Profit Scanner](https://www.curseforge.com/wow/addons/de-profit-scanner), v1.1.7 vom 29.11.2026, existieren tatsächlich und führen Forever. Beide Listings nennen All Rights Reserved. Letzterer beschreibt eine teils abgeleitete Beobachtungstabelle mit Referenzbuild 70755 und Testbuild 70938, nicht vollständig unabhängig bestätigt für 71346.
- [BootyBayBroker](https://bootybaybroker.com/forever/crafting/disenchant?material=11082&region=us) unterscheidet dokumentierte, beobachtete, Community- und abgeleitete DE-Ergebnisse. [Die Bedingungen](https://bootybaybroker.com/terms) liefern keine allgemeine passende Weiterverteilungsfreigabe. Daten wurden nicht übernommen oder als neue unabhängige Messung dargestellt. Dieses Ergebnis schränkt den aktuellen Lieferumfang ein, nicht die grundsätzliche Existenz von Forever-Daten.
- [Blizzards Addon-Richtlinie](https://eu.forums.blizzard.com/en/wow/t/wow-user-interface-add-on-development-policy/1642/1) wurde erneut geöffnet: freie/lesbare Addons, keine Ingame-Werbung/Spendenaufforderungen, keine negativen Auswirkungen. Projekt bleibt privat, ohne Gameplay-Automation und ohne externe Infrastruktur.

Die wesentlichen Alpha-2-Codepfade sind durch gezielte Mocks geprüft, nicht durch eigene native Tests. Details zu Lizenz/Datenquelle/Unsicherheit stehen in DISENCHANT-DATA.md und POLICY.md.

---

# Konkurrenz- und Quellenprüfung

Stand: **10. Dezember 2026, Europe/Berlin**. Recherche über CurseForge, Wago Addons, WoWInterface, GitHub, Blizzard-Foren und Reddit. Veröffentlichungsdaten sind beobachtete Dateilisten bzw. Projektangaben, keine eigenen Funktionstests. Öffentliche Kataloge können veraltete Übersichtsangaben zeigen; bei Konflikten ist die neuere einzelne Datei aufgeführt.

## Konkurrenzmatrix

| Projekt | Beleg / Lizenz | Forever-Angabe, beobachtete Aktualität | Überschneidung und verbleibende Abgrenzung |
|---|---|---|---|
| Forever Loot Tracker | [Projekt](https://www.curseforge.com/wow/addons/forever-loot-tracker), MIT | 1.60.1; v1.0.2 vom 17.11.2026 | Loot, Geldbewegungen, Sitzungen, Exporte und Herkunftsschätzungen. Belegt keine gemeinsame gearbezogene Kampf-/DE-Farmbilanz. |
| AoE Farming Tracker | [Projekt](https://www.curseforge.com/wow/addons/aoe-farming-tracker), MIT | Forever 16001 laut Autor; 1.0.1 vom 08.12.2026 | Pull-Coaching, Pullgröße, Gold/EP pro Stunde, native Kampfdaten. Sehr nahe an der Effizienzfrage; kein bestätigter vollständiger Ersatz des Masterauftrags. |
| Yield | [Projekt](https://www.curseforge.com/wow/addons/yield), MIT | Forever 1.60.1; Dateien bis 0.8.6 vom 07.12.2026 | Reifer Farmtracker mit Zonen-, Loot-, Gegner-/Sammelstatistik und Auctionator. Kein belegter vollständiger DE-/Reparatur-/Ausrüstungswirkungsbericht. |
| LootAppraiser | [Original](https://www.curseforge.com/wow/addons/lootappraiser), [Reloaded](https://www.curseforge.com/wow/addons/lootappraiser-reloaded/license), CC BY 4.0 für Reloaded | Original-Listing nennt ältere Retail-Datei; Reloaded führt Forever | AH-basierte Beutebewertung. Original und Reloaded nicht verwechseln; eigene Clientkompatibilität ungeprüft. |
| FarmLog | [Projekt](https://www.curseforge.com/wow/addons/farmlog), MIT | 1.26 vom 26.10.2026; Listing ohne Forever-Flavor | Loot-/Kill-/Instanzjournal. Legacy-Kampferfassung ist kein Nachweis für Forever. |
| FarmLogger | [Projekt](https://www.curseforge.com/wow/addons/farmlogger), MIT | v0.3.0-forever vom 30.11.2026 | Timer, Rohgold, Lootwert, Zonen und Auctionator. Historie nutzt laut Beschreibung aktuelle Preise; JustOneFarm hält eigene Preisstände fest. |
| Accountant Classic | [Projekt](https://www.curseforge.com/wow/addons/accountant-classic), GPLv2 | Autor nennt Forever; v2.31.01 vom 02.12.2026 | Umfangreiche Einnahmen-/Ausgaben- und Langzeitbuchhaltung. Starker Vergleich für den Finanzteil, kein vollständiger Kampf-/DE-Farmbericht. |
| Auctionator | [Projekt](https://www.curseforge.com/wow/addons/auctionator), All Rights Reserved laut Listing | Forever 1.60.1; 359 vom 07.12.2026 | AH-Preise und Handel. Optionaler externer Preisprovider; keine Pflichtabhängigkeit und kein übernommener Code. |
| Auctioneer (Forever) | [Dateien](https://www.curseforge.com/wow/addons/auctioneer-forever/files/all), [GPLv2](https://www.curseforge.com/wow/addons/auctioneer-forever/license) | 4.0.16 vom 08.12.2026; ältere Übersichtsseiten nennen noch 4.0.0 | AH-Scans/Marktstatistik und Suite. Moderne Fork-APIs unterscheiden sich vom alten AucAdvanced. |
| Auctioneer Advanced Revisited FOREVER | [WoWInterface](https://www.wowinterface.com/downloads/info27307-AuctioneerAdvancedRevisited_FOREVER.html), [Autor auf Reddit](https://www.reddit.com/r/wowforever/comments/1xuq6vl/auctioneer_advance_revisited_forever/) | Konkreter Forever-Port belegt; exakte aktuelle Dateiversion hier nicht belastbar fixiert | Weitere Fork-Variante; Lizenz und Schnittstellen vor Codeübernahme einzeln prüfen. Keine Dateien übernommen. |
| TradeSkillMaster | [Projektdatei](https://www.curseforge.com/wow/addons/tradeskill-master/files/9968615), All Rights Reserved | Forever-Dateien bis v4.15.12 vom 04.12.2026 | Preise, Handel, Herstellung und Accounting. Nur öffentliche Addon-API angebunden; kein Zugriff auf interne Datenbanken. |
| Enchantrix | [Forever-Suite](https://github.com/NoobyGains/Auctioneer-Forever), GPLv2-Suite | Bestandteil eines Forever-Ports; eigenständige aktuelle Tabellenvalidierung nicht belegt | DE-Beratung ist keineswegs eine neue Idee. Daraus folgen keine bestätigten Forever-Dropchancen. Keine Tabellen kopiert. |
| Journalator | [Projekt](https://www.curseforge.com/wow/addons/journalator), MIT | Forever-Flavor; aktualisiert 07.12.2026 | Umfangreiche Handels-/Loot-/Post-/Questprotokolle und Export. Deckt erhebliche Teile der Buchhaltung bereits ab. |
| Details! | [Projekt](https://www.curseforge.com/wow/addons/details), All Rights Reserved laut Listing | Forever-Datei vom 08.12.2026 in Alpha-2-Nachprüfung | Umfassende Kampfanalyse. Spell-Verteilungen sind kein exklusives JustOneFarm-Merkmal. |
| ForeverMeter | [Wago](https://addons.wago.io/addons/forever-details-meter-threat-damage-healing-and-more), [GitHub](https://github.com/dldvlpr-addons-wow/threatMeter) | Forever; 1.18.2 vom 23.11.2026 | Native Meterwerte, Aufschlüsselung und Vergleiche. Autor nennt GPLv3+, CurseForge-Metadaten teils All Rights Reserved: Lizenzkonflikt im Listing vermerkt, nichts übernommen. |
| TomoDamageMeter | [Autor-Repository](https://github.com/tomoaniki93/TomoDamageMeter/) | Autor nennt Forever und Interface 16001 | Native Kampfsegmente, Pull-Vergleich, Run Recap. Ein kompletter Farm-Kampfbericht allein ist also ebenfalls keine exklusive Neuerung. Lizenz hier nicht weiter verifiziert. |
| Accounting | [Datei](https://www.curseforge.com/wow/addons/accounting/files/9733263) | v0.11.0-forever | Buchhaltung, Varianten, Inventar und Preise. Sehr relevant für den Depot- und Finanzteil; Lizenz hier nicht weiter verifiziert. |

## Ergebnis und Mehrwert

Für einen einfachen Timer mit Gold/Stunde sind vorhandene Projekte, besonders Yield und FarmLogger, bereits ernsthafte Alternativen. Eine Kombination aus Farmtracker, Accounting, nativem Meter und Enchantrix deckt große Teile der Vision ab. Es wäre falsch, jede Einzelidee als neu oder exklusiv auszugeben.

Im untersuchten Material wurde **kein gleichwertiger vollständiger Ersatz aller Anforderungen verifiziert**. Das ist keine universelle Markt- oder Exklusivitätsbehauptung. JustOneFarm verfolgt als Produktunterschied die gemeinsame, nachvollziehbare Warenumwandlung mit konservativen Ausschlüssen, eingefrorenen Preisständen, Farm-Kampfsegmenten und lokal erklärten DE-Ergebnissen in einem Bericht. Der Alphastand liefert davon einen begrenzten, testbaren Ausschnitt. Die besonders ambitionierte Proc-/Ausrüstungswirksamkeitsanalyse ist noch nicht verfügbar; sie ist kein ausgeliefertes Alleinstellungsmerkmal.

Die Entscheidung lautet deshalb: eine Alpha zum Prüfen der kombinierten Buchhaltung ist sinnvoll; eine fertige 1.0 oder die Behauptung, vorhandene etablierte Tools bereits vollständig zu ersetzen, wäre unberechtigt.

## Name und Repository

Exakte Web-/GitHub-Namenssuche nach JustOneFarm ergab keinen belastbaren gleichnamigen WoW-Treffer. Das ist keine Markenfreigabe. Der GitHub-Connector lieferte für `dennishilk/JustOneFarm` am Recherchetag 404; das belegt nur, dass kein zugängliches Repository gelesen werden konnte. Lokal wird ausschließlich `main` verwendet. Es wurde kein externes Repository erstellt, kein Commit gepusht und kein Release veröffentlicht.

## Technische Primärquellen

- [Forever-Client-generierte C_DamageMeter-Signaturen](https://github.com/Atraeau/WoW-Addons/blob/main/docs/api/Items-Inventory/C_DamageMeter.md): Build 70790, Interface 16001, Exportdatum 05.11.2026. Primärer Clientdump eines Autors, kein Beweis des neuesten heutigen Builds.
- [Blizzard UI source mirror: DamageMeterDocumentation](https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/DamageMeterDocumentation.lua), [Enums](https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/DamageMeterConstantsDocumentation.lua), [AuctionHouse](https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/AuctionHouseDocumentation.lua). Moderne Primärsignaturen; Retail-Zweig wird nicht als live getesteter Forever-Build ausgegeben.
- [WoWwrapped: eigene Forever-API-Beobachtungen](https://github.com/realworldbuilder/wowwrapped/blob/main/docs/addon-api.md): moderne API, eingeschränkter Combat Log, Secret Values, historische Beta-Persistenzmeldungen. Alte Bugberichte werden nicht als aktueller Fehler behauptet.
- [Auctioneer: dokumentierte Integrations-API](https://github.com/NoobyGains/Auctioneer-Forever/blob/main/Auctioneer/API.md): `Statistics`, ItemKey, benannte Stat-Objekte, `Best`.
- [TSM: öffentliche Addon-API](https://support.tradeskillmaster.com/en_US/api-documentation/what-is-the-tsm-addon-api-and-how-do-i-use-it). Die verlinkte API-Referenz war mit dem Webtool nicht abrufbar; Adapter muss im installierten TSM geprüft werden.
- [Auctionator API-Dokumentation eines Forks](https://github.com/JedborgWoW/Auctionator-3.3.5a/blob/main/Source/API/v1/README.md): Kandidatensignaturen, kein Beweis für identisches Verhalten in Forever 359. Der aktuelle offizielle Quellrepositorypfad war nicht erreichbar. Reine Runtime-Prüfung und Alpha-Kennzeichnung bleiben erforderlich.
- [Offizielle Blizzard-Addon-Richtlinie](https://eu.forums.blizzard.com/en/wow/t/wow-user-interface-add-on-development-policy/1642/1), am 10.12.2026 geöffnet.
- [Lua 5.1.5](https://www.lua.org/ftp/lua-5.1.5.tar.gz): offizieller Interpreter für zusätzliche Sprach-/Mocktests; SHA-256 `2640fc56a795f29d28ef15e13c34a47e223960b0240e8cb0a82d9b0738695333`.

Fremder Lua-Code, Datenbanken, Fonts, Logos oder Bildassets sind nicht im Release enthalten. Die Entwicklung verwendet eigene Implementierung und im Client vorhandene Ressourcenpfade. Heruntergeladene API-Quelldateien dienten nur der Recherche und sind aus den Auslieferungsarchiven ausgeschlossen.
