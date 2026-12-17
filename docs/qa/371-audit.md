# 371 — Independent audit of the 370 Meadow hub look pass

Date: 17 December 2026
Branch: `godot-development`
Start HEAD = origin: `47a3467` (clean), version `godot-alpha.11.67`.
Audited: `docs/qa/370-meadow-look.md` and the changes in `b5ccbed..47a3467`
(`3bf69da` art/probes/record, `c594fca` docs/suite, `47a3467` wording fix).
Own probe: `godot/tools/qa/qa_371_frame.gd` (non-suite, calls `_complete()`,
committed `482b455`). Own old tree: clean extract of `b5ccbed`
(`git archive b5ccbed godot`) in `/tmp/371/old/godot` with its own
`--headless --import` (exit 0) and the 370 views/dump/check probes copied in.
Own rebuilds: `/tmp/371/rebuild1`, `/tmp/371/rebuild2`.
No art, runtime, collider, pickup, find, pin, ceiling, fog, exposure, export,
seal or version was changed by this audit.

## Verdicts

| Item | Verdict |
| --- | --- |
| 1. Sun Gate asset, builder, rebuild, placement, ground | **PASS** — gate GLB 115,588 B, SHA-256 `9323f7e1942a3bfe4a8fda5b285c17c5b53c3789b2153f6fcd19a08c8750981e`, 1,440 tris, 2,640 verts/colours, 1 surface `MeadowSunGateVertex`, local bounds x −3.505..3.415, y −0.100..9.170, z −0.420..0.600 (6.920 × 9.270 × 1.020 m); node `(0.55, −0.8523, 14.2)`, scale 1, yaw 0; world bounds (−2.955, −0.9523, 13.780)..(3.965, 8.3177, 14.800); builder 14,529 B SHA-256 `a52aa7017ea478a214e8a5909c9325e1af75b447eec176450e3bc6de9f29e2b2`; two own clean-temp rebuilds both reproduced the shipped gate and daisy GLBs byte for byte on this host. Base gap via ray/`_ground_at` −0.0974..−0.0150 m over 48 vertices (all hit `GroundCollision`), via `height_at` −0.0980..−0.0147 m (mean −0.0593). Builder docstring word "arched" is wrong for the straight beam, see credits correction. |
| 2. Sun daisy family | **PASS** — GLB 30,044 B, SHA-256 `59106f00241ac5b41cd541a0d27bdea374afbb61bae6078cc4cecae6cef6ef3e`, 344 tris, 666 verts/colours, 1 surface, y −0.011..1.255 (top 1.255 m above origin, 1.266 m full extent), max horizontal radius 0.4681 m; `MeadowSunDaisies` 16 instances, 16/16 fixed spots, own seed `0x3701` reproduces all 16 transforms with the Y-scale draw before yaw (16/16, error 0.00000; yaw-first 0/16, error 4.05441), origins/ground 0.0000 error; clearances: bowed path footprint 2.425 m (i6), 0 under 1.25 m, pad bed 2.368 m, pickup 0.840 m, find 4.897 m, collider 0.441 m (i8) 0 hits, hub 1.815 m (stone circle); no collider/Area/ZapTarget/light/script/shadow. |
| 3. Gate vs real paths, opening, real W walk | **PASS WITH CORRECTION** — walking band (n 540) min **1.4075 m** (`line0[6]`), 0 under 1.25 m; pillar-only isolated min 1.4075 m; overhead within 1.25 m of the walk lowest **4.370 m** above base (within 1.0 m also 4.370); all-vertex min 0.000 m is overhead geometry only (861 overhead verts). Opening: pillar faces alone world x −2.87..−2.21 and 3.22..3.88 (record), low moss tufts at base reach −2.091 and 3.105 (gap 5.196 m); path x at z 14.2 is 1.733, clear right 1.372 m, margin 1.042 m for a 0.33 m child. W walk passes the gate plane and touches no pillar or solid collider (own 170-sample walk (0,−0.75,30)→(0.59,−0.64,11.10): nearest pillar horizontal 2.573 m, 0 solid layer-1 contacts, nearest solid 1.175 m; passes only pickup layer-2 ZapTarget boxes FunPickup5/11). **Correction:** the record's "stays on the bent main walk" is false: holding W cuts up to **3.042 m** off the bowed centreline at (0.24, 22.64), 67/170 frames > 1 m, 39 > 1.5 m, 28 > 2 m; the check only asserts x inside −0.5..2.6. Also the printed `end_ground_gap=-1.480` is `_ground_at` hitting the child's own Explorer capsule (ray y 0.840), not a prop; excluding Explorer the ray hits `GroundCollision` at −0.661 vs `height_at` −0.6616, terrain gap +0.022 m. |
| 4. Gate colliders, pickups, pads, finds, hub clearances | **PASS WITH NOTE** — 231 CollisionShape3D in the game (126 box, 68 cylinder, 35 sphere, 1 capsule Explorer, 1 concave terrain); 230 scanned (terrain excluded; includes Explorer capsule and the 40 pickup 1 m ZapTarget boxes on layer 2). 0 gate vertices inside any; nearest **0.2554 m** (`FunPickup29` box; check run 0.2597; record 0.2550; bob makes it vary 0.249–0.260). Key boxes: FunPickup1 0.8448, FunPickup9 1.3689, FunPickup0 4.6676, FunPickup10 6.7113, FunPickup11 4.8500. Pickup nearest 3D **0.952 m** to pickup29 at +0.45 m (any-height 0.946; low horizontal 0.937); PopPad2 centre min **0.809 m**, disc clear **0.149 m** against 0.660 m mesh radius; finds 8.383, stone circle 11.395, dark lantern 6.442, bell 7.697. |
| 5. Arrival frame, occlusion, key views | **PASS WITH CORRECTION** — arrival camera (0.721, 1.832, 34.238) 1280×720: 2,640/2,640 gate vertices in frustum, rect x 567.5..751.7, y 17.7..268.6, cover 14.4% × 34.8%. Own 66-target claim list (dark lantern 1, stone circle 1, bell 1, hub finds 2, portals 6, pads 3, pickups 40, forward way points z14/z11 2, trunk 1, crown sides 2, paths 7): **0 blocked**. **Correction:** the record's prose omitted the 2 forward way points (its enumeration summed 64, not 66) and said "0 finds" in the table; the check and own probe include all 40 pickups, 3 pads, 6 portals, both finds, both forward way points and lantern. A broader own 538-point sample has 0 blocked on all 120 pickup, 30 pad-rim, 42 portal, 8 find, 5 lantern, 18 stone-ring, 5 trunk and 14 forward-way points; only partial background silhouettes are hit (tree crown 10/21, MarketRead346 3/45, MarketFocal334 6/45, VillageStall0 7/45, VillageStall1 3/45, bell 1/5). Still stands and stills show the Star Tree trunk and market framed, not hidden; no key view is lost. |
| 6. Scope, dump, duplicates, pins | **PASS** — own old/new windowed dump (2/0 both): world children 488→490 (only `MeadowSunDaisies`, `MeadowSunGate` added), MultiMeshes 10→11, colliders 231 both (one 1 mm idle-wobble line), areas 0 both, pickups/pads/pots/puffs/portals/finds/story/defs/other 6 zones identical; 6 shared MultiMeshes identical and 4 market hanging/pennants differ only by elapsed sway; runtime diff is +94 lines only in `meadow_world.gd` (new `_build_meadow_read_370()` called at the end of `_ready()`, no line deleted/moved); no new collider/Area/ZapTarget/light/script/shadow; no shared signature removed; `art_style_smoke.gd`, `run_suite.sh` and version untouched. |
| 7. Look | **PASS WITH CORRECTION** — own old/new views 16/0 each, 7 stills 1152×648; +2 draws and +1,784 prims at all 7 stands. From arrival the Sun Gate reads clearly as a storybook meadow landmark behind/above the wooden welcome arch, centred with the Star Tree, with daisies in the near grass; from gate/mid the full pale gate, teal banners and sun crest frame the Star Tree trunk and market; from west the gate is clearly visible centre-right behind the pond/market. **Corrections:** the record's west prose (gate absent/blocked by stone circle and pad) is false, and its east prose is overstated (only the top of the gold sun crest peeks above the Star Tree canopy; right pillar/banner/beam end do not read). Own repeat at west read 888/1,029,629→890/1,031,413 vs the chat's logged 889/1,105,661→891/1,107,445 (same still; +2/+1,784 held); record table matches its logs. Own repeat metric drift is ≤0.003 structure / 2 colours / 0.006 mean, so the exact "within ±0.003" is session-specific; direction (up or flat) holds. |
| 8. Cost | **PASS WITH NOTE** — chat logs reanalyzed with `bun godot/tools/qa/370/analyze_pairs.cjs` reproduce every 370 number exactly: arrival 17.935→18.762 ms, +0.827 ms, SD 1.107, CI [−0.335,+1.988], 80% floor 1.577, 5/6 slower; gate 16.963→17.228 ms, +0.265 ms, SD 0.693, CI [−0.463,+0.993], floor 0.988, 4/6; 12 valid, 0 retries; 45 floor held all 12 (lowest 47.8 fps, new arrival pair 2 outlier), 75 aim 0/6 all four sets; cache old 2,144 / new 17,852, shader 279 both. **Own paired 6+6** (03:04–03:09 UTC, all 12 valid, 0 retries, uncapped 58.6–69.1 fps): arrival 15.175→15.467 ms **+0.292** CI [−0.596,+1.179] floor 1.205, 3/6 (one outlier pair +2.000 ms at 58.6 fps; other five mean −0.050 ms); gate 14.567→14.680 ms **+0.113** CI [−0.065,+0.291] floor 0.242, 5/6; own 45 floor held all 12 (min 58.6), 75 aim 0/6 all sets; own cache old 2,130 / new 17,880, shader 279 both. **Verdict on cost:** +0.827 ms arrival is not shown to be a real cost — both 370 CIs include zero and the means sit below their 80% floors, and the arrival mean is driven by one +2.95 ms outlier; own repeat is smaller and also outlier-driven. Ledger +6,944 tris / +2 draws is real. |
| 9. Checks and probes | **PASS WITH CORRECTION** — own `qa_370_meadow_check.gd` run 66 checks / 0 errors (12 s); it measures real `MeadowWorld.PATHS` polylines, not straight segments, with honest thresholds (path ≥ 1.25 m, walking band < 3 m, overhead ≥ 4.0 m, pad r 0.66 m, pickup 0.45 m, 230 collider boxes, 66 occlusion targets against real gate triangles, daisy 1.6 m pad bed). It does not test the RNG seed (own probe proves 0x3701), its "stays on the bent main walk" check only tests x inside −0.5..2.6, and its `end_ground_gap` prose is a self-hit. Views 16/0 both (19 s each), dump 2/0 both (30/31 s), analyzer read-only; all 370/371 probes call `_complete()` on the last line; `grep -n "370\|371" godot/tools/qa/run_suite.sh` has no match. |
| 10. Clean-tree suite | **PASS** — own suite on committed clean `482b455`: 76 entries, 3,461 PASS, 0 FAIL, exit 0, `tree=clean`, `SUITE PASSED` (details in section 7). |
| 11. Credits and licence | **PASS WITH CORRECTION** — both rows carry source, author, MIT licence, link, edits, size, tris, SHA-256 and builder SHA-256; licence row accurate. Credits row wording "arched pale beam" corrected to a straight pale stone beam (lintel) and daisy height clarified; builder docstring line 13 still says "arched" and was not edited so the builder SHA-256 stays valid. |

