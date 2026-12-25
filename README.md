# The Race to Feed the World — v0.16.0
[v0.16 test results and remaining work](docs/TEST_RESULTS_V016.md) · Explore day 3,370,580 or day 4,100,580 from the menu.

**Eight billion people. Finite resources. One future.**  
Infinite Space Technologies

Original playable 3D civilization-management game with eight interconnected fictional regions. This living-world release adds connected road traffic, station trains and articulated pedestrians, seasonal and hazard-driven environmental animation, energy dispatch auditing, physical battery recovery, persistent accessibility settings and beta diagnostics. It retains the regional economy, government, resource, reserve and cent-exact public ledger from previous releases. It is an internal pre-beta build, not a Steam-ready native executable.

![Regional landscape — offline render from original game geometry, demonstration district](assets/Regional_Landscape_Preview.png)
![Street district — offline render from original game geometry, demonstration district](assets/Street_District_Preview.png)
![Night district — offline render of demonstration geometry with emissive windows and streetlights](assets/Night_District_Preview.png)

![Original living street geometry, offline actor demonstration](assets/Living_Street_Actors_Preview.png)

![Agricultural, emergency depot and circular manufacturing models](assets/Resilience_Facilities_Preview.png)

## Play v0.16.0
This development preview adds recovery policies, a staged district expansion, scheduled transit, household samples, field research, 60 campaigns and 19 road profiles. Open F8 to manage recovery or inspect households. See the [preview guide](docs/CONTROLS_V016.md).

![Diamond interchange rendered offline from Godot geometry](assets/Diamond_v016.png)


![Eight-lane motorway and new district kit rendered offline from Godot geometry](assets/Motorway_v015.png)

Install standard Godot 4.8 in Applications on macOS. From a fresh Terminal window, run

```bash
git clone --branch feature/v016-recovery https://github.com/BrettGordon21/The-Race-To-Feed-Plenty.git FeedWorld-v016
cd FeedWorld-v016
bash PLAY_MAC.command --preview-profile
```

Use **Settings → High detail / imported models** and **Transport → Regional road**. Choose a road profile and drag a route, or click a completed road to see a rebuild quote. **F8** opens the food, resident, environment and civic reports. See the [controls and capacity table](docs/CONTROLS_V016.md).

**Explore v0.15 • day 3,005,580** opens the [audited continuation](docs/ACTUAL_V015_AUDIT.txt). The development preview keeps its own save and preferences. The simulation uses representative visual traffic with aggregate passenger and freight accounting. The imported models are original modular variants. Regenerate them from the repository root with `python3 scripts/generate_districts.py`.

See [the 10,000-year results and implementation limits](docs/TEST_RESULTS_V015.md).

### Developer checks

Use a standard Godot 4.8 executable on PATH or set GODOT_BIN. Run `bash scripts/test_game.sh` and optionally `bash scripts/build_rust.sh` with a recent Rust toolchain. Run `bash scripts/package_preview.sh` for the separate Mac launcher and pack.

The endurance program runs two 1,000-year and sixteen 500-year worlds. Use an empty output directory for each run. The live monitor is optional and runs in a second terminal.

```bash
python3 scripts/matrix_v015.py dist/my_v015_run
python3 scripts/live_endurance_v015.py dist/my_v015_run dist/progress.html
```

The independent archive audit reads the checked-in results by default. Supply an output directory only when intentionally replacing the archived evidence with a completed run. To enable an additional native population reconciliation after building Rust, set `RACE_FEED_RUST="$PWD/rust-core/target/release/race-feed-core"` for the audit.

## v0.14 historical baseline

From the repository root run `bash PLAY_MAC.command --preview-profile` with standard Godot 4.8 installed. The new preview profile keeps v0.13 saves separate. Open **Menu → Living civilization** or press **F8**. See the [v0.14 controls](docs/CONTROLS_V014.md).

The new version adds district reinforcement and land preparation, measured nutrition, scheduled freight in transit, public grants and reserves, research branches, a regional atlas, history charts, election pledges, blueprints, and ten campaigns. The founding world and standard starter support selectable difficulty.

Open **Explore v0.14 • day 2,640,580** to play the previous continuation. Read the [4,000-year results and limitations](docs/TEST_RESULTS_V014.md). Verify the ten archived worlds with `python3 scripts/audit_matrix_v014.py`.

Run `python3 scripts/matrix_v014.py dist/my_run` to test ten independent worlds. Set GODOT_BIN to a Godot 4.8 executable and use a new directory for each run. The full matrix takes hours. The active test data is separate from the archived v0.13 evidence below.

## v0.13 historical baseline

Install standard Godot 4.8 in Applications. The previous release used a separate preview profile. See the [controls guide](docs/CONTROLS_V013.md) for camera gestures, construction and trade.

Choose **Explore v0.13 • day 2,275,580** to play the [additional 1,000-year simulation](docs/TEST_RESULTS_V013.md). The older results below describe v0.12.

Use Godot 4.8 and set GODOT_BIN if needed. Run these separately from the checkout root.

```bash
python3 scripts/audit_v012.py --v013 --require-complete
bash scripts/test_game.sh
bash scripts/package_preview.sh
bash scripts/endurance_v013.sh
```

The packaging script writes a Mac launcher and portable pack under dist/preview-v015. Endurance is a long, optional daily simulation. Its matched checkpoints in dist/endurance_v013 allow the same command to resume. Keep that directory across sessions. The earlier audit only verifies the historical baseline.

