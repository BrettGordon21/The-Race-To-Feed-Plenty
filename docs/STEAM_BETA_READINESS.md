# The Race to Feed the World — v0.12 Steam private-beta gates

**Status: internal development build**, not authorized or distributed through Steam. A long automated simulation pass is valuable but does not replace live user testing or a real operating-system build.

| Gate | Current evidence / remaining work |
|---|---|
| Original world and asset catalog | Existing 90 construction definitions and 270 GLBs; 11 new original transport/citizen GLBs. Procedural runtime geometry, offline demonstration images. |
| Repeatable simulation and saves | Endurance and deterministic resume evidence in this package; staged player save and previous-generation recovery tested, use strict manifest audit for completion. |
| Robustness under shocks | Four matched electrical stress scenarios, independent 100-year fresh-world autoplay, older banking/embargo cases and regression suite. Actual shortages can occur. |
| Playability and onboarding | The five-step guided practice-world tutorial now passes a scripted UI workflow, with a highlighted vacant parcel, real housing construction, a day advance, region switch and supply panel. Test starting a new game with independent humans using no developer instructions. Record confusion, difficulty, and accessibility. |
| Settings and diagnostics | Persistent quality, ambient volume, motion, day/night and fullscreen. Explicit local JSON diagnostics, no network or private identifiers collected. Validate on external machines. |
| Graphics quality | Demonstration assets, headless loading and geometry tests, local road/metro animation in each mature region, low-detail mesh batching. Live GPU shader effects, visual artifact checks, frame pacing, resolution scaling, battery use and performance must be measured on representative Mac/Windows hardware. |
| Native distribution | Portable Godot PCK and original source supplied. Matching export templates are absent in this execution environment, so signed native executables, installer behavior, Mac signing/notarization and Windows compatibility are unverified. |
| Steam | Owner's Steamworks account, valid product/App ID and an authorized distribution workflow needed. SDK and Steam integration not installed/tested. Build Windows/macOS depots, publish a protected or test-only branch, test launch/update and saves through client, then invite testers. Do not expose the beta until gates pass. |
| Release materials | Confirm game title/brand, original asset rights, minimum/recommended tested specs, accurate gameplay captures, privacy/support information, age/content review, and test instructions. |
| Beta issue management | Provide crash and bug-report template below, assign severity, confirm reproduction and retest; block on crashes, lost saves, ledger corruption, unreadable controls, severe performance or installation failure. |

Run the offline `python3 scripts/beta_preflight.py` gate for the actual machine-readable build evidence. It intentionally cannot grant publication or native-hardware approval.

## Internal beta candidate sign-off
- [x] Complete actual fifth millennium audit, final PCK verification and regression; measured reports attached.
- [ ] Produce installable native Windows and macOS builds and validate full installs, launches, save/resume, permissions and clean uninstalls.
- [ ] Test current supported resolution sizes, minimum-spec and representative GPU hardware; real frame timings and shader checks.
- [ ] Independent onboarding sessions and balance playtests across multiple seeds, difficulty modes and scenario types.
- [ ] Confirm no crash, corrupted save, blocking UI defect or major usability failure in private playtest; release full findings, not just passes.
- [ ] Authorize Steam setup with owner; test depot manifests, branches, client launch, update and fresh/resume migration.
- [ ] Owner accepts a candidate build before inviting beta testers.

## Bug reporting
Build/version, OS and renderer, graphics settings, exact action sequence, expected/observed result, frequency, severity, local diagnostic export if comfortable, optional screenshot/save if appropriate. Do not include passwords, personal files, Steam credentials or personal information. Keep diagnostics local unless the player explicitly shares them.

The game's representative economy, populations, engineering data and environmental model are fictional and approximate. Cent-exact public accounting is verified independently of real-world quantities. Do not market this as a prediction of real-world sustainability.
