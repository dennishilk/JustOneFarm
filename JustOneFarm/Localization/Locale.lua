local _, J = ...
local en={
 taken="Damage taken",absorbed="Absorbs",market="Market",observationsEnabled="Save local disenchant observations",unknown="Unknown",unavailable="Unavailable",copper="c",futureDB="Newer database detected. Open it with a matching addon version; no data was changed.",identityMissing="Character identity unavailable. Recording is disabled.",
 overview="Overview",loot="Loot",damage="Damage",healing="Healing",defensive="Defensive",resources="Resources",disenchant="Disenchant",history="History",compare="Compare",inventory="Holdings",settings="Settings",diagnostics="Diagnostics",about="About",prices="Prices",
 start="Start",pause="Pause",resume="Resume",stop="Finish",save="Save",reset="New run",close="Close",export="Export",cancel="Cancel",delete="Delete",apply="Apply",refresh="Refresh",revalue="Revalue copy",confirmDelete="Click again to delete",saved="Run saved.",running="Recording",paused="Paused",stopped="Finished",idle="Ready for a new farm",test="TEST VERSION · Client validation pending",
 duration="Farm duration",combatTime="Active combat time",raw="Looted coins",sales="Realized farm sales",vendor="Held loot · vendor estimate",ah="Held loot · AH estimate",gross="Gross value",repairs="Repairs · assigned actual",repairEstimate="Repairs · manual estimate",guildRepair="Guild-funded repairs",consumables="Consumable cost · assigned",costs="Other assigned costs",fees="Estimated AH cut",net="Expected net value",realized="Realized balance",perHour="Expected net / hour",bosses="Confirmed encounters",deaths="Deaths",kills="Enemy kills unavailable",missing="Items with missing prices",stale="Items with old prices",quarantine="Unassigned item outflows",external="Materials from pre-existing items",
 noSession="Press Start or New run to begin.",noData="No recorded data yet.",noCombat="No readable completed combat segments yet. Enable the native damage meter and finish a fight.",partial="Partial data · check diagnostics",combatCaveat="Completed native segments only. Hit counts, critical hits, avoidance and effect attribution are not exposed by the inspected API.",healingCaveat="Native HealingDone value; effective/overheal/self-healing split is not confirmed. No effect origins inferred.",defensiveCaveat="Native damage taken and absorbs when readable. Blocks, dodges, buff uptime and item procs remain unavailable.",
 name="Item / ability",count="Count",value="Value",source="Source",age="Price age",received="Received",held="Held",quality="Quality",sort="Sort",search="Search",notes="Run label / notes",total="Total",share="Share",seconds="s",notMeasured="Not measured",baseline="Repair quote at start",quote="Current merchant repair quote",repairWarning="Merchant quotes include prior damage. Assign only this run's share with /jof repair COPPER. Guild-funded: /jof guildrepair COPPER.",
 priceHelp="Open AH, then Scan. No automatic queries. /jof price ITEMLINK COPPER sets an exact variant price. Priority: manual > own scan > Auctionator > TSM > Auctioneer.",scan="Scan AH",scanWait="Waiting for server replication",scanWork="Reading results",scanDone="Scan complete",scanFailed="Scan unavailable, throttled or timed out; no prices replaced.",scanCooldown="Please wait before another scan (local 15-minute minimum).",scanCancelled="Scan cancelled; existing prices kept.",priceUnknownAge="Age unknown",days="days",manual="Manual",own="Own AH snapshot",vendorSource="Vendor",unknownSource="Source uncertain",lootSource="Loot window (source not confirmed)",questSource="Quest",gatherSource="Gather / skin / fish (likely)",deSource="Disenchant",otherSource="Other receipt · excluded",bankWarning="Snapshot of carried and equipped items only. Bank and guild bank are not read by this build.",snapshot="Capture holdings",snapshotAt="Last captured",purchaseCost="Manual cost basis",investmentHelp="/jof basis ITEMLINK COPPER sets the total cost basis for that exact variant. Holdings are estimates, separate from farm income.",
 deUnknown="No verified Forever disenchant table is bundled. Probabilities unknown.",deHelp="Arm: /jof disenchant ITEMLINK, then disenchant that one item yourself. Keep the loot window open until the materials are received. Finish recording with the button below. Pre-existing inputs are excluded from farm profit.",finishDE="Confirm DE result",abortDE="Cancel DE capture",deArmed="Disenchant capture armed. Now disenchant exactly that item.",deFailed="Result not confirmed: need a successful disenchant cast, one missing source item and received materials. No conversion recorded.",deSaved="Disenchant result recorded.",deExternal="Pre-existing input · materials excluded from farm profit",deFarm="Farm input · materials replace original value",observations="Local observations",sample="Sample size",empirical="Observed frequency · not a guaranteed drop chance",expected="Observed mean value",unknownMaterials="Missing material prices; expected value incomplete",deNotArmed="Unassigned disenchant loot excluded. Arm capture before the next disenchant.",
 deleteHint="Select a run; click Delete twice within 5 seconds.",compareHint="Select two saved runs in History, then open Compare. Random loot, prices and enemies affect the result.",select="Select",selected="Selected",retention="History: maximum 100 runs / 90 days by default. Change via /jof retention COUNT DAYS.",restore="Open report",historical="Saved price snapshot",newValuation="New valuation copy",offline="Resumed as paused after login; offline time excluded.",runBoundary="A fight crossed a run/pause boundary and was excluded.",
 autoStart="Start on instance entry",autoStop="Finish on instance exit",resetSave="Save previous run on reset",resumeLogin="Continue after login (as paused)",historyLimit="History retention",tooltip="Item tooltip prices",tooltipExtended="Detailed tooltips",tooltipShift="Tooltip only while Shift is held",scanner="Own AH scanner (manual)",gear="Equipment snapshot",widget="Live widget",widgetCombatHide="Hide widget in combat",widgetActive="Show widget only while running",minimap="Minimap button",locked="Lock window positions",scale="Window scale",alpha="Window opacity",language="Language",account="Account settings",personal="Character settings",profile="Profiles",configHelp="/jof profile save NAME · /jof profile load NAME · /jof settings export · /jof settings import JOF1;... · /jof set scale 1.0 · /jof set alpha 0.96 · /jof fee 500 (5%)",
 moduleWarning="Changing modules pauses the run. Resume after checking the new settings.",moneyUnclassified="Wallet changes are informational and excluded from farm income. /jof sale ITEMLINK COUNT TOTAL_COPPER assigns a farm sale. /jof return ITEMLINK COUNT restores a transferred farm item.",money="Wallet change (unclassified)",repairManual="Repair apportionment requires manual confirmation in this build.",consumableHelp="/jof consume COPPER assigns a confirmed consumable cost. Bag decreases alone never imply use.",capturePending="Disenchant capture pending; confirm or cancel before changing the run.",
 interface="Interface",client="Client",version="Addon version",schema="Database version",secretGuard="Secret value guard",registered="Registered events",errors="Diagnostic counters",coverage="Combat coverage",provider="Price providers",notTested="No live client test performed",disabled="Disabled",enabled="Enabled",yes="Yes",no="No",help="Commands: /jof start, pause, resume, stop, save, reset, status, loot, damage, healing, defensive, history, compare, prices, config, export [markdown|csv|json|text], diagnostics, help. See the included handbook for accounting commands.",invalid="Invalid command or value. /jof help",combatBlocked="Please wait until combat ends.",noPrivacy="Local SavedVariables only. No telemetry, network calls or automatic chat reports.",aboutText="Just One Farm — Farm smarter, not harder.\nDennis Hilk (nebu) · MIT\nwww.dennishilk.com\ngithub.com/dennishilk\nyoutube.com/@dennishilk\n\nNo verified client test yet. This build records only accessible data.",exportTitle="Copy report · Ctrl+A, Ctrl+C",anonymize="Anonymous export",settingsExport="Copy settings",copied="Text ready to copy.",notesSaved="Label saved.",feeHelp="AH cut estimate: 0 by default; configure explicitly with /jof fee BASIS_POINTS. Listing deposits and sale probability are unknown.",partialPrices="Estimates exclude unknown prices and unassigned outflows.",damageTaken="Damage taken",absorbs="Absorbs",ownCast="Successful local spell casts",healthMin="Minimum readable health",resourceMin="Minimum readable resource",resourceMean="Mean of event samples (not time-weighted)",resourceCaveat="Only readable player resource events. No inferred mana spent, regeneration or drinking pauses.",gearCaptured="Equipped links captured; talents and set bonuses are not inferred.",settingsImported="Settings imported.",profileSaved="Profile operation completed.",pending="Pending",outflow="Unassigned outflow excluded",sampleUnknown="No observations yet",returnHint="Bank, trade, mail and equipment moves never create loot. Unassigned decreases are excluded until resolved.",run="Farm run",time="Time",date="Date",method="Valuation method",status="Status",info="Details",repairLogged="Repair share recorded.",costLogged="Cost recorded.",saleLogged="Sale recorded; stock value removed.",priceLogged="Manual price saved for future receipts.",summary="Summary",priceSnapshot="Price captured at receipt",resetDiscard="Discard on reset requires confirmation: /jof reset discard",full="Details",compact="Compact",warning="Review needed",unitPrice="Unit price",incCombat="Recording continues while this window is closed.",noHistory="No saved runs.",setLabel="Save label",netWarning="Expected net includes unsold stock. Realized balance lists confirmed cash flows only.",repairNoAuto="Automatic repair apportionment unavailable",profileMinimal="Minimal farmer",profileAoE="AoE farmer",profileEnchanter="Enchanter",profileCollector="Collector",profileInvestment="Investment",profileFull="Full supported analysis"
}
local de={
 taken="Erlittener Schaden",absorbed="Absorbiert",market="Markt",observationsEnabled="Eigene Entzauberungsstatistik speichern",unknown="Unbekannt",unavailable="Nicht verfügbar",copper="k",futureDB="Neuere Datenbank erkannt. Passende Addon-Version verwenden; Daten wurden nicht verändert.",identityMissing="Charakteridentität nicht verfügbar. Aufzeichnung deaktiviert.",overview="Übersicht",loot="Beute",damage="Schaden",healing="Heilung",defensive="Defensive",resources="Ressourcen",disenchant="Entzauberung",history="Historie",compare="Vergleich",inventory="Depot",settings="Einstellungen",diagnostics="Diagnose",about="Über",prices="Preise",start="Start",pause="Pause",resume="Fortsetzen",stop="Beenden",save="Speichern",reset="Neuer Lauf",close="Schließen",export="Exportieren",cancel="Abbrechen",delete="Löschen",apply="Anwenden",refresh="Aktualisieren",revalue="Neu bewertete Kopie",confirmDelete="Zum Löschen erneut klicken",saved="Lauf gespeichert.",running="Aufzeichnung läuft",paused="Pausiert",stopped="Beendet",idle="Bereit für einen neuen Farmlauf",test="TESTVERSION · Client-Prüfung steht aus",
 duration="Farmdauer",combatTime="Aktive Kampfzeit",raw="Geplündertes Rohgold",sales="Realisierte Farmverkäufe",vendor="Vorhandene Beute · Händlerschätzung",ah="Vorhandene Beute · AH-Schätzung",gross="Bruttowert",repairs="Reparaturen · tatsächlich zugeordnet",repairEstimate="Reparaturen · manuell geschätzt",guildRepair="Reparaturen aus Gildengold",consumables="Verbrauchskosten · zugeordnet",costs="Weitere zugeordnete Kosten",fees="Geschätzte AH-Verkaufsgebühr",net="Erwarteter Nettowert",realized="Realisierte Bilanz",perHour="Erwartetes Netto / Stunde",bosses="Bestätigte Begegnungen",deaths="Tode",kills="Gegnerzahl nicht verfügbar",missing="Gegenstände ohne Preis",stale="Gegenstände mit alten Preisen",quarantine="Ungeklärte Warenabgänge",external="Material aus vorher vorhandenen Items",noSession="Mit Start oder Neuer Lauf beginnen.",noData="Noch keine Daten aufgezeichnet.",noCombat="Noch keine lesbaren abgeschlossenen Kampfsegmente. Natives Schadensmeter aktivieren und einen Kampf beenden.",partial="Unvollständige Daten · siehe Diagnose",combatCaveat="Nur abgeschlossene native Segmente. Trefferzahlen, kritische Treffer, Vermeidung und Effektherkunft bietet die geprüfte API nicht.",healingCaveat="Wert aus nativem HealingDone; effektive Heilung, Überheilung und Selbstheilung sind nicht getrennt bestätigt. Keine Herkunft aus Items abgeleitet.",defensiveCaveat="Nativer erlittener Schaden und Absorption, soweit lesbar. Blocken, Ausweichen, Buff-Uptime und Itemprocs bleiben nicht verfügbar.",
 name="Gegenstand / Fähigkeit",count="Anzahl",value="Wert",source="Quelle",age="Preisalter",received="Erhalten",held="Vorhanden",quality="Qualität",sort="Sortierung",search="Suchen",notes="Laufbezeichnung / Notizen",total="Gesamt",share="Anteil",seconds="s",notMeasured="Nicht gemessen",baseline="Reparaturangebot zu Beginn",quote="Aktuelles Händler-Reparaturangebot",repairWarning="Händlerpreise enthalten Vorschäden. Nur den Laufanteil mit /jof repair KUPFER zuordnen. Gildengold: /jof guildrepair KUPFER.",priceHelp="AH öffnen, dann scannen. Keine automatischen Abfragen. /jof price ITEMLINK KUPFER setzt den Preis der genauen Variante. Priorität: manuell > eigener Scan > Auctionator > TSM > Auctioneer.",scan="AH scannen",scanWait="Warte auf Server-Replikation",scanWork="Ergebnisse werden gelesen",scanDone="Scan abgeschlossen",scanFailed="Scan nicht verfügbar, gedrosselt oder Zeitlimit erreicht; Preise nicht ersetzt.",scanCooldown="Vor erneutem Scan warten (lokal mindestens 15 Minuten).",scanCancelled="Scan abgebrochen; bisherige Preise bleiben erhalten.",priceUnknownAge="Alter unbekannt",days="Tage",manual="Manuell",own="Eigener AH-Stand",vendorSource="Händler",unknownSource="Herkunft unklar",lootSource="Beutefenster (Herkunft unbestätigt)",questSource="Quest",gatherSource="Sammeln / Kürschnern / Angeln (vermutet)",deSource="Entzauberung",otherSource="Sonstiger Erhalt · ausgeschlossen",bankWarning="Diese Version erfasst Taschen und angelegte Ausrüstung. Bank und Gildenbank werden nicht ausgelesen.",snapshot="Bestand erfassen",snapshotAt="Zuletzt erfasst",purchaseCost="Manuelle Anschaffungskosten",investmentHelp="/jof basis ITEMLINK KUPFER setzt die Gesamtkosten der genauen Variante. Depotwerte werden getrennt vom Farmgewinn geschätzt.",deUnknown="Keine bestätigte Forever-Entzauberungstabelle enthalten. Wahrscheinlichkeiten unbekannt.",deHelp="Vorbereiten: /jof disenchant ITEMLINK. Danach genau dieses Item selbst entzaubern. Beutefenster bis zum Materialerhalt offen halten und unten bestätigen. Vorher vorhandene Items zählen nicht zum Farmgewinn.",finishDE="Entzauberung bestätigen",abortDE="Erfassung abbrechen",deArmed="Erfassung vorbereitet. Jetzt genau dieses Item entzaubern.",deFailed="Ergebnis unbestätigt: erfolgreicher Entzauberungszauber, ein fehlendes Quellitem und erhaltenes Material erforderlich. Keine Umwandlung verbucht.",deSaved="Entzauberungsergebnis erfasst.",deExternal="Vorher vorhandenes Item · Material vom Farmgewinn ausgeschlossen",deFarm="Farmitem · Material ersetzt ursprünglichen Wert",observations="Eigene Beobachtungen",sample="Stichprobengröße",empirical="Beobachtete Häufigkeit · keine garantierte Dropchance",expected="Beobachteter mittlerer Wert",unknownMaterials="Materialpreise fehlen; Erwartungswert unvollständig",deNotArmed="Ungeklärtes Entzauberungsmaterial ausgeschlossen. Erfassung vor der nächsten Entzauberung vorbereiten.",deleteHint="Lauf auswählen; Löschen zweimal innerhalb von 5 Sekunden anklicken.",compareHint="Zwei Läufe in der Historie auswählen, dann Vergleich öffnen. Zufallsloot, Preise und Gegner beeinflussen das Ergebnis.",select="Auswählen",selected="Ausgewählt",retention="Standard: höchstens 100 Läufe / 90 Tage. Ändern: /jof retention ANZAHL TAGE.",restore="Bericht öffnen",historical="Gespeicherter Preisstand",newValuation="Neu bewertete Kopie",offline="Nach Anmeldung pausiert wiederaufgenommen; Offlinezeit ausgeschlossen.",runBoundary="Kampf über Lauf- oder Pausengrenze wurde ausgeschlossen.",
 autoStart="Bei Instanzeintritt starten",autoStop="Bei Instanzverlassen beenden",resetSave="Vorherigen Lauf beim Reset speichern",resumeLogin="Nach Anmeldung pausiert fortsetzen",historyLimit="Aufbewahrung",tooltip="Preise im Gegenstandstooltip",tooltipExtended="Ausführliche Tooltips",tooltipShift="Tooltip nur bei gedrückter Umschalttaste",scanner="Eigener AH-Scanner (manuell)",gear="Ausrüstungssnapshot",widget="Live-Widget",widgetCombatHide="Widget im Kampf ausblenden",widgetActive="Widget nur während Aufzeichnung anzeigen",minimap="Minimap-Symbol",locked="Fensterpositionen fixieren",scale="Fensterskalierung",alpha="Fenstertransparenz",language="Sprache",account="Account-Einstellungen",personal="Charakter-Einstellungen",profile="Profile",configHelp="/jof profile save NAME · /jof profile load NAME · /jof settings export · /jof settings import JOF1;... · /jof set scale 1.0 · /jof set alpha 0.96 · /jof fee 500 (5 %)",moduleWarning="Modulwechsel pausiert den Lauf. Nach Prüfung der Einstellungen fortsetzen.",moneyUnclassified="Goldbestandsänderungen sind informativ und zählen nicht als Farmgewinn. /jof sale ITEMLINK ANZAHL GESAMTKUPFER ordnet einen Farmverkauf zu. /jof return ITEMLINK ANZAHL stellt transferierte Farmbeute wieder her.",money="Goldbestandsänderung (ungeklärt)",repairManual="Reparaturanteile benötigen in dieser Version manuelle Bestätigung.",consumableHelp="/jof consume KUPFER ordnet bestätigte Verbrauchskosten zu. Taschenabgänge gelten allein nicht als Verbrauch.",capturePending="Entzauberungserfassung offen; vor Laufwechsel bestätigen oder abbrechen.",interface="Interface",client="Client",version="Addon-Version",schema="Datenbankversion",secretGuard="Secret-Value-Prüfung",registered="Registrierte Events",errors="Diagnosezähler",coverage="Kampfdatenabdeckung",provider="Preisprovider",notTested="Kein Test im echten Client durchgeführt",disabled="Deaktiviert",enabled="Aktiviert",yes="Ja",no="Nein",help="Befehle: /jof start, pause, resume, stop, save, reset, status, loot, damage, healing, defensive, history, compare, prices, config, export [markdown|csv|json|text], diagnostics, help. Buchhaltungsbefehle stehen im Handbuch.",invalid="Ungültiger Befehl oder Wert. /jof help",combatBlocked="Bitte Kampfende abwarten.",noPrivacy="Nur lokale SavedVariables. Keine Telemetrie, Netzwerkaufrufe oder automatischen Chatberichte.",aboutText="Just One Farm — Farm smarter, not harder.\nDennis Hilk (nebu) · MIT\nwww.dennishilk.com\ngithub.com/dennishilk\nyoutube.com/@dennishilk\n\nClient-Test steht aus. Nur zugängliche Daten werden erfasst.",exportTitle="Bericht kopieren · Strg+A, Strg+C",anonymize="Anonymer Export",settingsExport="Einstellungen kopieren",copied="Text steht zum Kopieren bereit.",notesSaved="Bezeichnung gespeichert.",feeHelp="AH-Gebühr standardmäßig 0; ausdrücklich mit /jof fee BASISPUNKTE einstellen. Auktionsanzahlungen und Verkaufswahrscheinlichkeit sind unbekannt.",partialPrices="Schätzung ohne fehlende Preise und ungeklärte Warenabgänge.",damageTaken="Erlittener Schaden",absorbs="Absorbiert",ownCast="Erfolgreiche eigene Zauber",healthMin="Niedrigste lesbare Gesundheit",resourceMin="Niedrigste lesbare Ressource",resourceMean="Mittel der Event-Stichproben (nicht zeitgewichtet)",resourceCaveat="Nur lesbare Ressourcenereignisse des Spielers. Kein abgeleiteter Manaverbrauch, keine Regeneration oder Trinkpausen.",gearCaptured="Ausrüstungslinks erfasst; Talente und Setboni werden nicht abgeleitet.",settingsImported="Einstellungen importiert.",profileSaved="Profilvorgang abgeschlossen.",pending="Ausstehend",outflow="Ungeklärter Abgang ausgeschlossen",sampleUnknown="Noch keine Beobachtungen",returnHint="Bank, Handel, Post und Ausrüstungswechsel erzeugen keine Beute. Ungeklärte Abgänge bleiben bis zur Zuordnung ausgeschlossen.",run="Farmlauf",time="Zeit",date="Datum",method="Bewertungsmethode",status="Status",info="Details",repairLogged="Reparaturanteil erfasst.",costLogged="Kosten erfasst.",saleLogged="Verkauf erfasst; Warenwert entfernt.",priceLogged="Manueller Preis für zukünftigen Erhalt gespeichert.",summary="Zusammenfassung",priceSnapshot="Preis bei Beuteerhalt",resetDiscard="Verwerfen erfordert Bestätigung: /jof reset discard",full="Details",compact="Kompakt",warning="Prüfung erforderlich",unitPrice="Stückpreis",incCombat="Die Aufzeichnung läuft bei geschlossenem Fenster weiter.",noHistory="Keine gespeicherten Läufe.",setLabel="Bezeichnung speichern",netWarning="Erwartetes Netto enthält unverkaufte Waren. Realisierte Bilanz enthält nur bestätigte Geldflüsse.",repairNoAuto="Automatische Reparaturzuordnung nicht verfügbar",profileMinimal="Minimalistischer Farmer",profileAoE="AoE-Farmer",profileEnchanter="Verzauberer",profileCollector="Sammler",profileInvestment="Wirtschaft und Investment",profileFull="Vollständige unterstützte Analyse"
}
en["goalFree"]="Free farming";de["goalFree"]="Freies Farmen"
en["goal_free"]="Free farming";de["goal_free"]="Freies Farmen"
en["goal_time"]="Time limit";de["goal_time"]="Zeitlimit"
en["goal_raw"]="Looted gold goal";de["goal_raw"]="Rohgoldziel"
en["goal_net"]="Estimated net goal";de["goal_net"]="Geschätztes Nettoziel"
en["goal_item"]="Item quantity";de["goal_item"]="Gegenstandsmenge"
en["goal_runs"]="Confirmed instance runs";de["goal_runs"]="Bestätigte Instanzläufe"
en["goalReached"]="Farm goal reached. Recording continues.";de["goalReached"]="Farmziel erreicht. Aufzeichnung läuft weiter."
en["goalReachedShort"]="Goal reached";de["goalReachedShort"]="Ziel erreicht"
en["goalConfig"]="New farm run";de["goalConfig"]="Neuer Farmlauf"
en["remaining"]="remaining";de["remaining"]="verbleibend"
en["goalTarget"]="Target";de["goalTarget"]="Zielwert"
en["goalItem"]="Item link or item ID";de["goalItem"]="Itemlink oder Item-ID"
en["goalAction"]="On reaching the goal";de["goalAction"]="Bei Zielerreichung"
en["goalManual"]="Show reached; finish manually";de["goalManual"]="Erreicht anzeigen; manuell beenden"
en["goalNotify"]="Notify and continue recording";de["goalNotify"]="Benachrichtigen und weiter aufzeichnen"
en["goalFinish"]="Finish after combat and confirmed loot";de["goalFinish"]="Nach Kampf und bestätigtem Loot beenden"
en["goalSave"]="Finish and save after confirmed loot";de["goalSave"]="Nach bestätigtem Loot beenden und speichern"
en["goalMinutes"]="Minutes";de["goalMinutes"]="Minuten"
en["goalGold"]="Gold";de["goalGold"]="Gold"
en["goalCount"]="Quantity";de["goalCount"]="Anzahl"
en["goalReachedAt"]="Reached at elapsed time";de["goalReachedAt"]="Erreicht bei Laufzeit"
en["goalOverrun"]="Recording after goal";de["goalOverrun"]="Aufzeichnung nach Ziel"
en["finishPending"]="Finish pending: combat";de["finishPending"]="Abschluss ausstehend: Kampf"
en["awaitLoot"]="Awaiting your loot confirmation";de["awaitLoot"]="Warte auf deine Lootbestätigung"
en["goalReachedState"]="Goal reached; recording continues";de["goalReachedState"]="Ziel erreicht; Aufzeichnung läuft"
en["finishWait"]="Recording continues. Finish outside combat after all loot is received.";de["finishWait"]="Aufzeichnung läuft weiter. Außerhalb des Kampfes nach vollständigem Loot beenden."
en["confirmLootFinish"]="Loot complete: finish run";de["confirmLootFinish"]="Loot vollständig: Lauf beenden"
en["goalSafety"]="Automatic finish requires your loot-complete confirmation; the client cannot prove all corpses are looted.";de["goalSafety"]="Automatischer Abschluss braucht deine Lootbestätigung; der Client bestätigt nicht, dass alle Leichen geplündert sind."
en["confirmRun"]="Confirm one completed instance run";de["confirmRun"]="Einen vollständigen Instanzlauf bestätigen"
en["previousSave"]="Save previous run";de["previousSave"]="Vorherigen Lauf speichern"
en["previousDiscard"]="Discard previous run";de["previousDiscard"]="Vorherigen Lauf verwerfen"
en["more"]="More";de["more"]="Weitere Aktionen"
en["ascending"]="Ascending";de["ascending"]="Aufsteigend"
en["descending"]="Descending";de["descending"]="Absteigend"
en["unit"]="Unit value";de["unit"]="Stückwert"
en["rate"]="Net / hour";de["rate"]="Netto / Stunde"
en["simpleView"]="Simple dashboard";de["simpleView"]="Einfache Übersicht"
en["advanced"]="Detailed dashboard";de["advanced"]="Erweiterte Übersicht"
en["repairUnknown"]="Not assigned yet";de["repairUnknown"]="Noch nicht zugeordnet"
en["repairKnown"]="Assigned personal repairs";de["repairKnown"]="Zugeordnete persönliche Reparaturen"
en["repairAssign"]="Assign repair share";de["repairAssign"]="Reparaturanteil zuordnen"
en["repairProposals"]="Observed repair candidates";de["repairProposals"]="Beobachtete Reparaturvorgänge"
en["repairExplain"]="Select a run and confirm the share. Observations do not assign costs automatically.";de["repairExplain"]="Lauf auswählen und Anteil bestätigen. Beobachtungen ordnen Kosten niemals automatisch zu."
en["repairCopper"]="Amount in copper";de["repairCopper"]="Betrag in Kupfer"
en["personalCost"]="Personal gold";de["personalCost"]="Persönliches Gold"
en["guildCost"]="Guild-funded";de["guildCost"]="Gildengold"
en["uncertainNet"]="Estimate excludes unassigned repairs / incomplete prices.";de["uncertainNet"]="Schätzung ohne ungeklärte Reparaturen / fehlende Preise."
en["coverageNative"]="Read native segments";de["coverageNative"]="Übernommene native Segmente"
en["coverageUnknown"]="Total expected segment count cannot be proven.";de["coverageUnknown"]="Erwartete Gesamtzahl der Segmente nicht beweisbar."
en["coveragePartial"]="Combat data may be incomplete";de["coveragePartial"]="Kampfdaten möglicherweise unvollständig"
en["groupSpells"]="Group API-confirmed spell variants";de["groupSpells"]="API-bestätigte Fähigkeitsvarianten bündeln"
en["spellDetails"]="Show spell variants and IDs";de["spellDetails"]="Varianten und Spell-IDs anzeigen"
en["groupHelp"]="Only shared base spell IDs from C_SpellBook are grouped; equal names alone never merge effects.";de["groupHelp"]="Nur gemeinsame Basis-IDs aus C_SpellBook werden gebündelt; gleiche Namen allein verbinden keine Effekte."
en["vendorUnit"]="Vendor per item";de["vendorUnit"]="Händler pro Stück"
en["vendorTotal"]="Vendor total";de["vendorTotal"]="Händler gesamt"
en["ahUnit"]="AH per item";de["ahUnit"]="AH pro Stück"
en["ahTotal"]="AH total";de["ahTotal"]="AH gesamt"
en["lastSuccess"]="Last successful scan";de["lastSuccess"]="Letzter erfolgreicher Scan"
en["never"]="None";de["never"]="Keiner"
en["scanBusy"]="A scan is already active";de["scanBusy"]="Ein Scan ist bereits aktiv"
en["scanDisabled"]="Scanner is disabled";de["scanDisabled"]="Scanner ist deaktiviert"
en["scanClosed"]="Auction house is closed";de["scanClosed"]="Auktionshaus nicht geöffnet"
en["scanMarket"]="Choose market region and ruleset";de["scanMarket"]="Marktregion und Regelwerk auswählen"
en["scanUnsupported"]="Required API is unavailable";de["scanUnsupported"]="Benötigte API nicht verfügbar"
en["scanThrottled"]="Server is not ready / throttled";de["scanThrottled"]="Server nicht bereit / gedrosselt"
en["scanPaused"]="Scan processing paused during combat";de["scanPaused"]="Scanverarbeitung im Kampf pausiert"
en["scanItemWait"]="Waiting for cached item information";de["scanItemWait"]="Warte auf zwischengespeicherte Iteminformationen"
en["scanIncomplete"]="Scan incomplete; old prices retained";de["scanIncomplete"]="Scan unvollständig; alte Preise behalten"
en["scanTimeout"]="Scan timed out; old prices retained";de["scanTimeout"]="Scan mit Zeitüberschreitung; alte Preise behalten"
en["scanReason"]="Reason";de["scanReason"]="Grund"
en["scanElapsed"]="Elapsed scan time";de["scanElapsed"]="Verstrichene Scanzeit"
en["scanReceived"]="Offers received";de["scanReceived"]="Empfangene Angebote"
en["scanProcessed"]="Priced offers";de["scanProcessed"]="Bewertete Angebote"
en["scanUnique"]="Different variants";de["scanUnique"]="Unterschiedliche Varianten"
en["scanSkipped"]="Skipped / pending rows";de["scanSkipped"]="Übersprungene / offene Datensätze"
en["scanEvents"]="Replication events received";de["scanEvents"]="Empfangene Replikationsereignisse"
en["scanButton"]="Scan button at auction house";de["scanButton"]="Scan-Knopf am Auktionshaus"
en["region"]="Region";de["region"]="Region"
en["ruleset"]="Ruleset";de["ruleset"]="Regelwerk"
en["choose"]="Choose";de["choose"]="Auswählen"
en["marketConfirm"]="Confirm this market";de["marketConfirm"]="Diesen Markt bestätigen"
en["marketHelp"]="Region may be detected. Select the ruleset once; market identity is never guessed from hidden realm data.";de["marketHelp"]="Region kann erkannt werden. Regelwerk einmal auswählen; keine Vermutung aus verborgenen Realmdaten."
en["providerOrder"]="Price provider priority";de["providerOrder"]="Priorität der Preisprovider"
en["moveUp"]="Move up";de["moveUp"]="Nach oben"
en["moveDown"]="Move down";de["moveDown"]="Nach unten"
en["priceAgeDays"]="Price age warning in days";de["priceAgeDays"]="Preisalter-Warnung in Tagen"
en["tooltipVendor"]="Vendor prices";de["tooltipVendor"]="Händlerpreise"
en["tooltipAH"]="AH prices";de["tooltipAH"]="AH-Preise"
en["tooltipStack"]="Stack totals";de["tooltipStack"]="Stapelwerte"
en["tooltipSource"]="Price source";de["tooltipSource"]="Preisquelle"
en["tooltipAge"]="Price age";de["tooltipAge"]="Preisalter"
en["tooltipScan"]="Last successful scan";de["tooltipScan"]="Letzter erfolgreicher Scan"
en["tooltipDE"]="Disenchant materials";de["tooltipDE"]="Entzauberungsmaterialien"
en["tooltipExpected"]="Disenchant expected value";de["tooltipExpected"]="Entzauberungserwartungswert"
en["tooltipNoDuplicate"]="Hide own vendor line (native tooltip already shows it)";de["tooltipNoDuplicate"]="Eigene Händlerzeile ausblenden (natives Tooltip zeigt sie bereits)"
en["selectItem"]="Select item";de["selectItem"]="Gegenstand auswählen"
en["armDE"]="Prepare observation";de["armDE"]="Beobachtung vorbereiten"
en["dePickerHelp"]="Focus this field and Shift-click an item, paste its link or drag an item here. Disenchant it yourself, then confirm.";de["dePickerHelp"]="Feld fokussieren und Gegenstand mit Shift anklicken, Link einfügen oder Item hierher ziehen. Selbst entzaubern, danach bestätigen."
en["widgetHide"]="Hide widget";de["widgetHide"]="Widget ausblenden"
en["widgetShow"]="Show widget";de["widgetShow"]="Widget anzeigen"
en["widgetAlpha"]="Widget opacity";de["widgetAlpha"]="Widgettransparenz"
en["widgetFont"]="Widget font size";de["widgetFont"]="Widgetschriftgröße"
en["widgetMinimal"]="Minimal widget";de["widgetMinimal"]="Minimales Widget"
en["widgetBackground"]="Widget background";de["widgetBackground"]="Widgethintergrund"
en["widgetRaw"]="Widget: looted gold";de["widgetRaw"]="Widget: Rohgold"
en["widgetLoot"]="Widget: loot value";de["widgetLoot"]="Widget: Beutewert"
en["widgetRepairs"]="Widget: repair share";de["widgetRepairs"]="Widget: Reparaturanteil"
en["widgetNet"]="Widget: net estimate";de["widgetNet"]="Widget: Nettoschätzung"
en["widgetRate"]="Widget: net per hour";de["widgetRate"]="Widget: Netto pro Stunde"
en["widgetZone"]="Widget: zone";de["widgetZone"]="Widget: Gebiet"
en["widgetGoal"]="Widget: goal progress";de["widgetGoal"]="Widget: Zielfortschritt"
en["widgetHideMain"]="Hide widget while dashboard is open";de["widgetHideMain"]="Widget bei geöffneter Übersicht ausblenden"
en["resetPosition"]="Reset window positions";de["resetPosition"]="Fensterpositionen zurücksetzen"
en["minimapReset"]="Reset minimap position";de["minimapReset"]="Minimap-Position zurücksetzen"
en["minimapHelp"]="Left: dashboard. Right: widget / settings menu. Drag: move around minimap.";de["minimapHelp"]="Links: Übersicht. Rechts: Widget / Einstellungen. Ziehen: entlang Minimap verschieben."
en["notifyChat"]="Local chat notification";de["notifyChat"]="Lokale Chatmeldung"
en["notifyScreen"]="Small on-screen notification";de["notifyScreen"]="Dezente Bildschirmmeldung"
en["notifySound"]="Short notification sound";de["notifySound"]="Kurzer Signalton"
en["notifyWidget"]="Widget progress colour";de["notifyWidget"]="Widget-Fortschrittsfarbe"
en["notifyCombatSound"]="Allow sound in combat";de["notifyCombatSound"]="Signalton im Kampf erlauben"
en["goalWarnings"]="Adaptive goal warnings";de["goalWarnings"]="Adaptive Zielwarnungen"
en["general"]="General";de["general"]="Allgemein"
en["farming"]="Farming";de["farming"]="Farming"
en["notifications"]="Notifications";de["notifications"]="Benachrichtigungen"
en["modulesTitle"]="Modules";de["modulesTitle"]="Module"
en["dataSettings"]="Data and privacy";de["dataSettings"]="Daten und Datenschutz"
en["applyInput"]="Apply";de["applyInput"]="Übernehmen"
en["invalidGoal"]="Enter a valid goal and target. Item goals require a numeric ID or link.";de["invalidGoal"]="Gültiges Ziel eingeben. Gegenstandsziele benötigen eine Item-ID oder einen Link."
en["receivedOnly"]="Goal counts new farm receipts, not prior stock.";de["receivedOnly"]="Ziel zählt neue Farmbeute, keinen vorher vorhandenen Bestand."
en["legacyTest"]="Alpha 1: user test documented (1.60.1 / 71346). This build: not tested in game.";de["legacyTest"]="Alpha 1: Nutzertest dokumentiert (1.60.1 / 71346). Diese Version: noch nicht im Spiel getestet."
en["sort_date"]="Date";de["sort_date"]="Datum"
en["sort_duration"]="Duration";de["sort_duration"]="Dauer"
en["sort_net"]="Net value";de["sort_net"]="Nettowert"
en["sort_rate"]="Net / hour";de["sort_rate"]="Netto / Stunde"
en["historyMeta"]="Date / character / goal";de["historyMeta"]="Datum / Charakter / Ziel"
en["netDifference"]="Absolute / relative difference";de["netDifference"]="Absolute / relative Abweichung"
en["profileDescription"]="Enabled modules";de["profileDescription"]="Aktivierte Module"
en["deleteData"]="Delete this character data";de["deleteData"]="Daten dieses Charakters löschen"
en["deleteDataConfirm"]="Click again within 5 seconds to delete character history and holdings. Settings/prices stay.";de["deleteDataConfirm"]="Innerhalb von 5 Sekunden erneut klicken: Charakterhistorie und Depot löschen. Einstellungen/Preise bleiben."
en["settingsImport"]="Import settings";de["settingsImport"]="Einstellungen importieren"
en["settingsHelp"]="Edit values and press Apply. Appearance changes keep the farm running.";de["settingsHelp"]="Werte ändern und Übernehmen anklicken. Optische Änderungen unterbrechen den Lauf nicht."
en["showDetails"]="Show details";de["showDetails"]="Details anzeigen"
en["hideDetails"]="Hide details";de["hideDetails"]="Details ausblenden"
en["goalNotReached"]="Not reached";de["goalNotReached"]="Nicht erreicht"
en["goalNoLimit"]="No limit";de["goalNoLimit"]="Ohne Limit"
en["priceRevalue"]="Refresh active valuation explicitly";de["priceRevalue"]="Aktive Bewertung ausdrücklich aktualisieren"
en["lootUnknown"]="Receipt unresolved; see diagnostics";de["lootUnknown"]="Beutezuordnung unklar; siehe Diagnose"
en["historicalLegacy"]="Legacy price keys preserved; archived values unchanged.";de["historicalLegacy"]="Alte Preisschlüssel erhalten; archivierte Werte unverändert."
en["closeHint"]="Closes this window; recording continues.";de["closeHint"]="Schließt dieses Fenster; Aufzeichnung läuft weiter."
en["itemDrop"]="Item link / ID (Shift-click or drop)";de["itemDrop"]="Itemlink / ID (Shiftklick oder ablegen)"
en["saveDisabled"]="History disabled; explicit Save still stores a report.";de["saveDisabled"]="Historie deaktiviert; ausdrückliches Speichern legt trotzdem einen Bericht an."
en.legacyRunArchived="Interrupted Alpha 1 run archived without revaluation. Start a new run for stable item keys."
de.legacyRunArchived="Unterbrochener Alpha-1-Lauf ohne Neubewertung archiviert. Für stabile Itemschlüssel einen neuen Lauf starten."
en.widgetLabel_raw="Coins";de.widgetLabel_raw="Rohgold"
en.widgetLabel_loot="Loot";de.widgetLabel_loot="Beutewert"
en.widgetLabel_repairs="Repairs";de.widgetLabel_repairs="Reparaturen"
en.widgetLabel_net="Net estimate";de.widgetLabel_net="Netto geschätzt"
en.widgetLabel_perHour="Net/h";de.widgetLabel_perHour="Netto/h"
en.finishLootShort="Loot done";de.finishLootShort="Loot fertig"
en.widgetResetPosition="Reset widget position";de.widgetResetPosition="Widgetposition zurücksetzen"
en.marketCustom="Optional explicit market label (separate faction/house when applicable)";de.marketCustom="Optionaler Marktname (gegebenenfalls Fraktion/Handelshaus trennen)"
en.widgetDurability="Overall durability (average / minimum)";de.widgetDurability="Gesamtausrüstung (Durchschnitt / Minimum)"
en.widgetMainHand="Main-hand durability (slot 16)";de.widgetMainHand="Haltbarkeit der Haupthand (Platz 16)"
en.widgetOffHand="Off-hand / shield durability (slot 17)";de.widgetOffHand="Haltbarkeit der Nebenhand / Schild (Platz 17)"
en.widgetDurabilityBar="Show a durability bar below each enabled row";de.widgetDurabilityBar="Haltbarkeitsbalken unter jeder aktiven Anzeige"
en.durabilityWarning="Enable durability warnings";de.durabilityWarning="Haltbarkeitswarnungen aktivieren"
en.durabilityWarnChat="Durability warning in local chat";de.durabilityWarnChat="Haltbarkeitswarnung im lokalen Chat"
en.durabilityWarnScreen="Small on-screen durability warning";de.durabilityWarnScreen="Dezente Haltbarkeitswarnung auf dem Bildschirm"
en.durabilityWarnSound="Sound for durability warnings (also in combat)";de.durabilityWarnSound="Ton für Haltbarkeitswarnungen (auch im Kampf)"
en.durabilityGreen="Green above (%)";de.durabilityGreen="Grün oberhalb von (%)"
en.durabilityOrange="Orange up to and including (%)";de.durabilityOrange="Orange bis einschließlich (%)"
en.durabilityRed="Red below (%)";de.durabilityRed="Rot unterhalb von (%)"
en.durabilityThresholdHelp="Whole percentages: red boundary ≤ orange boundary < green boundary. Zero is always broken. Average gives each durable equipped item equal weight. Warnings use individual items, never the average. At most one combined alert every 15 seconds; unreadable values never count as repaired.";de.durabilityThresholdHelp="Ganze Prozentwerte: Rotgrenze ≤ Orangegrenze < Grüngrenze. Null bedeutet immer beschädigt. Der Durchschnitt gewichtet jedes ausgerüstete Teil mit Haltbarkeit gleich. Warnungen richten sich nach Einzelteilen, nie nach dem Durchschnitt. Höchstens eine Sammelmeldung alle 15 Sekunden; unlesbare Werte gelten nicht als repariert."
en.durability="Durability (min.)";de.durability="Haltbarkeit (min.)"
en.durabilityOverall="Overall (avg/min)";de.durabilityOverall="Gesamt (Mittel/Min.)"
en.durabilityMainHand="Main hand";de.durabilityMainHand="Haupthand"
en.durabilityOffHand="Off hand / shield";de.durabilityOffHand="Nebenhand / Schild"
en.durabilityAverage="Average durability";de.durabilityAverage="Durchschnittliche Haltbarkeit"
en.durabilityHelp="Each durable equipped item counts equally for the average. Warnings use individual pieces. Green >%d%%; yellow above %d%% to the green boundary; orange from %d%% to the orange boundary; red below that; zero means broken.";de.durabilityHelp="Für den Durchschnitt zählt jedes Teil mit Haltbarkeit gleich. Warnungen richten sich nach Einzelteilen. Grün >%d %%; Gelb oberhalb von %d %% bis zur Grüngrenze; Orange ab %d %% bis zur Orangegrenze; Rot darunter; Null bedeutet beschädigt."
en.durabilityPartial="* Some equipped values are unavailable; average and minimum cover readable pieces only.";de.durabilityPartial="* Einige Ausrüstungswerte sind nicht verfügbar; Durchschnitt und Minimum erfassen nur lesbare Teile."
en.durabilityNone="No durability";de.durabilityNone="Keine Haltbarkeit"
en.durabilityEmpty="No equipment";de.durabilityEmpty="Keine Ausrüstung"
en.durabilityEmptySlot="Empty";de.durabilityEmptySlot="Leer"
en.durabilityRepair="Repair recommended: %s (%s).";de.durabilityRepair="Reparatur empfohlen: %s (%s)."
en.durabilityBroken="%s: 0 %% — item broken!";de.durabilityBroken="%s: 0 %% — Gegenstand beschädigt!"
en.durabilityBrokenShort="Broken!";de.durabilityBrokenShort="Beschädigt!"
en.durabilityWarningTitle="Equipment warning:";de.durabilityWarningTitle="Ausrüstungswarnung:"
en.durabilityMore="and %d more";de.durabilityMore="und %d weitere"
en.durabilitySlot="Slot %d";de.durabilitySlot="Platz %d"
en.durabilityBandGreen="Good";de.durabilityBandGreen="Gut"
en.durabilityYellow="Worn";de.durabilityYellow="Abgenutzt"
en.durabilityBandYellow="Worn";de.durabilityBandYellow="Abgenutzt"
en.durabilityBandOrange="Low";de.durabilityBandOrange="Niedrig"
en.durabilityBandRed="Critical";de.durabilityBandRed="Kritisch"
en.durabilityBandBroken="Broken!";de.durabilityBandBroken="Beschädigt!"
en.equipmentChanges="Weapon and shield changes";de.equipmentChanges="Waffen- und Schildwechsel"
en.equipmentShow="Show equipment change log";de.equipmentShow="Ausrüstungswechsel anzeigen"
en.equipmentNoChanges="No observed weapon or shield changes in this run.";de.equipmentNoChanges="Keine beobachteten Waffen- oder Schildwechsel in diesem Lauf."
en.equipmentTruncated="The log reached its 200-entry limit; later changes are omitted.";de.equipmentTruncated="Das Protokoll hat die Grenze von 200 Einträgen erreicht; spätere Wechsel fehlen."
en.equipmentUnavailable="Some item identities were unavailable; the change log may be incomplete.";de.equipmentUnavailable="Einige Gegenstandskennungen waren nicht verfügbar; das Wechselprotokoll kann unvollständig sein."
en.equipmentReloadGap="Equipment changes while the addon was not observing cannot be reconstructed.";de.equipmentReloadGap="Ausrüstungswechsel außerhalb der laufenden Beobachtung lassen sich nicht rekonstruieren."
en.equipmentFrom="From";de.equipmentFrom="Von"
en.equipmentTo="To";de.equipmentTo="Zu"
en.durabilitySlots={"Head","Neck","Shoulders","Shirt","Chest","Waist","Legs","Feet","Wrists","Hands","Finger 1","Finger 2","Trinket 1","Trinket 2","Back","Main hand","Off hand / shield","Ranged","Tabard"}
de.durabilitySlots={"Kopf","Hals","Schultern","Hemd","Brust","Taille","Beine","Füße","Handgelenke","Hände","Finger 1","Finger 2","Schmuck 1","Schmuck 2","Rücken","Waffenhand","Schildhand / Schild","Distanzwaffe","Wappenrock"}
en.scanMethod="Scan method";de.scanMethod="Scanmethode"
en.scanMethod_auto="Automatic (prefer browse)";de.scanMethod_auto="Automatisch (Browse bevorzugt)"
en.scanMethod_browse="Browse: minimum prices";de.scanMethod_browse="Browse: Mindestpreise"
en.scanMethod_replicate="Replication: individual listings";de.scanMethod_replicate="Replikation: Einzelangebote"
en.scanWait="Waiting for server response";de.scanWait="Warte auf Serverantwort"
en.scanReceive="Receiving result rows";de.scanReceive="Datensätze werden empfangen"
en.scanWork="Processing result rows";de.scanWork="Datensätze werden verarbeitet"
en.scanCooldown="Local request cooldown";de.scanCooldown="Lokale Wiederholungssperre"
en.scanCountdown="Next local scan possible in";de.scanCountdown="Nächster lokaler Scan möglich in"
en.scanLocalOnly="This local countdown does not guarantee server readiness. Browse spacing: 15 seconds; replication spacing: 15 minutes.";de.scanLocalOnly="Dieser lokale Countdown garantiert keine Serverbereitschaft. Browse-Abstand: 15 Sekunden; Replikationsabstand: 15 Minuten."
en.scanSummaryScope="Browse provides minimum unit prices and quantities per native auction-house item key, not individual offers or measured medians. Unmapped variants remain unknown; previous valid prices stay stored.";de.scanSummaryScope="Browse liefert Mindeststückpreise und Mengen pro nativem AH-Gegenstandsschlüssel, keine Einzelangebote oder gemessenen Medianpreise. Nicht zuordenbare Varianten bleiben unbekannt; gültige Altpreise bleiben gespeichert."
en.scanErrorDetails="Error details";de.scanErrorDetails="Fehlerdetails"
en.scanStatusDetails="Status details";de.scanStatusDetails="Statusdetails"
en.scanLastFailure="Last actual failed scan";de.scanLastFailure="Letzter tatsächlich fehlgeschlagener Scan"
en.scanItem="Item";de.scanItem="Gegenstand"
en.scanReceived="Received result rows";de.scanReceived="Empfangene Datensätze"
en.scanProcessed="Priced result rows";de.scanProcessed="Bewertete Datensätze"
en.scanEvents="Relevant result events";de.scanEvents="Relevante Ergebnisereignisse"
en.scanReason_no_browse_response="No browse-response event was observed.";de.scanReason_no_browse_response="Kein Browse-Antwortereignis beobachtet."
en.scanReason_incomplete_browse_response="The server did not confirm a complete browse result before the deadline.";de.scanReason_incomplete_browse_response="Der Server bestätigte vor dem Zeitlimit kein vollständiges Browse-Ergebnis."
en.scanReason_no_replication_event="No replication-response event was observed.";de.scanReason_no_replication_event="Kein Replikations-Antwortereignis beobachtet."
en.scanReason_empty_replication_response="Replication events arrived without usable rows.";de.scanReason_empty_replication_response="Replikationsereignisse kamen ohne nutzbare Datensätze."
en.scanReason_local_request_spacing="Request blocked locally; the last actual scan report is retained.";de.scanReason_local_request_spacing="Anfrage lokal gesperrt; der letzte tatsächliche Scanbericht bleibt erhalten."
en.scanReason_server_not_ready="Server readiness API reports not ready.";de.scanReason_server_not_ready="Die Serverbereitschafts-API meldet nicht bereit."
en.scanReason_request_error="The scan request raised an API error. No raw error text was stored.";de.scanReason_request_error="Der Scanrequest löste einen API-Fehler aus. Roher Fehlertext wurde nicht gespeichert."
en.scanReason_request_rejected="The request API returned an explicit rejection.";de.scanReason_request_rejected="Die Anfrage-API gab eine ausdrückliche Ablehnung zurück."
en.scanReason_market_changed="The configured market changed; results were discarded.";de.scanReason_market_changed="Der konfigurierte Markt wurde geändert; Ergebnisse wurden verworfen."
en.scanReason_auction_house_closed="The auction house was closed.";de.scanReason_auction_house_closed="Das Auktionshaus wurde geschlossen."
en.scanReason_user="Cancelled by the player.";de.scanReason_user="Vom Spieler abgebrochen."
en.scanReason_module_disabled="Scanner module disabled.";de.scanReason_module_disabled="Scannermodul deaktiviert."
en.scanReason_browse_results_replaced="Browse results were replaced or shrank; scans were not mixed.";de.scanReason_browse_results_replaced="Browse-Ergebnisse wurden ersetzt oder verkleinert; Scans wurden nicht vermischt."
en.scanReason_browse_query_replaced="Another browse query replaced this scan.";de.scanReason_browse_query_replaced="Eine andere Browse-Abfrage hat diesen Scan ersetzt."
en.scanReason_unreadable_browse_results="Browse result data was missing, restricted or unreadable.";de.scanReason_unreadable_browse_results="Browse-Ergebnisdaten fehlten, waren beschränkt oder unlesbar."
en.scanReason_unknown_browse_completion="The API did not provide a readable completion signal.";de.scanReason_unknown_browse_completion="Die API lieferte kein lesbares Abschlusssignal."
en.scanReason_row_limit="The bounded row limit was exceeded; old prices were kept.";de.scanReason_row_limit="Die begrenzte Datensatzmenge wurde überschritten; Altpreise bleiben erhalten."
en.scanReason_missing_item_information="Item information remained unresolved after bounded local retries.";de.scanReason_missing_item_information="Gegenstandsinformationen blieben nach begrenzten lokalen Wiederholungen offen."
en.scanReason_invalid_browse_rows="Invalid or restricted result rows prevent a complete snapshot.";de.scanReason_invalid_browse_rows="Ungültige oder beschränkte Datensätze verhindern einen vollständigen Preisstand."
en.scanReason_no_priced_offers="The result contained no usable buyout prices.";de.scanReason_no_priced_offers="Das Ergebnis enthielt keine nutzbaren Sofortkaufpreise."
en.scanReason_unresolved_offer_rows="Individual listing data remained incomplete.";de.scanReason_unresolved_offer_rows="Daten einzelner Angebote blieben unvollständig."
en.scanReason_waiting_for_nonempty_response="An empty intermediate answer arrived; still waiting.";de.scanReason_waiting_for_nonempty_response="Eine leere Zwischenantwort kam an; warte weiter."
en.scanReason_AUCTION_HOUSE_BROWSE_FAILURE="The server reported a browse failure.";de.scanReason_AUCTION_HOUSE_BROWSE_FAILURE="Der Server meldete einen Browse-Fehler."
en.scanReason_AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED="The server dropped a throttled auction-house message.";de.scanReason_AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED="Der Server verwarf eine gedrosselte AH-Nachricht."
en.scanLastAttempt="Last actual scan attempt";de.scanLastAttempt="Letzter tatsächlicher Scanversuch"
en.scanUnmapped="Unmapped variants / ambiguous links";de.scanUnmapped="Nicht zugeordnete Varianten / mehrdeutige Links"
en.scanCatalogLoading="Loading price overview…";de.scanCatalogLoading="Preisübersicht wird geladen…"
en.scanReason_combat="Processing waits for combat to end.";de.scanReason_combat="Die Verarbeitung wartet auf das Kampfende."
en.scanReason_disabled="Scanner is disabled.";de.scanReason_disabled="Der Scanner ist deaktiviert."
en.scanReason_logout="Scan cancelled at logout or reload.";de.scanReason_logout="Scan beim Abmelden oder Reload abgebrochen."
en.scanReason_unknown_method="Unknown scan method.";de.scanReason_unknown_method="Unbekannte Scanmethode."
en.scanReason_market_unconfigured="Choose region and ruleset first.";de.scanReason_market_unconfigured="Zuerst Region und Regelwerk wählen."
en.priceAgeDayResolution="API age in whole days; exact scan time unknown";de.priceAgeDayResolution="API-Alter in ganzen Tagen; genauer Scanzeitpunkt unbekannt"
local releaseText={
 aboutDeveloper={"Entwickler · aus Ostfriesland", "Developer · based in East Frisia"},
 aboutHorde={"Für die Horde · persönlicher Charakterbezug", "For the Horde · developer's character affiliation"},
 aboutProject={"Deine Farmrunde. Klar ausgewertet.", "Your farm run, clearly measured."},
 aboutDescription={"Just One Farm hilft dir, Farmrunden, Loot, Preise, zugängliche Kampfsegmente für Schaden, Heilung und Defensive sowie Entzauberungswerte übersichtlich auszuwerten – direkt im Spiel und vollständig lokal gespeichert.", "Just One Farm helps you review farm runs, loot, prices, accessible native combat segments for damage, healing and defence, and disenchant estimates – in game, with local storage."},
 aboutPrivacy={"Deine Daten bleiben bei dir", "Your data stays with you"},
 privacyLocal={"Nur lokale SavedVariables", "Local SavedVariables only"},
 privacyTelemetry={"Keine Telemetrie", "No telemetry"},
 privacyNetwork={"Keine externen Netzwerkanfragen", "No external network requests"},
 privacyChat={"Keine automatischen Chatberichte", "No automatic chat reports"},
 privacyAH={"Preisaddons werden nur lokal gelesen. Eigene AH-Abfragen starten ausschließlich per Klick. Lokale Chat-Hinweise sind optional; öffentliche Nachrichten werden nie verschickt.", "Price addons are read locally. Own AH queries require a click. Local chat notices are optional; public messages are never sent."},
 copyURL={"URL kopieren · Strg+C", "Copy URL · Ctrl+C"},
 copyURLHelp={"Eine Linkzeile öffnet die vollständige, markierte URL zum Kopieren mit Strg+C. Das Addon öffnet keinen Browser.", "Click a link row to select its full URL for Ctrl+C. The addon does not open a browser."},
 priceSources={"Preisdaten · lokal und nachvollziehbar", "Price data · local and traceable"},
 priceSource={"Preisquelle", "Price source"},
 priceSource_auto={"Automatisch erkennen", "Detect automatically"},
 priceSource_auctioneer={"Auctioneer bevorzugen", "Prefer Auctioneer"},
 priceSource_internal={"Interne Daten bevorzugen", "Prefer internal data"},
 priceSource_manual={"Nur eigene Scans / manuelle Preise", "Own scans / manual prices only"},
 priceSource_custom={"Eigene Quellenreihenfolge", "Custom provider order"},
 provider_manual={"Manueller Preis", "Manual price"},
 provider_own={"Eigener AH-Stand", "Own AH snapshot"},
 provider_auctioneer={"Auctioneer", "Auctioneer"},
 provider_auctionator={"Auctionator", "Auctionator"},
 provider_tsm={"TSM", "TSM"},
 sourceLocalHelp={"Erkannte Preisaddons werden ohne neuen Scan gelesen. Verfügbarkeit und Daten je Item können abweichen. Fehlende Preise fallen auf die nächste Quelle, danach auf bekannte Händlerwerte zurück.", "Detected price addons are read without starting a scan. Availability varies per item. Missing prices fall back to the next provider, then known vendor values."},
 sourceDetected={"Erkannt", "Detected"},
 sourceNone={"Kein unterstütztes Preisaddon", "No supported price addon"},
 sourcePriority={"Suchreihenfolge", "Lookup order"},
 sourceLast={"Letzte Item-Abfrage", "Last item lookup"},
 sourceMissing={"Keine Marktdaten · Händlerwert, falls bekannt", "No market data · vendor fallback when known"},
 sourceNoQuote={"Noch keine Item-Abfrage in diesem Modus. Die verwendete Quelle steht am jeweiligen Item.", "No item queried in this mode yet. Each item shows its actual provider."},
 loginMessage={"Lokalen Versionshinweis beim Login anzeigen", "Show local version notice on login"},
 deTableEnabled={"Eigene importierte Entzauberungstabellen verwenden", "Use locally imported disenchant tables"},
 deDataTitle={"Entzauberungsdaten", "Disenchant data"},
 deDataHelp={"Bestätigte eigene Ergebnisse haben Vorrang. Ergänzend kannst du eine lokale Tabelle mit Build- und Quellenangabe importieren und ausdrücklich aktivieren. Ohne belastbare Daten bleibt der Entzauberungswert unbekannt; Händler- und AH-Werte bleiben nutzbar.", "Confirmed local observations take precedence. You can also import a local table with build and source information and explicitly enable it. Without usable data, disenchant value remains unknown; vendor and AH values remain available."},
 deEligibility={"Entzauberbarkeit", "Disenchant eligibility"},
 deConfirmed={"Durch eigenes Ergebnis bestätigt", "Confirmed by own outcome"},
 deReferenceEligibility={"Laut eigener Referenztabelle", "According to local reference"},
 deCandidate={"Möglich · Ausnahmen / Fertigkeit ungeprüft", "Candidate · exceptions / skill unverified"},
 deIneligible={"Kein regulärer Ausrüstungs-Kandidat", "Not a regular equipment candidate"},
 deUnknownEligibility={"Unbekannt · Itemdaten unvollständig", "Unknown · incomplete item data"},
 deValue={"Entzauberungswert · geschätzt", "Disenchant value · estimated"},
 deFallback={"Alternativer AH-/Händlerwert", "Alternative AH / vendor value"},
 deObserved={"Eigene Stichprobe", "Own sample"},
 deReference={"Eigene Referenztabelle", "Local reference table"},
 deNoData={"Keine passende Entzauberungsdatenbasis", "No matching disenchant data"},
 deReferenceCaveat={"Manuell importierte Referenz · keine durch das Addon geprüfte Dropchance", "Manually imported reference · drop chances not verified by the addon"},
 dePotential={"Entzauberungsalternative · Teilbestand", "Disenchant alternative · partial stock"},
 dePotentialHelp={"Gespeicherte Schätzung für vorhandene Farmitems mit vollständigen Materialpreisen. Nicht zum Netto addiert; tatsächliche Materialien ersetzen nach Bestätigung das Quellitem. Unbekannte Items sind nicht enthalten.", "Saved estimate for held farm items with complete material prices. Not added to net; confirmed actual materials replace the input item. Unknown items are excluded."},
 deTableImport={"Lokale Entzauberungstabelle importieren", "Import local disenchant table"},
 deTableExport={"Lokale Entzauberungstabelle kopieren", "Copy local disenchant table"},
 deTableSaved={"Tabelle gespeichert. Zur Verwendung oben ausdrücklich aktivieren.", "Table saved. Explicitly enable it above to use it."},
 deTableInvalid={"Ungültige Tabelle, falscher Build oder laufende Erfassung. Format im Handbuch prüfen.", "Invalid table, wrong build or pending capture. Check the handbook format."},
 deImportHelp={"Format: JOFDE1, build=…, source=…, item=item:…; danach je Zeile GEWICHT|item:MATERIAL=ANZAHL. Jede Angabe steht in einer eigenen Zeile. Nur zum aktuellen Build passende, selbst geprüfte Daten importieren. Beispiele und Grenzen stehen im Handbuch.", "Format: JOFDE1, build=…, source=…, item=item:…; then one WEIGHT|item:MATERIAL=QUANTITY outcome per line. Each field uses its own line. Import only verified data for your current build. See the handbook for examples and limits."},
 deCountsHelp={"Anzahl gespeicherter Itemvarianten: eigene Beobachtungen / importierte Tabellen. Historische Builds sind nicht automatisch aktiv.", "Stored input variants: own observations / imported tables. Historical builds are not automatically active."},
}
for key,text in pairs(releaseText) do de[key]=text[1];en[key]=text[2] end
de.noPrivacy="Nur lokale SavedVariables. Keine Telemetrie, externen Netzwerkanfragen oder automatischen Chatberichte."
en.noPrivacy="Local SavedVariables only. No telemetry, external network requests or automatic chat reports."
de.priceHelp="Preise vorhandener Addons werden je nach Auswahl automatisch lokal gelesen. Eigene Scans starten nur per Klick bei geöffneter AH. /jof price ITEMLINK KUPFER setzt einen Preis für die genaue Variante."
en.priceHelp="Existing addon prices are read locally according to the selected mode. Own scans require a click with the AH open. /jof price ITEMLINK COPPER sets an exact variant price."
de.aboutText=de.aboutDescription;en.aboutText=en.aboutDescription
de.expected="Entzauberungs-Erwartungswert";en.expected="Expected disenchant value"
local publicText={
 aboutDeveloper={"Open-Source-Entwickler aus Ostfriesland", "Open-source developer from East Frisia"},
 aboutHorde={"Für die Horde!", "For the Horde!"},
 character={"Charakter", "Character"},guild={"Gilde", "Guild"},support={"Freiwilliger Support", "Optional support"},
 aboutDescription={"Just One Farm hilft dir, Farmrunden, Beute, Preise, Schaden, Heilung, Defensive und Entzauberungswerte direkt im Spiel auszuwerten.","Just One Farm helps you track and analyze farming sessions, loot, prices, damage, healing, defensive effects and disenchanting values directly in-game."},
 aboutPrivacyCompact={"100 % lokal · Keine Telemetrie\nKeine externen Netzwerkanfragen\nKeine automatischen öffentlichen Chatberichte\nOpen Source · MIT-Lizenz", "100% local · No telemetry\nNo external network requests\nNo automatic public chat reports\nOpen source · MIT license"},
 deBuiltin={"Mitgelieferte Referenz · Schätzung", "Bundled reference · estimate"},
 deClassicEstimate={"Classic-Referenz · Schätzung für Forever", "Classic reference · estimate for Forever"},
 deSpecialUnknown={"Besonderes Entzauberungsergebnis · unbekannt", "Special disenchant result · unknown"},
 deResultsUnknown={"Entzauberungsergebnis unbekannt", "Disenchant result unknown"},
 material={"Material", "Material"},
 deDataHelp={"Entzauberungsmaterialien erscheinen automatisch im Gegenstandstooltip. Datenbasis sind Classic-Referenzwerte mit bekannten Forever-Ausnahmen. Wahrscheinlichkeiten und Werte sind Schätzungen und können in Forever abweichen. Die Datenbank berücksichtigt Qualität, Itemlevel und Typ. Eigene Beobachtungen und Tabellen sind optionale Expertenfunktionen.", "Disenchant materials appear automatically in item tooltips. The data uses Classic reference values with known Forever exceptions. Probabilities and values are estimates and may differ in Forever. The database uses quality, item level and type. Own observations and tables are optional expert tools."},
 deExpert={"Expertenfunktionen anzeigen", "Show expert tools"},
 auctioneerDetected={"Auctioneer erkannt", "Auctioneer detected"},
 stalePrice={"Veralteter Preis", "Stale price"},priceMissing={"Preis fehlt", "Missing price"},
 lootShowHistory={"Auch nicht mehr vorhandene Beute anzeigen", "Include stock no longer held"},
 noLongerHeld={"Nicht mehr vorhanden", "No longer held"},
 knownSubtotal={"Nur bekannte Werte enthalten", "Known values only"},
 soulbound={"Seelengebunden · kein regulärer AH-Wert", "Soulbound · no regular AH value"},
 bestUse={"Beste geschätzte Verwertung", "Best estimated use"},
 useVendor={"Händler", "Vendor"},useAH={"Auktionshaus", "Auction House"},useDE={"Entzaubern", "Disenchant"},
 estimateShort={"Schätzung", "Estimate"},
 coverage_missingSegment={"Einige Kampfwerte sind noch nicht vollständig lesbar. Angezeigte Werte bleiben erhalten.", "Some combat values are not fully readable yet. Available values are retained."},
 coverage_evictedSegment={"Ein Kampfabschnitt ist im spielinternen Zähler nicht mehr verfügbar.", "A combat segment is no longer available from the game's meter."},
 coverage_boundary={"Ein Kampf hat eine Lauf- oder Pausengrenze überschnitten und wurde ausgeschlossen.", "A fight crossed a run or pause boundary and was excluded."},
 coverage_meterReset={"Der spielinterne Kampfzähler wurde während des Laufs zurückgesetzt.", "The game's combat meter was reset during this run."},
 coverage_legacyMissingSegment={"Dieser gespeicherte Lauf enthält ältere Teilwerte.", "This saved run contains older partial values."},
 coverage_meterMissing={"Der spielinterne Kampfzähler ist derzeit nicht lesbar.", "The game's combat meter is currently unreadable."},
}
for key,text in pairs(publicText) do de[key]=text[1];en[key]=text[2] end
en.deUnknown="Disenchant result unknown";de.deUnknown="Entzauberungsergebnis unbekannt"
de.notTested="Aktuelle Änderungen: abschließender Ingame-Test offen.";en.notTested="Current changes: final in-game check pending."
J.locales={enUS=en,deDE=de}
de.tooltipDetails="Zusätzliche Details im Gegenstandstooltip";en.tooltipDetails="Additional item tooltip details"
de.tooltipAuction="Auktion";en.tooltipAuction="Auction"
de.tooltipBound="Seelengebunden";en.tooltipBound="Soulbound"
function J.SetLocale(language)
    local locale=language=="auto" and J.Call("GetLocale") or language
    J.L=J.locales[locale] or en
end
J.SetLocale("auto")
