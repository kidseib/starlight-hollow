# 725 — Pebblecount Cove opened up: shared scatter cut hard, strand 16 -> 12 (bar floor), harbour vignette with one soft lamp

Date: 31 December 2026.
Branch: `godot-development`. Start HEAD `1cedc98` (= origin, 11.126 shipped and
cleared, 724 audit GO, no must-fix), tracked tree clean (pre-existing untracked
`godot/**/*.uid` and `docs/qa/{662,665,666,677,703,706}` remain unstaged; no
other record was edited or committed). No rebase or force-push. Version
`godot-alpha.11.126` unchanged.

No QA bar, tolerance, check, gate, script list, version, export preset, build
folder or seal was changed. No lighting exposure, save path or other zone was
changed. Two product files only:
`godot/world/storybook_scenery.gd` (`ZONE_FLOW["cove"]` row and its comment),
`godot/world/adventure/island_runtime.gd` (`_add_cove_read_356` strand loop,
its call to `_add_cove_harbour_725`, and the new helpers `_add_cove_harbour_725`,
`_cove_harbour_prop`, `_cove_foot`).

Probe and scripts: `docs/qa/725/scripts/{probe_725.gd,run-725.sh,focused-725.sh,smoke-725.sh,cost-725.sh,before-725.sh,after-725.sh}`.
Logs kept in `docs/qa/725/logs/`. Stills in `docs/qa/725/{before,after}/`.

## 1. The brief targets checked against the real code first

Checked against the live 11.126 runtime at start (`docs/qa/725/logs/probe-725-before.log`,
taken on the unmodified `1cedc98` tree with the two product files reverted by
`before-725.sh` and the same probe as the after run; 46 checks, 3 failures: the
three new 725 target checks that are un-met before).