## 1. Assets, builder, rebuild, placement, ground

Own `sha256sum` and `wc -c` on the current tree:

- `godot/assets/models/meadow-sun-gate.glb`: 115,588 B, SHA-256
  `9323f7e1942a3bfe4a8fda5b285c17c5b53c3789b2153f6fcd19a08c8750981e`
  (matches 370). 1 surface, 2,640 vertices, 2,640 colour entries, 1,440
  triangles, material `MeadowSunGateVertex`. Local bounds x −3.505..3.415,
  y −0.100..9.170, z −0.420..0.600 (6.920 × 9.270 × 1.020 m).
- `godot/assets/models/meadow-sun-daisy.glb`: 30,044 B, SHA-256
  `59106f00241ac5b41cd541a0d27bdea374afbb61bae6078cc4cecae6cef6ef3e`
  (matches). 1 surface, 666 vertices/colour entries, 344 triangles, y
  −0.011..1.255, max horizontal radius 0.4681 m.
- `tools/blender/build_meadow_sun_gate.py`: 14,529 B, SHA-256
  `a52aa7017ea478a214e8a5909c9325e1af75b447eec176450e3bc6de9f29e2b2`
  (matches).
- **Rebuild on this host:** two own runs in clean temp copies
  (`/tmp/371/rebuild1`, `/tmp/371/rebuild2`) both produced gate
  `9323f7e1…0981e` and daisy `59106f00…f3e` with identical sizes. The
  byte-for-byte claim holds on this host; no cross-host claim is audited.
