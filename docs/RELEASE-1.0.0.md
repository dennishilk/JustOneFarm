# Just One Farm · Release-Kandidat 1.0.0

Stand: **17. Dezember 2026**. Fortsetzung der Alpha 3 auf `main`; kein Neubeginn und keine automatische Veröffentlichung. Ziel: WoW Forever 1.60.1, Interface 16001, MIT, Deutsch/Englisch. Dennis berichtet mehrtägige echte Tests früherer Stände; die hier neu umgesetzten Änderungen benötigen seinen abschließenden Clienttest.

## Umgesetzt

1. Automatische lokale Entzauberungsvorschau ohne Einrichtung: Materialien, Chancen, Mengen, Clientnamen und Qualitätsfarben. Unbekannte Namen werden einmalig über die native Itemdaten-API nachgeladen. Eine schwache Tooltipzustandsverwaltung, einmalige Hooks und ein begrenzter 1-Sekunden-Cache vermeiden doppelte Zeilen und unnötige Berechnungen. Inventar, Bank, AH, Loot und Links laufen über den nativen Item-Tooltip-Prozessor, soweit der Client diesen Tooltip liefert.
2. Mitgelieferte MIT-Referenztabellen und bekannte Forever-Ausnahmen. Alle Standardwahrscheinlichkeiten bleiben Classic-Schätzungen. Eigene bestätigte gleiche-Build-Daten haben Vorrang; Import/Beobachtung bleiben optionale Expertenfunktionen. [Quellen/Lizenzen](DISENCHANT-SOURCES.md).
3. Vorhandene lokale Auctioneer-Daten werden automatisch gelesen, ohne neue eigene AH-Abfrage. Unterstützt sind `Auctioneer:Statistics(nativeItemKey)` mit `stat:Best()` sowie `AucAdvanced.API.GetMarketValue(link)`. Commodity-ID und native Ausrüstungsvarianten bleiben getrennt. Bestehende Auctionator-v1-/TSM-Adapter bleiben. Es werden keine hypothetischen Datums-Getter oder fremden SavedVariables durchsucht. Unbekanntes API-Datenalter bleibt unbekannt; eigene Scanzeitpunkte bleiben separat.
4. Vendor/AH/DE vergleichen und beste bekannte Verwertung anzeigen. Bekannte Bindung schließt reguläre AH-Bewertung aus. Alternative DE-Snapshots bleiben getrennt vom Netto; bestätigte Umwandlung ersetzt Quellenbestand. Alte Preisbewertungen bleiben erhalten.
5. Kompakte native About-Karte mit dem **unveränderten Originalavatar**, nur proportional auf 256er TGA konvertiert. Avatar links, Entwickler-/Charakter-/Gildenangaben rechts, vier vollständige kopierbare Links, kurze Beschreibung/Privacy. Das alte generierte Portrait ist aus aktuellen Archiven entfernt. Die Layout-Mocks passen in den normalen und kleinsten vorgesehenen Viewport; echte Schrift-/Skalenprüfung bleibt offen.
6. Eine Versionsquelle: TOC. Reguläre Fußzeile `Just One Farm · v1.0.0 · WoW Forever`. Keine Alpha-/Test-/Clientprüfungszeile im normalen Fenster oder Bericht; echte Datenwarnungen und Diagnose bleiben erhalten.
7. Einheitlichere Tabellenbreiten/Zeilenhöhen und verständliche Abdeckungshinweise. Separate native Absorptionszeilen bleiben sichtbar. Schäden/Heilungen werden weiterhin per nativer Spell-ID und bestätigter Basis-ID verarbeitet, nicht nach Namen/Werteähnlichkeit.

## Behobene bzw. untersuchte Ursachen