| Brief target | Before this piece (live) | Action in 725 |
| --- | --- | --- |
| 1. Rim rocks roughly half, keep landmarks, framing rocks and anything collided with or hiding a seam | `CoveRockShelves` **12** + `CoveSeaRocks` **12** = **24** rim rocks (445 already cut them 51 -> 24). Shared scatter `ScatterRocks` **20** | **Bar-blocked, kept at 24.** `qa_445_look_cuts_3` (the Cove's `qa_444` equivalent, suite entry `look_cuts_3`) pins `shelves == 12 and sea_rocks == 12` exactly, so a cut to 12 fails the suite. All 20 shared scatter rocks kept (`rocks` stays 0.50) and their 28 scatter tree/rock colliders are at identical coordinates |
| 2. Strand scatter roughly half, keep landmarks and colliders, raise no grass or flower density | Driftwood **6**, weed **5**, shells **5** = **16** strand pieces | Cut to **12** (drift **4**, weed **4**, shells **4**): one strand spot every 0.38 rad instead of 0.30, capped at 12. `qa_445` sets `COVE_STRAND_MIN := 12` / `COVE_STRAND_MAX := 18`, so 12 is the bar floor; the 16 -> 8 half cut is bar-blocked. No grass or flower density raised anywhere: shared scatter is cut hard instead (section 2) |
| 3. Harbour vignette: a few larger, calmer props framing the sight line to the water and the boats, and one soft light at the end of the path; small, hand-made, existing style and materials, no new systems, gameplay or meshes | No harbour vignette node; `lights` **6**; the view into the harbour is the authored hourglass, the rowboat, 3 net poles and the lesson booth on dense grass (9,611 tufts) | New `CoveHarbour725` group with 3 props from **existing** models: `HarbourLamp` (`meadow-path-lantern.glb`, the Meadow path lantern model, at `(3.6, 24.6)`, yaw -1.15, 2.19 m off the bowed walking line) with one child `CoveHarbourLamp` `OmniLight3D` (colour `#ffd489`, energy 0.55, range 5.5, `shadow_enabled = false`) at its head; `HarbourStack` (`cove-sea-rock.glb`, scale 2.35, at `(13.6, 20.2)`, yaw 0.6) east of the boat and nets; `HarbourLog` (`cove-driftwood.glb`, scale 1.55, at `(10.4, 25.4)`, yaw 1.35) at the rock's foot. The rock and log use the Cove's shared dress material; the lantern keeps its own existing materials |
| 4. Shadows and draw calls only go down; no new solid, collider or shadow caster except a new prop's own footprint, and say how many and why | Prop-like solids 36 (scatter 28 + prop 8), `StaticBody3D` 283, lights 6, shadow casters 313 | **2 footprint colliders added** (`HarbourStackFoot`, `HarbourLogFoot`), one child box under each of the two large props, because both stand on the reachable harbour green and the scatter boulders are solid for the same reason. Lamp: no collider (thin post, same as `ReturnLantern`). All 3 new props are `cast_shadow` OFF: **0 shadow casters added**. Measured: shadows down (313 -> 306), draws see section 3 (not down in the two harbour-facing views) |

## 2. What changed, and why

### Shared scatter cut for the Cove only (same RNG stream)

- `ZONE_FLOW["cove"]` in `storybook_scenery.gd`: `grass` 0.65 -> 0.16,
  `flowers` 0.48 -> 0.16, `shrubs` 0.42 -> 0.25, `mushrooms` 0.35 -> 0.18,
  `petals` 0.45 -> 0.14, `blossoms` 0.60 -> 0.22, `fireflies` 16 -> 8,
  `low_clear` 1.5 -> 2.2, `bed_leaves` 3 -> 2. **`rocks` 0.50, `trees` 0.60 and
  `route_margin` 2.8 are unchanged** so every scatter boulder and tree keeps
  its place and its solid collider. No other zone row was touched.
- The cut uses the existing `_keep_index` / `_flow_skip` after every RNG draw,
  so the shared random stream and every later position are unchanged. Proof:
  the 28 `SOLID725 cat=scatter` tree/rock colliders have identical coordinates
  before and after (`docs/qa/725/logs/probe-725-{before,after}.log`); `rocks`
  20 and `trees` 22 are identical.
- The Cove was never in the 493 flow pass that thinned Meadow, Grove, Falls,
  Words and Peaks: its row still had grass 0.65 and flowers 0.48. This is the
  same treatment Grove got in 719.
- `ScatterGrass`: **9,611 -> 2,278** (-7,333, -76.3%).
- `ScatterFlowerStems` / `Heads`: **610 -> 382** (-228, -37.4%). Only the
  wildflower loop and the hero clumps take the `flowers` value; the cluster
  blooms and the station beds (`bed_leaves` 2 now) are not flow-thinned and
  stay, which is why flowers fall less than grass and why 382 is still a
  flower-scattered floor.
- `ScatterShrubs` 11 -> 7, `ScatterMushroomStems/Caps` 8 -> 4,
  `ScatterPetals` 73 -> 21, `ScatterBlossoms` 5 -> 1 (these are single mesh
  nodes, so 4 nodes leave the tree), fireflies 16 -> 8.
- Shared scatter total (ground families included): **10,468 -> 2,839**
  (-7,629, -72.9%). Ground scatter total: **10,279 -> 2,710** (-73.6%).
- `ScatterClouds` 56, `ScatterRidgeNear/Far` 20/24: unchanged (sky, not ground).

### Strand line cut to the 445 floor

- `_add_cove_read_356`: `while strand_angle < PI and strand_i < 12:` and
  `strand_angle += 0.38` (was `PI` and 0.30). Result **12** pieces: drift **4**,
  weed **4**, shells **4** (was 6 / 5 / 5 = 16).
- `qa_445_look_cuts_3` (unchanged) still passes both bars it pins: the rim rocks
  `shelves == 12 and sea_rocks == 12`, and the strand sum inside 12..18. Its
  PASS line now reads `got 12: 4 + 4 + 4` (was `got 16: 6 + 5 + 5`).
- Rim rocks were not changed (section 1, bar-blocked).

### Harbour vignette `CoveHarbour725`

All of it is one new `Node3D` child of the island, built at the end of
`_add_cove_read_356` by `_add_cove_harbour_725(mat, path_pts, keep)`. Each prop
is skipped if `_cove_spot_clear` rejects its spot against the bowed path
points and the keep-clear list.

- **`HarbourLamp`** — the existing `meadow-path-lantern.glb` (one mesh, 5
  surfaces, its glass already emissive at 3.2), instantiated as the Meadow's
  path lanterns are, sunk 0.05 m, turned yaw -1.15 so its arm and lamp head
  face the harbour, with `cast_shadow` OFF on its mesh. At `(3.6, 24.6)` it
  stands 2.19 m off the bowed spawn -> lighthouse line on the harbour side, at
  the harbour edge of the walk, 4.0 m from the rowboat, 2.5 m from the
  hourglass and 5.5 m from the harbour stand. Child `CoveHarbourLamp`
  (`OmniLight3D`): colour `#ffd489`, energy 0.55, `omni_range` 5.5,
  `shadow_enabled = false`, local `(0, 1.92, -0.34)` -> world `(3.91, 2.79, 24.46)`.
  No collider, no script, no target, no story line.
- **`HarbourStack`** — the existing `cove-sea-rock.glb` (the rounded sea stack
  with wet foot and weed) at `(13.6, 20.2)`, yaw 0.6, scale 2.35 (about 4.1 m
  tall, 3.7 m across), 5.5 m east-north-east of the rowboat and 3.6 m east of
  the farthest net pole, on the open harbour green between the nets and the
  east rim. Its foot is one `StaticBody3D` child `HarbourStackFoot` with one
  `BoxShape3D` (local size 1.064 x 0.723 x 1.021, centre `(0, 0.36, 0)`,
  layer 1, mask 0), so the box turns and scales with the model; world footprint
  about 2.5 x 2.4 m, bottom 0.06 m above the terrain
  (`SOLID725 HarbourStackFoot @(13.60,20.20) y=0.96 gap=0.03`).
- **`HarbourLog`** — the existing `cove-driftwood.glb` at `(10.4, 25.4)`,
  yaw 1.35, scale 1.55 (about 3.9 m long), at the foot of the stack on the
  boat side. Foot `HarbourLogFoot`, one `BoxShape3D` (local size 2.26 x 0.55 x
  0.48, centre `(0, 0.275, 0.06)`), world footprint about 3.5 x 0.75 m, bottom
  0.02 m above the terrain (`SOLID725 HarbourLogFoot @(10.40,25.40) y=0.95 gap=0.02`).
- **What was kept and why:** the rowboat at `(7.5, 21)` (0.00 m off, 445 bar
  0.3 m), the 3 net poles at `(9.30,19.90)`, `(10.00,21.30)`, `(8.90,23.00)`
  (farthest 2.52 m from the boat, 445 bar 3.5 m), the jetty on the north shore,
  the sea ring, the lighthouse, all 8 lesson booths with their 5 harbour looks,
  trim on all 8 and 5 wood colours (all pinned by 445), the rim rocks and the
  authored hourglass at `(5.8, 23.5)`.
- **Draw cost of the vignette:** the three props draw 7 times when visible (the
  lantern model is one mesh with 5 surfaces, the rock and the log are one
  surface each) and add 5 material keys (the lantern's own five materials).

## 3. Measured counts before and after

Probe: `docs/qa/725/scripts/probe_725.gd`, windowed D3D12 on the real GPU,
1280x720 request. Logs `docs/qa/725/logs/probe-725-{before,after}.log`. Before
was taken on the unmodified `1cedc98` tree (the two product files reverted by
`before-725.sh`, same probe), after on the final tree. Before: **46 checks /
3 failures** (42 s) — the 3 failures are `725 the Cove shared scatter is cut
hard (grass 9611 <= 2700, flowers 610 <= 500, stems == heads)`, `725 the
harbour vignette has cast_shadow off everywhere and only the two large props'
footprint colliders (geoms 0, feet [], shadow_on 0)` and `725 one soft harbour
lamp glows with no shadow (OmniLight3D, energy > 0, range >= 5)`. After:
**48 checks / 0 failures** (42 s). Every walk, stop-room, ground, overlap and
pickup line is identical before and after.

### Dress pieces, scatter and world

| Piece | Before | After |
| --- | ---: | ---: |
| `CoveRockShelves` / `CoveSeaRocks` (rim rocks) | 12 / 12 (24) | 12 / 12 (24) |
| `CoveStrandDriftwood` / `CoveStrandWeed` / `CoveStrandShells` | 6 / 5 / 5 (16) | **4 / 4 / 4 (12)** |
| `CoveNetPoles` | 3 | 3 |
| Rowboat at `(7.5, 21)` | gap 0.00 m | gap 0.00 m |
| Booths / looks / trimmed / wood colours | 8 / 5 / 8 / 5 | 8 / 5 / 8 / 5 |
| `ScatterGrass` instances | 9,611 | **2,278** |
| `ScatterFlowerStems` / `ScatterFlowerHeads` | 610 / 610 | **382 / 382** |
| `ScatterShrubs` | 11 | **7** |
| `ScatterRocks` | 20 | 20 |
| `ScatterTrees` (BirchTree 12 / CommonTree 10) | 22 | 22 |
| `ScatterBlossoms` (mesh nodes) | 5 | **1** |
| `ScatterMushroomStems` / `ScatterMushroomCaps` | 8 / 8 | **4 / 4** |
| `ScatterPetals` | 73 | **21** |
| **Shared scatter total** | **10,468** | **2,839** (-7,629, -72.9%) |
| Ground scatter total (`scatter_ground`) | 10,279 | **2,710** (-73.6%) |
| `ScatterClouds` / `ScatterRidgeNear` / `ScatterRidgeFar` | 56 / 20 / 24 | 56 / 20 / 24 |
| Fireflies | 16 | **8** |
| Stations / puzzles / friends / portals / secrets / curios | 6 / 2 / 4 / 1 / 4 / 3 | 6 / 2 / 4 / 1 / 4 / 3 |
| Prop-like solids (prop + scatter) | 36 (8 + 28) | **38 (10 + 28)** |
| Solid list (probe, all categories) | 44 (scatter 28, prop 8, target 8) | **46 (scatter 28, prop 10, target 8)** |
| `StaticBody3D` in the island / top-level solids / camera occluders | 283 / 1 / 184 | **285** / 1 / 184 |
| Lights in the island | 6 | **7** (`CoveHarbourLamp`) |
| Shadow-casting geometry nodes | 313 | **306** |
| FunPass pickups (crouch-only, covers, pads, pots, puffs) | 0 (Cove has none) | 0 (Cove has none) |

The before probe read 313 shadow casters and an earlier before run 310; the
after runs read 305 and 306. The 4 blossom nodes removed by the cut account for
4; the island's tide oddity (`island_oddities.gd`) mints 0-2 random floating
props while the probe runs, which moves the node, draw and shadow counts by up
to 2. The three new props cast no shadow.

### Dress height and grounding

`min_bottom_y` (lowest dress mesh bottom against its reference): **-1.77 m**
both runs, `CoveSeaRocks@(-53.3,-2.3)` standing in the sea (sea datum -1.5 m;
the rim rocks sit at the cliff foot by design). Ground families before ->
after:

| Family | Ref | Before min gap / bottom y | After min gap / bottom y |
| --- | --- | --- | --- |
| `CoveRockShelves` | sea (-1.5) | -0.16 / [-1.66..-1.66] | -0.16 / [-1.66..-1.66] |
| `CoveSeaRocks` | sea (-1.5) | -0.27 / [-1.77..-1.70] | -0.27 / [-1.77..-1.70] |
| `CoveStrandDriftwood` | terrain | -0.03 / [0.48..1.10] | -0.04 / [0.52..1.05] |
| `CoveStrandWeed` | terrain | -0.07 / [0.50..1.10] | -0.07 / [0.49..1.02] |
| `CoveStrandShells` | terrain | -0.05 / [0.56..1.06] | -0.04 / [0.54..1.02] |
| `CoveNetPoles` | terrain | -0.05 / [0.81..0.86] | -0.05 / [0.81..0.86] |

New props: `HarbourStackFoot` gap 0.03 m, `HarbourLogFoot` gap 0.02 m; the
harbour lamp mesh sits 0.05 m into the terrain. Whole ground check (904-987
rows: dress families, rowboat, jetty, the 3 harbour props, up to 400 scatter
instances per family): floating > 0.30 m **3** both runs (the thin
`LighthouseGallery` at 5.93 m, `CoveJetty` dress at 0.51 m and one mushroom cap
at 0.30-0.31 m), sunk < -1.20 m **0** both runs, lowest -0.47 m
(`ScatterRocks@(36.7,17.1)`, unchanged).

### Harbour vignette

| Measure | Before | After |
| --- | --- | --- |
| `CoveHarbour725` node | absent | present (`geoms=3`, `bodies=2`, `shadow_on=0`) |
| Harbour meshes / nodes | 0 | `MeadowPathLantern@(3.6,0.9,24.6)`, `CoveSeaRock@(13.6,1.0,20.2)`, `CoveDriftwood@(10.4,1.0,25.4)` |
| Lamp | none | `CoveHarbourLamp` `OmniLight3D` at `(3.91,2.79,24.46)`, `#ffd489`, energy 0.55, range 5.5, shadow off |
| Footprint colliders | 0 | 2: `HarbourStackFoot` (gap 0.03), `HarbourLogFoot` (gap 0.02) |
| Nearest new prop to the rowboat | — | 5.27 m (`CoveDriftwood`) |
| Drawn-block overlaps (rowboat, 3 nets, 3 harbour props) | 4 blocks, 0 overlaps, min gap 0.42 m | 7 blocks, 0 overlaps, min gap 0.42 m (unchanged pair rowboat / net0) |
| Harbour sight line (after only) | — | from the walking line: rowboat, lamp, stack, log and lamp light all clear from the path bend `(1.41,21.31)`; from the harbour camera: all 5 targets in frame at (48%,56%), (35%,63%), (63%,43%), (69%,61%), (35%,55%) and clear (solid layer 1) |

The sight ray uses the solid layer 1 only and ignores camera occluders; the
authored hourglass `(5.8, 23.5)` and the `cove-shell-two` curio aim box at
`(9.0, 23.0)` sit on layer 2 (aim volumes) and are not in the solid list.

### View mesh, draw and primitive counts

`frame_draws` / `frame_prims` are engine rendering counters averaged over 6
settled frames at `low-tide`; `nodes`, `surfaces`, `instances`, `tris`,
`materials`, `material_keys` are the visible scene-mesh tally for the island
and world at that camera.

| View | Measure | Before | After | Change |
| --- | --- | ---: | ---: | ---: |
| cove-arrival | frame draws / prims | 366.0 / 551,753.0 | **371.0 / 290,600.0** | **+5.0** / -261,153 (-47.3%) |
| | nodes / surfaces | 353 / 364 | 349 / 364 | -4 / 0 |
| | instances / triangles | 11,611 / 602,877 | 3,750 / 339,966 | -7,861 / -262,911 (-43.6%) |
| | materials / keys | 230 / 163 | 231 / 168 | +1 / +5 |
| cove-harbour | frame draws / prims | 327.0 / 547,286.0 | **334.0 / 286,783.0** | **+7.0** / -260,503 (-47.6%) |
| | nodes / surfaces | 371 / 382 | 367 / 382 | -4 / 0 |
| | instances / triangles | 11,629 / 613,253 | 3,768 / 350,342 | -7,861 / -262,911 (-42.9%) |
| | materials / keys | 247 / 163 | 248 / 168 | +1 / +5 |
| cove-shore | frame draws / prims | 82.0 / 440,451.0 | **80.0 / 179,494.0** | -2.0 / -260,957 (-59.2%) |
| | nodes / surfaces | 410 / 421 | 406 / 421 | -4 / 0 |
| | instances / triangles | 11,668 / 634,281 | 3,807 / 371,370 | -7,861 / -262,911 (-41.5%) |
| | materials / keys | 267 / 169 | 268 / 174 | +1 / +5 |
| cove-strand-east | frame draws / prims | 108.0 / 464,182.0 | **108.0 / 203,769.0** | 0.0 / -260,413 (-56.1%) |
| | nodes / surfaces | 354 / 365 | 350 / 365 | -4 / 0 |
| | instances / triangles | 11,612 / 603,093 | 3,751 / 340,182 | -7,861 / -262,911 (-43.6%) |
| | materials / keys | 231 / 160 | 232 / 165 | +1 / +5 |
| cove-strand-west | frame draws / prims | 85.0 / 439,017.0 | **84.0 / 177,068.0** | -1.0 / -261,949 (-59.7%) |
| | nodes / surfaces | 335 / 346 | 331 / 346 | -4 / 0 |
| | instances / triangles | 11,593 / 592,501 | 3,732 / 329,590 | -7,861 / -262,911 (-44.4%) |
| | materials / keys | 213 / 159 | 214 / 164 | +1 / +5 |

Read this honestly: **primitives, triangles and instances fall by 42-60% in
every view, and the cut removes 4 draw nodes (the blossom meshes) in every
view, but frame draws rise +5 in the arrival view and +7 in the harbour view**,
because the three requested harbour props draw 7 times when in view (the
reused path lantern model is one mesh with 5 surfaces, the rock and log one
each). Shore, east and west views are down or flat. One repeat of the after
probe (same final tree, before the strand cap) read 370.0 / 333.0 in arrival /
harbour, and the tide oddity adds up to 2 random prop nodes. The +5 material
keys in every view are the lantern's own five existing materials. So "shadows
only go down" holds (313 -> 306, none added); "draw calls only go down" holds
for the scatter cut itself but **not** for the vignette's two views.

### `COST688` lines and seat frame time

`qa_roll_stand` windowed, from `docs/qa/725/logs/smoke-{before,after}-roll_win.log`:

| Line | Before | After |
| --- | --- | --- |
| `COST688 frames_seat` | `frames=195 before_mean_ms=16.52 lit_frame_ms=16.28 after_mean_ms=16.66 p95_ms=17.13 max_ms=17.28 over_22_2=0` | `frames=195 before_mean_ms=16.52 lit_frame_ms=17.03 after_mean_ms=16.67 p95_ms=17.12 max_ms=17.39 over_22_2=0` |
| `COST688 view pairs` (Meadow stand camera) | `view pairs=12 add_draws=7.58 add_prims=1061.2` | `view pairs=12 add_draws=5.67 add_prims=626.0` |
| `COST688 tick` windowed | `outside_mean_us=0.51 inside_mean_us=1.00` | `outside_mean_us=0.71 inside_mean_us=1.15` |
| `ROLL688 mesh` | `draws=9 tris=1460 materials=3` | `draws=9 tris=1460 materials=3` |

Seat readings, `docs/qa/725/scripts/cost-725.sh`, three runs of `qa_roll_stand`
windowed 1280x720, 116 PASS / 0 FAIL each, logs
`docs/qa/725/logs/seat-{1,2,3}.log` and `seat-summary.txt`:

| Seat run | `after_mean_ms` | `lit_frame_ms` | `p95_ms` | `max_ms` | `over_22_2` |
| --- | ---: | ---: | ---: | ---: | ---: |
| 1 | **16.68** | 16.70 | 17.08 | 17.33 | 0 |
| 2 | **16.68** | 16.78 | 17.39 | 17.59 | 0 |
| 3 | **16.67** | 17.16 | 17.19 | 17.73 | 0 |

11.126 read 16.68 / 16.67 / 16.66 ms (audit) with 723's own kept 16.68 / 16.71 /
16.67. **725: 16.68 / 16.68 / 16.67 ms — it did not move** (+0.00 / +0.01 /
+0.01 ms, inside run variance). `COST688 view pairs` on the Meadow stand camera
moved 7.58 -> 5.67 draws and 1061 -> 626 prims, and the three seat runs read
5.75/7.92/9.08 draws and 692/1356/1625 prims on that same unchanged Meadow
window, so that line varies run to run and no Cove claim is made from it.

## 4. Walk, grounded props, pickups, overlaps and colliders

Injected-W walks in the probe (`arrival_to_light`, `south_lane`, all 8 lesson
stops and all 4 friends), before and after identical line for line: 0 holes,
0 below-floor samples, 0 stall frames, all reached, all ending on the floor
(clearance 0.02 m); `arrival_to_light` and `south_lane` keep their exact paths
and reach. `qa_493_zone_flow` is identical in all 7 zones:
`FLOWGUARD zone=cove line=18.0 m checked=14.6 m samples=30 blocked=0` (and the
same line for Meadow, Grove, Falls, Peaks, Words, Hollow).

- **Solid <-> walk-through changes: two.** `HarbourStackFoot` and
  `HarbourLogFoot` are new solid props (`prop` 8 -> 10). Nothing else changed:
  all 28 scatter tree/rock colliders, the scatter counts `rocks` 20 and `trees`
  22, and the existing Cove prop colliders keep their exact coordinates. No
  collider was removed. The lamp, the cut strand and the cut scatter had no
  colliders and leave none behind.
- **Orphan colliders: 0** in both runs.
- **Prop solids** (`QA725 solids`): 46 bodies, prop-like 37 checked (35 before),
  floating > 0.30 m **3** both runs (`LighthouseGallery` 5.93 m,
  `CoveJettyDeck` 2.98 m and `LighthouseShaft` 0.54 m — all pre-existing,
  unchanged), sunk < -1.20 m **0** both runs, lowest -0.55 m
  (`CoveSeaEdgeGuard`, unchanged). The two new feet are at 0.03 m and 0.02 m.
- **Collider overlaps** (`QA725 overlap`, plan AABB of prop-like colliders):
  33 -> 35 rectangles, the same 3 pre-existing lighthouse parent/child pairs
  (13.24 m^2), **0 new overlapping pairs**. Dress blocks (rowboat, 3 nets, 3
  harbour props): 0 overlaps, min gap 0.42 m.
- **Pickups:** the Cove has no FunPass pickups (`pickups=0`, no `fun_pass`), so
  the pickup-against-solid check has nothing to test and prints nothing.
- **Stop surroundings:** ground pieces near the stop 9,751 -> 2,412; within
  4 m 706 -> 163; within 5 m 1,292 -> 293; nearest stop distance 0.96 -> 1.04 m.

## 5. Stills

`docs/qa/725/{before,after}/725-<tag>-cove-{arrival,harbour,shore,strand-east,strand-west}-{day,noon}.png`,
captured by the probe, 1280x720 on the real GPU, day = `low-tide`, noon =
`green-noon`. **Camera note:** `docs/qa/715/` holds only the Falls still set;
the Cove has no 715 stills. The existing Cove camera set on disk is the 356 set
(`qa_356_cove_views.gd`: arrival `(0,30)` -> lighthouse, harbour `(4.5,27.5)` ->
`(8.5, ground+1.0, 20)`, shore `(0,-40)` -> jetty, strand-east `(30,14)` ->
`(44,-0.5,18)`, strand-west `(-28,14)` -> `(-44,-0.5,16)`), so those five names
and stands were used. I viewed all 20 stills (10 before, 10 after), downscaled
to 960 px wide; the originals are in the folders.

- **cove-arrival (day, noon), before:** the child stands on the broad dirt lane
  facing the lighthouse; both lesson booths, the signpost, the hourglass at
  right and the booth trim read; the ground is dense with grass tufts and
  white/pink flowers. **After:** the same lane, lighthouse, booths and
  hourglass, on an open yellow-green floor with soft scattered tufts and a few
  flowers; the new path lantern stands right of the lane (about 65% across,
  dark post with its lamp head) and the new harbour rock shows as a big grey
  rock at the right edge (about 91%) near the rim. It reads open.
- **cove-harbour (day, noon), before:** the authored hourglass frame is large in
  the centre foreground; behind it the small rowboat and the net poles are half
  lost in tall grass and flowers; the right half is dense grass up to the big
  foreground tree. **After:** the open green shows the harbour corner: the
  hourglass still centre (authored, unchanged), the rowboat clear behind it,
  the net poles with their floats right of the boat, the warm path lantern at
  the left (35% across, glowing head and dark cap at the harbour edge of the
  path), the big rounded harbour rock at centre-right (63% across, 43% down)
  with the beached driftwood log in front of it pointing back toward the boat,
  the cove-add booth and shell pile behind and the sea/hills band above. The
  foreground tree stays at the right edge. **My reading: the Cove reads open
  here, and the vignette reads as a place — a harbour corner with a lamp at the
  path, the boat, the drying nets, a breakwater rock and a log — not a pile of
  props.** The one odd note is that the hourglass still stands between this
  stand and the boat; it did before too, and it is authored content, not dress.
- **cove-shore (day, noon), before/after:** the north jetty with its lamp and
  mooring posts against the big pale sky-static hill; before with dense
  foreground grass and a small sprout clump, after with a sparse open floor and
  one strand driftwood log lying near the stand. Jetty, posts and sea unchanged.
- **cove-strand-east (day, noon), before/after:** the east green with the
  pebble/shell puzzle shapes at left, two rim shelves at the strand line and the
  open sea beyond; before thickly grassed and flowered, after open with sparse
  tufts, the shells/shelves and two trees unchanged, a strand log on the right
  rim.
- **cove-strand-west (day, noon), before/after:** the west strand looking out
  over the sea with the rim rocks (dark and pale mounds) and the sky-static
  islets; before dense grass and flower dots; after open grass with sparse
  tufts and only a few flowers. This view is noticeably barer than before —
  still grass, not bald ground, but a human should look at it.
- Stills are look evidence only, not a play-feel proof.

## 6. Focused probes and smoke set

Focused probes (`docs/qa/725/scripts/focused-725.sh`), run the same way before
(unmodified `1cedc98` tree) and after (final tree); headless, logs
`docs/qa/725/logs/focused-{before,after}-*.log` and `-summary.txt`:

| Probe | Before | After | Notes |
| --- | --- | --- | --- |
| `qa_441_look_cuts` | exit 0, 37 / 0 | **exit 0, 37 / 0** | PASS set identical |
| `qa_443_words_landmarks` | exit 0, 49 / 0 | **exit 0, 49 / 0** | identical |
| `qa_444_look_cuts_2` (Grove) | exit 0, 24 / 0 | **exit 0, 24 / 0** | identical |
| `qa_445_look_cuts_3` (Cove, suite `look_cuts_3`) | exit 0, 28 / 0, `strand=6+5+5` | **exit 0, 28 / 0, `strand=4+4+4`** | only line changed: `445 the Cove strand is cut from 33 to about 15 (got 16: 6 + 5 + 5)` -> `(got 12: 4 + 4 + 4)`; rim 12/12, boat, nets, booths lines identical |
| `qa_362_words_check` (not in suite) | 59 / 1 | **59 / 1** | same pre-existing failure |
| `qa_366_falls_check` (not in suite) | 52 / 4 | **52 / 4** | same 4 pre-existing failures |
| `qa_611_windperch` | exit 0, 40 / 0 | **exit 0, 40 / 0** | identical |
| `qa_493_zone_flow` | exit 0, 7 / 0 | **exit 0, 7 / 0** | all 7 zone lines identical, `cove line=18.0 m checked=14.6 m samples=30 blocked=0` |
| `collision_smoke` | exit 0, 103 PASS / 0 | **exit 0, 103 PASS / 0** | identical |
| `island_hours_smoke` | exit 0, 290 PASS / 0 | **exit 0, 290 PASS / 0** | identical |
| `qa_ground_sites` | exit 0, 50 / 0 | **exit 0, 50 / 0** | identical |
| `qa_crown_density` | exit 0, 8 / 0 | **exit 0, 8 / 0** | identical |
| `collision_audit` | 0 failure(s) | **0 failure(s)** | identical |
| `qa_village_stalls` | exit 0, 18 / 0 | **exit 0, 18 / 0** | identical |
| `qa_path_lanterns` | exit 0, 7 / 0 | **exit 0, 7 / 0** | identical |
| `qa_490_hub_guard` | 39 checks / 0 | **39 checks / 0** | identical |
| `first_sixty_smoke` | exit 0, 23 / 0 | **exit 0, 23 / 0** | identical |

The sorted PASS/FAIL line set of every focused probe is identical before and
after apart from the one intended `qa_445` strand line above. `qa_441`, `qa_443`
and `qa_444` have no Cove lines; `qa_445_look_cuts_3` is the Cove's `qa_444`
equivalent. No other zone file changed (`git diff --name-only` shows only
`godot/world/storybook_scenery.gd`, `godot/world/adventure/island_runtime.gd`
and `docs/qa/725/`), so Meadow, Grove, Falls, Peaks, Words, Hub and Hollow stay
byte-identical.

Smoke set (`docs/qa/725/scripts/smoke-725.sh`, fresh data root and out dir per
run; before logs `smoke-before-*`, after logs `smoke-after-*`):

| Run | Before exit / checks | After exit / checks | After detail |
| --- | --- | --- | --- |
| `qa_roll_stand` windowed | 0, 116 / 0 (180 s) | **0, 116 / 0 (181 s)** | `COST688` lines in section 3; `ROLL688 mesh draws=9 tris=1460 materials=3` |
| `qa_roll_stand` headless | 0, 108 / 0 (113 s) | **0, 108 / 0 (114 s)** | `ROLL688 mesh` same |
| `qa_third_person` windowed | 0, 56 / 0 (48 s) | **0, 56 / 0 (49 s)** | — |
| `qa_third_person` headless | 0, 54 / 0 (34 s) | **0, 54 / 0 (34 s)** | — |
| boot windowed (`--qa-build-170`) | 0, 38 / 0 (59 s) | **0, 38 / 0 (58 s)** | `BUILD170_EXPORT ok=true checks=38 failures=0`, stills written to the out dir |
| boot headless (`--qa-build-170`) | 0, 37 / 0 (29 s) | **0, 37 / 0 (28 s)** | `BUILD170_EXPORT ok=true checks=37 failures=0` |
| `hit_miss` | 0, 36 checks / 0 (7 s) | **0, 36 checks / 0 (7 s)** | own summary format |
| `qa_feel` windowed | 0, 13 / 0 (48 s) | **0, 13 / 0 (47 s)** | — |

The PASS/FAIL check sets of the eight smoke runs are identical before and
after. The windowed smoke set ran alone on the GPU for each tag.

Full headless suite after the change (`GODOT=.toolchain/Godot_v4.7.2-stable_win64_console.exe
QA_LOG_DIR=build/qa/725-suite bash godot/tools/qa/run_suite.sh`; started on the
final tree after the after probe, focused set, smoke set and seat runs were
complete, finished 2026-12-31 17:15:03 UTC on commit `99b6882` with the
pre-existing untracked files still untracked, which is why its `tree=` line
reads `dirty`): **127 entries, 5,346 PASS lines, 0 FAIL lines, exit 0, SUITE
PASSED.** Kept logs: `docs/qa/725/logs/suite-725-summary.txt` (the exit, entry,
PASS and FAIL counts and the verdict) and `docs/qa/725/logs/suite-725-console.txt`
(the 127 `ok` lines, the verdict, the summary path and `EXIT=0`; the stray
`p11-kit` message the background shell printed as its first line is from the
shell profile, not the suite, and is not kept). The summary refers to the run
folder `build/qa/725-suite/` (127 per-entry logs), which is gitignored and not
committed. `docs/qa/725/logs/SHA256SUMS.txt` lists the SHA-256 of all 71 kept
files in that folder.

## 7. What is not proven, and what needs a human

- **Accepted by the owner (31 December 2026).** The three deviations below are
  accepted and are recorded deviations, not open failures: the rim rocks stay
  at 24 because `qa_445_look_cuts_3` pins 12 + 12 exactly; the strand floors at
  12 (the 445 floor); and the arrival and harbour draw calls rise by 5 and 7
  from the three new props.
- **The look goal is not proven.** "The Cove reads open" and "the harbour
  vignette reads as a place" are my reading of 20 stills and the counts, not a
  child or human playtest. In the `cove-strand-west` stills the ground after is
  close to plain yellow-green with sparse tufts and few flowers; a human look at
  that view, at `cove-arrival` and at `cove-harbour` is needed.
- **The rim rock half cut is bar-blocked.** `qa_445_look_cuts_3` pins
  `CoveRockShelves == 12` and `CoveSeaRocks == 12`; cutting 24 -> 12 fails the
  suite. 725 changed no rim rock. The shared scatter rocks (20) were kept on
  purpose for the same class of reason (their colliders).
- **The strand half cut is bar-blocked.** `qa_445` floor is 12; 725 cut 16 -> 12
  (4 / 4 / 4) and stopped at the floor. A cut to 8 needs the 445 strand floor
  re-opened by the owner.
- **Draw calls did not go down in two of five views.** The cut removes 4 draw
  nodes (blossom meshes) and 42-60% of primitives/triangles in every view, but
  frame draws rose +5 (arrival 366 -> 371) and +7 (harbour 327 -> 334) because
  the requested vignette props draw 7 times when visible. Shore fell 82 -> 80,
  east was flat 108 -> 108, west fell 85 -> 84. The tide oddity moves the counts
  by up to 2 between runs and an earlier after run read 370 / 333. If "draw
  calls only go down" is a hard per-view bar, the vignette needs a one-draw
  lamp (a new mesh, which the brief forbade while an existing prop does the
  job) or must be dropped; that is an owner call.
- **Two new colliders, untested by hand.** `HarbourStackFoot` and
  `HarbourLogFoot` are grounded boxes (0.03 m and 0.02 m) under the rock and the
  log. The walks (arrival, south lane, 8 stops, 4 friends) and the zone flow
  line pass with no snag, but walking into the rock or the log from every side
  was not played. The path lamp has no collider (like `ReturnLantern`), so a
  child can walk through its post; the lamp is 2.19 m off the walked line.
- **Sight line caveats.** The measurement uses the solid layer 1 and ignores
  camera occluders. With aim boxes included, the ray from the harbour stand
  camera to the rowboat meets the authored hourglass aim box and the ray to the
  stone meets the `cove-shell-two` curio aim box at `(9.0, 23.0)`; visually the
  stills show both the boat and the rock, but the hourglass does stand in the
  centre foreground of the `cove-harbour` view (as before).
- **Flowers fall less than grass** (610 -> 382, -37%) because cluster blooms
  and the station beds are outside the flow cut (beds now 2 leaves). If the Cove
  wants fewer flowers still, that is a look call.
- **Materials and keys.** The reused Meadow lantern adds +5 material keys
  (168 vs 163 in arrival) and +1 active material in every view; materials are
  the lantern's own existing five. No new material or shader was authored.
- **Probe changes.** The 725 probe was refined before the kept logs: the
  harbour check expects the two named foot bodies, the harbour sight ray uses
  solid layer 1 and the harbour view camera, and harbour ground rows are taken
  per prop. The kept before run used the same final probe on the reverted tree.
  The overlap-dress check uses circular bounds radii; the stop-room/ground piece
  counts include up to 2 randomly minted tide props. The dress min height
  (-1.77 m) is the sea-rock foot in the water, not a floating prop.
- **One machine / renderer / run, two hours only.** Windows D3D12 on AMD Radeon
  Graphics, Dummy audio, 1280x720 window request. No hardware controller, touch,
  ROG Ally, night/mist/golden hour, GL branch or exported build was checked for
  the new look; the boot smoke checks the boot path only. No full clean-tree
  export, seal or Desktop copy was run or touched; `godot/VERSION` stays
  `godot-alpha.11.126`.
- **Human look needed:** `cove-arrival` (lamp and rock right of the lane),
  `cove-harbour` day and noon (hourglass foreground, lamp, rock and log
  reading as a harbour corner), `cove-strand-west` (nearly plain floor after)
  and `cove-strand-east`, and whether 2,839 shared scatter pieces (2,278 grass,
  382 flowers) is the right density for the Cove.