- **Runtime node (own probe, windowed 1280×720):** `MeadowSunGate` is a
  `Node3D` with 1 child mesh, position `(0.5500, −0.8523, 14.2000)`,
  expected `height_at` −0.8523, scale 1.0, yaw 0.0000; world bounds
  (−2.9550, −0.9523, 13.7800)..(3.9650, 8.3177, 14.8000). Shared material
  with daisies, albedo white, vertex colours true, roughness 0.880,
  metallic_specular 0.100, rim 0.100/0.400; both new nodes: 0 bodies,
  0 areas, 0 ZapTargets, 0 lights, 0 scripts, 1 geometry, shadow off.
- **Ground contact:** 48 base-bottom vertices all hit the terrain
  `GroundCollision` (no prop hits). Ray/`_ground_at` gap −0.0974..−0.0150 m
  (matches 370); direct `height_at` gap −0.0980..−0.0147 m, mean −0.0593
  (check log −0.0595). Origin ray −0.8519 vs `height_at` −0.8523.
  The ~0.3 mm range difference is `height_at` vs physics ray.
- **Daisy hidden fields:** 16 instances, 1 surface, 666 verts/344 tris/666
  colours (matches 370), `use_colors=false`, shadow off, material shared
  with gate. Seed `0x3701` reconstruction: Y-scale draw first then yaw
  matched **16/16** (basis error 0.00000); yaw-first matched 0/16 (error
  4.05441); 16/16 fixed spot origins/scale matched; ground error 0.0000.
  The 370 check does not check the seed; this own probe does.
- **Wording defect:** builder docstring line 13 says "an arched pale stone
  beam"; the geometry is `box("Beam", (6.79, 0.56, 0.72), (0.045, 6.28, 0.0))`
  — a straight horizontal lintel. The builder was left untouched (editing
  it would change the credited SHA-256); the record/credits wording was
  corrected.

## 2. Clearances, opening, walk, occlusion

Own matcher distances against the real bowed `MeadowWorld.PATHS` segments
(8 polylines, no straight-segment approximation):

