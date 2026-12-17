# Just One Farm

**Farm smarter, not harder.**

Der lokale Farmbegleiter für WoW Forever: Beute, Preise, Ausgaben und Kampf direkt im Spiel auswerten. Deutsch/Englisch, lokale SavedVariables, keine Telemetrie oder externen Netzwerkanfragen.

## Für deine nächste Farmrunde

| Bereich | Das steckt drin |
| --- | --- |
| **⏱ Farming** | Dauer, aktive Kampfzeit, Rohgold, vorhandene Beute, geschätztes Netto und Gold pro Stunde. Reparaturen, Verbrauch und weitere Ausgaben getrennt. |
| **💰 Loot & prices** | Händler- und AH-Werte, optionale lokale Preisaddons, eigene manuelle Scans und nachvollziehbare Preisquellen samt Alter. Kompakte Tooltips mit Münzsymbolen. |
| **✨ Entzauberung** | Mögliche Materialien, Wahrscheinlichkeiten und Mengen, geschätzter Entzauberungswert und Vergleich der Verwertungswege. Lokale Referenzdaten enthalten. |
| **⚔ Kampf** | Lesbare native Segmente für Schaden, Heilung, erlittenen Schaden und Absorption. Unterschiedliche Spell-IDs und gemeldete Ausrüstungs-/Verzauberungseffekte bleiben erkennbar. |
| **🛡 Haltbarkeit** | Gesamtdurchschnitt/-minimum, Haupthand und Nebenhand/Schild; getrennte Widgetschalter, eigene Warnschwellen und optionale lokale Hinweise. |
| **📊 Historie & Ziele** | Gespeicherte Läufe und Zweiervergleich; freie Runden sowie Zeit-, Rohgold-, Netto-, Item- und bestätigte Instanzziele. Berichte als Text, Markdown, CSV und JSON kopieren. |
| **⚙ Deine Oberfläche** | DE/EN, verschiebbare Fenster, Größe, Skalierung und Transparenz, Minimap-Münze, optionale Module, Profile, Tooltips und anpassbare Live-Widget-Zeilen. |

### Preise, die deine vorhandenen Daten nutzen

**Auctioneer und Auctionator sind optional.** Just One Farm liest deren unterstützte öffentliche, lokale Schnittstellen bei einer Preisabfrage und startet keine fremden Scanner. Auctioneer unterstützt das moderne `Statistics`/`Best`-Interface sowie den älteren Fallback `AucAdvanced.API.GetMarketValue`. Auctionator wird über die öffentliche v1-Itemlink-Preis-API gelesen, einschließlich Alter/Exaktheit, soweit verfügbar. Ein TSM-Adapter für `dbmarket` steht bei vorhandener öffentlicher Schnittstelle ebenfalls bereit.

Wähle **Automatisch**, **Auctioneer bevorzugen**, **Interne Daten bevorzugen**, **Nur eigene Scans/manuelle Preise** oder eine **Eigene Reihenfolge**. „Erkannt“ bedeutet API-Präsenz, keinen Preis für jedes Item. Die Diagnose trennt Erkennung, letzte tatsächliche Itemquelle und fehlende Daten. Unbekanntes Preisalter bleibt unbekannt.

Ein eigener AH-Scan startet erst nach deinem Klick oder `/jof scan`, bei geöffnetem Auktionshaus und bestätigtem Markt. Native Browse-Zusammenfassungen liefern Mindeststückpreise; die gesondert wählbare Replikation kann niedrigstes Angebot, Median oder robusten Durchschnitt verwenden. Fehlerhafte oder unvollständige Scans erhalten den letzten gültigen Snapshot. Historische Beutebewertungen werden nicht still nachträglich geändert.

Im normalen Itemtooltip stehen **Händlerwert**, **Auktionswert** und gegebenenfalls **mögliche Entzauberungsmaterialien**. Gold, Silber und Kupfer erscheinen mit Münzsymbolen. Weitere Mengen, Stapelwerte und Preisdiagnosen sind zuschaltbar. Hinweise zur Datenbasis und Schätzung stehen auf der Entzauberungsseite, damit der Itemtooltip aufgeräumt bleibt.

