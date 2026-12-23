#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
GODOT="${GODOT_BIN:-/Applications/Godot.app/Contents/MacOS/Godot}"
if [[ ! -x "$GODOT" ]]; then echo "Install Godot 4.8 or set GODOT_BIN.";exit 1;fi
"$GODOT" --headless --path game --editor --import --quit
mkdir -p dist
"$GODOT" --headless --path game --export-release macOS "$PWD/dist/The Race to Feed the World macOS.zip"
echo "Export complete. Unzip the macOS package. Matching Godot export templates required."
