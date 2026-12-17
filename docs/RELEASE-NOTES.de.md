# Just One Farm v1.0.2 – Erstes öffentliches Release

**Farm smarter, not harder.**

Lokaler Farmbegleiter für **WoW Forever**: Farmdauer, Rohgold, Beute, Preise, Ausgaben, geschätztes Netto/Gold pro Stunde, Historie und Vergleich. Dazu kompakte Münz-Tooltips, mögliche Entzauberungsmaterialien, zugängliche native Kampfdaten und getrennte Haltbarkeit für Ausrüstung, Waffe und Schild.

Die erste öffentliche GitHub-Version übernimmt das vorhandene Addon **1.0.2**. Neu für die Veröffentlichung sind die gleichwertigen deutschen/englischen Projektseiten, Original-Logo, neun echte Client-Screenshots, Testvideo-Verlinkung, CI und reproduzierbare Pakete. Keine neuen Addonfunktionen oder Datenmigrationen.

**Installation:** `JustOneFarm-v1.0.2.zip` herunterladen. Den enthaltenen Ordner `JustOneFarm` nach `World of Warcraft/_forever_/Interface/AddOns/` entpacken, im Addon-Menü aktivieren und `/jof` öffnen. Bei Erstinstallation den Client neu starten; nach Updates `/reload`. Vorhandene SavedVariables behalten; `JustOneFarmDB`, Schema 2, Profile, Preise und Historie bleiben erhalten.

**Prüfungen:** 544 unterschiedliche automatisierte Fälle, 0 Fehler, unter Lua 5.1.5 und 5.4, auch mit den tatsächlich entpackten Installationsdateien. Statische TOC-/Asset-/Paketprüfungen und GitHub Actions ergänzen die Regressionstests. Dennis berichtet umfangreiche Tests im echten Forever-Client und hat Screenshots sowie sein finales Testvideo bereitgestellt. Automatisierte Mocks und nutzerberichtete Ingame-Tests bleiben ausdrücklich getrennt.

**Grenzen:** Classic-Entzauberungschancen sind Schätzungen für Forever, keine garantierten Serverwerte. Fehlende Materialpreise, Fremdaddondaten und native Kampfsegmente bleiben erkennbar. Keine vollständige effektive Selbstheilungs-, Vermeidungs- oder Proc-/Talentanalyse; andere WoW-Clients sind nicht als kompatibel ausgewiesen.

**Datenschutz:** Nur lokale SavedVariables; keine Telemetrie, Werbung, Registrierung, Cloud, externen Netzwerkanfragen oder automatischen öffentlichen Chatberichte. Preisaddons werden lokal gelesen. Eigene AH-Scans fragen nur nach ausdrücklichem Auftrag den Spielserver ab. MIT © 2026 Dennis Hilk (nebu), Drittanbieter-MIT-Hinweis enthalten.

Das ZIP eignet sich für Dennis' manuellen CurseForge-Upload. Kein automatischer CurseForge-Upload.
