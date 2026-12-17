# 373 — Independent audit of the 372 Market zone look pass

Date: 17 December 2026
Branch: `godot-development`
Start HEAD = origin: `e9c8736` (clean), version `godot-alpha.11.67`.
Audited: `docs/qa/372-market-look.md` and the changes in `70496a9..e9c8736`
(`5e7adf9` art/probes/record, `e9c8736` docs/suite).
Own probe: `godot/tools/qa/qa_373_frame.gd` (non-suite, calls `_complete()`,
committed `96a6f32` with the 372 record corrections committed first so the
suite ran on a clean tree). Own old tree: clean extract of `70496a9`
(`git archive 70496a9 godot`) in `/tmp/373/old/godot`, `--headless --import`
exit 0, with the three 372 windowed probes copied in. Own rebuilds:
`/tmp/373/rebuild1`, `/tmp/373/rebuild2` (builder copied under
`tools/blender/`). No art, runtime, collider, pickup, find, pin, ceiling,
export, seal or version was changed by this audit.

## Verdicts

| Item | Verdict |
| --- | --- |
| 1. Spire asset, builder, rebuild, placement, ground | **PASS WITH NOTE** — spire GLB 177,844 B, SHA-256 `947afdde81f96d9a27185cd1035743d36d20eaeecf2b719b08eaa8d0bd1f3c59`, 2,068 tris, 4,102 verts/colours, 1 surface, local bounds x −1.3313..1.3313, y −0.1400..9.2550, z −1.3423..1.3423 (2.6625 × 9.3950 × 2.6845 m); node `(5.0500, −0.5010, 0.2500)`, scale 1, yaw 0; world AABB 3.7188..6.3813, −0.6410..8.7540, −1.0923..1.5923; builder 17,365 B SHA-256 `6c6b46b61e1cbe2fc7861e85df2ec316463f764444e1ef33eda4de2a55beb7c2`; base gap via `height_at` −0.1789..−0.1031 m (mean −0.1387) over 24 bottom verts, via terrain ray −0.1788..−0.1035 m (all 24 hit `GroundCollision`); origin gap 0.0000. **Own rebuilds:** two clean-temp runs on this host produced jar `2fc251ad…bdaf` byte for byte both times; the spire was **not** byte-identical between the two runs: rebuild 1 gave `738812310f68d9bc7d4fe1ecf73b3128f96130a6e64d06dbf11b07a2ad6c1b6c` (177,844 B; differs from shipped only in triangle index order — 88 differing bytes, first index diff at element 2484; 4,102 verts and colours identical, 1,254 unique vertices, 2,068-triangle multiset identical, same bounds; run 2 gave the shipped `947afdde…3c59` byte for byte). So 372's "not byte-identical run to run, differs in bytes/index order" is reproduced; its particular `0dff17ba…` hash was a random outcome (own draw was `73881231…`), and one own rebuild happened to reproduce the committed bytes. |
| 2. Spire clearances (paths, lane, colliders, pickups, finds, pads, hub, stalls, way) | **PASS WITH CORRECTION** — real `PATHS` walking band (local y < 3, n 624) min **1.9703 m** (`line5[0]` at 5.439,−0.641,0.639), 0 under 1.25; pillar/shaft band (axis r ≤ 0.62, y ≤ 4.85, n 893) min **1.9703 m**; overhead lowest within 1.25 m of a PATH **4.130 m** above base; all-vertex min 0.7033 m is overhead. Bowed lane (runtime 10-point polyline): walking min **1.6701 m** (`lane[0-1]`), pillar min 1.6701, overhead 4.130, 0 under 1.25. Colliders: **231** `CollisionShape3D` in the game (126 Box, 68 Cylinder, 35 Sphere, 1 Capsule Explorer, 1 Concave terrain), **230** scanned (terrain excluded); **0 spire vertices inside**, nearest **1.3028 m** (`StallCollider`); Curio 4.3485, FunPickup 7.0011–7.0082 (varies with pickup bob). Clearances: nearest pickup **orb centre (base) 7.794 m** (pickup2 — one of the 8 elevated pickups, base 1.598 m above ground); the record's **7.661 m is base + 0.45 m**; base + 0.88 m is 7.517 m; low-band horizontal 7.967 m. Pad disc clear **11.784 m** (pad0 centre 12.444, 0.66 radius), pad bed 10.844. Find: **13.993 m** is all-vertex horizontal to MarketFoundDrop; low-band horizontal **15.233 m**; 3D to find + 0.5 m **15.004 m**. Stone circle 26.206, dark lantern 16.446, bell 5.406, stall0 centre 2.658, focal 10.277, MoonMarket 10.888, Sun Gate 14.135, Star Tree 5.747, nearest portal 29.237. **Correction:** the record's "pickup 3D 7.661 m" and its low-band grouping of "find 13.993 m" do not match the formulas the check uses (base + 0.45 m point; all-vertex horizontal). All gaps stay very large. |
| 3. Spice jars family, seed, spots, clearances | **PASS** — GLB 41,904 B, SHA-256 `2fc251adfd8a8971103948c41769e8f11d0f2fe58e0941543ef9108d2459bdaf`, 520 tris, 936 verts/colours, 1 surface, y −0.0200..1.1187 (1.1387 m full extent; 1.119 m above origin), footprint radius 0.3944, collar radius 0.36. `MarketSpiceJars`: 16 instances, `use_colors` false, vertex-colour material shared with the spire, shadow off. 16/16 fixed spots/scales; seed `0x3721` yaw-first reproduces **16/16** (error 0.000000); reverse order **0/16** (error 1.2707); the check probe's `rng_good` draws `randf()*TAU` then `randf_range(0.92,1.08)`, matching runtime `_build_market_read_372()` (yaw then Y scale). Ground origin `height_at − 0.02` max error **0.00000**; base bottom gap −0.0332..−0.0320. Clearances: real PATHS edge **1.775 m** (i4), 0 under 1.25; bowed lane edge 3.390 m (i0); pad bed 1.614 m (i13); pickup 1.351 m (i28); find 1.898 m (i1); collider footprint 0.254 m (i11), **0 hits, 0 vertices inside** any collider box; hub 3.552 m (bell); stall centre 2.716. Minor source note only: the runtime comment says "Scale 0.58-0.66" while the fixed spots are 0.60–0.66 (record and credits have the right range). |
| 4. Arrival framing, occlusion, existing market pieces | **PASS** — own PATH5 arrival camera `(18.310, 0.799, −7.654)` (child `(15.000, −0.940, −4.667)`), 1280×720: **4,102/4,102** spire vertices in frustum; screen rect x 612.3..726.6, y 48.2..344.7 (8.9% × 41.2%). 77 targets (40 pickups, 3 pads, 6 portals, 2 finds, dark lantern, stone circle, bell, 4 stalls, focal canopy, MoonMarket, Sun Gate, Star Tree trunk, 10 lane points, 5 hub way points): **0 blocked** from the PATH5 arrival camera. Broader 405-point sample of existing mesh AABBs (9 pieces × 45 points): only partial background silhouette hits — MarketRead346 2/45, VillageStall0 1/45, Star Tree 2/45; 0 on stalls 1–3, MarketBell, MoonMarket, Sun Gate, MarketFocal334. Hub arrival `(0, 30)` camera `(0.718, 1.574, 34.322)`: 77 targets, **0 blocked**; spire is in frustum 4,102/4,102 at x 698.1..743.8, y 128.0..269.4 (that stand is not one of the six stills; visibility against the Sun Gate there was not rendered). |
| 5. New nodes, scope, dump, other zones, pins | **PASS** — own windowed old/new dump (2/0 each, 30/31 s): world children **490 → 492**, only added lines `MarketLanternSpire|Node3D|1` and `MarketSpiceJars|MultiMeshInstance3D|0`; all 490 existing children identical. MultiMeshes **11 → 12**, only added `MarketSpiceJars` (`inst=16`, origin hash `9a736a579ffe8a53`, full `2142e64a2917abf3`); all 11 existing MultiMeshes identical full hashes, including `MarketHangingLanterns` (17), `MarketHangingFruit` (16), `MarketHangingStrips` (54), `MarketPennants` (6) frozen at t=0. Colliders **231 on both trees** (the user's "231→232?" question: **no** — 231 both; 230 non-terrain boxes scanned in the check, 231 includes the concave terrain shape; 372's own dump logs had one differing 0.002 m idle-bob line at xz (−1.455,25.626) vs (−1.457,25.626) on an auto-named pickup box, own dump had all 231 identical with hash `668d530b0700f437` on both sides). Areas 0 both. Pickups 40 `fa5dd4af3021c94e`; pads 3, pots 3, puffs 2, portals 6, named finds 4 `94184cbe9ffe8a53`, story `bfbc5745f1bbcd88` (`landmark=<null>`), all seven zone definition hashes identical. All six other zones identical: cove 41 / falls 53 / grove 39 / hollow 26 / peaks 33 / words 39 with identical rng, child, layer and pickup hashes. Runtime diff is **+98 lines, 0 deletions** in `meadow_world.gd` (one call at the end of `_ready()` plus `_build_market_read_372()`); no existing line moved/edited. Both new nodes: 0 colliders, 0 Area3D, 0 ZapTargets, 0 lights, 0 scripts, 1 geometry each, shadow off. Shared material: albedo white, vertex colour as albedo, roughness 0.880, metallic_specular 0.100, rim 0.10/0.40. Protected files untouched: `godot/tests/art_style_smoke.gd`, `godot/world/render_style.gd`, `godot/tools/qa/run_suite.sh`, `godot/VERSION` (`godot-alpha.11.67`); `MISSION_STATE.md` diff is only the 372 checkpoint block. |
| 6. Real W walk and pinch attribution | **PASS WITH CORRECTION** — own independent steering walk reproduces start `(6.97, −0.56, 1.37)`, end `(7.10, −0.84, 10.56)`, **93 frames**, reached, worst lane offset **0.633 m** (sample 56 at 8.45, 6.73), 0 centre-inside box hits, 0 pickup triggers, spire axis min 2.217, low spire geometry 1.692, end ground gap 0.022. Own engine capsule query (capsule r 0.33, h 1.5, mask 1, Explorer excluded): **0/93 frames overlap a solid collider**; nearest exact capsule gap **0.046 m** at sample 7 `(7.44, 1.82)` (PropCollider). **Attribution checked:** the bowed lane centreline is blocked for a 0.33 m capsule by existing solid colliders at **32 of 111** sampled lane points (0.1 m spacing): `PropCollider` boxes on `lane[0-1]` 6 and `lane[1-2]` 6 (the box at `(7.55, 2.35)` is `[6.96..7.64, 2.16..2.84]`, a prop box — stall0's nearest collider is 0.78 m away); blue pavilion `StallCollider` on `lane[4-5]` 11, `lane[5-6]` 13, `lane[6-7]` 3 (post `[8.91..9.16, 6.56..6.81]` and counter `[8.87..11.73, 6.12..9.08]`); exact capsule gap is also negative on `lane[6-7]` 1 and `lane[7-8]` 4 against an existing unnamed static box. Of the **30 frames > 0.35 m** off the lane, **21** have a blocked lane centre at the nearest lane point and **9** do not (worst free-centre offset **0.479 m** at s63 `(8.31, 7.51)`); the worst 0.633 m frame is the steering line at waypoint `(8.38, 6.85)`, which sits **0.70 m** off the lane, and the child touches no collider there (nearest collider 0.368 m). **Correction:** "0 solid collider box hits" is true for centre-inside and the capsule never touches, but "the worst 0.633 m offset is from that existing pinch" is imprecise: the pinch is real and pre-existing and the waypoints route around it, yet 9 of the 30 offset frames are on a free lane centre, so part of the offset is the steering itself. The spire adds nothing to it. |
| 7. Look (own old/new stills, prose, landmark) | **PASS WITH CORRECTION** — own windowed `qa_372_market_views.gd` on clean `70496a9` and new: 14 checks / 0 failures each, 17/18 s, 1152×648. Own table below: every stand **+2 draws**; own prims **+2,588 at all six** (the 372 logs gave +2,576..+2,612; its gate line 921,410→923,986 is +2,576, arrival +2,612, others +2,588, so the record's "+2,588..+2,612" omitted its own +2,576). All 12 own stills and the 372 logged stills opened. **What reads:** arrival — full spire (shaft, diamond medallions, four-post lantern house with warm gold lantern, teal/cream/teal roof, gold star with rays) clear right of the market against the sky, Star Tree/Sun Gate/market left, jars in the near grass; gate — only the pale base/shaft edge at the bottom-right frame corner, lane/stalls/pavilion ahead, jars on the left; mid — lantern house, teal roof and star plus upper shaft read above the stalls at upper centre (blue pavilion fills the foreground), jars across the right grass; east — clearest full side view, lantern house/gold lantern/roof/star above the stalls centre background, jars scattered foreground; **west — the spire is visible: pale shaft with teal/gold diamond medallions, four teal banners with gold hems and cream dots and the teal roof underside read above the stall roofs at upper centre-left, clipped by the frame top; jars are visible beside the stalls on both sides**; **hub — the same upper shaft/diamond/banners/roof underside show at the top edge/upper-left, clipped; jars visible beside the stalls**. **Corrections:** the record's west and hub prose ("spire not visible; jars not visible") is false; its own logged stills show the spire and jars there (confirmed in crops of both its still and the own repeat). The earlier "from gate, mid, west, hub only edge/top" wording is also wrong for west/hub. **Judgement:** arrival (PATH5 approach), east and mid read the Market Lantern Spire as the Market's vertical landmark; the upper shaft/banners even read from west and hub; gate is edge-only because the child stands at the base. This is enough for the landmark; no art fix recommended. |
| 8. Cost (host state, chat reanalysis, own paired 6+6) | **PASS WITH NOTE** — own `qa_361_vsync_diag` at 05:03 UTC, 1920×1080, 180 frames per state: **uncapped** in every state — default **119.28 fps** (8.383 ms), vsync-off windowed 134.13, reassert 134.22, borderless 128.39, exclusive 127.58, 1280×720 190.04, vsync-on 119.55, off again 129.18; focus true, refresh 120, host CPU 4–25% (3/0, 49 s). So the 60.5 Hz cap state that 372's 03:52 diagnostic showed was **not** present in this session; the record's earlier cap observation is not reproduced now. Chat logs reanalyzed with `bun godot/tools/qa/372/analyze_pairs.cjs` reproduce every 372 number exactly: arrival 16.560→16.332 ms (60.80→61.23 fps), −0.228, SD 1.482, CI [−1.783,+1.326], floor 2.111, 2/6; mid 19.273→19.008 ms (52.02→52.60 fps), −0.265, SD 1.129, CI [−1.450,+0.920], floor 1.609, 3/6; 0 retries, 12/12 valid, focused true, cache old 2,146 / new 17,932, shader 279 both, CPU 5–39%; 45 floor held all 24 (min 48.5 old mid); 75 aim 0/6 in all four sets; draws/prims 911→913 / 1,121,722→1,124,310 and 462→464 / 717,564→720,152 (+2 / +2,588; one old mid 461/717,180 and 717,580). **Own paired 6+6** (05:04–05:09 UTC, 12/12 valid uncapped, 0 retries; full block): arrival old 13.030 ms (76.88 fps, 70.6–80.4) → new 13.033 (76.72, 74.6–77.7), **+0.003 ms**, SD 0.419, CI [−0.436,+0.443], floor 0.597, 3/6; blocks +0.490, 0.000, −0.040, +0.120, +0.210, −0.760 (pair 6 is a negative outlier: old arrival 70.6 fps/14.16 ms; other five average +0.156 ms). Mid old 15.753 (63.50, 62.4–65.9) → new 15.943 (62.73, 61.8–63.6), **+0.190 ms**, SD 0.347, CI [−0.174,+0.554], floor 0.494, 5/6; blocks +0.860, +0.100, −0.140, +0.010, +0.150, +0.160 (pair 1 outlier: old 65.9 fps; other five average +0.056 ms). Own cache old imported 2,134 / new 17,932, shader 279 both, CPU 0–34%; draws +2 and prims +2,588 at both stands; own 45 floor held all 24 (min 61.8 fps); 75 aim arrival 5/6 old and 5/6 new, mid 0/6 both. **Cost verdict:** not proven real. 372's two means are slightly negative with wide CIs that include zero; own means are +0.003 ms and +0.190 ms, both below their 80% floors with CIs including zero and dominated by single outlier pairs. The ledger +2 draws / +2,588 prims (+10,388 authored tris) is real; no session resolved a slowdown above noise. |
| 9. Checks, probes, analyzer | **PASS WITH CORRECTION** — own run of `qa_372_market_check.gd` windowed: **96 checks / 0 failures** (13 s); own probe 9/0 (16 s); views 14/0; dump 2/0; cycle 6/0 per run. It measures real `MeadowWorld.PATHS` polylines, real mesh triangles, 230 collider boxes, 77 targets, tests the seed (`0x3721` 16/16, reverse 0/16) and walks with injected input against the real lane polyline. Weaknesses found: pickup "3D" adds an arbitrary +0.45 m to the pickup base (orb centre); find uses all-vertex horizontal while reported in the low-band group; the walk's "0 solid collider box hits" tests only centre-inside shrunk boxes (true, and capsule also never touches, but prose overstates the 0.633 m attribution); views prose misreads west/hub stills. All 372 and 373 probes call `_complete()` on their last line; `grep -n "372\|373\|371" godot/tools/qa/run_suite.sh` has no match (exit 1); analyzer is read-only. |
| 10. Clean-tree suite | **PASS** — own suite on committed clean `96a6f32`: `suite run 2026-12-17 05:33:42 UTC`, `commit=96a6f32ddd090b3af06aee701f8e645496e8994a`, `tree=clean`, **entries=76, pass-lines=3,461, fail-lines=0, exit=0, SUITE PASSED**; own recount of the 76 logs: 3,461 `^PASS`, 0 `^FAIL`, runner 76 `ok` lines, 0 fail; `version_stamp` 9/0 at `godot-alpha.11.67`. |
| 11. Credits and licence | **PASS** — both GLB rows in `godot/ASSET_CREDITS.md` carry source (`tools/blender/build_market_lantern.py`), Blender 4.5.3, author Starlight Hollow project (kidseib2), MIT licence with link, edits/description, size, tris, SHA-256 and builder SHA-256; measured bounds 2.663 × 9.395 × 2.685 m, node position, mesh y −0.020..1.119, foot 0.394, runtime details and the rebuild note all match the audited measurements. `docs/licence-audit.md` row is accurate and complete. Builder docstring describes the real mesh and correctly says no arch or opening is built. Minor non-record notes, left untouched to keep the credited builder hash and runtime files unchanged: builder comment says base "bottom sunk 0.12 m" while the base spans −0.14 m; builder docstring says "about 2.69 m wide at the eave beads" while measured width is 2.663 m (2.685 m deep); runtime comment says scale "0.58-0.66" while spots are 0.60–0.66. |

## 1. Assets, builder, rebuild, placement, ground

Own `sha256sum`/sizes on the current tree match 372:

- `godot/assets/models/market-lantern-spire.glb`: 177,844 B, SHA-256
  `947afdde81f96d9a27185cd1035743d36d20eaeecf2b719b08eaa8d0bd1f3c59`;
  loaded mesh: 1 surface, 4,102 vertices, 4,102 colour entries, 2,068
  triangles; material `MarketLanternSpireVertex`; local bounds
  `(-1.3313, -0.1400, -1.3423)..(1.3313, 9.2550, 1.3423)` (2.6625 × 9.3950 ×
  2.6845 m). World AABB `(3.7188, -0.6410, -1.0923)..(6.3813, 8.7540, 1.5923)`.
- `godot/assets/models/market-spice-jar.glb`: 41,904 B, SHA-256
  `2fc251adfd8a8971103948c41769e8f11d0f2fe58e0941543ef9108d2459bdaf`;
  1 surface, 936 verts/colours, 520 tris, y −0.0200..1.1187, footprint radius
  0.3944, collar 0.36.
- `tools/blender/build_market_lantern.py`: 17,365 B, SHA-256
  `6c6b46b61e1cbe2fc7861e85df2ec316463f764444e1ef33eda4de2a55beb7c2`.
- **Own rebuilds** (Blender 4.5.3, builder copied into clean temp directories
  `/tmp/373/rebuild1` and `/tmp/373/rebuild2`):
  - Jar: `2fc251ad…bdaf` in both runs, byte-identical to shipped.
  - Spire run 1: `738812310f68d9bc7d4fe1ecf73b3128f96130a6e64d06dbf11b07a2ad6c1b6c`;
    run 2: `947afdde…3c59` (shipped). Both 177,844 B, 2,068 tris. Own GLB
    parse: run 1 vs shipped has identical positions and colours, identical
    vertex multiset, identical triangle multiset, same bounds, and
    `index_equal=false` with 88 differing bytes and first index difference at
    element 2484. So the spire is non-deterministic run to run in triangle
    index order only; it can reproduce the shipped bytes (run 2 did). This
    confirms 372's no-byte-identity claim and refines it: the committed file
    is one reproducible outcome, not a unique artifact; 372's `0dff17ba…`
    was not reproduced as a specific hash.
- **Runtime node:** `MarketLanternSpire` Node3D, 1 child mesh, position
  `(5.0500, -0.5010, 0.2500)`, expected `height_at(5.05, 0.25) = -0.5010`,
  scale 1, yaw 0.0000, `cast_shadow=OFF`; `MarketSpiceJars` MultiMeshInstance3D
  shares the same `StandardMaterial3D` (albedo white, vertex colour as albedo,
  roughness 0.880, metallic_specular 0.100, rim enabled 0.10/0.40), shadow
  off. Both: 0 colliders, 0 Area3D, 0 ZapTarget, 0 lights, 0 scripts, 1
  geometry node.
- **Ground contact:** 24 base-bottom vertices at local y −0.140;
  `height_at` gap −0.1789..−0.1031 m (mean −0.1387); direct terrain ray gap
  −0.1788..−0.1035 m, all 24 rays hit `@Node3D@78/GroundCollision`; origin
  gap 0.0000. The base sinks into the slope; it does not float.

## 2. Clearances and hub pieces (own measurements)

- Real `MeadowWorld.PATHS` (8 polylines, segment distance): all-vertex min
  0.7033 m (`line5[0]`, overhead); walking band (local y < 3, n 624) min
  1.9703 m at `(5.439, -0.641, 0.639)`, 0 under 1.25; pillar/shaft band
  (axis r ≤ 0.62, y ≤ 4.85, n 893) min 1.9703 m, 0 under 1.25; lowest
  geometry within 1.25 m of a PATH is local y 4.130 m (world y 3.629) at
  `(6.120, 3.629, 1.085)`.
- Bowed worked-earth lane (runtime 10-point polyline, same points as the
  probe): all-vertex 0.5810 m (overhead); walking 1.6701 m at
  `(5.439, -0.641, 0.639)`; pillar 1.6701 m; overhead 4.130 m; 0 under 1.25.
- Colliders: 231 shapes total (126 Box, 68 Cylinder, 35 Sphere, 1 Capsule =
  Explorer, 1 Concave = terrain); 230 scanned (all non-terrain, including the
  Explorer capsule and 40 pickup boxes on layer 2); 0 spire vertices inside
  any box; nearest 1.3028 m (`StallCollider`); Curio 4.3485; FunPickup key
  7.0011–7.0082 (moves with the pickup bob).
- Hub pieces: 40 pickups (8 elevated, 1 crouch-only), 3 pads, 3 pots, 2 puffs,
  2 named finds (`MeadowFoundStone`, `MarketFoundDrop`), 6 portals, 4 stalls.
  Spire nearest pickup: pickup2 is elevated (base 1.598 m above ground); orb
  centre (base) 7.794 m, base + 0.45 m 7.661 m (the check's probe point),
  base + 0.88 m 7.517 m, low-band horizontal 7.967 m. Pad disc 11.784 m beyond
  0.66 m radius (pad0 centre 12.444), pad bed 10.844 m. Find: all-vertex
  horizontal 13.993 m, low-band horizontal 15.233 m, 3D to find + 0.5 m
  15.004 m. Stone circle 26.206, dark lantern 16.446, bell 5.406, stall0
  centre 2.658, portal 29.237, focal 10.277, MoonMarket 10.888, Sun Gate
  14.135, Star Tree 5.747.
- Jars: 16 fixed spots and scales match 16/16; seed 0x3721 draws yaw then Y
  scale and reproduces all 16 transforms with error 0.000000; reverse order
  0/16 (1.2707). Ground error 0.00000, bottom gap −0.0332..−0.0320. Path edge
  1.775 (i4, 0 under 1.25); lane edge 3.390 (i0); pad bed 1.614 (i13); pickup
  1.351 (i28); find 1.898 (i1); collider 0.254 (i11), 0 hits, 0 vertices
  inside; hub 3.552 (bell); stall 2.716.

## 3. Framing, occlusion and scope

- PATH5 arrival camera at `(18.310, 0.799, -7.654)`, look
  `(5.6, height_at(5.6,1.0)+5.2, 1.0)` = `(5.6, 4.70, 1.0)`: 4,102/4,102
  spire vertices in frustum, screen rect x 612.3..726.6, y 48.2..344.7 of
  1280×720 (8.9% × 41.2%). 77 targets 0 blocked. Broader 405-point AABB sample
  blocked: MarketRead346 2/45, VillageStall0 1/45, star_tree_alpha8 2/45; 0
  for MarketFocal334, MarketBell, MoonMarket, MeadowSunGate, VillageStall1–3.
- Hub arrival `(0,30)` camera `(0.718, 1.574, 34.322)`: 77 targets 0 blocked;
  4,102/4,102 spire vertices in frustum, rect x 698.1..743.8, y 128.0..269.4
  (not one of the six look stills; occlusion by the Sun Gate there was not
  checked).
- Own windowed dump (old clean `70496a9` vs new): world children 490→492
  (only `MarketLanternSpire`, `MarketSpiceJars`), MultiMeshes 11→12 (only
  `MarketSpiceJars` inst 16), all 11 existing MultiMeshes full hashes
  identical (including the four sway ones under the probe's frozen t=0 pose),
  colliders 231 both (this run all 231 lines identical, hash
  `668d530b0700f437` both; 372's logged run had one 0.002 m xz difference on
  an auto-named pickup box at xz (−1.455,25.626) vs (−1.457,25.626)),
  areas 0 both, pickups 40 / pads 3 / pots 3 / puffs 2 / portals 6 / named
  finds 4 / story identical, seven zone definitions identical, six other
  zones identical hashes. Runtime diff +98 lines 0 deletions. Protected files
  (`art_style_smoke.gd`, `render_style.gd`, `run_suite.sh`, `VERSION`)
  untouched; `MISSION_STATE.md` only the 372 checkpoint.

## 4. Walk and pinch (own run)

- Steering walk with injected W: start `(6.97,-0.56,1.37)`, end
  `(7.10,-0.84,10.56)`, 93 frames, reached, worst lane offset 0.633 m at
  sample 56 `(8.45,6.73)`, 0 pickup triggers, spire axis min 2.217, low
  geometry min 1.692, end ground gap 0.022.
- Engine capsule query (r 0.33, h 1.5, mask 1, Explorer excluded) over all
  93 samples: **0 overlaps**; nearest exact capsule gap **0.046 m** at sample
  7 `(7.44,1.82)` (PropCollider). The 372 check's 0 centre-inside-box hits is
  true but weaker than a capsule test.
- Lane-centre pinch (111 samples every ~0.1 m along the lane, engine capsule
  query at `height_at`): 32 blocked by existing non-terrain colliders —
  `PropCollider` on lane[0-1] 6 and lane[1-2] 6; blue pavilion `StallCollider`
  on lane[4-5] 11, lane[5-6] 13, lane[6-7] 3. Exact capsule gap (signed
  distance to OBBs) is negative on 38 samples, adding lane[6-7] 1 and
  lane[7-8] 4 against an existing unnamed static box, and missing some AABB
  false positives. Near `(7.55,2.35)`: the blocking box is `PropCollider`
  `[6.96..7.64, 2.16..2.84]` (y −0.60..−0.23); stall0 colliders start 0.50 m
  / 0.78 m away. Near `(9.03,6.68)`: `StallCollider` post
  `[8.91..9.16, 6.56..6.81]` and counter box `[8.87..11.73, 6.12..9.08]`.
- Offset attribution: 30/93 frames > 0.35 m off the lane; 21 of those at
  lane points whose centre is blocked for the capsule, 9 at free centres
  (worst 0.479 m at s63 `(8.31,7.51)`, nearest lane point (8.76,7.69) free by
  0.044 m). At the 0.633 m sample 56 the child touches nothing (nearest
  collider 0.368 m) and the steering waypoint `(8.38,6.85)` is 0.70 m off the
  lane. The spire adds no collider and is never approached closer than
  1.692 m (horizontal, 0–3 m geometry).

## 5. Look: own old/new stills

Own run of `qa_372_market_views.gd` (1152×648, 14/0 each, 17 s old / 18 s
new; logs `/tmp/373/logs/views-old.log`, `views-new.log`; stills
`godot/build/qa/373-audit/views-old|new`):

| Stand | Tree | mean | structure | colours | near | draws / prims |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| arrival | old | 0.468 | 0.077 | 102 | 0.249 | 911 / 1,116,186 |
| arrival | new | 0.470 | 0.079 | 108 | 0.249 | 913 / 1,118,774 |
| gate | old | 0.430 | 0.106 | 129 | 0.333 | 645 / 921,410 |
| gate | new | 0.443 | 0.113 | 136 | 0.338 | 647 / 923,998 |
| mid | old | 0.397 | 0.095 | 125 | 0.256 | 462 / 714,900 |
| mid | new | 0.396 | 0.100 | 131 | 0.261 | 464 / 717,488 |
| east | old | 0.462 | 0.103 | 115 | 0.312 | 754 / 1,067,382 |
| east | new | 0.460 | 0.110 | 124 | 0.316 | 756 / 1,069,970 |
| west | old | 0.472 | 0.105 | 112 | 0.363 | 311 / 654,862 |
| west | new | 0.472 | 0.106 | 119 | 0.363 | 313 / 657,450 |
| hub | old | 0.447 | 0.110 | 114 | 0.373 | 358 / 780,117 |
| hub | new | 0.447 | 0.111 | 117 | 0.373 | 360 / 782,705 |

Own vs the 372 table: new arrival 913/1,118,774, gate 647/923,998 (372
923,986, −12), mid 464/717,488, east 756/1,069,970, west 313/657,450, hub
360/782,705; old arrival 911/1,116,186 (372 1,116,162, +24), gate exact,
mid/east/west/hub exact. Every stand +2 draws; own prims +2,588 at all six;
the 372 logs' own deltas are +2,612 (arrival), +2,576 (gate), +2,588 (other
four), so the record's "+2,588..+2,612" should be "+2,576..+2,612" for its
logs. Own metric deltas vs 372's exact deltas drift by ≤0.002 structure,
≤3 colours, ≤0.004 mean, ≤0.005 near; direction (structure and colours rise
or stay flat) holds in both runs.

**Stills opened (all 12 own + crops of the 372 logged stills):**

- **arrival** — full spire reads clearly right of the market: pale shaft with
  medallions, teal four-post lantern house, warm gold lantern, teal/cream/teal
  roof, gold star with rays against the sky; Star Tree, Sun Gate, blue
  pavilion and stalls to its left; small teal/cream jars in the grass both
  sides of the path. Old still: no spire, no jars.
- **gate** — looking up the lane from `(7.55,2.35)`: lane, stalls, red roof,
  blue pavilion and bunting read ahead; the spire shows only as a sliver of
  pale base/shaft with slate band and teal diamond at the bottom-right frame
  edge. Jars read on the left. Not a whole-landmark view, as recorded.
- **mid** — looking back from `(9.05,6.6)`: blue pavilion roof fills the
  foreground; the spire's lantern house, teal roof, gold lantern, star and
  upper shaft read above the stalls at upper centre, partly against the Star
  Tree canopy; jars read in the right/front grass.
- **east** — clearest side view: stalls and pavilion left; the spire's gold
  lantern, teal roof, lantern house and star read above the stalls at centre
  background; jars scattered as small accents in the foreground grass.
- **west** — **correction**: Star Tree left, stalls/red roof centre-right;
  the spire's pale shaft with teal/gold diamond medallions, four teal banners
  with gold hems and cream dots, and the teal roof underside read above the
  stall roofs at upper centre-left, clipped by the top edge (lantern house
  and star above the frame). Jars read beside the stalls on both sides. The
  372 record said the spire and jars were not visible here; that is false,
  and the 372 logged still shows the same shaft/banners/jars.
- **hub** — **correction**: same upper shaft, diamond medallions, teal banners
  and teal roof underside at the top edge/upper-left, clipped; jars beside
  the stalls. The record's "not visible" is false, and the 372 logged still
  agrees.

The landmark does read as the Market's vertical landmark from the PATH5
arrival, east and mid, and its upper shaft/banners still read from west and
hub; gate is edge-only because the stand is at the base. No art fix is
recommended on visibility.

## 6. Cost: host, chat logs, own 6+6

- Own `qa_361_vsync_diag` 05:03 UTC (1920×1080, 180 frames/state, 3 checks /
  0 failures, 49 s; `/tmp/373/logs/vsync.log`): uncapped in all states —
  default 119.28 fps (8.383 ms), off windowed 134.13 (7.455), reassert 134.22,
  borderless 128.39, exclusive 127.58, 1280×720 190.04 (5.262), vsync-on
  119.55, off again 129.18; focus true, refresh 120, host CPU 4–25%. The
  60.5 Hz cap state in 372's 03:52 diagnostic was not present in this
  session; the cap is a host state, not a property of the build.
- Chat pair logs reanalyzed (`bun godot/tools/qa/372/analyze_pairs.cjs`,
  read-only): arrival 911/1,121,722 → 913/1,124,310 (+2/+2,588), 16.560 →
  16.332 ms, −0.228, SD 1.482, CI [−1.783,+1.326], floor 2.111, slower 2/6;
  mid 462/717,564 (one 461/717,180, one 717,580) → 464/720,152 (+2/+2,588),
  19.273 → 19.008 ms, −0.265, SD 1.129, CI [−1.450,+0.920], floor 1.609,
  slower 3/6; 12/12 valid, 0 retries, focused true, CPU 5–39%, cache
  2,146/17,932, shader 279; 45 floor held all 24 (min 48.5 old mid); 75 aim
  0/6 in all four sets. Every number in the 372 perf table reproduces.
- Own paired 6+6 (05:04–05:09 UTC, warm Low 1080p, 150 frames/sample,
  interleaved old-1..new-6; logs `/tmp/373/logs/cycle-old-*.log`,
  `cycle-new-*.log`, analysis `/tmp/373/logs/cycle-own-analysis.txt`):

| Stand | Tree | fps mean (range) | ms mean (range) | p95 range | max max | draws / prims |
| --- | --- | --- | --- | --- | --- | --- |
| arrival | old | 76.88 (70.6–80.4) | 13.030 (12.43–14.16) | 15.01–16.69 | 23.78 | 911 / 1,121,722 |
| arrival | new | 76.72 (74.6–77.7) | 13.033 (12.87–13.40) | 15.11–15.83 | 23.12 | 913 / 1,124,310 |
| mid | old | 63.50 (62.4–65.9) | 15.753 (15.17–16.02) | 17.14–17.90 | 30.17 | 462 / 717,564 (one 461/717,180) |
| mid | new | 62.73 (61.8–63.6) | 15.943 (15.73–16.18) | 17.60–18.01 | 29.96 | 464 / 720,152 |

Frames over 22 ms (of 900 per sample): arrival 11 old / 11 new; mid 13 old /
13 new; p95/max are similar on both sides at each stand.

| Stand | Blocks (ms) | Mean | SD | 95% CI (t5) | 80% floor | New slower |
| --- | --- | ---: | ---: | --- | ---: | ---: |
| arrival | +0.490, 0.000, −0.040, +0.120, +0.210, −0.760 | **+0.003** | 0.419 | [−0.436, +0.443] | 0.597 | 3/6 |
| mid | +0.860, +0.100, −0.140, +0.010, +0.150, +0.160 | **+0.190** | 0.347 | [−0.174, +0.554] | 0.494 | 5/6 |

- Own run: 12/12 valid, `capped=false`, `vsync=0`, `max_fps=0`, focused
  true, refresh 120, 0 retries; cache old imported 2,134 / new 17,932,
  shader 279 both; CPU 0–34%; 45 floor held all 24 (min 61.8 fps new mid);
  75 aim arrival 5/6 old and 5/6 new (session ran faster than 372's),
  mid 0/6 both. Pair outliers: arrival pair 6 old 70.6 fps/14.16 ms against
  ~77.5/12.9 siblings (other five blocks average +0.156 ms); mid pair 1 old
  65.9 fps against 62.4–63.6 (other five average +0.056 ms).
- **Is any cost proven real?** No. Both 372 means are small and negative with
  CIs including zero; own means are +0.003 ms and +0.190 ms, both far below
  their 80% floors with CIs including zero. The ledger (+2 draws, +2,588
  visible prims, +10,388 authored triangles) is real; the frame-time cost is
  below noise at this sample size in both sessions. 75 fps aim is met only on
  own arrival (5/6) and unmet on mid and in 372's session.

## 7. Checks, probes, protected files

- Own run of `qa_372_market_check.gd`: 96 checks / 0 failures, 13 s. Own
  probe `qa_373_frame.gd`: 9 checks / 0 failures, 16 s. Views 14/0 both
  trees. Dump 2/0 both. Cycle 6/0 per run. All are windowed and call
  `_complete()` (`qa_372_market_check.gd:956`, `qa_372_market_views.gd:85`,
  `qa_372_market_cycle.gd:141`, `qa_372_dump.gd:256`,
  `qa_373_frame.gd:1218`). No 372/373 probe is in `run_suite.sh` (grep no
  match, exit 1). Analyzer `372/analyze_pairs.cjs` is read-only.
- `git diff --stat 70496a9..e9c8736` for `godot/tests/art_style_smoke.gd`,
  `godot/world/render_style.gd`, `godot/tools/qa/run_suite.sh`,
  `godot/VERSION` is empty. `meadow_world.gd` is +98 / −0. The diff touches
  only the 19 files listed at HEAD `e9c8736` (art, imports, builder, runtime,
  four probes/uid, analyzer, record, credits, licence row, MISSION_STATE).

## 8. Clean-tree suite

Own suite (`powershell -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/373-audit/suite-clean`) on the
committed clean `96a6f32` (the probe and the 372 record corrections were
already committed; `git status --short` was empty before the run). Summary
`godot/build/qa/373-audit/suite-clean/suite-summary.txt`:

```
suite run 2026-12-17 05:33:42 UTC
commit=96a6f32ddd090b3af06aee701f8e645496e8994a
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Own recount: 76 `.log` files in `suite-clean/`, 3,461 lines starting `PASS`,
0 lines starting `FAIL`; runner log 76 `ok` lines, 0 `FAIL`; `version_stamp`
9/0 at `godot-alpha.11.67`; child exit 0. The final docs commit (this audit,
the 372 rebuild note, MISSION_STATE and HANDOFF checkpoints) is docs-only on
top of `96a6f32`.

## 9. Corrections made to the 372 record and credits

In `docs/qa/372-market-look.md`:

1. Pickup/find clearance labels: the 7.661 m point is pickup2's orb base +
   0.45 m (orb centre base 7.794 m; base + 0.88 m 7.517 m; pickup2 is
   elevated); 13.993 m is all-vertex horizontal for MarketFoundDrop (low-band
   horizontal 15.233 m; 3D to find + 0.5 m 15.004 m).
2. Views prose: prim gains are +2,576..+2,612 in the 372 logs (gate +2,576;
   arrival +2,612; other four +2,588); audit repeat read +2,588 at all six;
   metric deltas are session-specific with direction holding.
3. West and hub still prose corrected: the spire shaft/diamond
   medallions/banners/roof underside are visible above the stalls (clipped by
   the frame top) and jars are visible beside the stalls; the logged stills
   show both — the earlier "not visible" claims were wrong.
4. Walk note corrected: lane centre blocked at 32/111 sampled points by
   existing PropCollider and StallCollider boxes (naming the real box at
   `(7.55,2.35)` as a prop box, not stall0); child capsule 0/93 contacts,
   nearest gap 0.046 m; 0.633 m worst offset is the steering line at a 0.70 m
   waypoint; 21/30 offset frames have blocked lane centres, 9 are free (up to
   0.479 m).
5. Added `## 373 audit` pointer section.

`godot/ASSET_CREDITS.md` and `docs/licence-audit.md` rows were already
accurate (source, author, MIT, link, edits, size, tris, SHA-256, builder
SHA-256, measured bounds); no edit was needed. Builder docstring is accurate
and does not call the mesh arched. Minor source comments left untouched
(builder "sunk 0.12 m" vs actual −0.14 m, "about 2.69 m wide" vs 2.663 ×
2.685 m measured, runtime "Scale 0.58-0.66" vs 0.60–0.66) because editing the
builder or runtime would change credited hashes/files and this audit changes
no art or runtime.

## 10. Not proven / not done

- No child/human read test, no audio; only stills and numeric measurements.
- No art/runtime/collider/pickup/find/pin/ceiling/fog/exposure edit, no
  version bump (`godot-alpha.11.67`), no export, no seal.
- Spire rebuild is non-deterministic in triangle index order on this host
  (own runs `73881231…` and shipped `947afdde…`); no cross-host or cold-cache
  rebuild test; 372's exact `0dff17ba…` hash was not reproduced.
- Own vsync diagnostic was uncapped (119–190 fps), so the 60.5 Hz cap state
  seen by 371/372 was not re-observed; cause of the cap remains unknown.
- Own perf session ran faster (arrival ~76.8 fps, mid ~63.5 fps) than 372's
  (60.8 / 52.0 fps); both are uncapped and both show no cost above noise.
- From the hub main-path arrival (0,30) the spire is inside the camera
  frustum (x 698..744, y 128..269) but no still was rendered there and
  occlusion by the Sun Gate was not tested; visibility there is not confirmed.
- Hub scene cost/render checks remain 1280×720/1920×1080 windowed captures on
  this host, not controller/touch/child validation.