- Gate all-vertex min 0.0000 m (861 overhead vertices within 1.25 m);
  walking band 0–3 m above base: n 540, min **1.4075 m** on `line0[6]`,
  0 under 1.25 m; isolated solid pillars (|local x| > 2.45, y < 5.9, n 936)
  min **1.4075 m**, 0 under 1.25 m; low structure ≤ 3 m min 0.5976 m;
  overhead within 1.25 m of the walk lowest **4.370 m** above base (within
  1.0 m also 4.370). Child capsule radius 0.33 m → 1.078 m margin.
- **Opening:** record's pillar-only world faces x −2.87..−2.21 and
  3.22..3.88 are correct for the shafts. Low moss tufts at the bases reach
  world x −2.091 and 3.105 (gap 5.196 m); real path x at z 14.2 is 1.733,
  clear right 1.372 m, margin 1.042 m for a 0.33 m child. The centre is
  open.
- **W real-input walk (own 170 samples):** from (0, −0.75, 30) to
  (0.59, −0.64, 11.10), passes gate plane z 14.2. Closest horizontal
  approach to either pillar axis **2.573 m** at (0.48, −0.85, 14.71) (no
  pillar touch; child radius 0.33). Solid layer-1 collider contacts:
  **0 frames**, nearest solid 1.175 m. It overlaps only the Explorer's own
  capsule and the layer-2 ZapTarget 1 m boxes of `FunPickup5` (10 frames)
  and `FunPickup11` (11 frames), which are not solid. The 370 check's own W
  walk (0, −0.63, 30)→(0.52, −0.79, 13.29) also passes.
  **False claim:** "stays on the bent main walk". Holding W moves x only
  ~0.2..0.5 while the PATHS centreline bows left: max offset **3.042 m** at
  (0.24, 22.64); 67/170 frames > 1 m, 39 > 1.5 m, 28 > 2 m; offsets at
  z 25/22/19/17/14.2/13.4 = 1.91/2.37/0.64/0.22/1.19/1.10 m. The child
  walks across grass, then through the open gate. The check assertion only
  tests `end_pos.x` in (−0.5, 2.6).
- **End ground gap:** the check prints `end_ground_gap=-1.480` because
  `island._ground_at` at the end hits `SunbeamMeadow/Explorer` (own probe:
  ray hits Explorer at ray y 0.840; end y −0.6396). Excluding Explorer the
  ray hits `GroundCollision` at −0.661; `height_at` −0.6616; terrain gap
  +0.022 m. 370's explanation "hits a prop above the terrain" is false.
- **Colliders:** 231 `CollisionShape3D` in the game (126 Box, 68 Cylinder,
  35 Sphere, 1 Capsule = Explorer, 1 ConcavePolygon = terrain); 230
  scanned (terrain excluded). 0 gate vertices inside any box; nearest
  **0.2554 m** to `FunPickup29` box (check run 0.2597; 370 logged 0.2550;
  pickup bob gives 0.249–0.260 across runs). Key boxes: FunPickup1 0.8448,
  FunPickup9 1.3689, FunPickup0 4.6676, FunPickup10 6.7113, FunPickup11
  4.8500 (record 0.8445/1.3682/4.6665/6.7109/4.8496, same bob spread).
- **Hub clearance:** pickups 40, pads 3, pots 3, puffs 2, finds 2, portals
  6; dark lantern `(−8.500, −1.491, 10.500)`, bell `(5.300, 2.397, 6.200)`.
  Nearest pickup 3D **0.952 m** to `pickup29` at +0.45 m (any-height
  0.946; low-band horizontal 0.937); pads: PopPad2 (4.605, 13.840) centre
  min **0.809 m**, disc clear **0.149 m** with 0.660 m mesh radius (other
  pads >17 m); gate sits inside PopPad2's 1.6 m bed by 1.451 m but outside
  the 0.66 m disc; find 8.383, stone circle 11.395, dark lantern 6.442,
  bell 7.697. Daisies: path footprint 2.425 m (i6), 0 under 1.25 m, pad
  bed 2.368 m, pickup 0.840 m, find 4.897 m, collider 0.441 m (i8) 0 hits,
  hub 1.815 m (stone circle). Own 16-spot table matches 370.
- **Arrival camera and occlusion:** real chase camera at
  `(0.721, 1.832, 34.238)`, 1280×720; 2,640/2,640 gate vertices in
  frustum; screen rect x 567.5..751.7, y 17.7..268.6 (14.4% × 34.8%).
  Claim target list 66: dark_lantern 1, stone_circle_centre 1, market_bell
  1, market_found_drop 1, meadow_found_stone 1, portal 6, pad 3, pickup
  40, way_forward_z14 1, way_forward_z11 1, star_tree_trunk 1,
  star_tree_crown_left/right 2, path 7 → **0 blocked**. The record's prose
  list sums to 64 because it omits the 2 forward way points; its "0 finds"
  wording means 0 of 2 finds. The 66 points are honest for all pickups,
  pads, portals, both finds, lantern, stone circle, bell, trunk, crown and
  forward way; own broader 538-point sample confirms 0 blocked on 120
  pickup, 30 pad-rim, 42 portal, 8 find, 5 lantern, 18 stone-ring, 5 trunk
  and 14 forward-way sample points, with only partial background
  silhouette hits: tree crown 10/21, MarketRead346 3/45, MarketFocal334
  6/45, VillageStall0 7/45, VillageStall1 3/45, bell 1/5. Daisies, pads,
  pickups, portals, lantern and way forward are unblocked; Star Tree and
  market remain framed/readable in the arrival, gate and west stills. No
  hiding of the Star Tree, stone circle, dark lantern, story bell/portal
  or market view matters.

