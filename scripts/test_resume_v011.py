#!/usr/bin/env python3
"""Actual 365-day uninterrupted vs saved/reloaded run, using a mature fixture."""
import argparse, json, os, subprocess, tempfile, math, hashlib
from pathlib import Path
root=Path(__file__).resolve().parents[1]
p=argparse.ArgumentParser();p.add_argument('--days',type=int,default=365);p.add_argument('--output',type=Path);args=p.parse_args()
source=root/'docs/v011_replays/CIVIL_SUPPLY_10Y.save.json'
with tempfile.TemporaryDirectory(prefix='race_v011_resume_') as temp:
 base=Path(temp)
 def run(name,origin,duration):
  out=base/name
  env=os.environ|{'AUTOPLAY_START':str(origin),'AUTOPLAY_DAYS':str(duration),'AUTOPLAY_ELECTIONS':'1','AUTOPLAY_OUTPUT':str(out)}
  subprocess.run([os.environ.get('GODOT_BIN','godot'),'--headless','--path',str(root/'game'),'--script','res://tests/long_test.gd'],env=env,check=True,stdout=subprocess.DEVNULL)
  return Path(str(out)+'.save.json')
 full=run('full',source,args.days)
 half=args.days//2
 mid=run('half',source,half);split=run('split',mid,args.days-half)
 a=json.loads(full.read_text());b=json.loads(split.read_text())
 exact=['day','rng','debt','extended_goal_days','renewal_orders','renewal_completed','elections_held']
 assert all(a[k]==b[k] for k in exact)
 assert math.isclose(a['cash'],b['cash'],abs_tol=.001,rel_tol=1e-13)
 def residual(s):return sum(int(x[0])*100_000_000+int(x[1]) for x in s['fixed_ledger']['balances'].values())
 assert residual(a)==residual(b)==0
 cents_diff=max(abs((int(x[0])*100_000_000+int(x[1]))-(int(b['fixed_ledger']['balances'][k][0])*100_000_000+int(b['fixed_ledger']['balances'][k][1]))) for k,x in a['fixed_ledger']['balances'].items())
 largest_pop=max(abs(x['pop']-y['pop']) for x,y in zip(a['regions'],b['regions']))
 largest_stock=max(abs(x['inventory'][g]-y['inventory'][g]) for x,y in zip(a['regions'],b['regions']) for g in x['inventory'])
 assert largest_pop==0 and largest_stock==0 and cents_diff==0 and a['cash']==b['cash']
 differences=[k for k in a if k not in ('log','exact_state','exact_state_size','projection_sha256') and a[k]!=b[k]]
 assert not differences, differences
 assert all(x['stats'][g]==y['stats'][g] for x,y in zip(a['regions'],b['regions']) for g in ['food','water','power'])
 results={'days':args.days,'split_at':half,'exact_fields':{k:a[k] for k in exact},'cash_difference_m':a['cash']-b['cash'],'max_region_population_difference':largest_pop,'max_commodity_stock_difference_t':largest_stock,'full_sha256':hashlib.sha256(full.read_bytes()).hexdigest(),'resumed_sha256':hashlib.sha256(split.read_bytes()).hexdigest(),'full_public_residual_cents':residual(a),'resumed_public_residual_cents':residual(b),'max_account_integer_cents_difference':cents_diff,'other_top_level_projection_differences':differences,'status':'PASS'}
 print(json.dumps(results,indent=2))
 if args.output:args.output.write_text(json.dumps(results,indent=2)+'\n')
