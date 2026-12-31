# 719 — Whispering Grove (Letterleaf Grove) opened up: shared scatter cut hard, guardian and keyhole moved clear of the S-trail, guardian collider added

Date: 31 December 2026.
Branch: `godot-development`. Start HEAD `5219395` (= origin, docs 11.125),
tracked tree clean (pre-existing untracked foreign files remain unstaged; no
other record was edited or committed). No rebase or force-push. Version
`godot-alpha.11.125` unchanged.

No QA bar, tolerance, check, gate, script list, version, export, build, seal or
Desktop copy was changed. No lighting exposure, save path or other zone was
changed. Three product files only:
`godot/world/storybook_scenery.gd` (`ZONE_FLOW["grove"]`),
`godot/world/adventure/grove_story.gd` (`_build_guardian`),
`godot/world/adventure/island_runtime.gd` (`_add_meadow_answer`).

## 1. The brief targets checked against the real code first

Checked against the live 11.125 runtime at start
(`docs/qa/719/logs/probe-719-before.log`, taken on the unmodified `5219395`
tree with the three product files stashed and the same probe):

| Brief target | Before this piece | Action in 719 |
| --- | --- | --- |
| 1. Guardian and keyhole 2–3 m off the lane | 444 had already moved the guardian off the arrival axis to `(-5.20, 22.40)` (axis 5.20 m) and the keyhole to `(-2.80, 25.00)` (axis 2.80 m). **New finding:** both still sat on the bowed spawn -> trail `(-19, 9)` walked lane: guardian **0.50 m**, keyhole **1.08 m**. The guardian had **no collider** (`bodies=0`) | Moved the guardian to `(-7.40, 24.20)` (route lane 0.50 -> **2.34 m**, axis 7.40 m) and gave it one cylinder collider; moved the keyhole south along the axis to `(-2.80, 22.60)` (route lane 1.08 -> **2.37 m**, spawn 7.54 -> 9.81 m). Keyhole x is pinned at -2.8 by `qa_444` (section 7) |
| 2. Delete the 18 kerb stones | **Already done by 444:** `GroveEdges` is absent (`edges=false`), 0 kerb stones | Confirmed, no work. The arrival path still reads as a path in all stills |
| 3. Thin the tufts hard to about 150 | **Already done by 444:** `ClearingTufts` = **150** (pinned by `qa_444` 140..160) | Kept at 150, no work |
| 4. Check other Grove dress families | Shared `StorybookScenery` scatter for Grove: `ScatterGrass` **10,718**, `ScatterFlowerStems/Heads` **682**, `ScatterShrubs` 16, `ScatterRocks` 21, `ScatterTrees` 26 (CommonTree 16, BirchTree 10), `ScatterBlossoms` 4, clouds 56, ridges 20 + 24, fireflies 20; Grove-only: tufts 150, moss 1, `GroveStorycaps` 11 | Cut grass 0.72 -> 0.16 and wildflowers 0.55 -> 0.16: **10,718 -> 2,370** grass, **682 -> 407** flower stems/heads, shared scatter total **11,567 -> 2,944** (-8,623, -74.5%). Shrubs, rocks, trees, blossoms, clouds, ridges, fireflies, tufts, moss and storycaps kept unchanged |
| 5. Colliders matched to props | 34 prop-like solids (29 scatter tree/rock + 5 prop): 0 floats, 0 sinks, 0 overlaps, 0 orphans; 40 pickup proxies + 56 target bodies + 14 glide bodies + 3 pot bodies are separate systems | 35 prop-like solids after (the new `GuardianBody`); all 29 scatter colliders at identical coordinates; 0 floats, 0 sinks, 0 overlaps, 0 orphans (section 4) |

## 2. What changed, and why

### Guardian moved further off the S-trail, with its own collider

- `_build_guardian()`: offset from the arch changed from `Vector3(-5.2, 0, 4.4)`
  to `Vector3(-7.4, 0, 6.2)` (`(0, 18)` + offset = `(-7.40, 24.20)`). The
  guardian stands 2.3 m further off the bowed trail to the shrine side, still
  facing the path, and still in the arrival view. From the arrival still it is
  now the big green creature left of the lane, fully visible; before, the
  keyhole hoop and its glow hid most of it from the arrival camera.
