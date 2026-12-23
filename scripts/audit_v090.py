#!/usr/bin/env python3
"""Verify the second actual millennium against the immutable v0.8 anchor.
A pass on an incomplete chain is NOT completion; --require-complete fails.
"""
import argparse, hashlib, json, math
from pathlib import Path
P=argparse.ArgumentParser()
P.add_argument('--release-dir',type=Path,default=Path('docs/endurance_v090'))
P.add_argument('--anchor',type=Path,default=Path('game/data/actual_1000_checkpoint.json'))
P.add_argument('--require-complete',action='store_true')
P.add_argument('--manifest',type=Path)
a=P.parse_args()
def load(p):return json.loads(p.read_text())
def hashfile(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def close(a,b,abs_tol=.001,rel_tol=1e-9):return math.isclose(a,b,abs_tol=abs_tol,rel_tol=rel_tol)
anchor=load(a.anchor)
assert int(anchor['day'])==450580
target=815580;end=450580;initial_streak=int(anchor['extended_goal_days']);previous=anchor
minimums={str(i):dict(food=1.0,water=1.0,power=1.0) for i in range(8)}
global_min=dict(food=1.0,water=1.0,power=1.0)
worst_waste=0.;peak_poverty=0.;failures=0;history=[];unknown=0;days=0
candidates=[]
for rp in a.release_dir.glob('*.json'):
 if rp.name.endswith('.save.json') or rp.name.endswith('.progress.json'):continue
 if not (rp.name.startswith('SEGMENT_') or rp.name.startswith('LOCAL_ACTUAL_2000')):continue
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
 history.append(hist)
 print(f"{rp.name}: {start:,} -> {end:,} ({count/365:.2f} years); population {hist['population']:,.0f}; threshold failures {threshold}; invariant flags 0")
 previous=s
print(f"Matched actual daily engine ticks: {days:,} / {target-450580:,}; {days/365:.2f} / 1,000.00 years.")
print('FULL TARGET REACHED' if end==target else f'INCOMPLETE CHECKPOINT — {target-end:,} daily ticks remain')
print(f'Exact final day {end:,}; current qualifying streak {previous["extended_goal_days"]:,} days (inherited {initial_streak:,} at anchor).')
print('Minimum essential coverage:',{k:f'{v:.8%}' for k,v in global_min.items()})
print(f'Global threshold-failure days: {failures}; peak daily waste: {worst_waste:.6%}; peak modeled poverty: {peak_poverty:.6%}.')
print(f'Regional daily minimum coverage monitored {days-unknown:,} days; missing comparable extrema {unknown:,} days.')
for i,m in minimums.items():print(f'  {i}: '+', '.join(f'{g}={v:.8%}' for g,v in m.items()))
if a.manifest:
 a.manifest.write_text(json.dumps({'anchor_sha256':hashfile(a.anchor),'start':450580,'target':target,'end':end,'ticks':days,'complete':end==target,'segments':history,'threshold_failure_days':failures,'regional_minimum':minimums,'global_minimum':global_min,'worst_waste':worst_waste,'maximum_poverty':peak_poverty},indent=2)+'\n')
if a.require_complete and end!=target:raise SystemExit(2)
