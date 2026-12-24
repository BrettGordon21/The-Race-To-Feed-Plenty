#!/usr/bin/env bash
# Wait for the existing runner. Never restart or truncate a simulation.
set -eu
cd "$(dirname "$0")/.."
root="${1:-dist/release_v016}"
dest="${2:-dist/preview-v016}"
mkdir -p "$dest"
while ! test -s "$root/summary.json"; do
    if ! pgrep -f "^python3 scripts/endurance_v016.py $root" >/dev/null; then
        echo "No active runner and no summary. Inspect the engine logs."
        exit 1
    fi
    sleep 60
done
python3 scripts/archive_v016.py "$root" "$dest/FeedWorld-evidence-v016.zip"
cp "$root/summary.json" "$dest/summary.json"