## 3. Scope: own old-versus-new state dump

Own run of `qa_370_dump.gd` windowed on the clean `b5ccbed` extract and the
new tree (both 2 checks / 0 failures, 30/31 s; logs
`/tmp/371/logs/dump-old.log`, `dump-new.log`):

- Meadow world children 488 → 490; only two lines added:
  `MeadowSunDaisies|MultiMeshInstance3D|0` and
  `MeadowSunGate|Node3D|1` (hashes `f3221b6688ba743e` →
  `0e1c0b35da29ed1c`).
- MultiMeshes 10 → 11 (hash `6166619a58d985bd` → `49342f9e4bdea1ce`);
  `MeadowSunDaisies` has 16 instances. Six shared MultiMeshes are
  byte-identical in both transform hashes: Grass 13,502, Flowers 804, two
  auto groups 22 and 12, MarketValance 35, PondRimStones 22. The four
  market sway MultiMeshes (`MarketHangingFruit` 16, `MarketHangingLanterns`
  17, `MarketHangingStrips` 54, `MarketPennants` 6) differ only in the
  time-sway fields; no instance count or RNG loop changed.
- Colliders under game 231 on both (`668d530b0700f437` →
  `21e6000c0700f437`); 230 of 231 lines identical, one idle-wobble box at
  xz (−1.456, 25.626) → (−1.457, 25.626) (1 mm X). Areas 0 both.
- Pickups 40 hash `fa5dd4af3021c94e`; pads 3 hash `76467b41b69628af`;
  pots 3 `97795a0c0a1a7c86`; puffs 2 `7e9fb9b3e162c017`; portals 6
  `b3d19569a213654c`; named finds 4 `94184cbe9ffe8a53`; story
  `bfbc5745f1bbcd88`, `landmark=<null>`; all seven zone definitions
  identical; hub nodes (`star_tree_alpha8`, `MeadowWelcomeArch`,
  `MarketBell`, `MarketRead346`, `MarketFocal334`, `MeadowFoundStone`,
  `MarketFoundDrop`, ReturnLantern, ZoneLantern) identical.
- All six other zones identical: cove 41 (`b7e2be46cafb197d` /
  `12772d84a61f48a9`), falls 53 (`6e11ec775eca4c51` /
  `290489bcbb1fce25`), grove 39 (`9e45fe60f47e625c` /
  `3b9e1e607eb0dac3`, pickups `40:05351789103b3adc`), hollow 26
  (`869c4c1955c92692` / `d815ec1c49c9c6d5`), peaks 33
  (`f0d11de71e01ab3b` / `0b8249f4d02053a1`), words 39
  (`3f77aaefc653a172` / `7038b2ec0274ca7d`, pickups
  `40:d98910d543d90041`).
- `git diff b5ccbed..47a3467 -- godot/world/meadow_world.gd` is +94 lines,
  0 deletions: new `_build_meadow_read_370()` called at the end of
  `_ready()` after `_batch_static_art()`. No existing hub line, shared RNG
  loop, collider, script, pin, fog/exposure/art-style ceiling,
  `art_style_smoke.gd`, `run_suite.sh` or version changed. No duplicated
  shared signature was removed.

## 4. Look: own old/new views and stills

Own windowed run of `qa_370_meadow_views.gd` (1152×648, 16 checks / 0
failures each, 19 s each; logs `/tmp/371/logs/views-old.log`,
`views-new.log`; PNGs in `godot/build/qa/371-audit/views-old|new`).
Own repeat vs the 370 logged table:

| Stand | Tree | mean | structure | colours | near | draws / prims |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| arrival | old | 0.494 | 0.113 | 116 | 0.314 | 1022 / 1,148,749 |
| arrival | new | 0.494 | 0.118 | 124 | 0.314 | 1024 / 1,150,533 |
| gate | old | 0.504 | 0.097 | 135 | 0.334 | 854 / 1,017,539 |
| gate | new | 0.498 | 0.104 | 142 | 0.334 | 856 / 1,019,323 |
| mid | old | 0.521 | 0.105 | 132 | 0.353 | 722 / 988,425 |
| mid | new | 0.517 | 0.109 | 141 | 0.353 | 724 / 990,209 |
| arch | old | 0.541 | 0.090 | 125 | 0.500 | 487 / 820,779 |
| arch | new | 0.541 | 0.091 | 124 | 0.502 | 489 / 822,563 |
| east | old | 0.465 | 0.116 | 126 | 0.411 | 901 / 1,114,044 |
| east | new | 0.464 | 0.117 | 126 | 0.411 | 903 / 1,115,828 |
| west | old | 0.491 | 0.101 | 109 | 0.390 | 888 / 1,029,629 |
| west | new | 0.490 | 0.106 | 116 | 0.390 | 890 / 1,031,413 |
| south | old | 0.449 | 0.081 | 91 | 0.288 | 816 / 1,085,105 |
| south | new | 0.449 | 0.080 | 93 | 0.288 | 818 / 1,086,889 |

