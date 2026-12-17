# Alpha 2.1 · Scanner-Hotfix

**Version 1.0.0-alpha.2.1 · 10. Dezember 2026.** Auf dem vorhandenen Alpha-2-Stand, ausschließlich lokal auf `main`. Keine Veröffentlichung. Das Ziel ist ein eigener, nachvollziehbarer Scanweg vor dem Krol’Dok-Benchmark. Der neue Scanner braucht noch Dennis' echten AH-Test.

## Ergebnis

- Standardmäßig wird bei vorhandenen APIs der schrittweise **Browse-Scan** verwendet. Er fragt die gesamte ungefilterte Browse-Liste ab und lädt weitere Seiten nur nach Antwort und Serverbereitschaft nach. Die Replikationsmethode bleibt ausdrücklich wählbar; automatische Auswahl fällt nur bei fehlender Browse-API auf sie zurück, niemals durch einen zweiten Request nach einem Timeout.
- Ein vollständiges Browse-Ergebnis enthält **Mindeststückpreis und Menge pro nativem AH-ItemKey**. Es ist keine Einzelangebotsverteilung. Median und getrimmtes Mittel werden daraus nicht berechnet oder vorgetäuscht. Die UI und Preisquelle nennen diese Grenze.
- Der letzte tatsächliche Versuch, letzte Erfolg und letzte Fehler werden getrennt gespeichert. Lokale Ablehnungen oder wiederholte Klicks ersetzen sie nicht. Der Countdown läuft in `mm:ss` und garantiert keine Serverbereitschaft.
- ItemKey, Level, Suffix und Pet-ID bleiben getrennt. Native Samplelinks erlauben eine kanonische Zuordnung; widersprüchliche Links bleiben mehrdeutig. Ohne Samplelink kann ein tatsächlich im Inventar passender nativer ItemKey dienen. Unbelegte Variantenpreise bleiben unbekannt. Es wird keine fremde Suffixdatenbank kopiert.
- Preise werden erst nach dem nativen Vollständigkeitssignal und abgeschlossener Verarbeitung übernommen. Fehler, unlesbare Datensätze, fehlende notwendige Iteminformationen, Marktwechsel oder AH-Schließen bewahren bisherige gültige Preise. Browse-Daten liegen getrennt neben bisherigen Replikationspreisen; manuelle Angaben und historische Snapshots bleiben unverändert.
- Der optionale Auctionator-Provider nutzt ausschließlich dessen öffentliche v1-Lesefunktionen, löst keinen Scan aus und schreibt keine fremden SavedVariables. Preisalter ist tagegenau oder ausdrücklich unbekannt.

## Nachweislich gefundene Fehler und Unterschiede

| Befund | Nachweis | Korrektur / Aussagegrenze |
|---|---|---|
| Nur Replikation implementiert | Alpha-2-Code ruft ausschließlich `ReplicateItems` auf und wartet auf `REPLICATE_ITEM_LIST_UPDATE`. | Zusätzlich eigenständiger Browse-Ablauf gemäß untersuchtem aktuellem Originalpaket und Forever-API-Dokumentation. |
| Auctionator-Erfolg beweist keine nutzbare Replikation | Auctionator 359 liefert zwei Scanwege aus; sein Konfigurationsstandard wählt Browse, Replikation ist optional. Dennis' konkreter installierter Versions-/Optionsstand wurde nicht aus seinem Client ausgelesen. | Die Aussagen werden getrennt: bewiesene Paketimplementierung, gemeldeter Auctionator-Erfolg, weiterhin ungeklärter alter Replikations-Timeout. |
| Diagnoseverlust beim zweiten Klick | `P.State` ersetzte `P.last` auch bei `local_request_spacing`. | Kleine getrennte Reports; lokale Gatingzustände bleiben davon unabhängig. Genau der gemeldete Timeout→Cooldown-Ablauf ist regressionsgeprüft. |
| API-Präsenz wurde praktisch überbewertet | Ein erfolgreicher Lua-Aufruf und ein registriertes Event beweisen keine Serverannahme. | Aufrufzähler, Ergebnisart, Fehlerkategorien, relevante Events, erste Antwort, Vollständigkeit und unbekannte Serverinformationen werden getrennt ausgegeben. |
| Fehlende Metadaten konnten ungeklärt bleiben | Bisher nur begrenzte Link-Wiederholungen. | Native ItemKey-/Itemdatenereignisse, einmalige Itemdatenanforderung pro ID und begrenzte Cache-Nachbearbeitung. Ereignisbursts verbrauchen nicht sofort das zeitliche Retrybudget. |
| Große Verarbeitung / Preisliste | Alte Commitphase und Preisliste konnten einen gesamten Bestand synchron sortieren. | Datenerfassung in 150er-, Abschluss in 100er- und Preisübersicht in 200er-Arbeitspaketen. Nur die sichtbaren besten 150 UI-Zeilen werden gehalten; Countdown-Refresh sortiert nicht erneut den ganzen Markt. |

