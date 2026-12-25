# Recovery preview • v0.16.0

All 92 Godot runs completed 8,979,000 daily steps. The [launch plan](endurance_v016/plan.json) records the simulation revision. The [results](endurance_v016/summary.json) include individual SHA-256 hashes. Later preview work added roads, menus and checkpoints. The endurance runs do not exercise every player feature.

## Continuous civilization

One Balanced combined-shocks campaign ran from day 450,580 to 4,100,580 with no restart. It ended at 8.08 billion residents and missed the campaign objective. It failed the common thresholds on 920,660 days, including the final 916,810 consecutive days. Waste was the only failing threshold at the end. Its longest qualifying streak was 541,575 days.

## Test program

The 14,600 years comprise a 1,000-year continuation, 10,000 years repeating the earlier scenarios and 3,600 years of paired trials. The continuation from day 3,005,580 missed zero days. Across 36 pairs of 50-year trials, Balanced missed 35,573 days and Resilience missed 34,277. These totals describe the tested seeds and starting saves. They do not establish superiority in every scenario.

Daily reasons overlap. The population test uses eight billion even in high-growth trials. Technical verification checks annual flags, exact day coverage, final inventory tolerance and balanced ledger totals independently of victory.

| World | Years | Missed days | Population | Food | Water | Power | Poverty | Waste |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| eternal | 10,000 | 920,660 | 287 | 90 | 8 | 10 | 146,349 | 916,937 |
| lineage | 1,000 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| repeat_aging | 500 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| repeat_climate | 500 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| repeat_closed | 500 | 35,047 | 35,047 | 0 | 0 | 0 | 0 | 0 |
| repeat_combined | 500 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| repeat_containment | 500 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| repeat_continuation | 1,000 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| repeat_debt | 500 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| repeat_depression | 500 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| repeat_food_ban | 500 | 3,699 | 1,482 | 3,699 | 0 | 0 | 1,424 | 0 |
| repeat_fresh | 1,000 | 37,336 | 19,363 | 0 | 5 | 28,003 | 135 | 1,261 |
| repeat_growth12 | 500 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| repeat_growth15 | 500 | 121,571 | 0 | 0 | 0 | 6,922 | 0 | 118,541 |
| repeat_hazards | 500 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| repeat_independence | 500 | 1,833 | 1,206 | 1,829 | 0 | 0 | 1,335 | 0 |
| repeat_logistics | 500 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| repeat_renewable | 500 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| repeat_trade_ban | 500 | 171,833 | 1,500 | 3,706 | 0 | 0 | 1,421 | 169,100 |
| repeat_water | 500 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

## Remaining work

Prioritize waste recovery during embargo and late-game shocks, early power stability, closed borders and high-growth capacity. Repeat failing scenarios after tuning. The director uses retry and recovery rules. Independent departments, full private development, a 160×160 city, additional interchange families, individual passenger routing, full household lifecycles, 16 distinct research branches and a fully native simulation remain unfinished. The preview uses 20×20 expansion parcels, representative traffic, household samples and 12 paired research tracks. Campaign launch checks do not demonstrate human winnability. Physical Mac performance and trackpad behavior remain unverified.

## Reproduction

Use Godot 4.8 and Python 3 from the repository root. Choose an unused output path. The runner preserves existing incomplete jobs. The archive step rereads each log, report and final save against its verification hashes.

```bash
python3 scripts/endurance_v016.py dist/reproduction
python3 scripts/archive_v016.py dist/reproduction dist/reproduction.zip
```
