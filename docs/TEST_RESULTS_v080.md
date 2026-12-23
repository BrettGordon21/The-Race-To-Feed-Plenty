# Version 0.8.0 — actual engine test results

**COMPLETE — FULL TARGET REACHED.**

## Continuous endurance lineage

The requested additional 1,000-year test began from the prior mature/victory civilization at simulation day 85,580. It advances the real Godot playable simulation once for every day, using the ordinary AutoDirector decisions, purchases, construction, upkeep, hazards, mortality and resource consumption. It is not the separate simplified planning model. Earlier numbered segments were created on prior release revisions. New revisions were introduced only at matching report/save boundaries; the earlier data were not rewritten to erase observed failures.

| Metric | Actual result |
|---|---:|
| Starting day | 85,580 |
| Required final day | 450,580 |
| Matched final day | 450,580 |
| Additional daily ticks | 365,000 / 365,000 |
| Additional simulation years | 1,000.00 / 1,000 |
| Remaining days | 0 |
| Final modeled population | 8,167,915,746 |
| Final food coverage | 100.0000% |
| Final potable water coverage | 100.0000% |
| Final power coverage | 100.0000% |
| Final modeled poverty | 1.9158% |
| Final modeled waste pressure | 2.9120% |
| Peak modeled waste pressure across all segments | 4.6203% |
| Current continuous low-waste qualifying days | 123,117 (337.31 years) |
| Longest low-waste qualifying days, including inherited prior streak | 187,539 (513.81 years) |
| Reported invariant issues | 0 across 23 matched segments |

Global minimum modeled essential coverage after reaching the population target: food 98.2686%, water 100.0000%, power 99.9754%.

### Observed exceptions and corrections

The enhanced daily reports monitored all eight regions across 167,170 days; older reports cover the remaining 197,830 days but do not contain comparable region-level daily extrema. The enhanced reports record 39 global threshold-failure days. The historical lineage is not a claim of perfect uninterrupted service or zero poverty for all 1,000 years.

- Industrial water was previously removed twice for some production recipes. Targeted tests reconcile potable and industrial withdrawals, explicit recipe water, pharmaceutical output and sewage returns. Climate progression is also applied regionally rather than shadowed.
- Local Northern Timber power coverage reached approximately 99.837668% during a recorded blackout. The precise replay pays for a bounded intraday shift and reaches 100% local coverage while retaining the same requested total energy. This historical minimum remains visible.
- Temporary modeled poverty exceeded 3%. Paid targeted household assistance now debits the public treasury and credits private household deposits and bank reserves. The global 3% requirement was not changed; older failures were retained.
- Medical/education coverage previously could ignore actual medicine and water input shortages. Dedicated controlled tests and a separate 10-year replay verify the correction.
- New age-specific mortality and fertility, cohort accounting and signed admission headroom correct the previous behavior where natural losses could trigger replacement immigration despite exceeding the population target. These changes are applied at an explicit matched segment boundary.
- All reports are saved with matching full game snapshots. The strict audit verifies chronology, stocks, public and private accounting, cohort conservation where recorded and the final target; the manifest contains SHA-256 hashes for every pair. It does not assert that simulated assumptions are real-world predictions.

### Region-level minimum daily services where monitored

| Region | Food | Water | Power |
|---|---:|---:|---:|
| 0 | 100.0000% | 100.0000% | 100.0000% |
| 1 | 100.0000% | 100.0000% | 100.0000% |
| 2 | 100.0000% | 100.0000% | 99.8377% |
| 3 | 100.0000% | 100.0000% | 100.0000% |
| 4 | 100.0000% | 100.0000% | 100.0000% |
| 5 | 100.0000% | 100.0000% | 100.0000% |
| 6 | 100.0000% | 100.0000% | 100.0000% |
| 7 | 100.0000% | 100.0000% | 100.0000% |

## Governance and demographic model

Final age cohorts: 1,899,961,893 children, 4,343,003,677 working-age residents, and 1,924,950,176 retirement-age residents. These are aggregate counts with continuous age transitions, not individual people.

Optional elections enabled for the new governance portion: 62 elections held, 62 mandates renewed, last modeled turnout 77.9187%.

Cumulative funded policies since tracking began (millions of illustrative model dollars): pensions 158,482,914; higher education 26,645,363; prevention 119,256,226. Graduations are modeled qualification events, not unique individuals over centuries.

## Other reproducible tests

- Full scripted regression suite (see TEST_V080_REGRESSION.log), including catalog/building construction, utility network, save/load, scenario launch, graphical UI smoke, 365-day fresh autoplay, demographic and policy tests.
- Two matched 365-day performance comparisons; the later comparison produced byte-identical full save snapshots (see TEST_V080_PROFILE_EXACT_SHA256.txt). Timing depends on hardware and workload.
- Controlled 10-year governance and health replays and calibrated demographic replay (saved reports and logs are not part of the main lineage).
- Original geometry export covers 86 types, with 258 GLB variants. Regional and street preview images are offline renders of actual game meshes, not photorealistic screenshots.
- Independent fresh final-model experiment: 25,550 actual daily ticks (70.00 years), first 8B at day 16,846 (if nonnegative), peak 8,266,894,316 residents, invariant issues 0. Early service shortages are expected from a new settlement. See FRESH_V080_FINAL_70Y.json and its corresponding save and log.

## Limits

This verifies exactly the modeled daily execution lineage, not a fresh thousand-year test wholly on the final version and not an engineering, economic, climate, demographic or public-health feasibility study. The game aggregates regional residents and infrastructure; representative trips are not billions of individually tracked people. The public budget and simplified private-bank balance sheets reconcile within their models but do not implement a full integrated national flow-of-funds model. Native Rust is an optional earlier audit tool, not a replacement for the full Godot simulator. The Mac/Windows launchers and portable PCK are supplied, but native signed operating-system executables are not included.

Use `python3 scripts/audit_1000.py --release-dir docs --require-complete` for the strict completed-target audit.