**Die Ursache des tatsächlichen Replikations-Timeouts ist weiterhin nicht bewiesen.** Denkbar sind serverseitige Replikationsbeschränkungen, ein zuvor anderweitig verbrauchtes Replikationsfenster oder eine fehlende Antwort. Der vorliegende Originalbericht enthält keinen vollständigen, erhaltenen Timeout-Eventtrace. Keine dieser Möglichkeiten wird als festgestellte Ursache ausgegeben. Ein längeres Timeout wurde nicht als Lösung verkauft: die Antwortfrist bleibt 45 Sekunden pro ausstehender Antwort.

## Zustände und Diagnose

`scan.current.*` beschreibt den aktuellen Lauf oder eine lokale Ablehnung. `scan.lastAttempt.*`, `scan.lastSuccess.*` und `scan.lastFailure.*` bleiben getrennt. Die alten `scan.*`-Kurzfelder bleiben zur Kompatibilität vorhanden; die neuen Namensräume sind für die Fehleranalyse maßgeblich.

Reports enthalten Methode, Umfang, Start/Ende, Laufzeit, tatsächliche API-Aufrufanzahl, Ereigniszähler, Zeit zur ersten Antwort, empfangene/bewertete/übersprungene Datensätze, Varianten, offene Itemdaten, mehrdeutige Zuordnungen, sichere Fehlerkategorien und bekannte Serverbereitschaft. `requests` zählt ausgeführte API-Aufrufe, keine nachgewiesenen Netzwerkpakete. `server.cooldownRemaining=UNKNOWN` ist bewusst keine erfundene Sperrzeit.

Lokaler Mindestabstand: Replikation 900 Sekunden, Browse-Scan 15 Sekunden. Während eines manuell gestarteten Browse-Laufs werden Folgeseiten einzeln, frühestens nach 0,5 Sekunden und bei bekannter Nichtbereitschaft erst nach Bereitschaftssignal angefordert. Es gibt keinen Wiederholungsrequest nach Timeout. Die alte Replikationssperre wird nicht gelöscht oder umgangen; sie ist vom anderen API-Mechanismus getrennt.

## Erhaltung des Addons

Schema 2, `JustOneFarm`, `JustOneFarmDB`, `/jof`, Historie, Profile, Positionen, Minimap-Winkel, manuelle Preise, bisherige Preisstände und DE-Beobachtungen bleiben erhalten. Keine neue Migration und keine Alpha-1-Neuarchivierung für bestehende Alpha-2-Daten. Neue optionale Felder betreffen Scannerberichte, Browse-Snapshots und die Methodenwahl.

Die Haltbarkeits-/Reparatur-/Kampf-/Farmzielmodule wurden nicht umgebaut. Münzbutton, Rechtsklickmenü, Widgetdarstellung, Checkboxen, Dialoge und Marktbedienung bleiben bestehen. Die Scannerseite ergänzt nur Methode, Countdown, klarere Status-/Fehlerdetails und Zuordnungshinweise. Über-Seite, Fotos, Gegner-/Procstatistiken und Alpha-3-Themen sind nicht Bestandteil dieses Hotfixes.

## Vier getrennte Nachweisarten

| Art | Tatsächlicher Stand |
|---|---|
| Dokumentierte Kompatibilität | Aktuelles Forever-fähiges Auctionator-Originalpaket 359 untersucht; generierter Forever-API-Dump für die verwendeten Schnittstellen geprüft. Siehe Methodenbericht. |
| Automatisierte Tests | 375 unterschiedliche Fälle: alle bisherigen 322 plus 53 gezielte Hotfixfälle, unter Lua 5.1.5 und 5.4. Auch die erzeugten Installationsdateien werden entpackt und getestet. API-/Frame-Mocks, kein echter Server. |
| Dennis' echter Alpha-2-Test | Forever 1.60.1 / Build 71346 / Interface 16001, EU Normal PvE, Unterstadt, Arch/Wine, 3440×1440, Level-55-Schutzpaladin. UI, Bedienung und Haltbarkeitsanzeigen positiv beobachtet; eigener Replikationsscan ohne nutzbare Angebote mit Timeout, danach Diagnoseüberschreibung. Auctionator funktioniert nach seiner Aussage. |
| Noch ausstehend | Hotfix-Browse-Scan auf genau diesem Client, Preisvergleich mit AH, Metadaten-/Variantenabdeckung, `/reload`-Persistenz und optionaler Auctionator-Provider. Erst danach ist der anschließende Farmbenchmark sinnvoll belastbar. |

Made in East Frisia, Germany. **Just One Farm – Farm smarter, not harder.**
