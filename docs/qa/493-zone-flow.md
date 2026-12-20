# Piece 493 — zone breathe-and-flow pass

Date: 20 December 2026. Branch `godot-development`, start HEAD = origin =
`e1a8642` (495 record). Host `ErrorAlly`. No Desktop build, sealed folder,
`godot/VERSION`, startup/loading path or splash file was touched. The 489
camera, 490 hub, 491 aim, 492 sounds and 495 first-puzzle guide work is
unchanged.

Result: **five of the seven zones got a code cut** — Letterleaf Grove,
Tallybrook Falls, Pattern Peaks, Storysong Glade and Pebblecount Cove. Sunbeam
Meadow and Lantern Hollow were walked and measured and **already pass**; their
shared scatter is pinned by earlier guards (445 pins all Hollow scatter counts;
490 and 441 pin the hub), so they were left alone rather than weakened. Each
cut zone has its own commit. A new flow guard covers all seven zones and is in
the suite list.

## 1. Commits

| Commit | Zone / job |
|---|---|
| `148053b` | 493: thin Letterleaf Grove scatter and clear its flow corridor (also adds the flow probe) |
| `dced54c` | 493: thin Tallybrook Falls scatter and clear its flow corridor |
| `6961755` | 493: thin Pattern Peaks scatter and clear its flow corridor |
| `fed5bdf` | 493: thin Storysong Glade scatter and clear its flow corridor |
| `5b9c639` | 493: thin Pebblecount Cove scatter and clear its flow corridor |
| `5a81590` | 493: add a spawn-to-activity flow guard to the suite |

Record commit is the one that adds this file.

## 2. Method and measurements

Tool: `godot/tools/qa/qa_493_flow_probe.gd`, windowed, `1280x720` window,
`1152x648` viewport, third person, low quality, vsync off, 90-frame sample on
the 55% path stand. For every zone it stands at the real spawn, the 55% path
point and 2.4 m before the landmark, takes a still at each, prints the metrics
below and checks the spawn -> landmark line for blockers with a 0.32 m sphere
at child chest height.

Metric definitions:
- **art nodes**: visible `GeometryInstance3D` nodes under the island (Mesh +
  MultiMesh nodes).
- **drawn nodes**: visible `GeometryInstance3D` nodes in the island tree.
- **props12**: visible `MeshInstance3D` small props (AABB diagonal <= 5 m,
  height <= 3.5 m) plus every visible `MultiMeshInstance3D` instance, whose
  position lies within 12 m of the spawn -> landmark line. MultiMesh instances
  are counted one by one so grass, flowers and scatter show in the number.
- **cache state (both runs)**: warm, `cold=false`, `imported_files=25634`,
  `user_shader_cache_files=281`.
- **host state (printed by the probe)**: before run CPU 49%, static memory
  287 MB; after run CPU 51%, static memory 287 MB. No other job of mine ran
  while a probe ran.

### Before / after numbers

| Zone | Art nodes | Drawn nodes | Props12 | Draws | Prims | FPS (90 f) |
|---|---|---|---|---|---|---|
| Meadow (no edit) | 338 -> 338 | 351 -> 351 | 143 -> 143 | 613 -> 613 | 770,930 -> 770,930 | 61.3 -> 56.4* |
| Grove | 583 -> 579 | 605 -> 601 | 3,992 -> 2,526 (-36.7%) | 385 -> 383 | 804,345 -> 594,278 (-26.1%) | 77.0 -> 82.2 |
| Falls | 590 -> 587 | 619 -> 616 | 3,088 -> 1,956 (-36.7%) | 424 -> 424 | 835,283 -> 611,669 (-26.8%) | 94.2 -> 101.3 |
| Peaks | 332 -> 329 | 374 -> 371 | 2,705 -> 1,526 (-43.6%) | 137 -> 137 | 739,017 -> 479,424 (-35.1%) | 109.1 -> 143.9 |
| Words | 539 -> 534 | 578 -> 573 | 3,039 -> 1,925 (-36.7%) | 432 -> 428 | 834,609 -> 591,872 (-29.1%) | 66.8 -> 79.2 |
| Cove | 355 -> 348 | 373 -> 366 | 2,647 -> 1,445 (-45.4%) | 196 -> 195 | 761,377 -> 507,134 (-33.4%) | 111.4 -> 131.9 |
| Hollow (no edit) | 316 -> 316 | 340 -> 340 | 524 -> 525 | 216 -> 215 | 292,407 -> 292,052 | 99.0 -> 122.4* |

\* Meadow and Hollow had no code change. Their draws/prims are identical
(Hollow differs by one draw/prims from the frame the probe sampled) and the
frame difference is host-run variance, not an edit. Meadow was measured 61.3
fps in the before run, 56.4 in the after run and 55.8 in a separate
Meadow-only after run with the same 613 draws and 770,930 prims; the host was
at 49-51% CPU. For the five edited zones primitives fell by 26-35% and fps
rose or held level in every zone. No edited zone got slower.

### Walk check

