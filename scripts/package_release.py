#!/usr/bin/env python3
"""Package current audited game source, portable PCK, original assets and reports."""
from pathlib import Path
import argparse, zipfile, json
p=argparse.ArgumentParser();p.add_argument('output',type=Path);p.add_argument('--require-complete',action='store_true')
a=p.parse_args()
root=Path(__file__).resolve().parents[1]
m=json.loads((root/'docs/ACTUAL_V090_MANIFEST.json').read_text())
snapshot=json.loads((root/'game/data/actual_v090_checkpoint.json').read_text())
assert m['end']==snapshot['day'],'in-game checkpoint differs from audited release data'
if a.require_complete:assert m['complete'] and m['end']==815580
def allowed(path):
 rel=path.relative_to(root)
 return path.is_file() and not any(x in {'work','.godot','.git','__pycache__','target'} for x in rel.parts) and not path.name.endswith('.tmp')
with zipfile.ZipFile(a.output,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=6) as archive:
 for path in sorted(root.rglob('*')):
  if allowed(path):archive.write(path,str(Path('The_Race_to_Feed_the_World_v0_9_0')/path.relative_to(root)))
with zipfile.ZipFile(a.output) as archive:
 assert archive.testzip() is None
 assert any(p.endswith('/game/data/actual_v090_checkpoint.json') for p in archive.namelist())
 print('Package verified:',len(archive.namelist()),'files',a.output.stat().st_size,'bytes; actual audited final day',m['end'])
