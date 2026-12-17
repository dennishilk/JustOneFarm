# Validation report · v1.0.2 · 17 December 2026

**544 distinct automated cases pass, 0 fail**, under **Lua 5.1.5** and **Lua 5.4**, both from source and against the actual unpacked install ZIP. Running the same suite four ways does not create 2,176 distinct cases.

## Automated coverage

| Area | Scope |
| --- | --- |
| Accounting | Copper-based invariants, 300 deterministic randomized transaction sequences, alternative valuations, confirmed sales/conversion/consumption and repair assignment |
| Loot and prices | DE/EN self-loot formats, quantities and item variants, transfers/binding, public Auctioneer/Auctionator/TSM adapters, source preferences and native browse/replication scan state machines |
| Disenchanting | Local quality/class/item-level bands and boundaries, known exclusions/overrides, probability sums, own observation precedence, missing data and expected-value calculations |
| Tooltips | Coin textures, compact/opt-in details, localized materials/chances/quantities, event loading/cache, no reference/source caveat in either tooltip mode; explanations retained in the DE page |
| Storage | Schema/migration fixtures, existing settings/profiles/history/price snapshots, import validation and exports |
| Combat | Native segment replacement/coverage, distinct spell IDs and equipment effects, separate absorption; no assertion of complete native data |
| Durability | Main/off-hand and overall cache, thresholds/broken/unknown states, bounded notices and timestamped swaps without resetting the run |
| UI/localization | DE/EN key parity, frame interactions and mocked geometry. Mocks are not pixel-perfect client rendering |
| Release | Lua 5.1 syntax, exact 21-file TOC load set, Interface 16001, single metadata version, avatar/licensing, excluded calls, documentation links/commands and install ZIP structure |

Logs: [source Lua 5.4](../tests/latest-output.txt), [source Lua 5.1](../tests/lua51-output.txt), [install Lua 5.4](../tests/install-lua54-output.txt), [install Lua 5.1](../tests/install-lua51-output.txt). The GitHub workflow repeats validation and only then creates the initial release. Its badge reads live workflow status.

## Actual in-game testing — user-reported

Dennis reports that the existing addon has been tested extensively in the real WoW Forever client. He supplied nine actual client screenshots and the [final-test video link](https://youtu.be/Fm_qXV0jZoM) for this release. These are separate from the automated mock tests rerun for publication. The agent did not run another live game session and does not infer a comprehensive per-option/per-provider acceptance record from the video or screenshots.

The supplied video is linked exactly as provided. A real client screenshot serves as its clickable preview; the public YouTube thumbnail was not retrievable during preparation. The CurseForge project screenshot indicates pending new-project moderation; no automatic CurseForge upload is performed.

## Practical limits

- Classic-reference DE probabilities are estimates for Forever, not a measured complete server distribution. Unsupported custom/rare low-level outcomes and incomplete material prices remain unknown/partial.
- Optional public API presence is checked at runtime. Missing quotes, unknown age, external-addon context and unsupported versions fall back or remain unknown; no live test of every provider build is claimed.
- Native combat data can be inaccessible, reset, evicted or partial. Exact block/parry/dodge, complete proc/talent causality, overheal and complete effective self-healing are not inferred.
- Bank/guild-bank valuation is not implemented. Identical item links do not prove physical-copy identity. Historical prices are frozen; uncertain transfers are conservative.
- SavedVariables depend on WoW's logout/reload persistence. No crash-proof continuous disk writes, blanket taint/performance guarantee or compatibility with other WoW clients is claimed.

## Reproduction

```sh
lua5.1 tests/suite.lua
python3 tools/run_lua.py
python3 tools/check_static.py
python3 tools/check_repository.py
python3 tools/package.py
python3 tools/check_install.py /usr/bin/lua5.1
```

GitHub Actions also parses every addon/test Lua file with `luac5.1 -p`. Local Lua 5.1.5 was built from official sources in an ignored research directory and is not redistributed. Packaging fixes ZIP metadata; local and CI install bytes can be compared by SHA-256. No screenshots/tests/docs enter the install archive.

[Current release scope](RELEASE-1.0.2.md) · [Historical pre-publication test report](archive/TEST-REPORT-pre-public.md)
