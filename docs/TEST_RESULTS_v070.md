# Actual game 1,000-year stress test — v0.7.0

**INCOMPLETE — verified resumable checkpoint**

This is one continuous Godot game-engine lineage, with code corrections applied at explicit matched save/report segment boundaries; it is not a 1,000-year simulation exclusively on the final v0.7 code. Every progressed day invoked the same daily simulation and AutoDirector as the game, with disasters, consumption and production enabled. No annual interpolation, reduced planning model or victory shortcut was employed.

| Metric | Measured result |
|---|---:|
| Original starting day | 85,580 |
| Target day | 450,580 |
| Saved checkpoint day | 246,545 |
| Additional days actually completed | 160,965 / 365,000 |
| Additional years actually completed | 441 / 1,000 |
| Remaining additional years | 559 |
| Actual days on v0.7 development revisions | 59,495 (163 years) |
| Days since aquifer reserve policy activated | 33,945 |
| Population at checkpoint | 9,437,812,182 |
| Current global food / water / power coverage at saved checkpoint | 100.00% / 100.00% / 100.00% |
| Lowest logged daily global food / water / power coverage across the lineage | 98.27% / 100.00% / 100.00% |
| Peak daily waste pressure across lineage | 4.62% |
| Waste pressure at checkpoint | 2.71% |
| Poverty at checkpoint | 2.70% |
| Current extended qualifying streak | 4,244 days (11.6 years) |
| Longest recorded qualifying streak (includes inherited pre-test days) | 187,539 days (513.8 years) |
| Fresh uranium external reserve at checkpoint | 6,582,421 modeled tonnes |
| Fresh uranium consumed from starting v0.7 external reserve | 0 modeled tonnes (net reserve change) |
| Component replacements paid / completed since v0.7 changes | 12,463 / 12,461 |
| Old component mass recovered / residue | 16,070,182,764 / 6,262,864,320 modeled tonnes |
| External soil index | 100.00% |
| Finite external farm output capacity | 115.00% of base quota |
| Capital investment in hinterland farm expansion | $68,571M |
| Actual industrial water withdrawals per day at checkpoint | 145,889,142 modeled m³ |
| Invariant flags across all segments | 0 |

The historical 500-year milestone is not equivalent to the 1,000 additional years. During segment 12, a trial advance-food-order policy caused food shortages in the mature world and ended the continuous streak. That failure is retained in the audit, not erased. The final engine reserves freight capacity instead of placing extra food orders and funds a bounded, paid external farm expansion; the ongoing test must establish a new uninterrupted streak. Food service fell below target during the correction process; this is a real gameplay result, not an accounting invariant failure. The global threshold requires population ≥8 billion, food/water/power ≥99.9%, poverty below 3%, and waste pressure below 10%. Global coverage can mask local shortages; consult regional stats in the save and report. The result tests the game's model, not real-world feasibility.

## Exact continuation history
- Segments 1–4: previous 0.5/0.6 actual game line, including the recovered previous run and continuation.
- Segment 5: original v0.7 ecological, component and banking model from day 187,050.
- Segment 6: demand-aware geothermal dispatch and private financing corrections.
- Segment 7: refined scenario and soil recovery policies.
- Segment 8: actual industry water debits and sewage returns.
- Segment 9: freight/passenger dimension correction and neighborhood access.
- Segment 10: protected aquifer reserve policy.
- Segment 11: modest autoplay population buffer.
- Segment 12: trial of prefetched essential-food orders; mature-world supply interruption reset the current qualifying streak.
- Segment 13: freight-capacity reservation, without excessive advance food purchases.
- Segment 14: paid, delayed and capped external farm output capacity development (final engine).

## Regional ecological reserves and transit access
| Region | Aquifer | Geothermal heat | Transit access | Bank equity / loans |
|---|---:|---:|---:|---:|
| Harbor Crown | 15.0% | 100.0% | 81.5% | 2.01× |
| Verdant Basin | 100.0% | 100.0% | 82.2% | 1.77× |
| Northern Timber | 100.0% | 100.0% | 91.7% | 1.97× |
| Ironback Range | 15.0% | 100.0% | 78.1% | 1.87× |
| Foundry Delta | 100.0% | 100.0% | 84.1% | 2.01× |
| Sunward Plateau | 15.0% | 100.0% | 72.2% | 2.04× |
| Gateway Coast | 15.0% | 100.0% | 79.2% | 2.01× |
| Renewal District | 100.0% | 100.0% | 70.6% | 2.00× |

## Other validation
Separate 0.7 fresh actual-engine run completed 50 years, population 8,001,671,834, current food/water/power 100.00%/100.00%/100.00%. Invariant flags: []. First 8B target day 16,934; longest qualifying streak 858 days. This is not the inherited mature test.

After activating the 1% autoplay admission buffer, a separate exact continuation from fresh day 18,250 advanced 10 additional years to 8,092,975,108 residents; invariant flags [], current qualifying streak 1,622 days; minimum global food after target 98.22%.

After correcting food-order priority, the independent fresh-city lineage ran 5 more years. Minimum global daily coverage after target: food 100.000%, water 100.000%, power 100.000%. Population 8,100,959,810, current streak 3,447 days. Flags [].

Final freight-reservation follow-up: 5 years, minimum daily food/water/power 100.000%/100.000%/100.000%; current streak 5,272 days, flags [].

- Godot 4.8 headless simulation, utility, legacy-save migrations, v0.7 finance/renewal/finite-reserve tests, new construction test and scenario startup tests.
- Main graphical scene smoke checked in headless mode: region switching, picker, zoom buttons, simulated trackpad magnify handler, vegetation, panels.
- Exported 258 original GLB variants. Offline Blender renders use game geometry; they are not screenshots or photographs.
- Not all site types appear in this single autoplay strategy (see coverage.unexercised_types in the detailed reports). There is no claim of actual Mac/Windows GPU or signed executable testing.

## Resume
The playable snapshot is game/data/actual_1000_checkpoint.json, matching ACTUAL_1000_SEGMENT_14.save.json. Use CONTINUE_1000_MAC.command or CONTINUE_1000_WINDOWS.bat to resume to day 450580. The script retains a previous matched pair and does not overwrite the normal game save. Current status is an incomplete checkpoint unless the final audit says otherwise.
