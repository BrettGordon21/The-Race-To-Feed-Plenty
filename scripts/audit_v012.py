#!/usr/bin/env python3
"""Verify the fifth, sixth or seventh millennium against the respective immutable starting save.
A pass on an incomplete chain is NOT completion; --require-complete fails.
"""
import argparse, hashlib, json, math, re
from pathlib import Path
if not __debug__:
 raise SystemExit("Enable assertions for the endurance audit")
P=argparse.ArgumentParser()
P.add_argument('--v015',action='store_true',help='Audit from day 2,640,580')
P.add_argument('--v014',action='store_true',help='Audit from day 2,275,580')
P.add_argument('--v013',action='store_true',help="Audit the continuation from day 1,910,580")
P.add_argument('--release-dir',type=Path,default=None)
P.add_argument('--anchor',type=Path,default=None)
P.add_argument('--require-complete',action='store_true')
P.add_argument('--manifest',type=Path)
a=P.parse_args()
if a.v015:
 if a.v013 or a.v014:P.error('Choose one continuation')
 a.release_dir=a.release_dir or Path('docs/endurance_v015')
 a.anchor=a.anchor or Path('game/data/actual_v014_checkpoint.json')
 a.v013=True
if a.v014:
 if a.v013:P.error('Choose one continuation')
 a.release_dir=a.release_dir or Path('docs/endurance_v014')
 a.anchor=a.anchor or Path('game/data/actual_v013_checkpoint.json')
 a.v013=True