- Added `GuardianBody` as a **child of the guardian**: one `StaticBody3D`,
  `CylinderShape3D` radius 0.55 m, height 1.78 m (centre at y 0.89), layer 1,
  mask 0. Because it is a child of the creature, any later move of the guardian
  carries the collider with it. Ground gap 0.00 m (`ground=-0.13`), no overlap
  with the 35 prop-like solids, 1.6 m clear of any other solid.
- The staff is still a separate node at `at + (0.62, 0, 0.18)` and moved with
  the guardian (no collider on the staff, as before).

### Keyhole moved south along the axis (x pinned by the 444 bar)

- `_add_meadow_answer()`: the setup offset changed from
  `arrival + Vector3(-2.8, 0, -2.0)` to `arrival + Vector3(-2.8, 0, -4.4)`;
  with the hoop's 5.0 m forward offset the hoop point moves from
  `(-2.80, 25.00)` to `(-2.80, 22.60)`.
- It is now 2.37 m off the bowed S-trail (was 1.08 m), 9.81 m from spawn
  (was 7.54; `qa_444` requires < 10.0 m) and 2.80 m off the arrival axis (was
  2.80; `qa_444` requires >= 2.5 m and `abs(x - -2.8) <= 0.05`).
- **Bar-blocked sideways:** `qa_444` pins the keyhole x at -2.80 ± 0.05, so it
  cannot move further sideways (east or west) off the straight arrival lane.
  In the stills the hoop still sits at the left edge of the main arrival lane;
  only its clearance from the bowed S-trail changed.

### Shared scatter cut for the Grove only (same RNG stream)

- `ZONE_FLOW["grove"]` in `storybook_scenery.gd`: `grass` 0.72 -> 0.16,
  `flowers` 0.55 -> 0.16. No other zone row was touched.
- The cut uses the existing `_keep_index` / `_flow_skip` called **after** every
  RNG draw (position, scale, yaw, tint, colour) for each accepted transform, so
  the shared random stream and every later position are unchanged. Proof: the
  29 `SOLID719 cat=scatter` tree/rock colliders have identical coordinates
  before and after; the only solid-list differences are node-id renumbering and
  the added `GuardianBody`.
- Grass `ScatterGrass`: **10,718 -> 2,370** (-8,348, -77.9%).
- Flowers `ScatterFlowerStems` / `ScatterFlowerHeads`: **682 -> 407**
  (-275, -40.3%). Only the wildflower loop (720 spots) and the hero clumps
  (54 spots) take the `flowers` flow value. The 32 cluster blooms (32 x 8) and
  the station beds (`bed_leaves` 3) are not flow-thinned and stay: they were
  already reduced in 444/493 and they are what makes the flower floor read as a
  meadow, not a bare lawn.
- Shared scatter total (ground families): **11,567 -> 2,944** (-8,623, -74.5%).

### Families kept on purpose

`ScatterShrubs` 16, `ScatterRocks` 21, `ScatterTrees` 26, `ScatterBlossoms` 4,
`ScatterClouds` 56, `ScatterRidgeNear/Far` 20/24, fireflies 20, `ClearingTufts`
150, `ClearingMoss` 1, `GroveStorycaps` 11: unchanged. These carry the Grove
look (trees and rocks also carry 29 solid colliders, and `collision_smoke`
needs >= 24 scenery solids per zone). Shrubs (16) and blossoms (4) are too few
to be fussy. Mushrooms and petals are already 0 in the Grove (444/353).

## 3. Measured counts before and after

Probe: `docs/qa/719/scripts/probe_719.gd`, windowed D3D12 on the real GPU,
1280x720 request. Logs `docs/qa/719/logs/probe-719-{before,after}.log`. Before
was taken on the unmodified `5219395` tree (the three product files stashed,
same probe), after on the final tree. Before: **51 checks / 3 failures** (48 s);
the 3 failures are the three new 719 target checks (guardian route 0.50 m,
keyhole route 1.08 m, guardian collider absent). After: **51 checks / 0
failures** (49 s).

### Dress pieces and scatter

