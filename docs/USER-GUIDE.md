# Just One Farm · user guide / Handbuch · 1.0.2

The complete current controls, all slash commands, installation and feature overview are maintained in the equivalent product pages:

**[English](../README.md)** · **[Deutsch](../README.de.md)**

## Normaler Ablauf / Everyday workflow

1. `/jof` → **Neuer Lauf / New run**. Choose free farming, time, raw gold, estimated net, item quantity or explicitly confirmed instance-run count. Gold fields in this dialog use gold; slash money commands use whole copper.
2. Start, farm, pause/resume as needed. Closing a window only hides it. Changing appearance does not pause a run; changing measuring modules may pause to avoid mixed coverage.
3. Finish after looting. Goal-based safe finish requires **Loot vollständig / Loot complete** out of combat; the addon cannot prove that all corpses are looted.
4. Confirm repair/consumable/other expenses once. Observed repair proposals require explicit allocation; a guild-funded share is separate. Unknown repair allocation is not confirmed zero.
5. Save the run, compare two reports or export copyable text/Markdown/CSV/JSON. Saving updates local in-memory history; WoW normally writes it to disk at logout or `/reload`.

## Preise / Prices

Select a distinct confirmed market in Prices. Automatic reads usable optional local Auctioneer, Auctionator or TSM APIs; manual unit-price overrides and own snapshots remain available. **API detected is not a quote guarantee.** No external addon scan is started. An own scan needs explicit user action, open AH, enabled scanner and passed gates. Browse summary prices are minima, not measured medians. [Provider order and interfaces](PRICE-SOURCES.md).

Default item tooltips show vendor/AH unit values with coins and possible DE materials/chances/quantities. Additional details are opt-in. The Classic reference/estimate explanation is in the Disenchant page. No tooltip disclaimer clutter.

## Entzauberung / Disenchanting

The bundled local reference works without an import. Expected value requires material prices and is an alternative to vendor/AH, not extra income. Classic probabilities are estimates for Forever. Expert observation is optional: select exactly one input, disenchant it yourself, receive all materials and confirm within 120 seconds. Do not mix other loot/transfers into the capture. Own confirmed same-build observations take precedence; unverified data is not invented. [Sources/license](DISENCHANT-SOURCES.md) · [Expert format](DISENCHANT-DATA.md).

## Haltbarkeit / Durability

Widget settings independently toggle overall average/minimum, main hand (16) and off hand/shield (17). Optional bars use the lowest piece for the overall row. Empty/non-durable items are excluded from the equal-piece average; unknown is distinct from broken zero. Hover for individual equipment percentages. Default boundaries are 50 / 25 / 10; configurable valid order: `1 <= red <= orange < green <= 100` (red may equal orange). Zero always means broken.

Warnings require the master switch and chosen local chat/sound/small-screen channels. Warnings are combined and at least 15 seconds apart; there are no modal combat popups. Manual equipment changes update immediately and enter reports with calendar/run timestamps; run statistics continue. No automatic equip or repair.

## History, profiles and privacy

History retains local snapshots; new provider quotes do not rewrite old receipts. Explicit revaluation makes a separate copy. Named profiles and settings imports keep history separate; old provider orders survive as custom order. Character clearing does not silently erase shared settings/prices or the active run. Back up important SavedVariables before updating.

Copyable About links open text fields for Ctrl+C; they do not open a browser. Reports contain no automatic public-chat sender or uploader. [Stored data/deletion](PRIVACY.md) · [Calculation model](ECONOMICS.md) · [Known limits and tests](TEST-REPORT.md).

The [archived handbook](archive/USER-GUIDE-pre-public.md) preserves earlier development details. Where it describes old defaults, pending checks or Alpha restrictions, this guide and the current README take precedence.
