# The Race to Feed the World
**Eight Billion People. Finite Resources. One Future.**

Infinite Space Technologies — desktop prototype v0.4.0

A playable original 3D, eight-region city and industrial management game. Your mission is to grow from the starter settlements to eight billion residents, supplying food, clean water, energy, employment and a durable economy. The objective is tracked continuously for 36,500 successful simulated days (100 game years).

![Updated regional landscape preview, rendered offline from the game geometry](assets/Regional_Landscape_Preview.png)

## Start playing

This delivery is **source and assets**, not a signed installer. Godot 4 is required to run/export it. The prototype was imported and smoke-tested with Godot 4.8 on Linux; macOS and Windows execution are intended through the cross-platform project but were not verified in this environment.

### Mac (including Apple Silicon)

1. Download the standard Godot 4 editor from **https://godotengine.org/download/**. Use a version compatible with your macOS version (4.8 was used to test this project).
2. Move Godot.app into Applications.
3. Extract this ZIP. Double-click `PLAY_MAC.command`. If macOS denies execution, open Terminal in the extracted directory and run `chmod +x PLAY_MAC.command && ./PLAY_MAC.command`.
4. Alternatively open Godot Project Manager, **Import**, select `game/project.godot`, open it, then press **F6** for the current main scene or **F5** to run the project.

### Windows PC

1. Download/extract standard Godot 4. Use the compatible 64-bit Windows build.
2. Copy the executable alongside `PLAY_WINDOWS.bat` as `Godot.exe`, or set GODOT_BIN to its absolute path.
3. Double-click `PLAY_WINDOWS.bat`. Alternatively use the Godot Project Manager to import `game/project.godot` and press **F5**.

A tested portable game-data pack is also included at `dist/The_Race_to_Feed_the_World.pck`. With the compatible Godot executable, run `godot --main-pack dist/The_Race_to_Feed_the_World.pck` from the project folder. This pack still requires the engine executable; it is not an installer.

The first launch imports fonts and script metadata. Internet access is not required to play after Godot is installed. No account, external API, paid asset or network connection is needed.

## What's new in 0.4.0

- Four daily grid load periods, power storage and fuel dispatch; improved generation diversity and resilience.
- Multi-day water reserves, potable water storage, alternate utility paths, and shared capacity limits.
- More realistic façade materials, roof equipment, industrial detailing, natural terrain, vegetation and water.
- Waste-to-energy, landfill space and residual waste; seasonal farm productivity, heat and climate trends.
- Routed interregional cargo, with distance-based costs and intermediate-node capacity; a separate district mobility diagnostic.
- Demographic age mix, wage/affordability estimates, emergency shelter and flood resilience.
- 72 building types, 216 original reusable 3D variants, and a fresh-world autoplay mode that stops at the full victory condition.
- A built-in benchmark snapshot (when supplied) can be opened from the main menu without overwriting an existing save.

## Retained improvements from v0.3.0

- Regional grid and water interconnectors route surplus through an eight-node network, with finite throughput and losses.
- Sewage collection, potable reuse, seawater desalination, high-rise pressure and storage; no fictional freight imports of water.
- Finite daily overseas supply quotas, depleting extraction reserves, protected construction orders and source/destination freight capacity.
- Autoplay forecasts service and housing capacity, reserves coastal parcels, repairs damaged facilities and upgrades districts without shutting down their existing capacity.
- A 100-year test preset, accelerated simulation mode, regional diagnostic readouts and detailed JSON reports.
- 69 building types and 207 original GLB models.

## Retained improvements from v0.2.0

- Continuous, procedurally generated hill and coastline terrain with natural grass, sand, stone and animated water. Woodland uses instanced trees; the construction grid is hidden until build mode or an analysis overlay.
- Improved lighting, original building façade/window/roof and industrial details, and 198 editable GLBs (three variations per original site type).
- Explicit +/− zoom, wheel and trackpad magnify/pan handlers, keyboard zoom and panning, regional/district/street camera presets and rotation. Camera inputs are checked before the viewport forwards events.
- Connected local road/rail visual links, animated illustrative cars, trains and buses; neighboring transport nodes improve modeled throughput. Long-distance logistics still use aggregate capacity.
- Main menu, founding-world mode, guided introductory tutorial, full-screen and foliage/lighting/motion settings, original ambient wind effect and volume control.
- Autoplay laboratory: a rule-based director builds, purchases resources, borrows when necessary, repairs, grows and prioritizes utility shortages. It uses the same rules as manual play.

