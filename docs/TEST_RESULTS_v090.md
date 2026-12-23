# Version 0.9.0 — actual engine test results

**COMPLETE — FULL TARGET REACHED.**

The second additional millennium begins at the unchanged v0.8 final day 450,580. Every counted day is an actual playable Godot daily simulation tick (ordinary AutoDirector decisions, resources, hazards, maintenance, population and accounts), not the separate planning model. Revision boundaries are preserved in paired reports and saves. Experimental replays are excluded from the main counted lineage. Logs can contain extra printed years after the last saved checkpoint; only matched report/save ticks count.

| Metric | Measured result |
|---|---:|
| Initial day | 450,580 |
| Required final day | 815,580 |
| Matched final day | 815,580 |
| Additional daily ticks | 365,000 / 365,000 |
| Additional simulation years | 1000.00 / 1,000 |
| Remaining days | 0 |
| Starting population | 8,167,915,746 |
| Final modeled population | 9,412,186,947 |
| Final modeled food | 100.000000% |
| Final modeled potable water | 100.000000% |
| Final modeled power | 100.000000% |
| Final modeled healthcare | 100.000000% |
| Final modeled poverty | 2.177406% |
| Final modeled waste pressure | 2.871803% |
| Peak modeled waste pressure | 3.114614% |
| Peak modeled poverty | 2.249855% |
| Global threshold-failure days | 0 |
| Current qualifying streak | 488,117 days (1337.31 years) |
| Reported invariant issues | 0 across 7 matched segments |

The low-waste qualifying streak includes the inherited v0.8 starting streak, not only days executed in v0.9. All figures are model quantities. Historical observed failures from the earlier millennium remain in ACTUAL_1000_AUDIT.txt.

## Exact revision boundaries

| Segment | Starting day | Final day | Actual years |
|---|---:|---:|---:|
| 1 | 450,580 | 472,845 | 61.00 |
| 2 | 472,845 | 488,540 | 43.00 |
| 3 | 488,540 | 515,185 | 73.00 |
| 4 | 515,185 | 527,960 | 35.00 |
| 5 | 527,960 | 571,760 | 120.00 |
| 6 | 571,760 | 590,010 | 50.00 |
| 7 | 590,010 | 815,580 | 618.00 |

Early segment 1 used the unchanged v0.8 engine; subsequent segments introduced the business/transport model, adaptive planning, exact metadata improvements, the intermodal retrofit and stricter per-mode/sector audit checks at recorded matched boundaries. This is not a claim that every one of the 1,000 years used the final unchanged v0.9 source.

## All-region minimum daily essentials

| Region | Food | Water | Power |
|---|---:|---:|---:|
| 0 | 100.000000% | 100.000000% | 100.000000% |
| 1 | 100.000000% | 100.000000% | 100.000000% |
| 2 | 100.000000% | 100.000000% | 100.000000% |
| 3 | 100.000000% | 100.000000% | 100.000000% |
| 4 | 100.000000% | 100.000000% | 100.000000% |
| 5 | 100.000000% | 100.000000% | 100.000000% |
| 6 | 100.000000% | 100.000000% | 100.000000% |
| 7 | 100.000000% | 100.000000% | 100.000000% |

## Final regional housing and poverty

| Region | Residents | Housing utilization | Poverty |
|---|---:|---:|---:|
| 0 | 863,992,547 | 97.9813% | 2.2588% |
| 1 | 1,304,812,468 | 93.6459% | 2.1300% |
| 2 | 1,419,008,858 | 95.3574% | 1.7679% |
| 3 | 973,805,136 | 95.9191% | 2.4064% |
| 4 | 1,355,283,027 | 93.8623% | 2.0123% |
| 5 | 1,442,135,464 | 95.3912% | 2.4348% |
| 6 | 849,483,265 | 97.6338% | 2.3503% |
| 7 | 1,203,666,181 | 95.2713% | 2.2234% |

Housing utilization above 100% indicates modeled overcrowding. The essential-service victory conditions do not require every nonessential capacity to be fully supplied.

## Passenger and business settlement at latest monthly survey

