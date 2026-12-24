"""Publish last complete annual observations, independent of the simulation."""
import time, json, sys, datetime
from pathlib import Path
root,out=map(Path,sys.argv[1:3])
plan=json.loads((root/'plan.json').read_bytes())['jobs']
while True:
    rows=[]
    program=continuous=verified=errors=0
    for name,years,origin,trial,seed,policy in plan:
        folder=root/name
        file=folder/'engine.log'
        if not file.exists():continue
        text=file.read_text(errors='replace')
        records=[line for line in text.splitlines() if line.startswith('YEAR ') and ' FLAGS ' in line]
        n=len(records)
        err=text.count('ERROR')+sum(not line.endswith('FLAGS []') for line in records)
        errors+=err
        ok=(folder/'verified.json').is_file()
        verified+=ok
        if name=='eternal':continuous=n
        else:program+=n
        pop=f'{float(records[-1].split()[5])/1e9:.3f}B' if n else '—'
        status='Check log' if err else 'Verified' if ok else 'Pending verification' if n==years else 'Started'
        rows.append(f'<tr><td>{name.replace("_"," ").title()}</td><td>{status}</td><td>{n:,} / {years:,}</td><td>{pop}</td></tr>')
    stamp=datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%d %H:%M UTC')
    temp=out.with_suffix('.tmp')
    temp.write_text(f'''<!doctype html><html lang=en><meta charset=utf-8><meta name=viewport content="width=device-width,initial-scale=1">
<title>FeedWorld · v0.16 simulation progress</title>
<style>body{{background:#11242b;color:#f2efe4;font:16px/1.6 system-ui;max-width:850px;margin:auto;padding:4vw}}h2,small{{color:#9ce2be}}table,progress{{width:100%;accent-color:#58ceae}}td,th{{text-align:right;padding:6px;border-bottom:1px solid #41615d}}td:first-child,th:first-child{{text-align:left}}@media(max-width:600px){{table{{font-size:11px}}}}</style>
<small>THE RACE TO FEED THE WORLD · 0.16.0</small>
<h1>{program+continuous:,} of 24,600 years</h1>
<h2>Test program · {program:,} / 14,600</h2><progress max="14600" value="{program}"></progress>
<h2>Continuous civilization · {continuous:,} / 10,000</h2><progress max="10000" value="{continuous}"></progress>
<p>{verified} / 92 runs verified · {errors} error or flag records</p>
<p>Last observation at {stamp}. Reopen the workspace file for updates. Only complete annual records count. A technical pass can include a lost campaign.</p>
<table><tr><th>World</th><th>Status</th><th>Years</th><th>Population</th></tr>{''.join(rows)}</table></html>''')
    temp.replace(out)
    if '--once' in sys.argv or (root/'summary.json').exists():break
    time.sleep(60)
