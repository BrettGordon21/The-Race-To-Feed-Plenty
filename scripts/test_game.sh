#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT_BIN:-godot}"
"$GODOT" --headless --path game --editor --import --quit
"$GODOT" --headless --path game --script res://tests/simulation_test.gd
"$GODOT" --headless --path game --script res://tests/utility_test.gd
"$GODOT" --headless --path game --script res://tests/v050_test.gd
"$GODOT" --headless --path game --script res://tests/v060_test.gd
"$GODOT" --headless --path game --script res://tests/v070_test.gd
"$GODOT" --headless --path game --script res://tests/v080_test.gd
"$GODOT" --headless --path game --script res://tests/v090_test.gd
"$GODOT" --headless --path game --script res://tests/v010_test.gd
"$GODOT" --headless --path game --script res://tests/reserve_v010_test.gd
"$GODOT" --headless --path game --script res://tests/visual_traffic_v010.gd
"$GODOT" --headless --path game --script res://tests/render_profile_v010.gd
"$GODOT" --headless --path game --script res://tests/build_v070_test.gd
"$GODOT" --headless --path game --script res://tests/scenario_v070_test.gd
"$GODOT" --headless --path game -- --smoke-test

"$GODOT" --headless --path game --script res://tests/autoplay_test.gd

"$GODOT" --headless --path game --script res://tests/v011_test.gd
"$GODOT" --headless --path game --script res://tests/render_profile_v011.gd

"$GODOT" --headless --path game --script res://tests/v012_test.gd
"$GODOT" --headless --path game --script res://tests/render_profile_v012.gd
"$GODOT" --headless --path game --script res://tests/player_save_v012.gd
"$GODOT" --headless --path game --script res://tests/controls_v013.gd -- --controls-smoke-test
"$GODOT" --headless --path game --script res://tests/city_v013.gd
"$GODOT" --headless --path game -- --v013-checkpoint-smoke-test
"$GODOT" --headless --path game --script res://tests/living_v014.gd
if [[ -f game/data/actual_v014_checkpoint.json ]]; then
  "$GODOT" --headless --path game -- --v014-checkpoint-smoke-test
fi
"$GODOT" --headless --path game --script res://tests/highways_v015.gd
if [[ -f game/data/actual_v015_checkpoint.json ]]; then
  "$GODOT" --headless --path game -- --v015-checkpoint-smoke-test
fi
"$GODOT" --headless --path game --script res://tests/recovery_v016.gd
"$GODOT" --headless --path game --script res://tests/transport_v016.gd
