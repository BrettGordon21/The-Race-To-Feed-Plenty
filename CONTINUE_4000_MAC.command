#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
GODOT="${GODOT_BIN:-/Applications/Godot.app/Contents/MacOS/Godot}"
if [[ ! -x "$GODOT" ]]; then GODOT="${GODOT_BIN:-godot}"; fi
mkdir -p docs/endurance_v011
SOURCE="res://data/actual_v010_checkpoint.json"
OUT="$PWD/docs/endurance_v011/LOCAL_ACTUAL_4000"
if [[ -f "$OUT.checkpoint.save.json" || -f "$OUT.previous.save.json" ]]; then SOURCE="$OUT.checkpoint.save.json"; fi
echo "Additional actual 1,000-year run: day 1180580 to day 1545580."
echo "Starting/resuming $SOURCE — this advances the playable engine once per day."
"$GODOT" --headless --path game --editor --import --quit
AUTOPLAY_START="$SOURCE" AUTOPLAY_TARGET_DAY=1545580 AUTOPLAY_OUTPUT="$OUT" AUTOPLAY_ELECTIONS=1 AUTOPLAY_CHECKPOINT_YEARS=5 "$GODOT" --headless --path game --script res://tests/long_test.gd
echo "Verify the lineage: python3 scripts/audit_v011.py --require-complete"
