#!/usr/bin/env python3
"""Generate a release report from the matched *actual engine* segment files."""
import argparse,hashlib,json,pathlib,subprocess,sys
p=argparse.ArgumentParser()
p.add_argument('--docs',type=pathlib.Path,default=pathlib.Path('docs'))
p.add_argument('--require-complete',action='store_true')
a=p.parse_args(); root=a.docs
pairs=[]
for r in root.glob('ACTUAL_1000_SEGMENT_*.json'):
 if r.name.endswith('.save.json'):continue
 s=r.with_name(r.name.removesuffix('.json')+'.save.json')
 if s.exists():pairs.append((r,s,json.loads(r.read_text()),json.loads(s.read_text())))
pairs.sort(key=lambda x:x[2]['start_day'])
assert pairs
cursor=85580
segments=[]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
for r,s,d,sv in pairs:
 assert d['start_day']==cursor and d['end_day']==sv['day']
 assert d['extended_goal_days']==sv['extended_goal_days']
 assert not d['invariant_issues']
 cursor=d['end_day']
 segments.append({'report':r.name,'snapshot':s.name,'start_day':d['start_day'],'end_day':cursor,'engine_days':cursor-d['start_day'],'report_sha256':sha(r),'snapshot_sha256':sha(s),'threshold_failure_days':d.get('threshold_failure_days'),'regional_extrema_recorded':bool(d.get('regional_minimum_daily_coverage'))})