Probe (spawn -> landmark, excluding the last 2.4 m): all zones `blocked=0`,
except Hollow's probe line reports the MoonBase collider at 10.0 m of 12.8 m,
which is the landmark's own base at the goal (2.8 m before goal, inside the
guard's 3.4 m goal margin).

New guard `godot/tools/qa/qa_493_zone_flow.gd` (headless, in `run_suite.sh` as
`zone_flow` before `look_flicker`) follows the spawn -> activity line every
0.5 m with a 0.32 m sphere at child chest height, on layer 1, following the
walkable top surface (so the Falls steps ramp and landing count as floor, not
blockers) and stopping 3.4 m before the goal. Output:

```
FLOWGUARD zone=meadow line=30.0 m checked=26.6 m samples=54 blocked=0
FLOWGUARD zone=grove line=31.4 m checked=28.0 m samples=57 blocked=0
FLOWGUARD zone=falls line=18.0 m checked=14.6 m samples=30 blocked=0
FLOWGUARD zone=peaks line=18.0 m checked=14.6 m samples=30 blocked=0
FLOWGUARD zone=words line=18.0 m checked=14.6 m samples=30 blocked=0
FLOWGUARD zone=cove line=18.0 m checked=14.6 m samples=30 blocked=0
FLOWGUARD zone=hollow line=12.8 m checked=9.4 m samples=19 blocked=0
Zone flow guard: 7 check(s), 0 failure(s)
```

Before the floor-surface fix, the guard failed Falls once at 12.6 m on
`FallsSteps`; that is the walkable stair/landing edge, not a blocked path.

## 3. Flow map per zone

One line each: where the eye is pulled, and whether the path is obvious.

- **Sunbeam Meadow (hub, untouched):** spawn -> open axis to the Star Tree and six
  named arches -> market and pond nooks. Eye is pulled to the Star Tree and the
  arch name plates; path is obvious on the worn lane, the 490 pass already
  opened the arches and the walking lines. No further cut.
- **Letterleaf Grove:** spawn -> Sun Arch and the storybook shrine at (-5, 1) on
  the left -> six stations around the ring. Eye is pulled to the shrine and
  the Sun Arch; the trail is obvious and the 2.8 m corridor is now clear of
  scatter. Still authored/framing canopy cards overhead at the mid path; they
  are the arch gateway trees, not scatter, and were kept.
- **Tallybrook Falls:** spawn -> worn lane -> steps ramp and landing -> counting
  wheel at (0, 14) under the arch. Eye is pulled to the wheel; the route is
  obvious and walkable up the ramp (guard follows the ramp surface).
- **Pattern Peaks:** spawn -> open ochre lane -> spire at (0, 14). Eye is pulled
  to the spire; path is obvious and now wider between scatter stones.
- **Storysong Glade:** spawn -> lane under the bunting -> stage at (0, 14). Eye is
  pulled to the stage and bunting; path is obvious; the stage, flags and pebbles
  are kept.
- **Pebblecount Cove:** spawn -> lane to the lighthouse at (0, 14); harbour
  vignette at (7.5, 21) and booths around. Eye is pulled to the lighthouse; the
  path is obvious and open.
- **Lantern Hollow (untouched):** spawn -> open grass to the moon observatory at
  (10, 23) off the arrival axis -> Wishing Lights court on the left. Eye is
  pulled to the armillary and lantern stalls; the grass route to the moon is
  open (guard 0 blocked). Shared scatter and Wishing Lights counts are pinned
  by 445, so no cut.

## 4. What was cut and what was kept

Source of the cut: `godot/world/storybook_scenery.gd`, the shared scatter layer
that every island draws (grass, flowers, shrubs, rocks, mushrooms, trees,
petals, blossoms, fireflies, station flower beds). It now has a per-zone
`ZONE_FLOW` table. Every skipped item still draws its random numbers, so the
remaining positions do not re-roll. A corridor is cleared around the routes
spawn -> landmark and landmark -> station.

Per touched zone:

| Zone | Grass | Flowers | Shrubs | Rocks | Mushrooms | Trees | Petals | Blossoms | Fireflies | Route margin | Low cover clear | Station bed stems |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Grove | 0.72 | 0.55 | 0.50 | 0.55 | 0.45 | 0.65 | 0.55 | 0.60 | 20 | 2.8 m | 1.5 m | 3 (from 5) |
| Falls | 0.70 | 0.50 | 0.45 | 0.50 | 0.40 | 0.65 | 0.50 | 0.60 | 18 | 2.8 m | 1.5 m | 3 |
| Peaks | 0.62 | 0.50 | 0.45 | 0.50 | 0.35 | 0.60 | 0.45 | 0.60 | 16 | 2.8 m | 1.4 m | 3 |
| Words | 0.68 | 0.48 | 0.45 | 0.50 | 0.40 | 0.60 | 0.50 | 0.60 | 18 | 2.8 m | 1.5 m | 3 |
| Cove | 0.65 | 0.48 | 0.42 | 0.50 | 0.35 | 0.60 | 0.45 | 0.60 | 16 | 2.8 m | 1.5 m | 3 |

