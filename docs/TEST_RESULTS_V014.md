# Living Civilization • v0.14.0 development preview

## What changed in the long run

The Balanced director continued the [previous release](TEST_RESULTS_V013.md) for another 365,000 daily ticks, from day 2,275,580 to 2,640,580. The [independent audit](ACTUAL_V014_AUDIT.txt) matched the immutable starting save, day counts, final state, operating cache, annual observations and cent ledger. The world grew from 9.491 billion to 10.857 billion residents. Food, drinking water and electrical service stayed at 100% across all eight regions, peak modeled poverty was 2.0381%, and peak daily waste pressure was 3.5564%.

The engine recorded 7,962.13 seconds for the continuation while other worlds ran concurrently. This exceeded the 90-minute performance target. This measurement includes background contention and does not measure Mac graphics.

## All 4,000 years

The [matrix audit](../scripts/audit_matrix_v014.py) verified 1,460,000 daily steps, 4,000 year-end records and all ten final saves. No simulation invariant errors were recorded. Seven worlds met every target every day. The founding world qualified after reaching eight billion residents. The two worlds with import restrictions suffered persistent food shortages.

| World | Years | Final population | Min food | Min water | Min power | Nonqualifying days |
|---|---:|---:|---:|---:|---:|---:|
| Continuation | 1000 | 10,856,897,487 | 100.00% | 100.00% | 100.00% | 0 |
| Founding | 1000 | 10,631,558,404 | 100.00% | 100.00% | 0.00% | 15,038 |
| Food supply at 10% | 250 | 8,079,515,887 | 23.10% | 100.00% | 100.00% | 91,144 |
| Renewable electricity | 250 | 10,008,171,161 | 100.00% | 100.00% | 100.00% | 0 |
| Water scarcity | 250 | 10,008,171,161 | 100.00% | 100.00% | 100.00% | 0 |
| Extra disasters | 250 | 9,769,169,698 | 100.00% | 100.00% | 100.00% | 0 |
| Credit squeeze | 250 | 10,008,171,161 | 100.00% | 100.00% | 100.00% | 0 |
| 10B admission target | 250 | 10,593,709,248 | 100.00% | 100.00% | 100.00% | 0 |
| Permanent storage | 250 | 10,008,171,161 | 100.00% | 100.00% | 100.00% | 0 |
| All market supply at 10% | 250 | 8,079,448,739 | 22.75% | 100.00% | 100.00% | 91,144 |

The water test cut recharge by 95% and withdrawal requests by 75%. It ended with zero surface freshwater and 9 billion aquifer units. The renewable electricity run ended with 31.57 billion surface and 49.8 billion aquifer units. Identical service coverage hid substantial differences in reserves. The dedicated containment policy permanently isolated 910.56 million tonnes and left 13.54 billion tonnes in interim storage. The hazard run logged 5,963 new hazards. The credit squeeze capped private credit at 0.5 at day start. The growth run used 10 billion as an admissions target while retaining the eight-billion victory rule.

## Construction findings

The preceding millennium recorded 135,079 blocked decisions, zero new sites and zero upgrade orders. A diagnostic replay of one year attributed all 129 blocks in that replay to lack of a suitable parcel. The historical report lacks detailed causes for the full millennium.

The updated director built 28 sites and issued 2,715 upgrades. All eight regions reinforced their foundations three times. Harbor Crown and Ironback Range each added 12 parcels, and Gateway Coast added one. Of 104,427 blocked planning decisions, 104,382 involved finding no suitable parcel. These are repeated planning decisions and can refer to the same unmet need. The biggest groups were material recovery in Renewal District (19,519), commercial services in Verdant Basin (16,006) and water interconnectors in Foundry Delta and Sunward Plateau (28,177 combined). Redevelopment and alternative site planning remain priorities.

## Reproduction and interpretation

The ten simulations used the same numerical code and runner from commit f2f5621 with Godot 4.8. The interface, audit and documentation continued to change while the simulations ran. The preliminary diagnostic runs are excluded. Every run used Standard difficulty and elections. The founding world started with eight empty settlements. The other nine began from the same v0.13 save. These are ten trajectories with a common management strategy. The trials do not establish reliability for every seed, policy, input device or interactive feature.

Use Python 3 with assertions enabled from the repository root.

```sh
python3 scripts/audit_matrix_v014.py
python3 scripts/audit_v012.py --v014 --require-complete
python3 scripts/report_v014.py /tmp/FeedWorld-v014.html
```

The [manifest](endurance_v014/matrix.json) includes the engine revision, final values and raw hashes. Nine secondary saves, reports and logs are gzip compressed. The [continuation save](../game/data/actual_v014_checkpoint.json) loads directly from the game menu. An annual chart point is a year-end observation. The minima and nonqualifying-day counts use daily information. A missed goal is distinct from an internal simulation error. For example the founding world required 15,039 days to reach the population target.

## What remains outside the preview

This version uses modular frontage geometry, staged construction and existing building models. It does not contain 187 individually modeled new buildings. The transport systems still use representative actors, existing network types and abstract interregional travel. Curved highways, tunnels, fully selectable shipment vehicles and new passenger modes remain future work. The daily diet remains a four-group model with estimated nutrition. Individual crop markets, a full citizen lifecycle, expanded electoral campaigning, additional financing instruments, and the full engine refactor remain incomplete. Native Mac hardware performance, trackpad feel, signed distribution and listening tests require separate verification.
