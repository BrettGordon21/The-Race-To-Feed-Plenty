#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT_BIN:-godot}"
if [[ -x /Applications/Godot.app/Contents/MacOS/Godot && -z "${GODOT_BIN:-}" ]]; then GODOT=/Applications/Godot.app/Contents/MacOS/Godot; fi
YEARS="${1:-500}"
START="${2:-res://data/victory_world.json}"
if [[ "$START" == "fresh" ]]; then START=""; fi
"$GODOT" --headless --path game --editor --import --quit
mkdir -p docs
AUTOPLAY_DAYS="$((YEARS * 365))" AUTOPLAY_START="$START" AUTOPLAY_OUTPUT="$PWD/docs/LOCAL_LONG_${YEARS}" \
 "$GODOT" --headless --path game --script res://tests/long_test.gd
