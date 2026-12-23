# v0.13.0 endurance and compatibility

The earlier v0.13 development preview ran continuously from the archived v0.12 world at day 1,910,580 through day 2,275,580 with elections enabled. This took 6,455.773 seconds. The 365,000 daily steps cover 1,000 additional years. All 1,000 annual observations have empty flag lists. The run ended with 9,490,781,326 residents, rounded to the nearest person, and an 887,535-day qualifying streak, including 522,535 inherited days. There were zero threshold failures and zero invariant flags.

The simulation was already running when the new city tools and scheduled freight were added. A separate Godot 4.8 compatibility run with the updated game advanced the finished save to day 2,275,945 without threshold failures or invariant issues. This extra year is excluded from the archived result. The simulation does not exercise physical trackpad input, audio playback or Mac GPU performance.

## Reproduce the audit

Run `python3 scripts/audit_v012.py --v013 --require-complete` from the repository root. The [report and annual log](endurance_v013/) correspond to the [playable save](../game/data/actual_v013_checkpoint.json). The [manifest](ACTUAL_V013_MANIFEST.json) records hashes and extrema. See the [audit output](ACTUAL_V013_AUDIT.txt) for regional results.

Run `bash scripts/test_game.sh` with Godot 4.8 to check the game and render all eight checkpoint regions headlessly.