| Piece | Before | After |
| --- | ---: | ---: |
| `ScatterGrass` instances | 10,718 | **2,370** |
| `ScatterFlowerStems` / `ScatterFlowerHeads` | 682 / 682 | **407 / 407** |
| `ScatterShrubs` | 16 | 16 |
| `ScatterRocks` | 21 | 21 |
| `ScatterTrees` (CommonTree / BirchTree) | 26 (16 / 10) | 26 (16 / 10) |
| `ScatterBlossoms` | 4 | 4 |
| `ScatterMushroomStems` / `Caps` / `ScatterPetals` | 0 / 0 / 0 | 0 / 0 / 0 |
| **Shared scatter total** | **11,567** | **2,944** (-8,623, -74.5%) |
| Ground scatter total (`scatter_ground`) | 11,467 | 2,844 |
| `ScatterClouds` / `RidgeNear` / `RidgeFar` | 56 / 20 / 24 | 56 / 20 / 24 |
| Fireflies | 20 | 20 |
| `ClearingTufts` / `ClearingMoss` | 150 / 1 | 150 / 1 |
| `GroveStorycaps` | 11 | 11 |
| `GroveEdges` (kerb stones) | absent | absent |
| `GroveStorybookShrine` meshes / keyhole / glide gap | 1 / present / present | 1 / present / present |
| Stations / puzzles / friends / portals / secrets / curios | 5 / 2 / 4 / 1 / 6 / 3 | 5 / 2 / 4 / 1 / 6 / 3 |
| World prop-like solids / camera occluders / lights | 34 / 138 / 19 | **35** / 138 / 19 |
| Body categories (scatter, prop, target, glide, pot) | 29, 5, 56, 14, 3 | 29, **6**, 56, 14, 3 |
| FunPass pickups (crouch-only, covers, pads, pots, puffs) | 40 (1, 1, 3, 3, 2) | 40 (1, 1, 3, 3, 2) |

### Guardian and keyhole

| Measure | Before | After |
| --- | --- | --- |
| Guardian position (x, z) | (-5.20, 22.40) | **(-7.40, 24.20)** |
| Guardian arrival-axis distance | 5.20 m | **7.40 m** |
| Guardian distance to nearest walked lane point (seg `(0,32)->(-19,9)`) | **0.50 m** | **2.34 m** (nearest lane point (-5.59, 22.71)) |
| Guardian ground height / gap | -0.10 / 0.00 m | -0.13 / 0.00 m |
| Guardian colliders | **0** | **1** (`GuardianBody`, gap -0.00 m) |
| Keyhole position (x, z) | (-2.80, 25.00) | **(-2.80, 22.60)** |
| Keyhole arrival-axis distance | 2.80 m | 2.80 m |
| Keyhole distance to spawn | 7.54 m | **9.81 m** (bar < 10.0) |
| Keyhole distance to nearest walked lane point | **1.08 m** | **2.37 m** (nearest lane point (-4.80, 23.87)) |
| Keyhole colliders | 0 | 0 (light hoop, not solid before or after) |

### Arrival, mid, edge and stop camera counts

`frame_draws` and `frame_prims` are engine rendering counters averaged over 6
settled frames at `dawn`; `nodes`, `surfaces`, `instances`, `tris`,
`materials`, `material_keys` are the visible scene-mesh tally for the island
and world at that camera.

| View | Before | After | Change |
| --- | ---: | ---: | ---: |
| Arrival — frame draws | 515.0 | **515.0** | 0.0 |
| Arrival — frame primitives | 639,652.0 | **343,268.0** | **-296,384 (-46.3%)** |
| Arrival — visible instances / triangles | 13,094 / 805,738 | **4,196 / 509,354** | -8,898 / -296,384 (-36.8%) |
| Arrival — nodes / surfaces | 625 / 635 | 625 / 635 | 0 / 0 |
| Arrival — materials / material keys | 398 / 237 | 398 / 237 | 0 / 0 |
| Mid — frame draws | 365.0 | **365.0** | 0.0 |
| Mid — frame primitives | 584,370.0 | **287,986.0** | **-296,384 (-50.7%)** |
| Mid — visible instances / triangles | 13,118 / 822,998 | **4,220 / 526,614** | -8,898 / -296,384 (-36.0%) |
| Mid — nodes / surfaces | 649 / 659 | 649 / 659 | 0 / 0 |
| Mid — materials / material keys | 420 / 239 | 420 / 239 | 0 / 0 |
| Edge — frame draws | 536.3 | 536.7 | +0.4 |
| Edge — frame primitives | 648,988.0 | **352,544.0** | **-296,444 (-45.7%)** |
| Edge — visible instances / triangles | 13,094 / 805,738 | **4,196 / 509,354** | -8,898 / -296,384 (-36.8%) |
| Stop — frame draws | 117.0 | **117.0** | 0.0 |
| Stop — frame primitives | 480,689.0 | **184,345.0** | **-296,344 (-61.6%)** |
| Stop — visible instances / triangles | 13,085 / 797,186 | **4,187 / 500,802** | -8,898 / -296,384 (-37.2%) |

