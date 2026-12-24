#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
engine="${GODOT_BIN:-godot}"
dest="${1:-$PWD/dist/preview-v016}"
mkdir -p "$dest"
dest="$(cd "$dest" && pwd)"
pack="FeedWorld-v0.16.0.pck"
"$engine" --headless --path game --editor --import --quit
"$engine" --headless --path game --export-pack macOS "$dest/$pack"
"$engine" --headless --main-pack "$dest/$pack" -- --preview-profile --smoke-test
cp scripts/play_preview_mac.command "$dest/PLAY_MAC.command"
cp docs/CONTROLS_V016.md "$dest/README.md"
cd "$dest"
python3 -m zipfile -c FeedWorld-v0.16.0-Mac.zip PLAY_MAC.command "$pack" README.md
python3 -m zipfile -t FeedWorld-v0.16.0-Mac.zip
