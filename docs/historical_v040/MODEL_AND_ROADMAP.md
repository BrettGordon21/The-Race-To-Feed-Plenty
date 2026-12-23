# Model, assumptions and development roadmap

## Actual playable systems

- Eight geographically varied 20×20 maps, 69 building types, 40 tracked inventories (water uses m³, other commodities use tonnes).
- Population is represented by regional cohorts. Housing, employment, water, food, infrastructure and disease influence migration, births and deaths. Skills, age, wealth, poverty and unrest are simplified indexes.
- Construction consumes local stocks and cash before starting, takes time, is constrained by terrain/coastal siting, can be upgraded, repaired, or demolished.
- Manufacturing and agriculture have input/output recipes. Production is limited by power, water, labor, condition, local stocks, regional fertility, reserves and natural events. Material recovery is lossy.
- Mineral, gas, oil and sand reserves deplete. Forestry, fisheries and freshwater reserves regenerate at stylized rates. Crop rotation restores soil.
- Internal shipments physically remove stock from the origin and add it at the destination, limited by both regions' aggregate freight capacity; external imports cost money. Exports earn revenue.
- Daily average grid dispatch uses nominal MW, capacity factors, transmission limits, gas and coal imports, and storage in MWh. Generation/peak load, weather and damage influence supply.
- Water purification, desalination, sewage treatment, high-rise pressure, rainfall/drought effects, heat and air pollution influence service quality. Daily consumption is tracked.
- Four food categories—staple, produce, protein, edible oil—make a fictional population food-coverage index. Cold storage reduces spoilage, waste is partially recovered.
- Public ledger uses equal signed debits/credits, in millions of illustrative dollars. Journal retains latest 1,000 entries; account totals persist. Bonds, repayment, interest and operations are tracked. This is a simplified public-cash ledger, not a full GAAP/IFRS accounting system.
- Hurricanes, tsunamis, earthquakes, tornadoes, flooding, fires, heat waves, drought, epidemics and blackouts harm site condition and utility supply. Geography influences natural selection; scenario drills allow all event classes anywhere.
- Five overlay views plus terrain reveal land value, condition, water, power and air quality. Save/load is versioned and local.

## Physical units / examples

These are data-model conventions and illustrative assumptions, not externally validated engineering specifications.
- Plot: 625 km² (25 × 25 km); base farm scale occupies roughly 125 km². Grain base 220 t/day ≈ 6.4 t/ha/year before reductions. Produce base 750 t/day ≈ 22 t/ha/year. Livestock/legumes use a stylized mixed feed model.
- Nuclear cluster nameplate capacity 4,400 MW (four nominal 1,100 MW reactors); assumed 90% capacity factor, aggregated fuel flow. Other generation capacities are clusters, not the actual output of a specific real plant.
- Domestic water 0.15 m³ per resident per day; wastewater reference 0.12 m³/person/day. Gas/electric policy changes average estimated electric demand.
- Electrical reference 0.48 kW per resident plus facility demand; 24 hours per simulation step for storage calculations.
- Food model (population logistics only): per-resident daily weight coefficients of 0.45 kg staple, 0.30 kg produce, 0.12 kg protein food, 0.035 kg oil; these are fictional game balancing coefficients, NOT nutritional recommendations or actual individual dietary needs.
- Construction costs, staffing, mass, life spans, crop yields, import prices, weather frequencies and resource deposits are preliminary balancing data. Actual large-scale engineering requires much deeper sector-specific research and validation.
- Construction code is a resilience parameter, not an actual building code compliance rating. Towers have schematic heights; there is no structural analysis or elevator simulation yet.

## Historical prototype simplifications (v0.1; later changes below)

The current primary runtime is GDScript. The optional Rust executable has an integrated world summary cross-check and a native library with other tested-in-source kernels; the library has not been compiled here. A full Rust GDExtension engine with immutable tick state and Rayon-based scheduling is a next step.

