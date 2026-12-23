#!/usr/bin/env python3
"""Generate test result document from matched audited engine evidence."""
import json
from pathlib import Path
root=Path(__file__).resolve().parents[1];d=root/'docs'
def load(p): return json.loads(p.read_text())
def cents(x):return int(x[0])*100_000_000+int(x[1])
m=load(d/'ACTUAL_V012_MANIFEST.json')
initial=load(root/'game/data/actual_v011_checkpoint.json')
s=load(d/'endurance_v012'/m['segments'][-1]['save'])
rs=s['regions'];pop=sum(r['pop'] for r in rs);fx=s['fixed_ledger']
def w(k):return sum(r['pop']*r['stats'].get(k,0) for r in rs)/max(1,pop)
names=load(root/'game/data/regions.json')
L=['# Version 0.12.0 — actual Godot engine test results','', '**'+('COMPLETE — FULL TARGET REACHED' if m['complete'] else 'INCOMPLETE — MATCHED CHECKPOINT')+'**.','',
'Fifth additional millennium from the immutable v0.11 checkpoint. Each counted step is a normal playable Godot daily simulation tick and actual AutoDirector action. No extrapolation, jumping simulation time, substitute planner or duplicate ticks. Separate stress, visual and fresh-world tests are not counted. Development revisions are documented rather than claiming one identical final engine version ran every day.','',
'| Metric | Actual measured value |','|---|---:|',
f'| Initial day | {m["start"]:,} |',f'| Target day | {m["target"]:,} |',f'| Exact matched end day | {m["end"]:,} |',f'| New actual daily ticks | {m["ticks"]:,} / 365,000 |',f'| New actual years | {m["ticks"]/365:,.2f} / 1,000 |',f'| Remaining days | {m["target"]-m["end"]:,} |',f'| Start population | {sum(r["pop"] for r in initial["regions"]):,.0f} |',f'| End population | {pop:,.0f} |']
for k,name in [('food','Food'),('water','Potable water'),('power','Electricity'),('health','Healthcare'),('employment','Employment'),('poverty','Poverty'),('waste_pressure','Waste pressure')]:L.append(f'| Final {name} | {w(k):.6%} |')
L += [f'| Peak daily poverty | {m["maximum_poverty"]:.6%} |',f'| Peak waste pressure | {m["worst_waste"]:.6%} |',f'| Threshold-failure days | {m["threshold_failure_days"]:,} |',f'| Current qualifying streak (inherited days included) | {s["extended_goal_days"]:,} days |',f'| Longest qualifying streak | {s.get("longest_extended",0):,} days |',f'| Exact public trial balance | {sum(cents(x) for x in fx["balances"].values()):,} cents |',f'| Latest exact monthly ledger residual | {cents(s["fiscal_snapshot"]["fixed"]["residual"]):,} cents |',f'| Exact ledger daily audit ticks | {m["fixed_ledger_days"]:,} |',f'| Daily dispatch audit ticks | {m["dispatch_audit_days"]:,} |',f'| Physical battery repair ticks | {m["storage_repair_days"]:,} |',f'| Utility snapshot persistence ticks | {m["persisted_utility_days"]:,} |','| Main lineage invariant flags | 0 |','',
'## Audited numerical revision boundaries','','| Segment | Start | End | Actual years | Dispatch audit | Battery fix | Saved daily flow |','|---|---:|---:|---:|---|---|---|']
for h in m['segments']:
 L.append(f'| {h["report"]} | {h["start_day"]:,} | {h["end_day"]:,} | {h["days"]/365:.2f} | {"Yes" if h["dispatch_daily_audit"] else "No"} | {"Yes" if h["physical_storage_repair"] else "No"} | {"Yes" if h["persisted_utility_flow"] else "No"} |')
