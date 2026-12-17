# Entzauberungsdaten: Herkunft, Lizenz und Grenzen

Geprüft am **17. Dezember 2026**. Die Datensuche und Quellprüfung erfolgte während der Entwicklung; das ausgelieferte Addon enthält keinen Downloader.

## Mitgelieferte Daten

Quelle: [APGM82/DisenchantForever](https://github.com/APGM82/DisenchantForever), Revision **97276233877110f4c6022e8ff9fb8b5e2efc0d1f**. Das Projekt steht unter **MIT**, Copyright (c) 2026 APGM82. Der unveränderte vollständige Lizenztext wird als `JustOneFarm/Licenses/DisenchantForever-MIT.txt` mitgeliefert. Angepasste Dateien sind im Header gekennzeichnet.

Übernommen/adaptiert: `DisenchantForever/Materials.lua`, `NoDisenchant.lua`, `OwnLoot.lua`. Die lokale Tabelle nach Qualität, Gegenstandsklasse und Itemlevel steckt in `Data/Disenchant.lua`; bekannte Nicht-Entzauberbar- und Sonderloot-IDs in `Data/DisenchantExceptions.lua`.

Das Ursprungsprojekt unterscheidet Forever-Client-Levelbänder aus **1.60.1.70425** und Ausnahmelisten aus **1.60.1.71309** von serverseitigen Beutewahrscheinlichkeiten. Letztere sind Classic-1.12-Referenzen (vom Autor aus vmangos und gegen cmangos verglichen), keine extrahierte aktuelle Forever-Server-Dropverteilung. Der Code und die Datenzusammenstellung werden aus dem MIT-Projekt adaptiert; GPL-SQL-/Addondateien werden nicht gebündelt. Die abweichenden Referenzen bei hohen Itemleveln und Nexus-Chancen bleiben als Schätzgrundlage dokumentiert, nicht als gemessene Wahrheit.

Die Einordnung als **Classic-Referenz und Schätzung für Forever** steht im Entzauberungstab und in dieser Dokumentation; im Itemtooltip werden diese Hinweise nicht angezeigt. Es werden weder empirisches n noch Konfidenzintervalle für diese Referenzgewichte erfunden. Bei Mengenbereichen verwendet die wirtschaftliche Schätzung die Bereichsmitte; die genaue Mengenverteilung ist nicht bestätigt.

## Forever-Abweichung und unbekannte Bereiche

[Öffentlicher Erstbericht #351](https://github.com/ClassicWoWCommunity/forever-bugs/issues/351), weiterhin offen bei Prüfung: grüne Waffen mit Itemlevel 21–30 ergaben in protokollierten Stichproben Große Magieessenz statt Astralessenz. Just One Farm ersetzt in diesen zwei Referenzbändern die Essenz-ID durch 10939. Die Referenzgewichte werden nicht als neue gemessene Forever-Wahrscheinlichkeiten ausgegeben. Die restliche Verteilung bleibt eine ausdrücklich markierte Schätzung; der Bericht beweist keine vollständige aktuelle Tabelle.

Das vom Ursprungsprojekt ausdrücklich unbestätigte Rare-Band **Itemlevel 5–15** wird nicht als scheinbare 100%-Vorhersage mitgeliefert. Für diese Gegenstände bleibt das Ergebnis unbekannt. Bekannte Sonderloot-Items bekommen ebenfalls keine reguläre Classic-Materialverteilung. Normale Nicht-Entzauberbar-IDs, darunter entsprechende hergestellte Zauberstäbe und PvP-Belohnungen, werden ausgeschlossen. Neue nicht gelistete Forever-Items können von der Referenz abweichen; bestätigte eigene gleiche-Build-Beobachtungen haben Vorrang.

## Weitere geprüfte Quellen

- **Enchantrix/Auctioneer:** etabliertes Verhalten und öffentliche lesende Preisschnittstellen untersucht; GPL-Quellcode und komplette Enchantrix-Daten werden nicht in dieses MIT-Addon kopiert.
- **BreakBB/DisenchantBuddy:** aktuelle Dateien enthalten Forever-Anpassungen, Lizenz **GPL-3.0** (`LICENSE.md`). Dient zur Recherche, wird nicht als Modul/Datenkopie gebündelt.
- **Vystery/CraftShuffle:** All Rights Reserved. Kein Code und keine Tabellenkopie übernommen.

Die auslaufenden Alpha-Dokumente im Quellpaket sind historische Entwicklungsnotizen. Für Version 1.0.0 gelten diese Quellen und die aktuelle Test-/Release-Dokumentation.
