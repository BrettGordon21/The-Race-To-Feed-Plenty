# The Race to Feed the World — v0.5.0
**Eight billion people. Finite resources. One future.**
Infinite Space Technologies

A playable original civilization-management prototype, spanning eight interdependent regions. This consolidated development release introduces prototypes across the 0.5–0.12 roadmap; it is not a finished commercial game or a scientifically validated model.

![Regional landscape — offline render from original project geometry](assets/Regional_Landscape_Preview.png)
![Street district — offline render from original project geometry](assets/Street_District_Preview.png)

## Play on your Mac or PC
1. Extract the ZIP into its own folder; keep your existing version separate.
2. Install standard Godot 4.8 (or set GODOT_BIN to your compatible executable).
3. Double-click PLAY_MAC.command on Mac or PLAY_WINDOWS.bat on PC. Mac Terminal alternative: `chmod +x PLAY_MAC.command && ./PLAY_MAC.command`. The game opens independently of the editor; Godot's runtime is still required.
4. Alternatively import game/project.godot in the Godot editor and run the project (F5).
5. A portable PCK is included in dist/; run it with a compatible Godot executable's --main-pack option.
6. For standalone .app or Windows .exe builds, install the exact matching Godot export templates (Editor -> Manage Export Templates), then run EXPORT_MAC.command / EXPORT_WINDOWS.bat, or Project -> Export -> Export Project. Native executables and signed installers are NOT included; target operating systems were not tested here.

## What's new
- 78 site types, 234 original 3D asset variants, expanded building details, rooftop greenery, vegetation and perspective street camera. Visuals are stylized 3D, not photorealistic.
- Circular sorting, residue recycling, repositories, waste shipments, research campuses, geothermal energy, speculative closed-cycle reactors; technology research, material and monetary costs, staged retrofit orders.
- Banking reserve account, modeled GDP and price index, inflation, interest, demographics, migration policy, optional elections and achievements. Financial measures are simplified public/regional indicators, not a complete banking or private-company economy.
- Mobility lab samples up to 180 individual trips on developed parcel links; limited edge capacity and queues. Regional freight and actual population movement remain aggregate; visible vehicles are illustrative.
- 12 scenario campaigns and seven alternative rule-based director strategies. No simultaneous AI rivals or multiplayer.
- 500/1,000-year autoplay targets and long-run reports, plus a separate compiled C++ screening tool and optional Rust kernel source. Rust not compiled in this environment.
- Explore original century world or extended test world in the main menu. Neither overwrites the local save slot unless you manually save.

## Gameplay
Time begins paused. Choose a mission or the guided tutorial. Select a building category/type, scale and building code, then click a vacant land parcel. Use Trade & stock if local stock is insufficient. Power, water, food and housing must remain in balance. Build the agricultural, forest, mining and industrial regions as well as the metropolitan core. Switch regions using the bottom tabs. Use Civilization to manage research, banking, migration, elections and view milestones. Use Policy for taxes, heating and rotation. Disasters are geographically weighted; drill scenarios are also available. The new advanced buildings depend on research and finite materials.

Controls: left click select/build; wheel, pinch, +/− zoom; right/middle drag pan; arrows pan; rotate or fit; Regional/District/Street camera; Space pause; Esc inspect; F5 save; F9 load. The street view is a perspective camera, not a first-person walk simulation. Your local save is shared by the game application; manually preserve any earlier save you want to keep before overwriting it.

## Autoplay and stress testing
Choose **Autoplay laboratory**, select a strategy and duration (365 days, 100 years, 500 years, or 1,000 years). Fresh world resets all eight maps to pioneers; Current world starts from your present game. Long runs use accelerated batches and can take a long time. Save before starting. Review the report and pause, resume or stop. For a true detailed engine run without rendering:
```bash
bash scripts/test_long.sh 500
bash scripts/test_long.sh 1000
bash scripts/test_long.sh 500 fresh
bash scripts/test_long.sh 500 res://data/extended_world.json
```
Windows: scripts/test_long_windows.bat 500 (optionally second argument fresh or a save path).
These scripts write checkpoints yearly and a final report when the run completes. The game engine uses 365 days per year. A full 500-year detailed run was not completed for this release. See docs/TEST_RESULTS.md for exact completed results.

Optional independent reduced planning screen (Python 3 + C++17 compiler):
```bash
python3 scripts/run_planning.py docs/ITERATION_1.save.json --years 500 --seed 718216 --output docs/my_planning_500.csv
python3 scripts/run_planning.py docs/ITERATION_1.save.json --years 1000 --seed 718216 --output docs/my_planning_1000.csv
```
This screens daily aggregate regional utilities, reserve/capacity depletion, model hazard shocks and paid expansion policies. It does NOT execute the detailed game, reproduce all construction/market/demographic dynamics, track poverty or prove in-game victory. All three 500-year final screening seeds passed; the 1,000-year screen failed. The source, final CSVs and intermediate failed trials are included.

## Simulation assumptions
Resources, dollar prices, nutrition categories, engineering capacities and future technologies use illustrative model coefficients rather than engineering-certified specifications. Imports represent external regions outside the playable maps; they have modeled quotas and reserve limits, not a self-contained planet. No game nutrition figures are personal dietary advice. Hazards and demographic behavior are synthetic. Save compatibility is tested for the included v0.4 benchmark. See docs/TEST_RESULTS.md for the scope of testing and docs/historical_v040 for the earlier release's records. 
