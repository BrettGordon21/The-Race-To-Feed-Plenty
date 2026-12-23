#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT_BIN:-godot}"
if [[ -x /Applications/Godot.app/Contents/MacOS/Godot && -z "${GODOT_BIN:-}" ]]; then
 GODOT=/Applications/Godot.app/Contents/MacOS/Godot
fi
"$GODOT" --headless --path game --editor --import --quit
mkdir -p docs
AUTOPLAY_DAYS=36500 AUTOPLAY_OUTPUT="$PWD/docs/AUTOPLAY_100_YEAR_LOCAL_REPORT.json" \
 "$GODOT" --headless --path game --script res://tests/autoplay_test.gd
