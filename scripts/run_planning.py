#!/usr/bin/env python3
"""Compile and run the reduced native daily stress-screening model; not the Godot engine."""
import argparse, json, pathlib, subprocess, tempfile
p=argparse.ArgumentParser()
p.add_argument('save',type=pathlib.Path)
p.add_argument('--years',type=int,default=500)
p.add_argument('--seed',type=int,default=718216)
p.add_argument('--output',type=pathlib.Path,default=pathlib.Path('docs/PLANNING_500.csv'))
a=p.parse_args()
base=pathlib.Path(__file__).resolve().parents[1]
s=json.loads(a.save.read_text()); buildings={b['id']:b for b in json.loads((base/'game/data/buildings.json').read_text())}; market=json.loads((base/'game/data/external_market.json').read_text()); geo=json.loads((base/'game/data/regions.json').read_text())
import math
def land_count(g):
 return sum(not (g['terrain']=='coastal' and x>=17+int(1.4*math.sin(y*.7))) and not(g['terrain']=='river' and x==13+int(1.6*math.sin(y*.43))) and not(g['terrain']=='mountain' and y<3+int(2*math.sin(x*.6))) for x in range(20) for y in range(20))
r=s['market_reserves']; lines=[' '.join(map(str,[r['uranium'],s['cash'],r['aggregate'],r['iron_ore'],r['copper_ore']])), ' '.join(str(market['daily'][g]) for g in ['staple','produce','protein','food_oil'])]
for region in s['regions']:
 cap={};gen={};inputs={};stats=region['stats'];inv=region['inventory']
 for t in region['tiles'].values():
  if t['remaining']>0 and not t.get('upgrade_pending'):continue
  d=buildings[t['id']];l=t['level']*t['condition']
  for k in ['housing','grid','intertie','storage','pipe','reservoir','landfill','disposal']:
   cap[k]=cap.get(k,0)+d.get(k,0)*(t['level'] if k=='landfill' else l)
  if 'generation'in d:gen[t['id']]=gen.get(t['id'],0)+d['generation']*d['capacity_factor']*l
  if t['id'] in ['recycle','circular_sort','compost','ewaste','ash_recovery']:
   for g,v in d['inputs'].items():inputs[g]=inputs.get(g,0)+v*l
 row=[region['pop'],cap['housing'],stats['demand'],cap['grid'],cap['intertie'],cap['storage'],region['grid_charge'],gen.get('solar',0),gen.get('wind',0),gen.get('geothermal',0)+gen.get('hydro',0),gen.get('closed_cycle',0)+gen.get('nuclear',0),stats['water_supply'],stats['water_reuse'],cap['pipe'],max(5e6,region['pop']*.3)+cap['reservoir'],inv['water'],stats['freight'],max(0,cap['landfill']-region.get('landfill_used',0)),cap['disposal'],inputs.get('solid_waste',0),inputs.get('residue',0),inputs.get('biowaste',0),inputs.get('e_waste',0),inv.get('residue',0),inv.get('tailings',0),inv.get('solid_waste',0),inv.get('biowaste',0),inv.get('e_waste',0),max(0,land_count(geo[int(region['id'])])-len(region['tiles']))]+[inv[g] for g in ['staple','produce','protein','food_oil']]
 lines.append(' '.join(map(str,row)))
a.output.parent.mkdir(parents=True,exist_ok=True)
with tempfile.TemporaryDirectory() as t:
 t=pathlib.Path(t); inputs=t/'input.txt';inputs.write_text('\n'.join(lines)+'\n'); exe=t/'century'
 subprocess.run(['c++','-O3','-std=c++17',str(base/'native-planner/century.cpp'),'-o',str(exe)],check=True)
 subprocess.run([str(exe),str(inputs),str(a.years),str(a.seed),str(a.output)],check=True)
