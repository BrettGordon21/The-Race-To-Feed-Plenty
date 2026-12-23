#!/usr/bin/env python3
"""Audit the detailed Godot segmented run; do not confuse a checkpoint with a completed test."""
import argparse,json,pathlib,math
p=argparse.ArgumentParser()
p.add_argument('pairs',nargs='*',help='Each report.json followed by its matching save.json')
p.add_argument('--release-dir',type=pathlib.Path,help='Automatically audit numbered release segments and any local continuation archives')
p.add_argument('--start',type=int,default=85580)
p.add_argument('--target',type=int,default=450580)
p.add_argument('--require-complete',action='store_true',help='Exit nonzero unless every requested day has a matched audited report/save pair')
args=p.parse_args()
if args.release_dir:
 if args.pairs:p.error("Use either explicit report/save pairs or --release-dir")
 root=args.release_dir
 reports=sorted(root.glob("ACTUAL_1000_SEGMENT_*.json"))
 reports=[x for x in reports if not x.name.endswith(".save.json")]
 candidates=reports+list(root.glob("LOCAL_ACTUAL_1000.segment_*.json"))+[root/"LOCAL_ACTUAL_1000.checkpoint.json",root/"LOCAL_ACTUAL_1000.previous.json"]
 possible=[]
 for r in candidates:
  if r.name.endswith(".save.json") or not r.is_file():continue
  sv=r.with_name(r.name.removesuffix(".json")+".save.json")
  if not sv.is_file():continue
  try:
   rec=json.loads(r.read_text());snapshot=json.loads(sv.read_text())
   if rec["end_day"]==snapshot["day"] and rec["extended_goal_days"]==snapshot["extended_goal_days"]:possible.append((int(rec["start_day"]),int(rec["end_day"]),r,sv))
  except (ValueError,KeyError):continue
 cursor=args.start
 while cursor<args.target:
  options=[x for x in possible if x[0]==cursor and cursor<x[1]<=args.target]
  if not options:break
  _,cursor,r,sv=max(options,key=lambda x:x[1])
  args.pairs.extend([str(r),str(sv)])
assert args.pairs and len(args.pairs)%2==0
end=args.start
previous=None
continuous=True
worst=0.0
regional_min={}
regional_days=0
threshold_failures=0
regional_unknown=0
for report,save in zip(args.pairs[::2],args.pairs[1::2]):
 r=json.loads(pathlib.Path(report).read_text());s=json.loads(pathlib.Path(save).read_text())
 assert r['start_day']==end,(r['start_day'],end)
 assert r['end_day']==s['day'] and r['end_day']>r['start_day']
 assert r['end_day']<=args.target
 assert r['extended_goal_days']==s['extended_goal_days']
 population=sum(x['pop'] for x in s['regions'])
 assert abs(sum(s['accounts'].values()))<=max(.001,abs(s['cash'])*1e-9)
 assert abs(s['accounts']['Cash']-s['cash'])<=max(.001,abs(s['cash'])*1e-9)
 for x in s['regions']:
  assert all(math.isfinite(i) and i>=-.001 for i in x['inventory'].values()),x['id']
  assert all(math.isfinite(i) and i>=-.001 for i in x['reserves'].values()),x['id']
 assert all(math.isfinite(v) and v>=-.001 for v in s['market_reserves'].values())
 assert not r['invariant_issues'],r['invariant_issues']
 if previous is not None:
  continuous &= int(s['extended_goal_days'])==int(previous['extended_goal_days'])+int(r['end_day'])-int(r['start_day'])
 continuous &= all(float(r['min_after_target'][g])>=.999 for g in ('food','water','power')) and float(r['worst_waste'])<.10
 worst=max(worst,float(r['worst_waste']))
 for x in s['regions']:
  if 'cohorts' in x:
   assert all(math.isfinite(v) and v>=0 for v in x['cohorts'].values()),x['id']
   assert abs(sum(x['cohorts'].values())-x['pop'])<=max(.001,x['pop']*1e-9),x['id']
  if 'private' in x:
   b=x['private']; assert abs(b['reserves']+b['loans']-b['household']-b['business']-b['equity'])<=max(.001,b['reserves']*1e-8)
   assert 0<=x['aquifer']<=x['aquifer_capacity']+.001 and 0<=x['heat_stock_mwh']<=x['heat_capacity_mwh']+.001
 if r.get('regional_minimum_daily_coverage'):
  regional_days+=int(r['end_day'])-int(r['start_day'])
  threshold_failures+=int(r.get('threshold_failure_days',0))
  for region,metrics in r['regional_minimum_daily_coverage'].items():
   for k,v in metrics.items():
    assert math.isfinite(v) and 0<=v<=1.00000001
    regional_min.setdefault(region,{})[k]=min(regional_min.get(region,{}).get(k,1.0),v)
 else:regional_unknown+=int(r['end_day'])-int(r['start_day'])
 previous=s
 end=s['day']
 print(f'{report} — days {r["start_day"]}–{end}, pop {population:,.0f}; minimum essential coverage {r["min_after_target"]}; longest extended {r["longest_extended"]}; peak waste {r["worst_waste"]:.4%}')
print(f'Completed {(end-args.start)/365:.3f} of {(args.target-args.start)/365:.3f} requested years; final day {end}, target {args.target}.')
print('FULL TARGET REACHED' if end>=args.target else 'INCOMPLETE CHECKPOINT')
print('Current qualifying days (may include inherited prior streak): ',s['extended_goal_days'])
print('No recorded threshold interruption between delivered segment saves:',continuous)
print(f'Peak daily modeled waste pressure across all segments: {worst:.4%}')

print(f'Regional daily extrema monitored across {regional_days:,} days; older reports without these extrema: {regional_unknown:,} days.')
for i,metrics in sorted(regional_min.items()):print(f'  region {i}: '+', '.join(f'{g}={v:.6%}' for g,v in metrics.items()))
if regional_days:print('Global threshold-failure days on enhanced reports:',threshold_failures)
if args.require_complete and end!=args.target:raise SystemExit(2)
