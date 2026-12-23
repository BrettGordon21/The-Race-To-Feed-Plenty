#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
engine="${GODOT_BIN:-godot}"
dest="${1:-$PWD/dist/preview-v013}"
mkdir -p "$dest"
dest="$(cd "$dest" && pwd)"
pack="FeedWorld-v0.13.0-dev.pck"
"$engine" --headless --path game --editor --import --quit
"$engine" --headless --path game --export-pack macOS "$dest/$pack"
"$engine" --headless --main-pack "$dest/$pack" -- --preview-profile --smoke-test
cp scripts/play_preview_mac.command "$dest/PLAY_MAC.command"
cp docs/CONTROLS_V013.md "$dest/README.md"
cd "$dest"
python3 -m zipfile -c FeedWorld-v0.13.0-dev-Mac.zip PLAY_MAC.command "$pack" README.md
python3 -m zipfile -t FeedWorld-v0.13.0-dev-Mac.zip