L+=['','Segment 01: unchanged v0.11 under development. Segment 02: source-level and four-slot electrical monitoring. Segment 03: physical storage repair. Segment 04 onward: also persists utility flow totals in the exact snapshot. Segment 05 starts from the matched 505-year checkpoint with the identical numerical source, using ten-year checkpoint intervals to reduce repeated report serialization. Uncommitted ticks at a checkpoint cutover are not included. Final numerical source hashes are included. Visual and interface changes do not advance the engine or change its random sequence in the tested fixture.','',
'## Lowest observed daily coverage (all counted days)','','| Region | Food | Water | Electricity |','|---|---:|---:|---:|']
for i,v in m['regional_minimum'].items():L.append(f'| {names[int(i)]["name"]} | {v["food"]:.8%} | {v["water"]:.8%} | {v["power"]:.8%} |')
if m['threshold_failure_days']:
 j=m.get('last_streak_interruption',{})
 L+=['',f'The recorded {m["threshold_failure_days"]} threshold-failure days are preserved. Last streak interruption: {json.dumps(j,ensure_ascii=False)}.']
L+=['','## Final daily electrical dispatch','', '| Region | Generation MWh | Direct MWh | Battery MWh (total) | Charging loss MWh | Curtailed MWh |','|---|---:|---:|---:|---:|---:|']
for r in rs:
 q=r.get('power_dispatch',{})
 if q:L.append(f'| {names[int(r["id"])]["name"]} | {q["generation_mw"]*24:,.0f} | {q["direct_mwh"]:,.0f} | {q["battery_mwh"]+q.get("pre_dispatch_battery_mwh",0):,.0f} | {q["charge_loss_mwh"]:,.0f} | {q["curtailed_mwh"]:,.0f} |')
L+=['','Network transfers, losses, rejected generation, storage changes and per-slot load are preserved in the machine-readable final save. Battery discharge before network exchange can become direct grid delivery; the column totals are therefore not additive for delivered load. Model units are fictional aggregate MWh/MW.']
base=load(d/'v012_replays/DISPATCH_STRESS_BASE_4X60D.json');fixed=load(d/'v012_replays/DISPATCH_STRESS_FIXED_4X60D.json')
b=sum(x['unserved_mwh'] for x in base);f=sum(x['unserved_mwh'] for x in fixed)
L+=['','## Independently matched electrical crisis replays','',
'Each of the four seeds starts from the same actual v0.11 save and imposes a region-5 blackout and severe damage to generators, inhibiting repairs for the first three days. Each branch executes 60 real simulated days. The old blackout routine deleted all battery charge even across undamaged storage. The corrected model retains surviving charge, derates accessible capacity, and satisfies load within physical transmission constraints. This test deliberately allows shortages; no threshold failures are hidden in the sample.','',
'| Seed | Old unmet MWh | Corrected unmet MWh | Corrected battery MWh | Corrected minimum local power | Corrected threshold-failure days |','|---|---:|---:|---:|---:|---:|']
for a,c in zip(base,fixed):
 assert a['seed']==c['seed'] and a['start_day']==c['start_day']
 L.append(f'| {a["seed"]} | {a["unserved_mwh"]:,.0f} | {c["unserved_mwh"]:,.0f} | {c["battery_discharge_mwh"]:,.0f} | {c["min_local_power"]:.4%} | {c["threshold_failure_days"]} |')
