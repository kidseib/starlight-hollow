# 327 — Walk reachability of every pickup and find

Date: 15 December 2026  
Branch: `godot-development`  
Gate commit: `d95cd28d6b43cbd6232a33038b4595a2c09a57d5`  
Version: `godot-alpha.11.62` (not bumped; build 11.62 was not re-cut and its seals were not touched).

## 1. Result

The automated walk probe took **126/126 items with 0 failures** on the gated tree.

| Measure | Result |
|---|---|
| Probe summary | `REACH327_SUMMARY taken=126/126 failures=0` |
| Probe item lines | 126 `REACH327_ITEM` lines, 126 `^PASS: reach327` lines, 0 `^FAIL` lines |
| Machine table | `godot/build/qa/327-reach/327-reach.csv` — 126 data rows + 1 header row (127 lines), all 126 `ok=true` |
| Full suite on `d95cd28` | `entries=74 pass-lines=3416 fail-lines=0 exit=0 verdict=SUITE PASSED` |
| Suite run stamp | `2026-12-15 08:53:10 UTC`, `tree=clean`, runner exit 0 (log folder `godot/build/qa/327-suite2/`) |

The brief names "every pickup and every known secret". The tree builds **120 pickups**, not 40:
`FunPass` builds 40 pickups in each of Meadow, Grove and Words. There are also **6 finds**.
So the probe covers **120 pickups + 6 finds = 126 items**.

| Zone | Pickups | Pickup type | Finds |
|---|---:|---|---:|
| Meadow | 40 | 32 walk-in, 8 elevated | 2 |
| Grove | 40 | 32 walk-in, 8 elevated | 0 |
| Words | 40 | 32 walk-in, 8 elevated | 1 |
| Falls | 0 | — | 1 (ledge find) |
| Peaks | 0 | — | 1 |
| Cove | 0 | — | 1 |
| **Total** | **120** | **96 walk-in, 24 elevated** | **6** |

Table path note: the suite entry gets no output-directory argument, so the probe writes its
table to the shared default `godot/build/qa/shots/327-reach.csv` and publishes the stable QA
copy `godot/build/qa/327-reach/327-reach.csv` (`REACH327_TABLE` in
`godot/build/qa/327-suite2/reachability.log`). The `327-suite2/` run folder has no CSV of its
own. Both files are under gitignored `godot/build/`. [Corrected by 329: 327 said the run
folder got its own `327-reach.csv`; it did not.]

## 2. How the walk is driven

Probe: `godot/tools/qa/qa_327_reach.gd`, registered in `godot/tools/qa/run_suite.sh` as
`reachability`. It runs headless through `qa_base` with the QA input path and no human input.

- Each pickup: choose a clear stand on the ground near the route, place the explorer on the
  terrain there, turn the look toward the pickup, then hold `forward` for physics frames until
  the pickup is taken or the walker stalls.
- A row records the stand, start gap, walk frames, minimum flat gap, taken state, interaction
  and feedback gains, pop rise, hidden state, and final flat and 3D gap. It also records
  `walk_above` against the terrain probe: a pickup that sits more than 0.25 m off walkable
  ground fails even if the walk takes it.
- Flat pickups are taken by walk-in. Walk-in pickups have no hand prompt, so their
  `prompt_frame` and `hold_frames` stay `-1`; the row records the walk itself, taken state,
  reward/pop and final distance.
- Elevated pickups (base 1.60 m above their ground) must **not** be taken by walk-in and must
  **not** be taken by a wind puff (`F`). The probe then aims at the orb and presses/uses `E`
  to zap it; the aimed zap must take it and complete the reward/pop.
- Finds: walk in until the hold prompt shows, require both the prompt text and the HUD prompt,
  hold `E` until taken (up to 180 frames), then require the saved story flag, the pop and the
  hidden state. The Falls wind shell is reached by the existing perch run-and-hold-jump ledge
  route and must land before the hold. Each find row records `prompt_frame`, prompt text, HUD
  prompt, `hold_frames`, `hold_seconds`, pop rise, hidden state, saved flag and final distance.
- The probe writes one `REACH327_ITEM` line and one PASS/FAIL check per item, then the table
  and the summary line `REACH327_SUMMARY taken=X/Y failures=Z`.

## 3. Fixes made (one commit per fix)

All fixes are small placement or entry-state changes. No check was weakened or skipped.

1. **`20f57de` — `327: set Meadow collision layer directly on re-entry so pickups land on terrain`**  
   `godot/world/meadow_world.gd`. Meadow re-entry now sets the collision layer directly so
   the pickups land on terrain.

