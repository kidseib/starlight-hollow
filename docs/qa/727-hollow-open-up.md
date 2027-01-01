# 727 — Lantern Hollow opened up: shared scatter cut to the 445 floor, HollowDress727 (moon stone circle, flags, court ring)

Date: 31 December 2026.
Branch: `godot-development`. Start HEAD `7f3b9e125a9b02f0fb9549e636ea16a5319ed64a`
(= origin, the 726 audit record, GO on 725), tracked tree clean
(pre-existing untracked `godot/**/*.uid` and `docs/qa/{662,665,666,677,703,706}`
remain unstaged). No rebase or force-push. Version `godot-alpha.11.126` unchanged.

No QA bar, tolerance, check, gate, pin, script list, version, export preset,
build folder or seal was changed. No export was made. Nothing outside Hollow was
touched. Two product files only:

- `godot/world/storybook_scenery.gd` — the Hollow-only strides in the shared
  scatter loops (and the 445 comment above them).
- `godot/world/adventure/island_runtime.gd` — new `_add_hollow_dress_727()`,
  its one call inside the `if id == "hollow":` branch of the zone build (right
  after `wishing_lights.build(...)`), and three lines in `_hollow_static_batch()`
  that merge the dress group into one batch per material.

`wishing_lights.gd`, `landmark_art.gd`, `static_geometry_batch.gd` and every
other zone file are byte-identical. `bell_hint_hold` is not touched.

Probe and scripts: `docs/qa/727/scripts/{probe_727.gd,run-727.sh,focused-727.sh,smoke-727.sh,cost-727.sh,before-727.sh,after-727.sh,finalize-727.sh}` (8 scripts).
Logs kept in `docs/qa/727/logs/`. Stills in `docs/qa/727/{before,after}/`
(1280x720, HUD off).

## 1. Measured first on the live tree (before)

Two logs on the unmodified `7f3b9e1` tree:

- `docs/qa/727/logs/probe-727-live.log` — first live run, before any edit.
- `docs/qa/727/logs/probe-727-before.log` — kept baseline: same probe as the
  after run, taken on the clean tree with the two product files reverted by
  `before-727.sh`. 58 checks, 9 failures: the 8 new 727 scatter-to-floor target
  checks and the 727 "dress exists" target check. Every other check passes.

Live values agree between the two runs (scatter, world counts, stations,
observatory, court, solids, ground). The numbers below are from the kept
baseline log.

### 436 history against the live tree

The 436 review itself (r46) is not in the tree: there is no 436 review file under `docs/`.
The column "436 review item (r46)" and the 436 reference in section 7 are the 727 record's
own summary of that review and cannot be checked from the tree. What can be checked is
the "Live 11.126 at start" column and the 727 column beside it.

| 436 review item (r46) | Live 11.126 at start | 727 |
| --- | --- | --- |
| no dress pass | no Hollow dress group (`dress node=false`); the observatory stands on bare grass | new `HollowDress727` (section 3) |
| full shared scatter squeezed in, cut hardest | 445 already cut it: grass **3200** (from 16000), flowers **428**, shrubs **11**, rocks **20**, mushrooms **8**, petals **45**, blossoms **4**, fireflies **12**; trees 16, clouds 56, ridges 20/24 | cut to the 445 pin floor by family (section 3); the "roughly half to three quarters" cut is **pin-blocked** (section 2) |
| shift observatory | 445 already moved it to `(10, -1.59, 23)`, `MoonBase` cylinder r 2.57, gap 0.00, landmark axis 10.00, target `(10, 1.65, 24.08)` layer 2, wonder line true | not moved; stays on the ground and keeps its target |
| trim the WishingLights court | 4 court lanterns (2 + 2 at the wish), 3 bells, 5 path pavers (1 batch draw, 5 sources), garland visible meshes 2, book 8 meshes (target true), constellations at `(0, 7.25)`, 5 cast meshes, 12 ring points, ring mean 10.35 m, ring max 21.14 m, nearest pair 1.89 m; wish to spawn 22.3 m | **pin-blocked**; the court is framed by a new stone ring instead (section 3) |
| sparse silhouette kit | trees 16, ridges 20/24, clouds 56 | kept (section 7) |

### Before numbers (clean `7f3b9e1`)