Arrival frustum geometry groups: 621 before and after, with the same largest
groups (`@Node3D@934` 52, `StarlightLantern` 49, `island:letterling` 36,
`MeadowRouteLure` 28, `island:GroveGlideGap` 26, `island:Hourglass` 23,
`island:guardian_alpha10` 8). **Grove arrival draws did not change (515.0 ->
515.0)**; the cut is in primitives (-296,384, -46.3%) and triangles (-296,384,
-36.8%). The ground clutter is multi-mesh instances inside a few draw groups,
so the draw count is unchanged. The arrival node and surface counts are
identical before and after (625 / 635), so no other zone or non-dress node
changed.

### `COST688` cost lines and bars

From `qa_roll_stand` (the Grove stand window, logs
`docs/qa/719/logs/smoke-{before,after}-roll_win.log` and `-roll_hl.log`):

| Line | Before | After |
| --- | --- | --- |
| `COST688 frames_seat` windowed | `frames=195 before_mean_ms=16.59 lit_frame_ms=16.74 after_mean_ms=16.68 p95_ms=17.10 max_ms=17.32 over_22_2=0` | `frames=195 before_mean_ms=16.52 lit_frame_ms=17.06 after_mean_ms=16.66 p95_ms=17.10 max_ms=17.30 over_22_2=0` |
| `COST688 view pairs` | `view pairs=12 add_draws=5.67 add_prims=695.5` | `view pairs=12 add_draws=7.08 add_prims=835.7` |
| `COST688 tick` (windowed) | `outside_mean_us=0.64 inside_mean_us=0.89` | `outside_mean_us=0.76 inside_mean_us=1.31` |
| `ROLL688 mesh` (windowed and headless) | `draws=9 tris=1460 materials=3` | `draws=9 tris=1460 materials=3` |

`frames_seat` is flat (mean 16.68 -> 16.66 ms, 0 frames over 22.2 ms both runs).
`view pairs` is the same Grove stand camera before and after: +1.41 draws /
+140.2 prims, within run variance seen on this window in 717 (where no Grove
file changed and the line moved +2.66 draws / +885 prims). No frame-time sample
was taken at the four Grove probe cameras, so no speed claim is made.

## 4. Walk, grounded props, pickups, overlaps and colliders

Injected-W walks (probe `_walk_all`, logs kept). Before and after are identical
line for line (same start, end, walked distance, reach, clearance, holes,
below, stalls). A stop counts as reached within the probe's 3.0 m stop radius
and a friend within 2.6 m, so the walk ends 2.3–2.8 m from the stop centre:

| Walk | Frames | Start -> end | Walked | Reached | Feet clearance min/max | Max drop | Holes | Below | Max stall |
| --- | ---: | --- | ---: | --- | --- | ---: | ---: | ---: | ---: |
| `arrival_to_arch` | 114 | (0.00, 31.20) -> (0.00, 18.37) | 12.83 m | yes | 0.02 / 0.02 | 0.00 | 0 | 0 | 0 |
| `guardian_pass` | 44 | (-4.03, 25.05) -> (-6.87, 21.03) | 4.92 m | yes | 0.02 / 0.02 | 0.00 | 0 | 0 | 0 |
| `far_side` (x = 4) | 191 | (4.00, 16.00) -> (4.00, -5.56) | 21.56 m | yes | 0.02 / 0.02 | 0.00 | 0 | 0 | 0 |
| `edge_left` | 171 | (-20.00, 31.00) -> (-20.00, 11.71) | 19.29 m | yes | 0.02 / 0.02 | 0.00 | 0 | 0 | 0 |
| `edge_right` | 171 | (20.00, 31.00) -> (20.00, 11.71) | 19.29 m | yes | 0.02 / 0.02 | 0.00 | 0 | 0 | 0 |
| 7 stops (`grove-b`, `grove-f`, `grove-sun`, `grove-m`, `grove-cat`, `grove-bramble`, `grove-sounds`) | 29 each | 6 m out -> stop | 3.20–3.22 m | yes | 0.02 / 0.02 | 0.00 | 0 | 0 | 0 |
| 4 friends (`Friend0`–`Friend3`) | 32–33 | 6 m out -> friend | 3.55–3.66 m | yes | 0.02 / 0.02 | 0.00 | 0 | 0 | 0 |

