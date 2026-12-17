# Alpha 3 · sauberer Entwicklungs- und Releasekandidat

Stand: **1.0.0-alpha.3 · 17. Dezember 2026 · Interface 16001 · Schema 2**. Fortsetzung der gespeicherten Alpha 2.1, kein Neubeginn. Lokaler Branch `main`; keine Veröffentlichung oder Remote-Änderung.

## Umgesetzt

- Native persönliche Über-Karte mit neuem illustriertem Portrait nach Dennis' Fotos/Referenz. Kappe, Vollbart, bodenständiger Stil und dezenter Horde-Bezug. Website, GitHub und YouTube als echte native Linkzeilen mit vollständiger markierter URL zum Kopieren. Projektname, Claim, Entwickler, Ingame-Info und lesbare Privacy-Karte vollständig integriert. Keine privaten Originalfotos in den ZIPs.
- Optionale Auctioneer-/Auctionator-/TSM-Daten werden ohne eigenen Scan gelesen. Klare automatische, Auctioneer-/interne, manuelle und benutzerdefinierte Modi. Diagnose trennt API-Präsenz, Itemdaten und letzte verwendete Quelle. Unbekanntes Datenalter wird nicht als frisch ausgegeben. Vorhandene alte Reihenfolgen/Profile bleiben erhalten.
- Lokale gewichtete Entzauberungsreferenzen: begrenzter deklarativer Import/Export, exakte Itemvariante, Build- und Quellenangabe, ausdrückliche Aktivierung. Eigene bestätigte gleiche-Build-Beobachtungen haben Vorrang. Unbekannte oder alte Builds bleiben gespeichert, werden aber nicht zu aktuellen Daten umgedeutet.
- Entzauberbarkeit wird als bestätigt, Referenz, möglicher Ausrüstungskandidat oder unbekannt gekennzeichnet. Keine vermeintlich sichere Regel aus Itemlevel oder Namen. Materialpreise ergeben einen vollständigen oder unvollständigen Erwartungswert. Fehlende Daten behalten die normale Händler-/AH-Bewertung.
- Vollständige Schätzungen beim ersten Beuteerhalt außerhalb des Kampfes als eigene Alternative eingefroren; Übersicht, Berichte und JSON enthalten sie. Sie wird nie auf Netto aufgeschlagen. Tatsächliche bestätigte Materialausgänge ersetzen den Bestand des Quellenitems.
- Native Karten, sichtbare Hilfen, stärkere Überschriften, Checkbox-Umbruch und Abstände für Über, Preise, Entzauberung und Diagnose. Gepoolte Frames, kein Portrait-Update-Ticker und keine neue Hintergrundabfrage.
- Frische Installationen ohne lokale Ziel-Chat-/Login-Meldungen. Bestehende Nutzerentscheidungen bleiben erhalten. Keine öffentlichen Nachrichten oder automatischen Chatberichte.
- TOC-Version, Notizen, Installationspaket mit WoW-tauglicher 512er TGA, DE/EN-Readmes und kurze GitHub-/CurseForge-Texte vorbereitet. Technische Kennungen und Schema bleiben unverändert.

## Dateiliste

Die vollständige Liste aller neuen/geänderten Dateien liegt in [CHANGED-FILES.txt](CHANGED-FILES.txt). Wesentliche Gruppen:

| Bereich | Dateien |
| --- | --- |
| Neue Module | `JustOneFarm/UI/About.lua`, `JustOneFarm/Modules/DisenchantData.lua` |
| Portrait | `JustOneFarm/Assets/DeveloperPortrait.tga`, `JustOneFarm/Assets/ASSET-NOTICE.txt`, `assets-source/DeveloperPortrait.png`, `assets-source/PORTRAIT.md` |
| UI und Preise | `UI/Main.lua`, `UI/Tooltip.lua`, `Modules/Prices.lua`, `Localization/Locale.lua` unter `JustOneFarm/` |
| Daten/Buchhaltung | `Core/Bootstrap.lua`, `Core/Database.lua`, `Core/Init.lua`, `Core/Model.lua`, `Modules/Loot.lua`, `Modules/Disenchant.lua`, `Modules/Export.lua`, `JustOneFarm.toc` unter `JustOneFarm/` |
| Tests/Paket | `tests/alpha3_cases.lua`, angepasste bestehende Fixtures/Ladung, vier vollständige Testausgaben; `tools/check_static.py`, `tools/check_install.py`, `tools/package.py`, `tools/build_report.py` |
| Produkttexte | `README.md`, `README.de.md`, `CHANGELOG.md`, `docs/CURSEFORGE.de.md`, `docs/CURSEFORGE.en.md`, `docs/RELEASE-NOTES.de.md`, `docs/RELEASE-NOTES.en.md` |
| Fach-/Abnahmedokumente | `docs/PRICE-SOURCES.md`, `docs/DISENCHANT-DATA.md`, `docs/ALPHA3-ABNAHME.de.md`, `docs/STATUS.md`, `docs/TEST-REPORT.md`, `docs/USER-GUIDE.md`, Paket-/Dateiliste |

## Offene Punkte

Die neue native Darstellung, Portraittextur, Schriften/Skalierung und tatsächlich installierte Auctioneer-Version benötigen einen echten Forever-Test. WoW öffnet keine externen Webseiten über diese UI: die URL wird absichtlich vollständig zum Kopieren angeboten.

Eine unabhängig bestätigte, weitergebbare Forever-Entzauberungsverteilung liegt nicht vor. Daher keine ungeprüfte Vanilla-Tabelle und keine vollständige Standardbewertung aller grünen Items. Der lokale Datenweg ist implementiert und getestet; verifizierte Daten können später mit Quelle/Build ergänzt werden. Itemklasse/Qualität beweisen keine Ausnahmen oder Fertigkeitsanforderung. In Combat werden keine neuen Entzauberungssnapshots berechnet; fehlende Schätzungen erscheinen nicht als Null.

Der bisherige Browse-Scanner bleibt unverändert und benötigt weiterhin den echten AH-Test. Vollständigkeit nativer Kampfsegmente, genaue Proc-/Vermeidungsanalyse und Bank-/Gildenbankbewertung erhalten ihre dokumentierten Grenzen.

Nächster sinnvoller Schritt: [kurzer Ingame-Test](ALPHA3-ABNAHME.de.md), danach ein getaggter Alpha-Release mit den vorbereiteten Beschreibungstexten.