[Preisschnittstellen und Fallbacks](https://github.com/dennishilk/JustOneFarm/blob/main/docs/PRICE-SOURCES.md) · [Wirtschaftliche Berechnung](https://github.com/dennishilk/JustOneFarm/blob/main/docs/ECONOMICS.md)

### Entzauberung mit nachvollziehbarer Datenbasis

Die mitgelieferte MIT-lizenzierte Datenbank berücksichtigt unterstützte Qualität, Itemklasse und Itemlevel-Bänder sowie bekannte Forever-Ausnahmen. Mögliche Materialien erscheinen automatisch. Eigene bestätigte Beobachtungen desselben Builds haben Vorrang; Referenzimport und Ergebniserfassung bleiben optionale Expertenwerkzeuge.

**Classic-Referenzwahrscheinlichkeiten sind Schätzungen für Forever, keine garantierten Server-Dropchancen.** Erwartungswerte benötigen verwertbare Materialpreise; fehlende Ergebnisse/Preise bleiben unvollständig. Händler, Auktion und Entzauberung sind alternative Verwertungen und werden niemals als drei Einnahmen addiert. Manuell bestätigtes Entzaubern ersetzt das Quellitem durch die tatsächlich erhaltenen Materialien.

[Datenquellen und Lizenzen](https://github.com/dennishilk/JustOneFarm/blob/main/docs/DISENCHANT-SOURCES.md) · [Experten-Datenformat](https://github.com/dennishilk/JustOneFarm/blob/main/docs/DISENCHANT-DATA.md)

### Kampf und Haltbarkeit ohne Zahlenflut

Die Kampfauswertung nutzt zugängliche **native Metersegmente**. Aktualisierte Segmente ersetzen frühere Werte; unlesbare, zurückgesetzte, verdrängte oder unvollständige Segmente erhalten verständliche Abdeckungshinweise. Nativer Schaden, Heilung, erlittener Schaden, Absorption und gemeldete Proc-/Effektzeilen bleiben getrennt. Zaubervarianten werden nur bei bestätigter Basis-ID der nativen API zusammengefasst. Heilung ist der gemeldete Clientwert, keine Zusage vollständiger effektiver Selbstheilung oder Überheilungsanalyse. Genaue Vermeidung und vollständige Proc-/Talentursachen werden nicht hergeleitet.

Die Haltbarkeit liest `GetInventoryItemDurability`, vorwiegend über Haltbarkeits- und Ausrüstungsereignisse. Haupthand (Slot 16), Nebenhand/Schild (Slot 17) sowie Gesamtdurchschnitt/-minimum lassen sich unabhängig anzeigen. Der Durchschnitt gewichtet alle haltbaren Teile gleich; Warnungen und Gesamtbalken folgen dem schwächsten Teil. Leer, ohne Haltbarkeit, unbekannt und beschädigt bleiben unterscheidbar.

Standardfarben: **Grün >50 %**, **Gelb >25–50 %**, **Orange 10–25 %**, **Rot >0–<10 %** und ausdrücklich **beschädigt bei 0 %**. Grenzen, Balken, lokale Chat-, Sound- und kleine Bildschirmhinweise sind konfigurierbar. Warnungen werden gebündelt und haben mindestens 15 Sekunden Abstand; keine modalen Kampf-Popups. Manuelle Waffen-/Schildwechsel aktualisieren sofort und erscheinen mit Zeitstempel im Bericht, ohne den Lauf zurückzusetzen. Keine automatischen Ausrüstungswechsel oder Reparaturen.


## Installation

Download **JustOneFarm-v1.0.2.zip** from [GitHub Releases](https://github.com/dennishilk/JustOneFarm/releases/tag/v1.0.2) or the approved CurseForge file listing. Extract the contained `JustOneFarm` folder into `World of Warcraft/_forever_/Interface/AddOns/`. Enable the addon and open `/jof`. Existing SavedVariables/settings/history are retained.

## Datenschutz

100 % lokale SavedVariables. Keine Telemetrie, Werbung, Registrierung, externen Netzwerkanfragen oder automatischen öffentlichen Chatberichte. Preis-APIs werden lokal gelesen. Eigene AH-Scans kontaktieren den Spielserver erst nach ausdrücklichem Auftrag. Berichte werden manuell kopiert. Open Source, MIT.

## Validation

544 distinct automated cases pass under Lua 5.1/5.4, including the unpacked install ZIP. Dennis reports extensive real Forever-client tests; automated mocks are separate evidence, not exhaustive game validation.

**Dennis Hilk (nebu)** · East Frisia / Ostfriesland · WoW Forever EU Normal PvE · Horde · Ostfriesen Raid.

[Website](https://www.dennishilk.com) · [Source](https://github.com/dennishilk/JustOneFarm) · [Issues](https://github.com/dennishilk/JustOneFarm/issues) · [YouTube](https://www.youtube.com/@dennishilk) · [Final test](https://youtu.be/Fm_qXV0jZoM) · [Voluntary support](https://buymeacoffee.com/dennishilk)

Sister project: [Just 20 Minutes](https://github.com/dennishilk/Just20Minutes) — *Enjoy Azeroth. Remember real life.*

**For the Horde!** Developed and tested on Arch Linux. *I use Arch btw.*
