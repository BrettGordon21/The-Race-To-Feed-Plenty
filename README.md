# The Race to Feed the World — v0.12.0
**Eight billion people. Finite resources. One future.**  
Infinite Space Technologies

Original playable 3D civilization-management game with eight interconnected fictional regions. This living-world release adds connected road traffic, station trains and articulated pedestrians, seasonal and hazard-driven environmental animation, energy dispatch auditing, physical battery recovery, persistent accessibility settings and beta diagnostics. It retains the regional economy, government, resource, reserve and cent-exact public ledger from previous releases. It is an internal pre-beta build, not a Steam-ready native executable.

![Regional landscape — offline render from original game geometry, demonstration district](assets/Regional_Landscape_Preview.png)
![Street district — offline render from original game geometry, demonstration district](assets/Street_District_Preview.png)
![Night district — offline render of demonstration geometry with emissive windows and streetlights](assets/Night_District_Preview.png)

![Original living street geometry, offline actor demonstration](assets/Living_Street_Actors_Preview.png)

![Agricultural, emergency depot and circular manufacturing models](assets/Resilience_Facilities_Preview.png)

## Play on Mac or Windows
1. Extract the ZIP to a new folder; keep earlier releases and back up your local save.
2. Install the standard Godot 4.8 runtime/editor. Open **PLAY_MAC.command** or **PLAY_WINDOWS.bat**. Alternatively open `game/project.godot` in Godot and press F5.
3. If macOS does not run the script, open Terminal in the extracted folder and run `chmod +x PLAY_MAC.command && ./PLAY_MAC.command`.
4. Choose **Explore v0.12 living-world checkpoint** in the menu to enter the exact audited mature civilization. The v0.8, v0.9, v0.10 and v0.11 snapshots remain available separately. These launch options do not overwrite your normal save unless you save manually.
5. The portable PCK is in `dist/`; run it with a matching Godot runtime using `--main-pack`. For standalone native export, install matching export templates and run EXPORT_MAC.command or EXPORT_WINDOWS.bat.

Source and portable pack are supplied, not signed/notarized Mac or Windows executables. Scripted Linux headless verification is not a Mac/Windows GPU test.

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
Click parcels, wheel/pinch or +/- zoom, right/middle drag and arrow keys pan; regional/district/street cameras. Space pauses, Escape inspects, F5/F9 saves/loads. Construct districts with real model money and materials. Civilization manages budget, tax, pensions, education, health, ecological policy and research; view reserve days, civil supplies, business cycles and regional votes. Mobility shows actual scheduled representative transport; Ledger displays public exact integer balances, local budgets and company settlement. Auto Test selects strategy/duration. 

## Model limits
Stylized aggregate simulation, not a prediction or physically exact city. Inhabitants, food needs, costs, prices, emissions, employment, company behavior, government response, interest and demography are fictional quantities. Firms, scheduled departures and visible vehicles are representative. Victory means satisfying explicit modeled thresholds, not objectively proving real-world sustainability. The recorded continuation crosses documented development revisions. No GPU frame-rate claim, compiled native Rust, or signed Mac/Windows app.