All seven stands gained exactly +2 draws / +1,784 prims in both the chat's
logs and own repeat. The six non-west stands match the chat's counts
exactly. At west, own repeat is 1 draw / 76,032 prims below the chat's
logged `889 / 1,105,661 → 891 / 1,107,445`; the old and new west stills
look the same (own and chat previews opened), so the extra chat draw was a
large edge/hidden object in its render state, not a new gate/daisy draw.
The table in `370-meadow-look.md` matches the chat's logs; the repeat note
was added.

Own metric drift vs the chat's table: structure ±0.002, colours ±2, mean
up to 0.006 (gate own 0.504→0.498; chat 0.502→0.499); near ±0.002. The
record's "mean within ±0.003" and exact structure/colour deltas are true
for its logged run, not a repeatable constant; direction (up or flat)
holds in both runs.

**Stills opened:** all 14 chat stills (7 before at
`/tmp/370/old/godot/build/qa/370-before-views`, 7 after at
`godot/build/qa/370-after-views`) and own repeats for arrival, east and
west from both trees. What reads:

- **arrival** — before: wooden welcome arch, Star Tree, market, no gate.
  After: the pale Sun Gate with gold sun crest and teal banners rises
  behind/above the welcome arch, centred with the Star Tree; golden sun
  daisies read in the left and right foreground grass. It reads as a
  storybook meadow with one clear landmark goal, not a worksheet. The
  near wooden welcome arch still dominates the foreground and partly
  overlaps the gate; the gate is still unmistakable.
- **gate** — before: tree and market, no gate. After: full Sun Gate fills
  the upper middle (pale pillars, slate bands/rings, teal/gold diamonds,
  teal banners with gold hems, gold sun crest with alternating rays),
  framing the Star Tree trunk and market. Clearly a storybook landmark.
- **mid** — pillars and banners close around the walk, Star Tree and
  market read through the opening; unchanged arch still.
- **arch** — camera at the gate plane; tree trunk/canopy and stalls fill
  the frame, gate not in view.
- **east** — foreground round pad/wooden frame and the Star Tree canopy
  hide almost all of the gate; **only the top of the gold sun crest peeks
  out near top centre behind the canopy**. Right pillar, banner and beam
  end do not read. Market intact. The 370 prose claiming the right pillar,
  banner and beam end read here was wrong.
- **west** — the Sun Gate is **clearly visible centre-right behind the
  pond and market**: gold crest, teal banners and pale pillars read; pond
  left, rock in the right foreground. The 370 prose claiming the gate was
  absent/blocked by the stone circle/pad and a close wooden prop did not
  match the still and was corrected.
- **south** — upper gate fragment behind the Star Tree canopy; partly
  hidden, as recorded; daisies in the near-left grass.

Daisies read as small golden sunflowers matching the gate's gold/cream/
teal palette and stay off the lanes and pads.

## 5. Cost: host state, chat-log analysis, own paired 6+6

`qa_361_vsync_diag.gd` run windowed 1920×1080, 180 frames per state, at
02:37:38–02:38:19 UTC (`/tmp/371/logs/vsync2.log`; 3 checks / 0 failures,
62 s): `game_vsync=1 max_fps=0 focus=true refresh=120 win=1920x1080`.
**Every state is capped at 60.53–60.58 fps (16.508–16.521 ms):** default
60.57, vsync-off windowed 60.57, reassert 60.57, borderless 60.58,
exclusive 60.58, 1280×720 60.56, vsync-on 60.57, off again 60.53; host CPU
2–32%, static mem 324–353 MB. An earlier 02:19 UTC diagnostic showed the
same ~60.53–60.60 fps cap. The 370 run at 01:35–01:37 UTC saw an uncapped
110.86 fps (9.020 ms) default. The hub paired runs below ran at
03:04–03:09 UTC and were **valid and uncapped** in all 24 samples
(58.6–69.1 fps, `capped=false`, `vsync=0`, `max_fps=0`, focused true,
refresh 120; 0 retries); the Cove diagnostic cap did not appear in the
heavier hub scene. Own cache counts: old `imported_files=2130`, new
`17880`, `user_shader_cache_files=279` both, `cold=false`; host CPU 0–14%,
static mem 295–297 MB.

Reanalysis of the chat's 12 logs with
`bun godot/tools/qa/370/analyze_pairs.cjs old old-1..6 new new-1..6`
reproduces the 370 table exactly:

- Arrival: old mean 17.935 ms (55.78 fps, 55.2–57.0), new 18.762 ms
  (53.47 fps, 47.8–56.9); paired blocks −0.270, +2.950, +0.620, +0.800,
  +0.600, +0.260 → **+0.827 ms**, SD 1.107, 95% CI [−0.335, +1.988], 80%
  floor 1.577, new slower 5/6.
