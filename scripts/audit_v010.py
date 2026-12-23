#!/usr/bin/env python3
"""Verify the third actual millennium against the immutable v0.9 anchor.
A pass on an incomplete chain is NOT completion; --require-complete fails.
"""
import argparse, hashlib, json, math, re
from pathlib import Path
P=argparse.ArgumentParser()
P.add_argument('--release-dir',type=Path,default=Path('docs/endurance_v010'))
P.add_argument('--anchor',type=Path,default=Path('game/data/actual_v090_checkpoint.json'))
P.add_argument('--require-complete',action='store_true')
P.add_argument('--manifest',type=Path)
a=P.parse_args()
def load(p):return json.loads(p.read_text())
def hashfile(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def close(a,b,abs_tol=.001,rel_tol=1e-9):return math.isclose(a,b,abs_tol=abs_tol,rel_tol=rel_tol)
anchor=load(a.anchor)
assert int(anchor['day'])==815580
assert hashfile(a.anchor)=="67c0170a25c0f08b67e8d0fa75286ff83b83bcdf770620a5570e368496a1735b", "immutable v0.9 anchor differs"
target=1180580;end=815580;initial_streak=int(anchor['extended_goal_days']);previous=anchor
minimums={str(i):dict(food=1.0,water=1.0,power=1.0) for i in range(8)}
global_min=dict(food=1.0,water=1.0,power=1.0)
worst_waste=0.;peak_poverty=0.;failures=0;history=[];unknown=0;days=0
candidates=[]
for rp in a.release_dir.glob('*.json'):
 if rp.name.endswith('.save.json') or rp.name.endswith('.progress.json'):continue
 if not (rp.name.startswith('SEGMENT_') or rp.name.startswith('LOCAL_ACTUAL_3000')):continue
 sp=rp.with_name(rp.name.removesuffix('.json')+'.save.json')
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
 assert int(r['end_day'])==int(s['day'])==end
 assert close(r['initial_population'],sum(x['pop'] for x in previous['regions']),.01), 'population discontinuity at boundary'
 assert r['initial_sites']==sum(len(x['tiles']) for x in previous['regions'])
 assert not r['invariant_issues'], (rp.name,r['invariant_issues'])
 assert all(math.isfinite(v) and v>=-.001 for v in s['market_reserves'].values())
 assert close(sum(s['accounts'].values()),0,max(.001,abs(s['cash'])*1e-9))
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
  for key,n in region.get('emergency_food',{}).items():
   p=region['emergency_food_purchased'][key]
   assert n>=-.001 and close(p-region['emergency_food_used'][key]-region['emergency_food_spoiled'][key]-region.get('emergency_food_unloaded',{}).get(key,0),n,max(.01,p*1e-9))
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
 hist={'report':rp.name,'save':sp.name,'start_day':start,'end_day':end,'days':count,'threshold_failures':threshold,'report_sha256':hashfile(rp),'save_sha256':hashfile(sp),'population':sum(x['pop'] for x in s['regions'])}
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
 elif a.require_complete and rp.name.startswith('SEGMENT_'):
  raise AssertionError('Missing archived engine log: '+log.name)
 history.append(hist)
 print(f"{rp.name}: {start:,} -> {end:,} ({count/365:.2f} years); population {hist['population']:,.0f}; threshold failures {threshold}; invariant flags 0")
 previous=s
print(f"Matched actual daily engine ticks: {days:,} / {target-815580:,}; {days/365:.2f} / 1,000.00 years.")
print('FULL TARGET REACHED' if end==target else f'INCOMPLETE CHECKPOINT — {target-end:,} daily ticks remain')
print(f'Exact final day {end:,}; current qualifying streak {previous["extended_goal_days"]:,} days (inherited {initial_streak:,} at anchor).')
print('Minimum essential coverage:',{k:f'{v:.8%}' for k,v in global_min.items()})
print(f'Global threshold-failure days: {failures}; peak daily waste: {worst_waste:.6%}; peak modeled poverty: {peak_poverty:.6%}.')
print(f'Regional daily minimum coverage monitored {days-unknown:,} days; missing comparable extrema {unknown:,} days.')
for i,m in minimums.items():print(f'  {i}: '+', '.join(f'{g}={v:.8%}' for g,v in m.items()))
if a.manifest:
 a.manifest.write_text(json.dumps({'anchor_sha256':hashfile(a.anchor),'start':815580,'target':target,'end':end,'ticks':days,'complete':end==target,'segments':history,'threshold_failure_days':failures,'regional_minimum':minimums,'global_minimum':global_min,'worst_waste':worst_waste,'maximum_poverty':peak_poverty},indent=2)+'\n')
if a.require_complete and end!=target:raise SystemExit(2)