- Spawn `(0.00, 31.00)`, yaw **0.000** (want 0.000), camera forward `(-0.04, -1.00)`,
  fov 70. In frame: **observatory** d 12.8 m, camera yaw 53.8°, screen (83%, 51%);
  **wish** d 22.3 m, 2.4°, (50%, 46%); welcome lantern d 8.3 m, -38.2°, (28%, 59%);
  amber bell d 13.3 m, 18.6%, (58%, 55%).
- Stations: 7 lessons (`hollow-lantern-pattern (-28, 8)`, `hollow-wish-count (28, -8)`,
  `hollow-moon-word (-18, 28)`, `hollow-lantern-count (22, 30)`,
  `hollow-bell-sequence (4, -25)`, `hollow-moth-word (-10, -10)`,
  `hollow-moon (-14.96, 18.29)`), 3 puzzles, 2 friends, 2 Friend0/1 `(-15, -4)`
  and `(16, 13)`, 1 portal `(0, -36)`, 4 secrets, 4 curios, 23 prop-like solids.
- World: `camera_occ=122`, `lights=9`, pickups 0, `StaticBody3D` total 192,
  solids top-level 1, prop-like solids 23 (solid body categories: scatter 20,
  prop 3, target 8), **shadow casters 307**.
- Observatory: at `(10, -1.59, 23)`, `MoonBase` r 2.57, gap 0.00, target centre
  `(10, 1.65, 24.08)` layer 2, wonder true, orbit draws 1, hourglass at
  `(5.80, 22.50)`. Walk-in: segment end `(7.03, 22.79)`, 2.98 m from the centre.
  Aim: eye from the walked stand `(7.03, -0.16, 22.79)` hits the target body;
  eye pulled back west along the line `(3.43, -0.17, 22.53)` hits
  `Hourglass<IslandHour>` (see section 8).
- Court: lanterns at `(-5.4, 24.7)+target`, `(0, 8.7)+target`, `(-4.7, 10.9)`,
  `(4.7, 10.9)`; bells amber `(3.7, 18.2)`, violet `(6.5, 15.9)`, jade `(3.7, 13.3)`;
  pavers `(-2.49, 29.69) (-4.69, 27.19) (-6.69, 22.89) (-6.19, 17.59) (-3.09, 11.89)`;
  book `(-3.9, 8.4)`; constellations `(0, 7.25)`; cast at `(-2.7, 6) (-1.25, 5) (0.45, 4.7) (2, 5.6) (3.3, 6.6)`.
- Ground pass: **917** pieces checked, 0 floating > 0.30, 0 sunk < -1.20, worst
  +0.27 `ScatterMushroomCaps@(28.2, 11.2)`, lowest -0.66 at `(3.7, 18.2)`
  (a wishing-lights piece), min bottom y -14.13 `ScatterRocks@(8.4, 43.9)`.
- Prop-like solids: 23 gap-checked, 0 float, 0 sink, worst 0.00, lowest -0.23,
  0 orphans. Collider overlaps: 23 colliders, 0 overlaps. WishingLights blocks:
  9 pieces, 0 overlaps, min gap 1.22 m (lantern `(4.7, 10.9)` / jade bell).
- Frame reading (day = `low-tide`, visible instances in the tree):

| view | draws | prims | tris | instances | nodes | surfaces | materials | keys |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| hollow-arrival | 372.0 | 326578.0 | 417624 | 4626 | 326 | 340 | 201 | 176 |
| hollow-mid | 158.0 | 271351.0 | 468838 | 4659 | 359 | 373 | 207 | 180 |
| hollow-observatory | 211.0 | 291117.0 | 417624 | 4626 | 326 | 340 | 201 | 176 |
| hollow-wishing | 274.0 | 299147.0 | 468838 | 4659 | 359 | 373 | 207 | 180 |
| hollow-path | 391.0 | 363660.0 | 458846 | 4646 | 346 | 360 | 203 | 177 |

## 2. The 445 pin block (decision for the owner)

`godot/tools/qa/qa_445_look_cuts_3.gd` (suite entry `look_cuts_3`, 28 checks,
Hollow section) pins Hollow's own numbers. The pins were **not** edited.

