# Reproducing the v0.10 release checks

Run commands from the extracted release directory, with Godot 4.8 and Python 3 installed. Scripted tests use miniature or regional aggregate fixtures; no output is sent to a server.

## Strict final lineage audit
    python3 scripts/audit_v010.py --require-complete
Checks immutable v0.9 anchor, segment day continuity, population/site boundaries, finite inventories, balanced banks/enterprise accounts, central/regional fiscal reconciliation, interregional migration and trade-payable totals, scheduled capacity, daily regional minima, and preserved-food mass.

## Complete scripted regression
    bash scripts/test_game.sh
Runs legacy and new physical, finance, construction, policy, visual traffic, graphics profiling, save/reload, and one-year autoplay cases.

## Reproduce independent emergency tests
The pre-depot scenario report is preserved from the development engine before the emergency depot fix. The revised fixture has undergone 10 actual simulated years of paid depot construction and replenishment. The severe test cuts imports for 14 days, imposes a bank asset loss and removes remaining external crude/gas.
    STRESS_START="$PWD/docs/v010_replays/STRESS_RESERVE_START.json" STRESS_OUT="$PWD/stress_replay" godot --headless --path game --script res://tests/stress_v010.gd
To test exhaustion rather than just resilience, cut imports for 45 days:
    STRESS_START="$PWD/docs/v010_replays/STRESS_RESERVE_START.json" STRESS_OUT="$PWD/embargo_replay.json" godot --headless --path game --script res://tests/extreme_reserve_v010.gd
Neither test is added to the continuous millennium. Both can have legitimate gameplay shortages; stock and account invariant violations are defects.

## Fresh world simulation
    AUTOPLAY_DAYS=25550 AUTOPLAY_ELECTIONS=1 AUTOPLAY_CHECKPOINT_YEARS=5 AUTOPLAY_OUTPUT="$PWD/fresh_replay" godot --headless --path game --script res://tests/long_test.gd
25,550 actual daily steps, 70 years; growth is not injected. For another full millennium change the days to 365000.

## Optional native Rust
Install Rust separately, then run scripts/build_rust.sh (or build_rust_windows.bat). Native command outputs are cross-checked against the Godot implementations before use. Native compiler was unavailable during this release. Fallback tests are in the Godot regression.

## Graphics
The two preview images were rendered offline from the original playable game's demonstration terrain and asset geometry, not from a stock image or generative concept. The source provides live graphical controls. Headless tests check geometry, scene boot, all region maps, red/green signal behavior, bounded rain, and one-parcel refresh; they don't measure actual GPU frame rate. Asset variants can be regenerated with:
    RACE_ASSET_OUTPUT="$PWD/assets/3d" godot --headless --path game --script res://tests/export_assets.gd

## Save/reload reproducibility
    python3 scripts/test_resume_v010.py
Compares 365 actual uninterrupted daily steps against a split and reloaded run. Tests exact day, RNG, maintenance order/completion counters, victory streak and cash/stock tolerance; log text and JSON bytes can differ because a new director session has a new start notice.