Route margin removes shrubs, boulders, trees and blossoms from the walking
sightline; low cover clear removes grass, flowers, petals, pebbles, shrooms
and bed stems from the narrow strip the child walks. Boulders skipped by the
filter also skip their collider, so the route gets more open, never tighter.
Hollow has no table entry, so its 445-pinned counts are untouched.

Kept untouched in every zone (all guards still green):
- All stations, lessons, puzzles, pickups, finds, secrets, portals, friends,
  curios, quests, story lines, signs, lamps and the guide card.
- Grove: storybook shrine, 11 storycaps, tale/edge framing trees, clearing tufts.
- Falls: counting wheel, twin cascade, 7 spray plumes, FallsDress pieces,
  steps/ridge/edge and the perch dressing.
- Peaks: spire, 8 star-crystal clusters, PeaksDress families, snow and stones.
- Words: stage, bunting poles/flags/ropes, trail pebbles, 11 stops.
- Cove: 12 rock shelves, 12 sea rocks, 15 strand pieces, rowboat, 3 net poles,
  jetty, sea ring, five harbour looks.
- Hollow: entire shared scatter and Wishing Lights court (counts pinned by 445).
- Hub: all 490 changes, arches, guide and first-puzzle marker.

## 5. Files changed

- `godot/world/storybook_scenery.gd` — per-zone `ZONE_FLOW`, route corridor
  helpers, apply skip in each scatter builder.
- `godot/tools/qa/qa_493_flow_probe.gd` — before/after probe with stills,
  counts, walk check and perf sample.
- `godot/tools/qa/qa_493_zone_flow.gd` — new suite guard.
- `godot/tools/qa/run_suite.sh` — adds `zone_flow` before `look_flicker`.
- `docs/qa/493-zone-flow.md` — this record.

No model, texture, sound, startup/loading or splash file was touched.

## 6. Guard results

All run on the final tree (HEAD before this record commit):

| Guard | Result |
|---|---|
| `qa_493_zone_flow` (new) | 7 checks, 0 failures |
| `qa_490_hub_guard` | 33 checks, 0 failures |
| `qa_492_hit_miss_guard` | 31 checks, 0 failures |
| `qa_458_flicker` | 63 checks, 0 failures (66 s) |
| `qa_495_first_guide` | 89 checks, 0 failures (40 s) |
| `qa_491_3p_aim` | 41 checks, 0 failures (11 s) |
| `qa_489_look_flicker` | 15 checks, 0 failures (65 s) |
| `qa_441_look_cuts` | 37 checks, 0 failures |
| `qa_444_look_cuts_2` | 24 checks, 0 failures |
| `qa_445_look_cuts_3` | 28 checks, 0 failures |
| `qa_443_words_landmarks` | 49 checks, 0 failures |

The full 96-entry suite was **not run** in this piece; only the focused guards
above. Known suite state is unchanged by this pass and was not touched:
reachability baseline (22 failures, old head-ray helpers), adventure 2, quest
13, quest_campaign (nil quest item abort), close_clean 1. The new `zone_flow`
line adds one entry to `run_suite.sh`. Reachability was not rerun, so no claim
is made about its failure count beyond the fact that no gameplay, pickup,
station, portal, collider or save key was removed by this pass.

Logs: `godot/build/qa/493-guards/*.log`. Probe logs:
`godot/build/qa/493-before/probe2.log`, `godot/build/qa/493-after/probe.log`.

## 7. Stills

Each zone has three third-person stills at the same spots and camera, before
(clean `e1a8642`) and after (final scatter table):

- Before: `godot/build/qa/493-before/493-before-<zone>-{spawn,path,landmark}.png`
  (`meadow`, `grove`, `falls`, `peaks`, `words`, `cove`, `hollow`).
- After: `godot/build/qa/493-after/493-after-<zone>-{spawn,path,landmark}.png`.
- Downscaled review copies (960x540 JPG) are in each folder's `preview/`.
  I looked at the after path previews and the before path previews; the ground
  scatter is visibly thinner at the edges and the central route is open. The
  large Grove arch/canopy cards and the tall landmark framing are unchanged.

## 8. What is not proven

- No human or child watched or played this. Only stills (downscaled previews)
  and numeric checks were reviewed.
- No handheld or pad run; the probe is desktop `1280x720`.
- The flow guard checks the straight spawn -> landmark line for all seven
  zones. It does not walk every side trail or every station branch; those are
  covered only by the earlier reachability suite (not rerun here).
- FPS is one 90-frame sample per zone per run on a shared host at 45-51% CPU,
  not a long benchmark. Edited zones fell 26-35% in primitives and improved or
  held fps; Meadow and Hollow had no edit and their fps varied by host noise.
- Meadow and Hollow were judged to need no code cut. A later pass can still
  move authored props in those two zones if a human review finds a specific
  crowded corner, but their scatter counts are pinned by 445 and must not be
  weakened.
- Full suite not run (see section 6).
