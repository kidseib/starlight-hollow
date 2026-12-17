# 370 — Meadow hub look pass

Date: 17 December 2026  
Branch: `godot-development`  
Start HEAD = origin: `b5ccbed` (clean), version `godot-alpha.11.67`.  
Earlier records: `docs/qa/362-words-look.md`, `docs/qa/364-peaks-look.md`,
`docs/qa/366-falls-look.md`, `docs/qa/368-falls-fix.md`, `docs/qa/369-audit.md`.
No version bump, export, seal, art-style ceiling, fog, exposure or pin moved.
No pickup, find, story, save, input, movement, portal, collider, path or existing
hub node was moved or changed. `godot/tests/art_style_smoke.gd` was not touched.
`run_suite.sh` was not changed; no suite entry was added.

## Verdicts

| Item | Result |
| --- | --- |
| One aimable landmark on the walking line | **In.** `meadow-sun-gate.glb`: a pale-stone and gold Sun Gate at `(0.55, height_at(0.55, 14.2), 14.2)` = `(0.55, -0.8523, 14.2)`, scale 1.0, yaw 0, measured 6.920 m wide × 9.270 m tall × 1.020 m deep (world AABB x -2.955..3.965, y -0.952..8.318, z 13.780..14.800; top 9.170 m above the origin). Two slim pale pillars (r 0.33 base, r 0.27→0.21 eight-sided shaft) with slate bands and rings, teal/gold diamond medallions, a pale beam with slate cap and cream/gold ends, three teal/gold diamonds, two teal banners with gold hems and cream sun dots, and a gold sun crest with twelve alternating gold and cream rays over a teal boss. It frames the existing Star Tree and leaves the centre open for the main walk. From the real arrival chase camera all 2,640 gate vertices are inside the frustum and frame: screen rect x 567.5..751.7, y 17.7..268.6 of 1280×720 (cover 14.4% wide × 34.8% tall). Zero of 66 sight targets are blocked by the gate (0 of 40 pickups, 0 of 3 pads, 0 of 6 portals, 0 of 2 finds, 0 of 2 forward way points z14/z11, dark lantern, stone circle, market bell, all 7 main-walk path points, tree trunk and both crown sides; see the 371 audit note on the target list). |
| One hub-only decoration family | **In.** `MeadowSunDaisies`: 16 faceted golden sun daisies (344 tris, top 1.255 m above origin, mesh y −0.011..1.255 = 1.266 m full extent, max horizontal radius 0.468 m) in pale stone collars, one MultiMesh from its own RNG seed `0x3701` (371 check: Y-scale draw before yaw reproduces all 16 instance transforms, error 0.00000; yaw-first 0/16), at 16 fixed spots. No collider, Area3D, light, script, shadow or ZapTarget. |
| Duplicated shared hub signature | **Left alone.** No shared Meadow hub decoration signature was removed; both shared RNG loops and all shared dress are untouched. The dump shows the 6 non-swaying shared MultiMeshes (Grass, Flowers, 2 auto groups, MarketValance, PondRimStones) with identical full transform hashes. |
| Look measure before/after | Structure up at 5 of 7 stands (+0.003 arrival, +0.008 gate, +0.007 mid, +0.001 arch, +0.000 east, +0.004 west, +0.000 south); colours up at 5 of 7 (+8 arrival, +8 gate, +10 mid, 0 arch, 0 east, +8 west, +3 south); mean within ±0.003 and near rect within ±0.002 at every stand. Stills opened: the Sun Gate reads as one clear landmark from arrival (sun crest and teal banners rise behind/above the existing wooden welcome arch, centred with the Star Tree), from the gate and mid stands (full gate framing the tree trunk and market) and from west (clearly visible centre-right behind the pond/market); from east only the top of the gold sun crest peeks above the Star Tree canopy (right pillar, banner and beam end do not read), and from south the upper gate fragment is partly hidden by the canopy; golden daisies read in the near grass at arrival left and right. (Corrected by 371; the earlier east and west descriptions were wrong. Own repeat at west: 888/1,029,629 → 890/1,031,413, same still, +2 draws/+1,784 prims; see section 8.) |
| Cost before/after | Paired 6 + 6 warm Low 1080p runs: new minus old **+0.827 ms** arrival [95% CI −0.335, +1.988], **+0.265 ms** gate [−0.463, +0.993]; 5/6 pairs slower arrival, 4/6 gate; both means below their 80% floor (1.577 arrival, 0.988 gate) and both CIs include zero. 0 retries, all 12 runs valid. 45 fps floor held in all 12 runs (lowest mean 47.8 fps, new arrival pair 2, an outlier); 75 fps aim **not met** on either tree at either stand (0/6 in all four sets). Draws +2 arrival (978→980), +1..2 gate (858→859–860); renderer primitives +1,784 arrival, +1,496..1,784 gate. Authored net +6,944 tris, +2 draws. |
| Clean-tree suite | See the end of this file. |
| Other zones / pins / ceilings / version | Untouched: the only runtime change is `_build_meadow_read_370` in `godot/world/meadow_world.gd`, called at the end of `MeadowWorld._ready()` after `_batch_static_art()`. Version remains `godot-alpha.11.67`. |

