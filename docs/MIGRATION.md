# Schema 1 → 2

Alpha 2 updates a normal Alpha-1 SavedVariables database in place without clearing historical runs, manual prices, AH snapshots, named profiles, local DE outcomes or saved window coordinates. Missing settings receive defaults, invalid scalar settings are repaired and a small dated migration log is added. A future schema is still refused without writing.

Archived runs keep their original keys and price snapshots. Price lookup derives a canonical alias only when it is unambiguous. Conflicting old aliases remain stored and unresolved; no arbitrary winner is chosen. New writes use canonical keys. Canonicalization removes unique instance identity/link-level/spec display fields, not economic suffix/bonus/enchant data.

An interrupted Alpha-1 active run is archived at login without revaluation or offline elapsed time, even if resume-on-login was configured. It is not continued under mixed old/new live keys. A stopped report remains available. The addon explains this one-time transition. Start a new run for Alpha 2. This safety archive preserves the report even when automatic history was off.

Schema 2 adds goal metadata, transient phase/finish evidence, explicit repair-assignment status/proposals, per-segment issues and diagnostic counters. Old runs with no assigned personal/guild repairs do not retroactively become confirmed zero-cost runs. Known positive old repair amounts remain known. Old `missingSegment` is not silently declared complete.

Config imports accept old JOF1 scalar text and new JOF2 escaped scalar/provider/position fields. Validation occurs before applying any field. No `loadstring`, file loading or evaluated code is involved. No external storage, repository, account service or telemetry is used.

Before upgrading, close the game and optionally copy `WTF/.../SavedVariables/JustOneFarm.lua` and `.lua.bak`. Replace only the addon folder. For rollback, restore the Alpha-1 addon **and** its saved backup while the game is closed; Alpha 1 deliberately refuses a future schema 2. Test new install and actual upgrade using the supplied checklist. Mock migration fixtures validate preservation, not the client's own disk flush.

## Alpha-2 supplement: display name and durability defaults

The visible product name is **Just One Farm**. Folder/repository `JustOneFarm`, `JustOneFarmDB`, `/jof`, ZIP filenames and schema **2** are unchanged. Display renaming performs no migration or second archive of an existing Alpha-2 run. Missing settings receive defaults, including old named profiles when loaded:

| Setting | Default |
|---|---|
| `widgetDurability` | true; existing overall toggle retained, now displays average/minimum |
| `widgetMainHand`, `widgetOffHand` | true |
| `widgetDurabilityBar`, `durabilityWarning` | false |
| `durabilityWarnChat` | true; only used when warnings are enabled |
| `durabilityWarnScreen`, `durabilityWarnSound` | false |
| `durabilityGreen`, `durabilityOrange`, `durabilityRed` | 50, 25, 10 |

All settings participate in validated JOF1/JOF2 import/export and account/character/named profiles. Invalid threshold order resets to defaults when reading stored data and is rejected atomically on import or individual editing. The live equipment cache stays transient; historical run snapshots are not revalued or rewritten. New runs add bounded weapon/shield-change evidence and an initial observed baseline; old histories without those fields remain readable. A resumed run establishes a fresh observation baseline and flags the offline gap instead of inventing changes.