Freight capacity is regional aggregate throughput, not route/pathfinding; roads and rail visual models do not represent a microscopic transportation network. There are no individual cars, buses, trains, ships, people, elevator shafts, station timetables or real network hydraulics. Regional power and water systems are aggregate and do not perform electrical load flow or hydraulic solves. Resource accounting tracks modeled recipes; unmodeled waste, chemical inputs, emissions and industrial byproducts mean strict total mass/energy closure is not yet guaranteed. Construction availability is local stock; road capacity is aggregated even when disconnected. Some data-center, transit and medical concepts are simplified into building capabilities or risk indexes. There is no asset marketplace, multiplayer, multiplayer token economy, copyrighted reference asset, or claim of photorealism.

Some victory thresholds are intentionally difficult and unbalanced. Sustaining eight billion for 100 years has not been demonstrated. The game starts with distributed infrastructure and initial inventory, not virgin land. It does not yet have a campaign, player-controlled individual routes, real-world terrain downloads, audio, full accessibility support or rich citizen animation. Graphics are original miniature procedural models, not final photorealistic buildings.

## Original development milestones

1. **Validate fundamentals:** calibrate construction cost, structural mass and energy consumption against reliable datasets; benchmark long-horizon simulations; add strict stock/energy flow accounting and integer minor-unit finance.
2. **Rust migration:** move production scheduling, logistics and ledgers into native immutable regional kernels; build and test macOS arm64/x64 and Windows x64 artifacts; add deterministic replay and cross-platform save checks.
3. **Transport:** implement road/rail/pipeline graph, track connectors, passenger origins and destinations, port queueing, timetables, cargo loading and distance-based fuel.
4. **Utilities:** grid nodes and lines, peak hours, reactive demand, cascading failures, water pressure districts, drainage and reservoir hydrology.
5. **Population:** demographic cohorts, schooling, jobs/skills, migration, house tenure, food affordability and disease exposure, with healthcare and public services.
6. **Construction:** full building code/structural model, elevators, station design, foundation and project scheduling.
7. **Art & storefront:** richer model variations, materials, texture maps, animation, sound, keyboard/controller accessibility, testing, save upgrades, signing/notarization and installers.
8. **Scenarios:** balance standard/survival/sandbox scenarios, provide tutorial, and verify completion under documented rules.


## 0.2.0 additions and remaining work

The map now uses a continuously sampled elevation mesh, vertex-color terrain shading, organic coastline interpolation and animated water. Static site clusters sit at their parcel elevations. Tree foliage is instanced, with configurable density. Construction overlays appear on demand. The visuals remain schematic macro-scale miniatures; these are not photorealistic individual buildings, and a regional parcel still stands for 625 km². Building models contain more façade detail and roof variations; the linked GLB assets are generated from those models.

Local adjoining transport nodes now count graph edges and connected components and have higher freight capacity than disconnected ones. Nearby developed parcels get illustrative road links and moving vehicles. This is not a full traffic AI, timetable, route-cost solver or train dispatch system. Actual freight still respects both regions' aggregate capacity rather than traversing individual visual vehicles.

The autoplay Director is a deterministic rule-based planner using ordinary construction and finance rules. It starts with an empty built environment but initial pioneers, resources and cash, represents migration in aggregate and records ordinary blockages and true accounting/stock invariant failures separately. It checks a broad portfolio of construction types, reports unexercised types, and adjusts projects to observed shortages. No guarantee is made of a successful 8B or 100-year victory. Manual actions during a test affect results. Autoplay session settings and its history are not part of the normal world save.

Realistic weather physics, individual vehicle route simulation, actual structural engineering, seasonal ecology and full street-level rendering remain future work. Ambient audio is an original synthetic wind effect, not a music soundtrack. The desktop export remains a source project plus a portable PCK requiring the Godot executable; full Mac/Windows runtime testing is still needed.

## 0.3.0: century-test model

Daily resource, power, water, demography, disaster, and accounting steps persist. Operating facilities of the same type are grouped per region and their effective capacity is refreshed weekly, when construction finishes, or after a disaster. Maintenance wear is applied weekly; building construction still ticks daily. This is an aggregate performance optimization, not extrapolation across years.

The eight-region utility graph routes surplus water and electricity along predefined shortest paths; shared node capacities and per-hop losses are binding (2% water and 2.5% power in this scenario). Both source and destination interconnectors and intermediate throughput are required. Water treatment uses previously collected wastewater; no reuse from future production or double-counted fresh water. This is not a detailed hydraulic or electrical engineering model. Local distribution and high-rise pressure limits are simplified.

