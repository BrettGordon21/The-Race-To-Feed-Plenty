#!/usr/bin/env python3
"""Package current audited game source, portable PCK, original assets and reports."""
from pathlib import Path
import argparse, zipfile, json, hashlib
p=argparse.ArgumentParser();p.add_argument('output',type=Path);p.add_argument('--require-complete',action='store_true')
a=p.parse_args()
root=Path(__file__).resolve().parents[1]
m=json.loads((root/'docs/ACTUAL_V012_MANIFEST.json').read_text())
snapshot=json.loads((root/'game/data/actual_v012_checkpoint.json').read_text())
assert m['end']==snapshot['day'],'in-game checkpoint differs from audited release data'
assert hashlib.sha256((root/'game/data/actual_v012_checkpoint.json').read_bytes()).hexdigest()==m['segments'][-1]['save_sha256']
if a.require_complete:
 assert m['complete'] and m['end']==1910580 and m['ticks']==365000
 assert 'BENCHMARK UI OK: day=1910580' in (root/'docs/TEST_V012_PCK_MATURE.log').read_text()
 assert 'SMOKE UI OK' in (root/'docs/TEST_V012_PCK_SMOKE.log').read_text()
def allowed(path):
 rel=path.relative_to(root)
 return path.is_file() and not any(x in {'work','.godot','.git','__pycache__','target'} for x in rel.parts) and not path.name.endswith('.tmp')
with zipfile.ZipFile(a.output,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=6) as archive:
 for path in sorted(root.rglob('*')):
  if allowed(path):archive.write(path,str(Path('The_Race_to_Feed_the_World_v0_12_0')/path.relative_to(root)))
with zipfile.ZipFile(a.output) as archive:
 assert archive.testzip() is None
 names=archive.namelist()
 ck=next(p for p in names if p.endswith('/game/data/actual_v012_checkpoint.json'))
 assert hashlib.sha256(archive.read(ck)).hexdigest()==m['segments'][-1]['save_sha256']
 assert sum(p.endswith('.glb') and '/assets/3d/' in p for p in names)==270
 assert sum(p.endswith('.glb') and '/assets/actors/' in p for p in names)==11
 assert any(p.endswith('/dist/The_Race_to_Feed_the_World.pck') for p in names)
 print('Package verified:',len(archive.namelist()),'files',a.output.stat().st_size,'bytes; actual audited final day',m['end'])