### Autoplay / test the world

1. Open **Auto Test** or select Autoplay laboratory on the main menu.
2. Enter a number of simulated days (365 is a useful starting test).
3. Choose **Fresh world** to reset to eight undeveloped maps (0 buildings, 40,000 pioneers, original starting capital and starter commodity inventory). Confirm the reset. Or choose **Current world** to test your existing world.
4. The Director starts at 20× for short tests, or uses fast test batches for tests of 10 years or longer. Click **100 years** for a 36,500-day test from the start, or **Victory test (220y)** to continue until the 100-year qualifying streak is achieved or the 220-year limit is reached. Pause manually or click Auto Test anytime to review days, orders, shortages, invariant failures, sample statistics and types exercised. At completion it pauses automatically.
5. Click **Save report** or **Stop test** to write a JSON report in the local Godot user folder; Open report folder reveals it. Included QA samples are in `docs/`.
6. Click Resume to continue a paused ongoing test. You can still take manual actions; these may affect the test outcome. Save the world before running a fresh test. An autoplay session is not persisted in the ordinary save; only its world state is.

The test does not cheat or guarantee victory in every run or world configuration. Construction can be blocked by money, goods, geography or freight limits. A reported failure is a useful diagnostic. "Food security" is modeled access, including imports, not self-sufficiency.

## Explore the benchmark civilization

Open the main menu and choose **Explore tested world**. This loads the included final snapshot, showing the infrastructure that the Director built, the population and the objective timer. It pauses the world first and requests confirmation; your ordinary local save file remains untouched. To test from the beginning instead, choose **Auto Test → Victory test (220y) → Fresh world**.

The actual full test report, final snapshot and yearly CSV are included in docs/. The exact test result and remaining environmental limitations are described in VICTORY_TEST_SUMMARY.md.

## First five minutes

1. Time starts paused in Harbor Crown. Look at regional water, power, food and employment.
2. Select **Housing → Mid-rise apartments**, choose scale 1 and standard/enhanced code, and click an empty land parcel. If materials are insufficient, use **Trade & stock** to transfer or buy inventory.
3. Advance simulated days using +1 day, 1×, 4× or 20×. Construction completes after its specified duration. At any time press Space to pause.
4. Switch to Verdant Basin, check farm production and stock, and build processing or storage. Farms consume fertilizer and land resources; cold storage depends on electricity.
5. Open **Ledger** to view journal entries, issue bonds or repay debt. In **Policy**, choose gas/electric heating, taxes, crop rotation and automatic external imports.
6. Open **Disasters** to run a deliberate simulation drill. Inspect damaged sites and repair them. The automatic disaster setting weights risks by region.

## Controls

- Left-click map parcel — select or construct if build mode is active.
- Scroll wheel, trackpad pinch/two-finger scrolling, +/− buttons and keyboard +/− — zoom. Right/middle drag or arrow keys — pan. Rotate/R and Fit — orientation/reset. Regional/District/Street — camera viewing presets (not a first-person walk mode).
- Escape — return to inspect mode. Space — pause/resume.
- F5/F9 — save/load in-game. The UI Save/Load buttons do the same.
- Upgrade — expands a site cluster, reserving capital and construction materials. Repair — restores condition. Demolish — returns part of the steel/concrete as scrap/rubble.
- Resources — stock, reserves and nominal daily input/output flows.

## Geography

