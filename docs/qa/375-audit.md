# 375 — Independent audit of the 374 Pond bridge look pass

Date: 17 December 2026
Branch: `godot-development`
Start HEAD = origin: `c18b74f` (clean), version `godot-alpha.11.67`.
Audited: `docs/qa/374-pond-look.md` and the changes in `418988d..c18b74f`
(`6485b7a` art/probes/record, `c18b74f` docs/suite).
Own probe: `godot/tools/qa/qa_375_pond_frame.gd` (non-suite, calls
`_complete()`, committed `acba030` with the 374 record and credits corrections
committed first so the suite ran on a clean tree). Own old tree: clean extract
of `418988d` (`git archive 418988d godot`) in `/tmp/375/old/godot`,
`--headless --import` exit 0, with the four 374 probes copied in. Own rebuilds:
`/tmp/375/rebuild1`, `/tmp/375/rebuild2` (builder copied under
`tools/blender/`). No art, runtime, collider, pickup, find, pin, ceiling,
export, seal or version was changed by this audit.

## Verdicts

| Area | Verdict |
| --- | --- |
| 1. Hashes, mesh, builder, bridge unchanged | **PASS WITH NOTE** — `pond-moon-lily.glb` 92,168 B, SHA-256 `7f01334e887419503e864f7473b82d3f4d39e490e9c07847319ba570a4cef8e5`, 1 surface, 1 primitive, 2,124 verts, 2,124 vertex colours (7 distinct colours used), 980 triangles, 2,940 indices, local bounds x −0.4989..0.4989, y 0.0000..0.4004, z −0.5007..0.4937, appx. 0.998×0.400×0.994 m, node `PondMoonLily`, mesh primitives all match; builder `tools/blender/build_pond_lily.py` 9,266 B SHA-256 `1445219c98096ffa06136da8770dc7502e2234e9655e7f92ea4eb18c1e89d21a`. Bridge `meadow-pond-bridge.glb` 453,340 B SHA-256 `d98c522b1b14438c4cf36939647f71c1569db4057a15a2527bf0c0848588abca` (7,704 tris, 7 primitives, 12,500 verts) and builder blob `be9608e9…` identical to `418988d`. Note: the working copy of `tools/blender/build_pond_bridge.py` has CRLF line endings, so `sha256sum` of the file (258f4e4b…) differs from the git blob (5ee0e2ea…); the blob and the range diff are unchanged. **Record/credits correction:** the "footprint radius 0.4989–0.5007 m (bounds corner 0.5323 m)" wording is wrong: 0.4989/0.5007 are bbox half-extents, the bbox corner radius is 0.7068 m, and 0.5323 m is the outermost vertex radius (the footprint radius the checks use). Corrected in the record and `godot/ASSET_CREDITS.md`. |
| 2. Rebuild determinism claim | **PASS WITH NOTE** — two own clean-temp rebuilds on this host (Blender 4.5.3, exit 0) gave `2bebbb2b4a166986e7c6041a7545f8e68e026c3911d623bb1d7de9ca09c27c50` and `298832710fccae3d927c3fabe6f6d5b6975035b2496bfe44661fcb046575755f`, both 92,168 B, 980 tris, 2,124 verts; **neither is the shipped `7f01334e…`**. Own GLB parse: shipped vs rebuild1 / shipped vs rebuild2 / rebuild1 vs rebuild2 have **identical positions, normals, UVs and vertex colours in order** (0 differing verts), the **same 980-triangle full-attribute multiset** and same bounds; only triangle index order differs (70, 66 and 104 differing index entries; first difference at index 2364 in every pair). So 374's "not byte-identical; index order only" claim is confirmed; its particular observed hashes (`b0049930…`, `7005092e…`, `0042992b…`) were random draws and were not reproduced (expected). |
| 3. Runtime scope, seed, instance data | **PASS** — `meadow_world.gd` diff `418988d..HEAD` is +75 lines / 0 deletions: one call added at the end of `_ready()` after `_build_market_read_372()` and `_build_pond_read_374()`. Own probe: `PondMoonLilies` is a direct child of `game.world` (named `@Node3D@78`), 0 child nodes, no CollisionShape/CollisionObject3D/Area3D/ZapTarget/Light3D/script, shadow OFF, material StandardMaterial3D white albedo, vertex colour as albedo, roughness 0.880, metallic_specular 0.100, rim 0.10/0.40, `use_colors=false`; 14 instances; mesh 1 surface, 2,124 verts, 2,124 colours, 980 tris. **Seed test genuine (not trivial):** own probe extracts the rotation and scale from each MultiMesh basis column independently of the runtime code and compares with fresh RNG draws from `0x3741`: yaw-first reproduces **14/14** (worst error 0.000000), reverse Y-scale-then-yaw **0/14**, wrong seed `0x3742` **0/14**; the 14 yaw values are all distinct, drawn Y scales 0.920–1.065 (within 0.92–1.08), column lengths match `(sc, sc*ys, sc)`. 14/14 fixed spots and scales match; runtime prints `POND_READ_374 lilies=14 seed=0x3741 water_top=-1.690`. |
| 4. Placement, water, clearances, framing | **PASS WITH CORRECTION** — own water-disc check (scene mesh `CylinderMesh` r 7.0, h 0.06, scale (1,1,0.74) at (−16,−1.72,8)): top **−1.690**, origin max error **0.00000**, ellipse max **0.771**, bed depth **0.298–0.832 m** below. Real `MeadowWorld.PATHS`: all-vertex min **2.9973 m** (`line3[2]`/`3.2` i11 at (−13.72,−1.34,11.39)), **0 of 29,736** under 1.25; band 29,736/29,736. Colliders: 231 total, 230 non-terrain, exact local-frame box/cylinder/sphere/capsule distances: **0 vertices inside**, nearest **0.3953 m** (`PondRim6/CylinderShape3D` i13); engine sphere query at each instance's nearest active vertex: 14/14 hit at d+0.012, 14/14 clear at d−0.02 (note: 26 of the 230 scanned shapes are on layer 0 at boot — hidden hub objects such as the garden ZapTargets — so the 374 scan is conservative; the nearest shape is active layer 1). Bridge: AABB body gap **0.617 m** (i11), **0 inside**; own exact point-to-bridge-triangle distance over the real 7-surface, 7,704-triangle bridge mesh is **1.1783 m** (i11), so 0.617 is a safe AABB lower bound; deck/ramp/parapet corridor (bridge local |x| ≤ RAMP_OUT+0.6 = 7.05, |z| ≤ DECK_HALF_WIDTH+0.5 = 2.18) **0 vertices**, nearest across **2.997 m**. Clearances: pad bed **16.784 m**, pickup **3.117 m** (pickup31 base_y −0.58), find **26.113 m** (`MarketFoundDrop`), portal **20.242 m**, spacing **1.273 m** (i2–i3). **Correction:** the 0.596 m `BridgeLantern` ZapTarget-box figure is a 2D footprint gap (origin/bbox half 0.8 m minus footprint); the nearest actual lily vertex to that 1.6×1.9×1.6 box in 3D is **0.668 m** (box centre −18.600, −0.521, 5.200; lilies overlap its y range, so 3D ≈ xz). Framing: own arrival camera (−2.329, 2.293, 19.474), child (−5.500, −0.927, 16.872), aim (−17.688, 0.768, 1.642): **29,736/29,736** vertices and **14/14** instances in frustum, screen rect **x 449.2..566.6, y 215.0..271.4** of 1280×720; 70 targets, **0 blocked**, 0/40 pickups, 9/9 bridge targets in frame. Scope counts 493 children / 13 MultiMeshes / 231 colliders / 40 pickups / 3 pads / 3 pots / 2 puffs / 2 finds / 6 portals / 4 stalls match. |
| 5. Dump scope, other zones, protected files | **PASS WITH NOTE** — own windowed old (`418988d`) vs new dump (2/0 each, 30/29 s): children **492 → 493** (only added line `PondMoonLilies\|MultiMeshInstance3D\|0`), MultiMeshes **12 → 13** (only added `PondMoonLilies` inst=14, origin hash `1321442f69029b6c`, full `29c6161ec81ab214`); all 12 existing MultiMeshes have identical hashes, including the four swaying hanging ones (`MarketHangingLanterns` 17, `MarketHangingFruit` 16, `MarketHangingStrips` 54, `MarketPennants` 6) frozen at t=0. Colliders 231 both; 230/231 `AUD374_COL` lines identical in own run, the one differing line is the pre-existing idle-bobbing auto-named box (size 1.120×1.120×0.860, owner `@Node3D@2058`) at xz **−1.455 vs −1.457** (0.002 m) in own run; 374's own logs differ by 0.001 m (−1.456 vs −1.457) on the same box — not a collider change. Areas 0 both; pickups `fa5dd4af3021c94e`, portals `b3d19569a213654c`, named finds `94184cbe9ffe8a53`, story `bfbc5745f1bbcd88` (`landmark=<null>`), all 22 hub nodes, both lanterns and all 6 other zones (cove 41, falls 53, grove 39, hollow 26, peaks 33, words 39 with identical rng/child/layer/pickup hashes) identical. `art_style_smoke.gd`, `render_style.gd`, `run_suite.sh`, `VERSION` (`godot-alpha.11.67`) untouched in `418988d..c18b74f` (diff empty). |
| 6. Look / stills / visibility prose | **PASS WITH CORRECTION** — own `qa_374_pond_views.gd`: **20 checks / 0 failures** on both trees (old 16 s, new 15 s), 6 old + 6 new 1152×648 stills opened at full size, plus 3×–4× crops of my stills and of 374's logged stills. Own table (old → new, mean / structure / colours / near / draws / prims): arrival 0.536/0.136/104/0.390/351/758,847 → 0.535/0.137/107/0.394/352/759,827; approach 0.530/0.119/121/0.688/309/750,201 → 0.528/0.118/122/0.690/310/751,181; mid 0.544/0.107/104/0.651/156/603,085 → 0.546/0.118/116/0.651/158/604,465; far 0.507/0.081/85/0.268/956/1,221,937 → 0.507/0.081/85/0.268/957/1,222,917; side 0.498/0.089/112/0.333/300/651,164 → 0.501/0.099/127/0.333/301/652,144; side-pond 0.503/0.113/138/0.335/714/997,823 → 0.507/0.124/154/0.339/715/998,803. Own deltas: every stand +1 draw except **mid +2 draws**; prims +980 at arrival/approach/far/side/side-pond and **+1,380 at mid** (the known +400 background counter variance, new mid 158/604,465 vs 374's 157/604,065); structure +0.001, −0.001, +0.011, 0, +0.010, +0.011; colours +3, +1, +12, 0, +15, +16; mean and near stay within ±0.004. Own numbers drift ≤0.002 mean / ≤0.001 structure / ≤3 colours from 374's logged run (its own deltas reproduce exactly from its logs: colours −2, −2, +11, 0, +12, +14; structure +0.002, 0, +0.011, 0, +0.009, +0.013; +1 draw/+980 prims at every stand in its logs), so the record's directional colour sentence is true of its run but not stable run to run (own arrival/approach rise slightly instead of falling by 2). **Corrections made:** (1) **far** — the lily raft is **not** hidden: both own and 374's far stills show it in the gap to the right of the gate between the gate post and the shrubs, as a small gold/cream patch on the pond water behind foreground grass tufts; the record's "not distinguishable (occluded)" sentence and "No claim..." are false and were rewritten to "visible in the gap to the right of the gate ... not a strong read". (2) **arrival** — the raft is a small pale-gold **cluster of blossoms on teal pads** among the reeds (visible gold/teal in the crop, small gold patch at full size), not merely a fleck that "does not read as separate flowers"; rewritten. (3) **mid** — the still shows roughly **a dozen or more** blossoms (most of the 14 instances; some clipped), not "roughly eight to ten"; rewritten. **What else matches:** arrival bridge mouth/threshold posts/rope/flags/lit lantern posts/far gate banner, crest orb/halo and amber lantern tower and signpost/pickup foreground; approach threshold mouth head-on, open balustrade, water both sides, lilies left as a partly screened gold/teal patch; mid strong read under the balustrade with red chevrons/rail/far gate crest clear; side raft on the left water with golden blossoms, pads and rim beads without blocking deck/rails; side-pond raft filling the foreground with the bridge chevrons/rail/lanterns and Star Tree behind. Landmark judgement: the existing bridge + threshold + far gate read as the crossing landmark; no new landmark needed; no art fix recommended on visibility. |
| 7. Performance and cost | **PASS WITH NOTE** — 374's 12 cycle logs are valid (own recount: 12/12 runs valid, 0 retries, 0 invalid/capped, 24 valid samples, cache old 2,150 / new 18,034, shader 279, host CPU 9–37%); own re-run of `374/analyze_pairs.cjs` reproduces its analysis file byte-identically: approach 18.813→19.308 ms, paired **+0.495 ms**, SD 0.536, CI [−0.067,+1.057], floor 0.764, 5/6 slower (blocks +0.960, +0.400, +0.410, +1.250, +0.190, −0.240; median +0.400, largest +1.250; not driven by one outlier); mid 17.925→17.780 ms, **−0.145 ms**, SD 0.264, CI [−0.422,+0.132], floor 0.376, 2/6; 45 floor held all 24 (min 50.2), 75 aim 0/6 in all four sets; +1 draw/+980 prims at both stands in its logs. **Own host state:** own `qa_361_vsync_diag` at **06:37 UTC** (1920×1080, 180 frames/state, 3 checks/0 failures, 61 s) found the host **in the 60.5 Hz cap state in every state**: default 60.60 fps (16.502 ms), vsync-off windowed 60.56 (16.512), reassert 60.59 (16.505), borderless 60.55 (16.516), exclusive 60.54 (16.518), 1280×720 60.57 (16.509), vsync-on 60.57 (16.511), off again 60.56 (16.512); focus true, refresh 120, host CPU 3–26%. The cap was **gone by 06:59** (own cycle test uncapped). It is a host state that can appear; 374's 06:00 diag did not show it. **Own paired 6+6** (07:00–07:05 UTC, clean `418988d` extract vs new, interleaved old/new with alternating order, Low 1080p, 150 frames, warm cache, 12/12 valid, 0 retries, uncapped, CPU 0–44%; pair 1 contended): approach old 59.30 fps (49.5–61.9) / 16.980 ms, new 57.28 (47.7–61.7) / 17.678 ms; paired **+0.698 ms**, SD 1.837, CI [−1.229,+2.626], floor 2.617, 4/6 slower (blocks −0.060, **+4.430**, −0.380, +0.040, +0.130, +0.030; dropping pair 2: five mean −0.048, CI [−0.275,+0.179]). Mid old 58.98 (39.7–63.5) / 17.460 ms, new 62.18 (44.7–66.6) / 16.415 ms; paired **−1.045 ms**, SD 0.947, CI [−2.039,−0.051], floor 1.349, 0/6 slower (blocks −2.840, −0.020, −1.060, −0.750, −0.850, −0.750; dropping pair 1: mean −0.686, CI [−1.138,−0.234], still below floor). Own **45 floor did not hold in pair 1 mid** (old 39.7 fps, new 44.7 fps; 2/24 samples under 45; all other samples ≥47.7); own **75 aim 0/6** in all four sets (max 66.6). Own ledger: mid +1 draw/+980 prims in **6/6** pairs; approach +1 draw in 4/6 pairs, +2 in pair 2, +0 in pair 3, prims +980/+988/+1,212/+1,620 because the in-frame background counter also varied old (draws 308/309, prims 755,959–756,199) and new (draws 309–311, prims 757,171–757,579). Authored cost is real: **+1 MultiMesh draw, 13,720 authored triangles**; frame-time cost is **not proven real** in either session (374 approach CI includes 0 and sits below its 0.764 ms floor; its 5/6/median +0.400/one +1.250 is a small positive hint only; own approach other-five mean −0.048 ms; 374 mid and own mid are negative, own below floor and pair-1-driven). No zero-cost and no speedup claim. |
| 8. Checks and probes | **PASS** — own runs: `qa_374_pond_check.gd` **43 checks / 0 failures** (11 s), `qa_374_pond_views.gd` **20/0** both trees, `qa_374_dump.gd` **2/0** both (30/29 s), `qa_374_pond_cycle.gd` all 12 runs exit 0 with valid samples; own probe `qa_375_pond_frame.gd` **14 checks / 0 failures** (70 s). All 374 probes call `_complete()` on their last line (dump:256, check:266, cycle:143, views:127); own probe ends with `_complete()` and uses `_allow_early_exit()` only on its missing-node guard. `grep -n '374\|375' godot/tools/qa/run_suite.sh` has no match (exit 1); `374/analyze_pairs.cjs` is read-only. Seed test genuinely tests the seed/order (own basis-column extraction, reverse and wrong-seed 0/14). |
| 9. Clean-tree suite | **PASS** — own suite on committed clean `acba030` (374 record/credits corrections + 375 probe, no runtime change): summary `suite run 2026-12-17 07:31:25 UTC`, `commit=acba030ea7388d7c0074ade5232e111b05e8d754`, `tree=clean`, **entries=76, pass-lines=3,461, fail-lines=0, exit=0, SUITE PASSED**; own recount 76 logs / 3,461 `^PASS` / 0 `^FAIL` / 76 runner `ok` / 0 fail; `version_stamp` 9/0 at `godot-alpha.11.67`; per-log PASS counts identical to the 374 suite logs. |
| 10. Credits and licence | **PASS WITH CORRECTION** — `godot/ASSET_CREDITS.md` has the new lily GLB and builder rows with source, Blender 4.5.3, author Starlight Hollow project (kidseib2), MIT link, edits, size, tris, verts, SHA-256, builder SHA-256, bounds, runtime details, rebuild note; `docs/licence-audit.md` has the accurate 374 row. **Correction made:** the credits row repeated the wrong footprint wording ("footprint radius 0.4989–0.5007 m (bounds corner 0.5323 m)"); fixed to bbox half-extents / bbox corner 0.7068 m / outermost vertex radius 0.5323 m. Builder docstring describes the real mesh (pad radius 0.48, 0.40 m tall, 8 outer petals ~32° = 0.56 rad, 8 inner ~57° = 0.98 rad, 8 rim beads) and says no base/stem/arch; minor comment note only (the code comment says "Two small pad lobes" while the loop builds 4; the record correctly says 4). No third-party assets. |