## 1. What changed

- `tools/blender/build_meadow_sun_gate.py` (new, Blender 4.5.3, primitives only,
  14,529 B, SHA-256 `a52aa7017ea478a214e8a5909c9325e1af75b447eec176450e3bc6de9f29e2b2`)
  builds two single-surface, vertex-colour GLBs:
  - `godot/assets/models/meadow-sun-gate.glb`: 1,440 tris, 1 surface, 1 colour
    layer, 115,588 bytes, SHA-256
    `9323f7e1942a3bfe4a8fda5b285c17c5b53c3789b2153f6fcd19a08c8750981e`.
    Local bounds x -3.505..3.415, y -0.100..9.170, z -0.420..0.600. The base
    ring extends to y -0.100 so it meets the undulating terrain. Front faces +z,
    origin at ground centre.
  - `godot/assets/models/meadow-sun-daisy.glb`: 344 tris, 1 surface, 1 colour
    layer, 30,044 bytes, SHA-256
    `59106f00241ac5b41cd541a0d27bdea374afbb61bae6078cc4cecae6cef6ef3e`.
    Top 1.255 m above origin (mesh y -0.011..1.255, 1.266 m full extent), max
    horizontal radius 0.468 m.
- Rebuild proof: the committed builder was re-run in a clean temp copy
  (`/tmp/370/rebuild`) on this host and produced both GLBs **byte for byte**
  (same two SHA-256 hashes, 1,440 and 344 tris). Earlier rebuilds during shaping
  differed only when geometry was edited. No cross-host byte-identity is
  claimed; Blender index order can vary on other builds (see 366/368).
- Runtime in `godot/world/meadow_world.gd`: `_build_meadow_read_370()` holds the
  fixed placement `(0.55, height_at, 14.2)`, scale 1.0, yaw 0, one shared
  vertex-colour material (`roughness 0.88`, `metallic_specular 0.10`, rim 0.10),
  `cast_shadow` off. `MeadowSunDaisies` is one MultiMesh with 16 fixed spots
  `(x, z, scale)`, seed `0x3701` for yaw and y-scale 0.94–1.06, ground
  `height_at(x, z) - 0.02`. Prints
  `MEADOW_READ_370 gate=true at=(0.550,-0.852,14.200) scale=1.000 daisies=16`.
  No collider, Area3D, light, script, shadow or ZapTarget is created.
- Builder docstring, `godot/ASSET_CREDITS.md` and `docs/licence-audit.md` carry
  the new rows (source, author, licence, link, edits, size, tris, SHA-256,
  builder SHA-256).