- Gate: old 16.963 ms (59.03 fps, 55.1–61.6), new 17.228 ms (58.08 fps,
  55.0–59.5); blocks +0.280, +1.200, +0.360, −0.830, +0.690, −0.110 →
  **+0.265 ms**, SD 0.693, CI [−0.463, +0.993], floor 0.988, new slower
  4/6.
- 0 retries, all 12 valid, focused true, refresh 120, vsync 0, max_fps 0;
  old cache imported 2,144 / new 17,852, shader cache 279 both.
- Floor and aim: 45 fps floor held all 12 (lowest 47.8 fps, new arrival
  pair 2 outlier at 20.92 ms/47.8 fps, p95 22.82→24.22–24.22 range, 69
  frames over 22 ms); old arrival min 55.2, gate old min 55.1/new min
  55.0; 75 fps aim 0/6 in all four sets.
- Draws/prims: arrival 978/1,147,327 → 980/1,149,111 (+2/+1,784); gate
  858/1,024,971 → 860/1,026,755 except one new pair 859/1,026,467 (one
  288-prim object culled). Authored ledger: gate 1,440 + 16×344 = 6,944
  tris, +2 draws — correct.

**Own paired 6+6 (clean `b5ccbed` extract vs `47a3467` code, warm Low
1080p 150 frames per sample, same probe/analyzer, one discarded warm-up
per tree, interleaved old-1..new-6; logs
`godot/build/qa/371-audit/cycle-own/*.log`; analysis
`/tmp/371/logs/cycle-own-analysis.txt`):**

| Stand | Tree | fps mean (range) | ms mean (range) | p95 range ms | max max ms | draws / prims |
| --- | --- | --- | --- | --- | --- | --- |
| arrival | old | 65.90 (64.8–66.4) | 15.175 (15.06–15.42) | 17.18–17.73 | 28.32 | 977 / 1,146,927 |
| arrival | new | 64.78 (58.6–66.4) | 15.467 (15.07–17.06) | 17.18–19.08 | 28.12 | 979 / 1,148,711 (one 980 / 1,149,111) |
| gate | old | 68.67 (68.1–69.1) | 14.567 (14.48–14.69) | 16.52–17.19 | 28.32 | 856 / 1,024,283 |
| gate | new | 68.10 (66.8–68.7) | 14.680 (14.56–14.96) | 16.66–17.46 | 28.69 | 858 / 1,026,067 |

| Stand | Blocks (ms) | Mean | SD | 95% CI (t₅) | 80% floor | New slower |
| --- | --- | ---: | ---: | --- | ---: | ---: |
| arrival | +0.110, −0.040, −0.240, +0.030, +2.000, −0.110 | **+0.292** | 0.845 | [−0.596, +1.179] | 1.205 | 3/6 |
| gate | +0.090, +0.440, +0.100, +0.080, −0.050, +0.020 | **+0.113** | 0.170 | [−0.065, +0.291] | 0.242 | 5/6 |

Own deltas: arrival +2 draws / +1,784 prims in 5/6 samples; one new
arrival outlier (pair 5, 58.6 fps / 17.06 ms) read 980 / 1,149,111
(+3 / +2,184) and supplied the +2.000 ms pair. Gate +2 / +1,784 in all 6.
Own baseline counts are 1 draw / 400 prims (arrival) and 2 draws /
688 prims (gate) below the chat's baseline in both trees (the offset
cancels in the paired deltas, +2/+1,784 is unchanged). Own 45 fps floor
held all 12 runs (lowest 58.6 fps, new arrival pair 5); 75 fps aim 0/6 in
all four own sets (best 69.1 fps old gate).

**Is +0.827 ms arrival a real cost?** No, not shown. In the chat logs CI
includes zero, the 80% floor (1.577) is not cleared, and one outlier pair
(+2.950 ms) inflates the mean (the other five average +0.402 ms). In the
own paired run the arrival mean is +0.292 ms, also one outlier (+2.000 ms)
driven; the other five pairs average **−0.050 ms**, and the gate is
+0.113 ms with CI [−0.065, +0.291] below its floor 0.242. The renderer
ledger +2 draws / +1,784 prims (+6,944 authored tris) is real and
consistent with at most a small sub-millisecond cost, but no session
resolved it above noise. The 370 record's own "not shown to be a real
cost" wording is correct; own repeat did not reproduce +0.827 ms.

## 6. Checks, probes, analyzer

- `godot/tools/qa/qa_370_meadow_check.gd`: own windowed 1280×720 run
  **66 checks / 0 errors** (12 s; `/tmp/371/logs/check-new.log`). It uses
  the real `MeadowWorld.PATHS` polylines via `_path_dist` (segment
  distance, not straight point-to-point), real gate mesh vertices and
  triangle occlusion, real `CollisionShape3D` AABBs, real mesh daisies and
  a real injected-W walk. Thresholds are honest and stated: path
  `PATH_CLEAR=1.25 m`, walking band y < 3 m, overhead ≥ 4.0 m (measured
  4.370), pad `PAD_RADIUS=0.66 m` plus bed 1.6 m, pickup
  `PICKUP_R=0.45 m`, 230 collider boxes, 66 sight targets. Weaknesses
  found: it never verifies the RNG seed (own probe does); its walk check
  label "stays on the bent main walk" only asserts x ∈ (−0.5, 2.6) and
  the walk actually leaves the path by up to 3.042 m; the printed
  `end_ground_gap` explanation is a self-hit on Explorer. No threshold
  was weakened to pass; the 66/0 result holds.
