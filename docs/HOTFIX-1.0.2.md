# Tooltip-Anpassung 1.0.2 · 17. Dezember 2026

Dennis hat die kompakte 1.0.1-Darstellung im Client positiv bestätigt. Diese kleine Änderung entfernt die Classic-Referenz-/Schätzungszeile sowie Quellen-/Stichprobenhinweise und Provenienz aus dem Itemtooltip, auch bei eingeschalteten Details. Preise mit Münzsymbolen und mögliche Entzauberungsmaterialien mit Chancen, Mengen und Qualitätsfarben bleiben erhalten.

Die bestehende Infokarte im **Entzauberungstab** erklärt die Datenbasis stattdessen ausdrücklich: Classic-Referenzwerte mit bekannten Forever-Ausnahmen, Wahrscheinlichkeiten und Werte als Schätzungen, mögliche Abweichungen. Eigene Daten und Importe bleiben unverändert. Deutsch und Englisch. Keine Änderung der Berechnung, Preise, Datenbank oder Historie.

Geändert: `JustOneFarm/UI/Tooltip.lua`, `JustOneFarm/Localization/Locale.lua`, TOC-Version und entsprechende Tests/Dokumentation. Neu: `tests/tooltip_source_notes_cases.lua`. Vollständige Dateiliste in `CHANGED-FILES.txt`.

**544 unterschiedliche automatisierte Fälle bestanden**, darunter 14 neue Fälle für Deutsch/Englisch, alle drei DE-Datenquellen und beide Detailmodi sowie die sichtbare Datenbasis in der App. Die Suiten laufen unter Lua 5.1 und 5.4 und auf dem entpackten Installationspaket. Keine neue Ingame-Ausführung wird behauptet.

Update: Addonordner aus `JustOneFarm-v1.0.2.zip` ersetzen, SavedVariables behalten. Der Hinweis verschwindet ohne zusätzliche Konfiguration. Die Einordnung der Daten bleibt in der App und Dokumentation zugänglich. Nichts wurde veröffentlicht.
