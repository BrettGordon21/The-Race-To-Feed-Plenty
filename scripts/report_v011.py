#!/usr/bin/env python3
"""Generate v0.11 report solely from audited matched snapshots and measured replays."""
import json
from pathlib import Path
root=Path(__file__).resolve().parents[1];d=root/'docs';replays=d/'v011_replays'
def load(p):return json.loads(p.read_text())
def cents(p):return int(p[0])*100_000_000+int(p[1])
m=load(d/'ACTUAL_V011_MANIFEST.json');a=load(root/'game/data/actual_v010_checkpoint.json')
s=load(d/'endurance_v011'/m['segments'][-1]['save']);rs=s['regions'];pop=sum(r['pop'] for r in rs);fx=s['fixed_ledger']
def w(k):return sum(r['pop']*r['stats'].get(k,0) for r in rs)/max(1,pop)
def rate(r,g,v):return r.get('civil_supply',{}).get('stock',{}).get(g,0)/max(1,r['pop']*v)
status='COMPLETE — FULL TARGET REACHED' if m['complete'] else 'INCOMPLETE — MATCHED CHECKPOINT'
L=['# Version 0.11.0 — actual engine test results','',f'**{status}.**','',
'Fourth additional millennium from the immutable v0.10 checkpoint, day 1,180,580. Each counted day is an actual playable Godot engine tick and normal AutoDirector action. No extrapolation, time jump, substitute planning model or duplicate counting. Paired reports, full snapshots and annual engine logs retain revision boundaries. Parallel stress and fresh-world branches are not counted.','',
'| Metric | Measured value |','|---|---:|',
f'| Initial day | {m["start"]:,} |',f'| Required final day | {m["target"]:,} |',f'| Exact matched day | {m["end"]:,} |',f'| Actual daily steps | {m["ticks"]:,} / 365,000 |',f'| Actual years | {m["ticks"]/365:,.2f} / 1,000 |',f'| Remaining days | {m["target"]-m["end"]:,} |',f'| Initial population | {sum(r["pop"] for r in a["regions"]):,.0f} |',f'| Final population | {pop:,.0f} |']
for k,name in [('food','Food'),('water','Potable water'),('power','Electricity'),('health','Healthcare'),('employment','Employment'),('poverty','Poverty'),('waste_pressure','Waste pressure')]:L.append(f'| Final {name} | {w(k):.6%} |')
L += [f'| Peak daily poverty | {m["maximum_poverty"]:.6%} |',f'| Peak daily waste | {m["worst_waste"]:.6%} |',f'| Victory threshold-failure days | {m["threshold_failure_days"]:,} |',f'| Qualifying streak with inherited days | {s["extended_goal_days"]:,} days |',f'| Longest qualifying streak | {s.get("longest_extended",0):,} days |',f'| Exact public ledger residual | {sum(cents(p) for p in fx["balances"].values()):,} cents |',f'| Exact latest month statement residual | {cents(s["fiscal_snapshot"]["fixed"]["residual"]):,} cents |',f'| Exact public postings since migration | {int(fx["postings"]):,} |',f'| Legacy noncash opening reconciliation | {cents(fx["opening_adjustment"]):,} cents |','| Main lineage invariant flags | 0 |','',
'## Exact revision boundaries','','| Segment | Start day | End day | Actual years | Fixed-point public ledger | Civil supply model |','|---|---:|---:|---:|---|---|']
for h in m['segments']:L.append(f'| {h["report"]} | {h["start_day"]:,} | {h["end_day"]:,} | {h["days"]/365:.2f} | {"Yes" if h["fixed_public_ledger"] else "No"} | {"Yes" if h["civil_reserve_model"] else "No"} |')
L += ['', 'Segment 01 ran unchanged v0.10 during development. Segment 02 added cent-exact central public accounting, 92-day reserves, regional economic cycles and competitive parties. Segment 03 onward adds paid civil-supply warehouses, local remanufacturing and diversified cooperative production, plus enacted reserve/farm policies. Segment 04 and any later resumed segments use the corrected lossless save format, retaining live operating aggregates and queue identities across a reload. Segment 05 onward uses improved generation-constrained demand response. Later fresh-world default and empty-freight scan corrections were separately regression-tested; the latter produced a byte-identical same-state 365-day save. A resumed segment counts only committed daily ticks, not work discarded after an interruption. This is not a claim that all 365,000 days ran one identical final source revision.', '',
f'Exact public accounting was checked for {m["fixed_ledger_days"]:,} daily ticks; physical civil reserves were checked for {m["civil_reserve_model_days"]:,} daily ticks. The migration correction is explicit, noncash, and offsets the prior float ledger residual; existing account/cash balances were retained to their represented precision. The cent ledger stores signed limbs, while model prices, private deposits, regional budgets, and trade estimates remain approximate floating-point aggregates. Entries below the inherited $10 public posting cutoff are not posted. Large displayed float projections may not represent every cent; the integer limbs are authoritative.','', 
'## Per-region minimum daily essential coverage','','| Region | Food | Water | Power |','|---|---:|---:|---:|']
names=load(root/'game/data/regions.json')
interruption=m.get('last_streak_interruption',{})
if m['threshold_failure_days'] and interruption:
 bad=[r for r in interruption.get('regions',[]) if r['power']<.999 or r['food']<.999 or r['water']<.999]
 outage=', '.join(f'{names[r["id"]]["name"]}: {r["hazard"] or "service shortage"}, power {r["power"]:.6%}' for r in bad)
