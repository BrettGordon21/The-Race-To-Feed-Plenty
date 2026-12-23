#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
GODOT="${GODOT_BIN:-/Applications/Godot.app/Contents/MacOS/Godot}"
if [[ ! -x "$GODOT" ]]; then GODOT="${GODOT_BIN:-godot}"; fi
mkdir -p docs
SOURCE="res://data/actual_1000_checkpoint.json"
OUT="$PWD/docs/LOCAL_ACTUAL_1000"
if [[ -f "$OUT.checkpoint.save.json" || -f "$OUT.previous.save.json" ]]; then SOURCE="$OUT.checkpoint.save.json";fi
echo "The original 1,000-year run began at day 85580 and ends at day 450580."
echo "Start/resume from $SOURCE. This runs the actual engine daily, not a planning model."
"$GODOT" --headless --path game --editor --import --quit
AUTOPLAY_START="$SOURCE" AUTOPLAY_TARGET_DAY=450580 AUTOPLAY_OUTPUT="$OUT" "$GODOT" --headless --path game --script res://tests/long_test.gd
echo "Final or checkpoint reports are in docs/LOCAL_ACTUAL_1000*."
