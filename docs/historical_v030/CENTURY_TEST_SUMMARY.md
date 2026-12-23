# Century stress-test report — v0.3.0

**Final release candidate: demand-based dispatch and diversified renewable power.** Simulated 36,500 consecutive days from eight undeveloped regions, 40,000 pioneer residents and the scenario's starting capital and stocks. All construction, imports, expansions and repairs used the game APIs; disasters remained enabled. No years were extrapolated.

| Measure | Actual result |
|---|---:|
| Simulated days | 36,500 |
| Initial population / sites | 40,000 / 0 |
| Final population | 8,184,156,469 |
| Peak population | 8,184,877,138 |
| First 8B day | 9,229 (year 25.28) |
| Final food coverage | 100.00% |
| Final water coverage | 100.00% |
| Final power coverage | 100.00% |
| Final modeled poverty | 1.20% |
| Final construction sites | 2,142 |
| In-place expansion orders | 1,325 |
| Repair orders | 111,814 |
| Blocked development decisions | 16,653 |
| Building types exercised | 69/69 |
| Accounting / negative stock invariant flags | 0 |
| Longest uninterrupted days satisfying the victory thresholds | 4,659 |

The separate victory criterion requires 36,500 consecutive days at 8B or above, at least 99.9% food/water/power and less than 3% poverty. A 100-year test starting from 40,000 people does not automatically prove a 100-year sustained victory. The longest sustained period is measured from daily checks rather than inferred from the checkpoints.

## Sampled population and essential services

| Day | Population | Food | Water | Power |
|---:|---:|---:|---:|---:|
| 0 | 40,000 | 100.00% | 0.00% | 0.00% |
| 3,660 | 622,873,235 | 100.00% | 100.00% | 100.00% |
| 7,290 | 4,627,064,042 | 100.00% | 100.00% | 100.00% |
| 9,120 | 7,795,215,083 | 100.00% | 100.00% | 100.00% |
| 10,950 | 8,011,762,672 | 100.00% | 100.00% | 100.00% |
| 14,610 | 8,042,807,545 | 100.00% | 100.00% | 100.00% |
| 18,240 | 8,063,665,423 | 100.00% | 100.00% | 100.00% |
| 21,900 | 8,092,101,884 | 100.00% | 100.00% | 100.00% |
| 25,560 | 8,116,510,314 | 100.00% | 100.00% | 100.00% |
| 29,190 | 8,147,098,526 | 100.00% | 100.00% | 100.00% |
| 32,850 | 8,166,872,827 | 100.00% | 100.00% | 100.00% |
| 36,500 | 8,184,156,469 | 100.00% | 100.00% | 100.00% |

## Region results at day 36,500

| Region | Population | Water | Power | Food | Sites |
|---|---:|---:|---:|---:|---:|
| Harbor Crown | 830,211,081 | 100.00% | 100.00% | 100.00% | 237 |
| Verdant Basin | 764,605,860 | 100.00% | 100.00% | 100.00% | 213 |
| Northern Timber | 1,063,484,844 | 100.00% | 100.00% | 100.00% | 278 |
| Ironback Range | 707,715,700 | 100.00% | 100.00% | 100.00% | 191 |
| Foundry Delta | 1,587,373,852 | 100.00% | 100.00% | 100.00% | 380 |
| Sunward Plateau | 1,490,909,899 | 100.00% | 100.00% | 100.00% | 370 |
| Gateway Coast | 752,359,733 | 100.00% | 100.00% | 100.00% | 220 |
| Renewal District | 987,495,500 | 100.00% | 100.00% | 100.00% | 253 |

## After the first 8B crossing: monthly sample statistics

- Food: lowest sampled day 100.00%, average of sampled days 100.00%.
- Water: lowest sampled day 98.06%, average of sampled days 100.00%.
- Power: lowest sampled day 100.00%, average of sampled days 100.00%.

## External resource limits

Selected modeled overseas extraction reservoirs still available at test end (tonnes). These are scenario assumptions, not verified global deposits. Finished goods are not fully traced to their overseas extraction inputs.

| Commodity | Imported mass over run | Remaining modeled reserve |
|---|---:|---:|
| aggregate | 0 | 8,000,000,000,000 |
| coal | 0 | 800,000,000,000 |
| copper ore | 0 | 30,000,000,000 |
| crude | 0 | 220,000,000,000 |
| gas | 126,696,718 | 164,873,303,282 |
| iron ore | 0 | 200,000,000,000 |
| limestone | 0 | 2,000,000,000,000 |
| lithium | 0 | 300,000,000 |
| phosphate | 0 | 65,000,000,000 |
| rare earth | 0 | 200,000,000 |
| sand | 76,359,586 | 999,923,640,414 |
| uranium | 69,648,998 | 20,351,002 |

## Comparison of development passes

| Pass | Completed years | Population at final logged year | Food | Water | Power |
|---|---:|---:|---:|---:|---:|
| 01 initial interconnectors | 100 | 1,400,881,546 | 100.00% | 11.32% | 2.54% |
| 02 staged expansions | 100 | 1,693,821,243 | 100.00% | 13.92% | 2.16% |
| 03 large complexes | 100 | 1,980,517,347 | 100.00% | 13.98% | 2.10% |
| 04 demand dispatch | 100 | 5,238,869,889 | 100.00% | 34.88% | 16.21% |
| 05 release renewable | 100 | 8,184,156,469 | 100.00% | 100.00% | 100.00% |

## Iterations and unresolved assumptions

Earlier runs uncovered freshwater depletion, coastal land congestion, grid fuel rationing and infrastructure expansion bottlenecks. They are not equivalent to the release model; logs and any completed reports are in iteration_logs. The release candidate adds reuse, interconnection, protected material orders, larger paid infrastructure complexes, staged upgrades, demand-based fuel dispatch and expanding recovery capacity.

The model remains aggregate and fictional, with unverified overseas capacity/prices, no detailed vehicle routing or hydraulic/structural engineering, incomplete waste-disposal/ecological modeling, and floating-point public accounts rather than real statutory accounting. Mac/Windows execution and the optional Rust executable were not tested here.
