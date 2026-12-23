# 0.4.0 — Sustained victory experiment

This is a deterministic, in-game scenario test, not a claim that the real world can sustain the modeled city. The actual daily engine ran from an undeveloped civilization, with disasters enabled, ordinary paid construction and resource limits. The runner stopped after the uninterrupted goal was satisfied.

| Measure | Result |
|---|---:|
| Initial population / sites | 40,000 / 0 |
| Elapsed days | 47,620 |
| Elapsed simulated years | 130.466 |
| First 8 billion day | 10,639 (year 29.15) |
| Last reset day | 11,118 |
| First qualifying day of completed streak | 11,121 |
| Uninterrupted winning streak | 36,500 days / 100.00 years |
| Victory flag | True |
| Final population | 8,196,493,003 |
| Peak population | 8,196,493,003 |
| Final food / water / power | 100.000% / 100.000% / 100.000% |
| Final modeled poverty | 1.200% |
| Sites | 2,598 |
| Expansion orders | 1,531 |
| Repair orders | 276,682 |
| External import orders | 23,045 |
| Hazard events | 1,580 |
| Building types exercised | 72/72 |
| Invariant issues | 0 |
| Blocked planning decisions | 28,404 |
| Remaining modeled external uranium reserve | 9,019,574 tonnes |

## Daily victory criterion

The original threshold is unchanged: at least 8,000,000,000 people; population-weighted food, potable water and electrical coverage each at least 99.9%; poverty strictly below 3%. Any single-day failure resets the clock. The daily engine measured the streak; the JSON report samples each 30 days plus the final day. No years were extrapolated.

The last interruption was day 11,118, when population briefly dropped to 7,999,982,164; food, power and water coverage were all 100%.

## Final regional conditions

| Region | Residents | Food | Water | Power | Water reserve (days) | Landfill remaining (t) | Waste pressure |
|---|---:|---:|---:|---:|---:|---:|---:|
| Harbor Crown | 736,227,770 | 100.000% | 100.000% | 100.000% | 11.47 | 5,479,489,262 | 0.000% |
| Verdant Basin | 808,740,971 | 100.000% | 100.000% | 100.000% | 8.04 | 3,582,427,242 | 0.000% |
| Northern Timber | 1,302,646,441 | 100.000% | 100.000% | 100.000% | 8.04 | 0 | 100.000% |
| Ironback Range | 694,537,804 | 100.000% | 100.000% | 100.000% | 8.03 | 7,660,514,541 | 0.000% |
| Foundry Delta | 1,347,309,422 | 100.000% | 100.000% | 100.000% | 8.02 | 0 | 100.000% |
| Sunward Plateau | 1,445,565,289 | 100.000% | 100.000% | 100.000% | 8.01 | 0 | 100.000% |
| Gateway Coast | 762,546,398 | 100.000% | 100.000% | 100.000% | 11.18 | 4,921,444,616 | 0.000% |
| Renewal District | 1,098,918,907 | 100.000% | 100.000% | 100.000% | 8.03 | 1,145,882,743 | 0.000% |

## Remaining constraints

Landfill exhaustion and residual waste are important remaining challenges. Waste pressure is a model index, not a real-world measurement. The completed victory threshold does not require zero waste, total resource self-sufficiency or universally balanced regional transit. The Director can run out of buildable parcels. Use the revised Trade & stock panel to manually transfer residual waste to regions with recovery and landfill capacity, at normal freight costs. The final test uses the pre-existing automated planning logic; manual transfers were not used to manufacture the victory.

Food access depends on fictional imports, the world still depends on finite fuel and mineral reserves, and affordability, age distributions, engineering and climate assumptions are illustrative. One deterministic run does not establish that every strategy or random seed can win. Further tests should stress different hazard seeds, model overseas resource production and add automated waste routing and capacity planning.

## Reproduction

Use the UI Auto Test → Victory test (220y) → Fresh world, or run scripts/test_victory.sh / scripts/test_victory_windows.bat. The full experiment uses seed 718216. The included final save can be opened from the game menu without replacing your local save slot. Cross-check the report and save using scripts/audit_victory.py with the two JSON paths. The daily engine checks inventories, deposits, cash and balanced public postings; these are modeled checks, not engineering validation.

## Comparison

v0.3.0 reached 8 billion people but recorded only 4,659 uninterrupted days meeting the complete goal. The v0.4.0 experiment tracked the full streak, beginning from the founding world, and did not stop merely because the founding world was 100 years old.