- Probes (all new, all call `_complete()`, none added to `run_suite.sh`):
  `qa_370_meadow_check.gd`, `qa_370_meadow_views.gd`,
  `qa_370_meadow_cycle.gd`, `qa_370_dump.gd`, analyzer
  `godot/tools/qa/370/analyze_pairs.cjs`.

### Clearance fixes found by the probes before commit (not hidden)

The gate origin `(0.55, height_at, 14.2)` and scale 1.0 were fixed in the first
runtime build and never moved. The checks then found these real problems, fixed
in the builder/spots before the final measurements:

1. First check: a right outer footstone and moss sat 0.398 m from PopPad2's
   centre (4.605, 13.84), overlapping the pad's 0.66 m disc; the left pillar
   hid FunPickup3 (-2.71, 10.47) from the arrival. Fix: removed the outer foot
   stones and slimmed both shafts (r 0.27→0.21), moved the left pillar 0.30 m
   outboard to Godot local x -2.54 (world faces -2.87..-2.21), and gave both
   octagonal bases r 0.33. A later check found the right base still 0.078 m
   inside the pad disc at a corner and FunPickup36 behind the moved left
   pillar; fix: base r 0.33 octagon + left pillar centred in the gap between
   pickup rays at x -2.904 and -2.171 (world faces -2.87..-2.21 and
   3.22..3.88). Final: 0 pickups blocked, pad disc clear 0.149 m.
2. First check: gate base bottom floated up to 0.086 m on the slope. Fix: base
   extended 0.10 m below the origin. Final bottom gap -0.0974..-0.0150 m.
3. First check: daisies at (-10.5, 29.5), (10.0, 29.5) and (-22.0, 20.5) were
   inside tree collider boxes. Fix: spots moved to (-14.5, 28.5), (7.5, 26.0)
   and (-24.5, 23.5); (14.5, 25.0) moved to (15.5, 26.5) to widen collider
   clearance. Final daisy collider gap 0.441 m, 0 hits.
4. Check geometry corrections: pickup clearance is measured in 3D (an overhead
   crest above FunPickup1 is not a collision), pad clearance is measured for
   the walking band (0–3 m above the base) against the 0.66 m pad disc, and
   overhead clearance over the walk centreline is checked separately
   (lowest overhead geometry 4.370 m above the base). The walk check asserts
   only x inside -0.5..2.6 at the crossing; it does not test membership of the
   bent main walk (371: holding W leaves the bowed centreline by up to
   3.042 m; see section 3). The printed `end_ground_gap=-1.480` is not a
   terrain gap: `_ground_at` at that point hits the child's own Explorer
   capsule (ray y 0.840), not a prop; excluding Explorer the ray hits
   `GroundCollision` at -0.661 against `height_at` -0.6616 (terrain gap
   +0.022 m). The gate ground check uses the origin ray -0.8519 against
   height_at -0.8523.

## 2. Look measure (32×18 structure / colour metric)

Seven fixed stands in `godot/tools/qa/qa_370_meadow_views.gd`, 1152×648,
HUD hidden, third-person chase camera, same file in the clean `b5ccbed` extract
(`/tmp/370/old`, own `--headless --import`) and in this tree. Before logs
`godot/build/qa/370-meadow/views-before.log`, after logs
`.../views-after.log`. 7 checks / 0 failures both runs.