## 1. Files, hashes, mesh, builder, bridge unchanged

Own measurements on clean start HEAD `c18b74f`:

- `godot/assets/models/pond-moon-lily.glb`: **92,168 B**, SHA-256
  `7f01334e887419503e864f7473b82d3f4d39e490e9c07847319ba570a4cef8e5`;
  glTF 2.0 (`Khronos glTF Blender I/O v4.5.48`), 1 scene, 1 node
  (`PondMoonLily`), 1 mesh (`Cylinder`), 1 primitive, 1 material
  (`PondMoonLilyVertex`, roughness 0.88, metallic 0, doubleSided), attributes
  POSITION/NORMAL/TEXCOORD_0/COLOR_0; **2,124 vertices, 2,124 colours
  (7 distinct RGBA colours used), 980 triangles (2,940 indices)**; bounds
  x −0.4989..0.4989, y 0.0000..0.4004, z −0.5007..0.4937; bbox half-extents
  0.4989 × 0.5007, bbox corner radius **0.7068 m**, outermost vertex radius
  **0.5323 m** (the true footprint radius).
- `tools/blender/build_pond_lily.py`: **9,266 B**, SHA-256
  `1445219c98096ffa06136da8770dc7502e2234e9655e7f92ea4eb18c1e89d21a`.