Overseas market quotas and selected nonrenewable deposit budgets are explicit in data/external_market.json. They represent a fictional supporting economy, not measured global export capacity. Finished-goods imports are not yet linked back to all overseas raw-material extraction processes. Total world resource accounting remains incomplete. Population immigration is constrained by the global 8B target (births/deaths are calculated separately); this is a scenario migration pool rather than a demographic model of the entire planet.

The Director forecasts housing, grid, generation, interconnection, potable water, wastewater, services and freight. It pays normal resources and finances for construction and expansion, and continues operating the existing cluster while added capacity is built. Separate construction reserve stock is protected from other districts and production. It sets electric heating at the start of a fresh autoplay.

The finance ledger is still in floating million-dollar units; the century test verifies its accounting residual against a scale-aware numerical tolerance, not a cent-perfect accounting standard. Public revenues, prices and public-sector operating costs are illustrative. The Rust reference kernels remain optional and have not been compiled or executed here. Local freight is still aggregated endpoint throughput, rather than a fully simulated vehicle or shipping route network. These are priorities for a later release.

The final stress scenario permits selected infrastructure complexes to contain up to ten paid base units in a 625 km² map parcel. This represents co-located plants and facilities, not taller structures or free capacity. Housing, farms, extraction and manufacturing are still limited to five base units. The Director anticipates spare generation and main capacity, with costs and materials proportional to scale. This is a gameplay assumption—not a site-engineered ground-area or exclusion-zone assessment.

The last candidate uses load-oriented generation dispatch: wind, solar and hydro contribute first, followed by fuel plants only to projected demand plus a modest reserve margin. Fuel is consumed in proportion to output; surplus plants cannot simply burn the whole overseas fuel quota while neighboring regions go dark. Renewable, battery and recycling investments also increase with population. Recovery rates still use stylized input/output recipes, and residual waste disposal, landfill saturation and a cradle-to-grave real-world material balance are not yet represented. A reserve quota is not a measured world-market forecast.

Late-century resource exhaustion prompted the final Director to diversify its generation mix instead of increasing the overseas uranium reserve. It targets nominal wind and solar capacity equivalent to roughly 13% of anticipated demand each (before geography, weather, damage and dispatch). Fuel reserve limits remain unchanged. This is a scenario planning target, not a promise of exact renewable production.

## 0.4.0: sustained-world engineering

This release tests the actual uninterrupted goal instead of the first century after foundation. Four six-hour electricity blocks distribute a daily forecast across valley, morning, peak and evening loads. Storage is finite and charging consumes surplus energy with loss. Cross-regional utilities and cargo consume shared intermediate-node headroom. Alternate utility paths are searched when a preferred path is blocked. Water reserves have a finite days-of-demand capacity; transfers serve needs first and reserve replenishment second.

Water and power have stronger reserve targets, paid construction and damage-dependent capacity. The planner also adds coastal protection, emergency response, landfill and waste-to-energy capacity. The food, population, industry and fiscal models continue using the existing scenario assumptions. Seasons affect agricultural productivity; climate changes are stylized gradual modifiers, not meteorological forecasting. Waste-to-energy produces residual ash; landfill stores finite residual mass. Upstream material flows and full emissions/mass closure are not represented.

District mobility estimates assignments from residential development clusters to available transport hubs over connected land parcels, using BFS distance and finite hub throughput. This is an inspection tool on demand, not a simulation of individual journeys, timetable dispatch or a new constraint on demographic migration. The existing aggregate transport service still drives the core development model. Demographic age shares and wage/affordability indexes add policy diagnostics, not an individual labor-market or housing market simulation.

The original 3D models have textured facades and varied materials, the terrain uses richer surface shading, the water shader adds shallows and shoreline effects, and trees have irregular canopies. The included landscape and asset showcase images are offline illustrative Blender renders of the same procedural game geometry, not screenshots of gameplay. Full photorealistic street-level art, individual traffic, structural/elevator simulation, detailed economic prices and Rust engine migration remain future release goals.