## Play on Mac or Windows
1. Extract the ZIP to a new folder; keep earlier releases and back up your local save.
2. Install the standard Godot 4.8 runtime/editor. Open **PLAY_MAC.command** or **PLAY_WINDOWS.bat**. Alternatively open `game/project.godot` in Godot and press F5.
3. If macOS does not run the script, open Terminal in the extracted folder and run `chmod +x PLAY_MAC.command && ./PLAY_MAC.command`.
4. Choose **Explore v0.12 living-world checkpoint** in the menu to enter the exact audited mature civilization. The v0.8, v0.9, v0.10 and v0.11 snapshots remain available separately. These launch options do not overwrite your normal save unless you save manually.
5. Build a portable PCK with the preview script above; run it with a matching Godot runtime using `--main-pack`. For standalone native export, install matching export templates and run EXPORT_MAC.command or EXPORT_WINDOWS.bat.

Native signing and notarization remain pending. Scripted Linux headless verification is not a Mac/Windows GPU test.

## Six improvements in v0.12
1. **Connected transport.** Cars, cargo trucks and buses follow a local directed road graph with two-way lanes, continuous intersection turns, red/amber signals and spacing. Roads stop at terminal access driveways instead of traversing station platforms; retaining roadbeds follow terrain and connected graded road decks meet the exact junction elevations without overlapping flat asphalt arms. Trains and ferries reverse smoothly on their representative paths. Isolated road parcels have bounded local circulation, and metro stations animate their existing platform tracks when modeled journeys occur; neither creates a new simulated transport link. Existing road agents survive unrelated parcel changes. Plane routes leave the map. The visual vehicles represent traffic activity; they are not the entire modeled passenger/freight population.
2. **Animated citizens and original geometry.** Tapered articulated pedestrians have distinct clothes, skin, hair, hats, backpacks, hand and leg movement. Chamfered compact cars and separate buses, trucks and rail models use shared mesh/material caches. Eleven new individual original GLB actor models are exported alongside 270 existing construction variants (90 construction types). Demonstration PNGs render the actual original geometry offline, not the live final checkpoint or real-time GPU screenshots.
3. **Living environment.** Regional season and weather influence foliage, surface wetness, moving cloud coverage, water, rain and wind. Thermal plant generation controls bounded steam/condensation effects. Visual physics does not consume simulation RNG, money or time. Lower detail and motion settings bound visual activity. Low detail groups repeated opaque static meshes by identical material and mesh into MultiMesh submissions, retaining the original parcels and excluding motion/transparent geometry. This is structurally verified in headless tests, not a GPU frame-rate claim.
4. **Observable electrical dispatch.** Daily generation by source, four six-hour dispatch periods, delivered energy, regional grid losses, charge input/loss and used/curtailed power are recorded and audited. The Power grid panel shows actual energy delivered, four load periods, generation mix, storage changes and signed net grid exchange, not a decorative estimate. Blackout damage now derates capacity rather than deleting surviving charged battery energy. The independent matched 4×60-day test compares actual unmet MWh and recovery against the prior model; shortages are not erased.
5. **Persistent saves and exact ledgers.** Lossless snapshots now also retain the previous day's network flow totals, reconciling saved power dispatch immediately after reload. Public accounts remain exact in cents; other physical and private/regional accounting quantities are approximate aggregate floating-point models. Older compatible saves load through the migration path. Interactive saves are staged and verified before replacing the primary generation; the previous readable generation remains available via Menu → Load previous saved generation. A corrupt primary is not silently overwritten.
6. **Beta usability and diagnostics.** Graphics quality, ambient audio, motion, daylight and fullscreen settings are preserved between launches with validated defaults. The guided tutorial opens a confirmed practice world, highlights buildable land, and runs five real steps without overwriting the normal save slot. An explicit local diagnostic export records version, OS family, region/day, visual counts and audit checks without account names, machine identifiers or network transmission. It does not upload anything. Source and portable pack regression are not equivalent to a signed native Mac/Windows build.

## Actual fifth additional 1,000-year continuation
See docs/TEST_RESULTS.md, docs/ACTUAL_V012_AUDIT.txt, docs/ACTUAL_V012_MANIFEST.json and the sampled timeline. The untouched v0.11 anchor is day 1,545,580; the target is day 1,910,580, exactly 365,000 additional real daily Godot simulation and AutoDirector actions. Each archived report, exact save and annual log identifies the source revision boundary. No extrapolation and no separate stress branches are counted. A strict audit verifies the finished chain:

```bash
python3 scripts/audit_v012.py --require-complete
```

To run a separate local continuation using the final engine, execute CONTINUE_5000_MAC.command or CONTINUE_5000_WINDOWS.bat. Recoverable LOCAL_ACTUAL_5000 snapshots are preserved. Earlier archived tests are retained in the package. See docs/STEAM_BETA_READINESS.md for the release gates.

## Gameplay
Swipe or use WASD to pan. Pinch or use the wheel to zoom. Press 1–3 for regional, district and street cameras. Space pauses or resumes, Escape cancels building or opens settings, and F5/F9 saves or confirms loading. Construct districts with real model money and materials. Civilization manages budget, tax, pensions, education, health, ecological policy and research; view reserve days, civil supplies, business cycles and regional votes. Mobility shows actual scheduled representative transport; Ledger displays public exact integer balances, local budgets and company settlement. Auto Test selects strategy/duration.

## Model limits
Stylized aggregate simulation, not a prediction or physically exact city. Inhabitants, food needs, costs, prices, emissions, employment, company behavior, government response, interest and demography are fictional quantities. Firms, scheduled departures and visible vehicles are representative. Victory means satisfying explicit modeled thresholds, not objectively proving real-world sustainability. The recorded continuation crosses documented development revisions. No GPU frame-rate claim, compiled native Rust, or signed Mac/Windows app.
