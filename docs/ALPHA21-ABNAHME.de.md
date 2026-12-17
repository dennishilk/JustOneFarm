# Alpha 2.1 · Dein nächster AH-Test

**Vor dem einstündigen Oger-Benchmark zuerst den Preisweg prüfen.** Spiel schließen, den bisherigen Addonordner durch den enthaltenen Ordner `JustOneFarm` ersetzen. SavedVariables behalten. Der Hotfix benötigt keine Datenbereinigung oder neue Migration.

1. Forever starten; andere Preisaddons für den ersten Test deaktiviert lassen.
2. In Unterstadt das AH öffnen. Marktbezeichner `EU-Normal-PvE` prüfen; Scanner aktivieren, falls er noch aus ist.
3. Scanmethode **Automatisch (Browse bevorzugt)** lassen. Oben am Blizzard-AH den gewohnten Just-One-Farm-Scanbutton drücken.
4. Erwartet: Warte auf Serverantwort → Datensätze werden empfangen/verarbeitet → bei Bedarf Iteminformationen → Scan abgeschlossen. Größere AH-Bestände dürfen schrittweise laden. Bei Serverdrosselung wird gewartet; keine zweite vollständige Anfrage erzwingen.
5. In Preise die tatsächlich verwendete Methode prüfen. **Browse: Mindestpreise** ist eine Zusammenfassung, keine Median-/Einzelangebotsauswertung.
6. Mehrere aktuelle AH-Items vergleichen: Handelsware, Stapel und Ausrüstung mit Variante. Angezeigte Stückpreise mit dem AH vergleichen. Beispielrechnung nur als Kontrolle: 335 Kupfer × 20 = 67 Silber; der aktuelle Preis ist nicht fest codiert.
7. Bei Varianten ohne eindeutige Linkzuordnung muss ein Wert unbekannt bleiben, statt zum falschen Basispreis zu werden. Die Liste kann den nativen Key mit Mindestpreis trotzdem korrekt führen. Zuordnungshinweise beachten.
8. `/reload` ausführen und prüfen, ob der erfolgreich geladene Preisstand erhalten ist. Historie, Profile, Positionen und Haltbarkeitseinstellungen ebenfalls kurz ansehen.
9. Optional Auctionator wieder aktivieren, dort dessen normalen Scan durchführen und im bestehenden Providerdialog Auctionator vor den eigenen Daten wählen. Quelle und Preisalter prüfen. Just One Farm darf dafür keinen eigenen Zusatzscan starten.
10. Erst bei plausiblen Preiswerten den einstündigen Krol’Dok-Lauf beginnen; vorher normal selbst reparieren. Keine Änderungen am bewährten Widget nötig.

## Wenn es erneut nicht klappt

Direkt `/jof diagnostics` kopieren. Ein weiterer Klick während der lokalen Sperre ist kein Diagnoseverlust mehr. Wichtig sind `scan.current.*`, `scan.lastAttempt.*`, `scan.lastSuccess.*` und `scan.lastFailure.*` einschließlich Methode, Requests, Events, erster Antwort, Zahlen und Fehlerkategorien. Die alte `scan.*`-Kurzgruppe allein reicht künftig nicht.

Zusätzlich genügen: AH offen/geschlossen, gewählte Methode, andere aktive Preisaddons und ein Screenshot des aktuellen Status. Keine Chatlogs oder fremden Spielernamen nötig. Ein unbekannter Serverzustand bleibt UNKNOWN. Ein Scan nach AH-Schließung oder ersetzender fremder Suche wird verworfen; Altpreise bleiben erhalten.

Der lokale Countdown ist **keine Servergarantie**. Replikation behält 15 Minuten lokalen Abstand; Browse verwendet seinen eigenen Abstand. Keine SavedVariables-Sperre löschen und keinen Requestspam versuchen. Beim neuen Browse-Test ist die alte lokale Replikationssperre kein Grund, dieselbe nicht funktionierende Anfrage erneut zu senden.