assert cursor<=450580
if a.require_complete:assert cursor==450580
audit=[sys.executable,str(pathlib.Path(__file__).with_name('audit_1000.py')),'--release-dir',str(root)]
if a.require_complete:audit.append('--require-complete')
out=subprocess.check_output(audit,text=True)
(root/'ACTUAL_1000_AUDIT.txt').write_text(out)
latest=pairs[-1][2]; sv=pairs[-1][3]; regions=sv['regions']
population=sum(r['pop'] for r in regions)
weight=lambda k:sum(r['pop']*r['stats'].get(k,0) for r in regions)/population
def pct(n):return f'{100*n:.4f}%'
def years(days):return f'{days/365:,.2f}'
def num(v):return f'{v:,.0f}'
global_min={g:min(x[2].get('min_after_target',{}).get(g,1) for x in pairs) for g in ('food','water','power')}
peak_waste=max(x[2]['worst_waste'] for x in pairs)
monitored=[x[2] for x in pairs if x[2].get('regional_minimum_daily_coverage')]
monitored_days=sum(r['end_day']-r['start_day'] for r in monitored)
failed_days=sum(r.get('threshold_failure_days',0) for r in monitored)
regional_min={str(i):{g:min(x['regional_minimum_daily_coverage'][str(i)][g] for x in monitored) for g in global_min} for i in range(8)}
cohort_counts={g:sum(r.get('cohorts',{}).get(g,0) for r in regions) for g in ('children','adults','seniors')}
summary={'completed_days':cursor-85580,'completed_years':(cursor-85580)/365,'target_day':450580,'end_day':cursor,'complete':cursor==450580,'remaining_days':450580-cursor,'population':population,'global_final':{g:weight(g) for g in ['food','water','power','poverty','health','education','waste_pressure','employment']},'global_min_essential_coverage':global_min,'peak_waste_pressure':peak_waste,'regional_daily_extrema_monitored_days':monitored_days,'regional_daily_extrema':regional_min,'global_threshold_failures_enhanced_reports':failed_days,'current_goal_days':sv['goal'],'longest_goal_days':sv['longest_goal'],'current_extended_days':sv['extended_goal_days'],'longest_extended_days':sv['longest_extended'],'cohorts':cohort_counts,'elections_held':sv.get('elections_held',0),'elections_won':sv.get('elections_won',0),'last_turnout':sv.get('last_turnout',0),'all_segment_invariants_empty':True}
(root/'ACTUAL_1000_SUMMARY.json').write_text(json.dumps(summary,indent=2)+'\n')
(root/'ACTUAL_1000_MANIFEST.json').write_text(json.dumps({'summary':summary,'segments':segments},indent=2)+'\n')
status='COMPLETE — FULL TARGET REACHED' if summary['complete'] else 'INCOMPLETE — MATCHED CHECKPOINT'
lines=[
'# Version 0.8.0 — actual engine test results','',
f'**{status}.**','',
'## Continuous endurance lineage','',
'The requested additional 1,000-year test began from the prior mature/victory civilization at simulation day 85,580. It advances the real Godot playable simulation once for every day, using the ordinary AutoDirector decisions, purchases, construction, upkeep, hazards, mortality and resource consumption. It is not the separate simplified planning model. Earlier numbered segments were created on prior release revisions. New revisions were introduced only at matching report/save boundaries; the earlier data were not rewritten to erase observed failures.','',
'| Metric | Actual result |','|---|---:|',
f'| Starting day | 85,580 |',f'| Required final day | 450,580 |',f'| Matched final day | {cursor:,} |',
f'| Additional daily ticks | {cursor-85580:,} / 365,000 |',f'| Additional simulation years | {years(cursor-85580)} / 1,000 |',
f'| Remaining days | {450580-cursor:,} |',f'| Final modeled population | {population:,.0f} |',
f'| Final food coverage | {pct(weight("food"))} |',f'| Final potable water coverage | {pct(weight("water"))} |',
f'| Final power coverage | {pct(weight("power"))} |',f'| Final modeled poverty | {pct(weight("poverty"))} |',
f'| Final modeled waste pressure | {pct(weight("waste_pressure"))} |',f'| Peak modeled waste pressure across all segments | {pct(peak_waste)} |',
f'| Current continuous low-waste qualifying days | {sv["extended_goal_days"]:,} ({years(sv["extended_goal_days"])} years) |',
f'| Longest low-waste qualifying days, including inherited prior streak | {sv["longest_extended"]:,} ({years(sv["longest_extended"])} years) |',
f'| Reported invariant issues | 0 across {len(pairs)} matched segments |','',
'Global minimum modeled essential coverage after reaching the population target: '+', '.join(f'{g} {pct(v)}' for g,v in global_min.items())+'.','',
'### Observed exceptions and corrections','',
f'The enhanced daily reports monitored all eight regions across {monitored_days:,} days; older reports cover the remaining {cursor-85580-monitored_days:,} days but do not contain comparable region-level daily extrema. The enhanced reports record {failed_days:,} global threshold-failure days. The historical lineage is not a claim of perfect uninterrupted service or zero poverty for all 1,000 years.','',
'- Industrial water was previously removed twice for some production recipes. Targeted tests reconcile potable and industrial withdrawals, explicit recipe water, pharmaceutical output and sewage returns. Climate progression is also applied regionally rather than shadowed.',
'- Local Northern Timber power coverage reached approximately 99.837668% during a recorded blackout. The precise replay pays for a bounded intraday shift and reaches 100% local coverage while retaining the same requested total energy. This historical minimum remains visible.',
'- Temporary modeled poverty exceeded 3%. Paid targeted household assistance now debits the public treasury and credits private household deposits and bank reserves. The global 3% requirement was not changed; older failures were retained.',
'- Medical/education coverage previously could ignore actual medicine and water input shortages. Dedicated controlled tests and a separate 10-year replay verify the correction.',
'- New age-specific mortality and fertility, cohort accounting and signed admission headroom correct the previous behavior where natural losses could trigger replacement immigration despite exceeding the population target. These changes are applied at an explicit matched segment boundary.',
'- All reports are saved with matching full game snapshots. The strict audit verifies chronology, stocks, public and private accounting, cohort conservation where recorded and the final target; the manifest contains SHA-256 hashes for every pair. It does not assert that simulated assumptions are real-world predictions.','',
'### Region-level minimum daily services where monitored','',
'| Region | Food | Water | Power |','|---|---:|---:|---:|']
for i,v in regional_min.items():lines.append(f'| {i} | {pct(v["food"])} | {pct(v["water"])} | {pct(v["power"])} |')
lines+=['','## Governance and demographic model','',
f'Final age cohorts: {num(cohort_counts["children"])} children, {num(cohort_counts["adults"])} working-age residents, and {num(cohort_counts["seniors"])} retirement-age residents. These are aggregate counts with continuous age transitions, not individual people.','',
f'Optional elections enabled for the new governance portion: {sv.get("elections_held",0)} elections held, {sv.get("elections_won",0)} mandates renewed, last modeled turnout {pct(sv.get("last_turnout",0))}.','',
f'Cumulative funded policies since tracking began (millions of illustrative model dollars): pensions {num(sv.get("pension_cost_m",0))}; higher education {num(sv.get("university_cost_m",0))}; prevention {num(sv.get("prevention_cost_m",0))}. Graduations are modeled qualification events, not unique individuals over centuries.','',
'## Other reproducible tests','',
'- Full scripted regression suite (see TEST_V080_REGRESSION.log), including catalog/building construction, utility network, save/load, scenario launch, graphical UI smoke, 365-day fresh autoplay, demographic and policy tests.',
'- Two matched 365-day performance comparisons; the later comparison produced byte-identical full save snapshots (see TEST_V080_PROFILE_EXACT_SHA256.txt). Timing depends on hardware and workload.',
'- Controlled 10-year governance and health replays and calibrated demographic replay (saved reports and logs are not part of the main lineage).',
'- Original geometry export covers 86 types, with 258 GLB variants. Regional and street preview images are offline renders of actual game meshes, not photorealistic screenshots.']
fresh=root/'FRESH_V080_FINAL_70Y.json'
if fresh.exists():
 f=json.loads(fresh.read_text())
 lines += [f'- Independent fresh final-model experiment: {f["end_day"]:,} actual daily ticks ({years(f["end_day"])} years), first 8B at day {f["first_target_day"]:,} (if nonnegative), peak {num(f["peak_population"])} residents, invariant issues {len(f["invariant_issues"])}. Early service shortages are expected from a new settlement. See FRESH_V080_FINAL_70Y.json and its corresponding save and log.']
lines+=['','## Limits','',
'This verifies exactly the modeled daily execution lineage, not a fresh thousand-year test wholly on the final version and not an engineering, economic, climate, demographic or public-health feasibility study. The game aggregates regional residents and infrastructure; representative trips are not billions of individually tracked people. The public budget and simplified private-bank balance sheets reconcile within their models but do not implement a full integrated national flow-of-funds model. Native Rust is an optional earlier audit tool, not a replacement for the full Godot simulator. The Mac/Windows launchers and portable PCK are supplied, but native signed operating-system executables are not included.','',
'Use `python3 scripts/audit_1000.py --release-dir docs --require-complete` for the strict completed-target audit.','']
(root/'TEST_RESULTS.md').write_text('\n'.join(lines))
print(json.dumps(summary,indent=2))
