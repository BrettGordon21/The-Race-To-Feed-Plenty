#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
prefix="${1:?Specify actual matched checkpoint prefix}"
log="${2:?Specify actual Godot run log}"
GODOT="${GODOT_BIN:-godot}"
python3 - "$prefix" "$log" <<'PY'
import json,sys,re,shutil
from pathlib import Path
prefix=Path(sys.argv[1]);log=Path(sys.argv[2])
r=Path(str(prefix)+'.checkpoint.json');s=Path(str(prefix)+'.checkpoint.save.json')
a=json.loads(r.read_text());b=json.loads(s.read_text())
assert a['end_day']==b['day']==1545580 and a['extended_goal_days']==b['extended_goal_days']
assert not a['invariant_issues'] and 'FINAL ' in log.read_text()
assert 'exact_state' in b and len(b['operating_cache'])==8
d=Path('docs/endurance_v011');n=1+max(int(p.stem.split('_')[1]) for p in d.glob('SEGMENT_*.json') if not p.name.endswith('.save.json'))
name='SEGMENT_%02d'%n
for source,suffix in [(r,'.json'),(s,'.save.json'),(log,'.log')]:shutil.copy2(source,d/(name+suffix))
shutil.copy2(s,'game/data/actual_v011_checkpoint.json')
PY
python3 scripts/audit_v011.py --require-complete --manifest docs/ACTUAL_V011_MANIFEST.json >docs/ACTUAL_V011_AUDIT.txt
python3 scripts/report_v011.py
python3 scripts/export_v011_timeline.py
python3 scripts/render_endurance_chart_v011.py
"$GODOT" --headless --path game --editor --import --quit >docs/TEST_V011_IMPORT.log 2>&1
"$GODOT" --headless --path game --export-pack "Windows Desktop" "$PWD/dist/The_Race_to_Feed_the_World.pck" >docs/TEST_V011_EXPORT_PACK.log 2>&1
"$GODOT" --headless --main-pack "$PWD/dist/The_Race_to_Feed_the_World.pck" -- --smoke-test >docs/TEST_V011_PCK_SMOKE.log 2>&1
"$GODOT" --headless --main-pack "$PWD/dist/The_Race_to_Feed_the_World.pck" -- --v011-checkpoint-smoke-test >docs/TEST_V011_PCK_MATURE.log 2>&1
grep -q 'BENCHMARK UI OK: day=1545580' docs/TEST_V011_PCK_MATURE.log
grep -q 'SMOKE UI OK' docs/TEST_V011_PCK_SMOKE.log
if grep -qE 'SCRIPT ERROR|ERROR:|Parse Error' docs/TEST_V011_PCK_SMOKE.log docs/TEST_V011_PCK_MATURE.log; then echo 'UI test errors';exit 1;fi
python3 scripts/package_v011.py "${3:-$PWD/../../The Race to Feed the World - v0.11.0.zip}" --require-complete
cat docs/ACTUAL_V011_AUDIT.txt