- `godot/assets/models/meadow-pond-bridge.glb`: **453,340 B**, SHA-256
  `d98c522b1b14438c4cf36939647f71c1569db4057a15a2527bf0c0848588abca`
  (identical at `418988d`), 7,704 triangles, 7 primitives, 12,500 verts;
  `tools/blender/build_pond_bridge.py` git blob `be9608e9…` identical at
  `418988d` and `HEAD` (range diff empty). Note the working copy has CRLF, so
  its file sha256 is `258f4e4b…` while the blob is `5ee0e2ea…`; nothing in the
  range changed.
- Commit range `418988d..c18b74f`: 17 files changed, 2,264 insertions,
  1 deletion (`MISSION_STATE.md`); the deleted line is the previous "Latest
  checkpoint" banner. `godot/world/meadow_world.gd` +75/−0.
  `godot/tests/art_style_smoke.gd`, `godot/world/render_style.gd`,
  `godot/tools/qa/run_suite.sh`, `godot/VERSION` diff empty
  (`godot-alpha.11.67`).

## 2. Rebuild determinism (own two clean rebuilds)

Blender 4.5.3, committed builder copied to `/tmp/375/rebuild1/tools/blender/`
and `/tmp/375/rebuild2/tools/blender/`, each writing
`godot/assets/models/pond-moon-lily.glb` in its clean root:

| Run | Bytes | Tris | Verts | SHA-256 |
| --- | ---: | ---: | ---: | --- |
| shipped | 92,168 | 980 | 2,124 | `7f01334e887419503e864f7473b82d3f4d39e490e9c07847319ba570a4cef8e5` |
| own rebuild 1 | 92,168 | 980 | 2,124 | `2bebbb2b4a166986e7c6041a7545f8e68e026c3911d623bb1d7de9ca09c27c50` |
| own rebuild 2 | 92,168 | 980 | 2,124 | `298832710fccae3d927c3fabe6f6d5b6975035b2496bfe44661fcb046575755f` |

Own GLB compare (all three pairs): POSITION, NORMAL, TEXCOORD_0 and COLOR_0
identical in order (0 differing vertices); triangle multiset over full
vertex attributes identical (980 unique keys); only index order differs:
shipped vs r1 **70** entries, shipped vs r2 **66**, r1 vs r2 **104** (first
difference at index 2364 in all three pairs). Bounds identical in every run
(x −0.4989..0.4989, y 0.0000..0.4004, z −0.5007..0.4937). The claim "not
byte-identical, triangle index order differs; attributes and triangle
multiset identical" is confirmed. Neither of 374's listed hashes
(`b0049930…`, `7005092e…`, `0042992b…`) nor the shipped hash appeared in own
draws; that is expected for an uncontrolled index order. No byte-identical or
cross-host identity claim is supported.

## 3. Runtime, node scope, seed and instances

- Runtime diff: `_build_pond_read_374()` added at the end of
  `MeadowWorld._ready()` after `_build_market_read_372()`; +75 lines, 0
  deletions; no other line of `meadow_world.gd` changed. The function builds
  one StandardMaterial3D, loads `res://assets/models/pond-moon-lily.glb`, uses
  `RandomNumberGenerator.seed = 0x3741`, loops the 14 fixed spots
  `[[-18.7, 8.9, 0.96], [-19.6, 7.1, 0.98], [-17.8, 8.0, 1.04], [-16.9, 8.9,
  0.94], [-17.8, 9.8, 1.02], [-19.6, 9.8, 1.10], [-16.0, 9.8, 1.12], [-16.9,
  10.7, 0.96], [-15.1, 10.7, 1.08], [-17.8, 11.6, 1.00], [-16.0, 11.6, 0.92],
  [-14.2, 11.6, 1.04], [-16.9, 12.5, 0.96], [-15.1, 12.5, 1.02]]`, draws
  `yaw = rng.randf() * TAU` then `y_scale = rng.randf_range(0.92, 1.08)` and
  sets `Basis(UP, yaw).scaled(Vector3(sc, sc*y_scale, sc))` at
  `(x, WATER_LEVEL + 0.03, z)`, makes one MultiMesh (`TRANSFORM_3D`, 14
  instances, mesh = GLB mesh), adds a `MultiMeshInstance3D` named
  `PondMoonLilies` to the world with `material_override` and `cast_shadow =
  OFF`, and prints `POND_READ_374 lilies=14 seed=0x3741 water_top=-1.690`.
