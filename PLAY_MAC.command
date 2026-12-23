#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
ROOT="$PWD"
GODOT="${GODOT_BIN:-}"
if [[ -z "$GODOT" ]]; then
  if [[ -x /Applications/Godot.app/Contents/MacOS/Godot ]]; then GODOT=/Applications/Godot.app/Contents/MacOS/Godot
  elif [[ -x "$HOME/Applications/Godot.app/Contents/MacOS/Godot" ]]; then GODOT="$HOME/Applications/Godot.app/Contents/MacOS/Godot"
  elif command -v godot >/dev/null 2>&1; then GODOT="$(command -v godot)"
  elif command -v godot4 >/dev/null 2>&1; then GODOT="$(command -v godot4)"
  else
    echo "Install the standard Godot 4 editor at https://godotengine.org/download/ and put Godot.app in Applications."
    echo "Then run this launcher again, or import game/project.godot inside Godot."
    read -r -p "Press Return to close."
    exit 1
  fi
fi
if [[ -x "$ROOT/rust-core/target/release/race-feed-core" ]]; then export RACE_FEED_RUST="$ROOT/rust-core/target/release/race-feed-core"; fi
"$GODOT" --headless --path "$ROOT/game" --editor --import --quit
exec "$GODOT" --path "$ROOT/game" -- "$@"