All 15 walks end on the floor (feet clearance 0.02 m both before and after),
with 0 holes, 0 below-floor samples and 0 stall frames. `far_side` walks east
of the closed seed-glade vine curtain at `(0, 14)` (4.6 m wide, solid until
the word is completed); that curtain is by design, not a snag.

- **Guardian pass:** the walk follows the lane past the guardian. Guardian
  centre to the walked line: **0.57 m before -> 2.26 m after**; the guardian
  collider (radius 0.55 m) is 1.71 m clear of that line. The pass reaches its
  target in 44 frames both runs, with no stall, no hole and no floor drop.
- **Solid <-> walk-through changes: one.** The guardian went **walk-through ->
  solid** (`GuardianBody` added). Nothing else changed: all 29 scatter
  colliders plus `ArchLegFootL/R`, `CharacterBeatBody`, `StorybookDais` and the
  closed glade gate keep their exact coordinates (only node ids renumbered).
  No collider was removed. The keyhole, lane scatter and cut grass/flowers had
  no colliders and left none behind.
- **Orphan colliders: 0** in both runs (`orphan_solids=0`; the check includes
  all MultiMesh instance origins).
- **Ground gaps** (`QA719 ground`, 1,039 pieces, flower heads excluded because
  they sit on their stems): floating > 0.30 m **0**, sunk < -1.20 m **0**,
  worst +0.11 m (`grove_story` node at (25.0, 20.4)), lowest -0.81 -> -0.82 m
  (`RescueCues` buried cue sheet at (2.5, 5.0)). The shrine foot against the
  ground is 0.000 m both runs.
- **Prop solids** (`QA719 solids`, prop-like = prop + scatter, 34 -> 35):
  floating > 0.30 m **0**, sunk < -1.20 m **0**, worst +0.01 m
  (`StorybookDais` at (-5.0, 1.0)), lowest -0.22 m (tree collider at
  (-11.4, -42.7)). The new `GuardianBody` gap is -0.00 m. Pickup proxies,
  `ZapTarget` bodies and glide-gap bodies are reported separately and are
  unchanged: 34 target and 7 glide bodies sit above ground by design.
- **Collider overlaps** (`QA719 overlap`, plan AABB of prop-like colliders):
  34 -> 35 bodies, **0 overlapping pairs, 0.00 m^2** both runs. Dress blocks
  (11 storycaps + guardian + shrine): 13 blocks, 0 overlaps, min gap -0.00 m
  both runs (cap at (-7.0, -1.2) / shrine at (-5.0, 1.0)).
- **Pickups** (`QA719 pickups_clear`): 40 both runs, 0 with their centre inside
  a prop plan rectangle, 0 with no free stand point, nearest prop gap 0.38 m.
- **Stop surroundings:** ground pieces near the stop 11,049 -> 2,702; within
  4 m 608 -> 140; within 5 m 1,251 -> 287; nearest stop distance 0.97 -> 1.03 m.

## 5. Stills

`docs/qa/719/{before,after}/719-<tag>-{arrival,mid,edge,stop}-{day,noon}.png`,
captured by the probe (day = dawn, noon = green-noon). I looked at all 16
stills and at full-width crops of the arrival and mid day views.

