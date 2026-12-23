# Version 0.11.0 verification guide

## Continue the audited civilization
The immutable v0.10 checkpoint is in `game/data/actual_v010_checkpoint.json`, day 1,180,580. The new target is day 1,545,580. The supplied audit requires exactly 365,000 real engine steps, from successive matched engine reports and complete snapshots. It verifies population continuity, site count, logged annual milestones, conserved money and material, regional coverage, and current qualifying streak. Independent stress branches document limitations and are excluded from the actual millennium.

Run from the extracted game folder:

```sh
python3 scripts/audit_v011.py --require-complete
bash scripts/test_game.sh
```

With matching Godot 4.8 available, the source can start/resume a new independent continuation using `CONTINUE_4000_MAC.command` or `CONTINUE_4000_WINDOWS.bat`. The packaged archived segment reports are never overwritten. A local replay may take significant CPU time; its exact result can differ across development revisions. Do not confuse the independent replay with the archived lineage.

## Lossless player saves
v0.11 snapshots keep a normal readable JSON projection, live weekly operating cache (including pointers restored by tile keys), compressed exact Variant payload and SHA-256 of the original projection. The exact payload prevents parser roundoff and avoids a mid-cycle capacity rebuild. New saves are intentionally integrity-checked; do not edit the projection by hand. Prior releases' ordinary JSON checkpoints migrate through the named noncash opening reconciliation account.

The 365-day split/save/resume regression compares RNG state, renewal results, regional populations, inventories, all other model state, treasury cash and every public ledger account. Use:

```sh
python3 scripts/test_resume_v011.py --days 365
python3 scripts/test_resume_v011.py --days 1825
```

Both branches use real Godot ticks; the resumed branch has an extra autoplay log entry. File hashes need not match when logs differ. The public ledger stores exact cents as signed [millions, fractional cents] limbs (base 100,000,000); private ledgers and model prices remain floating point. Below-cutoff legacy public amounts are skipped.

## Independent stress branches
Report, save and log files in `docs/v011_replays/` retain the measured test results. To reproduce a five-year bank/import crisis from the stocked ten-year branch:

```sh
STRESS_START="$PWD/docs/v011_replays/CIVIL_SUPPLY_10Y.save.json" \
STRESS_MODE=combined STRESS_OUT="$PWD/replay_crisis" \
godot --headless --path game --script res://tests/stress_v011.gd
```

For the 130-day continuous import cutoff use `STRESS_MODE=embargo`. The 90-day reserve objective is finite. Population, money, recovery and disease are fictional model variables; this is not a real-world disaster plan.

## Visual and performance tests
```sh
godot --headless --path game --script res://tests/render_profile_v011.gd
godot --headless --path game -- --v011-checkpoint-smoke-test
```

The geometry/texture tests check identical cached resources, bounded terrain cache, indexed meshes, window emission and UI interactions. The packaged GLBs use the game's original procedural asset generator; offline Blender renders are demonstration previews, not direct screenshots from the audited mature save. No Mac/Windows GPU or FPS test was possible in this environment.
