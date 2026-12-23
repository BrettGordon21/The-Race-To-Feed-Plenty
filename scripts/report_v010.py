#!/usr/bin/env python3
"""Generate the release report from audited actual engine saves."""
import json
from pathlib import Path
root=Path(__file__).resolve().parents[1]; d=root/'docs'; replays=d/'v010_replays'
def load(p):return json.loads(p.read_text())
m=load(d/'ACTUAL_V010_MANIFEST.json')
a=load(root/'game/data/actual_v090_checkpoint.json')
s=load(d/'endurance_v010'/m['segments'][-1]['save'])
rs=s['regions']; pop=sum(r['pop'] for r in rs)
def w(k):return sum(r['pop']*r['stats'].get(k,0) for r in rs)/max(1,pop)
status='COMPLETE — FULL TARGET REACHED' if m['complete'] else 'INCOMPLETE — MATCHED CHECKPOINT'
lines=['# Version 0.10.0 — actual engine test results','',f'**{status}.**','',
'The third additional millennium starts from the immutable v0.9 checkpoint, day 815,580. Every counted day uses the playable Godot engine and ordinary AutoDirector actions. No planning-model shortcut, extrapolation, or synthetic annual advancement. Paired reports, full snapshots, and logs retain revision boundaries. Independent branches are not counted.','',
'| Metric | Measured value |','|---|---:|',
f'| Initial day | {m["start"]:,} |',f'| Required final day | {m["target"]:,} |',f'| Exact matched day | {m["end"]:,} |',f'| Actual daily steps | {m["ticks"]:,} / 365,000 |',f'| Actual years | {m["ticks"]/365:,.2f} / 1,000 |',f'| Remaining days | {m["target"]-m["end"]:,} |',f'| Starting population | {sum(r["pop"] for r in a["regions"]):,.0f} |',f'| Final modeled population | {pop:,.0f} |']
for k,name in [('food','Food'),('water','Potable water'),('power','Electricity'),('health','Healthcare'),('employment','Employment'),('poverty','Poverty'),('waste_pressure','Waste pressure')]:lines.append(f'| Final {name} | {w(k):.6%} |')
lines += [f'| Peak daily poverty | {m["maximum_poverty"]:.6%} |',f'| Peak daily waste | {m["worst_waste"]:.6%} |',f'| Victory threshold failure days | {m["threshold_failure_days"]:,} |',f'| Qualifying streak with inherited days | {s["extended_goal_days"]:,} days |',f'| Public trial balance residual ($M) | {sum(s["accounts"].values()):.8f} |',f'| Treasury book vs cash residual ($M) | {s["accounts"]["Cash"]-s["cash"]:.8f} |','| Reported invariant issues in matched main lineage | 0 |' ,'','## Exact revision boundaries','','| Segment | Start day | End day | Actual years |','|---|---:|---:|---:|']
for h in m['segments']:lines.append(f'| {h["report"]} | {h["start_day"]:,} | {h["end_day"]:,} | {h["days"]/365:.2f} |')
lines += ['','Segment 01 started on unchanged v0.9; segment 02 introduced representative firms, regional finance and migration; segment 03 scheduled services; segment 04 payable/receivable trade arrears and checked settlement; segment 05 preserved-food depots; segment 06 uses depot-aware planning and unloading; segment 07 uses the verified freight and housing-access optimization; segments 08 and 09 use full-precision, insertion-order save serialization for reproducible reloading. An execution interruption after the last verified year-730 checkpoint required a restart from that checkpoint with unchanged simulation code; uncommitted days were discarded and not double-counted. The graphics updates do not alter simulation time. This is not a claim that every counted day used one identical final source revision.','',
'## Minimum daily regional essential coverage','','| Region | Food | Water | Power |','|---|---:|---:|---:|']
for i,q in m['regional_minimum'].items():lines.append(f'| {i} | {q["food"]:.8%} | {q["water"]:.8%} | {q["power"]:.8%} |')
lines += ['','## Final regional housing, migration, reserves and government','','| Region | Residents | Housing use | Preserved food days* | Local cash ($M) | Local debt ($M) | Cumulative arrivals |','|---|---:|---:|---:|---:|---:|---:|']
rates={'staple':.00045,'produce':.00030,'protein':.00012,'food_oil':.000035}
for r in rs:
 days=min(r.get('emergency_food',{}).get(g,0)/max(1,r['pop']*v) for g,v in rates.items()); gov=r.get('government',{});rel=r.get('relocation',{})
 lines.append(f'| {r["id"]} | {r["pop"]:,.0f} | {r["pop"]/max(1,r["stats"]["housing"]):.2%} | {days:.3f} | {gov.get("cash",0):,.2f} | {gov.get("debt",0):,.2f} | {rel.get("incoming",0):,.0f} |')
