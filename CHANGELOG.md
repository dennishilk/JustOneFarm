# Changelog

## 1.0.2 — 2026-12-17

**Initial Public Release.** Publish the complete existing v1.0.2 runtime under MIT, with equivalent English/German product pages, the supplied logo and real-client gallery, test-video link, complete command reference, current release documentation, GitHub Actions validation/publication and reproducible ZIP/SHA-256 packaging. No runtime or SavedVariables changes for publication.

Move DE reference, estimate, observation and provenance notes out of item tooltips into the existing Disenchant data panel. Preserve coin values, material names/quality colours, chances, quantity ranges and all underlying valuations. The panel explicitly explains the Classic reference basis, Forever exceptions and estimated values in German and English. No data migration or reset.

## 1.0.1 — 2026-12-17

Compact default item tooltip: vendor and auction unit values with explicit gold/silver/copper textures, independent of the missing native coin-formatting global. Keep possible disenchant materials/chances/quantities. Hide quantity, stack totals, provider, age, scan date, expected DE value and recommendation unless the new additional-details option is enabled. Preserve old preferences behind that gate, all price/accounting/history data, and existing DE toggles. German/English labels; former detailed behavior remains opt-in.

## 1.0.0 — 2026-12-17

Automatic local disenchant tooltips with a bundled MIT-licensed Classic reference, known Forever exclusions/overrides and clear estimate labels. Optional own observations/import remain; localized material loading, duplicate prevention and bounded tooltip cache. Native Auctioneer bag/equipment-key support, dynamic prices and honest age/status.

Replace generated portrait with the original user-supplied avatar; compact adaptive About card, four copyable links and complete identity/privacy. Read version solely from TOC, remove normal development banners. Hide exhausted stock by default without deleting receipts; distinguish missing/zero, prevent regular AH valuation of proven soulbound stock and protect stopped runs from late cache edits. Indexed binding reads; clearer combat coverage and separate native absorption. Existing distinct shield-spike effects, durability, reports, settings and history retained.

Prepare JustOneFarm-v1.0.0.zip, bilingual GitHub/CurseForge copy, license notices and final acceptance checklist. No automatic publication. Automated checks are mocks; Dennis performs final live release acceptance.

## 1.0.0-alpha.3 — 2026-12-17

Native personal About card with developer portrait, Horde affiliation, exact copyable URLs and explicit local-only privacy information. Add a power-of-two uncompressed TGA asset to the release package, keeping private source photographs out of both archives.

Automatic optional local price-provider selection, Auctioneer/internal preference, own scans/manual-only and preserved custom order. Show detection separately from last item-data availability and actual per-item provider. No implicit scans or invented provider timestamps. Existing settings/profiles retain their previous priority.

Add strictly validated, bounded, declarative local DE reference import/export with exact canonical variants, build and provenance. Own confirmed same-build outcomes take precedence; untagged/other-build observations stay stored but unused. Distinguish candidates from proven outcomes. Complete DE estimates can be captured with first noncombat receipts and reported as a partial-stock alternative, never added to net or double-counted after conversion. No third-party probability table is bundled.

Polish prices, DE and diagnostic cards, headings, checkbox wrapping and spacing; DE/EN parity. Fresh installs have chat/login notices disabled; existing choices survive. Prepare bilingual CurseForge and release copy, acceptance checklist, source documentation and installation-package validation. Schema 2 and technical identifiers unchanged. Live Alpha-3 client validation remains pending.

## 1.0.0-alpha.2.1 — 2026-12-10

Focused AH hotfix. Added the independently implemented native browse-summary scan, preferred in automatic mode, with throttled paging, completion checks, item data events, guarded native variants and explicit minimum-only pricing. Replication remains selectable; no timeout-only fix or automatic query fallback. Preserve valid old snapshots/manual/history data and schema 2.

Separate current gate, actual attempt, last success and last failure; API/event/error counters, mm:ss cooldown and honest server-unknown fields. Optional Auctionator public v1 getter retained and checked against the exact Forever-capable 359 package, including whole-day/unknown age and protected exactness. Bounded scan commits and top-150 catalog rendering; price-page countdown stays live without whole-market sorting. No redesign of widget/minimap/goals/durability.

All original 322 tests retained; 53 hotfix cases added, total 375, under Lua 5.1/5.4 and extracted installation files. Auctionator 359 package/API signatures inspected; Dennis' real Alpha-2 UI observations and replication failure documented separately from the still-outstanding Alpha-2.1 client test. No foreign source/assets redistributed; no external publication.

## 1.0.0-alpha.2 — 2026-12-10

Continues the existing Alpha-1 implementation. Local main only, no publication. Alpha-1 user test is documented; Alpha 2 still needs live validation.

Fixed self-loot misclassification after closed AutoLoot windows; canonicalized display-only item link fields, kept economic variants, added localized quantity diagnostics. Replaced immediate empty-replication cancellation with an observable bounded state machine, deferred cached-link processing, captured market identity, specific terminal reasons and safe snapshot preservation. Native segments now have bounded completed-fight retries, per-kind transient issues, correct revision accounting and no full historical read on each fight end. Settings import now covers stored positions/provider order; visual changes no longer pause the farm. UI numeric conversion handles German decimals safely.

Added free/time/raw/net/item/manual-run goals, adaptive local alerts and explicit safe loot completion. Added compact contextual dashboard, labelled sorting, native history checkboxes, rounded draggable coin minimap menu, separately configurable closable widget, UI DE selection and observed repair proposals with explicit allocation. Tooltips separate unit/stack/vendor/AH values and unknowns. History/comparison/export/diagnostics/settings/profiles expanded. Schema 2 preserves stored history/prices/profiles/outcomes/positions and safely archives an interrupted Alpha-1 run without revaluation.

Supplement within the same Alpha 2: the visible product name is now **Just One Farm**; technical identifiers/schema stay unchanged, with no rename migration. Added three independent event-driven equipment rows (main hand, off hand/shield, equal-per-piece average/minimum), per-slot tooltip and optional bars. Individual thresholds and separate optional chat/sound/noninteractive screen channels include an explicit broken-zero state. Combined item/stage warnings enforce 15-second spacing. Observed hand changes enter timestamped reports/history without changing run statistics or status. No automatic equip/repair or modal popup. All settings are DE/EN, profile/import/export compatible and do not pause runs. Unavailable data remains unknown; UI refresh never polls equipment.

322 unique mock cases are included, retaining all original 127 cases with updated manifest/schema assertions. No claimed real Alpha-2 fix, taint test, AH coverage or FPS result. Multi-goals, proven normal-kill source, exact avoidance/proc/aura attribution, validated talents, bank/guild-bank snapshots and redistributable verified DE tables remain unavailable.

## 1.0.0-alpha.1 — 2026-12-10

Initial locally prepared test build: session timer/state/history, conservative copper-based stock/cash model, confirmed sale/DE/consumption/repair entries, optional price sources, native combat snapshots, DE/EN pooled UI/widget, exports and diagnostics. 127 original mock tests. Dennis subsequently tested on client 1.60.1 / 71346 / 16001 and supplied the Alpha-2 feedback. That observation does not establish full native segment coverage.
