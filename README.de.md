**Deutsch** · [English](README.md)

<div align="center">
  <a href="https://github.com/dennishilk/JustOneFarm/releases/tag/v1.0.2"><img src="docs/assets/logo.webp" width="190" alt="Just One Farm — JOF logo"></a>
  <h1>Just One Farm</h1>
  <p><strong><em>Farm smarter, not harder.</em></strong></p>
  <p>Deine Farmrunde. Deine Beute. Mehr Überblick.</p>
</div>

[![Release](https://img.shields.io/badge/Release-v1.0.2-D4A64A?style=flat-square)](https://github.com/dennishilk/JustOneFarm/releases/tag/v1.0.2)
[![WoW Forever](https://img.shields.io/badge/WoW-Forever-8A2BE2?style=flat-square)](https://github.com/dennishilk/JustOneFarm)
![Interface](https://img.shields.io/badge/Interface-16001-F59E0B?style=flat-square)
![Lua](https://img.shields.io/badge/Lua-5.1-2C2D72?style=flat-square&logo=lua&logoColor=white)
[![CI](https://img.shields.io/github/actions/workflow/status/dennishilk/JustOneFarm/release.yml?branch=main&style=flat-square&label=CI%20%2F%20Tests)](https://github.com/dennishilk/JustOneFarm/actions/workflows/release.yml)
[![MIT](https://img.shields.io/badge/License-MIT-22A06B?style=flat-square)](LICENSE)
![Languages](https://img.shields.io/badge/Languages-DE%20%7C%20EN-38BDF8?style=flat-square)
![Local Only](https://img.shields.io/badge/Privacy-Local%20Only-22A06B?style=flat-square)
![Arch Linux](https://img.shields.io/badge/Arch-Linux-1793D1?style=flat-square&logo=archlinux&logoColor=white)

<p align="center">
  <a href="https://github.com/dennishilk/JustOneFarm/releases/download/v1.0.2/JustOneFarm-v1.0.2.zip"><strong>v1.0.2 herunterladen</strong></a> ·
  <a href="https://github.com/dennishilk/JustOneFarm/releases/tag/v1.0.2">Release notes</a> ·
  <a href="https://github.com/dennishilk/JustOneFarm/issues">Fehler melden</a> ·
  <a href="https://youtu.be/Fm_qXV0jZoM">Clienttest ansehen</a>
</p>

**Just One Farm** zeigt dir, was eine Farmrunde gebracht hat: Zeit, Beute, Rohgold, lokale Preise, Reparaturkosten und verfügbare native Kampfdaten – gemeinsam in einer ruhigen, WoW-typischen Oberfläche. Entwickelt für **WoW Forever**, mit deutscher und englischer UI und **100 % lokalen SavedVariables**.

Ob kurze Runde draußen oder langer Solo-Dungeon: starten, farmen, beenden und vergleichen. Geschätzter Beutewert bleibt von tatsächlich erhaltenem Gold getrennt.

[![Farmübersicht im echten WoW-Forever-Client](docs/screenshots/01-Overview.png)](docs/screenshots/01-Overview.png)

*Abgeschlossener Lauf im echten Client. Alle Screenshots lassen sich in voller Größe öffnen.*

---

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

[Preisschnittstellen und Fallbacks](docs/PRICE-SOURCES.md) · [Wirtschaftliche Berechnung](docs/ECONOMICS.md)

### Entzauberung mit nachvollziehbarer Datenbasis

Die mitgelieferte MIT-lizenzierte Datenbank berücksichtigt unterstützte Qualität, Itemklasse und Itemlevel-Bänder sowie bekannte Forever-Ausnahmen. Mögliche Materialien erscheinen automatisch. Eigene bestätigte Beobachtungen desselben Builds haben Vorrang; Referenzimport und Ergebniserfassung bleiben optionale Expertenwerkzeuge.

**Classic-Referenzwahrscheinlichkeiten sind Schätzungen für Forever, keine garantierten Server-Dropchancen.** Erwartungswerte benötigen verwertbare Materialpreise; fehlende Ergebnisse/Preise bleiben unvollständig. Händler, Auktion und Entzauberung sind alternative Verwertungen und werden niemals als drei Einnahmen addiert. Manuell bestätigtes Entzaubern ersetzt das Quellitem durch die tatsächlich erhaltenen Materialien.

[Datenquellen und Lizenzen](docs/DISENCHANT-SOURCES.md) · [Experten-Datenformat](docs/DISENCHANT-DATA.md)

### Kampf und Haltbarkeit ohne Zahlenflut

Die Kampfauswertung nutzt zugängliche **native Metersegmente**. Aktualisierte Segmente ersetzen frühere Werte; unlesbare, zurückgesetzte, verdrängte oder unvollständige Segmente erhalten verständliche Abdeckungshinweise. Nativer Schaden, Heilung, erlittener Schaden, Absorption und gemeldete Proc-/Effektzeilen bleiben getrennt. Zaubervarianten werden nur bei bestätigter Basis-ID der nativen API zusammengefasst. Heilung ist der gemeldete Clientwert, keine Zusage vollständiger effektiver Selbstheilung oder Überheilungsanalyse. Genaue Vermeidung und vollständige Proc-/Talentursachen werden nicht hergeleitet.

Die Haltbarkeit liest `GetInventoryItemDurability`, vorwiegend über Haltbarkeits- und Ausrüstungsereignisse. Haupthand (Slot 16), Nebenhand/Schild (Slot 17) sowie Gesamtdurchschnitt/-minimum lassen sich unabhängig anzeigen. Der Durchschnitt gewichtet alle haltbaren Teile gleich; Warnungen und Gesamtbalken folgen dem schwächsten Teil. Leer, ohne Haltbarkeit, unbekannt und beschädigt bleiben unterscheidbar.

Standardfarben: **Grün >50 %**, **Gelb >25–50 %**, **Orange 10–25 %**, **Rot >0–<10 %** und ausdrücklich **beschädigt bei 0 %**. Grenzen, Balken, lokale Chat-, Sound- und kleine Bildschirmhinweise sind konfigurierbar. Warnungen werden gebündelt und haben mindestens 15 Sekunden Abstand; keine modalen Kampf-Popups. Manuelle Waffen-/Schildwechsel aktualisieren sofort und erscheinen mit Zeitstempel im Bericht, ohne den Lauf zurückzusetzen. Keine automatischen Ausrüstungswechsel oder Reparaturen.

## Im echten Client

Neun bereitgestellte WoW-Forever-Screenshots mit echten Laufdaten. Die Bilder zeigen die englische UI; das Addon bietet auch Deutsch. Ein Klick öffnet das Original. Die Bilder dienen der Dokumentation und sind nicht im Installations-ZIP enthalten.

| **Beuteauswertung** | **Auktionshauspreise** |
| --- | --- |
| [![Beuteauswertung](docs/screenshots/02-Loot.png)](docs/screenshots/02-Loot.png) | [![Auktionshauspreise](docs/screenshots/03-Auction-House-Prices.png)](docs/screenshots/03-Auction-House-Prices.png) |
| Vorhandene Mengen und erfasste Werte. | Scanstatus, lokale Preise und Datenalter. |

| **Schadensauswertung** | **Heilungsauswertung** |
| --- | --- |
| [![Schadensauswertung](docs/screenshots/04-Damage-Analysis.png)](docs/screenshots/04-Damage-Analysis.png) | [![Heilungsauswertung](docs/screenshots/05-Healing-Analysis.png)](docs/screenshots/05-Healing-Analysis.png) |
| Getrennte Zauber- und Effektzeilen. | Nativ gemeldete Heilung je Effekt. |

| **Defensivauswertung** | **Einstellungen & Anpassung** |
| --- | --- |
| [![Defensivauswertung](docs/screenshots/06-Defensive-Analysis.png)](docs/screenshots/06-Defensive-Analysis.png) | [![Einstellungen & Anpassung](docs/screenshots/07-Settings.png)](docs/screenshots/07-Settings.png) |
| Erlittener Schaden und getrennte Absorption. | Gruppierte Optionen für dein Setup. |

| **Über Just One Farm** | **Live-Haltbarkeitswidget** |
| --- | --- |
| [![Über Just One Farm](docs/screenshots/08-About.png)](docs/screenshots/08-About.png) | [![Live-Haltbarkeitswidget](docs/screenshots/09-Live-Durability-Widget.png)](docs/screenshots/09-Live-Durability-Widget.png) |
| Persönliche Entwicklerkarte und Datenschutz. | Gesamtausrüstung, Haupthand und Nebenhand/Schild. |

### Gameplay Showcase

<a href="https://youtu.be/Fm_qXV0jZoM"><img src="docs/screenshots/01-Overview.png" width="560" alt="Dennis’ finalen Clienttest auf YouTube ansehen"></a>

**[▶ Finalen Clienttest auf YouTube ansehen](https://youtu.be/Fm_qXV0jZoM)**

Dennis’ bereitgestellter Testvideo-Link. Vorschau: bereitgestellter Client-Screenshot, kein erzeugtes Videobild.

---

## Installieren und losfarmen

### GitHub Releases

1. **[JustOneFarm-v1.0.2.zip](https://github.com/dennishilk/JustOneFarm/releases/download/v1.0.2/JustOneFarm-v1.0.2.zip)** auf der [Releaseseite](https://github.com/dennishilk/JustOneFarm/releases/tag/v1.0.2) herunterladen. Das benannte Installationspaket verwenden, nicht GitHubs automatisches „Source code“-Archiv.
2. Den enthaltenen einzelnen Ordner **`JustOneFarm`** nach **`World of Warcraft/_forever_/Interface/AddOns/`** entpacken.
3. Die TOC muss direkt unter **`AddOns/JustOneFarm/JustOneFarm.toc`** liegen, ohne weiteren übergeordneten Ordner.
4. **Just One Farm** im WoW-Addon-Menü aktivieren. Bei Erstinstallation den Client neu starten; nach Updates **`/reload`** verwenden. Mit **`/jof`** öffnen.

**Windows:** Häufig liegt das Spiel unter `C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\`. Ein eigener Spielebibliothekspfad ist ebenso möglich.

**Linux / Lutris / Wine:** Das Installationsverzeichnis über den Launcher oder Wine-Prefix öffnen und darin denselben Pfad `_forever_/Interface/AddOns/` verwenden.

**Updates:** Spiel schließen, den Addonordner `JustOneFarm` ersetzen und `WTF` / SavedVariables behalten. Einstellungen, Profile, Preise und Historie bleiben erhalten; `JustOneFarmDB` und Schema 2 ändern sich nicht. Bei wichtiger Historie vorher die SavedVariables sichern. WoW schreibt sie normalerweise beim Ausloggen oder Reload; ein Absturz kann noch ungespeicherte Änderungen verlieren.

### CurseForge

Dennis hat das Projekt manuell angelegt. Die Verfügbarkeit hängt von CurseForges Freigabe und seinem gesonderten Datei-Upload ab. Nach Listung in der CurseForge-App nach **Just One Farm** suchen und eine passende Forever-Installation auswählen. Falls Projekt oder Installation fehlen, das GitHub-ZIP oben verwenden. **Die GitHub-Veröffentlichung lädt nichts zu CurseForge hoch.**

[Felder, Beschreibung und Changelog für den manuellen CurseForge-Upload](docs/CURSEFORGE-PUBLISH.md)

### Deine erste Runde

`/jof` öffnen → **Neuer Lauf** → frei farmen oder Ziel wählen → **Start**. Farmen, nach dem Loot **Beenden**. In der Historie speichern, mit einem zweiten Lauf vergleichen oder Bericht kopieren. Ein geschlossenes Fenster beendet die Aufzeichnung nicht. Die Minimap-Münze öffnet das Addon; ihr Kontextmenü steuert das Widget. In den Einstellungen Sprache, Module, Preise, Tooltips und Widget anpassen.

Sicheres zielbasiertes Beenden braucht ausdrücklich **Loot vollständig** außerhalb des Kampfes: Das Addon weiß nicht, ob alle Leichen geplündert sind. Reparaturen, Verkäufe und Ausgaben werden bewusst zugeordnet. Dieselbe Buchung nicht doppelt erfassen.

### Slash-Befehle

Die Befehle stammen aus [`Core/Init.lua`](JustOneFarm/Core/Init.lua). Ihre Schreibweise bleibt in beiden UI-Sprachen Englisch. Geldargumente sind **ganze Kupferbeträge**: `10000 = 1 Gold`, `100 = 1 Silber`. `ITEMLINK` bezeichnet einen vollständigen Shiftklick-Itemlink oder unterstützten `item:...`-Text. Eckige Klammern bedeuten optional; `|` kennzeichnet Alternativen. Für den Alltag empfiehlt sich die Oberfläche.

| Befehl | Wirkung |
| --- | --- |
| `/jof` | Hauptfenster öffnen oder schließen. |
| `/jof help` | Befehlshilfe anzeigen. |
| `/jof status` | Dauer und geschätztes Netto des aktuellen Laufs anzeigen. |
| `/jof start` | Freien Farmlauf starten. |
| `/jof pause · /jof resume` | Aufzeichnung pausieren oder fortsetzen. |
| `/jof stop · /jof save` | Lauf beenden; ausdrücklich in der Historie speichern. |
| `/jof reset [discard]` | Nach den bestehenden Speicherregeln zurücksetzen; discard verwirft ausdrücklich. |
| `/jof loot · /jof prices` | Beute oder Preise öffnen. |
| `/jof damage · /jof healing · /jof defensive` | Native Kampfauswertung öffnen. |
| `/jof history · /jof compare` | Historie oder Vergleich öffnen. |
| `/jof config · /jof diagnostics` | Einstellungen oder Diagnose öffnen. |
| `/jof resources · /jof inventory · /jof about` | Ressourcen, Taschen-/Ausrüstungsbestand oder Über öffnen. |
| `/jof compact · /jof full` | Live-Widget oder Hauptfenster anzeigen. |
| `/jof export [markdown\|text\|csv\|json]` | Kopierbaren Bericht öffnen; Standard: Markdown. |
| `/jof anonymous on · /jof anonymous off` | Charaktername und Notizen beim Export auslassen oder einschließen. |
| `/jof settings export` | Einstellungen als deklarativen Text kopieren. |
| `/jof settings import SETTINGS` | Geprüften Einstellungstext importieren. |
| `/jof set KEY VALUE` | Eine unterstützte einfache Einstellung ändern. |
| `/jof profile save NAME · /jof profile load NAME` | Benanntes Einstellungsprofil speichern oder laden. |
| `/jof retention COUNT DAYS` | Historie begrenzen: 1–500 Läufe und 1–3650 Tage. |
| `/jof sale ITEMLINK COUNT TOTAL_COPPER` | Verkauf von Farmbeute mit Gesamterlös bestätigen. |
| `/jof return ITEMLINK COUNT` | Bestätigten Transfer aus zurückgestelltem Farmbestand wieder zuordnen. |
| `/jof repair COPPER · /jof guildrepair COPPER` | Persönlichen oder gildenfinanzierten Reparaturanteil zuordnen. |
| `/jof estimate COPPER` | Ausstehende Reparaturschätzung setzen. |
| `/jof consume COPPER` | Kosten vorhandener/externer Verbrauchsgüter zuordnen; Modul muss aktiv sein. |
| `/jof use ITEMLINK COUNT` | Verbrauch von Farmbeute bestätigen; Verbrauchsmodul erforderlich. |
| `/jof cost COPPER` | Weitere ausdrückliche Ausgabe zuordnen. |
| `/jof price ITEMLINK COPPER` | Manuellen Stückpreis hinterlegen. |
| `/jof basis ITEMLINK COPPER` | Gesamte Kostenbasis für Taschen-/Ausrüstungsbestand setzen. |
| `/jof market LABEL` | Marktbezeichnung setzen; normalerweise die Preisansicht verwenden. |
| `/jof scan · /jof cancel` | Eigenen AH-Scan ausdrücklich starten oder abbrechen. |
| `/jof fee BASIS_POINTS` | AH-Gebühr für neue Läufe: 0–10000; 500 = 5 %. |
| `/jof method lowest\|median\|robust` | Angebotsstatistik wählen; Browse-Zusammenfassungen bleiben Mindestpreise. |
| `/jof providers PROVIDER,PROVIDER,...` | Eigene Reihenfolge aus manual, own, auctioneer, auctionator, tsm setzen. |
| `/jof filter quality all\|0..7` | Mindestqualität der Beute setzen oder zurücksetzen. |
| `/jof filter source SOURCE\|all` | Beutequellenfilter setzen oder zurücksetzen. |
| `/jof disenchant ITEMLINK` | Eine optionale Expertenbeobachtung vorbereiten; selbst entzaubern. |
| `/jof disenchant confirm · /jof disenchant cancel` | Vorbereitete Beobachtung bestätigen oder abbrechen. |

## Datenschutz von Anfang an

**Deine Farmhistorie gehört dir.**

- **100 % lokale Speicherung:** WoW-SavedVariables (`JustOneFarmDB`).
- **Keine Telemetrie, Werbung, Registrierung, Cloud oder externen Netzwerkanfragen.**
- **Keine automatischen öffentlichen Chatberichte oder Addon-Kanalnachrichten.** Optionale Hinweise erscheinen nur lokal auf deinem Bildschirm/im Chatfenster.
- Fremde Preisaddons werden ausschließlich über vorhandene **lokale öffentliche Schnittstellen** gelesen. Eigene AH-Abfragen kontaktieren erst nach deinem ausdrücklichen Scanauftrag den Spielserver.
- Berichte und Links öffnen sich als **kopierbarer Text**. Du entscheidest über das Teilen; nichts wird hochgeladen.
- Lesbarer **Open Source**, **MIT-Lizenz**, keine Bezahlfunktionen.

Berichte können Charakter, Zeitangaben und Ausrüstung enthalten. Anonymer Export entfernt Charaktername/Notizen, garantiert aber keine vollständige Anonymität. [Gespeicherte Daten, Aufbewahrung und Löschung](docs/PRIVACY.md).

## Prüfungen und klare Grenzen

**v1.0.2 · Interface 16001 · Zielclient WoW Forever 1.60.1 · Lua 5.1.** Das Addon ist für Forever vorgesehen; Kompatibilität mit anderen WoW-Clients wird nicht behauptet.

Die automatisierte Suite umfasst **544 unterschiedliche bestandene Fälle, 0 Fehler**, ausgeführt unter **Lua 5.1.5 und Lua 5.4**, aus dem Quellcode und mit dem tatsächlich entpackten Installations-ZIP. Geprüft werden Buchhaltung, Beute/Varianten, Lokalisierung, Preisadapter/Scanner, Entzauberungsdaten/-werte, Tooltips, Speicherung/Migration, native Kampfsegmente und Haltbarkeit/Wechsel. Statische Prüfungen kontrollieren TOC, Assets, ausgeschlossene Aufrufe und Paketstruktur. Das Badge oben zeigt den tatsächlichen GitHub-Workflowstatus, keinen fest eingebauten Erfolgstext.

**Echte Ingame-Tests bleiben getrennt:** Dennis berichtet umfangreiche Tests im tatsächlichen WoW-Forever-Client und hat die Screenshots sowie das oben verlinkte finale Testvideo bereitgestellt. Diese Releasearbeit führt automatisierte Prüfungen erneut aus; sie behauptet keine zusätzliche eigene Spielsession und keine lückenlose Prüfung jeder Einstellungskombination.

Preise und Entzauberungswerte sind Schätzungen, AH-Verkäufe nicht garantiert und native Kampfdaten können unvollständig sein. Moderne Auctioneer-Ausrüstungspreise brauchen einen eindeutigen lesbaren nativen Itemschlüssel; erkannte Schnittstellen allein belegen weder Daten noch Kompatibilität mit jeder Version. Bank-/Gildenbankbewertung, vollständige Vermeidungsstatistik und lückenlose Proc-/Talentzuordnung gehören nicht zum Releaseumfang. [Testbericht und Grenzen](docs/TEST-REPORT.md).

Mit Python 3, Lua 5.1 und systemweitem `liblua5.4` reproduzieren:

```sh
lua5.1 tests/suite.lua
python3 tools/run_lua.py
python3 tools/check_static.py
python3 tools/check_repository.py
python3 tools/package.py
python3 tools/check_install.py /usr/bin/lua5.1
```

Der Build schreibt ins benachbarte Verzeichnis `../deliverables/`. Nur das Installations-ZIP mit einem Hauptordner gehört in AddOns. CI prüft zuerst und veröffentlicht das initiale Release v1.0.2 einmalig; spätere Läufe lassen vorhandene Tags/Assets unverändert. Kein Upload zu CurseForge.

## Dokumentation und Mitmachen

[Handbuch](docs/USER-GUIDE.md) · [Releaseumfang](docs/RELEASE-1.0.2.md) · [Changelog](CHANGELOG.md) · [Architektur](docs/ARCHITECTURE.md) · [Preisquellen](docs/PRICE-SOURCES.md) · [DE-Quellen](docs/DISENCHANT-SOURCES.md)

Reproduzierbare Fehler und Vorschläge gehören in die [Issues](https://github.com/dennishilk/JustOneFarm/issues). Bitte Addon-/Clientversion, Sprache, erwartetes/tatsächliches Verhalten und passende Diagnose angeben. Persönliche Daten vor dem Teilen entfernen; keine privaten SavedVariables veröffentlichen. Frühere Alpha-Dokumente bleiben als Entwicklungshistorie erhalten und beschreiben nicht den aktuellen Releasestatus.

---

## Entwickelt von Dennis Hilk

**Dennis Hilk (nebu)** — Open-Source-Entwickler aus Ostfriesland.

**WoW Forever · EU Normal PvE**

Charakter: **Dennis Hilk** · Fraktion: **Horde** · Gilde: **Ostfriesen Raid**

[Website](https://www.dennishilk.com) · [GitHub](https://github.com/dennishilk) · [YouTube](https://www.youtube.com/@dennishilk) · [Freiwilliger Support](https://buymeacoffee.com/dennishilk)

### Sister Project · Just 20 Minutes

**[Just 20 Minutes](https://github.com/dennishilk/Just20Minutes)** — der freundliche Sitzungstimer für WoW Forever.

*Enjoy Azeroth. Remember real life.*

Zwei eigenständige, datenschutzfreundliche Schwesteraddons: die Farmrunde im Blick behalten und Platz für das Leben außerhalb Azeroths lassen.

**For the Horde!**

Developed and tested on **Arch Linux**. *I use Arch btw.*

<sub>MIT © 2026 Dennis Hilk (nebu). Mitgelieferte DE-Referenzen enthalten ihren eigenen MIT-Hinweis. Die Spielscreenshots zeigen World of Warcraft; Spielassets gehören ihren jeweiligen Rechteinhabern.</sub>
