#!/usr/bin/env python3
"""Export the actual sampled engine history. No synthetic or interpolated days."""
import csv,json
from pathlib import Path
root=Path(__file__).resolve().parents[1]
d=root/'docs'
manifest=json.loads((d/'ACTUAL_V090_MANIFEST.json').read_text())
points={}
for segment in manifest['segments']:
 r=json.loads((d/'endurance_v090'/segment['report']).read_text())
 s=json.loads((d/'endurance_v090'/segment['save']).read_text())
 for sample in r['samples']:
  day=int(sample['day'])
  if day<segment['start_day'] or day>segment['end_day']:continue
  points[day]={k:sample.get(k,'') for k in ['population','food','water','power','poverty','cash_m','debt_m','housing','goal_days']}
  points[day]['record']='sampled_engine_day'
  points[day]['segment']=segment['report']
  if sample.get('regions'):
   points[day]['waste_pressure']=sum(z['pop']*z.get('waste_pressure',0) for z in sample['regions'])/max(1,sample['population'])
 pop=sum(z['pop'] for z in s['regions'])
 points[s['day']]={'population':pop,'food':sum(z['pop']*z['stats']['food'] for z in s['regions'])/max(1,pop),
                  'water':sum(z['pop']*z['stats']['water'] for z in s['regions'])/max(1,pop),
                  'power':sum(z['pop']*z['stats']['power'] for z in s['regions'])/max(1,pop),
                  'poverty':sum(z['pop']*z['stats']['poverty'] for z in s['regions'])/max(1,pop),
                  'waste_pressure':sum(z['pop']*z['stats']['waste_pressure'] for z in s['regions'])/max(1,pop),
                  'cash_m':s['cash'],'debt_m':s['debt'],'housing':sum(z['stats']['housing'] for z in s['regions']),
                  'goal_days':s['goal'],'record':'matched_snapshot','segment':segment['report']}
columns=['day','additional_year','record','segment','population','housing','food','water','power','poverty','waste_pressure','cash_m','debt_m','goal_days']
with (d/'ACTUAL_V090_TIMELINE.csv').open('w',newline='') as f:
 w=csv.DictWriter(f,fieldnames=columns);w.writeheader()
 for day,point in sorted(points.items()):w.writerow(dict(day=day,additional_year=(day-manifest['start'])/365,**point))
print('Exported',len(points),'actual sampled or matched-snapshot dates (no interpolation).')