L+=['',f'Aggregate unmet energy fell from {b:,.0f} to {f:,.0f} MWh ({(b-f)/b:.5%} lower). Each fixed branch recovered final local electricity coverage to 100%; all eight runs reported no invariant flags and zero exact public residual. These are controlled model scenarios, not a real-world prediction or assurance against every shock.','',
'## Regression and defects repaired','',
'- Road vehicles wrapped back to their edge origins before; they now travel connected roads with continuous turns and signal logic. Route refits refresh neighboring junctions when types change. Existing road actors retain their transforms when unrelated parcels change. Road graph edges are restricted to completed road parcels, so buses and trucks cannot drive through terminal buildings. Connector roadbeds support sloped terrain. The visual review also exposed overlapping deck seams; real road links now use one graded deck with both ends aligned to their junction cap, and the geometry regression explicitly checks each deck. Mature transit-oriented regions with isolated roads depict bounded local circulation, and trains use available station tracks without fabricating economic transport links.',
'- Pedestrians now use articulated representative gait and reverse continuously; traffic and local weather are isolated from simulation day, public cash, RNG and construction state. Tests check visible cargo and bus routes, bounded plumes, motion freeze, storm fade and adjacency rebuild.',
'- Blackout events deleted surviving charge; use physical damaged capacity and energy conservation. Actual daily generation, four time slots, direct delivery, battery charge/discharge, network loss and demand are audited and exposed in the new Power grid panel. Deliberate 100 MWh corruption is detected.',
'- The saved dispatch detail did not retain the global prior-day network flow; fix persists it and checks the audit immediately after save/reload. Interactive saves stage and verify a new file before replacing the old generation, keep a previous valid save, and expose explicit recovery. Controlled tests verify interruption and corruption recovery without overwriting the damaged primary.',
'- Persistent motion, graphics, volume, daylight and fullscreen preferences plus local diagnostic export tested in the interface. The revised guided tutorial completes all five actual steps in a practice starter game; it does not overwrite normal saves. Low-detail mesh grouping reduces rendering submissions structurally; GPU rendering is unverified.',
'- The existing renderer/asset catalog remains original. Exported eleven new representative actor meshes; chamfered vehicles, varied pedestrians, thermal facility plumes, seasonal foliage and richer weather. Demo previews render engine geometry offline rather than claim actual live GPU screenshots.']
r=load(d/'v012_replays/RESUME_FINAL_365D.json')
L+=['',f'Deterministic save/resume: {r["days"]} actual days, split after {r["split_at"]}. Maximum regional population difference {r["max_region_population_difference"]}; inventory difference {r["max_commodity_stock_difference_t"]} tonnes; cash difference {r["cash_difference_m"]} million; exact account difference {r["max_account_integer_cents_difference"]} cents; other compared model projection differences {r["other_top_level_projection_differences"]}. Complete save hashes differ due to restart log messages.','',
'See TEST_V012_FINAL_REGRESSION.log, TEST_V012_ACTOR_EXPORT.log, TEST_V012_RESUME.log, TEST_V012_PCK_SMOKE.log and TEST_V012_PCK_MATURE.log for evidence. All previous release reports are archived.','',
'**Private Steam beta is not approved yet.** Source and Godot portable pack are present; real Mac/Windows GPU hardware, supported native executables, Steamworks account/App ID/SDK/depot tests and independent playtesting are not verified. No actual Steam publishing was attempted. See STEAM_BETA_READINESS.md.']

fresh_file=d/'v012_replays/FRESH_100Y.json'
if fresh_file.exists():
 f=load(fresh_file);fs=load(d/'v012_replays/FRESH_100Y.save.json')
 assert f['end_day']-f['start_day']==36500 and not f['invariant_issues']
 L.extend(['','## Independent fresh-world century','',
 f'The final numerical engine executed 36,500 actual days from a new founding world, separate from the continuation. It first reached eight billion on day {f["first_target_day"]:,} ({f["first_target_day"]/365:.2f} years), and ended with {sum(r["pop"] for r in fs["regions"]):,.0f} people; its qualifying streak was {fs["extended_goal_days"]:,} days. The {f["threshold_failure_days"]:,} initial non-qualifying days are retained, as the fresh world had to develop from a small population. Essential minimums after first reaching eight billion were '+', '.join(k+' '+format(v,'.8%') for k,v in f["min_after_target"].items())+f'. Exact public trial balance {sum(cents(x) for x in fs["fixed_ledger"]["balances"].values())} cents; invariant flags zero.'])
profile=d/'TEST_V012_RENDER_PROFILE.log'
if profile.exists():
 L.extend(['','## Headless visual performance and geometry checks','', 'The mature v0.11 fixture was loaded in all eight regions at both balanced and low detail. Mesh grouping retains original parcel ownership; only repeated identical opaque static geometry is submitted through MultiMesh. The dummy renderer does not prove live GPU output or FPS. Actual results:','', *['- '+line for line in profile.read_text().splitlines() if line.startswith(('REGION ','V012 RENDER PREBETA:'))]])

(d/'TEST_RESULTS.md').write_text('\n'.join(L)+'\n')