- `qa_370_meadow_views.gd`: own run 16/0 both trees, 19 s each.
  `qa_370_dump.gd`: 2/0 both, 30/31 s. `qa_370_meadow_cycle.gd`: own 6+6
  plus 2 warm-up runs, each 6 checks / 0 failures (23–26 s), all 12 paired
  samples valid; `_complete()` at line 139.
  `370/analyze_pairs.cjs`: read-only analyzer, no probe.
- All 370/371 probes call `_complete()` on the last line (`qa_370_meadow_check.gd:665`,
  `qa_370_meadow_views.gd:85`, `qa_370_meadow_cycle.gd:139`,
  `qa_370_dump.gd:249`, `qa_371_frame.gd:959`). `qa_371_frame.gd` own run:
  2 checks / 0 failures, 12 s. `grep -n "370\|371"` in
  `godot/tools/qa/run_suite.sh` returned no match (exit 1); no probe or
  analyzer was added to the suite.

## 7. Clean-tree suite

Command on the committed clean tree at `482b455` (`git status --short`
empty):

```
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/371-audit/suite-clean
```

Suite run 2026-12-17 03:03:04 UTC (`godot/build/qa/371-audit/suite-clean/suite-summary.txt`):

```
suite run 2026-12-17 03:03:04 UTC
commit=c292ac4f0e382af363fbbff16d14b006a9f797c6
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Recount: **76 `.log` files, 3,461 `^PASS` lines, 0 `^FAIL` lines, 0 failing
logs, exit 0, `tree=clean`, SUITE PASSED.** Key logs: `version_stamp` 9/0,
`art_style` 44/0, `game_feel` 43/0, `reachability` 128/0, `third_person`
53/0, `bridge_cross` 8/0, `ground_sites` 50/0. No 371 probe is in the
suite. The suite started on clean `482b455`; docs-only commit `c292ac4`
(370 record + credits wording, no code or probe) was made while it ran, so
the summary records `c292ac4` with `tree=clean`;
`git diff --name-only 482b455..c292ac4` is those two docs files only. A
final docs-only commit on top of `c292ac4` adds this audit record and the
`MISSION_STATE.md`/`HANDOFF.md` checkpoints; no code or probe changed
after `482b455`.

## 8. Corrections made to the 370 record and credits

In `docs/qa/370-meadow-look.md`:

1. Look verdict row and still bullets: east description corrected (only a
   gold crest tip above the canopy; right pillar/banner/beam end do not
   read); west description corrected (gate clearly visible centre-right
   behind pond/market; earlier stone-circle/pad/wooden-prop text was
   wrong); removed the claim the gate reads from east. Added the 371
   repeat note for west counts and render-metric drift.
2. Real-input walk: "stays on the bent main walk" replaced with the
   measured 3.042 m max offset / frame counts and the fact it still passes
   through the open centre with no pillar or solid-collider contact; the
   check's x-only assertion is named.
3. End ground gap: "hits a prop" replaced with the Explorer capsule
   self-hit (ray y 0.840) and terrain gap +0.022 m excluding Explorer.
4. Occlusion wording: table/prose now say 0 of 2 finds and 0 of 2 forward
   way points (z14, z11), matching the 66-target list (the old enumeration
   summed to 64); broader 538-point sample and partial background
   silhouettes noted.
5. Daisy height precision: top 1.255 m above origin, mesh y −0.011..1.255
   (1.266 m full extent); opening moss footprint (−2.091/3.105) vs pillar
   faces; collider/pickup gap bob note.
6. Added `## 8. 371 audit` pointer section.

In `godot/ASSET_CREDITS.md`: "arched pale beam" → straight pale stone
beam (lintel); daisy bounds clarified; note that the builder docstring
still says "arched" while the geometry is a straight box and the builder
was not edited (SHA-256 unchanged). `docs/licence-audit.md` row was
already accurate and complete; no edit needed. Builder docstring line 13
"arched" remains a minor wording defect in source (changing it would
change the credited builder hash).

## 9. Not proven / not done

- No child/human playtest; no audio listening; only stills and metrics.
- +0.827 ms arrival is not proven a real cost (CI includes zero, below
  80% floor, driven by one +2.95 ms outlier); own paired 6+6 found +0.292
  ms arrival (also one outlier; other five −0.050 ms) and +0.113 ms gate
  (CI [−0.065, +0.291]); 75 fps aim is unmet in both sessions.
- The host's 02:37 UTC Cove vsync diagnostic was capped at 60.57 fps while
  the 03:04–03:09 hub paired samples were uncapped 58.6–69.1 fps; the cause
  of that difference was not investigated.
- Byte-identical rebuild proven only on this host/Blender; no cross-host
  claim; no cold-cache run; no CI; no export or seal; version stays
  `godot-alpha.11.67`.
- West absolute draw/prim counts differ between chat and own runs (same
  still), while +2 draws/+1,784 prims holds; no cause was assigned.
