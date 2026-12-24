# The Race to Feed the World · v0.16.0 development preview

## Play on macOS

Install the standard Godot 4.8 editor in Applications. Extract the entire preview ZIP into a new folder. Keep PLAY_MAC.command next to FeedWorld-v0.16.0.pck. Run the launcher, or open Terminal in that folder and run the following command.

```bash
bash PLAY_MAC.command
```

The preview launcher uses a separate save slot and settings profile. Back up your normal save before using the source checkout or running a pack directly without the preview flag. The preview is a Godot pack and launcher. It requires Godot and has no signed native executable.

## New in v0.16

- **F7** opens the adjacent district. Select a land use and review the quote for one of 25 blocks. Each block spans 4 × 4 parcels. The first block includes a connection charge. Occupancy changes take 180 days. Select **View district in 3D** after funding a block. Click any block in that view to return to planning. Use Home for the original city.
- **F8 → Goals** shows the current requirements and days missed per cause. Causes can overlap. New streaks exclude days inherited from older saves. **F8 → Recovery** controls wage replacement, recycling, water efficiency, emergency kitchens, food freight priority and guarantees.
- **F8 → Families** displays twelve illustrative households per region at month end. Survey observations do not change the census or treasury.
- **F8 → Lines** assigns a fleet and frequency to two existing compatible terminals. Each mode has one regional schedule. Frequency affects aggregate capacity and the diagnostic travel model. The moving vehicles are representative samples.
- **F8 → Labs** runs field research in parallel with applied research. Each field stage needs the corresponding applied level. The catalog has 120 applied levels and 120 field stages in 12 paired tracks.
- **Diamond interchange** becomes available with Regional road. Inspect an unoccupied central parcel before selecting the road tool. The footprint is a 13-parcel diamond in a 5 × 5 square. The east–west span passes over the local road. Four one-way ramps join them. Changing a component to another profile returns the layout to surface roads. The displayed directions and grade separation apply to the moving traffic graph. Regional accounts use aggregate capacity.
- Hold Shift while swiping horizontally to rotate or Option while swiping vertically to tilt. The legacy shortcuts for resources, electricity and rotating a building remain compatible. F7 can be rebound in Settings.
- **Scenarios** includes reach, average, final-day and sustained targets. Reaching a population milestone early counts. A sustained objective must hold through the deadline.
- **Resilience** in the autoplay laboratory activates earlier support, waste treatment and water efficiency. The comparison strategies share baseline responses to observed crises.

## First minute

Choose **Continue current world** to explore the paused starter. Press **2** to see nearby buildings. Swipe on the map to move, pinch over a building to zoom, and double-click a parcel to focus. Click **Map** and choose a new center. Press **Home** to return to the regional overview. Open **Settings → Camera & keyboard shortcuts** to change sensitivity, invert swipe or zoom, enable edge panning or reduce motion.

## Default controls

| Action | Keys or gesture |
| --- | --- |
| Pan | Two-finger swipe, right or middle drag, WASD or arrows |
| Fast pan | Hold Shift with movement keys |
| Zoom | Pinch, wheel, + or − |
| Orbit and tilt | Shift + right or middle drag |
| Rotate | Hold Q or E, or tap R for 45 degrees |
| Regional, district, street | 1, 2, 3 |
| Focus selection | F or double-click in inspect mode |
| Follow nearest moving actor | V again to stop, or pan |
| Fit map | Home |
| Next or previous region | Tab or Shift + Tab |
| Save a session bookmark | Command or Ctrl + 1 through 9 |
| Visit bookmark | Option or Alt + 1 through 9 |
| Pause and resume | Space |
| Find a project | B, then type. Return releases search focus |
| Inspect or cancel build | I or Escape |
| Copy selected project and scale | C |
| Rotate a planned building | Z |
| Move an operational building | M, then select a vacant destination |
| Undo the most recent single project or road batch | Command or Ctrl + Z |
| Confirm demolition | X opens a confirmation |
| Goals and advisor | J |
| Resources, transport, ledger, research | G, T, L, U |
| Save | Command or Ctrl + S, or F5 |
| Open the menu | Command or Ctrl + O |
| Load with confirmation | F9 |
| Settings when idle | Escape |
| Frame rate and draw calls | F3 |
| Toggle interface | F10 |

