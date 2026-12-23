# Version 0.12.0 — actual Godot engine test results

**COMPLETE — FULL TARGET REACHED**.

Fifth additional millennium from the immutable v0.11 checkpoint. Each counted step is a normal playable Godot daily simulation tick and actual AutoDirector action. No extrapolation, jumping simulation time, substitute planner or duplicate ticks. Separate stress, visual and fresh-world tests are not counted. Development revisions are documented rather than claiming one identical final engine version ran every day.

| Metric | Actual measured value |
|---|---:|
| Initial day | 1,545,580 |
| Target day | 1,910,580 |
| Exact matched end day | 1,910,580 |
| New actual daily ticks | 365,000 / 365,000 |
| New actual years | 1,000.00 / 1,000 |
| Remaining days | 0 |
| Start population | 9,476,172,238 |
| End population | 9,476,775,183 |
| Final Food | 100.000000% |
| Final Potable water | 100.000000% |
| Final Electricity | 100.000000% |
| Final Healthcare | 100.000000% |
| Final Employment | 99.710002% |
| Final Poverty | 2.039527% |
| Final Waste pressure | 2.998447% |
| Peak daily poverty | 2.042454% |
| Peak waste pressure | 3.139472% |
| Threshold-failure days | 0 |
| Current qualifying streak (inherited days included) | 522,535 days |
| Longest qualifying streak | 1,060,580 days |
| Exact public trial balance | 0 cents |
| Latest exact monthly ledger residual | 0 cents |
| Exact ledger daily audit ticks | 365,000 |
| Daily dispatch audit ticks | 344,925 |
| Physical battery repair ticks | 321,200 |
| Utility snapshot persistence ticks | 312,075 |
| Main lineage invariant flags | 0 |

## Audited numerical revision boundaries

| Segment | Start | End | Actual years | Dispatch audit | Battery fix | Saved daily flow |
|---|---:|---:|---:|---|---|---|
| SEGMENT_01.json | 1,545,580 | 1,565,655 | 55.00 | No | No | No |
| SEGMENT_02.json | 1,565,655 | 1,589,380 | 65.00 | Yes | No | No |
| SEGMENT_03.json | 1,589,380 | 1,598,505 | 25.00 | Yes | Yes | No |
| SEGMENT_04.json | 1,598,505 | 1,729,905 | 360.00 | Yes | Yes | Yes |
| SEGMENT_05.json | 1,729,905 | 1,910,580 | 495.00 | Yes | Yes | Yes |

Segment 01: unchanged v0.11 under development. Segment 02: source-level and four-slot electrical monitoring. Segment 03: physical storage repair. Segment 04 onward: also persists utility flow totals in the exact snapshot. Segment 05 starts from the matched 505-year checkpoint with the identical numerical source, using ten-year checkpoint intervals to reduce repeated report serialization. Uncommitted ticks at a checkpoint cutover are not included. Final numerical source hashes are included. Visual and interface changes do not advance the engine or change its random sequence in the tested fixture.

## Lowest observed daily coverage (all counted days)

| Region | Food | Water | Electricity |
|---|---:|---:|---:|
| Harbor Crown | 100.00000000% | 100.00000000% | 100.00000000% |
| Verdant Basin | 100.00000000% | 100.00000000% | 100.00000000% |
| Northern Timber | 100.00000000% | 100.00000000% | 100.00000000% |
| Ironback Range | 100.00000000% | 100.00000000% | 100.00000000% |
| Foundry Delta | 100.00000000% | 100.00000000% | 100.00000000% |
| Sunward Plateau | 100.00000000% | 100.00000000% | 100.00000000% |
| Gateway Coast | 100.00000000% | 100.00000000% | 100.00000000% |
| Renewal District | 100.00000000% | 100.00000000% | 100.00000000% |

## Final daily electrical dispatch

| Region | Generation MWh | Direct MWh | Battery MWh (total) | Charging loss MWh | Curtailed MWh |
|---|---:|---:|---:|---:|---:|
| Harbor Crown | 26,175,263 | 17,450,176 | 0 | 0 | 8,725,088 |
| Verdant Basin | 35,424,668 | 23,616,445 | 0 | 0 | 11,808,223 |
| Northern Timber | 39,949,241 | 24,060,121 | 0 | 0 | 15,889,120 |
| Ironback Range | 26,866,288 | 17,910,858 | 0 | 0 | 8,955,429 |
| Foundry Delta | 36,318,221 | 24,212,148 | 0 | 0 | 12,106,074 |
| Sunward Plateau | 42,423,003 | 26,169,356 | 0 | 0 | 16,253,647 |
| Gateway Coast | 27,386,574 | 18,257,716 | 0 | 0 | 9,128,858 |
| Renewal District | 39,528,558 | 22,231,832 | 0 | 0 | 17,296,727 |

Network transfers, losses, rejected generation, storage changes and per-slot load are preserved in the machine-readable final save. Battery discharge before network exchange can become direct grid delivery; the column totals are therefore not additive for delivered load. Model units are fictional aggregate MWh/MW.

## Independently matched electrical crisis replays

Each of the four seeds starts from the same actual v0.11 save and imposes a region-5 blackout and severe damage to generators, inhibiting repairs for the first three days. Each branch executes 60 real simulated days. The old blackout routine deleted all battery charge even across undamaged storage. The corrected model retains surviving charge, derates accessible capacity, and satisfies load within physical transmission constraints. This test deliberately allows shortages; no threshold failures are hidden in the sample.