| Region | Focus | Risks |
|---|---|---|
| Harbor Crown | metropolitan coast | hurricane, tsunami, heat, fire |
| Verdant Basin | agriculture | drought, tornado, crop depletion |
| Northern Timber | managed forestry | fire, drought |
| Ironback Range | finite minerals | earthquakes, fire |
| Foundry Delta | manufacturing | flood, pollution, outages |
| Sunward Plateau | fuel and renewable energy | drought, heat |
| Gateway Coast | ports and shipping | coastal hazards |
| Renewal District | recycling and wastewater | flood, equipment failures |

All eight regions are simulated each day. Each is a 20 × 20 parcel map. A parcel is an illustrative 625 km² development cluster, represented visually by miniature original models. Some parcels are water or non-buildable ridges. Scale 1–5 means multiple facilities/intensity within the parcel; agriculture uses about 12,500 hectares per scale. External farmland and markets remain necessary for civilization-scale nutrition.

## Optional Rust native module

Godot/GDScript is the complete playable fallback. Rust source is included for native population-weighted summary calculations, freight conservation, production allocation, grid dispatch and integer double-entry primitives. The optional executable is actually invoked by Godot to independently calculate and cross-check global population and service statistics; if the executable is missing or fails validation, the default GDScript calculation continues.

Install Rust/Cargo with your preferred toolchain, then:

```sh
cd rust-core
cargo test
cargo build --release
```

The Mac and Windows launchers discover the built executable automatically. You can also set RACE_FEED_RUST to the absolute executable path. Ledger shows the native status. This environment did not have a Rust compiler, so compilation and the native Rust unit tests were not executed here. Other native library kernels are included as future migration candidates, not currently the runtime production engine.

## Export standalone desktop builds

In Godot use Editor → Manage Export Templates to install the matching templates for your engine version. Use Project → Export and choose macOS or Windows Desktop. Presets are included in `game/export_presets.cfg` with nominal product metadata. Create `dist/` first. A signed/notarized Mac package and Windows signing require appropriate certificates and platform tooling. Export templates were not installed in the authoring environment, so these installers were not produced or tested. Do not distribute unsigned binaries as final commercial releases.

## Source layout

- `game/project.godot`, `main.tscn`: Godot project and main scene.
- `game/scripts/main.gd`: management dashboard, UI, interactions.
- `game/scripts/simulation.gd`: deterministic seeded aggregate simulation, production, logistics, health, finance, hazards and local JSON save.
- `game/scripts/map_view.gd`: regional 3D maps, camera and analysis overlays.
- `game/scripts/assets.gd`: original parametric geometry for buildings and infrastructure.
- `game/data/buildings.json`: 72 moddable construction definitions.
- `game/data/regions.json`: regional geography, climate weights and resource reserves.
- `assets/3d/`: 216 reusable original glTF binary assets (72 types × 3 variations), usable in Blender/Godot and other glTF tools; generated from the same geometry as the game.
- `rust-core/`: dependency-free Rust library and executable.
- `game/tests/`: headless simulation QA and an asset exporter.
- `scripts/`: launch/build/test and asset showcase render scripts.
- `docs/`: mechanics and known limitations.

The Inter font used in the interface is redistributed with its SIL Open Font License in `game/assets/OFL.txt`. All game models and catalog content are original procedural work; no third-party game assets were copied. Other tools such as Godot, Blender and Rust are not bundled.

## Tests and scope

Run `scripts/test_game.sh` on a system with Godot available. The included simulation test confirms construction atomicity, time progression, physical transfers, inventory and deposit nonnegativity, balanced postings, finance, disaster effects, and save/load. The UI smoke test initializes all eight maps, advances time and opens all management panels. The GLB exporter produced 216 files. The portable PCK is rebuilt for this release. A synthetic 8-billion-cohort, 2,979-parcel scenario ran three daily ticks with finite and nonnegative inventories. That is a computation stress test, not a sustainable-world victory.

**Important:** This is a playable, evolving prototype, not a finished hyperrealistic simulator. Read `docs/MODEL_AND_ROADMAP.md` for calibrated vs illustrative assumptions, implementation limitations, and future goals. See the new victory-test report and release notes for measured results. The full 100-year *sustained victory* is distinct from reaching eight billion once. Hardware performance, physical engineering calibration and commercial release remain unvalidated.