| Stand (child x,z) | Tree | mean | structure | colours | near | draws / prims |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| arrival (0, 30) | old | 0.494 | 0.114 | 115 | 0.314 | 1022 / 1,148,749 |
| arrival (0, 30) | new | 0.493 | 0.117 | 123 | 0.314 | 1024 / 1,150,533 |
| gate (0, 21) | old | 0.502 | 0.097 | 133 | 0.334 | 854 / 1,017,539 |
| gate (0, 21) | new | 0.499 | 0.105 | 141 | 0.334 | 856 / 1,019,323 |
| mid (0.8, 17) | old | 0.519 | 0.103 | 131 | 0.353 | 722 / 988,425 |
| mid (0.8, 17) | new | 0.518 | 0.110 | 141 | 0.353 | 724 / 990,209 |
| arch (0, 11) | old | 0.540 | 0.090 | 125 | 0.500 | 487 / 820,779 |
| arch (0, 11) | new | 0.541 | 0.091 | 125 | 0.502 | 489 / 822,563 |
| east (13, 20) | old | 0.465 | 0.117 | 126 | 0.411 | 901 / 1,114,044 |
| east (13, 20) | new | 0.464 | 0.117 | 126 | 0.411 | 903 / 1,115,828 |
| west (-10.5, 20.5) | old | 0.492 | 0.104 | 108 | 0.390 | 889 / 1,105,661 |
| west (-10.5, 20.5) | new | 0.492 | 0.108 | 116 | 0.390 | 891 / 1,107,445 |
| south (0, -6) | old | 0.448 | 0.080 | 90 | 0.288 | 816 / 1,085,105 |
| south (0, -6) | new | 0.449 | 0.080 | 93 | 0.288 | 818 / 1,086,889 |

Every stand gains exactly +2 draws and +1,784 renderer primitives (= gate
1,440 + daisy mesh 344; the MultiMesh primitive counter counts the mesh once
per draw, not per instance). The 371 audit repeat again gained +2 draws /
+1,784 prims at all seven stands, but its west stand read 888 / 1,029,629
(old) → 890 / 1,031,413 (new), 1 draw / 76,032 prims below the chat's logged
889 / 1,105,661 → 891 / 1,107,445 with the same still; the other six stands
matched the chat's counts exactly. The table keeps the chat's logged values.

### Stills opened

I opened all seven before previews and all seven after previews (downscaled to
960 px because the PNGs exceed the image-read limit). What reads:

- **arrival** — before: the wooden welcome arch, the Star Tree above it and a
  busy market below; no single landmark frames the skyline. After: the Sun
  Gate's pale beam, teal banners and gold sun crest rise just above the wooden
  arch, centred on the Star Tree, with the two gold daisies in the left and
  right foreground grass. The hub now reads as a meadow with one clear goal in
  view. The wooden arch still sits in front and is not obscured.
- **gate** — before: tree and market, no arch. After: the full Sun Gate fills the
  upper middle: pale pillars with slate rings and teal/gold diamonds, teal
  banners with gold hems, the sun crest with alternating gold/cream rays, and
  the Star Tree trunk framed through the opening. The dark lantern path and
  right-hand market stalls remain visible.
- **mid** — pillars frame both sides of the walk, banners hang overhead, the
  Star Tree and the market read through the opening. No path or pad is covered.
- **arch** (child under the tree, camera behind at gate plane) — the tree trunk
  and canopy fill the frame, stalls right; the gate is at/behind the camera
  and is not in this view.
- **east** (corrected by 371) — the foreground wooden frame and the Star Tree
  canopy hide almost all of the gate; only the top of the gold sun crest peeks
  above the canopy near top centre. The right pillar, banner and beam end do
  not read from this stand; the market stays intact and shows no new occlusion.
- **west** (corrected by 371) — the Sun Gate is clearly visible centre-right
  behind the pond and market: pale pillars, teal banners and gold crest read.
  The pond is left and a rock sits in the right foreground; the earlier
  "stone circle and round pad / wooden prop, gate not in this frame" text did
  not match the still. This view shows no new occlusion.
- **south** — the walk and tree/gate from the south trail; the gate is distant
  and partly hidden by the Star Tree, as before.

Daisies read as small golden sunflowers matching the gate's gold/cream/teal
palette; they stay in the grass and never sit on a lane or pad.

## 3. Checks (`godot/tools/qa/qa_370_meadow_check.gd`, not a suite entry)

Run windowed 1280×720: **66 checks, 0 errors** (log copy
`godot/build/qa/370-meadow/check.log`). Measured facts:

- **Nodes**: `MeadowSunGate` = 1 mesh node, 1 surface, vertex colours 2,640
  entries, 2,640 verts / 1,440 tris, runtime vertex-colour material, shadow
  off; `MeadowSunDaisies` = MultiMesh 16 instances, 1 surface, vertex colours,
  no per-instance colours, shadow off. Both: 0 colliders, 0 Area3D, 0
  ZapTarget, 0 lights, 0 scripts, shadow off.
- **Placement and ground**: node at `(0.5500, -0.8523, 14.2000)`, scale 1.0,
  yaw 0. `height_at(0.55, 14.2) = -0.8523`, terrain ray at the origin
  `-0.8519`. 48 base-bottom vertices have world y minus terrain gap
  -0.0974..-0.0150 m (mean -0.0595): bases meet the slope with no float.
- **Real paths**: against the 8 real `MeadowWorld.PATHS` polylines (no bow
  approximation; the meadow has no `IslandPaths` ribbon), all 540 gate vertices
  in the walking band (0–3 m above the base) are ≥ 1.25 m: nearest is
  **1.4075 m** on `line0[6]` (segment (0.8, 17)→(1.8, 14)). Overhead geometry
  (beam, crest, banners) passes over the walk with the lowest vertex within
  1.0 m of the main line at **4.370 m** above the base (banner bottom);
  horizontal all-vertex minimum is 0.000 m only for that overhead crest/banner
  geometry.
- **Colliders**: 230 non-terrain collider shapes scanned across the game; **0
  gate vertices inside any box**. Nearest gate vertex to any existing collider
  box: **0.2550 m** (`FunPickup29` box). Nearest box distances:
  `FunPickup1` 0.8445 m, `FunPickup9` 1.3682 m, `FunPickup0` 4.6665 m,
  `FunPickup10` 6.7109 m, `FunPickup11` 4.8496 m.
- **Hub pieces**: 40 pickups, 3 pads, 3 pots, 2 puffs, 2 finds, 6 portals,
  dark lantern at (-8.50, -1.49, 10.50), market bell at (5.30, 2.40, 6.20).
  Gate clearances: pickups nearest 3D **0.952 m** to `pickup29` (low-band
  horizontal 0.937 m); pads nearest walking-band vertex **0.809 m** from
  PopPad2 centre → **0.149 m clear** of the 0.66 m pad disc; finds 8.383 m;
  stone circle centre 11.395 m; dark lantern 6.442 m; bell 7.697 m.
- **Arrival camera**: real chase camera at (0.721, 1.832, 34.238), 1280×720.
  All 2,640/2,640 gate vertices in frustum and on screen; rect x 567.5..751.7,
  y 17.7..268.6 (14.4% wide, 34.8% tall). Ray/triangle occlusion against the
  gate mesh over 66 targets: **0 blocked** (0/40 pickups, 0/3 pads, 0/6
  portals, 0/2 finds, dark lantern, stone circle centre, market bell, 7
  main-walk path points z 31→14, tree trunk, crown left/right).
- **Daisies**: 16/16 at fixed spots; mesh foot radius 0.468 m, top 1.255 m
  above origin (mesh y -0.011..1.255, full extent 1.266 m).
  Nearest footprint edge to any real path **2.425 m** (instance 6), 0 under
  1.25 m; outside every 1.6 m pad bed by ≥ **2.368 m**; pickup ≥ 0.840 m;
  find ≥ 4.897 m; collider footprint gap ≥ **0.441 m** (instance 8), 0 hits;
  nearest to stone circle/dark lantern/bell/portal/spawn/pot/puff **1.815 m**
  (stone circle edge); height error vs `height_at - 0.02` max 0.0000 m.