a.release_dir=a.release_dir or Path('docs/endurance_v013' if a.v013 else 'docs/endurance_v012')
a.anchor=a.anchor or Path('game/data/actual_v012_checkpoint.json' if a.v013 else 'game/data/actual_v011_checkpoint.json')
def load(p):return json.loads(p.read_text())
def hashfile(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def close(a,b,abs_tol=.001,rel_tol=1e-9):return math.isclose(a,b,abs_tol=abs_tol,rel_tol=rel_tol)
anchor=load(a.anchor)
origin=2640580 if a.v015 else 2275580 if a.v014 else 1910580 if a.v013 else 1545580
assert int(anchor['day'])==origin
expected_anchor="fa8b946c060af70325d141cf54ea25490484531e1765e8ed0e8b421e9158262d" if a.v013 else "2a8df70902ada3bb87453e09896bc14cb2e2e2dd4015d98fbd8159f9df4f41a6"
if a.v014:expected_anchor="6321b4c6e3bc9be7a32d14fef8f67b5897217962cb1902b31982464c979970fb"
if a.v015:expected_anchor="3b19e0d390fafb861d0dab289d8cb0b452d14355a1487eabf014bd127f308a35"
assert hashfile(a.anchor)==expected_anchor,"immutable anchor differs"
target=origin+365000;end=origin;initial_streak=int(anchor['extended_goal_days']);previous=anchor
minimums={str(i):dict(food=1.0,water=1.0,power=1.0) for i in range(8)}
global_min=dict(food=1.0,water=1.0,power=1.0)
worst_waste=0.;peak_poverty=0.;failures=0;history=[];unknown=0;days=0;fixed_days=0;civil_days=0;dispatch_days=0;capacity_days=0;persisted_flow_days=0
def cents(pair):
 assert len(pair)==2 and all(math.isfinite(x) and x==int(x) for x in pair) and 0<=pair[1]<100_000_000
 return int(pair[0])*100_000_000+int(pair[1])
candidates=[]
for rp in a.release_dir.glob('*.json'):
 if rp.name.endswith('.save.json') or rp.name.endswith('.progress.json'):continue
 if not rp.name.startswith(('SEGMENT_', 'run.') if a.v013 else ('SEGMENT_', 'LOCAL_ACTUAL_5000')):continue
 sp=rp.with_name(rp.name.removesuffix('.json')+'.save.json')
 if a.v013 and rp.name=="SEGMENT_01.json" and not sp.is_file():
  sp=Path("game/data/actual_v015_checkpoint.json" if a.v015 else "game/data/actual_v014_checkpoint.json" if a.v014 else "game/data/actual_v013_checkpoint.json")
 if not sp.is_file():continue
 try:
  r=load(rp);s=load(sp)
  if r['end_day']==s['day'] and r['extended_goal_days']==s['extended_goal_days']:
   candidates.append((int(r['start_day']),int(r['end_day']),rp,sp))
 except (KeyError,ValueError):pass
assert candidates,'No matched segments'
while end<target:
 choices=[x for x in candidates if x[0]==end and end<x[1]<=target]
 if not choices:break
 start,end,rp,sp=max(choices,key=lambda x:x[1])
 r=load(rp);s=load(sp);count=end-start;days+=count
 if 'exact_state' in s:
  raw=sp.read_text();marker=raw.rfind(',"exact_state":')
  assert marker>0 and hashlib.sha256((raw[:marker]+'}').encode()).hexdigest()==s['projection_sha256'], 'lossless-save projection integrity'
  assert 0<s['exact_state_size']<=67108864
  assert len(s['operating_cache'])==8
 assert int(r['end_day'])==int(s['day'])==end
 assert close(r['initial_population'],sum(x['pop'] for x in previous['regions']),.01), 'population discontinuity at boundary'
 assert r['initial_sites']==sum(len(x['tiles']) for x in previous['regions'])
 assert not r['invariant_issues'], (rp.name,r['invariant_issues'])
 assert all(math.isfinite(v) and v>=-.001 for v in s['market_reserves'].values())
 exact=s.get('fixed_ledger')
 if exact:
  fixed_days+=count
  assert exact['format']=='million-and-cent/v1'
  assert set(exact['balances'])==set(s['accounts'])
  assert sum(cents(v) for v in exact['balances'].values())==0
  assert sum(cents(v) for v in exact['baseline'].values())==0
  for name,pair in exact['balances'].items():
   assert abs(s['accounts'][name]-(int(pair[0])+int(pair[1])/1e8))<=max(1e-8,abs(s['accounts'][name])*4e-16)
  assert cents(s['fiscal_snapshot']['fixed']['residual'])==0
  assert int(exact['postings'])>=int(previous.get('fixed_ledger',{}).get('postings',0))
 else:
  assert close(sum(s['accounts'].values()),0,max(.001,abs(s['cash'])*1e-9))
 if all('civil_supply' in region for region in s['regions']):civil_days+=count
 assert close(s['accounts']['Cash'],s['cash'])
 for region in s['regions']:
  assert all(math.isfinite(x) and x>=-.001 for x in region['inventory'].values())
  assert all(math.isfinite(x) and x>=-.001 for x in region['reserves'].values())
  assert close(sum(region['cohorts'].values()),region['pop'])
  assert 0<=region['aquifer']<=region['aquifer_capacity']+.001
  assert 0<=region['heat_stock_mwh']<=region['heat_capacity_mwh']+.001
  b=region['private']
  assert close(b['reserves']+b['loans'],b['household']+b['business']+b['equity'],.001,1e-8)
  if region.get('firms'):
   for field,aggregate in [('deposits','business'),('loans','loans')]:
    assert all(math.isfinite(v[field]) and v[field]>=-.001 for v in region['firms'].values())
    assert close(sum(v[field] for v in region['firms'].values()),b[aggregate],.001,1e-8)
  for f in region.get('firms',{}).values():
   for field in ['deposits','loans']:
    if f.get('enterprises'):
     assert all(math.isfinite(e[field]) and e[field]>=-.001 for e in f['enterprises'])
     assert close(sum(e[field] for e in f['enterprises']),f[field],.001,1e-8)
  if region.get('government'):
   g=region['government']; assert g['cash']>=-.001 and g['debt']>=-.001
   assert close(g['taxes']+g['grants']+g['borrowed']-g['repaid']-g['interest_paid']-g['spent'],g['cash'],max(.01,g['spent']*1e-8))
   assert close(g['borrowed']-g['repaid'],g['debt'],max(.01,g['borrowed']*1e-8))
  civil=region.get('civil_supply')
  if civil:
   for good in ('goods','medicine'):
    n=civil['stock'][good];p=civil['purchased'][good]
    assert 0<=n<=civil['capacity'][good]+.001
    assert close(p-civil['used'][good]-civil['expired'][good],n,max(.01,p*1e-9))
    assert 0<=civil['local_received'][good]<=p+.001
   assert civil['local_produced']>=0 and 0<=civil['days']<=180
   assert all(v>=0 and math.isfinite(v) for v in region['agro_harvest'].values())
  g=region.get('government',{})
  votes=g.get('last_election',{}).get('shares')
  if votes:
   assert set(votes)=={'Development','Services','Resilience'} and close(sum(votes.values()),1,1e-12)
   assert max(votes,key=votes.get)==g['party']
   if 'reserve_target' in g:assert g['reserve_target'] in (92,94,100)
   if 'agro_goal' in g:assert g['agro_goal'] in (2,3)
  dispatch=region.get('power_dispatch')
  if dispatch:
   assert int(dispatch['day'])==end
   assert len(dispatch['slots'])==4
   assert all(math.isfinite(v) and v>=-.001 for v in dispatch['mix_mw'].values())
   assert close(sum(dispatch['mix_mw'].values()),dispatch['generation_mw'],.001,1e-10)
   assert close(dispatch['grid_input_mwh'],dispatch['direct_mwh']+dispatch['charging_input_mwh']+dispatch['curtailed_mwh'],.001,1e-10)
   assert close(dispatch['initial_stored_mwh']+dispatch['charging_input_mwh']-dispatch['charge_loss_mwh']-dispatch['battery_mwh'],dispatch['final_stored_mwh'],.001,1e-10)
   assert close(dispatch['served_mwh'],dispatch['direct_mwh']+dispatch['battery_mwh'],.001,1e-10)
   assert dispatch['served_mwh']<=dispatch['requested_mwh']+max(.001,dispatch['requested_mwh']*1e-10)
   assert close(sum(x['demand_mw']*6 for x in dispatch['slots']),dispatch['requested_mwh'],.001,1e-10)
   assert close(sum((x['direct_mw']+x['battery_mw'])*6 for x in dispatch['slots']),dispatch['served_mwh'],.001,1e-10)
  macro=region.get('macro',{})
  if macro:
   assert .65<=macro['demand']<=1.06 and .88<=macro['hiring']<=1.0
   assert 0<=macro['recoveries']<=macro['recession_entries']
  for key,n in region.get('emergency_food',{}).items():
   p=region['emergency_food_purchased'][key]
   assert n>=-.001 and close(p-region['emergency_food_used'][key]-region['emergency_food_spoiled'][key]-region.get('emergency_food_unloaded',{}).get(key,0),n,max(.01,p*1e-9))
 if all(x.get('power_dispatch') for x in s['regions']):
  dispatch_days+=count
  if all('storage_before_damage_mwh' in x['power_dispatch'] for x in s['regions']):
   capacity_days+=count
   for region in s['regions']:
    z=region['power_dispatch']
    assert close(z['storage_before_damage_mwh'],z['storage_capacity_loss_mwh']+z['pre_dispatch_battery_mwh']+z['initial_stored_mwh'],.001,1e-10)
    assert close(z['generation_mw']*24,z['generation_to_grid_mwh']+z['grid_rejected_generation_mwh'],.001,1e-10)
    assert close(z['grid_source_mwh'],z['generation_to_grid_mwh']+z['pre_dispatch_battery_mwh'],.001,1e-10)
  if 'utility_flow' in s:
   persisted_flow_days+=count
   assert close(s['utility_flow']['power']['loss'],r['last_utility_flows']['power']['loss'],.001,1e-10)
  assert close(sum(x['power_dispatch']['grid_source_mwh']-x['power_dispatch']['grid_input_mwh'] for x in s['regions']),r['last_utility_flows']['power']['loss']*24,.001,1e-10)
 if all(region.get('government') for region in s['regions']):
  rows=s['regions']
  for field,account in [('debt','Regional loan receivable'),('grants','Regional equalization grants')]:
   assert close(sum(x['government'][field] for x in rows),s['accounts'].get(account,0),.01,1e-8)
  for i,o in [('incoming','outgoing'),('deposit_in','deposit_out')]:
   assert close(sum(x['relocation'][i] for x in rows),sum(x['relocation'][o] for x in rows),.01,1e-8)
  for i,o in [('import_billed','export_billed'),('paid','received'),('import_writeoffs','export_writeoffs'),('unsettled','receivable')]:
   if i in ['import_writeoffs','unsettled'] and 'trade_arrears' not in s:continue
   assert close(sum(x['trade_finance'].get(i,0) for x in rows),sum(x['trade_finance'].get(o,0) for x in rows),.01,1e-8)
  if 'trade_arrears' in s:
   assert close(sum(x['trade_finance']['unsettled'] for x in rows),sum(x['amount'] for x in s['trade_arrears'].values()),.01,1e-8)
 if all(region.get('firms') for region in s['regions']):
  all_firms=[f for region in s['regions'] for f in region['firms'].values()]
  assert close(sum(f.get('tax',0) for f in all_firms),s.get('company_tax_collected',0),.001)
  assert close(-s['accounts'].get('Company profits tax',0),s.get('company_tax_collected',0),.001)
  assert close(sum(f.get('procurement',0) for f in all_firms),sum(f.get('contract_revenue',0) for f in all_firms),.001)
 q=s.get('transport_snapshot',{})
 if q:
  assert len(q['rows'])==8
  assert close(sum(row['external_served'] for row in q['rows']),sum(row['external_arrivals'] for row in q['rows']))
  assert close(sum(link['passengers'] for link in q['links']),sum(row['external_served'] for row in q['rows']))
  for i,row in enumerate(q['rows']):
   for mode in ['air','ship','rail']:
    assert close(sum(link['passengers'] for link in q['links'] if link['from']==i and link['mode']==mode),row['modes'][mode])
    assert close(sum(link['passengers'] for link in q['links'] if link['to']==i and link['mode']==mode),row['arrivals'][mode])
   assert close(sum(row['modes'].values()),row['local_served']+row['external_served'])
   assert all(math.isfinite(v) and v>=-.001 for v in row['remaining'].values())
   for mode,sc in row.get('schedule',{}).items():
    assert row['modes'][mode]<=sc['departures']*sc['seats_per_service']+.001
    assert sc['departures']<=sc['capacity_slots'] and sc['arrival_services']<=sc['capacity_slots']
   assert row['modes']['car']+row['modes']['bus']/8<=row['capacity']['car']+.001
 budget=s.get('fiscal_snapshot',{})
 if budget:
  assert close(budget['cash_change'],budget['revenue']-budget['expenditure']+budget['financing'],max(.01,abs(s['cash'])*1e-9))
 observation=r.get('regional_minimum_daily_coverage',{})
 if not observation:unknown+=count
 else:
  assert len(observation)==8
  for i,metrics in observation.items():
   for g,v in metrics.items():
    assert math.isfinite(v) and 0<=v<=1.000000001
    minimums[i][g]=min(minimums[i][g],v)
 for g,v in r['min_after_target'].items():
  if g in global_min:global_min[g]=min(global_min[g],v)
 threshold=int(r.get('threshold_failure_days',0));failures+=threshold
 if not threshold:assert int(s['extended_goal_days'])==int(previous['extended_goal_days'])+count
 worst_waste=max(worst_waste,r['worst_waste']);peak_poverty=max(peak_poverty,r.get('maximum_poverty',0))
 hist={'fixed_public_ledger':bool(exact),'civil_reserve_model':all('civil_supply' in x for x in s['regions']),'report':rp.name,'save':sp.name,'start_day':start,'end_day':end,'days':count,'threshold_failures':threshold,'report_sha256':hashfile(rp),'save_sha256':hashfile(sp),'population':sum(x['pop'] for x in s['regions'])}
 log=rp.with_suffix('.log')
 if log.exists():
  raw=log.read_text()
  assert re.search(rf'^ACTUAL ENGINE START day={start} target={target} daily steps={target-start}$',raw,re.M), 'engine start/target evidence mismatch'
  observed={int(d):flags for d,flags in re.findall(r'^YEAR [0-9.]+ DAY ([0-9]+).*? FLAGS (.*)$',raw,re.M)}
  expected=list(range(start+365,end+1,365))
  if count%365:expected.append(end)
  assert all(day in observed and observed[day]=='[]' for day in expected), 'missing annual engine log evidence or flag'
  hist['log_sha256']=hashfile(log)
  hist['logged_year_end_observations']=len(expected)
 elif a.require_complete and (a.v013 or rp.name.startswith('SEGMENT_')):
  raise AssertionError('Missing archived engine log: '+log.name)
 hist["physical_storage_repair"]=all("storage_before_damage_mwh" in x.get("power_dispatch",{}) for x in s["regions"])
 hist["persisted_utility_flow"]="utility_flow" in s
 hist["dispatch_daily_audit"]=all(x.get('power_dispatch') for x in s['regions'])
 hist["last_streak_interruption"]=r.get("last_streak_interruption",{})
 hist["longest_extended"]=int(r.get("longest_extended",0))
 hist["current_extended"]=int(s["extended_goal_days"])
 history.append(hist)
 print(f"{rp.name}: {start:,} -> {end:,} ({count/365:.2f} years); population {hist['population']:,.0f}; threshold failures {threshold}; invariant flags 0")
 previous=s
print(f"Matched actual daily engine ticks: {days:,} / {target-origin:,}; {days/365:.2f} / 1,000.00 years.")
print('FULL TARGET REACHED' if end==target else f'INCOMPLETE CHECKPOINT — {target-end:,} daily ticks remain')
print(f'Exact final day {end:,}; current qualifying streak {previous["extended_goal_days"]:,} days (inherited {initial_streak:,} at anchor).')
print(f'Power dispatch and battery conservation monitored {dispatch_days:,} daily ticks; corrected storage-capacity treatment {capacity_days:,} ticks; persisted utility snapshots {persisted_flow_days:,} ticks.')
print(f'Exact cent-ledger monitored {fixed_days:,} daily ticks; expanded civil supply model {civil_days:,} daily ticks.')
if previous.get('fixed_ledger'):
 print(f'Final public trial balance: {sum(cents(v) for v in previous["fixed_ledger"]["balances"].values()):,} cents. Opening migration correction: {cents(previous["fixed_ledger"]["opening_adjustment"]):,} cents; noncash.')
print('Minimum essential coverage:',{k:f'{v:.8%}' for k,v in global_min.items()})
print(f'Global threshold-failure days: {failures}; peak daily waste: {worst_waste:.6%}; peak modeled poverty: {peak_poverty:.6%}.')
print(f'Regional daily minimum coverage monitored {days-unknown:,} days; missing comparable extrema {unknown:,} days.')
for i,m in minimums.items():print(f'  {i}: '+', '.join(f'{g}={v:.8%}' for g,v in m.items()))
if a.manifest:
 a.manifest.write_text(json.dumps({'anchor_sha256':hashfile(a.anchor),'start':origin,'target':target,'end':end,'ticks':days,'fixed_ledger_days':fixed_days,'dispatch_audit_days':dispatch_days,'storage_repair_days':capacity_days,'persisted_utility_days':persisted_flow_days,'civil_reserve_model_days':civil_days,'complete':end==target,'segments':history,'threshold_failure_days':failures,'regional_minimum':minimums,'global_minimum':global_min,'worst_waste':worst_waste,'maximum_poverty':peak_poverty,'current_extended':int(previous['extended_goal_days']),'longest_extended':int(previous.get('longest_extended',0)),'last_streak_interruption':previous.get('interruption',{})},indent=2)+'\n')
if a.require_complete and end!=target:raise SystemExit(2)
if a.v013 and a.require_complete:
 assert days==365000 and not unknown
 assert fixed_days==dispatch_days==capacity_days==persisted_flow_days==civil_days==days
 assert all(h.get("logged_year_end_observations") for h in history)