- **Arrival (day and noon), before:** the child stands on the broad dirt lane
  facing the arch; the gold keyhole hoop is large at the left-centre of the
  lane; the guardian is mostly hidden behind the hoop and its glow (only a
  brown back/edge shows beside the lane); beyond are the noticeboard, hay
  bales, bunnies, lanterns and the noticeboard/arch dressing; the ground is
  dense with grass and flowers.
- **Arrival (day and noon), after:** the guardian is now clearly visible on the
  grass to the left of the lane, green robed with its big eyes turned to the
  child, fully clear of the path and no longer hidden by the hoop. The keyhole
  hoop stands smaller and further down the lane, still at its left edge. The
  lane reads the same as a path; the hay bales, bunnies, arch and noticeboard
  are unchanged; the ground edges are thinner.
- **Mid (day and noon), before/after:** at the shrine the storybook, Sun Arch,
  step stones, letter stars, gate circles and arch legs are unchanged; the
  ground around the stone path and the shrine is noticeably thinner after
  (pink and white flowers reduced, grass clumps fewer), while the path stones,
  the letter trail and the station dressing still read clearly. No guardian or
  keyhole in this frame (both are behind the camera).
- **Edge (day and noon), before/after:** the same edge view with a tree, meadow
  and flowers; before, tall white flower clusters and grass tufts cover the
  foreground; after, the foreground is a thinner meadow floor with grass blades
  and fewer flowers left, not bald ground.
- **Stop (day and noon), before/after:** at the `grove-sun` station (signpost,
  leaf plaque, stepping stone, station ring, orange sparkle), the ground before
  has scattered white flower dots and grass marks; after, the dark green ground
  is close to plain with a few small blades and one flower left. The station
  and its sign are unchanged. Whether this stop view is too bare is a look call
  for a human (section 7).
- Stills are look evidence only, not a play-feel proof.

## 6. Focused probes and smoke set

Focused probes, run the same way before (unmodified `5219395` tree) and after
(final tree); headless, logs in `docs/qa/719/logs/focused-{before,after}-*.log`:

| Probe | Before | After | Notes |
| --- | --- | --- | --- |
| `qa_441_look_cuts` | exit 0, 37 / 0 | **exit 0, 37 / 0** | Meadow, Words and Falls lines identical |
| `qa_443_words_landmarks` | exit 0, 49 / 0 | **exit 0, 49 / 0** | PASS/FAIL set identical |
| `qa_444_look_cuts_2` | exit 0, 24 / 0 | **exit 0, 24 / 0** | Only Grove guardian line changed (`x -5.20, axis 5.20` -> `x -7.40, axis 7.40`) and keyhole line (`spawn 7.5` -> `9.8`); keyhole x -2.80 / axis 2.80, tufts 150, edges absent, shrine/wick/friend/Peaks/Falls lines identical |
| `qa_362_words_check` (not in `run_suite.sh`) | 59 / 1 | **59 / 1** | same pre-existing failure (`WordsStoryArch adds no collider`), set identical |
| `qa_366_falls_check` (not in `run_suite.sh`) | 52 / 4 | **52 / 4** | same 4 pre-existing failures, set identical |
| `qa_611_windperch` | exit 0, 40 / 0 | **exit 0, 40 / 0** | PASS/FAIL set identical |
| `qa_493_zone_flow` | exit 0, 7 / 0 | **exit 0, 7 / 0** | `FLOWGUARD zone=grove line=31.4 m checked=28.0 m samples=57 blocked=0`; all 7 zones' lines identical |
| `collision_smoke` | exit 0, 103 PASS / 0 | **exit 0, 103 PASS / 0** | set identical (Grove scenery solids unchanged) |
| `island_hours_smoke` | exit 0, 290 PASS / 0 | **exit 0, 290 PASS / 0** | set identical |
| `qa_ground_sites` | exit 0, 50 / 0 | **exit 0, 50 / 0** | Guardian site clean: ground -0.105 -> -0.126, first hit Explorer -> `GuardianBody`; `GroveStorycaps` 11, proud 0, worst 0.00; other site lines identical apart from 0.001–0.002 beam floats |
| `qa_crown_density` | exit 0, 8 / 0 | **exit 0, 8 / 0** | `trees=41 leaf_tris=47383` both |
| `collision_audit` | 0 failure(s) | **0 failure(s)** | set identical |
| `qa_village_stalls` | exit 0, 18 / 0 | **exit 0, 18 / 0** | set identical |
| `qa_path_lanterns` | exit 0, 7 / 0 | **exit 0, 7 / 0** | set identical (frame timing only varies) |
| `qa_490_hub_guard` | 39 checks / 0 | **39 checks / 0** | set identical |
| `first_sixty_smoke` | exit 0, 23 / 0 | **exit 0, 23 / 0** | `reached=30/40 interactions=26 per_minute=26.0 max_gap=3.3` both |