- **Real input** (corrected by 371): holding W from (0, -0.63, 30) walks
  through the gate opening to (0.52, -0.79, 13.29) (z 30.00 → 13.29) with x
  inside -0.5..2.6, and passes the gate plane z 14.2. It does **not** stay on
  the bent main walk: the 371 170-sample walk from (0, -0.75, 30) to
  (0.59, -0.64, 11.10) left the real `MeadowWorld.PATHS` centreline by up to
  **3.042 m** at (0.24, 22.64) (67/170 frames > 1 m, 39 > 1.5 m, 28 > 2 m;
  offsets at z 25/22/19/17/14.2/13.4 = 1.91/2.37/0.64/0.22/1.19/1.10 m). It
  still goes through the open centre: nearest horizontal approach to either
  pillar 2.573 m, 0 frames touching a solid layer-1 collider (nearest solid
  1.175 m); it passes only the non-solid layer-2 ZapTarget aim boxes of
  `FunPickup5` and `FunPickup11`. The check's "stays on the bent main walk"
  label tests only x inside -0.5..2.6, not path membership.

## 4. State dump (`godot/tools/qa/qa_370_dump.gd`, windowed, not a suite entry)

Old = clean extract of `b5ccbed` under `/tmp/370/old` with its own
`--headless --import`; new = this working tree. Logs
`godot/build/qa/370-meadow/dump-old.log`, `dump-new.log`.

- Meadow world direct children 488 → 490; the only two added lines are
  `MeadowSunDaisies|MultiMeshInstance3D|0` and `MeadowSunGate|Node3D|1`.
- MultiMeshes 10 → 11 (`MeadowSunDaisies` added, 16 instances). Grass (13,502),
  Flowers (804), the two auto MultiMeshes (22, 12), MarketValance (35) and
  PondRimStones (22) have identical full transform hashes. The four market
  hanging MultiMeshes (`MarketHangingFruit` 16, `MarketHangingLanterns` 17,
  `MarketHangingStrips` 54, `MarketPennants` 6) differ only because
  `MeadowWorld._process` sways them over time (`_sway_hang` /
  `_pennants`), and the two dumps were taken at different elapsed times; no
  RNG loop or instance list changed.
- Colliders under the game: **231 on both trees**, same count; 230 of 231
  lines identical, the one difference is an idle-wobble box at
  (-1.456, 25.626) vs (-1.455, 25.626) (1 mm in X). Areas 0 on both.
- Pickups hash `fa5dd4af3021c94e` (40) identical; pads, pots, puffs hashes
  identical; portals (6) hash `b3d19569a213654c` identical; named finds (4)
  hash `94184cbe9ffe8a53` identical; story hash `bfbc5745f1bbcd88` identical;
  `landmark=<null>` identical.
- Every other zone identical old vs new: cove 41 children hash
  `b7e2be46cafb197d`, layers `12772d84a61f48a9`; falls 53 `6e11ec775eca4c51`,
  `290489bcbb1fce25`; grove 39 `9e45fe60f47e625c`, `3b9e1e607eb0dac3`, pickups
  `40:05351789103b3adc`; hollow 26 `869c4c1955c92692`, `d815ec1c49c9c6d5`;
  peaks 33 `f0d11de71e01ab3b`, `0b8249f4d02053a1`; words 39
  `3f77aaefc653a172`, `7038b2ec0274ca7d`, pickups `40:d98910d543d90041`.

## 5. Cost: Meadow hub frame time before/after (paired probe)

Probe: `godot/tools/qa/qa_370_meadow_cycle.gd` (same file in both trees,
SHA-256 identical copy; not a suite entry; calls `_complete()`). Analyzer:
`godot/tools/qa/370/analyze_pairs.cjs`.

Protocol: old tree = clean extract of `b5ccbed` under `/tmp/370/old`
(`git archive b5ccbed godot` + own `--headless --import`); new tree = this
working tree. One fresh windowed process per run, Meadow hub (boot zone), Low
preset, 1920×1080, HUD hidden, third-person chase camera at two stands on the
arrival walking line (`arrival` child (0, 30), `gate` child (0, 21), both
aiming at the Sun Gate / Star Tree at `(0.55, height_at + 4.2, 14.2)`),
150 frames per sample after one discarded warm-up sample, `Engine.max_fps = 0`
and vsync disabled re-asserted before every sample. Order interleaved with one
discarded warm-up run per tree first: old-1, new-1, new-2, old-2, old-3,
new-3, new-4, old-4, old-5, new-5, new-6, old-6. Valid = uncapped, `vsync=0`,
`max_fps=0`, 150 frames; 60.5 Hz cap signature would be retried in-slot.
**0 retries; all 12 runs valid; 24 samples focused `true`, refresh 120 Hz.**

