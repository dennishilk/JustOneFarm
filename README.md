**English** · [Deutsch](README.de.md)

<div align="center">
  <a href="https://github.com/dennishilk/JustOneFarm/releases/tag/v1.0.2"><img src="docs/assets/logo.webp" width="190" alt="Just One Farm — JOF logo"></a>
  <h1>Just One Farm</h1>
  <p><strong><em>Farm smarter, not harder.</em></strong></p>
  <p>Your farm. Your loot. A clearer picture.</p>
</div>

[![Release](https://img.shields.io/badge/Release-v1.0.2-D4A64A?style=flat-square)](https://github.com/dennishilk/JustOneFarm/releases/tag/v1.0.2)
[![WoW Forever](https://img.shields.io/badge/WoW-Forever-8A2BE2?style=flat-square)](https://github.com/dennishilk/JustOneFarm)
![Interface](https://img.shields.io/badge/Interface-16001-F59E0B?style=flat-square)
![Lua](https://img.shields.io/badge/Lua-5.1-2C2D72?style=flat-square&logo=lua&logoColor=white)
[![CI](https://img.shields.io/github/actions/workflow/status/dennishilk/JustOneFarm/release.yml?branch=main&style=flat-square&label=CI%20%2F%20Tests)](https://github.com/dennishilk/JustOneFarm/actions/workflows/release.yml)
[![MIT](https://img.shields.io/badge/License-MIT-22A06B?style=flat-square)](LICENSE)
![Languages](https://img.shields.io/badge/Languages-DE%20%7C%20EN-38BDF8?style=flat-square)
![Local Only](https://img.shields.io/badge/Privacy-Local%20Only-22A06B?style=flat-square)
![Arch Linux](https://img.shields.io/badge/Arch-Linux-1793D1?style=flat-square&logo=archlinux&logoColor=white)

<p align="center">
  <a href="https://github.com/dennishilk/JustOneFarm/releases/download/v1.0.2/JustOneFarm-v1.0.2.zip"><strong>Download v1.0.2</strong></a> ·
  <a href="https://github.com/dennishilk/JustOneFarm/releases/tag/v1.0.2">Release notes</a> ·
  <a href="https://github.com/dennishilk/JustOneFarm/issues">Report an issue</a> ·
  <a href="https://youtu.be/Fm_qXV0jZoM">Watch the client test</a>
</p>

**Just One Farm** helps you understand what a farming session actually earned: time, loot, raw gold, local prices, repair costs and accessible native combat data, together in one calm, WoW-style interface. Built for **WoW Forever**, with German and English UI and **100% local SavedVariables**.

From a quick outdoor route to a long solo dungeon run: start, farm, finish and compare. Estimated loot value stays distinct from gold you actually received.

[![Farming overview in the real WoW Forever client](docs/screenshots/01-Overview.png)](docs/screenshots/01-Overview.png)

*A finished run in the real client. Click any screenshot for full size.*

---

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

[Price interfaces and fallback order](docs/PRICE-SOURCES.md) · [Accounting model](docs/ECONOMICS.md)

### Disenchanting, with the uncertainty visible

The bundled, MIT-licensed database matches supported quality, item class and item-level bands, includes known Forever exceptions and displays possible materials automatically. Same-build confirmed personal observations take precedence; reference imports and observation capture are optional expert tools.

**Classic reference probabilities are estimates for Forever, not guaranteed server drop chances.** Expected values need usable material prices; missing outcomes/prices remain incomplete. Vendor, auction and DE are alternative uses and are never added together as three incomes. Manually confirmed disenchanting replaces the input item with actual materials.

[Data sources and licenses](docs/DISENCHANT-SOURCES.md) · [Expert data format](docs/DISENCHANT-DATA.md)

### Combat and durability without the clutter

Combat analysis uses accessible **native meter segments**. Revisions replace earlier values; unreadable, reset, evicted or partial segments carry coverage explanations. Native damage, healing, taken damage, absorption and exposed proc/effect rows remain distinct. Spell variants are grouped only when the native API supplies a confirmed base ID. Healing is the client's reported value, not a promise of complete effective self-healing or overheal analysis. Exact avoidance and complete proc/talent causality are not inferred.

Durability reads `GetInventoryItemDurability`, primarily through inventory-durability and equipment-change events. Main hand (slot 16), off hand/shield (slot 17) and overall average/minimum can each be enabled separately. The average weights each durable piece equally; warnings and the overall bar follow the lowest piece. Empty, non-durable, unknown and broken slots remain distinct.

Default colours: **green >50%**, **yellow >25–50%**, **orange 10–25%**, **red >0–<10%**, and explicit **broken at 0%**. Thresholds, bars, local chat, sound and a small screen notice are configurable. Warnings are combined and at least 15 seconds apart; no modal combat popups. Manual weapon/shield changes update immediately and enter the run report with timestamps, without resetting your run. Nothing equips or repairs automatically.

## Inside the real client

Nine supplied screenshots from WoW Forever, with real run data. The screenshots use the English UI; the addon also offers German. Click a preview for its original size. These images are documentation only and are excluded from the install ZIP.

| **Loot analysis** | **Auction house prices** |
| --- | --- |
| [![Loot analysis](docs/screenshots/02-Loot.png)](docs/screenshots/02-Loot.png) | [![Auction house prices](docs/screenshots/03-Auction-House-Prices.png)](docs/screenshots/03-Auction-House-Prices.png) |
| Held quantities and captured values. | Scan state, local quotes and data age. |

| **Damage analysis** | **Healing analysis** |
| --- | --- |
| [![Damage analysis](docs/screenshots/04-Damage-Analysis.png)](docs/screenshots/04-Damage-Analysis.png) | [![Healing analysis](docs/screenshots/05-Healing-Analysis.png)](docs/screenshots/05-Healing-Analysis.png) |
| Separate spell/effect rows. | Native reported healing by effect. |

| **Defensive analysis** | **Settings & customization** |
| --- | --- |
| [![Defensive analysis](docs/screenshots/06-Defensive-Analysis.png)](docs/screenshots/06-Defensive-Analysis.png) | [![Settings & customization](docs/screenshots/07-Settings.png)](docs/screenshots/07-Settings.png) |
| Taken damage and distinct absorption. | Grouped options for your setup. |

| **About Just One Farm** | **Live durability widget** |
| --- | --- |
| [![About Just One Farm](docs/screenshots/08-About.png)](docs/screenshots/08-About.png) | [![Live durability widget](docs/screenshots/09-Live-Durability-Widget.png)](docs/screenshots/09-Live-Durability-Widget.png) |
| Personal developer card and privacy. | Overall, main hand and off hand/shield. |

### Gameplay Showcase

<a href="https://youtu.be/Fm_qXV0jZoM"><img src="docs/screenshots/01-Overview.png" width="560" alt="Watch Dennis’ final client test on YouTube"></a>

**[▶ Watch the final client test on YouTube](https://youtu.be/Fm_qXV0jZoM)**

Dennis’ supplied test-video link. Preview: a supplied client screenshot, not a generated video frame.

---

## Install & start farming

### GitHub Releases

1. Download **[JustOneFarm-v1.0.2.zip](https://github.com/dennishilk/JustOneFarm/releases/download/v1.0.2/JustOneFarm-v1.0.2.zip)** from the [release page](https://github.com/dennishilk/JustOneFarm/releases/tag/v1.0.2). Use the named install asset, not GitHub's automatic “Source code” archive.
2. Extract its single **`JustOneFarm`** folder into **`World of Warcraft/_forever_/Interface/AddOns/`**.
3. Check that the TOC is at **`AddOns/JustOneFarm/JustOneFarm.toc`**, without another parent folder.
4. Enable **Just One Farm** in WoW's AddOns menu. Restart the client for a first install; use **`/reload`** after updates. Open **`/jof`**.

**Windows:** a common location is `C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\`. A custom game-library location is equally valid.

**Linux / Lutris / Wine:** open the game's installation directory from your launcher or Wine prefix and use the same `_forever_/Interface/AddOns/` path inside it.

**Updating:** close the game, replace the `JustOneFarm` addon folder and keep your `WTF` / SavedVariables files. Existing settings, profiles, prices and history remain; this release keeps `JustOneFarmDB` and schema 2. Back up SavedVariables before updating if the history matters to you. WoW normally flushes them at logout/reload; a crash can lose unflushed data.

### CurseForge

The project has been created manually by Dennis. Listing availability depends on CurseForge approval and his separate file upload. Once listed, search for **Just One Farm** in the CurseForge app and select a compatible Forever installation. If the project or installation is unavailable, use GitHub's ZIP above. **GitHub publication does not upload to CurseForge.**

[Manual CurseForge upload fields, description and changelog](docs/CURSEFORGE-PUBLISH.md)

### Your first run

Open `/jof` → **New run** → choose free farming or a goal → **Start**. Farm, then **Finish** after looting. Save to History, compare with another run, or copy a report. Closing the window does not stop recording. The minimap coin brings you back; its context menu controls the widget. Settings adjusts language, modules, prices, tooltips and the widget.

Safe goal-based finishing requires your explicit **Loot complete** confirmation out of combat: the addon cannot know whether every corpse has been looted. Repairs, sales and expenses are explicit assignments. Do not book the same transaction twice.

### Slash commands

Commands below come from [`Core/Init.lua`](JustOneFarm/Core/Init.lua). Tokens stay English in both UI languages. Money arguments are **whole copper**: `10000 = 1 gold`, `100 = 1 silver`. `ITEMLINK` means a full Shift-clicked item link or supported `item:...` string. Bracketed arguments are optional; `|` means alternatives. The GUI is recommended for everyday use.

| Command | Action |
| --- | --- |
| `/jof` | Toggle the main window. |
| `/jof help` | Show command help. |
| `/jof status` | Show the current run duration and estimated net. |
| `/jof start` | Start a free farming run. |
| `/jof pause · /jof resume` | Pause or resume recording. |
| `/jof stop · /jof save` | Finish the run; explicitly save it to history. |
| `/jof reset [discard]` | Reset under the existing save rules; discard explicitly abandons the run. |
| `/jof loot · /jof prices` | Open Loot or Prices. |
| `/jof damage · /jof healing · /jof defensive` | Open native combat analysis pages. |
| `/jof history · /jof compare` | Open History or Compare. |
| `/jof config · /jof diagnostics` | Open Settings or Diagnostics. |
| `/jof resources · /jof inventory · /jof about` | Open Resources, carried/equipped holdings, or About. |
| `/jof compact · /jof full` | Show the live widget or the main window. |
| `/jof export [markdown\|text\|csv\|json]` | Open a copyable report; default: Markdown. |
| `/jof anonymous on · /jof anonymous off` | Omit or include character name/notes in exports. |
| `/jof settings export` | Copy settings as a declarative string. |
| `/jof settings import SETTINGS` | Import a validated settings string. |
| `/jof set KEY VALUE` | Set one supported scalar setting. |
| `/jof profile save NAME · /jof profile load NAME` | Save or load a named settings profile. |
| `/jof retention COUNT DAYS` | Set history limits: 1–500 runs and 1–3650 days. |
| `/jof sale ITEMLINK COUNT TOTAL_COPPER` | Confirm a farm-stock sale with its total proceeds. |
| `/jof return ITEMLINK COUNT` | Restore a confirmed transfer from quarantined farm stock. |
| `/jof repair COPPER · /jof guildrepair COPPER` | Assign a personal or guild-funded repair share. |
| `/jof estimate COPPER` | Set the pending repair estimate. |
| `/jof consume COPPER` | Assign pre-existing/external consumable cost; module must be enabled. |
| `/jof use ITEMLINK COUNT` | Confirm consumption of farm loot; consumables module required. |
| `/jof cost COPPER` | Assign another explicit expense. |
| `/jof price ITEMLINK COPPER` | Set a manual unit-price override. |
| `/jof basis ITEMLINK COPPER` | Set total cost basis for carried/equipped holdings. |
| `/jof market LABEL` | Set a market label; normally use the Prices UI. |
| `/jof scan · /jof cancel` | Start an explicitly requested AH scan or cancel it. |
| `/jof fee BASIS_POINTS` | Set the AH cut for new runs: 0–10000; 500 = 5%. |
| `/jof method lowest\|median\|robust` | Select the offer statistic; browse summaries remain minimum-only. |
| `/jof providers PROVIDER,PROVIDER,...` | Set custom order using manual, own, auctioneer, auctionator, tsm. |
| `/jof filter quality all\|0..7` | Set or clear the minimum loot quality. |
| `/jof filter source SOURCE\|all` | Set or clear the loot-source filter. |
| `/jof disenchant ITEMLINK` | Prepare one optional expert observation; disenchant yourself. |
| `/jof disenchant confirm · /jof disenchant cancel` | Confirm or cancel the prepared observation. |

## Privacy by design

**Your farming history belongs to you.**

- **100% local storage:** WoW SavedVariables (`JustOneFarmDB`).
- **No telemetry, ads, registration, cloud or external network requests.**
- **No automatic public chat reports or addon-channel communication.** Optional notifications print locally on your screen/chat frame.
- Optional external price addons are read only through existing **local public APIs**. Your own AH queries contact only the game server after your explicit scan request.
- Reports and links open as **copyable text**. You decide what to share; nothing is uploaded.
- Readable **open source**, **MIT license**, no paid features.

Reports can contain your character, times and gear. Anonymous export removes character name/notes but is not a guarantee of absolute anonymity. [Stored data, retention and deletion](docs/PRIVACY.md).

## Validation & honest limits

**v1.0.2 · Interface 16001 · WoW Forever target 1.60.1 · Lua 5.1.** This is a Forever addon; compatibility with other WoW clients is not claimed.

The automated suite has **544 distinct passing cases, 0 failures**, run under **Lua 5.1.5 and Lua 5.4**, both from source and against the actual unpacked install ZIP. These cover accounting, loot/variants, localization, price adapters/scanner, DE data/valuation, tooltips, storage/migration, native combat segments and durability/swaps. Static checks verify TOC, shipped assets, excluded calls and package structure. The badge above shows the actual GitHub workflow status, not a hardcoded success label.

**Real in-game testing is separate:** Dennis reports extensive testing in the actual WoW Forever client and supplied the screenshots and final-test video linked above. This release work reruns automated checks; it does not claim another live game session or exhaustive coverage of every configuration.

Prices and DE are estimates, AH sales are not guaranteed, and native combat coverage can be incomplete. Modern Auctioneer equipment quotes need an unambiguous readable native item key; provider presence alone cannot prove data or compatibility with every version. Bank/guild-bank valuation, complete avoidance statistics and full proc/talent attribution are outside this release's scope. [Full test report and limitations](docs/TEST-REPORT.md).

To reproduce with Python 3, Lua 5.1 and system `liblua5.4`:

```sh
lua5.1 tests/suite.lua
python3 tools/run_lua.py
python3 tools/check_static.py
python3 tools/check_repository.py
python3 tools/package.py
python3 tools/check_install.py /usr/bin/lua5.1
```

The build writes to the sibling `../deliverables/` directory. Only the single-root install ZIP goes into AddOns. CI validates first and publishes the initial v1.0.2 release once; later runs leave existing tags/assets unchanged. It never uploads to CurseForge.

## Documentation & contributing

[User guide](docs/USER-GUIDE.md) · [Release scope](docs/RELEASE-1.0.2.md) · [Changelog](CHANGELOG.md) · [Architecture](docs/ARCHITECTURE.md) · [Price sources](docs/PRICE-SOURCES.md) · [DE sources](docs/DISENCHANT-SOURCES.md)

Use [Issues](https://github.com/dennishilk/JustOneFarm/issues) for reproducible bugs and suggestions. Include addon/client version, locale, expected/actual behaviour and relevant diagnostics. Remove personal data before sharing; do not post private SavedVariables. Historical Alpha documents are retained as development history, not the current release status.

---

## Made by Dennis Hilk

**Dennis Hilk (nebu)** — open-source developer from East Frisia, Germany.

**WoW Forever · EU Normal PvE**

Character: **Dennis Hilk** · Faction: **Horde** · Guild: **Ostfriesen Raid**

[Website](https://www.dennishilk.com) · [GitHub](https://github.com/dennishilk) · [YouTube](https://www.youtube.com/@dennishilk) · [Voluntary support](https://buymeacoffee.com/dennishilk)

### Sister Project · Just 20 Minutes

**[Just 20 Minutes](https://github.com/dennishilk/Just20Minutes)** — a friendly session timer for WoW Forever.

*Enjoy Azeroth. Remember real life.*

Two independent, privacy-friendly sister addons: keep an eye on your farm, and make room for life beyond Azeroth.

**For the Horde!**

Developed and tested on **Arch Linux**. *I use Arch btw.*

<sub>MIT © 2026 Dennis Hilk (nebu). Bundled DE references include their own MIT notice. Game screenshots depict World of Warcraft; game assets belong to their respective owners.</sub>