| Family | Before | Allowed window in 445 | 727 result |
| --- | --- | --- | --- |
| grass | 3200 | 3000–3400 | **3011** |
| flowers (stems = heads) | 428 | 400–460 | **414** |
| shrubs | 11 | 8–12 | **9** |
| rocks | 20 | 16–22 | **18** |
| mushrooms | 8 | 6–9 | **7** |
| petals | 45 | 40–48 | **43** |
| blossoms | 4 | 3–4 | **3** |
| fireflies | 12 | 10–14 | **11** |
| lights: path embers / lanterns / bells | 5 / 4 / 3 | equal | unchanged 5 / 4 / 3 |
| garland visible meshes | 2 | 1–3 | unchanged 2 |
| court material instances / keys | 195 / 172 | instances ≤ 300 | 195 / **173** |
| landmark at (10, 23), axis | 10.00 | axis ≥ 8 | unchanged 10.00 |
| station group axes (moon word, lantern count) | 18.0 / 22.0 | ≥ 10 | unchanged |
| MoonBase StaticBody, target, wonder line | yes | required | unchanged |

A cut to "roughly half to three quarters" (for example grass ~800–1600,
flowers ~110–210, shrubs ~3–5, rocks ~5–10, mushrooms ~2–4, petals ~11–22,
blossoms 1–2, fireflies 3–6) and any real trim of the WishingLights court
(path embers, lanterns, bells, garland, pavers) fail this suite entry. Each
family is therefore cut only to its pin floor, and the court trim is done as a
frame (section 3). A deeper cut is an owner decision (section 8).

## 3. What changed and why

### Hollow-only scatter strides (`storybook_scenery.gd`)