- Own probe: node parent is `game.world`; 0 children; no collider, collision
  object, Area3D, ZapTarget, light or script; `use_colors=false`; material
  reads vertex colours as albedo, white albedo, roughness 0.880,
  metallic_specular 0.100, rim enabled 0.10/0.40.
- Seed extraction (own basis columns, not the runtime formula): 14/14
  yaw-first RNG bases (worst 0.000000), exact match of column lengths
  `(sc, sc*ys, sc)` and rotation directions; reverse order 0/14 (worst
  error 2.0), wrong seed `0x3742` 0/14; 14 distinct yaws; drawn Y scale range
  0.920–1.065; per-instance yaw/ys/columns printed in the probe log. The
  check is not trivially passing: a wrong order or seed fails all 14, and the
  yaw values genuinely differ.
- 14/14 spots and scales match; water top −1.690 (actual scene water disc
  top), origin error 0.00000, pond ellipse max 0.771 (limit 0.90), bed depth
  0.298–0.832 m.

## 4. Clearances, bridge, framing (own probe)

- Real `MeadowWorld.PATHS` (8 polylines, own segment distance): all-vertex
  min **2.9973 m** (`3.2`, instance 11 at (−13.72, −1.34, 11.39)); **0 of
  29,736** under 1.25 m; band 0–3 m above water: 29,736/29,736 vertices.
- Colliders: 231 `CollisionShape3D` total, 230 non-terrain; own exact
  local-frame signed distances for box/cylinder/sphere/capsule: **0 vertices
  inside**, nearest **0.3953 m** (`PondRim6/CylinderShape3D`, i13). Per
  instance nearest active collider: i0 2.441 (BridgeLantern box), i1 0.668
  (BridgeLantern box), i2 1.486 (BridgeLantern box), i3 1.785
  (PondBridgeDeck), i4 2.752 (PondRim9), i5 1.814 (PondRim11), i6 1.563
  (PondBridgeDeck), i7 2.144 (PondRim8), i8 1.410 (PondBridgeDeck), i9 1.153
  (PondRim8), i10 1.315 (PondRim7), i11 1.119 (PondRim6), i12 0.427
  (PondRim8), i13 0.395 (PondRim6). Engine sphere query
  (`PhysicsDirectSpaceState3D.intersect_shape`, mask all, bodies+areas) at
  each nearest active vertex: hit at d+0.012 in 14/14, clear at d−0.02 in
  14/14. Note: own scan shows **26 of the 230** non-terrain shapes have
  `collision_layer = 0` at boot (hidden hub objects, e.g. the garden
  ZapTargets near the pond; the all-collider scan includes them; the nearest
  overall 0.3953 m is active layer 1). The 374 collider scan is therefore
  conservative and all its reported numbers reproduce.
- Bridge: authored body AABB in bridge local frame
  (−6.560, −2.830, −2.380)..(6.560, 3.258, 2.380) = 13.120 × 6.088 × 4.760,
  7 surfaces; nearest lily vertex to that AABB **0.617 m** (i11), 0 inside.
  Own exact point-to-triangle distance over all 7,704 bridge triangles:
  **1.1783 m** (i11). Deck/ramp/parapet corridor in bridge local frame
  (|x| ≤ 7.05, |z| ≤ 2.18): **0 vertices**; nearest across **2.997 m**.