- Die Beuteliste nahm auch Lots mit `held=0` auf, beschriftete sie mit der historischen Erhaltmenge und multiplizierte ihren Wert mit null. Jetzt zeigt sie standardmäßig tatsächlichen Bestand; frühere Mengen bleiben optional abrufbar und sind als nicht mehr vorhanden gekennzeichnet. Keine Historie gelöscht.
- Preisfelder unterscheiden weiterhin nil und echte 0. Die Übersicht kennzeichnet unvollständige Summen. Ungecachte Händlerwerte werden beim Itemdatenereignis ergänzt; ein beendeter Lauf wird dabei nicht nachträglich umgeschrieben.
- Bindungsinformationen aus Itemmetadaten, öffentlichen Taschenfeldern und der dokumentierten nativen Ausrüstungs-API verhindern reguläre AH-Wertung nachweislich seelengebundener Ware. Der Bindungsindex wird pro Inventarsnapshot aufgebaut, statt Ausrüstung/Taschen für jedes Lot erneut zu durchsuchen.
- Die Abdeckungswarnung kann aus nicht lesbaren Werten, verdrängten Abschnitten, Lauf-/Pausengrenzen oder einem Meterreset entstehen. Diese Gründe werden verständlich erläutert. Ein tatsächlich fehlender Meter wird nicht als vollständige Abdeckung angezeigt. Die bestehende begrenzte Nachleselogik und Revision statt Addition bleiben erhalten. Ohne Clienttrace wird kein konkreter einzelner Screenshotfehler als abschließend bewiesen behauptet.
- **Schildstachel (Gürtel)** und **Thoriumschildstachel (Schildverzauberung)** bleiben getrennt. Keine Korrektur anhand ähnlicher Beträge. Brust-Absorption, native Selbst-/Ausrüstungsheilung und passive Schadenswerte bleiben im bisherigen unterstützten Umfang erhalten. Es wird keine neue verlässliche Block-/Parier-/Ausweich-/Setbonus-Ursachenanalyse erfunden.
- Haltbarkeit, Mindestwerte, Warnschwellen, Waffen-/Schildwechsel und Reparaturzuordnung bleiben erhalten.

## Dateien und Tests

Vollständige Liste in [CHANGED-FILES.txt](CHANGED-FILES.txt). Wesentliche neue Dateien: `Data/Disenchant.lua`, `Data/DisenchantExceptions.lua`, `Licenses/DisenchantForever-MIT.txt`, `Assets/DeveloperAvatar.tga`, `assets-source/DeveloperAvatar.webp`, `tests/release1_cases.lua`. Änderungen umfassen About/Tooltips/Main-UI, Preise/DE/Modell/Loot, Versionsmetadaten, Lokalisierung, Tests und Releasewerkzeuge/-texte. `DeveloperPortrait.tga`, die alte generierte PNG und deren Quellenbeschreibung wurden entfernt.

[Testbericht](TEST-REPORT.md), vollständige Testausgaben und Paketprüfung liegen im Quellpaket. Keine automatisierten Ergebnisse sind ein Ingame-Test oder eine gemessene FPS-Zusage.

## Bekannte Grenzen und nächster Schritt

Classic-Schätzungen können aktuelle Forever-Serververteilungen nicht garantieren. Quellenlisten stammen aus genannten Builds; neue Custom-Items können unbekannte Sonderregeln haben. Ein Preis-API ohne Zeitstempel liefert kein erfundenes Alter. Gebündelte identische Varianten mit gemischter Bindung werden konservativ bewertet. Im Kampf werden keine schweren neuen Tooltip-/DE-Snapshotberechnungen durchgeführt. Historische Berichte bleiben eingefroren; Preisänderungen gelten für neue Abfragen/Beute. Native Daten können geschützt oder lückenhaft bleiben.

Nächster Schritt: [Dennis' abschließender Ingame-Test](RELEASE-ABNAHME.de.md), danach bewusste Freigabe. Installationspaket: `JustOneFarm-v1.0.0.zip`. Öffentliche Texte: `docs/CURSEFORGE.de.md`, `docs/CURSEFORGE.en.md`; Formularfelder und Screenshotvorschläge: `docs/CURSEFORGE-PUBLISH.md`. Nichts wurde automatisch hochgeladen oder veröffentlicht.
