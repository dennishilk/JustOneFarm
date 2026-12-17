# Runtime behaviour · v1.0.2

Readable, free MIT source. No telemetry, advertising, registration, external networking, addon-channel messaging or automatic public chat. Optional UI notices are local. Reports and creator links open as copyable text; no browser is launched and no report is uploaded.

No automatic spell casting, disenchant execution, auction posting/buying/cancellation, equipment change, movement, bank transfer, instance reset or repair is invoked. The repair hook observes a user action; it does not initiate repairs. Cursor clearing is limited to direct item-drop interaction. AH queries start only after an explicit scan request; events continue that same bounded scan. Item metadata requests use the native game API.

Native combat values are inspected with readability/publicness guards and may remain unavailable. No raw combat-log registration, client modification, memory access, secret-value exposure or native meter reset. Missing native coverage is labelled, not reconstructed as fact.

Bundled DE references have an MIT redistribution notice and source/version attribution. Classic distributions are estimates for Forever. Optional foreign price addons are read through public local APIs; their code/SavedVariables are not copied into the addon.

Static checks and mocks do not constitute Blizzard approval, exhaustive client/taint testing or a guarantee of future API/server behaviour. See [validation scope](TEST-REPORT.md) and [privacy](PRIVACY.md).
