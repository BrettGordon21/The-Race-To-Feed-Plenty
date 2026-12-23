#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
out="${AUTOPLAY_OUTPUT:-$PWD/dist/endurance_v013/run}"
mkdir -p "$(dirname "$out")"
source_save=res://data/actual_v012_checkpoint.json
if [[ -f "$out.checkpoint.save.json" || -f "$out.previous.save.json" ]]; then
    source_save="$out.checkpoint.save.json"
fi
AUTOPLAY_START="$source_save" AUTOPLAY_TARGET_DAY=2275580 AUTOPLAY_OUTPUT="$out" \
    AUTOPLAY_ELECTIONS=1 AUTOPLAY_CHECKPOINT_YEARS=5 \
    "${GODOT_BIN:-godot}" --headless --path game --script res://tests/long_test.gd
