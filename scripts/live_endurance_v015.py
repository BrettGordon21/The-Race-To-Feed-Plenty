"""Read-only monitor for the v0.15 Godot runs. Publish an atomic progress page."""
from pathlib import Path
from datetime import datetime, timezone
import json, time, sys
from matrix_v015 import worlds
base, target=map(Path,sys.argv[1:3])
target.parent.mkdir(exist_ok=True,parents=True)
def refresh():
    rows=[]
    years=verified=issues=0
    for index,name in enumerate(worlds):
        folder=base/name
        count=1000 if index<2 else 500
        log=folder/'engine.log'
        data=log.read_text(errors='replace') if log.exists() else ''
        lines=[s for s in data.splitlines() if s.startswith('YEAR ') and ' FLAGS ' in s]
        n=len(lines)
        flags=data.count('ERROR')+sum(not s.endswith('FLAGS []') for s in lines)
        years+=n
        issues+=flags
        ok=(folder/'verified.json').is_file()
        verified+=ok
        status='Check log' if flags else 'Verified' if ok else 'Finalizing' if n==count else 'Started' if log.exists() else 'Queued'
        values=lines[-1].split() if n else None
        pop=f'{float(values[5])/1e9:.3f} B' if n else '—'
        food=f'{100*float(values[7]):.2f}%' if n else '—'
        rows.append(f'<tr><td>{name.replace("_"," ").title()}</td><td>{status}</td><td>{n:,} / {count:,}</td><td>{pop}</td><td>{food}</td></tr>')
    complete=(base/'summary.json').is_file()
    stamp=datetime.now(timezone.utc).strftime('%H:%M UTC · %d %b %Y')
    page=f'''<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
    <title>FeedWorld • Endurance progress</title>
    <style>body{{margin:4vw auto;padding:0 3vw;max-width:800px;background:#102328;color:#e1f3eb;font:16px/1.5 system-ui}}h1{{font-size:clamp(24px,5vw,40px);margin:12px 0}}small,th{{color:#94d4b5}}progress,table{{width:100%;accent-color:#83d9b1}}td,th{{padding:8px 2px;text-align:right;border-bottom:1px solid #284348}}td:first-child,th:first-child{{text-align:left}}@media(max-width:600px){{table{{font-size:12px}}}}</style>
    <small>THE RACE TO FEED THE WORLD • v0.15.0</small>
    <h1>{years:,} / 10,000 years · {years/100:.1f}%</h1>
    <progress value="{years}" max="10000"></progress>
    <p>{verified} of 18 worlds verified · {issues} logged errors or invariant flags</p>
    <small>Snapshot at {stamp}. Reopen the workspace file to see the latest update.</small>
    <table><tr><th>Trial</th><th>Status</th><th>Years</th><th>Population</th><th>Food</th></tr>{''.join(rows)}</table>
    <p>Each row shows the latest recorded year end. Coverage can dip during a year. A verified world has passed the runner checks. The independent archive audit follows the last world.</p>'''
    temp=target.with_suffix('.tmp')
    temp.write_text(page)
    temp.replace(target)
    return complete
while not refresh():
    if '--once' in sys.argv:break
    time.sleep(60)
