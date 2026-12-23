# Version 0.4.0 — The Century of Survival

## Installation
Extract into a new folder. Import game/project.godot in Godot 4.8 or use the included Mac/Windows launcher. An exported app from an older version does not automatically update. Back up your own local save before starting a fresh mission; existing saves share the local profile. The portable PCK requires a compatible engine executable, not the editor interface. Signed standalone executables are not included.

## Simulation
- Four daily electricity dispatch blocks; battery charge/discharge and capacity headroom, fuel proportional to dispatched power and a more diverse renewable portfolio.
- Eight-region utility flow with alternate residual-capacity paths. Potable water reserves can fill or supply shortages, without counting the same interconnector capacity twice.
- Paid waste-to-energy and landfill facilities, finite disposal capacity and residual collection; flood defenses and resilient emergency services.
- Seasonal agriculture, stylized climate trends and heat/pollution effects. Demographic age shares, simulated wages and affordability.
- Interregional cargo uses intermediate-node throughput and distance-dependent cost. A district mobility diagnostic estimates land-connected passenger access and hub capacity.
- The Director continues beyond the initial 8-billion milestone until the required 36,500 consecutive days are achieved, or the configured limit expires. Fresh-world tests start with eight undeveloped maps, 40,000 pioneers and founding inventory/capital. Disasters remain enabled.
- 72 catalog buildings, 216 original GLB model variants, new texture-mapped building façades, industrial details, natural land/water shading and foliage.
- Existing keyboard, button and trackpad camera inputs, tutorial, and visual settings retained. The test opens all eight maps and UI panels.

## Run the victory experiment
Choose Auto Test → Victory test (220y) → Fresh world. The Director operates the normal simulation, including paid projects and imports, upgrades and repairs. The result automatically stops the test if the goal is reached. A 100-year test from day zero is not the same as a 100-year qualifying streak. Use scripts/test_victory.sh (Mac/Linux) or scripts/test_victory_windows.bat (Windows) to reproduce the headless experiment. See VICTORY_TEST_SUMMARY.md for results, limitations and detailed output.

## Limitations
The eight maps are large regional clusters; no individual residents or vehicles are simulated. The mobility panel is a diagnostic, not a full transit scheduling or route-dependent demographic system. Electrical dispatch is aggregate, not AC load flow; water transport is not computational fluid dynamics. Population, costs and future weather remain game assumptions, not empirical forecasts. Food security includes imported food, and upstream global extraction is not exhaustively modeled. The optional Rust source has not been compiled or exercised here. Mac/Windows binaries have not been run on their target operating systems. The delivered source, models and compatible portable game-data pack are not a signed installer.