Every RNG draw and every later position is unchanged: the conditions only skip
placing selected indices (the same technique as 445's `i % 5 != 0`). No other
zone is affected (`_hollow` is true only for Hollow).

| Loop | 445 condition | 727 condition | Result |
| --- | --- | --- | --- |
| grass | `i % 5 != 0` | `i % 5 != 0 or i % 85 == 0` | 3200 → 3011 |
| station flower beds | `leaf % 2 != 0` | `leaf % 4 != 0` | 428 → 414 (stems = heads) |
| shrubs | `i % 3 != 0` | `i % 3 != 0 or i >= 27` | 11 → 9 |
| pebble rocks | `i % 3 != 0` | `i % 3 != 0 or i == 3 or i == 9` | 20 → 18 |
| mushrooms | `i % 3 != 0` | `i % 3 != 0 or i == 21` | 8 → 7 |
| blossoms | `i % 2 != 0` | `i % 2 != 0 or i == 0` | 4 → 3 |
| petals | `i % 4 != 0` | `i % 4 != 0 or i == 0 or i == 100` | 45 → 43 |
| fireflies | amount 12 | amount 11 | 12 → 11 |

Trees 16, clouds 56 and ridges 20/24 are unchanged. Shared scatter total (ground
families + fireflies) 3840 → 3628; ground scatter 3679 → 3471.

### `HollowDress727` (`island_runtime.gd`, `_add_hollow_dress_727`)

A `Node3D` child of the Hollow island, built only for `id == "hollow"`, using
only colours the zone already has: court stone `#bd9c9e`, bell-stone base
`#635371`, court ember glow `#ffcf90` (emission 0.56) via `Scenery.material`.
26 stone meshes and 12 small glow orbs, all `cast_shadow` OFF, no collider, no
`Light3D`, no script, no target:

- **8 `Apron` boxes** (1.25 x 0.14 x 0.62, tangential) on a 3.3 m ring around
  the observatory `(10, 23)` at 230, 270, 310, 350, 30, 70, 110, 150 degrees:
  a low stone apron so the dome sits on a built base.
- **6 `Moon` columns** (`Scenery.column`, sides 7, radii 0.38–0.50, heights
  2.2–3.0 m) on a 5.3 m ring at 255, 300, 345, 30, 75, 120 degrees, each with a
  `GlowMoon` orb (r 0.11) at its top: a standing stone circle on the open arc,
  framing the observatory from the arrival lane and from the mid walk.
- **3 `Flag` boxes** (1.5 x 0.08 x 0.9, yaw 0.18) at `(1.7, 24.7)`,
  `(3.6, 24.35)`, `(5.5, 23.95)`: flat flags leading from the arrival lane to
  the apron (Flag2 centre is 1.45 m north of the hourglass centre `(5.80, 22.50)`,
  1.48 m centre to centre; the nearest rotated slab edge is 0.92 m from the
  hourglass centre).
- **9 `Kerb` boxes** (1.10 x 0.16 x 0.55, tangential) on a 7.3 m ring around
  the wish `(0, 8.7)` at 0, 20, 40, 180, 200, 220, 300, 320, 340 degrees, and
  **6 `Glow` orbs** (r 0.12, 0.40 m above ground) at 0, 40, 180, 220, 300, 340:
  a kerb ring with six low moon lights that gives the WishingLights court one
  clear edge, open where the path enters from the west and where the walk
  crosses. No lamp, ember, bell, paver, garland, book or constellation was
  moved or removed.

Batching: `_hollow_static_batch()` merges the group with
`StaticBatch.merge_sources_into(dress, sources, "HollowDressBatch")` → three
draw nodes `HollowDressBatch0/1/2`, one per material (stone, base, glow), which
share the court's existing material instances. The batch names deliberately do
not start with `StaticBatch`: the first attempt used `merge_group`, whose
`StaticBatch*` names made `_add_camera_occluders_541()` attach invisible
camera bodies. No kept log records that intermediate run, so its counts are
not stated; with the `HollowDressBatch` names the final counts are 122 camera
occluders and 192 `StaticBody3D`.

## 4. After numbers (`docs/qa/727/logs/probe-727-after.log`: 58 checks, 0 failures, 40 s)

- Scatter: grass **3011**, flowers **414/414**, shrubs **9**, rocks **18**,
  trees 16, blossoms **3**, ground 3471, mushrooms **7/7**, petals **43**,
  clouds 56, ridges 20/24, fireflies **11**, total 3628.
- World: `camera_occ=122`, `lights=9`, pickups 0, prop-like solids 23,
  `StaticBody3D` total **192**, solids top-level 1, **shadow casters 306**
  (was 307: one blossom node less). Stations, lessons, puzzles, friends,
  portal, secrets, curios, booth and station positions: unchanged.
- Dress: node yes, 3 MeshInstances (`HollowDressBatch0/1/2`), bodies 0, lights 0,
  `shadow_on=0`.
- Ground pass: **935** checked (917 + 26 dress meshes − 8 fewer scatter rows),
  0 floating > 0.30, 0 sunk < -1.20, worst +0.27 `ScatterMushroomCaps@(28.2, 11.2)`,
  lowest -0.66 at `(3.7, 18.2)`, min bottom y -14.13: identical extremes to
  before. The dress gaps are -0.06 (moon stones, planted) to 0.00 (flags), and
  -0.02 (aprons, kerbs): inside the zone's existing -0.66..+0.27 spread.
  The ground pass excludes the 12 orbs of the dress by name: the 6 court `Glow`
  orbs (r 0.12, centre 0.40 m above ground, bottom 0.28 m above the grass,
  made to hover as lights) and the 6 `GlowMoon` caps that sit on the moon
  stone tops 2.07–2.87 m up. The 26 dress meshes counted are the 8 aprons, 6
  moon stones, 3 flags and 9 kerbs.
- Prop-like solids: 23 checked, 0 float, 0 sink, worst 0.00, lowest -0.23,
  0 orphans (unchanged). Collider overlaps: 23 colliders, 0 overlaps,
  overlap area 0.00. WishingLights blocks: 9, 0 overlaps, min gap 1.22 m.
  Dress against the 29 existing court/lantern/bell/observatory blocks: 26
  pieces, **0 overlaps**, min gap 0.00 at `Apron4 (12.9, 24.6)` / observatory
  block (probe caps the observatory block at r 2.6; the real `MoonBase` is
  r 2.57, so the apron slab clears the base by 0.43 m in the plane).
- Observatory: `(10, -1.59, 23)`, `MoonBase` r 2.57, gap 0.00, target
  `(10, 1.65, 24.08)` layer 2, wonder true, orbit draws 1, hourglass
  `(5.80, 22.50)`. Walk-in end `(7.03, 22.79)`, 2.98 m from centre; aim from
  the walked stand `(7.03, -0.16, 22.79)` hits the target; eye at
  `(6.72, -0.09, 21.36)` hits the target; eye at `(3.43, -0.17, 22.53)` hits
  the hourglass (same as before; section 8). Spawn yaw 0.000, camera forward
  `(-0.04, -1.00)`, same in-frame targets and screen positions as before.
- Scene graph per mapped view (day = `low-tide`), before → after:

| view | draws | prims | tris | instances | nodes | surfaces | materials | keys |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| hollow-arrival | 372 → **374** (+2) | 326578 → **322823** (-3755) | 417624 → **413189** | 4626 → **4403** | 326 → **328** | 340 → **342** | 201 → 201 | 176 → **177** |
| hollow-mid | 158 → **161** (+3) | 271351 → **267932** (-3419) | 468838 → **464403** | 4659 → **4436** | 359 → **361** | 373 → **375** | 207 → 207 | 180 → **181** |
| hollow-observatory | 211 → **214** (+3) | 291117 → **287650** (-3467) | 417624 → **413189** | 4626 → **4403** | 326 → **328** | 340 → **342** | 201 → 201 | 176 → **177** |
| hollow-wishing | 274 → **275** (+1) | 299147 → **294888** (-4259) | 468838 → **464403** | 4659 → **4436** | 359 → **361** | 373 → **375** | 207 → 207 | 180 → **181** |
| hollow-path | 391 → **393** (+2) | 363660 → **359905** (-3755) | 458846 → **454411** | 4646 → **4423** | 346 → **348** | 360 → **362** | 203 → 203 | 177 → **178** |

`qa_445_look_cuts_3` after (focused set): 28 checks, 0 failures — scatter
3011/414/9/18/7/43/3/11, lights path 5 lanterns 4 bells 3, garland 2, book 8,
target true, lantern shells batched 4 max visible 3, materials instances 195
keys 173, moon word axis 18.0, lantern count axis 22.0, landmark (10, -1.59, 23)
axis 10.00. Before: same, keys 172.

### Focused set, before and after (`docs/qa/727/logs/focused-{before,after}-summary.txt`)

20 entries; exit codes and PASS/FAIL columns are identical in both runs. The
logs differ beyond wall seconds in two places: `look_cuts_3` prints the changed
scatter counts (grass 3011, flowers 414/414, shrubs 9, rocks 18, mushrooms 7/7,
petals 43, blossoms 3, fireflies 11) and material keys 172 → 173, and
`crown_density` differs in compile_ms (8 vs 11; 4 was `hull_ms`). Counts: `look_cuts_441` 37/0,
`words_landmarks_443` 49/0, `look_cuts_444` 24/0, `look_cuts_3` 28/0,
`zone_flow` 7/0 (empty PASS/FAIL columns), `collision` 103/0,
`island_hours` 290/0, `ground_sites` 50/0, `collision_audit` 0/0,
`village_stalls` 18/0, `path_lanterns` 7/0, `hub_clarity` 0/0 (39 checks),
`first_sixty` 23/0 (30/40 reached, 26 interactions, max gap 3.3 s),
`opening` 49/0, `arrival_view` 18/0, `hollow_chapter` 62/0. The only
non-zero exits are the two pre-existing ones, unchanged before and after:
`words_362` 59/1 and `falls_366` 52/4 (neither is a suite entry).

### Seat frame time (`qa_roll_stand`, `docs/qa/727/logs/seat-summary.txt`)

| run | after_mean_ms | p95 | max | over_22_2 | PASS/FAIL |
| --- | --- | --- | --- | --- | --- |
| 725 baseline | 16.68 / 16.68 / 16.67 | — | — | — | — |
| 727 run 1 | **16.74** | 17.26 | 17.73 | 0 | 116/0 |
| 727 run 2 | **16.68** | 17.19 | 17.58 | 0 | 116/0 |
| 727 run 3 | **16.68** | 17.07 | 17.40 | 0 | 116/0 |

Against 725: +0.06, 0.00, +0.01 ms. No repeatable regression. No bar or ceiling
was touched.

### Full suite on the final commit

(see section 9, added with the suite log)

## 5. Sightlines, and how the stills read

Stills: `docs/qa/727/before/727-before-hollow-{arrival,mid,observatory,wishing,path}-{day,noon}.png`
and `docs/qa/727/after/727-after-hollow-{...}.png`, 1280x720, HUD off, rendered
by `probe_727.gd`. Hours: `low-tide` (labelled day) and `green-noon` (noon), the
same pair as 725. Views: arrival `(0, 32.5)` looking at `(0, 20)`; mid
`(0, 18)` looking at `(6, 23)`; observatory `(5.4, 26.2)` looking at `(10, 23)`;
wishing `(0, 15.5)` looking at `(0, 8.7)`; path `(-2.2, 26.5)` looking at
`(-2.8, 13)`. All 20 were viewed.

- **Arrival (spawn view)** — before: the observatory at right stands on plain
  grass beside the lane; the right foreground is empty grass. After: the dome
  now sits inside a ring of pale apron slabs with tall purple moon stones and
  cream orb caps rising behind and beside it, so the right side reads as a
  built stone circle; the lane, the `Sunbeam Meadow` arch sign, the welcome
  lantern, the bells, the booths and the far court are unchanged. Same at noon.
- **Mid walk** — before: the observatory hides behind the big tree, and the
  clearing around the path has lantern posts, bells and pavers only. After:
  the court kerb slabs with their glow orbs now sit at the left and right
  edges of the clearing (one low slab left, two right of the path), and the
  apron slabs show at the foot of the dome behind the tree; the observatory
  still sits behind that tree from this exact stand, as it did before. No
  landmark was lost. Same at noon.
- **Observatory** — before: the dome on bare grass, hourglass in front left,
  the "2" booth sign at right. After: the same framing, with the apron ring
  around the base and five tall moon stones with orb caps standing around the
  dome; it reads as a place, not a prop on a lawn. Same at noon.
- **Wishing** — before: the wish lantern and its lamp post on the lane, the
  pond, the arch in the distance, the cover and bare grass at the lower right.
  After: two flat kerb slabs and a glow orb now edge the right side of the
  court and a kerb slab shows at the lower left; the wish lantern, the lamp
  posts, the pond and the far arch are unchanged. The ring is visible at the
  frame edges rather than as a full circle from this close stand. Same at noon.
- **Path** — before: the paver lane toward the court, lamp posts, bells, the
  book and the hourglass. After: the kerb slabs and glow orbs of the court
  ring show on the right of the lane and low in the frame; nothing removed.
  Same at noon.

Honest reading: Hollow reads open and less crowded as a place — the
observatory and the court now have built edges, and the spawn view shows the
observatory as a stone circle. The scatter cut itself (6% of grass, 3% of
flowers, 1–2 pieces in each small family) is at the pin floor and is **not
visibly different** at these camera stands; the visible change is the dress.
No view got barer and no landmark read was lost. The heaviest 436 complaint
(much denser shared scatter) was already answered by 445, not by 727.

## 6. Declared additions

| Added | Count | Reason |
| --- | --- | --- |
| draw nodes | **+3** `MeshInstance3D` (`HollowDressBatch0` stone, `1` stone base, `2` ember glow), one per material; visible draws in frame +2 (arrival), +3 (mid), +3 (observatory), +1 (wishing), +2 (path) | the `HollowDress727` group (26 stone pieces + 12 glow orbs) merged per material |
| colliders / `StaticBody3D` | **0** (192 → 192; overlap check 0 overlaps) | dress is non-solid decor: low slabs, flags, kerbs and thin standing stones, all off the walked lane |
| lights (`Light3D`) | **0** (9 → 9) | the 6 + 6 "Glow" orbs are unlit-mesh style glow on the court's existing ember material (emission 0.56), not lamps; every existing light's behaviour is untouched |
| shadow casters | **0** (307 → **306**, one less) | all dress pieces `cast_shadow` OFF |
| camera occluders | **0** (122 → 122) | batch nodes named `HollowDressBatch*`, not `StaticBatch*` |
| material instances | **0** (201 / 207 / 201 / 207 / 203 unchanged) | dress shares the court stone, bell-stone base and ember glow materials |
| material keys | **+1 odd key per gauge** (176→177, 180→181, 176→177, 180→181, 177→178; 445's Hollow count 172→173) | one more distinct material state counted in the zone's key set with the glow/stone at the dress placement; the material instance totals are unchanged |
| tris / prims | **triangles down** 4435 in every view (e.g. 417624 → 413189); prims down 3419–4259 per view (e.g. 326578 → 322823) | sparse cut of the shared scatter plus the dress merged into 3 draws |
| nodes / surfaces | +2 nodes, +2 surfaces in every view | 3 dress batch meshes − 1 blossom node |

No new save key, script, texture, audio, target, pickup or system. No new
overlaps, no orphans, no dress beyond the zone's existing ground spread
(section 4).

## 7. Deliberately NOT cut, and why

- **Scatter families below the 445 floors** — pinned by `qa_445_look_cuts_3`
  (section 2). Cutting further fails the suite entry.
- **WishingLights court pieces** (path embers 5, lanterns 4, bells 3, garland,
  book, constellations, cast, 5 pavers) — pinned by 445 and each is a lesson,
  puzzle, find or save dependency; trimmed only by framing.
- **Trees 16, ridge silhouettes 20/24, clouds 56** — the sparse silhouette kit
  the 436 review asked to keep, not scatter.
- **Observatory, its base, target, wonder line, orbit draw, hourglass** — 445
  already placed it at `(10, 23)` with axis 10.00; 727 does not move it.
  Reach 2.98 m and target hit unchanged.
- **Lesson stations, puzzle, friends, portal, secrets, curios, prop solids 23,
  the 20 scatter solids and their coordinates** — untouched; the strides only
  skip placements, the RNG draw order is the same.
- **Every other zone, the shared island content** (40 Meadow pickups, opening
  chain, arch groups and name plates, `StarlightLantern`, Star Tree dressing),
  `bell_hint_hold`, `VERSION`, `project.godot`, export preset, `run_suite.sh`,
  bars and pins — untouched.

## 8. Not proved, and decisions for the owner

1. **Deeper scatter cut (roughly half to three quarters) and deeper court
   trim: blocked by the 445 pins, your decision.** Without editing
   `qa_445_look_cuts_3.gd` (which I did not), each family stops at its floor
   and the court cannot be trimmed further. If you re-open the pins, the
   stride conditions are one-line changes per family.
2. **The hourglass at `(5.80, 22.50)` can block the third-person aim ray from
   the west.** From the child's walked stand point the eye ray hits the
   observatory target (`stand_ok=true`), and an eye at `(6.72, -0.09, 21.36)`
   hits it too; an eye pulled 3–4 m west of the child on the approach line
   `(3.43, -0.17, 22.53)` hits `Hourglass<IslandHour>` instead, as it did
   before 727 (727 did not move the hourglass; it is an authored prop of
   another feature). In play, a camera sitting west of the child near the
   hourglass could be in front of the target ray. Not changed; flagged.
3. **Tuned on one machine, one display (Godot window framebuffer 1422x800,
   stills 1280x720), 3 seat runs** — the seat numbers are near-equal to 725
   (+0.06 / 0.00 / +0.01 ms), not a statistical proof.
4. **Stills cover 5 stands × 2 hours (`low-tide`, `green-noon`)** — no night,
   no other hour, no post-wish/finale state, no walked third-person frames.
   The `WishingLights` finale and garland orbs hidden state were not photographed.
5. **The scatter cut is visually small** (6% grass, 3% flowers) because of the
   pin floor; the visual gain in the stills is the dress. If the stills must
   show a much emptier Hollow, that follows only from decision 1.
6. **Probe side note:** the observatory still stand was moved from the
   earlier draft `(4.4, 20.2)` to `(5.4, 26.2)` (first foreground tree removed
   from the frame); the before and after stills and the observatory frame
   reading both use `(5.4, 26.2)`. The first live log
   (`probe-727-live.log`) was taken with the draft probe and is kept only as
   the live scout; baseline and after use the same probe.

## 9. Full suite (final commit)

Run command: `GODOT="$PWD/.toolchain/Godot_v4.7.2-stable_win64_console.exe" QA_LOG_DIR="$PWD/build/qa/727-suite" bash godot/tools/qa/run_suite.sh`,
started 11:44 PST (19:44 UTC) on 31 December 2026 on commit `732aa1660c567226619db7cd5b2fdb24e9257e97` (the product and
record commit of this piece, already pushed to `origin/godot-development`;
HEAD was not changed while the suite ran). The tree line reads `dirty`
because the pre-existing untracked files (`godot/**/*.uid` and
`docs/qa/{662,665,666,677,703,706}`) stay untracked; `git status --porcelain`
shows no modified or added tracked file at commit `732aa1660c567226619db7cd5b2fdb24e9257e97`.

suite run 2026-12-31 20:36:53 UTC

**127 entries, 5346 pass lines, 0 fail lines, exit 0, SUITE PASSED.** Kept logs:
`docs/qa/727/logs/suite-727-summary.txt` (the exit, entry, pass and fail
counts, the verdict, the commit and tree state) and
`docs/qa/727/logs/suite-727-console.txt` (the per-entry `ok` lines, the
verdict, the summary path and `EXIT=0`; the stray `p11-kit` line the
background shell printed first comes from the shell profile, not the suite, and
is removed). The summary refers to the run folder `build/qa/727-suite/` (the
per-entry logs), which is gitignored and not committed.
`docs/qa/727/logs/SHA256SUMS.txt` lists the SHA-256 of all 63 other kept files in that folder.
