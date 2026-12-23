#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
engine="${GODOT_BIN:-}"
if [[ -z "$engine" ]]; then
  for candidate in /Applications/Godot.app/Contents/MacOS/Godot "$HOME/Applications/Godot.app/Contents/MacOS/Godot"; do
    if [[ -x "$candidate" ]]; then engine="$candidate"; break; fi
  done
fi
if [[ -z "$engine" ]]; then engine="$(command -v godot || command -v godot4 || true)"; fi
if [[ -z "$engine" || ! -x "$engine" ]]; then
  echo "Install Godot 4.8 in Applications or set GODOT_BIN to the executable."
  exit 1
fi
case "$("$engine" --version)" in
  4.8.*) ;;
  *) echo "This preview requires Godot 4.8."; exit 1 ;;
esac
exec "$engine" --main-pack "$PWD/FeedWorld-v0.13.0-dev.pck" -- --preview-profile