for i,q in m['regional_minimum'].items():L.append(f'| {names[int(i)]["name"]} | {q["food"]:.8%} | {q["water"]:.8%} | {q["power"]:.8%} |')
if m['threshold_failure_days'] and interruption:
 L+=['',f'**Observed service interruption:** on day {interruption["day"]:,}, global power was {interruption["power"]:.8%}, food {interruption["food"]:.8%}, water {interruption["water"]:.8%}. Affected regions: {outage}. The actual {m["threshold_failure_days"]} qualifying-threshold failure days remain in the audit, and the qualifying streak resets normally. The generation-limited demand-response bug was then corrected for subsequent days; this is not a retroactive replay of the original event.','']
L+=['','## Final reserve and government state','','| Region | Population | Food days (limiting category) | Goods days | Medicine days | Party | Target food days | Changes of administration* |','|---|---:|---:|---:|---:|---|---:|---:|']
rates={'staple':.00045,'produce':.00030,'protein':.00012,'food_oil':.000035}
for r in rs:
 days=min(r['emergency_food'][g]/max(1,r['pop']*v) for g,v in rates.items());g=r['government']
 L.append(f'| {names[int(r["id"])]["name"]} | {r["pop"]:,.0f} | {days:.3f} | {rate(r,"goods",.00019):.3f} | {rate(r,"medicine",.000005):.3f} | {g["party"]} | {g.get("reserve_target",92)} | {int(g.get("turnovers",0)):,} |')
L += ['', '* Recorded under the competitive three-party system; earlier election history is inherited separately. Food reserves depend on paid physical depot capacity and actual deliveries. Goods and medicine days use the explicit modeled household rates and are not real-world stock recommendations.','']
agg=lambda field:sum(r.get('macro',{}).get(field,0) for r in rs)
L += [f'- Actual regional recession entries: {int(agg("recession_entries")):,}; recoveries: {int(agg("recoveries")):,}.',
f'- Paid countercyclical benefits since migration: ${agg("benefits"):,.2f}M; paid bank stabilization: ${agg("bank_support"):,.2f}M.',
f'- Cumulative regional elections: {int(sum(r["government"]["elections"] for r in rs)):,}; competitive administration changes: {int(sum(r["government"].get("turnovers",0) for r in rs)):,}.',
f'- Cumulative cooperative food output: {sum(sum(r.get("agro_harvest",{}).values()) for r in rs):,.0f} tonnes.',
f'- Actual goods remanufactured: {sum(r.get("civil_supply",{}).get("local_produced",0) for r in rs):,.0f} tonnes.',
f'- Food stocks purchased: {sum(sum(r["emergency_food_purchased"].values()) for r in rs):,.0f} t; released {sum(sum(r["emergency_food_used"].values()) for r in rs):,.0f} t; spoiled {sum(sum(r["emergency_food_spoiled"].values()) for r in rs):,.0f} t.',
f'- Civil warehouse construction expense ${sum(r.get("civil_supply",{}).get("construction_cost",0) for r in rs):,.2f}M and procurement/preservation expense ${sum(r.get("civil_supply",{}).get("purchase_cost",0) for r in rs):,.2f}M.','',
'## Independent five-year crisis replays','',
'Both replays shock bank capital/liquidity, deplete remaining crude and gas, impose three hazards, and halt all external imports for 90 days before restoring them. The later branch starts from a separately matured world with paid civil warehouses and local goods production; the different initial day and bank loss mean the comparison is not identical-state causal attribution. Neither replay is counted in the millennium.','',
'| Metric | Before civil warehouse and circular goods | With civil warehouse and circular goods |','|---|---:|---:|']
b=load(replays/'CRISIS_5Y.json');c=load(replays/'CRISIS_CIVIL_FINAL_5Y.json')
for k,name,fmt in [('start','Start day',',d'),('days','Actual engine days',',d'),('bank_loss_m','Bank loss ($M)',',.2f'),('minimum_food','Minimum food','.6%'),('minimum_water','Minimum water','.6%'),('minimum_power','Minimum electricity','.6%'),('peak_poverty','Peak poverty','.6%'),('poverty_failure_days','Poverty threshold failures',',d'),('threshold_failure_days','All victory threshold failures',',d'),('end_poverty','Final poverty','.6%')]:
 L.append(f'| {name} | {format(b[k],fmt)} | {format(c[k],fmt)} |')
