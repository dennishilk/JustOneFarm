# Just One Farm

**Farm smarter, not harder.**

A local farming companion for WoW Forever: understand your loot, prices, costs and combat without leaving the game. German/English UI, local SavedVariables, no telemetry or external network requests.

## Made for the next run

| Area | What you get |
| --- | --- |
| **⏱ Farming** | Duration, active combat time, raw gold, held loot, estimated net and gold/hour. Separate repair, consumable and other costs. |
| **💰 Loot & prices** | Vendor and AH values, optional local price addons, explicit own scans and traceable price sources/age. Compact coin-icon tooltips. |
| **✨ Disenchanting** | Possible materials, probabilities and quantity ranges, estimated DE value and comparison of alternative uses. Bundled local reference data. |
| **⚔ Combat** | Readable native damage, healing, damage-taken and absorption segments. Distinct spell IDs and exposed equipment/enchant effects remain identifiable. |
| **🛡 Durability** | Overall average/minimum, main hand and off hand/shield; independent widget switches, configurable thresholds and optional local notices. |
| **📊 History & goals** | Saved runs and two-run comparison; free/time/raw-gold/net/item/confirmed-instance-run goals. Copyable text, Markdown, CSV and JSON reports. |
| **⚙ Your interface** | DE/EN, draggable windows, size, scale and opacity, a minimap coin, optional modules, profiles, tooltips and configurable live-widget rows. |

### Prices that use what you already have

**Auctioneer and Auctionator are optional.** Just One Farm reads their supported public, local APIs when a quote is needed; it does not start their scanners. Auctioneer supports the modern `Statistics`/`Best` interface and the legacy `AucAdvanced.API.GetMarketValue` fallback. Auctionator uses its public v1 item-link price API, with age/exactness where exposed. A TSM `dbmarket` adapter is also available if that public interface exists.

Choose **Automatic**, **Prefer Auctioneer**, **Prefer internal**, **Own scans/manual only** or a **Custom order**. Detection means an API is available, not that every item has a price. Diagnostics distinguishes presence, the last actual item source and missing data. Unknown ages remain unknown.

Your own AH scan starts only after your click or `/jof scan`, with the auction house open and a confirmed market. Native browse summaries provide minimum unit prices; the separately selectable replication path can use lowest/median/robust offer statistics. Failed or incomplete scans preserve the previous valid snapshot. Historical loot valuations are not silently rewritten.

Default item tooltips show **vendor value**, **auction value** and, when applicable, **possible disenchant materials**. Gold, silver and copper use coin icons. Extra quantities, stack totals and price diagnostics are opt-in. Reference/estimate explanations stay in the Disenchant page rather than crowding the item tooltip.

[Price interfaces and fallback order](https://github.com/dennishilk/JustOneFarm/blob/main/docs/PRICE-SOURCES.md) · [Accounting model](https://github.com/dennishilk/JustOneFarm/blob/main/docs/ECONOMICS.md)

### Disenchanting, with the uncertainty visible

The bundled, MIT-licensed database matches supported quality, item class and item-level bands, includes known Forever exceptions and displays possible materials automatically. Same-build confirmed personal observations take precedence; reference imports and observation capture are optional expert tools.

**Classic reference probabilities are estimates for Forever, not guaranteed server drop chances.** Expected values need usable material prices; missing outcomes/prices remain incomplete. Vendor, auction and DE are alternative uses and are never added together as three incomes. Manually confirmed disenchanting replaces the input item with actual materials.

[Data sources and licenses](https://github.com/dennishilk/JustOneFarm/blob/main/docs/DISENCHANT-SOURCES.md) · [Expert data format](https://github.com/dennishilk/JustOneFarm/blob/main/docs/DISENCHANT-DATA.md)

### Combat and durability without the clutter

Combat analysis uses accessible **native meter segments**. Revisions replace earlier values; unreadable, reset, evicted or partial segments carry coverage explanations. Native damage, healing, taken damage, absorption and exposed proc/effect rows remain distinct. Spell variants are grouped only when the native API supplies a confirmed base ID. Healing is the client's reported value, not a promise of complete effective self-healing or overheal analysis. Exact avoidance and complete proc/talent causality are not inferred.

Durability reads `GetInventoryItemDurability`, primarily through inventory-durability and equipment-change events. Main hand (slot 16), off hand/shield (slot 17) and overall average/minimum can each be enabled separately. The average weights each durable piece equally; warnings and the overall bar follow the lowest piece. Empty, non-durable, unknown and broken slots remain distinct.

Default colours: **green >50%**, **yellow >25–50%**, **orange 10–25%**, **red >0–<10%**, and explicit **broken at 0%**. Thresholds, bars, local chat, sound and a small screen notice are configurable. Warnings are combined and at least 15 seconds apart; no modal combat popups. Manual weapon/shield changes update immediately and enter the run report with timestamps, without resetting your run. Nothing equips or repairs automatically.


## Installation

Download **JustOneFarm-v1.0.2.zip** from [GitHub Releases](https://github.com/dennishilk/JustOneFarm/releases/tag/v1.0.2) or the approved CurseForge file listing. Extract the contained `JustOneFarm` folder into `World of Warcraft/_forever_/Interface/AddOns/`. Enable the addon and open `/jof`. Existing SavedVariables/settings/history are retained.

## Privacy

100% local SavedVariables. No telemetry, ads, registration, external network requests or automatic public chat reports. Optional price APIs are read locally. Your own AH scans contact the game server only after explicit user action. Reports are copied manually. Open source, MIT.

## Validation

544 distinct automated cases pass under Lua 5.1/5.4, including the unpacked install ZIP. Dennis reports extensive real Forever-client tests; automated mocks are separate evidence, not exhaustive game validation.

**Dennis Hilk (nebu)** · East Frisia / Ostfriesland · WoW Forever EU Normal PvE · Horde · Ostfriesen Raid.

[Website](https://www.dennishilk.com) · [Source](https://github.com/dennishilk/JustOneFarm) · [Issues](https://github.com/dennishilk/JustOneFarm/issues) · [YouTube](https://www.youtube.com/@dennishilk) · [Final test](https://youtu.be/Fm_qXV0jZoM) · [Voluntary support](https://buymeacoffee.com/dennishilk)

Sister project: [Just 20 Minutes](https://github.com/dennishilk/Just20Minutes) — *Enjoy Azeroth. Remember real life.*

**For the Horde!** Developed and tested on Arch Linux. *I use Arch btw.*