2. **`c39a71f` — `327: slide pickups out of portal reach so the reward pop completes`**  
   `godot/world/fun_pass.gd`. **This 327 fix did not work.** Its `_portal_safe_at` tested one
   point on the far side of the pickup, so four pickups still sat inside the 2.35 m portal
   trigger: Meadow `FunPickup26` 0.926 m horizontal, Meadow `FunPickup20` 1.391 m, Grove
   `FunPickup20` 1.435 m, Meadow `FunPickup39` 1.639 m (328 audit). A straight walk past them
   cut the pop. Piece 329 fixed it in `11d3f92`: `_portal_safe_at` now tests the whole 1.45 m
   take circle (centre and 12 ring points) at the child's ground height against the portal's
   3D trigger with 0.10 m clearance (2.45 m), and `_clear_of_portals` slides along the route
   leg on open ground. Five pickups moved:
   - Meadow `FunPickup26`: `(39.10, 14.22)` → `(36.60, 14.09)`, words portal `(40, -0.39, 14)`: horizontal gap 0.926 → 3.405 m, nearest reach point 3D 2.499 m.
   - Meadow `FunPickup20`: `(1.23, -41.35)` → `(3.01, -39.57)`, falls portal `(0, -0.47, -42)`: 1.391 → 3.870 m, 2.535 m.
   - Meadow `FunPickup39`: `(20.50, -33.34)` → `(18.80, -31.86)`, hollow portal `(22, -0.13, -34)`: 1.639 → 3.849 m, 2.543 m.
   - Grove `FunPickup20`: `(0.21, 44.58)` → `(0.58, 42.11)`, meadow portal `(0, -0.53, 46)`: 1.435 → 3.932 m, 2.482 m.
   - Meadow `FunPickup23`: `(27.42, -18.33)` → `(27.04, -18.65)`, peaks portal `(30, -0.70, -16)`: 3.476 → 3.973 m (whole reach now outside 2.45 m).
   Measured straight walks (start 2.8 m away, W held past the pickup, 329 repro): before, pop
   peaks were 0.654 / 0.588 / 0.517 m and portal travel fired 5–8 frames after the take
   (`hidden=false`); after, peaks are 0.898 / 0.902 / 0.899 / 0.899 m, hidden at 32–33
   frames, and travel fires at 43–45 frames on the three lines that travel (after the pop
   completed). The extended probe (`a4c1612`) keeps walking past a take, requires the full
   pop and no island change: it fails the old placement on Meadow `FunPickup20` (0.519),
   `FunPickup26` (0.587), `FunPickup39` (0.759) and Grove `FunPickup20` (0.412), and takes
   126/126 on the fixed tree. Full record: `docs/qa/329-portal-pop.md`.

3. **`bfbf7d7` — `327: slide pickups off prop colliders so they sit on open terrain`**  
   `godot/world/fun_pass.gd`. `_ground_at` could report a prop top as the ground. The pickup
   now slides to open ground whose raycast height agrees with the terrain probe, so the
   probe's `walk_above` check passes.

4. **`af0a4f6` — `327: nudge station pickups 5 m out so they clear station boards and the wind gate`**  
   `godot/world/fun_pass.gd`. The station nudge changed from 3.4 m to 5.0 m. Grove
   `FunPickup1` had landed behind the closed green WindUses gate (station `grove-b`, gate at
   `(-18.0, 24.8)`), so the approach line was blocked. With 5.0 m the Grove pickup sits east
   of the gate; the same nudge moves Words `FunPickup1` and `FunPickup4`. Result: Grove
   40/40 and Words 41/41 in the probe.

5. **`d95cd28` — `327: keep the Meadow station pickups 3.4 m aside so the opening route stays under five seconds`**  
   `godot/world/fun_pass.gd`. The first full suite on `8d4f97f` had one real failure:
   `first_sixty_smoke` measured a 5.0 s gap (limit 5.0 s; `godot/build/qa/327-suite/first_sixty.log`
   line 89 reads `max_gap=5.0`, line 194 `No interaction gap exceeds five seconds (5.0)`).
   The prop-clear slide had pushed the
   Meadow station pickup to 5.33 m from its route point (`base=(18.222,0.582,21.706)` vs
   `route=(13.153,-0.607,20.053)`), lengthening the opening detour. The station nudge is now
   3.4 m for Meadow and 5.0 m for Grove/Words. After the fix, `first_sixty_smoke` reads
   `max_gap=4.6` s, `interactions=31`, `per_minute=31.0`, `reached=37/40`, **0 failures**
   (`godot/build/qa/327/first_sixty_fix.log`). The full suite was then re-run from a clean
   tree on `d95cd28` and passed: 74 entries, 3416 pass lines, 0 fail lines, exit 0.

The probe and stills tool commit is **`8d4f97f`** — `327: add the walk reach probe and stills
tool, and register the probe in the suite` (`qa_327_reach.gd`, `qa_327_stills.gd`, their
`.uid` files, and the `run_suite.sh` entry). The failed `8d4f97f` suite is recorded here
because it found a real regression; its verdict was `SUITE FAILED: 1 script(s)` (first_sixty),
not a pass.

Design changes: none were made beyond these placement/entry fixes. No new gameplay, art,
audio, UI or design scope was changed.

## 4. Stills

