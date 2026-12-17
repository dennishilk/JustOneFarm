# API compatibility matrix

Target: publicly listed Forever **1.60.1 / Interface 16001** as of 2026-12-10. Exact installed build: runtime diagnosis. Dennis supplied a real Alpha-1 capability report from build 71346. Alpha 2 has not been run in that client. All new integrations remain **YELLOW**, even where documentation confirms a signature. Static presence is not runtime compatibility.

| Candidate API/events | Inspection / implemented use | Missing/restricted behaviour |
|---|---|---|
| `GetBuildInfo`, `GetLocale` | Target/version report and automatic DE/EN selection | Unknown version remains unknown; unsupported schema disables writing |
| `issecretvalue`, `canaccessvalue`, `canaccesstable` | Publicness checked before scalar operations/table access; guards fail closed | No secret-value serialization or reconstruction; missing guard disables reliable recording |
| `C_DamageMeter` | Available session IDs, session/source by ID, local-player source, per-spell totals; DamageDone, HealingDone, DamageTaken, Absorbs | Out-of-combat only. Bounded completed-fight retries and per-category reasons. Absent source/unreadable data is not a measured zero |
| Meter events | `DAMAGE_METER_COMBAT_SESSION_UPDATED`, `DAMAGE_METER_RESET` | Registration failure counted. No native meter reset called by addon |
| `C_AuctionHouse` | Alpha 2.1: browse query/results/more/full plus item-key info/samplelink, readiness and native events; separate optional replication | Browse is unit minima/quantities by native key, never median/individual offers. Bounded processing, explicit method scope and safe variant mapping; client success still unverified |
| Auctioneer item locations | `ItemLocation:CreateFromBagAndSlot`, `C_AuctionHouse.GetItemKeyFromItem`, documented statistics objects | Only existing readable matching bag item location for equipment; no invented suffix-level ItemKeys |
| `C_Item.GetItemInfo` | Item cache, vendor value, quality, equip slot; legacy `GetItemInfo` only if available | Missing cache does not imply zero; item-info event can fill vendor/name/icon later; captured AH quotes are not silently revalued |
| `C_Container` | Read-only bag counts and item data; bags 0 through configured normal/reagent slots | Incomplete snapshots ignored. Bag deltas alone never create loot or infer consumable use |
| `C_TradeSkillUI` | Presence reported | Recipe extraction, crafting-cost model, enchanting-skill requirements not implemented |
| `C_TooltipInfo` | Presence reported | Not scraped for hidden combat data or authoritative DE probabilities |
| `TooltipDataProcessor`, `Enum.TooltipDataType.Item` | Optional modern tooltip extension, out of combat | Missing API cleanly disables extension. Not hooked through protected tooltip scripts |
| `C_CurrencyInfo` | Presence reported | Currency conversion / gold equivalence not assumed |
| `C_Timer.After` | Small delayed scan chunks, post-combat retry and bounded durability-warning delivery using cached values | No autonomous AH request retry. No timer dependency for core elapsed bookkeeping |
| `C_AddOns` | Metadata API presence reported | Optional dependencies in TOC; no runtime automatic loading of addons |
| `GetMoney`, `PLAYER_MONEY` | Bounded informational delta journal | Never treated as raw-gold proof |
| `GetRepairAllCost` | Merchant quote evidence | Optional observed user-repair hook + quote/wallet correlation; manual confirmation, no invoked repair or automatic split |
| `GetInventoryItemDurability`, `UPDATE_INVENTORY_DURABILITY` | Presence confirmed by Dennis in the actual client. Existing run snapshots plus independent hand rows, average/minimum, per-slot tooltip, optional bars/configurable chat/sound/screen alerts and timestamped weapon-change evidence; event cache | Missing/restricted/invalid values remain unknown; non-durable slots labelled; no UI polling or gold-per-durability formula. New rendering/events still need live validation |
| `GetItemStats` | Presence reported | No gear score or effect attribution inferred |
| `GetInstanceInfo` | Presence reported; auto-instance transition uses readable `IsInInstance` | Instance metadata beyond zone is not guaranteed in snapshot |
| `GetTime`, `GetServerTime` | Active elapsed timer and timestamp | Offline duration excluded; hard crash cannot force SavedVariables flush |
| `CHAT_MSG_LOOT`, loot window events | Only localized self templates; source likelihood labelled | Loot outside window, context-conflicted receipts and crafting excluded; quest/chest/pickpocket origins not reliably separated |
| `CHAT_MSG_MONEY` | Localized looted personal/share coin templates | Unknown formats flagged; personal coins separate from guild deposit |
| Merchant/mail/bank/trade/AH events | Context exclusions, no new-loot inference from transfers | No automated accounting classification for unrelated wallet changes |
| `UNIT_SPELLCAST_SUCCEEDED` | Player disenchant cast 13262 supports explicitly armed capture | Capture confirmation still required; no spell or targeting automation |
| `PLAYER_REGEN_DISABLED/ENABLED` | Active combat time, full-fight eligibility boundary | Fight spanning pause/start/reload not imported |
| `ENCOUNTER_END` | Success=1 increments confirmed encounter count | Does not infer ordinary mob kills; event coverage must be tested |
| Equipment events | Optional item-link snapshot/change log | Set bonuses, enchant descriptions and item-proc origins are not invented |
| Talent APIs / `GetSpecialization` | Presence only; modern vs legacy detection documented | No validated Forever talent adapter; disabled rather than a dummy comparison |
| `UnitPower`, `UnitPowerType` | Optional readable resource event samples | No inferred regeneration, spend totals or drinking pauses. Mean is event-sample mean, not time-weighted |
| SavedVariables | One versioned account DB; isolated character records keyed by public GUID; settings profiles | No ID = recording disabled. Future schema = no database writes. Regular client persistence only |
| Combat log | Not used or registered | No CLEU/CLE access; no circumvention of restrictions |

Native `DamageMeterCombatSpell` in the inspected source has spell ID/amount and limited details, but no authoritative hit/crit/blocked/dodged distribution. `HealingDone` is labelled as the native amount, not confirmed effective or self-healing. Absorbs are a native aggregate, not proof of Uther's Strength attribution. Pet ownership is not reconstructed; totals follow the native local-player source grouping. Readable spell IDs can be named through `C_Spell.GetSpellName`; they are not mapped to custom Forever equipment without evidence.

## Alpha-2 additions

`C_SpellBook.FindBaseSpellByID` was inspected in the current Blizzard UI documentation mirror and is guarded at runtime. Only a readable shared base ID groups spells; same names are insufficient. `GetCurrentRegion` can prefill region, ruleset is explicitly selected. `hooksecurefunc` observes the user's `RepairAllItems` only if available. Modern tooltip quantity is used only when public stack data or a readable bag-owner location supplies it; otherwise count/stack totals are unknown. No blind GetItemInfo/GetItemStats/GetSpecialization dependency is added.
