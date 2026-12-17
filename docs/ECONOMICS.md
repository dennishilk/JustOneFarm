# Economic model / Wirtschaftliche Berechnungen

All money stored in model and price snapshots is integer copper. Statistical averages may be fractional while computing; displayed/stored expected copper is rounded once. Native damage is not a money amount. Alpha 2 retains this model; missing repair allocation is explicitly unknown, not confirmed zero.

A run has farm stock lots, external receipts, quarantined outflows, a bounded transaction journal, aggregate cash totals, separate wallet observations and immutable saved copies. `held`, `quarantine`, `sold`, `converted`, `consumed`, `received` describe provenance. Price snapshots are copied on first variant receipt. External receipts do not enter farm net.

```
held vendor estimate = sum(vendor unit × held quantity) on vendor-valued lots
held AH estimate = sum(AH unit × held quantity) on AH-valued lots
farm consumption value = confirmed consumption of farm-stock lots at captured value

gross = looted coins + confirmed farm sales + held vendor estimate
        + held AH estimate + farm consumption value
AH cut = sum(round(AH-valued lot total × configured basis points / 10000))
repair cost = assigned personal actual repairs + pending manual repair estimate
consumption cost = external/pre-existing assigned consumption + farm consumption value
expected net = gross - repair cost - consumption cost - other cash costs - AH cut
realized balance = looted coins + confirmed farm sales
                   - assigned personal actual repairs - assigned external consumption
                   - other assigned cash costs
expected net/hour = round(expected net × 3600 / unpaused elapsed seconds)
```

Zero duration produces an unknown rate, not infinity or a fabricated zero. Unknown prices are excluded and counted. A known zero vendor price is distinct from missing information. AH source/age gaps and approximate variants are visible. Listing deposits, sale likelihood, future expiration losses and non-observed fees are not inferred. AH cut is zero until explicitly configured, and the run stores its starting fee setting.

`GetMoney` deltas are informational only. Wallet deltas are never automatically called looted gold or added to net. Loot-money messages must match the client's self-loot formats; guild-deposit suffixes do not add guild coins to personal raw gold. Unknown formats flag missing coverage.

Normal inventory scans combine bags and equipment, so bag sorting and equipping do not create farm loot. Bank/trade/mail/vendor/AH contexts exclude ambiguous receipts. A negative item delta quarantines at most the matching farm quantity. A positive delta never independently creates loot. A bank transfer may therefore lower expected net until explicitly restored with `return`; this is conservative exclusion, not a claim that the item was destroyed. Identical item lots use farm-first disposal accounting because physical provenance is not exposed.

A confirmed sale consumes quarantine first, then held farm stock, and adds total proceeds once. For 1 item estimated at 5g sold for 4g, the stock value becomes 0 and realized sale becomes 4g: total 4g, not 9g. DE consumes 1 farm input, then values actual received materials; pre-existing input materials remain outside farm net. Confirmed use of a farmed consumable adds its captured value to both gross and consumption cost; this yields zero contribution after use and does not subtract it twice. Externally purchased consumables require exactly one assigned expense.

Durability is recorded as start/end/current evidence, with item links and equipment-change snapshots when enabled. No durability-to-gold model is asserted. Observed repair requests/quote/wallet matches can produce proposals in Alpha 2; proposals themselves never enter the run. Actual repair shares are user-confirmed through a selected current/archived run. They clear pending estimated repair cost. Guild-funded repairs are separate and do not reduce personal net. Several runs before repair cannot be allocated automatically in this build.

Historical snapshots preserve prices. Revaluation makes a separate copy, retaining original ID and a new revaluation timestamp. Recording limitations, confidence flags and missing data accompany exports. The user must not double-enter a sale or cash cost: separate manual confirmations are distinct journal events. No automatic claims about AH sale proceeds, mail, quest gold or pre-existing item gains are made.

Alpha-2 goals use unpaused elapsed time, raw-copper aggregates or new receipt counts. Raw targets exclude AH values. Estimated net targets retain uncertainty when repairs/prices are unassigned. Item goals use new received quantity by item ID, excluding pre-existing/external stock; later sale/consumption does not undo earned progress. Expected and realized values are never interchangeable.