- Clearances: pad bed **16.784 m**; pickup **3.117 m** (pickup31, base_y
  −0.58); find **26.113 m** (`MarketFoundDrop`); portal **20.242 m**; hub
  pieces (own list without the lantern) 3.445 m (stone circle); spacing
  **1.273 m**. The `BridgeLantern` ZapTarget box (1.6×1.9×1.6 at
  (−18.600, −0.521, 5.200)): check's `hub_min` **0.596 m** 2D footprint gap
  (0.8 m half-box minus footprint); own nearest actual vertex to the box in
  3D **0.668 m** (lily top overlaps the box's y range, so 3D ≈ xz gap).
- Arrival framing (scene arrival stand = bridge centre + along × 12):
  child (−5.500, −0.927, 16.872), camera (−2.329, 2.293, 19.474), aim
  (−17.688, 0.768, 1.642): 29,736/29,736 vertices in frustum, 14/14 instances,
  rect **x 449.2..566.6, y 215.0..271.4** of 1280×720; 70 targets (9 bridge,
  40 pickups, 3 pads, 6 portals, 2 finds, dark lantern, market bell, stone
  circle, 8 path-4 points), **0 blocked**, 0/40 pickups blocked. Scope counts
  in the same run: children 493, MultiMeshes 13, colliders 231, 40 pickups,
  3 pads, 3 pots, 2 puffs, 2 finds, 6 portals, 4 stalls.

## 5. Dump, other zones, protected files

Own windowed `qa_374_dump.gd` on the clean `418988d` extract and the new tree
(2 checks / 0 failures each; 30 s and 29 s):

- World children **492 → 493**; the one added line is
  `PondMoonLilies|MultiMeshInstance3D|0`; all 492 existing children identical.
- MultiMeshes **12 → 13**; the one added line is `PondMoonLilies`
  (`inst=14`, origin hash `1321442f69029b6c`, full hash `29c6161ec81ab214`);
  all 12 existing MultiMeshes identical old vs new, including
  `MarketHangingLanterns` (17, hash `ec1072ecae24ea36`),
  `MarketHangingFruit` (16, `ca8a441506ce7831`),
  `MarketHangingStrips` (54, `e7a5d5a1510a53b7`),
  `MarketPennants` (6, `db0ce9dc372be6a9`) frozen at t=0.
- Colliders **231 both**; own diff: 230 of 231 lines identical; the differing
  line is the existing auto-named box (size 1.120×1.120×0.860, parent
  `@StaticBody3D@2092`, owner `@Node3D@2058`) at xz **(−1.455, 25.626)** old
  vs **(−1.457, 25.626)** new (0.002 m); 374's own logs show the same box at
  −1.456 vs −1.457 (0.001 m). This is the pre-existing idle-bobbing collider
  noted in 373, not a change. Areas 0 both (identical hash).
- Pickups 40 `fa5dd4af3021c94e`; portals 6 `b3d19569a213654c`; named finds 4
  `94184cbe9ffe8a53`; story `bfbc5745f1bbcd88` (`landmark=<null>`); all 22
  hub nodes and both lanterns identical; all 6 other zones identical:
  cove 41 rng −2905092805382076337 child `b7e2be46cafb197d` layers
  `12772d84a61f48a9`; falls 53 / 2702439616473644390 / `6e11ec775eca4c51` /
  `290489bcbb1fce25`; grove 39 / 3496584422768266163 / `9e45fe60f47e625c` /
  `3b9e1e607eb0dac3` pickups 40 `05351789103b3adc`; hollow 26 /
  7254021588329108805 / `869c4c1955c92692` / `d815ec1c49c9c6d5`; peaks 33 /
  1439757779517835236 / `f0d11de71e01ab3b` / `0b8249f4d02053a1`; words 39 /
  −5881320315561459617 / `3f77aaefc653a172` / `7038b2ec0274ca7d` pickups 40
  `d98910d543d90041`.
- Protected files untouched in `418988d..c18b74f`: `art_style_smoke.gd`,
  `render_style.gd`, `run_suite.sh`, `VERSION`; `MISSION_STATE.md` diff only
  the 374 checkpoint. **Docs note:** `HANDOFF.md` was not updated in the 374
  range (its latest entry was still 373); this audit adds the 375 checkpoint
  entry to it.

## 6. Look: own old/new stills and visibility check

Own run of `qa_374_pond_views.gd` (1152×648, 20/0 both trees, old 16 s, new
15 s). Own numbers:

| Stand | Tree | mean | structure | colours | near | draws / prims |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| arrival | old | 0.536 | 0.136 | 104 | 0.390 | 351 / 758,847 |
| arrival | new | 0.535 | 0.137 | 107 | 0.394 | 352 / 759,827 |
| approach | old | 0.530 | 0.119 | 121 | 0.688 | 309 / 750,201 |
| approach | new | 0.528 | 0.118 | 122 | 0.690 | 310 / 751,181 |
| mid | old | 0.544 | 0.107 | 104 | 0.651 | 156 / 603,085 |
| mid | new | 0.546 | 0.118 | 116 | 0.651 | 158 / 604,465 |
| far | old | 0.507 | 0.081 | 85 | 0.268 | 956 / 1,221,937 |
| far | new | 0.507 | 0.081 | 85 | 0.268 | 957 / 1,222,917 |
| side | old | 0.498 | 0.089 | 112 | 0.333 | 300 / 651,164 |
| side | new | 0.501 | 0.099 | 127 | 0.333 | 301 / 652,144 |
| side-pond | old | 0.503 | 0.113 | 138 | 0.335 | 714 / 997,823 |
| side-pond | new | 0.507 | 0.124 | 154 | 0.339 | 715 / 998,803 |

Own deltas (new − old): mean −0.001, −0.002, +0.002, 0, +0.003, +0.004;
structure +0.001, −0.001, +0.011, 0, +0.010, +0.011; colours +3, +1, +12, 0,
+15, +16; near +0.004, +0.002, 0, 0, 0, +0.004; draws +1 at arrival,
approach, far, side, side-pond and **+2 at mid**; prims +980 at all except
**+1,380 at mid** (new mid draws 158 / prims 604,465 vs 374's 157 / 604,065;
the extra +1 draw/+400 prims is the same background variance 374 itself saw
in its mid perf runs). 374's own logs reproduce its table and its deltas
exactly (verified line by line). Own run differs from 374's logged run by
≤0.002 mean, ≤0.001 structure, ≤3 colours, ≤0.002 near; the record's
"colours fall by 2 at arrival and approach" is true of its logged run but
not reproducible (own arrival/approach rise by 3 and 1), so it should be
read as session noise, not as a stable effect. Likewise 374's "+1 draw /
+980 prims at every stand" is true of its logs; own mid shows the known
+400 background variance (still +980 for the lily itself).

**Stills opened (all 12 own old/new at full size; crops 3×–4× of own new and
374 logged stills):**

- **arrival** — bridge mouth ahead on the brown path with tall threshold
  posts, sagging rope and red/cream flags, lit lantern posts flanking, the far
  gate's banner, crest orb/halo and amber lantern tower behind; child on the
  path with signpost, pickups and picket foreground. The pond is a small blue
  sliver left of the bridge; in it the gold lilies on teal pads are visible
  as a small pale-gold cluster among the reeds and existing green pads (the
  4× crop shows several distinct blossoms; at 1× it is a small gold patch).
  Old still has only green pads and reeds. **Record corrected** here: it
  called this "a small pale-gold fleck ... does not read as separate flowers".
- **approach** — threshold posts, rope and flags frame the bridge head-on,
  open balustrade leads to the far gate crest, turquoise water on both
  sides; on the left water the lily raft is partly screened by reeds and
  posts, showing as a gold/teal patch of blossoms with cream tips, not a
  clear row. Matches the record (new; old has no gold).
- **mid** — on the deck crown, the gold moon-lilies on teal pads read clearly
  on the left water below the balustrade. Count in the opened still is about
  a dozen or more (most of the 14 instances; some clipped by the frame), not
  "roughly eight to ten". Red chevrons, rail and far gate crest stay clear.
  **Record corrected** for the count.
- **far** — from the far bank looking back at the crest, banner, crest
  orb/halo, gate posts, Star Tree and foreground foliage dominate; the deck
  is mostly hidden by the gate and shrubs; the lily raft **is visible** in
  the gap right of the gate (between the white gate post and the shrubs) as
  a small gold/cream patch on the pond water behind grass tufts, in both my
  own and 374's far still; old still shows only pale water/reeds there.
  **Record corrected** (it said not distinguishable / occluded, and made no
  claim from the far stand).
- **side** — near-bank side camera: pale bridge over turquoise water, open
  balustrade, lantern posts, far gate crest/amber tower behind; lily raft
  clearly on the left water in front of/below the bridge as a cluster of
  golden star blossoms on teal pads with gold rim beads, not blocking deck
  or rails. Matches.
- **side-pond** — free camera over the pond looking back: the lily raft
  fills the foreground with many gold blossoms on teal pads; behind it the
  bridge deck with red chevrons, rail, hanging lanterns, lane post, far gate
  crest and Star Tree read clearly. Matches; strongest foreground read.

Landmark judgement: the existing bridge, threshold mouth and far gate carry
the crossing from every still; the moon-lilies are a decoration family, not a
landmark; no art fix is recommended on visibility.

## 7. Performance: host state, 374 reanalysis, own paired 6+6

- **374 logs valid, numbers reproduce.** Own recount of
  `godot/build/qa/374-cycle-old|new/run1..6.log`: 12/12 runs exit clean, 0
  retries, 0 invalid/capped samples, 24 valid samples, cache old 2,150 / new
  18,034, shader 279 both, host CPU 9–37%. Own re-run of
  `374/analyze_pairs.cjs` reproduces `374-cycle-analysis.txt` byte for byte:
  approach 18.813→19.308 ms, +0.495 ms, SD 0.536, CI [−0.067,+1.057], floor
  0.764, 5/6 slower (blocks +0.960, +0.400, +0.410, +1.250, +0.190, −0.240);
  mid 17.925→17.780 ms, −0.145 ms, SD 0.264, CI [−0.422,+0.132], floor 0.376,
  2/6 slower; 45 floor held all 24 (min 50.2); 75 aim 0/6 all four sets;
  +1 draw/+980 prims at both stands in its logs.
- **Own vsync diag (06:37 UTC, run first):** the host was **in the 60.5 Hz
  cap state in all 8 states**: default 60.60 fps/16.502 ms, vsync-off
  windowed 60.56/16.512, reassert 60.59/16.505, borderless 60.55/16.516,
  exclusive 60.54/16.518, 1280×720 60.57/16.509, vsync-on 60.57/16.511, off
  again 60.56/16.512; focus true, refresh 120, host CPU 3–26%; 3 checks /
  0 failures, 61 s (`godot/build/qa/375-audit/logs/vsync.log`). The cap had
  **cleared by 06:59** (own cycle test valid uncapped). So the cap is a host
  state that can appear on this host; 374's 06:00 diag (110–125 fps) and its
  06:00–06:09 cycle run were uncapped, own 06:37 diag was capped, own
  07:00–07:05 run was uncapped.
- **Own paired 6+6** (07:00–07:05 UTC; clean `/tmp/375/old/godot` from
  `418988d` vs new; interleaved old/new with alternating order; Low 1920×1080
  window; 150 frames/sample; warm cache; 12/12 runs valid, 0 retries,
  uncapped, focused true, refresh 120, CPU 0–44%; pair 1 was contended):

| Stand | Tree | n | fps mean (range) | ms mean (range) | p95 range | max max | draws / prims |
| --- | --- | ---: | --- | --- | --- | ---: | --- |
| approach | old | 6 | 59.30 (49.5–61.9) | 16.980 (16.16–20.21) | 18.12–23.42 | 30.93 | 309 (two 308) / 756,199 (one 755,959; two 756,191) |
| approach | new | 6 | 57.28 (47.7–61.7) | 17.678 (16.21–20.97) | 18.00–24.38 | 30.66 | 310 (one 311, two 309) / 757,179 (one 757,579; two 757,171) |
| mid | old | 6 | 58.98 (39.7–63.5) | 17.460 (15.76–25.19) | 17.31–29.90 | 31.31 | 156 (one 157) / 603,651 (one 604,051) |
| mid | new | 6 | 62.18 (44.7–66.6) | 16.415 (15.00–22.35) | 17.33–27.43 | 29.73 | 157 / 604,631 (one 605,031) |

- **Own paired stats:** approach blocks [−0.060, **+4.430**, −0.380, +0.040,
  +0.130, +0.030]: mean **+0.698 ms**, SD 1.837, CI [−1.229,+2.626], 80%
  floor 2.617, slower 4/6; dropping pair 2 (new approach 47.7 fps, host
  contended) the other five average **−0.048 ms** (CI [−0.275,+0.179]).
  Mid blocks [**−2.840**, −0.020, −1.060, −0.750, −0.850, −0.750]: mean
  **−1.045 ms**, SD 0.947, CI [−2.039,−0.051], floor 1.349, slower 0/6;
  dropping pair 1 (old mid 39.7 fps and new 44.7 fps, first-pair host
  contention) the other five average −0.686 ms (CI [−1.138,−0.234], still
  below the floor). Own **45 fps floor failed in pair 1 mid** (old 39.7,
  new 44.7; 2 of 24 samples under 45; all other samples ≥ 47.7). **75 fps
  aim 0/6** in all four sets (best 66.6). **Ledger:** mid +1 draw / +980
  prims in 6/6 pairs; approach +1 draw in 4/6 pairs (pair 2 +2, pair 3 0)
  and prims +980 in 3 pairs (+988, +1,212, +1,620 in the others) because
  the in-frame background counter varied in both trees. Authored +1 draw /
  13,720 triangles is real.
- **Cost verdict:** the +1 MultiMesh draw and 13,720 authored triangles are
  real; frame-time cost is **not proven real**. 374's approach +0.495 ms has
  a CI including zero and lies below its 0.764 ms 80% floor; its 5/6 slower
  and median +0.400 with a largest +1.250 is at most a small positive hint
  (not a single-outlier artefact). Own run does not confirm it (other-five
  mean −0.048 ms; pair 2 outlier +4.43 ms is host contention). Mid is
  negative in both sessions (−0.145 and −1.045 ms, own below floor and
  pair-1-driven). No zero-cost and no speedup claim is made. 45 fps aim is
  not met on this host for 75 fps; 45 floor held in 374's session and failed
  in own pair 1 only.

## 8. Checks, probes and protected files

- Own runs on the new tree: `qa_374_pond_check.gd` **43/0** (11 s),
  `qa_374_pond_views.gd` **20/0** (15 s) and **20/0** on old (16 s),
  `qa_374_dump.gd` **2/0** new (29 s) and **2/0** old (30 s),
  `qa_374_pond_cycle.gd` 12 runs exit 0 valid; own `qa_375_pond_frame.gd`
  **14/0** (70 s; log `godot/build/qa/375-audit/logs/frame.log`). Every 374
  probe calls `_complete()` on its last line; own probe ends with
  `_complete()` (early guard uses `_allow_early_exit()`). None of 372/373/
  374/375 probes is in `run_suite.sh` (`grep -n '374\|375'` exit 1).
  `374/analyze_pairs.cjs` is read-only.
- Weaknesses noted (not errors that change a verdict): the 374 check's hub
  lantern clearance 0.596 m is a 2D footprint estimate (true vertex-to-box
  3D 0.668 m, still clear); the collider scan counts 26 inactive layer-0 hub
  shapes (conservative); the first failing check run's log was not kept
  (only final 43/0 and an earlier 38/0 log remain), so the "two failures
  first" and "3,524 vertex hits" story is supported geometrically (the old
  spot (−18.7, 6.2) overlaps the BridgeLantern box footprint) but cannot be
  re-read from logs; the probe's "spot 0 moved ... before any views, dump or
  perf" is consistent with the single runtime version.
