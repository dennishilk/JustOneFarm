# Untersuchte Forever-Scanmethoden

Recherche am **10. Dezember 2026**. Nur technische Protokollkenntnisse werden übernommen; die Implementierung ist eigener lesbarer MIT-Code.

## Exakt untersuchtes Originalpaket

[Auctionator auf CurseForge](https://www.curseforge.com/wow/addons/auctionator), [Datei 359](https://www.curseforge.com/wow/addons/auctionator/files/10115300), veröffentlicht am 7. Dezember 2026, Dateiname `Auctionator-359.zip`, Datei-ID 10115300, 833.393 heruntergeladene Bytes. [Originaldownload](https://edge.forgecdn.net/files/10115/300/Auctionator-359.zip).

SHA-256: `a423e99ef0620ecaafa543b3edd26d885220f3a7217992c5bf2256121c76a2b8`.

Die enthaltene TOC nennt Version 359 und Interface 16001. Untersucht wurden die tatsächlich mitgelieferten `Source_ModernAH`- und `Source_Forever`-Teile, nicht bloß ein alter Classic-Fork. Die GitHub-Tag-/Repositoryzugriffe lieferten in dieser Sitzung 404; das CurseForge-Originalpaket war dagegen vollständig herunterladbar, CRC-geprüft und lokal lesbar.

| Paketpfad | Festgestellter technischer Sachverhalt |
|---|---|
| `Source/Config/Main.lua`, `Source_ModernAH/Tabs/Auctionator/Mixins/ScanButton.lua` | Replikation ist nicht der voreingestellte Modus; der Standardbutton wählt die inkrementelle Browse-Implementierung. |
| `Source_ModernAH/IncrementalScan/Mixins/Frame.lua` | Ungefilterter Browse-Start, Antwort auf UPDATED/ADDED, Folgeseiten bis nativ bestätigtem Abschluss. Preise sind Gruppenminima und verfügbare Mengen. |
| `Source_ModernAH/FullScan/Mixins/Frame.lua` | Separater Replikationsmodus mit eigenem Event und Einzelangeboten; asynchrone Itemdaten werden nachgeladen. |
| `Source_ModernAH/AH/Mixins/Throttling.lua` | Native Bereitschaft, gedrosselte/verworfene Nachrichten und Browse-Fehler sind separate Signale. |
| `Source/API/v1/GetAuctionPrice.lua`, `GetAuctionAge.lua`, `IsAuctionDataExact.lua` | Öffentliche Link-Preisabfrage, optionales Alter in Tagen und Varianten-Genauigkeitsangabe. Keine notwendige Fremd-SavedVariables-Manipulation. |
| `Source_ModernAH/Utilities/DBKeyFromBrowseResult.lua` | Forever-Ausrüstung kann zusätzliche Variantenauflösung benötigen. Die enthaltenen Suffixtabellen werden nicht übernommen. |

**Lizenzgrenze:** CurseForge kennzeichnet Auctionator mit All Rights Reserved. Kein fremder Lua-Code, keine Bibliothek, Suffixdatenbank, Assets oder ZIP-Datei werden mit Just One Farm weitergegeben. Der temporäre Rechercheordner ist vollständig aus beiden Auslieferungen ausgeschlossen. Funktionale API-Namen und Protokollbeobachtungen sind keine Kopie der geschützten Umsetzung.

## Primärer API-Beleg

[Blizzards generierte AuctionHouse-Dokumentation im Forever-Zweig des UI-Source-Mirrors](https://raw.githubusercontent.com/Gethe/wow-ui-source/forever/Interface/AddOns/Blizzard_APIDocumentationGenerated/AuctionHouseDocumentation.lua), am Recherchetag gelesen. Der zusätzliche Retail-Dump wurde nur zum Vergleich verwendet; die Umsetzung stützt sich auf die Forever-Fassung.

Der Forever-Dump belegt Browse-Query, kumulative Browse-Ergebnisse, Folgeseiten, Vollständigkeitsprüfung, ItemKey-Informationen/Samplelinks sowie die verwendeten Browse-/Itemdatenereignisse. Ein Samplelink ist optional und entfernt spielerseitig angebrachte Verzauberungen, Gems und Reforges. Daraus wird keine Garantie abgeleitet, dass für jeden Browse-Key sofort ein verwendbarer Link vorliegt.

## Vergleich der Verfahren

| Verfahren | Eignung / belegte Ausgabe | Behandlung in Alpha 2.1 |
|---|---|---|
| Vollständige Browse-Zusammenfassung | Dokumentierter und in Auctionator 359 implementierter Scanweg. Mindeststückpreis und Gesamtmenge pro nativem ItemKey; keine Angebotsverteilung. | Bevorzugte automatische Methode. Nur nach `HasFullBrowseResults=true` und gültigen Datensätzen übernehmen. |
| Replikation | Separater dokumentierter Vollangebotsmechanismus, auch in Auctionator vorhanden. Eigener Alpha-2-Test erhielt damit keinen nutzbaren Bestand. | Explizit wählbar; alte lokale 15-Minuten-Regel erhalten, kein automatischer erneuter Request bei Fehlern. Ursache der beobachteten fehlenden Antwort bleibt offen. |
| Einzelne Suchabfragen | Untermenge für konkrete Items; kein Beweis eines ganzen Marktbestands. | Kein aggressiver Voll-AH-Ersatz durch Einzelitem-Abfragen. Parallele fremde Suchrequests werden, soweit über öffentliche Read-only-Hooks erkennbar, als Scanunterbrechung behandelt. |
| Auctionator-Preisprovider | Abfrage bereits vorhandener Preise über öffentliche API. Altersauflösung ganze Tage; fehlendes Alter unbekannt. | Optional entsprechend Providerreihenfolge. Keine Pflichtinstallation, kein Scanaufruf, keine fremden Datenänderungen. |

## Handelswaren und Varianten

Browse-`minPrice` wird als bereits gelieferter Stückpreis verarbeitet, niemals durch `totalQuantity` geteilt. Native Keys speichern ID, Level, Suffix und Pet-ID. Vorhandene kanonische Itemlinks bleiben unverändert. Eine eindeutige native Samplelink-Zuordnung oder ein belegter Inventar-ItemKey erlaubt Preisabruf; unbekannte oder widersprüchliche Varianten werden nicht willkürlich auf die Basis-ID reduziert. Eine vollständige native Zusammenfassung kann somit bekannte Mindestpreise für Keys enthalten, für deren konkrete Lootlinks noch keine eindeutige Zuordnung vorliegt. Diese Abdeckung wird ausgewiesen.

Auctionator unterscheidet in seiner Forever-Marktauflösung auch Fraktionen. Just One Farm bewahrt den ausdrücklich gewählten Marktbezeichner und erfindet keine versteckte Realm-/Fraktionsauflösung. Für getrennte Handelshäuser kann der vorhandene benutzerdefinierte Marktname genutzt werden; der Hotfixtest bezieht sich auf den angegebenen Unterstadt-/Horde-Kontext.

## Keine unbelegte Fehlerdiagnose

Dass Auctionator bei Dennis scannt, beweist nicht, welchen seiner beiden Modi er verwendet. Dass die Replikationsfunktion vorhanden ist, beweist keine Serverannahme. Der neue Browse-Ablauf ist anhand aktueller Primärquellen implementiert und mit Mocks geprüft, aber noch nicht im echten Forever-Client ausgeführt worden. Insbesondere gibt es keine hier verifizierte öffentliche Bestätigung eines generellen Forever-Replikationsdefekts und keine angeblich bekannte Restlaufzeit seiner serverseitigen Sperre.