Map gestures apply over the 3D view. A trackpad driver that reports wheel events instead of Godot pan gestures will still zoom. The fixed modifier shortcuts, Escape and bookmark slots stay reserved. Rebinding an action replaces its default keys. Restore default keys in Settings.

## Building and managing a region

Use + in the catalog to save a project. The Saved / recent view includes the last eight types built. Placement colors show whether construction can start. Hover over Blocked for the reason. To extend a road, select the road project, place the first segment, then Shift-click the destination. Check the quote before confirming. The route compares both right-angle paths and selects the cheaper valid one. It skips existing roads. Selecting a new building type keeps its tool active for repeated placements.

Click the top metrics to open the related management panels. Goals shows the five global targets, next population milestone, last recorded interruption and local shortfalls. Select an advisory to visit the relevant region and panel. In **Trade & stock**, choose a commodity, daily tonnage and destination, then schedule an outbound route. Each day, the source region ships what it can after essential needs, limited by stock, freight capacity across the route and available cash. Monitor deliveries and cancel orders in **Manage routes**. Trucks illustrate delivered freight. The daily engine accounts for each shipment once, independently of rendering.

**Move** pauses time and charges 10% of the site's base price times its scale. Roads and sites with pending work are ineligible. **Undo** returns capital and materials for the latest unstarted player construction or road batch before another transaction, inventory change, save reload, or day passes. Undo never reverses completed operations or demolition.

**Goals** tracks population titles, earned district banner colors and 30-day projections. Reserve depletion estimates extrapolate recent changes in days of supply. New worlds need two recorded days. Treat these as warnings since policy, demand, weather and supply chains can all change.

**Settings** includes separate music and ambient levels. Slide music all the way left to mute. The score changes with shortages and hazards. Balanced and Low detail combine repeated static city meshes. High detail uses imported models. Reduced motion for the camera is separate from the weather and transport animation switch.

## Testing on a MacBook

Check swipe direction and pinch focus with natural scrolling on and off. Check the same parcel from all three views, try zooming over a scrolling panel and verify typing in search leaves the camera still. Test shortcut changes after restarting. Compare frame pacing in the starter region and the v0.12 mature checkpoint. Native trackpad behavior, GPU performance and audio quality need hardware validation.

## Living civilization

Press **F8** or open **Menu → Living civilization**. On Mac, hold Fn if a function key controls hardware. The view shows a snapshot. Use the refresh button for a new reading.

- District displays modeled nutrition, stock cover and capacity. Reinforce foundations to add up to three upgrade levels. Prepare up to twelve additional adjacent coastal or mountain parcels where terrain permits. Rivers and occupied shoreline facilities are protected.
- Atlas displays the eight-region network. Click a circle to travel. Gold routes have missed some or all of the latest shipment request. A new contract uses one travel day per link and converts spoiled produce and protein to biowaste. Existing v0.13 contracts retain immediate settlement.
- Research funds one of twelve branches at a time. Progress resets on changing branches. Each of ten levels has a distinct project and increases the branch effect.
- Council lets you issue grants and bonds, ring-fence emergency funds, adjust tax rates by regional wealth, set population targets and promise minimum coverage at elections.
- History charts up to 2,000 annual samples recorded since migration. Hover for values. Imports include raw ingredients and processed food. Domestic output measures finished foods, so adding those figures would double-count some supplies.
- Planning details blocked projects and offers reviewed batches of repairs and upgrades.

## Building controls