Host state: `qa_361_vsync_diag.gd` at 01:35–01:37 UTC read default **110.86
fps** (9.020 ms), vsync-off windowed 106.87, reassert 110.31, fullscreen
borderless 120.29, exclusive 124.70 — the host was **uncapped**, not in the
Radeon Chill 60.5 Hz cap. Paired runs started 01:39 UTC. Host CPU load 10–42%
before/after all samples (most 14–27%). Cache printed once per run
(`AUD370_CYCLE_CACHE cold=false`): `user_shader_cache_files=279` on both trees;
`imported_files=2144` in the old extract (fresh clean import) and `17852` in
the workspace tree (accumulated cache). Both trees were warm (one discarded
warm-up run each).

### Results (6 pairs per stand; logs `godot/build/qa/370-cycle/*.log`, analysis `godot/build/qa/370-meadow/analysis.txt`)

| Stand | Tree | fps mean (range) | ms mean (range) | p95 range ms | max max ms | draws / prims |
| --- | --- | --- | --- | --- | --- | --- |
| arrival (0, 30) | old | 55.78 (55.2–57.0) | 17.935 (17.56–18.12) | 20.84–22.82 | 27.91 | 978 / 1,147,327 |
| arrival (0, 30) | new | 53.47 (47.8–56.9) | 18.762 (17.59–20.92) | 20.54–24.22 | 27.24 | 980 / 1,149,111 |
| gate (0, 21) | old | 59.03 (55.1–61.6) | 16.963 (16.22–18.16) | 17.94–21.33 | 27.96 | 858 / 1,024,971 |
| gate (0, 21) | new | 58.08 (55.0–59.5) | 17.228 (16.81–18.18) | 19.29–23.13 | 28.05 | 859–860 / 1,026,467–1,026,755 |

Paired differences (new − old, ms; positive = new slower):

| Stand | Blocks (ms) | Mean | SD | 95% CI (t₅) | 80% floor | New slower |
| --- | --- | ---: | ---: | --- | ---: | ---: |
| arrival | −0.270, +2.950, +0.620, +0.800, +0.600, +0.260 | **+0.827** | 1.107 | [−0.335, +1.988] | 1.577 | 5/6 |
| gate | +0.280, +1.200, +0.360, −0.830, +0.690, −0.110 | **+0.265** | 0.693 | [−0.463, +0.993] | 0.988 | 4/6 |

**What the cost is.** Authored triangle ledger: Sun Gate +1,440, sun daisies
16 × 344 = +5,504 → net **+6,944 triangles**, **+2 draws** (gate 1 draw,
daisy MultiMesh 1 draw). Renderer `TOTAL_PRIMITIVES_IN_FRAME`: arrival +1,784
(1,147,327 → 1,149,111), gate +1,784 (1,024,971 → 1,026,755) in 5 of 6 gate
samples; one gate sample (new-2) read 1,026,467 (+1,496, one 288-prim object
culled) and 859 draws. This matches the MultiMesh convention counting the
mesh once per draw: 1,440 + 344 = 1,784. Draws +2 arrival (978 → 980) and
+1..2 gate (858 → 860, one sample 859).

**Is the cost real?** Both paired means are positive (new slower), 5/6 arrival
and 4/6 gate, but both 95% CIs include zero and both means lie below their 80%
floor (0.827 < 1.577; 0.265 < 0.988). Arrival pair 2 is a clear outlier
(new 47.8 fps / 20.92 ms, +2.95 ms); gate pair 4 is faster on new (−0.83 ms).
Read the result as "≈ +0.8 ms arrival / +0.3 ms gate is possible but not
resolved above this session's noise; the 80% floor is not cleared and both CIs
include zero". Neither stand is near the 45 fps floor.