Tool: `godot/tools/qa/qa_327_stills.gd`, run windowed through the QA wrapper into
`godot/build/qa/327/stills/` (log `qa_327_stills.log`):

```
powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 ^
  -Scenario tools/qa/qa_327_stills.gd -Out build/qa/327/stills
```

Measured result: **25 shots = 6 finds + 19 pickups**, **57 PASS / 0 FAIL** (56 `still327`
checks plus the boot `Play button leaves the title screen` check; the log reads
`QA qa_327_stills: 57 check(s), 0 failure(s)`), `STILL327_DONE shots=25`, exit 0
(`SCENARIOS PASSED`). Each shot is a 1280×720 full still plus a crop in
`godot/build/qa/327/stills/` and a 960×540 preview in `previews/` (25 previews; 50 PNGs
together with the crops).

**Finds (6):**

- `327-find-meadow-rock`
- `327-find-market-stall`
- `327-find-falls-wind`
- `327-find-words-shade`
- `327-find-peaks-cairn`
- `327-find-cove-pool`

**Pickups (19):**

- Meadow (6): `327-pickup-meadow-FunPickup17`, `FunPickup20`, `FunPickup26`, `FunPickup22`,
  `FunPickup24`, `FunPickup31`
- Words (6): `327-pickup-words-FunPickup1`, `FunPickup2`, `FunPickup4`, `FunPickup6`,
  `FunPickup11`, `FunPickup17`
- Grove (7): `327-pickup-grove-FunPickup0`, `FunPickup1`, `FunPickup7`, `FunPickup12`,
  `FunPickup13`, `FunPickup22`, `FunPickup25`

Readability judgement (all 25 crops were viewed): every shot reads as a thing to walk to or
inspect. The six finds show their glowing feature (rock, stall parcel, wind swirl, shade
pages, cairn stones, pool stones). Grove `FunPickup1` is now visible in front of the green
gate rather than hidden behind it. A few are subtle but visible: Words `FunPickup11` sits
beside the cream slab, Meadow `FunPickup31` has a leaf overhanging its right edge while the
orb stays visible on the path, and the market-stall and cove-pool finds are quiet glows. No
pickup was judged inside a rock, under a bush, or off walkable ground. That judgement comes
from the stills and crops; the walkable-ground rule itself is also checked numerically by
the probe.

**Grove8 was left out of the extra still sample.** The sample already had enough pickups
(19 > the 12 minimum). Grove8 was an extra check because earlier probe flags had named it,
but its still camera at stand `(2.81, -11.13)` filled the frame with uniform green foliage
(a giant green object in front of the camera), even after the camera/eye triangle check. The
item itself passes the probe on open terrain and is taken. Rather than claim an unusable
picture was readable, Grove8 was removed from `PICKUPS` in `qa_327_stills.gd`, and the final
25-shot run was made without it.

## 5. Tooling cleanup and cache repair

- Temporary scripts were removed: `godot/tools/qa/qa_327_inspect.gd` (and its `.uid`), and
  the debug scripts under `godot/build/qa/327/` (`debug17.gd`, `debug_grove.gd`, `debug_m.gd`,
  `debug_vis.gd`, `vischeck.gd`, `fixscan.gd`, `pathvis.gd`, `check_px.gd`, `locate_px.gd`,
  `check_px.py`) plus the saved copy `godot/build/qa/327/fun_pass.final.gd`.
- That saved copy had `class_name FunPass`. Godot had mapped the global class to
  `res://build/qa/327/fun_pass.final.gd` in `godot/.godot/global_script_class_cache.cfg`, so
  an edit to the real `godot/world/fun_pass.gd` was shadowed while the copy existed. The copy
  was deleted and the cache entry was repaired to `res://world/fun_pass.gd`. The cache file is
  a local generated file under gitignored `.godot/`; it is not committed.
- No files under `godot/build/windows-11.62-final/` or `godot/build/StarlightHollow-ally-11.62.zip`
  were touched.

## 6. Not proven

- An automated walk is not a child. The probe unlocks travel, places the explorer at a chosen
  clear stand, turns the look with scripted input and presses keys. It shows the items are
  reachable by those inputs; it does not show that a child will notice them, find the way
  without help, or enjoy them. The stand is chosen by script and is not proven joined to the
  route or spawn by a walk; elevated aiming can fall back to `_aim_at`, which snaps the aim
  directly while the row still says `aimed=true`.
- No gamepad was tested and no touch input was tested in this piece. No human playtest was
  run.
- Nothing was measured on the ROG Ally: no frame rate, frame time, loading time or thermal
  measurement was made here. No performance claim is made.
- The 25 stills are 1280×720 captures from a windowed source run, not from the sealed build
  11.62, and they were judged by the agent, not by a child or a human reviewer. The other 101
  pickups/finds were not inspected as stills; their reach check is the probe only.
- Grove8 has no still; its item is probe-verified only.
- No audio or voice check was made. No Windows export was made for this piece, and build 11.62
  was not re-cut.
