#!/usr/bin/env bash
# Internal release packaging helper; can audit the exact matched partial checkpoint
# if interrupted. Pass "complete" to require day 815580, never extrapolate.
set -euo pipefail
cd "$(dirname "$0")/.."
prefix="${1:?Specify the prefix of an actual matched Godot checkpoint}"
status="${2:-checkpoint}"
dest=docs/endurance_v090/SEGMENT_07
# Snapshot pair created atomically by the solver, copy and validate.
cp "$prefix.checkpoint.json" "$dest.json"
cp "$prefix.checkpoint.save.json" "$dest.save.json"
python3 - "$dest.json" "$dest.save.json" <<'PY'
import json,sys
r=json.load(open(sys.argv[1]));s=json.load(open(sys.argv[2]))
assert r['end_day']==s['day'] and r['extended_goal_days']==s['extended_goal_days']
PY
cp "$dest.save.json" game/data/actual_v090_checkpoint.json
flags=()
if [[ "$status" == complete ]]; then flags=(--require-complete); fi
python3 scripts/audit_v090.py "${flags[@]}" --manifest docs/ACTUAL_V090_MANIFEST.json >docs/ACTUAL_V090_AUDIT.txt
python3 scripts/report_v090.py
python3 scripts/export_endurance_timeline.py
cat docs/ACTUAL_V090_AUDIT.txt