The sorted PASS/FAIL line set of every focused probe is identical before and
after apart from the intended Grove changes above (`qa_444` guardian/keyhole
position lines, `qa_ground_sites` guardian hit line) and run timing. All
Words, Falls, Peaks, Meadow, Cove and Hollow lines are unchanged, including the
pre-existing `qa_362` (1) and `qa_366` (4) failures.

Smoke set (`docs/qa/719/scripts/smoke-719.sh`, fresh data root and out dir per
run; before logs `smoke-before-*`, after logs `smoke-after-*`):

| Run | Before exit / checks | After exit / checks | After detail |
| --- | --- | --- | --- |
| `qa_roll_stand` windowed | 0, 116 / 0 (193 s) | **0, 116 / 0 (193 s)** | `COST688` lines in section 3; `ROLL688 mesh draws=9 tris=1460 materials=3` |
| `qa_roll_stand` headless | 0, 108 / 0 (118 s) | **0, 108 / 0 (117 s)** | `ROLL688 mesh draws=9 tris=1460 materials=3` |
| `qa_third_person` windowed | 0, 56 / 0 (50 s) | **0, 56 / 0 (50 s)** | — |
| `qa_third_person` headless | 0, 54 / 0 (35 s) | **0, 54 / 0 (35 s)** | — |
| boot windowed (`--qa-build-170`) | 0, 38 / 0 (60 s) | **0, 38 / 0 (60 s)** | `BUILD170_EXPORT ok=true checks=38 failures=0`, stills written to the out dir |
| boot headless (`--qa-build-170`) | 0, 37 / 0 (29 s) | **0, 37 / 0 (29 s)** | `BUILD170_EXPORT ok=true checks=37 failures=0` |
| `hit_miss` | 0, 36 checks / 0 (7 s) | **0, 36 checks / 0 (7 s)** | own summary format |
| `qa_feel` windowed | 0, 13 / 0 (48 s) | **0, 13 / 0 (48 s)** | — |

The PASS/FAIL check sets of the eight smoke runs are identical before and
after apart from normal run-variance numbers inside passing lines (timings,
glide descent 1.22 -> 1.17 m/s, wind lift 2.59 -> 2.56 m). Summary files:
`docs/qa/719/logs/smoke-{before,after}-summary.txt` and
`focused-{before,after}-summary.txt`. The before probe and focused/smoke sets
ran on the unmodified `5219395` tree with the three product files stashed; the
after runs are on the final tree. The windowed smoke set ran alone on the GPU
for each tag. The after smoke job was running when the runner restarted; it
finished and its summary/logs/marker are complete.

## 7. What is not proven, and what needs a human

- **The look goal is not proven.** "Clear of the lane, still a landmark, path
  reads as a path, tufts thinned to a meadow floor and not to bald ground" is
  judged from counts and stills, not by a child or a human playtest. In the
  `grove-sun` stop still the ground after is close to plain green with a few
  blades left; a human look at that view and at the arrival is needed.
- **The keyhole is only half moved: the 444 bar blocks the sideways part.**
  `qa_444_look_cuts_2` pins `abs(kx - -2.8) <= 0.05` and `spawn < 10.0` and
  `axis >= 2.5`. The keyhole x therefore stays at -2.80; 719 could only move it
  south along the axis (z 25.00 -> 22.60), which raises its clearance from the
  bowed S-trail 1.08 -> 2.37 m but does not move it further off the straight
  arrival lane. In the arrival stills the hoop still sits at the left edge of
  the main lane. Moving it properly off the lane needs the 444 keyhole x bar
  re-opened by the owner.
