# Version 0.6.0 — actual engine test results
**Important: the 1,000-year actual-game run was started and is incomplete at this release checkpoint. No reduced/planning model was substituted for it.** The matching engine screenshot-independent JSON reports, saves and logs are included. The continuing test was at day 122,080 when the release snapshot was taken; its intended endpoint is day 450,580 (365,000 daily ticks after the v0.5 day-85,580 starting world). The original test source is game/data/extended_world.json.

## A. Actual detailed Godot engine — first 100 years
The run was executed in three consecutive segments using the standard Civilization.simulate_day and AutoDirector daily rules with disasters enabled:
| Segment | Start day | End day | New years | Minimum food/water/power | Maximum global waste pressure | Paid refits |
|---|---:|---:|---:|---|---:|---:|
| Initial v0.6 | 85580 | 107480 | 60 | 100% / 100% / 100% | 4.6203% | 452 |
| First revised renewable policy | 107480 | 113320 | 16 | 100% / 100% / 100% | 2.8665% | 104 |
| Final revised renewable policy | 113320 | 122080 | 24 | 100% / 100% / 100% | 2.8621% | 34 |

The first depleted-uranium side trial revealed a sub-99.9% power day during drought. The first renewable-planner revision was insufficient at the same starting fixture. The final revision accelerates paid refits and removes the unnecessary minimum projected nonfuel capacity restriction. It passed the repeat of that same 20-year fuel exhaustion trial. For the main run, each iteration resumed from the exact previous report/save pair (including RNG state), never from a newly created synthetic population. No qualifying-streak interruption was recorded across the 36,500 added days; the streak in the loaded save includes 36,794 qualifying earlier days accumulated by v0.5. These are actual daily thresholds, not annual sample interpolation.

| Metric | Verified checkpoint value |
|---|---:|
| Added detailed elapsed time | 100 years / 36,500 days |
| Population | 8,785,882,933 |
| Food, water, power | 100%, 100%, 100% |
| Poverty | 1.20% modeled |
| Waste pressure | 2.7575% modeled |
| Peak waste pressure across all three segments | 4.6203% |
| Uninterrupted extended qualifying days including inherited streak | 73,294 (~200.81 years) |
| Uranium market supply remaining | 6,582,420.57 modeled tonnes |
| Fresh uranium burned during last 24-year segment | 0 modeled tonnes |
| Remaining repository capacity | 91.153 billion modeled tonnes |
| Hazardous rejects contained since v0.6 start | 190.057 million modeled tonnes |
| Aggregate used in modeled maintenance since v0.6 start | 137.865 billion modeled tonnes |
| Cumulative hazard count | 3,877 |
| New hazard events over 100 additional years | 1,132 |
| Paid refits across three segments | 590 |
| Detected ledger/stock invariant flags | 0 |
| Completed full 365,000-day trial | **NO — 900 additional years remain at packaged checkpoint** |

Evidence: ACTUAL_1000_SEGMENT_1–3 report.json, .save.json and .log, ACTUAL_1000_AUDIT.txt and game/data/actual_1000_checkpoint.json. Audit independently checks continuity, matching save/report dates and streaks, reserve/inventory non-negativity and internal flags. Main trial continues from final revised model in the working environment if execution remains active; the distributed ZIP is a fixed checkpoint, not a live connection. To reproduce the rest, use CONTINUE_1000_MAC.command or CONTINUE_1000_WINDOWS.bat. The runner resumes at the newer local saved checkpoint if available and runs to absolute target day 450580.

## B. Controlled actual-game uranium exhaustion
A separate synthetic stress fixture was produced from the day-103100 actual run snapshot (EXHAUSTION_TEST_SOURCE.save.json): market uranium and all regional uranium stocks set explicitly to zero; no other population or money values modified. This is intentionally adversarial, separate from the main chronological run. Each version ran 7,300 actual daily ticks.
| Trial | Minimum essential services | Result |
|---|---|---|
| Initial | food 100%, water 100%, power 99.8985% | failed qualifying streak |
| First revision | food 100%, water 100%, power 99.8986% | failed qualifying streak |
| Final revised policy | food 100%, water 100%, power 100% | PASS, 20 years, no reset |
Final population 8,700,919,138; waste pressure at end 2.7452%, maximum 2.8479%; zero market uranium or stock throughout, 138 paid refits, 0 invariant flags. This demonstrates the corrected policy on one specific 20-year stress scenario; it does not establish a 1,000-year uranium-free result for every possible world or event sequence. Evidence EXHAUSTION_*_RESULT.json, matching saves and logs. The final result streak includes inherited days; the separate observed interval is 7,300 days.

## C. Controlled actual-game saturated waste repositories
Another synthetic copy of day 103100 started with repository used volume equal to physical capacity in all eight regions. Existing waste inventories preserved. The initial v0.6 planner paid for eight secure repository retrofits, retaining old deposited mass. Ten further years (3,650 actual daily ticks) completed: minimum food/water/power 100% each, worst global waste pressure 9.1582% (below 10% threshold), final waste pressure 2.7821%, final population 8.677B, no invariant flags. This tests the specific saturation problem but does not prove all disposal/chemical issues solved for 1,000 years. Evidence WASTE_EXHAUSTION_RESULT.json/.save.json/.log and EXHAUSTION_TEST_SATURATED.save.json.

## D. Other QA
- Existing simulation test and utility network test: 0 failures.
- All 12 scenario startup tests and old save migration: 0 failures.
- New v0.6 feature QA: research time/funding, paid material-consuming refit, retained operational reactor during construction, mass conservation of tailings recipe, finite containment, persistence and legacy save migration — 0 failures.
- New world 365-day actual autoplay: 232 buildings, 4.814 million people, 100% food/water, 98.823% power. No ledger/stock invariant flags; early-city power still has a shortfall to address.
- Headless source and portable PCK UI smoke on Godot 4.8 Linux, populated eight maps and pinch/zoom handlers; all 246 GLB files validated binary structure and nonempty mesh data. Offline Blender illustrations show original geometry, not in-game screenshots.
- No signed native macOS or Windows executable; desktop export scripts require matching Godot templates. Graphics remain stylized. Full engineering, thermal reservoir, groundwater geology, industrial chemical mass closure, private economic and epidemiological calibration are not yet demonstrated. Deep geothermal coefficients and mineral-recovery rates are gameplay scenario assumptions, not validated universal operating yields or designs.
- Prior v0.5 C++ screens in docs are historical and not the source of the v0.6 detailed results.