Drag a road between two parcels. Shift-drag another project to fill a rectangle. In inspect mode Shift-drag to save the occupied sites in a rectangle as a blueprint. Select the new upper-left parcel and press Command/Ctrl + V. Review costs before confirming. The blueprint stores building type, road profile, orientation and permitted starting scale, with the current building code applied on placement.

Use Command/Ctrl + F for project search. Command/Ctrl + Shift + Z restores the latest cancelled order on the same day and in the same region if inventory and ledger state still match. Page Up and Page Down change tilt. Shift + V follows a pedestrian. F1 opens the guide, F2 policy, F4 electricity, F6 civilization and F8 the new dashboard. F3 and F5 retain performance and save.

## Difficulty

Select difficulty when creating a new world. Easy includes monthly aid. Hard adds hazards. Expert and Realistic also reduce external supplies. Sandbox subsidizes cash while retaining material requirements. All official endurance worlds use Standard rules with explicit test conditions.

## Explore the eighth continuation

Select **Explore v0.15 • day 3,005,580** in the main menu. Save your current world before switching. Press F8 and select History to inspect the 2,000 annual observations. The bundled checkpoint is read-only. Saving your own changes uses the local preview slot.

## Roads and imported models

Select **Settings → High detail / imported models** to see the new fleet and district models. Balanced remains the default for large cities. The new kit includes 550 modular variants across 21 site types and 120 vehicle variants across three families. Variants share components and include different finishes.

Choose **Transport → Regional road**. Select a profile in the menu above Inspect, then drag over vacant land. Click a completed road to review a rebuild. Existing roads keep their original profile until rebuilt. The new capacity multipliers affect the regional passenger and freight models. Moving vehicles represent traffic samples and do not determine the tonnage delivered.

| Profile | Lanes | Construction | Passenger capacity | Freight capacity |
|---|---:|---:|---:|---:|
| Street | 2 | 1× | 1× | 1× |
| Gravel | 2 | 0.55× | 0.48× | 0.38× |
| Residential | 2 | 0.85× | 0.72× | 0.55× |
| Arterial | 4 | 1.85× | 1.95× | 1.8× |
| Boulevard | 4 | 2.2× | 1.75× | 1.5× |
| Divided highway | 4 | 2.6× | 2.5× | 2.35× |
| Expressway | 6 | 3.8× | 3.6× | 3.25× |
| Motorway | 8 | 5× | 4.8× | 4.4× |
| Freight corridor | 2 | 1.65× | 0.65× | 3× |
| Farm track | 2 | 0.38× | 0.32× | 0.3× |
| Collector | 4 | 1.45× | 1.65× | 1.38× |
| Commercial avenue | 4 | 1.95× | 1.9× | 1.6× |
| Rural highway | 2 | 1.3× | 1.28× | 1.35× |
| Express | 8 | 5.7× | 5.1× | 4.75× |
| Bus lanes | 2 | 1.4× | 0× | 0× |
| Cycleway | 2 | 0.42× | 0× | 0× |
| Pedestrian mall | 2 | 0.65× | 0× | 0× |
| One-way east / south | 2 | 0.94× | 1.12× | 1.05× |
| One-way west / north | 2 | 0.94× | 1.12× | 1.05× |

The passenger column shows the base private vehicle multiplier before field research. Bus lanes restrict traffic in the visual and diagnostic models. Bus capacity still comes from terminals. The cycleway and mall carry walking samples. Bicycles have no separate passenger census yet. Use matching profiles on consecutive segments. Vehicle samples on a one-way road require a connected exit.

## Regional reports

F8 opens **Food**, **Residents**, **News** and **Environment** alongside the existing views. Use Food to fund a farm district, set national reserve targets or control immigration. Farms take 90 days and use water, power and operating funds. A reserve target depends on actual warehouse space and available food. Residents reports cohort totals and journeys. News uses the latest local conditions and year-end observations. Planning shows the measured cost of the planning, simulation and audit steps during this play session.