- Protected files (`art_style_smoke.gd`, `render_style.gd`, `run_suite.sh`,
  `godot/VERSION`) unchanged in the audited range; `meadow_world.gd`
  +75/−0; no art/runtime/collider/pin/export/seal/version change in this
  audit; own commits touch only docs/credits and the new audit probe.

## 9. Clean-tree suite

Own suite (`powershell -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/375-audit/suite-clean`) on the
committed clean `acba030` (374 record and credits corrections + 375 probe; no
runtime change; `git status --short` empty before the run). Summary
`godot/build/qa/375-audit/suite-clean/suite-summary.txt`:

```
suite run 2026-12-17 07:31:25 UTC
commit=acba030ea7388d7c0074ade5232e111b05e8d754
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Own recount: 76 logs, 3,461 lines starting `PASS`, 0 lines starting `FAIL`, runner 76 `ok` lines and 0 fail lines, exit 0; `version_stamp` 9/0 at `godot-alpha.11.67`; per-log PASS counts identical to the 374 suite logs. The final docs commit (this audit,
the 374 pointer and checkpoint) is docs-only on top of `acba030`.

## 10. Corrections made to the 374 record and credits

In `docs/qa/374-pond-look.md`:

1. Footprint wording (mesh section): bbox half-extents 0.4989–0.5007 m,
   bbox corner radius 0.7068 m, outermost vertex radius 0.5323 m (the
   footprint radius the checks use) — replaced "footprint radius
   0.4989–0.5007 m (bounds corner 0.5323 m)".
2. Hub/lantern clearance: 0.596 m labelled as the 2D footprint gap; nearest
   actual lily vertex to the BridgeLantern ZapTarget box in 3D 0.668 m.
3. Arrival prose: the lily raft is a small pale-gold cluster of blossoms on
   teal pads among the reeds (partly hidden by green pads/reeds), reading as
   a small gold patch at full size; removed "does not read as separate
   flowers".
4. Mid prose: roughly a dozen or more blossoms (most of the 14 instances;
   some clipped by the frame), not "roughly eight to ten".
5. Far prose: the raft is visible in the gap to the right of the gate,
   between the gate post and the shrubs, as a small gold/cream patch on the
   pond water behind foreground grass tufts (same in 374's own still); it is
   not a strong read. Removed "not distinguishable (occluded)" and the
   "No claim" sentence.
6. Honest-limits bullet aligned ("small gold patch or fleck (visible in the
   far gap right of the gate)").

In `godot/ASSET_CREDITS.md`: same footprint wording fix in the
`pond-moon-lily.glb` row. No other credits or licence row needed a change;
`docs/licence-audit.md` 374 row was already accurate.

A `## 375 audit` pointer section is added to the 374 record in the follow-up
docs commit. No art, runtime, collider, pickup, find, pin, version, export or
seal was changed.

