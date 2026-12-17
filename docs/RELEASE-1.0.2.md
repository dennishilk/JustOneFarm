# Just One Farm · v1.0.2 public release scope

Initial public GitHub release, 17 December 2026. Target: WoW Forever 1.60.1, Interface 16001, Lua 5.1. MIT © Dennis Hilk (nebu).

The addon runtime is the existing 1.0.2 baseline. No functionality, defaults, settings or SavedVariables are changed for publication. Display name **Just One Farm**; folder/ID **JustOneFarm**; database **JustOneFarmDB**, schema **2**; command **/jof**.

Publication adds equivalent English/German product READMEs, supplied JOF logo and nine real-client screenshots, the supplied final-test video link, an accurate complete command table, current release/privacy/price/DE documentation and GitHub CI. The install package excludes repository media and development files. Packaging fixes file timestamps/permissions so the same runtime source produces the same install ZIP on local and CI builds; a standard `.zip.sha256` file accompanies it.

[English release changelog](RELEASE-NOTES.en.md) · [Deutsch](RELEASE-NOTES.de.md) · [Validation scope](TEST-REPORT.md) · [Manual CurseForge upload](CURSEFORGE-PUBLISH.md)

## Evidence

- 544 distinct automated cases; Lua 5.1.5 and 5.4, source and unpacked install files. See committed test logs and actual GitHub workflow results.
- Dennis reports extensive actual Forever-client testing and supplies the real screenshot gallery and [final-test video](https://youtu.be/Fm_qXV0jZoM). This publication task does not itself execute a game client.
- Price-provider public API compatibility is guarded and mock-tested. Detection does not prove a quote for every item or a live test of every external addon version.
- The bundled DE data carries its MIT notice and source/version attribution. Classic distributions are estimates for Forever, not a measured complete server distribution.

## Known limits

Prices can be missing, approximate, stale or tied to the provider's context. AH sales are not guaranteed. Historical per-lot values remain frozen. Material-price gaps make DE expectations incomplete. Unsupported custom/low-level rare outcomes stay unknown. Native meter coverage can be partial; complete avoidance, effective self-healing and proc/talent causality are not claimed. Physical-copy identity is not proven by equal item links. Bank/guild-bank valuation is not implemented. SavedVariables are normally flushed by WoW at logout/reload, not continuously.

The CurseForge listing/upload is handled manually by Dennis. No verified public listing URL was supplied, so both READMEs omit a CurseForge badge/link rather than guessing it. The video is linked exactly as supplied; its preview uses a real client screenshot because the public YouTube thumbnail was not retrievable during preparation.

Historical Alpha documents and pre-publication reports are retained as development history; they do not label v1.0.2 an Alpha/Beta or supersede this scope.
