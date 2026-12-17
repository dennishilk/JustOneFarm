# Entzauberungsdaten / Disenchant data · 1.0.0

**Version 1.0.0 includes a local, MIT-licensed Classic reference with documented Forever exceptions.** It works without import. Confirmed own same-build outcomes take precedence, followed by explicitly enabled local references, then the bundled estimate. The Disenchant tab explains the Classic estimate basis; item tooltips show prices and materials without source notes. [Provenance and licenses](DISENCHANT-SOURCES.md).

## Eligibility and fallback

An exact variant with a confirmed own outcome in the current build is labelled confirmed. An enabled local reference is labelled as a reference, not independently verified. Public item class IDs 2/4 (weapon/armor) and quality 2–4 identify only possible regular candidates; they cannot establish exceptions, required enchanting skill or success. Incomplete item metadata remains unknown. Observations/references can represent custom items without pretending the generic heuristic proves them.

If no usable distribution exists, DE value stays unknown. Normal farm valuation still uses known AH/vendor values or unknown; missing DE data never turns the item into a precise zero. Missing material prices make the expectation incomplete. A complete valid zero is distinct from a missing price. Material quotes follow the selected local price-source mode; no online lookup is made.

## Confirmed local observations

Observation recording is optional. Select an exact in-bag item, arm capture, manually disenchant exactly that item, receive its materials and explicitly confirm within 120 seconds. Final confirmation requires a readable successful player cast of spell 13262, exactly one missing source, captured materials and the same run. No automatic cast, targeting or disenchant action exists. Do not mix unrelated loot, trades or another DE into that window; automatic target attribution is not guaranteed.

Actual materials replace a farm input's stock value. Materials from pre-existing inputs remain external and excluded from farm profit. Unassigned/ambiguous DE stays excluded. Fungible identical prior/farm items use the existing documented farm-first convention, not a physical-origin claim.

At most 500 input variants, the latest 500 full outcomes per variant/build and two prior build groups are retained. The whole material set per outcome preserves co-occurrence. Current-build observations take precedence over references. Old or missing build identities stay stored but are not used as current evidence.

For retained N and material m: occurrence frequency = hits/N; mean positive quantity = sum/hits; expected copper = round(sum over materials of sum_quantity/N × current unit price). Wilson 95% intervals describe occurrence uncertainty, not a verified game drop table. Small samples never imply a guarantee for the next item.

## Local reference import/export

Open **Entzauberung → Expertenfunktionen anzeigen → Lokale Entzauberungstabelle importieren**. Paste one exact input variant per import. Import is atomic and does not enable its use. Enable **Eigene importierte Entzauberungstabellen verwenden** separately. Selecting that item also offers a copy/export action. The option is included in profile/settings export; the actual tables stay in local SavedVariables.

Declarative format, one field/outcome per line:

```text
JOFDE1
build=YOUR_CURRENT_BUILD
source=Own verified source and revision
item=item:100
1|item:2=2,item:3=1
3|item:2=4
```

**This is a fictional arithmetic example, not a game dataset.** Replace input/material keys, outcomes and build only with independently checked data you are entitled to use. `YOUR_CURRENT_BUILD` is deliberately not a real build and is rejected until replaced. Copy the build from `/jof diagnostics`. An import only validates structure and build compatibility; it cannot establish that the submitted probabilities are true.

Each outcome has a positive integer relative weight followed by its complete co-occurring material quantities. The example's weights total 4; material 3 appears in 1/4 of outcomes, material 2 averages 3.5 units. With fictional prices 100 and 300 copper, the expectation is 425 copper. Reference weights are not reported as empirical sample size or a Wilson confidence interval.

Limits: 12,000 bytes, 20 outcomes, 8 unique materials per outcome, weights 1–100,000, quantities 1–1,000, source text 1–160 characters, build text ≤40 characters, canonical item keys ≤512 characters and IDs 1–10,000,000, at most 200 stored reference input variants. Duplicate outputs within an outcome, empty outcomes, source-as-output, control/markup in provenance, malformed keys, different/unknown builds and oversize inputs are rejected. Existing entries survive failure. Re-import replaces only the selected variant. Import is blocked in combat and during a pending capture. No Lua code or executable expression is evaluated.

## Farm alternative and historical values

When a first accepted farm receipt occurs outside combat and complete material prices are available, a small DE value/source/build/time snapshot is saved on the lot. Subsequent receipts of that exact lot reuse its snapshot. Missing/combat-time estimates are not backfilled as if known at receipt.

Overview and reports show **Entzauberungsalternative · Teilbestand** for held farm stock with complete saved estimates. This is separate from net, not added to the vendor/AH stock value. External stock, quarantined outflows, sold/consumed/converted sources do not contribute. A confirmed conversion removes the source and adds actual materials once. Later price changes do not rewrite old snapshots or saved runs.

## Sources and scope

Bundled data, exceptions, MIT notice and the reported Greater Magic Essence override are documented in [DISENCHANT-SOURCES.md](DISENCHANT-SOURCES.md). The server distribution is not claimed to be independently confirmed. The unsupported rare level-5–15 bracket and known special-loot items remain unknown. Generic quality/class rules do not prove required skill or every custom exception.

Normal tooltips show materials without extended mode, use native localized names/quality colours, and request missing native item cache entries once. Duplicate callbacks do not add another block; load events can rebuild the visible native tooltip. A bounded one-second cache reduces repeated valuation work. No permanent tooltip polling or external data service exists. Expert import and own capture remain optional.

Deutsch: Installieren und ein Item ansehen genügt für die mitgelieferte Vorschau. Classic-Referenzen bleiben sichtbar als Schätzung markiert. Eigene aktuelle Ergebnisse haben Vorrang. Unbekannte Sonderfälle und fehlende Preise werden nicht als garantierte Nullwerte ausgegeben.