**Floors and aim.** 45 fps floor (22.22 ms): **held in all 12 runs**, lowest
mean 47.8 fps (new arrival pair 2); `over22` totals: arrival old 54 / new 115
frames of 900 each, gate old 19 / new 32. 75 fps aim (13.33 ms): **not met on
either tree at either stand** (old 0/6 arrival, 0/6 gate; new 0/6 both; best
61.6 fps old gate). The session sat at 47.8–61.6 fps; the 75 aim cannot be
claimed.

## 6. Not proven / not touched

- Not proven: that the landmark reads to a child or is preferred over the old
  hub (needs a human look); that the +0.8 ms arrival mean is a real cost (CI
  includes zero, below 80% floor, noisy session); byte-identical rebuild on
  other Blender builds/hosts (proven only on this host this run); soft shadows
  are off for the new geometry like the earlier look passes.
- Not touched: other zones, pickups (all 40, including elevated/crouch-only),
  finds, story, saves, input, movement, portals, pads, lanterns, colliders,
  paths, light, scripts, fog/exposure/art-style pins, `run_suite.sh`, version,
  export/seal. Shared hub dress is untouched.

## 7. Clean-tree suite

Ran the brief's exact command on the committed clean tree, commit
`3bf69da2a8f85621501b34fe2fa688be7bdc4a19`:

```
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/370-meadow-suite
```

Start 01:51 UTC, summary written 2026-12-17 02:12:19 UTC. Summary
(`godot/build/qa/370-meadow-suite/suite-summary.txt`, copy at
`godot/build/qa/370-meadow/suite-summary.txt`):

```
commit=3bf69da2a8f85621501b34fe2fa688be7bdc4a19
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

76 logs, **3,461 PASS lines, 0 FAIL lines, exit 0, `tree=clean`, SUITE PASSED**.
This piece added **no suite entry** (its four probes are non-suite and all call
`_complete()`), so the totals stay at the 76-entry, 3,461 PASS, 0 FAIL
baseline. Key logs: `version_stamp` 9/0, `art_style` 0 failures
(`art_style_smoke.gd` untouched; ceilings, exposure and fog pins untouched).
`git status --short` was empty before and after the run. Version remains
`godot-alpha.11.67`; no export or seal was made.

## 8. 371 audit

Full independent audit: `docs/qa/371-audit.md`. Own probe
`godot/tools/qa/qa_371_frame.gd` (commit `482b455`); own clean extract of
`b5ccbed`; own rebuilds. Corrections to this record:

1. East and west still descriptions (above) were wrong: west clearly shows the
   Sun Gate; east shows only a gold crest tip above the canopy.
2. "Stays on the bent main walk" was false: holding W cuts across the grass up
   to 3.042 m off the bowed centreline; it still passes cleanly through the
   open centre with no pillar or solid-collider touch.
3. `end_ground_gap=-1.480` came from `_ground_at` hitting the Explorer capsule,
   not a prop; terrain gap is +0.022 m.
4. Occlusion prose omitted the 2 forward way points (z14, z11) from its
   breakdown; the 66-target list and 0-blocked result are correct. A broader
   538-point sample shows only partial background silhouettes (tree crown
   10/21, market pieces 3–7/45, bell 1/5) and 0 blocked on all key objects,
   pickups, pads, portals, finds, lantern, stone circle, trunk and forward way.
5. Minor precision: daisy top 1.255 m above origin, full mesh extent 1.266 m;
   the gate's low moss tufts reach world x −2.091/3.105 (pillar faces alone
   −2.87..−2.21 and 3.22..3.88); pickup-box nearest gap and daisy collider gap
   vary a few mm with idle bob. Credits row wording "arched pale beam" was
   corrected there (the beam is a straight box; the builder docstring still
   says "arched" and was not edited so its SHA-256 stays valid).