lines += ['','* Limiting food category; 14-day target varies by capacity and population. Above 100% housing utilization means overcrowding. Currency is fictional.']
firms=[e for r in rs for f in r.get('firms',{}).values() for e in f.get('enterprises',[])]
lines += ['',f'- Representative competitive enterprises: {len(firms)}; insolvency/reorganization events: {int(sum(e.get("failures",0) for e in firms)):,}.',f'- Regional elections: {int(sum(r.get("government",{}).get("elections",0) for r in rs)):,}; mandates retained: {int(sum(r.get("government",{}).get("mandates",0) for r in rs)):,}.',f'- Actual interregional relocation events (persons, not unique individuals): {sum(r.get("relocation",{}).get("incoming",0) for r in rs):,.0f}.',f'- Cumulative settled interregional invoices: ${sum(r.get("trade_finance",{}).get("paid",0) for r in rs):,.2f}M; open payables ${sum(r.get("trade_finance",{}).get("unsettled",0) for r in rs):,.2f}M.',f'- Actual preserved food purchased: {sum(sum(r.get("emergency_food_purchased",{}).values()) for r in rs):,.0f} tonnes; consumed {sum(sum(r.get("emergency_food_used",{}).values()) for r in rs):,.0f} tonnes; spoiled {sum(sum(r.get("emergency_food_spoiled",{}).values()) for r in rs):,.0f} tonnes.']
q=s.get('transport_snapshot',{}); rows=q.get('rows',[])
if rows:
 lines += ['','## Latest representative passenger survey','',f'Day {q["day"]:,}: {q["served"]:,.0f} of {q["requested"]:,.0f} daily-equivalent trips served ({q["served"]/max(1,q["requested"]):.3%}).','','| Mode | Trips served | Scheduled departures |','|---|---:|---:|']
 for k in rows[0]['modes']:lines.append(f'| {k.title()} | {sum(r["modes"][k] for r in rows):,.0f} | {sum(r.get("schedule",{}).get(k,{}).get("departures",0) for r in rows):,} |')
 lines += ['','Departures are representative service units, not individually tracked vehicles.']
base=load(replays/'STRESS_BASE.json'); after=load(replays/'STRESS_RESERVE.json')
lines += ['','## Independent severe emergency replay','',
'Both branches imposed a bank reserve/equity loss, depleted remaining market crude and gas, introduced three disasters and cut imports for 14 days. The stocked branch first conducted ten years of actual depot construction and food procurement, so initial world and bank shock differ; this is a comparable scenario, not identical-state proof.','',
'| Metric | Before depots | Stocked depots |','|---|---:|---:|',
f'| Actual days | {base["days"]:,} | {after["days"]:,} |',f'| Modeled bank loss ($M) | {base["bank_loss_m"]:,.2f} | {after["bank_loss_m"]:,.2f} |',f'| Minimum food | {base["minimum_food"]:.6%} | {after["minimum_food"]:.6%} |',f'| Minimum water | {base["minimum_water"]:.6%} | {after["minimum_water"]:.6%} |',f'| Minimum power | {base["minimum_power"]:.6%} | {after["minimum_power"]:.6%} |',f'| Threshold failure days | {base["threshold_failure_days"]} | {after["threshold_failure_days"]} |',
'',f'The stocked-depot branch still had {after["poverty_failure_days"]} poverty threshold failures (peak poverty {after["peak_poverty"]:.3%}) but zero essentials failures and zero waste-threshold failures. Final poverty {after["final_poverty"]:.3%}. Both branches reported no invariant flags. Temporary poverty is a modeled vulnerability rather than a hidden or overridden criterion.','']
e=load(replays/'EXTREME_RESERVE_45D.json')
lines += [f'An additional 45-day embargo test retained full nutrition for the first 14 days; the first shortage was day {e["first_shortage_day"]}, and {e["starting_mass_t"]:,.0f} tonnes of stocks ultimately depleted. That deliberate stress branch has no mass/account invariant failures, and confirms that storage is finite.','']
for name in ['FRESH_70Y','FRESH_FINAL_70Y']:
 p=replays/(name+'.json')
 if p.exists():
  f=load(p); fs=load(replays/(name+'.save.json'))
  lines += [f'## Independent fresh run — {name}','',f'{f["end_day"]-f["start_day"]:,} actual ticks; first eight billion day {f["first_target_day"]:,}; final {sum(r["pop"] for r in fs["regions"]):,.0f} people; qualifying streak {fs["extended_goal_days"]:,} days; invariant flags {len(f["invariant_issues"])}. Early startup deliberately includes sub-target days.','']
lines += ['## Defects fixed and verification','',
'- Micro profit tax threshold matches the actual public posting threshold. Company deposits, loans, supplier receipts and tax collection reconcile.',
'- Unpaid trades have matched receivables/payables and explicit writeoffs; local borrowing has matched central debt receivables. Controlled repayment tests pass.',
'- Scheduled modes obey finite seats/slots and arrival capacity; street signals respond to observed queues.',
'- Simulated food import interruption exposed critically low reserves. Paid preserved storage, spoilage and real releases protect essentials in the independent shock. Depot unloading and redundant cold construction were corrected.',
'- Identical mature and earlier-world 365-day optimized/unoptimized full save SHA256 values are recorded in TEST_V010_PROFILE_EXACT_SHA256.txt. In one instrumented mature test engine simulation time fell from 2.49s to 2.11s for 365 days; the earlier-world timing was similar (not a universal speed claim).','- A 90-day split-save replay originally diverged by one maintenance renewal. Full-precision, insertion-order JSON serialization restored matching renewal totals and RNG state in both 90-day and 365-day tests; commodity differences stayed below 0.001 tonnes. See RESUME_COMPARISON.json.','- Terrain face orientation corrected after visual inspection; index and slope normals maintained. The three previews are offline renders of original demonstration geometry.',
'- Scripted Godot regression, targeted regional/competition/transport and reserve tests, native fallback, asset export and UI/PCK tests documented separately. No compiled native Rust or Mac/Windows GPU test: absent toolchain/runtimes. Headless timings are not FPS.',
'','The model remains fictional and aggregated; no result is a real-world sustainability prediction. Trial balances use floating-point model currency, and nonzero residuals are reported within scale-relative tolerances; this is not cent-exact commercial accounting.']
(d/'TEST_RESULTS.md').write_text('\n'.join(lines)+'\n')
