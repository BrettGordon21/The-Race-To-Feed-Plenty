#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
prefix="${1:?Specify prefix of actual matched Godot checkpoint}"
status="${2:-checkpoint}"
dest=docs/endurance_v010/SEGMENT_09
cp "$prefix.checkpoint.json" "$dest.json"
cp "$prefix.checkpoint.save.json" "$dest.save.json"
python3 - "$dest.json" "$dest.save.json" <<'PY'
import json,sys
r=json.load(open(sys.argv[1]));s=json.load(open(sys.argv[2]))
assert r['end_day']==s['day'] and r['extended_goal_days']==s['extended_goal_days']
PY
cp "$dest.save.json" game/data/actual_v010_checkpoint.json
flags=()
if [[ "$status" == complete ]]; then flags=(--require-complete); fi
python3 scripts/audit_v010.py "${flags[@]}" --manifest docs/ACTUAL_V010_MANIFEST.json >docs/ACTUAL_V010_AUDIT.txt
python3 scripts/report_v010.py
python3 scripts/export_v010_timeline.py
cat docs/ACTUAL_V010_AUDIT.txt
