# Preisquellen / price sources · 1.0.2

All providers are **optional, local, read-only**. Detection checks function presence; it does not mean every item has a price. Quotes record the provider and method per item. The Prices/Diagnostics page labels the **last lookup**, not a fictitious global active price source. Provider data is read when a quote is needed; no background scans, foreign SavedVariables traversal, scan buttons or addon configuration are triggered.

| Mode | Lookup order |
| --- | --- |
| Automatic | Manual override → Auctioneer → Auctionator → TSM → own snapshot |
| Prefer Auctioneer | Same explicit Auctioneer-first policy as Automatic |
| Prefer internal | Manual override → own snapshot → Auctioneer → Auctionator → TSM |
| Own scans / manual only | Manual override → own snapshot; no external getters |
| Custom | Existing/user-selected provider order, including deliberate override ordering |

With no usable quote the accounting model retains known vendor value, otherwise unknown. A complete valid zero quote is distinct from missing data. Quotes that are negative, secret, non-finite, throw or exceed the supported money range are skipped. Existing per-lot snapshots stay frozen. Changing the mode does not pause a run, revalue historical lots or start an AH scan.

Fresh installs choose Automatic. Existing account/character settings and old named profiles with a provider order choose Custom, preserving that order. Importing an old settings string containing an order but no source mode likewise chooses Custom. `/jof providers ...` switches to Custom. The settings page shows reorder controls only in that mode.

## Verified interfaces, checked 2026-12-17

- Modern [Auctioneer public API](https://github.com/NoobyGains/Auctioneer-Forever/blob/main/Auctioneer/API.md): `Auctioneer:Statistics(itemKey)`; sorted statistic entries use `stat:Best()`. Commodities use item ID, equipment uses a native key from an owned bag item or equipment slot. Equipment without an unambiguous readable native key falls back; it is not guessed from item ID. The documented price/metric return has no timestamp, so age remains unknown. Modern statistics are skipped in combat.
- Legacy `AucAdvanced.API.GetMarketValue(link)` remains an optional fallback for Auctioneer suites exposing that public API. The primary CurseForge [Forever suite 4.0.16](https://www.curseforge.com/wow/addons/auctioneer-forever/files/10144990) was inspected for compatibility. No GPL source or data is copied into this project.
- [Auctionator public API](https://github.com/Auctionator/Auctionator/wiki/API): existing v1 item-link price, age and exactness getters. Age is whole days where supplied; no exact scan time is invented. The prior Alpha-2.1 implementation remains.
- TSM: existing public `ToItemString` and `GetCustomPriceValue("dbmarket", itemString)` adapter. No new live compatibility claim is made for a specific TSM build.

The own scanner remains the Alpha-2.1 native browse/replicate state machine. Scans require an explicit user click/command, open AH, enabled scanner, configured market and passed gates. Reading optional addon prices does not need your own scan, but those addons must have their own usable local data. External-addon data age, realm/context selection and coverage remain the provider's responsibility when its API does not expose them.

The packaged addon contains no online downloader. Research URLs describe development-time verification only. Native AH queries contact the game server; the privacy promise therefore says **no external network requests**, rather than claiming that a manually requested AH scan never uses a network.


## Interface validation scope

The actual Forever Suite 4.0.16 `Auc-Advanced/CoreAPI.lua` public function `lib.GetMarketValue(itemLink, serverKey, confidence)` was inspected, as was the modern `Auctioneer:Statistics`/`Stat:Best` documentation. Native `ItemLocation:CreateFromBagAndSlot` and `:CreateFromEquipmentSlot` feed exact equipment keys. Runtime function presence selects only interfaces actually exposed by the installed addon. No scan or timestamp getter is invented. API documentation/package inspection is not execution on Dennis' computer: Dennis reports real-client testing, but this does not establish a complete live comparison of every provider build.

Provider data is read again for new quotes; item tooltips may reuse results for at most one second. Missing item data invalidates the tooltip cache on its native event. A complete existing lot valuation and saved reports are not silently revalued. The local Prices/Diagnostics page separates source mode, detected Auctioneer, last per-item quote, known/unknown age and last own successful scan.
