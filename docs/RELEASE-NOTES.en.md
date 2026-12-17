# Just One Farm v1.0.2 – Initial Public Release

**Farm smarter, not harder.**

Just One Farm is a local farming companion for **WoW Forever**, for players who want to understand the loot, costs and combat behind a farm run. This first public GitHub release includes the existing client-tested v1.0.2 addon, complete source, bilingual documentation and a real-client screenshot gallery.

## Included

- Farm duration and active combat time, raw gold, loot value, estimated net and gold/hour, with separate repair/consumable/other expenses.
- Saved runs, comparisons, configurable goals and copyable text, Markdown, CSV and JSON reports.
- Vendor/AH prices, optional local Auctioneer and Auctionator public-API adapters, a TSM adapter where available, configurable source order and explicitly requested own AH scans.
- Compact item tooltips: vendor and auction value per item with gold/silver/copper icons, plus possible disenchant materials. Extra price details are opt-in.
- Bundled local disenchant reference data with material chances/quantities and expected-value comparisons. Reference/estimate explanations appear in the Disenchant page. Personal observations/imports are optional expert tools.
- Accessible native damage, healing, damage-taken and absorption segments, distinct spell/effect IDs and transparent partial-data indicators.
- Live average/minimum, main-hand and off-hand/shield durability, configurable thresholds/notices and timestamped equipment swaps without restarting the run.
- German/English UI, draggable/customizable windows and widget, minimap coin, module switches, profiles and a personal About card.

## Install / update

Download **JustOneFarm-v1.0.2.zip** and extract its single `JustOneFarm` folder into `World of Warcraft/_forever_/Interface/AddOns/`. Enable **Just One Farm** in the AddOns menu, restart for first installation or `/reload` after updating, then open `/jof`. Use the named ZIP asset rather than GitHub's automatic source archives.

Existing settings, prices, profiles and history remain in `JustOneFarmDB`; schema 2 is unchanged. Back up important SavedVariables before updating. This publication changes documentation, CI and reproducible packaging; the addon runtime is unchanged from the supplied v1.0.2 baseline.

## Validation and limits

**544 distinct automated cases pass, 0 fail**, under Lua 5.1.5 and Lua 5.4, both from source and against the actual unpacked install ZIP. Lua syntax, TOC Interface **16001**, localization, prices/scanner, disenchant data, tooltips, storage/migration, combat, durability, licenses, assets and ZIP structure are checked. GitHub Actions repeats the checks before publishing.

Dennis reports extensive real WoW Forever client testing and supplied the screenshot gallery and [final test video](https://youtu.be/Fm_qXV0jZoM). Automated mock tests are separate from those user-reported in-game tests; they are not exhaustive game/client verification.

Classic-reference disenchant probabilities are **estimates for Forever**, not guaranteed server chances. Missing material prices, absent provider data or inaccessible native segments remain visible limitations. Native healing is not claimed to be complete effective self-healing; exact avoidance and full proc/talent causality are not inferred. Other WoW clients are not claimed compatible.

## Privacy and license

**Local SavedVariables only.** No telemetry, ads, registration, cloud, external network requests or automatic public chat reports. Optional price addons are read locally; own AH queries contact the game server only after the user requests a scan. Reports are copied manually. Open source under **MIT**, © 2026 Dennis Hilk (nebu); bundled third-party MIT notice included.

[English README](https://github.com/dennishilk/JustOneFarm/blob/main/README.md) · [Deutsch](https://github.com/dennishilk/JustOneFarm/blob/main/README.de.md) · [Issues](https://github.com/dennishilk/JustOneFarm/issues) · [Full changelog](https://github.com/dennishilk/JustOneFarm/blob/main/CHANGELOG.md)

The install ZIP is also suitable for Dennis' **manual CurseForge upload**. This GitHub release does not publish to CurseForge.

**For the Horde!** Developed and tested on Arch Linux. *I use Arch btw.*
