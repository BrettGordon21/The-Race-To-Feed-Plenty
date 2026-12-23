# v0.5.0 — verification and known limitations

## A. Actual Godot engine: completed checkpoint
Two consecutive segments, both run daily with disasters enabled, from the v0.4 benchmark (day 47,620). This is a continued mature-world trial, not a fresh-world five-century victory. Segment 1 ran 13,505 days (37 years) to day 61,125. It exposed a disposal backlog (worst global waste pressure 51.05%), variable landfill capacity and unwanted gas expansion. Fixed shared waste destination accounting, physical landfill capacity and mature-world energy planning, then loaded the exact segment-1 checkpoint. Segment 2 ran 24,455 days (67 years) to day 85,580. The combined additional simulated interval was 37,960 days / 104 years. The included engine checkpoint is from this revised segment, before some later optional strategy/governance/UI features that do not change the selected Balanced defaults. Those features were tested separately.

| Metric | Actual engine checkpoint |
| --- | ---: |
| Population | 8,510,693,941 |
| Global food, water, power | 100%, 100%, 100% |
| Poverty | 1.2% modeled |
| Waste pressure | 3.114% modeled |
| Worst waste pressure in revised segment | 3.166% |
| Continuous legacy qualifying days (includes inherited v0.4 streak) | 74,460 |
| Continuous extended qualifying days (8B, 99.9% each essential, poverty <3%, waste pressure <10%) | 36,794 (100.81 years) |
| Hazard count in world, cumulative | 2,745 |
| Invariant flags in these two segments | 0 |
| Completed 500-year detailed engine test | NO |

Both daily-run reports record minimum food/water/power 100% after target; the extended streak reset in the first segment while waste was being improved. The game is not proven to sustain 8B for 500 years in its detailed simulation. No claim of indefinite or fully self-sufficient sustainability. The final save and report are checksummed by the release archive, and both agree on day and streak. Use main menu **Explore extended test world** to open it.

Evidence: ITERATION_1.json/.save.json/.log and DETAILED_TEST_SEGMENT_2.json/.save.json/.log. Reports are actual daily extrema and sampled time series, and logs are truncated at the saved year checkpoint.

## B. Separate native planning model: three 500-year passes
The C++17 model was initialized from the saved aggregates of day 61,125 and used independently seeded daily disturbances. It advances 182,500 days per 500 years and pays for transmission, storage, renewable power and repository expansions, constrained by modeled land/resource/cash limits. It handles simplified eight-node routing, finite fuels, storage and disposal, external food quotas and population updates. It does not execute the Godot game, simulate individual citizens or construction scheduling, or test poverty. It uses approximate coefficients and simplified supply/market dynamics that differ from the detailed game. Orders are paid capacity additions on review dates, not full construction lead times. Its 'extended' criterion means population >=8B, >=99.9% essential coverage, low waste, not the full game condition.

| Seed | Years | Minimum population | Min food/water/power | Maximum waste index | Missed essential days | Modeled hazards | Result |
|---|---:|---:|---|---:|---:|---:|---|
| 718216 | 500 | 8.310B | 100% / 100% / 100% | 0% | 0 | 5,882 | PASS |
| 721 | 500 | 8.310B | 100% / 100% / 100% | 0% | 0 | 5,879 | PASS |
| 945 | 500 | 8.310B | 100% / 100% / 100% | 0% | 0 | 5,832 | PASS |
| 718216 | 1,000 | 8.310B | 100% / 100% / 90.264% | 100% | 106,905 | 11,642 | FAIL |

All 500-year trials reached about 9.105B peak population, had 182,500 uninterrupted qualifying days under the screening model, retained about 2.14M modeled tonnes of uranium and funded 8 repository, 121 renewable, 175 transmission and 57 battery orders per trial. Zero modeled waste pressure means waste did not exceed the modeled recovery/disposal thresholds, not that output has no waste. Earlier alternative seeded runs missed essential supply for 21 and 12 days; paid storage/transmission policy corrections fixed those specific cases. The 1,000-year run exhausts uranium and repository capacity, suffers electrical deficits, and reaches only 258,075 continuous qualifying days (~707 years). End population ~8.992B. More diversified zero-fuel baseload, circular capacity and more realistic depletion modeling are needed. No extrapolation or claim of a 1,000-year victory.

Evidence: PLANNING_500_SEED_*_FINAL.csv/.log and PLANNING_1000_FINAL.csv/.log. Initial and intermediate CSVs retained. Source native-planner/century.cpp; reproduction commands in README.

## C. Functional QA
- All three GDScript unit-style test suites returned zero failures: new features, simulation, and utility routing.
- New 12 scenarios each launch and advance one day; scenario state persists across save/load. Full individual scenario victories not verified.
- One-year founding-mode detailed autoplay: 232 sites, population 4,813,631; 100% water and food, 98.823% power at end, zero ledger/stock invariant flags. Early electricity service remains a work item.
- Source UI smoke includes new panels, eight maps, map picking, zoom/pinch and foliage. Extended benchmark and packed game smoke logs included.
- 234 GLBs verified binary header, length, JSON and mesh presence. Original Blender previews use project geometry; not real in-game screenshots. Realistic appearance remains stylized and requires further asset production.
- Linux Godot 4.8 headless; GPU/trackpad on macOS and Windows untested. Rust source not compiled (toolchain absent); C++ planning tool compiled and exercised. No signed .app/.exe included; export scripts and portable PCK provided.
- Full individual microscopic traffic, private enterprise economy, competing independent AI civilizations, scientifically validated engineering/health models and full native Rust migration remain follow-up work.
