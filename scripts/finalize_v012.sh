#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
prefix="${1:?Specify actual matched checkpoint prefix}"
log="${2:?Specify actual Godot run log}"
GODOT="${GODOT_BIN:-godot}"
python3 - "$prefix" "$log" <<'PY'
import json,sys,re,shutil,hashlib
from pathlib import Path
prefix=Path(sys.argv[1]);log=Path(sys.argv[2])
r=Path(str(prefix)+'.checkpoint.json');s=Path(str(prefix)+'.checkpoint.save.json')
a=json.loads(r.read_text());b=json.loads(s.read_text())
assert a['end_day']==b['day']==1910580 and a['extended_goal_days']==b['extended_goal_days']
assert not a['invariant_issues'] and 'FINAL ' in log.read_text()
assert 'exact_state' in b and len(b['operating_cache'])==8
d=Path('docs/endurance_v012');n=1+max(int(p.stem.split('_')[1]) for p in d.glob('SEGMENT_*.json') if not p.name.endswith('.save.json'))
name='SEGMENT_%02d'%n
for old in d.glob('SEGMENT_*.json'):
 if old.name.endswith('.save.json'):continue
 q=json.loads(old.read_text())
 if q['end_day']==1910580:
  assert old.read_bytes()==r.read_bytes(),'Conflicting target segment already archived'
  name=old.stem;break
for source,suffix in [(r,'.json'),(s,'.save.json'),(log,'.log')]:shutil.copy2(source,d/(name+suffix))
shutil.copy2(s,'game/data/actual_v012_checkpoint.json')
PY
python3 scripts/audit_v012.py --require-complete --manifest docs/ACTUAL_V012_MANIFEST.json >docs/ACTUAL_V012_AUDIT.txt
python3 scripts/report_v012.py
sha256sum -c docs/V012_FINAL_SIM_SOURCE_SHA256.txt
grep -q 'V012 RENDER PREBETA' docs/TEST_V012_FINAL_REGRESSION.log
grep -q 'V012 TEST 0 failure' docs/TEST_V012_FINAL_REGRESSION.log
grep -q 'V012 guided tutorial: all five steps completed' docs/TEST_V012_TUTORIAL_SMOKE.log
grep -q 'V012 PLAYER SAVE PASS' docs/TEST_V012_PLAYER_SAVE.log
if grep -qE 'SCRIPT ERROR|ERROR:|^FAIL ' docs/TEST_V012_FINAL_REGRESSION.log docs/TEST_V012_TUTORIAL_SMOKE.log;then echo "Regression errors";exit 1;fi
python3 scripts/export_v012_timeline.py
python3 scripts/render_endurance_chart_v012.py
"$GODOT" --headless --path game --editor --import --quit >docs/TEST_V012_IMPORT.log 2>&1
"$GODOT" --headless --path game --export-pack "Windows Desktop" "$PWD/dist/The_Race_to_Feed_the_World.pck" >docs/TEST_V012_EXPORT_PACK.log 2>&1
"$GODOT" --headless --main-pack "$PWD/dist/The_Race_to_Feed_the_World.pck" -- --smoke-test >docs/TEST_V012_PCK_SMOKE.log 2>&1
"$GODOT" --headless --main-pack "$PWD/dist/The_Race_to_Feed_the_World.pck" -- --v012-checkpoint-smoke-test >docs/TEST_V012_PCK_MATURE.log 2>&1
grep -q 'BENCHMARK UI OK: day=1910580' docs/TEST_V012_PCK_MATURE.log
grep -q 'SMOKE UI OK' docs/TEST_V012_PCK_SMOKE.log
grep -q 'V012 guided tutorial: all five steps completed' docs/TEST_V012_PCK_SMOKE.log
if grep -qE 'SCRIPT ERROR|ERROR:|Parse Error' docs/TEST_V012_PCK_SMOKE.log docs/TEST_V012_PCK_MATURE.log; then echo 'UI test errors';exit 1;fi
python3 - <<'PY2'
from pathlib import Path
p=Path('docs/STEAM_BETA_READINESS.md')
s=p.read_text().replace('- [ ] Complete actual fifth millennium audit, final PCK verification and regression; attach measured reports.','- [x] Complete actual fifth millennium audit, final PCK verification and regression; measured reports attached.')
p.write_text(s)
PY2
python3 scripts/beta_preflight.py --json docs/STEAM_BETA_PREFLIGHT.json >docs/STEAM_BETA_PREFLIGHT.txt
sha256sum dist/The_Race_to_Feed_the_World.pck game/data/actual_v012_checkpoint.json docs/ACTUAL_V012_MANIFEST.json >docs/V012_RELEASE_SHA256.txt
python3 scripts/package_v012.py "${3:-$PWD/../../The Race to Feed the World - v0.12.0.zip}" --require-complete
cat docs/ACTUAL_V012_AUDIT.txt
