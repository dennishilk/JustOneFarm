# Kurzer Ingame-Test · Alpha 3

Diese Prüfung ist offen; die automatisierten Mocks ersetzen sie nicht.

1. Spiel schließen, SavedVariables sichern, Addonordner aus dem Alpha-3-ZIP ersetzen. `/jof about`: Portrait sichtbar, Bart/Kappe vollständig, Horde-Bezug und alle Angaben lesbar. Linkzeilen jeweils anklicken und die vollständige URL mit Strg+C prüfen. Fenstergröße und DE/EN wechseln.
2. `/jof prices`: mit vorhandenem Auctioneer „Automatisch“ bzw. „Auctioneer bevorzugen“ wählen. Einen bekannten Gegenstand im Tooltip ansehen; Preis und Quelle gegen Auctioneer vergleichen. Kein eigener Scan darf dabei starten. Ohne Daten den Fallback prüfen. „Nur eigene Scans / manuelle Preise“ muss externe Daten ausschließen. Bestehende Profile sollen ihre alte eigene Reihenfolge behalten.
3. Die eigene manuelle AH-Scan-Schaltfläche und Diagnose wie bisher prüfen. Fehlgeschlagene Versuche dürfen alte Preise nicht löschen. Preise für Itemvarianten und Stück/Stapel vergleichen.
4. Im Entzauberungstab ein eigenes Item wählen. Bestätigte Beobachtung wie bisher selbst vorbereiten, genau ein Item entzaubern, Ergebnis bestätigen. Quellenitem und Material dürfen im Netto nicht gleichzeitig zählen. Stichprobe und Materialpreise prüfen. Importierte Referenzen nur mit echten, selbst geprüften Daten ausprobieren; die Beispiele im Handbuch sind fiktiv.
5. Kurzen Farmlauf durchführen. Haupthand, Schild/Nebenhand, Gesamtdurchschnitt/Minimum, Schwellen, Warnungsabstände und manuellen Wechsel prüfen. Lauf und bisherige Statistiken bleiben erhalten; Wechsel erscheint im Bericht.
6. Bericht kopieren, speichern und `/reload`. Historie, Preise, Profile, Positionen und eigene Daten bleiben erhalten. Bei neuen Installationen gibt es keine ungefragte lokale Login-/Ziel-Chatmeldung. Optional aktivierte lokale Meldungen dürfen nie öffentlich verschickt werden.

Wenn ein neuer Fehler auftritt, die lokale Diagnose kopieren. Nach erfolgreicher Abnahme kann ein getaggter GitHub-/CurseForge-Alpha-Release erstellt werden; die Veröffentlichung ist hier noch nicht ausgeführt.