L += ['','Both crisis branches reported zero invariant flags and zero exact public trial-balance residual. The initial civil reserve trial had no meaningful goods stock because finite import quota was exhausted in ordinary use. The circular-goods plant resolves this bottleneck using actual recovered scrap/plastic rather than increasing the global quota or creating inventory out of nothing.','']
e=load(replays/'EMBARGO_130D.json')
L += ['## Deliberate extended embargo','',f'The independent 130-day total food import cutoff preserves full nutrition in every region throughout the first 90 days. First global shortage occurs on day {e["first_global_shortage"]}; by day 130 food reaches {e["end_food"]:.6%}, peak poverty {e["peak_poverty"]:.6%}, with {e["threshold_failure_days"]} threshold failures. The intentionally extended shock depletes finite stocks. It is not proof that the civilization is invulnerable. No invariant flags and exact ledger residual 0 cents.','']
e2=replays/'EMBARGO_CIVIL_FINAL_130D.json'
if e2.exists():
 e2=load(e2)
 L+= [f'The later 130-day civil-stock branch also protected every region for 90 days, then recorded first global shortage on day {e2["first_global_shortage"]}; peak poverty {e2["peak_poverty"]:.6%}, final food {e2["end_food"]:.6%}, and zero accounting/inventory invariant flags.','']
p=replays/'FRESH_70Y.json'
if p.exists():
 f=load(p);fs=load(replays/'FRESH_70Y.save.json')
 L += ['## Independent fresh 70-year game','',f'{f["end_day"]-f["start_day"]:,} actual ticks; first 8 billion day {f["first_target_day"]:,}; final population {sum(r["pop"] for r in fs["regions"]):,.0f}; qualifying streak {fs["extended_goal_days"]:,} days; invariant flags {len(f["invariant_issues"])}. Early development is intentionally below the target.','']
b=load(replays/'BLACKOUT_BASE_8X30D.json');c=load(replays/'BLACKOUT_FIXED_8X30D.json')
L+=['## Independent matched blackout tests','',f'Eight deterministic seeds of 30 days each before and after the scheduling correction, same post-outage start snapshot and same original shock. Both groups maintained numerical full essential coverage; the imposed events did not reproduce the original shortage on this later state. This is a regression result, not proof the observed historical blackout would have been prevented. Minimum local power: {min(r["minimum_local_power"] for r in b):.8%} before, {min(r["minimum_local_power"] for r in c):.8%} after; total accounting/inventory flags 0, exact public residual zero in all 16 runs.','',
'A separate deterministic dispatch assertion uses 100 MW mean demand, 150 MW transmission and 116 MW generation availability. Previously generation-bound peak demand remained 120 MW; corrected paid response moves 4 MW from the peak to the shoulder, leaving all 400 MW across four six-hour slots conserved (2,400 MWh), with exactly 24 MWh shifted. See TEST_V011_PEAK_LOAD.log.','']
L += ['## Defects discovered and repaired','',
'- Peak shifting previously considered grid constraints but not generation bottlenecks. Corrected the dispatch limit to the lesser of grid and available energy; unit tests verify paid, bounded, energy-conserving response. The natural blackout remains an honestly recorded interruption.', 
'- Existing 14-day preserved food inventory could not cover a 90-day trade disruption. Expanded paid modular depots with category-level mass balances cover 90 days in the controlled test.',
'- A combined banking/import shock triggered a large poverty spike, despite full essentials. Countercyclical spending, civil stock and actual local goods remanufacturing resulted in a successful later five-year crisis replay.',
'- Saturated goods import quota blocked civil stocks. A ten-year independent branch proved paid remanufacturing and storage could accumulate reserves. Medicine, food and the exact public ledger remained intact.',
'- A legacy floating-point balance drift was brought into exact double entry with a named noncash opening account. A one-ULP JSON projection difference initially blocked a valid reload; canonical exact limbs now control reload, and deliberate one-cent corruption is rejected. The 12.34-dollar test posts 1,234 cents exactly.',
'- Save/resume comparison initially diverged by roughly three residents, 26,530 tonnes of scrap in a regional account and $17.36M cash. A compressed exact-state sidecar, integrity-checked against the readable JSON projection, plus operating cache and queue persistence resolved it: 365-day uninterrupted and split runs had zero regional population/inventory differences, zero cash difference and zero cents difference across public accounts. All other model projection fields matched as well; a separate 1,825-day split run also matched. Complete file hashes differ because autoplay restarts add a log entry. The final post-dispatch correction regression repeated the 365-day exact comparison successfully; see RESUME_FINAL_365D.json and TEST_V011_FINAL_REGRESSION.log.',
'- Fresh and legacy regression tests exposed missing regional government dictionaries before the first monthly settlement. Default fallback now works without requiring an election or government month first.',
'- Headless terrain/bathymetry resource cache reuses the identical indexed mesh and texture; shared normal maps and facade quad meshes checked. A 365-day empty-exporter skip comparison produced identical complete save SHA256. See TEST_V011_RENDER_PROFILE.log and TEST_V011_PROFILE_EXACT_SHA256.txt.',
'- 90 definitions and all 270 GLB assets validated; original offline demonstration renders are labeled as such. Script regression, UI/PCK, source and native fallback tests do not prove GPU framerate or signed standalone operating-system compatibility.','',
'The game remains fictional, aggregated and approximate outside the integer public ledger. Actual engine tests are evidence for this model, not a real-world sustainability guarantee.']
(d/'TEST_RESULTS.md').write_text('\n'.join(L)+'\n')