| Seed | Old unmet MWh | Corrected unmet MWh | Corrected battery MWh | Corrected minimum local power | Corrected threshold-failure days |
|---|---:|---:|---:|---:|---:|
| 1 | 34,896,716 | 31,284,862 | 3,615,252 | 66.4778% | 4 |
| 2 | 39,667,844 | 36,250,177 | 3,424,228 | 61.8779% | 4 |
| 3 | 34,635,593 | 31,083,198 | 3,555,682 | 66.7249% | 4 |
| 4 | 40,273,150 | 36,923,808 | 3,356,383 | 61.2867% | 4 |

Aggregate unmet energy fell from 149,473,303 to 135,542,046 MWh (9.32023% lower). Each fixed branch recovered final local electricity coverage to 100%; all eight runs reported no invariant flags and zero exact public residual. These are controlled model scenarios, not a real-world prediction or assurance against every shock.

## Regression and defects repaired

- Road vehicles wrapped back to their edge origins before; they now travel connected roads with continuous turns and signal logic. Route refits refresh neighboring junctions when types change. Existing road actors retain their transforms when unrelated parcels change. Road graph edges are restricted to completed road parcels, so buses and trucks cannot drive through terminal buildings. Connector roadbeds support sloped terrain. The visual review also exposed overlapping deck seams; real road links now use one graded deck with both ends aligned to their junction cap, and the geometry regression explicitly checks each deck. Mature transit-oriented regions with isolated roads depict bounded local circulation, and trains use available station tracks without fabricating economic transport links.
- Pedestrians now use articulated representative gait and reverse continuously; traffic and local weather are isolated from simulation day, public cash, RNG and construction state. Tests check visible cargo and bus routes, bounded plumes, motion freeze, storm fade and adjacency rebuild.
- Blackout events deleted surviving charge; use physical damaged capacity and energy conservation. Actual daily generation, four time slots, direct delivery, battery charge/discharge, network loss and demand are audited and exposed in the new Power grid panel. Deliberate 100 MWh corruption is detected.
- The saved dispatch detail did not retain the global prior-day network flow; fix persists it and checks the audit immediately after save/reload. Interactive saves stage and verify a new file before replacing the old generation, keep a previous valid save, and expose explicit recovery. Controlled tests verify interruption and corruption recovery without overwriting the damaged primary.
- Persistent motion, graphics, volume, daylight and fullscreen preferences plus local diagnostic export tested in the interface. The revised guided tutorial completes all five actual steps in a practice starter game; it does not overwrite normal saves. Low-detail mesh grouping reduces rendering submissions structurally; GPU rendering is unverified.
- The existing renderer/asset catalog remains original. Exported eleven new representative actor meshes; chamfered vehicles, varied pedestrians, thermal facility plumes, seasonal foliage and richer weather. Demo previews render engine geometry offline rather than claim actual live GPU screenshots.

Deterministic save/resume: 365 actual days, split after 182. Maximum regional population difference 0.0; inventory difference 0.0 tonnes; cash difference 0.0 million; exact account difference 0 cents; other compared model projection differences []. Complete save hashes differ due to restart log messages.

See TEST_V012_FINAL_REGRESSION.log, TEST_V012_ACTOR_EXPORT.log, TEST_V012_RESUME.log, TEST_V012_PCK_SMOKE.log and TEST_V012_PCK_MATURE.log for evidence. All previous release reports are archived.

**Private Steam beta is not approved yet.** Source and Godot portable pack are present; real Mac/Windows GPU hardware, supported native executables, Steamworks account/App ID/SDK/depot tests and independent playtesting are not verified. No actual Steam publishing was attempted. See STEAM_BETA_READINESS.md.

## Independent fresh-world century

The final numerical engine executed 36,500 actual days from a new founding world, separate from the continuation. It first reached eight billion on day 15,175 (41.58 years), and ended with 8,759,147,350 people; its qualifying streak was 21,326 days. The 15,174 initial non-qualifying days are retained, as the fresh world had to develop from a small population. Essential minimums after first reaching eight billion were food 100.00000000%, power 100.00000000%, water 100.00000000%. Exact public trial balance 0 cents; invariant flags zero.

## Headless visual performance and geometry checks

The mature v0.11 fixture was loaded in all eight regions at both balanced and low detail. Mesh grouping retains original parcel ownership; only repeated identical opaque static geometry is submitted through MultiMesh. The dummy renderer does not prove live GPU output or FPS. Actual results:

- REGION 0 balanced meshes 27295 low 7022 batched 5727 into 247 groups; visual CPU ms/frame 0.408175
- REGION 1 balanced meshes 38718 low 8518 batched 7115 into 318 groups; visual CPU ms/frame 0.9758
- REGION 2 balanced meshes 40024 low 8405 batched 7000 into 313 groups; visual CPU ms/frame 0.77791666666667
- REGION 3 balanced meshes 29179 low 6529 batched 5345 into 243 groups; visual CPU ms/frame 0.59465
- REGION 4 balanced meshes 37708 low 7974 batched 6670 into 285 groups; visual CPU ms/frame 0.700875
- REGION 5 balanced meshes 41142 low 8407 batched 6994 into 324 groups; visual CPU ms/frame 0.78309166666667
- REGION 6 balanced meshes 27083 low 7085 batched 5751 into 254 groups; visual CPU ms/frame 0.795775
- REGION 7 balanced meshes 35834 low 7802 batched 6505 into 292 groups; visual CPU ms/frame 0.71296666666667
- V012 RENDER PREBETA: max 1 roads / 94 walkers / 14 transit; max display CPU 0.9758 ms/frame, headless only; mesh winding valid.
