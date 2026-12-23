# The Race to Feed the World · v0.13.0 development preview

## Play on macOS

Install the standard Godot 4.8 editor in Applications. Extract the entire preview ZIP into a new folder. Keep PLAY_MAC.command next to FeedWorld-v0.13.0-dev.pck. Run the launcher, or open Terminal in that folder and run the following command.

```bash
bash PLAY_MAC.command
```

The preview launcher uses a separate save slot and settings profile. Back up your normal save before using the source checkout or running a pack directly without the preview flag. The preview is a Godot pack and launcher. It requires Godot and has no signed native executable.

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
| Save a session bookmark | Command or Ctrl + 4 through 9 |
| Visit bookmark | 4 through 9 |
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

Use + in the catalog to save a project. The Saved / recent view includes the last eight types built. Placement colors show whether construction can start. Hover over Blocked for the reason. To extend a road, select the road project, place the first segment, then Shift-click the destination. Check the quote before confirming. The route runs horizontally, then vertically, skipping existing roads. Selecting a new building type keeps its tool active for repeated placements.

Click the top metrics to open the related management panels. Goals shows the five global targets, next population milestone, last recorded interruption and local shortfalls. Select an advisory to visit the relevant region and panel. In **Trade & stock**, choose a commodity, daily tonnage and destination, then schedule an outbound route. Each day, the source region ships what it can after essential needs, limited by stock, freight capacity across the route and available cash. Monitor deliveries and cancel orders in **Manage routes**. Trucks illustrate delivered freight. The daily engine accounts for each shipment once, independently of rendering.

**Move** pauses time and charges 10% of the site's base price times its scale. Roads and sites with pending work are ineligible. **Undo** returns capital and materials for the latest unstarted player construction or road batch before another transaction, inventory change, save reload, or day passes. Undo never reverses completed operations or demolition.

**Goals** tracks population titles, earned district banner colors and 30-day projections. Reserve depletion estimates extrapolate recent changes in days of supply. New worlds need two recorded days. Treat these as warnings since policy, demand, weather and supply chains can all change.

**Settings** includes separate music and ambient levels. Slide music all the way left to mute. The score changes with shortages and hazards. Balanced and Low detail combine repeated static city meshes. High detail uses imported models. Reduced motion for the camera is separate from the weather and transport animation switch.

## Testing on a MacBook

Check swipe direction and pinch focus with natural scrolling on and off. Check the same parcel from all three views, try zooming over a scrolling panel and verify typing in search leaves the camera still. Test shortcut changes after restarting. Compare frame pacing in the starter region and the v0.12 mature checkpoint. Native trackpad behavior, GPU performance and audio quality need hardware validation.
