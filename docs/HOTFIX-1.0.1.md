# Tooltip-Anpassung 1.0.1 · 17. Dezember 2026

Dennis' Screenshot zeigt die gewollte zweizeilige Auctionator-Darstellung oberhalb des bisherigen umfangreichen Just-One-Farm-Blocks. Der normale Just-One-Farm-Tooltip zeigt jetzt **Händler** und **Auktion**, jeweils **pro Stück**, mit Gold-/Silber-/Kupfersymbolen. Nicht benötigte Null-Stückelungen werden weggelassen; ein echter Nullwert bleibt 0 Kupfer und ein unbekannter Wert bleibt unbekannt.

Bei entzauberbaren Items bleiben mögliche Materialien, Chancen, Mengen und Qualitätsfarben sichtbar. Quellen-, Mengen-, Stapel-, Alters- und Scanlisten sowie zusätzlicher DE-Erwartungswert und Verwertungsempfehlung erscheinen erst bei ausdrücklich aktivierten zusätzlichen Details. Ein kurzer Hinweis auf Classic-Schätzungen und relevante Preiswarnungen bleiben erhalten. Keine Änderung an Preisquellen, Lootbuchhaltung, SavedVariables, Historie, Haltbarkeit, About oder getrennten Schadenseffekten.

Die neue Einstellung wird auch für vorhandene Profile standardmäßig ausgeschaltet ergänzt. Bestehende Einzeloptionen bleiben gespeichert und sind bei eingeschalteten Details verfügbar. Deutsch und Englisch. Die reguläre Versionsanzeige stammt weiter ausschließlich aus der TOC.

Dateien: `UI/Tooltip.lua`, `UI/Main.lua`, `Core/Database.lua`, `Localization/Locale.lua`, `JustOneFarm.toc` unter `JustOneFarm/`; neue `tests/compact_tooltip_cases.lua`, angepasste Detail-/Versionsfixtures und Dokumentation/Paketmetadaten. Vollständige Liste in `CHANGED-FILES.txt`.

**530 unterschiedliche Mocktests bestanden** unter Lua 5.1 und 5.4, auch mit den tatsächlich entpackten Installationsdateien. Zehn neue Fälle: altes Profil mit allen Detailflags, Stückpreis trotz Stapelmenge, Münztexturen ohne globalen Formatter, ausgeblendete Nullstückelungen, unbekannt/Null/ungültig, DE-Liste ohne Zusatzwerte, deaktivierte DE-Liste, opt-in Stapel-/Preismetadaten, Import/Export und DE/EN-Einstellungen. Echte Darstellung im Forever-Client nach Austausch und Reload prüfen; kein neuer Ingame-Test wird behauptet.

Installation: Spiel schließen, Addonordner aus `JustOneFarm-v1.0.1.zip` ersetzen, SavedVariables behalten. Der kompakte Standard gilt nach dem Update ohne manuelle Einzelkonfiguration. Es wurde nichts veröffentlicht.
