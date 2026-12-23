#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT_BIN:-godot}"
if [[ -x /Applications/Godot.app/Contents/MacOS/Godot && -z "${GODOT_BIN:-}" ]]; then
 GODOT=/Applications/Godot.app/Contents/MacOS/Godot
fi
"$GODOT" --headless --path game --editor --import --quit
mkdir -p docs
AUTOPLAY_DAYS=80300 AUTOPLAY_OUTPUT="$PWD/docs/LOCAL_VICTORY_TEST.json" \
 "$GODOT" --headless --path game --script res://tests/victory_test.gd