- **The guardian collider is new, not moved.** 444 left the guardian with no
  collider at all (`bodies=0`). 719 added `GuardianBody` (radius 0.55 m, height
  1.78 m, child of the creature) so the "keep its collider with it" rule holds
  for any future move and the guardian is now a solid prop. The guardian pass
  walk and the `qa_493` corridor are clear (2.34 m off the lane, 1.71 m clear of
  the walk line), and `qa_ground_sites` now hits `GuardianBody` at the guardian
  site, but a child walking into the guardian from other directions, or playing
  near its staff, was not tried. The staff has no collider (it did not before).
- **The 18 kerb stones and the 420 tufts were already done by 444.**
  `GroveEdges` is absent (0 stones) and `ClearingTufts` is 150 (pinned 140..160).
  719 removed nothing of either family and added neither. If the look review
  saw them, it saw a tree older than 444.
- **Flower clusters and station beds were not thinned.** The flower count went
  682 -> 407; the 32 cluster blooms (32 x 8) and the station beds (3 leaves
  each via `bed_leaves`) are outside the flow cut. Thinning them would change
  other zones' flower lines unless gated per zone; the 407 total still reads as
  flowers in the edge still. Whether the Grove now wants fewer clusters is a
  look call.
- **Shrubs, rocks, trees, blossoms, fireflies, clouds and ridges were kept on
  purpose.** No count was too dense there (shrubs 16, rocks 21, trees 26,
  blossoms 4, fireflies 20). Trees and rocks carry the 29 scatter colliders;
  cutting them would change the solid list and risk the 24-solid collision
  guard.
- **The guardian is hidden in the arrival view before, visible after, but the
  arrival camera aim is the probe's.** The arrival still uses the probe's fixed
  arrival stand; a child turning the camera at spawn can of course see any
  direction. The "landmark still in view from the path" claim is measured by
  the lane clearance and the still, not by a playtest on every approach angle.
- **`COST688 view pairs` moved +1.41 draws / +140.2 prims** (5.67 -> 7.08
  draws, 695.5 -> 835.7 prims) on the Grove stand camera; `frames_seat` is flat
  (16.68 -> 16.66 ms, 0 over 22.2 ms both runs). No per-view frame time was
  sampled at the four Grove probe cameras, so the 46–62% primitive cut is
  draw-work, not a measured frame time in ms. No speed claim is made.
- **Two pre-existing failures remain unchanged:** `qa_362_words_check` (1:
  `WordsStoryArch adds no collider`) and `qa_366_falls_check` (4). They fail
  identically before and after and are not caused by 719. Both are outside
  `run_suite.sh`.
- **Pickup proxies, targets and glide bodies were excluded from prop checks.**
  The 107 -> 108 raw `StaticBody3D` count includes 40 FunPass pickup proxies,
  56 `ZapTarget` bodies, 14 glide-gap bodies and 3 pot bodies; those are
  separate systems, unchanged by 719 (34 target and 7 glide bodies float by
  design). Prop-like solids are 34 -> 35. No overlap was found among prop-like
  colliders before or after; pickup/target/glide overlaps were not re-audited
  beyond the existing probes, which pass.
- **Probe changes.** The 719 probe fixed its own first-run noise before the
  kept logs: pickup proxy bodies, target/glide bodies, pot bodies and flower
  heads are excluded from prop/ground checks; MultiMesh instance origins count
  as drawn meshes for the orphan check; the shrine foot is checked at its
  origin; `far_side` walks east of the closed glade curtain at x = 4. The kept
  before and after logs use the same probe. The probe's walked-lane distance is
  its own bowed route model (65 samples per segment), not a measurement of the
  visible dirt ribbon.
- **One machine / renderer / run.** Windows D3D12 on AMD Radeon Graphics, Dummy
  audio, 1280x720 window request. No hardware controller, touch, ROG Ally, night
  hour beyond dawn + green-noon, GL branch or exported build was checked. No
  full clean-tree suite, export, build, seal or Desktop copy was run or
  touched; `godot/VERSION` stays `godot-alpha.11.125`.
- **Human look needed:** arrival at dawn and green-noon (guardian clear left of
  the lane, keyhole still at the lane edge), the `grove-sun` stop view (nearly
  plain green ground after), the edge view (meadow floor, not bald), and
  whether 2,944 scatter pieces (2,370 grass clumps, 407 flowers) is the right
  density for the Grove.
