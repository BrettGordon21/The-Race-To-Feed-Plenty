# v0.15.0 development preview

## What the 10,000 years establish

Godot 4.8 ran two 1,000-year worlds and sixteen 500-year worlds at 365 daily steps per year on Standard difficulty. Seventeen worlds began at day 2,640,580 from the same v0.14 save. The new civilization began on day zero. This is one run per condition under Balanced autoplay. These runs test specific scenarios and do not estimate failure probabilities.

All 3,650,000 daily steps completed. Each of the 10,000 annual records had an empty invariant flag list. The independent archive check validated final saves, reports, exact public balances, nonnegative inventories within tolerance and annual log continuity. Python and Rust reconciled population changes to within one modeled resident in each run. The game itself used Godot for these trials. The optional Rust check ran separately.

See [world totals](endurance_v015/verification.txt), [machine-readable results and hashes](endurance_v015/matrix.json) and [continuation audit](ACTUAL_V015_AUDIT.txt). To rebuild the interactive comparison and verify the archive from the repository root, run

```bash
python3 scripts/audit_matrix_v015.py
python3 scripts/audit_v012.py --v015 --require-complete
python3 scripts/report_v015.py FeedWorld-results.html
```

## Gameplay results

Eleven worlds satisfied the extended objective every day. That objective requires at least eight billion residents, food, water and power coverage of at least 99.9% each, poverty below 3% and waste pressure below 10%. Higher population targets do not change the victory test.

| World with missed days | Days missed | Finding |
|---|---:|---|
| New civilization | 15,492 | First reached eight billion on day 15,493. Every region began at zero power coverage. |
| Food embargo | 6,550 | Coverage fell to 8.6%. Population bottomed at 5.64 billion and recovered to 8.08 billion. |
| Full trade embargo | 173,289 | The same final population masks severe, recurring shortages. |
| Reserve policy | 1,839 | A 180-day target depends on stock and storage. Imports remained available. |
| Depression | 182,390 | Poverty exceeded the limit on day 111 despite full food and power coverage. |
| 12-billion target | 64,489 | Population reached its target. Waste pressure peaked at 100%. |
| 15-billion target | 22,698 | The population peaked at 12.55 billion. All eight regions had reached the density upgrade limit by year 100. |

The water trial ended with zero surface reserves and about 9 billion groundwater units, down from 49.8 billion. Delivery coverage stayed at 100%. Permanent containment sealed 14.83 billion tonnes and left 2.95 billion waiting. The eight new manufactured-goods routes each dispatched 45.625 million tonnes. Shipment counts represent logistics operations, independent of rendered cars and trucks.

The first balancing priorities are industrial inputs under full embargo, poverty recovery during prolonged credit shocks, earlier water depletion warnings and additional housing and waste capacity at the highest targets. Avoid changing those rules without rerunning affected tests.

## Implementation and limits

1. Hunger persists and affects health, births, work and migration. Population accounting tracks births, deaths, displacement and arrivals.
2. Separate modules handle food security, trials, roads, district reports and model loading. Planning displays timing measurements. Rust provides an optional population cross-check.
3. Autoplay funds farms, research, isolation and freight. Blocked choices remain visible.
4. Agricultural concessions add productive capacity outside the current parcel grid. Existing land preparation and density tools remain. There is no larger interactive city grid or full zoning rewrite.
5. Farms require capital, labor, water, power and time. Reserve targets and border policy are adjustable.
6. High detail uses 187 original modular building variants and 40 vehicle variants. These share components and finishes. The Blender illustration uses an example layout and offline lighting.
7. Nine road profiles support new construction and paid rebuilds. Lanes, speed, markings, signals and capacity vary. Traffic remains representative. Roads use grid-aligned routes, without grade-separated interchanges or a per-vehicle traffic economy.
8. Residents presents demographic cohorts, travel and access metrics. Individual households do not have persistent biographies.
9. Twelve branches offer ten projects each. Projects in a branch share a scaling effect. Existing election and fiscal systems interact with the new stress conditions.
10. Environmental reporting, water scarcity, heat, drought and containment scenarios exercise the existing environment model.
11. New F8 reports, vehicle following, motorway sound and 14 additional campaigns bring the catalog to 40. The campaign catalog and controls were tested, but every campaign has not been played to victory.
12. The regression suite logged 829 passing checks and the Rust suite passed 19 tests. The exported pack loaded all eight regions at day 3,005,580 in headless Godot on Linux. Native Mac performance, physical trackpad behavior and audio quality still require hardware testing. The Mac preview requires standard Godot 4.8.