## 11. Not proven / not done

- No child or human read test, no audio; stills (1152×648 and crops) and
  numeric measurements only.
- No art/runtime/collider/pickup/find/pin/ceiling/export/seal edit, no
  version bump (`godot-alpha.11.67`), no export, no seal.
- Rebuild is non-deterministic in triangle index order on this host; own two
  rebuilds gave `2bebbb2b…` and `29883271…` (neither the shipped
  `7f01334e…`); no cross-host or cold-cache rebuild test; 374's listed
  rebuild hashes were not reproduced (expected).
- First failing check log not kept: the spot-0 move rationale is
  geometrically consistent, but the 3,524-hit figure is not verifiable from
  the remaining logs.
- Host performance state was unstable during this audit: 60.5 Hz cap in own
  06:37 diag (all 8 states), uncapped at 06:59 and during own 07:00–07:05
  paired run; pair 1 contended (CPU 44%), own 45 floor failed in pair 1 mid
  (both trees). Cause of the 60.5 Hz cap remains unknown; 75 fps aim unmet
  in both sessions.
- Own paired run's approach/mid means are dominated by host contention
  outliers; the cost question is not settled beyond "not proven real".
- 26 of the 230 scanned collider shapes are layer-0 inactive hub objects at
  boot; the scan is conservative (nearest shape PondRim6 is active).
- Far/arrival/mid visibility judged at 1152×648 plus 3×–4× crops on this
  host; no human or child judgement; no controller/touch validation.
- `godot/build/qa/` evidence is ignored and not committed; the audit probe
  `godot/tools/qa/qa_375_pond_frame.gd` and corrections are committed.
