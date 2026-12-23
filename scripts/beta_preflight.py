#!/usr/bin/env python3
"""Offline release gate. Does not sign, publish, access Steam, or declare beta approval.
Run --require-private-beta only after independently verified native QA evidence exists.
"""
import argparse, hashlib, json, sys, zipfile
from pathlib import Path
root=Path(__file__).resolve().parents[1];d=root/'docs'
p=argparse.ArgumentParser();p.add_argument('--require-private-beta',action='store_true');p.add_argument('--json',type=Path);a=p.parse_args()
def read(file):return file.read_text() if file.is_file() else ''
def evidence(file,marker):return marker in read(d/file)
mfile=d/'ACTUAL_V012_MANIFEST.json'
m=json.loads(mfile.read_text()) if mfile.is_file() else {}
checkpoint=root/'game/data/actual_v012_checkpoint.json'
good_checkpoint=checkpoint.is_file() and m.get('complete') and m.get('ticks')==365000 and m.get('end')==1910580 and hashlib.sha256(checkpoint.read_bytes()).hexdigest()==m['segments'][-1]['save_sha256']
pack=root/'dist/The_Race_to_Feed_the_World.pck'
windows=root/'dist/The Race to Feed the World.exe'
mac=root/'dist/The Race to Feed the World macOS.zip'
def mac_bundle():
 if not mac.is_file():return False
 try:
  with zipfile.ZipFile(mac) as z:
   return z.testzip() is None and any('.app/Contents/MacOS/' in x and not x.endswith('/') for x in z.namelist())
 except (OSError,zipfile.BadZipFile):return False
def win_pe():
 if not windows.is_file():return False
 with windows.open('rb') as f:return f.read(2)==b'MZ'
checks=[
 ('Actual 365,000 daily tick lineage',bool(good_checkpoint),'Strict audit manifest and exact final checkpoint SHA256.'),
 ('Portable game pack and packaged fresh/mature UI smoke',pack.is_file() and evidence('TEST_V012_PCK_SMOKE.log','SMOKE UI OK') and evidence('TEST_V012_PCK_MATURE.log','BENCHMARK UI OK: day=1910580'),'Headless engine tests, not native graphics tests.'),
 ('Local save recovery',evidence('TEST_V012_PLAYER_SAVE.log','V012 PLAYER SAVE PASS'),'Staged save, interruption and previous-generation recovery.'),
 ('Windows native executable present',win_pe(),'Presence and file signature only; does not prove Windows execution.'),
 ('macOS native app bundle present',mac_bundle(),'Presence and archive integrity only; does not prove Mac execution/signing.'),
 ('Native GPU and installation QA',False,'Requires real external test devices and recorded human verification.'),
 ('Independent onboarding and beta playtest',False,'Requires owner and independent testers.'),
 ('Steam distribution and authorized private branch QA',False,'Requires owner account, App ID, SDK, actual client launch/update tests and authorization.'),
]
result={'version':'0.12.0','private_beta_ready':False,'gates':[dict(gate=k,state='PASS' if ok else 'PENDING',qualification=v) for k,ok,v in checks]}
for c in result['gates']:print(f"{c['state']:7s} {c['gate']}: {c['qualification']}")
print('Private Steam beta: NOT VERIFIED. Never use this script alone as publication approval.')
if a.json:a.json.write_text(json.dumps(result,indent=2)+'\n')
if a.require_private_beta:sys.exit(2)
