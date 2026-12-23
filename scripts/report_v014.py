"""Render a standalone public report from the audited simulation evidence."""
from pathlib import Path
import json, gzip, re, sys
from matrix_v014 import worlds
base=Path('docs/endurance_v014')
labels=['Continuation','New civilization','Food restrictions','Renewable electricity','Water scarcity','Extreme hazards','Credit squeeze','10B admissions','Permanent containment','Trade restrictions']
descriptions=[
    'Balanced management continues from the previous release.',
    'Starts with eight empty settlements. Early days below the population goal count as nonqualifying.',
    'Daily external food supply limited to 10% of usual market capacity.',
    'Electricity generation limited to solar, wind, hydro, hybrid and geothermal sources.',
    'Natural recharge reduced by 95% and freshwater withdrawal requests limited to 25%.',
    'An extra random disaster strikes a rotating region every 30 days.',
    'Private credit capped at 0.5 at the beginning of each day. A narrower stress test than a full depression.',
    'An admission target of 10 billion. The common victory threshold stays at eight billion.',
    'Annual repository commissioning when free capacity falls below 10 million tonnes and funds allow.',
    'External market purchases constrained by a 90% reduction in daily supplies.']
meta=json.loads((base/'matrix.json').read_bytes())
data=[]
anchor=json.loads(Path('game/data/actual_v013_checkpoint.json').read_bytes())
for i,world in enumerate(worlds):
    if i:
        read=lambda name:gzip.decompress((base/world/(name+'.gz')).read_bytes())
        save=json.loads(read('report.save.json'))
        log=read('engine.log').decode()
    else:
        save=json.loads(Path('game/data/actual_v014_checkpoint.json').read_bytes())
        log=(base/'SEGMENT_01.log').read_text()
    v=meta['results'][world]
    rows=[]
    for line in log.splitlines():
        if line.startswith('YEAR '):
            parts=line.split()
            rows.append([round(float(parts[k])*scale,5) for k,scale in [(5,1e-9),(7,100),(9,100),(11,100),(13,100)]])
    assert len(rows)==v['years']
    civic=save['outlook']['civic']
    data.append(dict(label=labels[i],desc=descriptions[i],rows=rows,days=v['threshold_failure_days'],
        sites=v['constructed'],upgrades=v['upgrade_orders'],blocked=v['blocked'],
        hazard=save['hazard_count']-(0 if i==1 else anchor['hazard_count']),
        surface=sum(r['reserves']['freshwater'] for r in save['regions']),
        aquifer=sum(r['aquifer'] for r in save['regions']),sealed=civic['sealed'],waiting=save['hazardous_stored'],
        minima=[100*v['min_'+g] for g in ('food','water','power')]))
assert sum(len(d['rows']) for d in data)==4000
target=Path(sys.argv[1])
target.write_text(Path('scripts/report_v014.html').read_text().replace('__DATA__',json.dumps(data,separators=(',',':'))).replace('__REV__',meta['revision'][:8]))
