"""Render a standalone public report from the audited simulation evidence."""
from pathlib import Path
import json, gzip, re, sys
from matrix_v015 import worlds
base=Path('docs/endurance_v015')
labels=['Continuation','Founding','Food embargo','Trade embargo','Reserve policy','Renewables','Water rationing','Climate shocks','Blackouts','Depression','Debt crisis','12B target','15B target','Containment','Aging','Closed borders','Freight','Combined hazards']
descriptions=[
    'Balanced management continues from the previous release.',
    'Starts with eight settlements. The population goal applies from the first day.',
    'External food purchases are suspended.',
    'All external market purchases are suspended.',
    '180 days of target reserves with expanded farm investment. Imports remain available.',
    'Electricity limited to solar, wind, hydro, hybrid and geothermal sources.',
    'Recharge reduced by 95% and freshwater withdrawals limited to 25%.',
    'Paired drought and heat waves every 60 days.',
    'Blackouts and random disasters rotate every 30 days.',
    'Lower demand and a daily credit ceiling.',
    'Initial borrowing and recurring annual refinancing losses.',
    'Population policy targets 12 billion. Victory still uses eight billion.',
    'Population policy targets 15 billion. Victory still uses eight billion.',
    'Larger repository buffer and faster isolation.',
    '30% of working-age adults retire at the start.',
    'External immigration stops. Internal migration remains available.',
    'Eight additional scheduled routes carry manufactured goods.',
    'Three extra seeded disasters every 45 days.']
assert len(labels)==len(descriptions)==len(worlds)
meta=json.loads((base/'matrix.json').read_bytes())
data=[]
anchor=json.loads(Path('game/data/actual_v014_checkpoint.json').read_bytes())
for i,world in enumerate(worlds):
    if i:
        read=lambda name:gzip.decompress((base/world/(name+'.gz')).read_bytes())
        run=json.loads(read('report'))
        save=json.loads(read('report.save.json'))
        log=read('engine.log').decode()
    else:
        save=json.loads(Path('game/data/actual_v015_checkpoint.json').read_bytes())
        log=(base/'SEGMENT_01.log').read_text()
        run=json.loads((base/'SEGMENT_01.json').read_bytes())
    v=meta['results'][world]
    rows=[]
    for line in log.splitlines():
        if line.startswith('YEAR '):
            parts=line.split()
            rows.append([round(float(parts[k])*scale,5) for k,scale in [(5,1e-9),(7,100),(9,100),(11,100),(13,100)]])
    assert len(rows)==v['years']
    civic=save['outlook']['civic']
    data.append(dict(label=labels[i],desc=descriptions[i],rows=rows,days=v['threshold_failure_days'],
        low=v['minimum_population'],high=v['peak_population'],target={'growth12':12,'growth15':15}.get(world),
        arrivals=v['arrivals'],poverty=run['maximum_poverty']*100,waste=run['worst_waste']*100,
        research=v['research'],farms=v['farm_districts'],shipments=v['shipments'],losses=v['lost'],
        imports=v['imports_t']-(0 if i==1 else anchor['outlook']['civic']['total_imports']),
        sites=v['constructed'],upgrades=v['upgrade_orders'],blocked=v['blocked'],
        hazard=save['hazard_count']-(0 if i==1 else anchor['hazard_count']),
        surface=sum(r['reserves']['freshwater'] for r in save['regions']),
        aquifer=sum(r['aquifer'] for r in save['regions']),sealed=civic['sealed'],waiting=save['hazardous_stored'],
        minima=[100*v['min_'+g] for g in ('food','water','power')]))
assert sum(len(d['rows']) for d in data)==10000
target=Path(sys.argv[1])
target.write_text(Path('scripts/report_v015.html').read_text().replace('__DATA__',json.dumps(data,separators=(',',':'))).replace('__REV__',meta['revision'][:8]))