Survey day 815,580: 6,983,278,670 of 7,087,376,771 representative daily trips served (98.5312%).

| Mode | Representative daily trips |
|---|---:|
| Air | 685,951 |
| Bus | 2,196,835 |
| Car | 2,180,909 |
| Metro | 6,104,255,221 |
| Rail | 27,405,429 |
| Ship | 145,180 |
| Walk | 846,409,145 |

Trips are aggregated daily-equivalent monthly passenger assignments, not individual daily passenger logs. Cargo tonnes are separate.

Latest month-end fiscal day 815,580, amounts in millions of constant fictional dollars:

| Budget line | Model dollars (millions) |
|---|---:|
| Operating revenue | 18,494,630.275312 |
| Operating expenditure | 1,381,692.624024 |
| Operating surplus | 17,112,937.651289 |
| Net financing | 0.000000 |
| Change in cash | 17,112,937.654541 |
| Reconciliation error | 0.003252 |

Cumulative company profits tax actually paid since introduction: **$45,375,046.760M**. Balance sheet totals reconcile within floating-point tolerance.

Elections held: 312; mandate renewals: 312; final modeled turnout 77.9337%.

## Defects found and corrections

- Initial sector-profit calculations excluded actual receipts from company vendor contracts. The reworked two-phase settlement includes the matching receipts and charges profits tax from business deposits, transferring actual bank reserves to public cash. The separate five-year tax replay and controlled reconciliation tests pass.
- Road paths formerly permitted intermediate traversal of unrelated buildings. Road-only intermediate routing and capacity-separated walking and rail queues fix this. Walking-to-stop/rail/walking tests pass.
- Mature transport allocation initially overrelied on metros; most regions lacked airports, and available ferry/road capacity was unused. A paid intermodal terminal retrofit and capacity-bounded mode preferences now allocate all seven modes in the mature test. Fuel-starved aviation and bus tests prevent passengers using unsupplied services. The ten-year trial commissioned eight paid retrofits with no threshold failures.
- The new budget uses ledger deltas and separates financing from operating revenue. A save-reload regression initially used exact floating-point equality for a JSON amount; the test now uses a small rounding tolerance, and tax and account persistence are verified.
- More efficient mature planning was independently tested over 20 years; no thresholds failed. The new finite-capacity flow, supplier/tax and global arrival/departure checks remain active.
- Five-year public-budget stress replay tested reduced pension, school and preventive-health funding, then restored default budgets without recorded accounting or inventory invariant failures.

## Independent fresh-world verification

- 25,550 actual daily ticks (70 years), first reached eight billion on day 15,711 (43.04 years), final population 8,176,143,978, no invariant flags.
- The final 9,840 consecutive qualifying days achieved the eight-billion service and waste conditions. Early settlement startup did not meet the population threshold; the independent test deliberately allows early shortages. This independent experiment is not counted toward the requested continuation.

## Reproducible build and verification

- Full Godot scripted game test suite, targeted v0.9 transport/finance tests, graphical UI boot and mature-region smoke, asset export (87 definitions, 261 GLB variants). Linux headless is not a real Mac/Windows GPU or native executable test.
- Mature-region render profiling measured 23,829 detailed and 6,427 low-detail mesh instances (73.03% reduction); a single changed parcel refreshed in 4 ms in that headless workload. These geometry/update-time observations are not GPU frame-rate claims.
- Multiple matched 365-day same-model optimization comparisons produced byte-identical full save snapshots. Timing varies with workload and hardware. Optional native Rust transport kernel source and unit cases are included, but the Rust toolchain was absent here; native compilation and execution were not verified.
- The game uses aggregates, fictional assumptions, representative journeys and original stylized 3D geometry; not photorealism or individual simulation of all people or businesses. The public-budget and banking models reconcile locally but not a complete real national flow-of-funds economy.

To verify the final chain: `python3 scripts/audit_v090.py --require-complete`. See ACTUAL_V090_AUDIT.txt and ACTUAL_V090_MANIFEST.json. Historical first-millennium notes and the unchanged anchor are included.
