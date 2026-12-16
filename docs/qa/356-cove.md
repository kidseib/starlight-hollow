# 356 — Cove zone pass: coast and harbour

Date: 16 December 2026  
Branch: `godot-development`  
Start HEAD: `f2750c8` (clean, origin equal), version `godot-alpha.11.67`.  
Commits: `52edb4e` (Cove coast and harbour models and sea shader), `e05d8b7`
(Cove placement in `island_runtime.gd`, four 356 probes, credits and licence
rows), `b9849ef` (record doc, changelog, handoff and mission state; full clean
suite ran on this commit), and one small record-update commit on top.  
No version bump, export or seal folder touched. No pickup, find, trail, portal,
collider, walk line, story, take, reach, crouch, save, input or movement code
changed. No fog or exposure ceiling changed.

## 1. What was wrong and what was added

The 351 zone-read survey ranked the Cove second weakest: the white lighthouse
was a strong landmark, but around it the ground was a wide pale field and the
frames read as generic blue-violet. The pass gives the Cove a coast and a
harbour skyline around the lighthouse, using only new Blender-built models and
one runtime builder. The shared `storybook_scenery.gd` stream was **not**
touched.

**New models (9 GLBs, Blender 4.5.3, storybook cut-paper look, 1 surface, 1
vertex-colour layer each, 1 shared runtime material, no collider, ZapTarget,
light, script or per-frame work, `cast_shadow` off).** Builder:
`tools/blender/build_cove_coast.py` (SHA-256
`e1fb6f685d42439474670ce3d55ec4a141c93780842bb390bcef84792fdfc107`); shader
`godot/world/cove_sea.gdshader` (356 SHA-256
`669463e10bb67c8fb9435eeabdcf9aa2a089a1db185e5826da3ab956935a9d68`; changed
in 358 to an unshaded one-ripple shader, SHA-256
`3ebda8b6488b8a52bcb971a7e3c053adaad117fade46c1d5adc8f9eeb1ccec8c`, then in
360 to an unshaded crossed-ripple shader with a grazing-angle sky tint, SHA-256
`f4ef6600166cab65244ee91ba044a4703ce49c2c891bc5a484a2f004631b5a9c`; see
`docs/qa/358-cove-fix.md` and `docs/qa/360-guard-and-sea-look.md`).

| Model | Triangles | Bytes | SHA-256 | Why |
| --- | ---: | ---: | --- | --- |
| `cove-sea.glb` | 672 | 26,624 | `736d285811ff1f7fcfd4fd2174477c8f608fbee0bdb57860b35add042b3a3993` | Wide sea ring, radius 44..250 m, at y = -1.5 with radial vertex-colour bands: pale foam `#b8f2e6` at the shore (44–55 m), bright shallow turquoise `#6fdcd4` (55–64), `#3fc0c8` (64–78), `#2fa3bd` (78–100), `#2a83ad` (100–145), `#256f9c` (145–200), `#22618e` (200–250). The ripple shader makes the shallow water read as sea, not sky. |
| `cove-rock-shelf.glb` | 502 | 48,576 | `b439f1c2f9a884af504a7ba488d1d51b05c12e9efeda21c900016fa613bb61cc` | Low layered rock shelf with moss, tide pool and barnacles; 22 along the rim. |
| `cove-sea-rock.glb` | 396 | 39,872 | `c6dc23f8f1625efa16c6d1e8e859ae90660e0fa7cfc743050b1c5197499fa00e` | Rounded sea stack with wet foot, weed and barnacles; 29 along the rim. |
| `cove-driftwood.glb` | 218 | 19,528 | `914dfa454f970c58ce9ebef7f7b5f2e95b84ea7ce7b54607a4d8b26e30748a88` | Weathered log with branch stub, crack and weed strand; 11 on the strand line. |
| `cove-weed.glb` | 428 | 42,460 | `13506f8357b9dfab08c3c9b3a04bf7d1d6d88cc237e209477e3f9b426c0cb96a` | Kelp clump with air bladders; 11 on the strand line. |
| `cove-shell.glb` | 384 | 36,820 | `4a5e2f0613a492aca016546291da44fe3ee84b77f36ed83e034e05ac2bd943bd` | Scallop and spiral shell; 11 on the strand line. |
| `cove-jetty.glb` | 2,160 | 185,544 | `e6bcfe26737f41aadba7cba864e10db55347df9a51c4c1f23314f53b85f2634e` | Low timber jetty (deck, posts, braces, mooring posts with rope, ladder, crate, lamp); harbour silhouette on the north shore at `(4, 0.45, -50)`, yaw π/2. |
| `cove-rowboat.glb` | 612 | 56,132 | `db98a6af487f7315bd9ed49adae3170c75b3d02bdb60654aae13f870b9b1ef22` | Rowboat pulled up on the east green at `(7.5, ground + 0.05, 21)`, yaw 0.55, roll 0.06: cream hull, coral stripe, teal bottom, thwarts and oars. |
| `cove-net-pole.glb` | 442 | 41,352 | `3440a2e86453de0ce3c821fe97fba2d041ae1171f020ccfdc15c0ef1e4f6924d` | Timber net pole with crossbar, hanging net, coral floats, rope and basket; 4 in a row at `(10.8, 18.6)`, `(12.0, 20.9)`, `(12.8, 23.3)`, `(13.2, 25.7)`. |

Total 5,814 triangles, 496,908 bytes.

**Rebuild check (corrected in 358 after the 357 audit).** Blender 4.5.3 rebuilds
from `tools/blender/build_cove_coast.py` give identical geometry, vertex
attributes, triangle sets and winding for all nine models, and the same file
sizes and triangle counts. Only `cove-sea.glb` matches byte for byte. The other
eight differ byte-for-byte on each rebuild because Blender repeats vary the
triangle index order and tiny UV values (maximum UV delta 1.79e-7; no texture
uses UVs). The sha256 rows above are the committed files' real hashes.

**Runtime placement** (`_add_cove_read_356()` in
`godot/world/adventure/island_runtime.gd`, called after `_add_finds()` for the
Cove only). It uses its own local RNG (`0x356C0A57`) and the existing 4 m
height grid `COVE_GRID` (29×29), because `_ground_at` raycasts fail in
`_ready()`. Objects: `CoveSea` (1 mesh node) and five MultiMeshes —
`CoveRockShelves` (22), `CoveSeaRocks` (29), `CoveStrandDriftwood` (11),
`CoveStrandWeed` (11), `CoveStrandShells` (11) — plus `CoveRowboat`,
`CoveNetPoles` (4) and `CoveJetty` (1). The existing sky-static golden shore
ring at r 150–205 stays as the distant coast. The lighthouse stays at
`(0, 14)`, foot on the ground at y 0.56, top 7.737586 m (7.74 m); the tallest
new thing (CoveNetPoles) tops out at 3.3725 m (3.37 m). No new story line: the
Cove still has 3
story lines and its intro/outro lines are unchanged.

## 2. Before and after stills

Same five child-eye stands both times (`qa_356_cove_views.gd`, 1280×720,
11 checks / 0 failures each run). Before ran on a clean `f2750c8` extract
(`C:/Users/error/AppData/Local/Temp/356/before/godot`); after on the project
tree at `e05d8b7`. Stills are saved in `godot/build/qa/356-cove/stills/` as
`before-356-cove-*.png` and `after-356-cove-*.png`:

| Still | Child stand | Look at | Before draws / prims | After draws / prims |
| --- | --- | --- | ---: | ---: |
| `356-cove-arrival` | `(0, ground+0.12, 30)` | `(0, ground+2.4, 14)` | 389 / 800,578 | 399 / 809,236 |
| `356-cove-harbour` | `(4.5, ground+0.12, 27.5)` | `(8.5, ground+1.0, 20)` | 407 / 819,145 | 417 / 827,803 |
| `356-cove-shore` | `(0, ground+0.12, -40)` | `(4, 0, -52)` | 80 / 663,796 | 86 / 671,820 |
| `356-cove-strand-east` | `(30, ground+0.12, 14)` | `(44, -0.5, 18)` | 162 / 726,668 | 168 / 733,108 |
| `356-cove-strand-west` | `(-28, ground+0.12, 14)` | `(-44, -0.5, 16)` | 85 / 666,032 | 91 / 672,472 |

All ten stills were opened and read (downscaled copies):

- **Before.** Every stand shows the pale sand/grass plateau with the white
  lighthouse and its blue-violet frames; the ground runs out into pale sky
  haze with no water at any stand. Arrival and harbour show the lighthouse
  centred in a wide pale field; shore and both strand stands show empty pale
  ground and horizon.
- **After, arrival (corrected in 358 after the 357 audit, wording corrected in
  359).** Almost the same pale frame as before (0.92% of pixels changed). The
  rowboat and net poles are small details low on the east side; the lighthouse
  is centred. No sea band, foam line or coast is visible behind the lighthouse
  from this stand: the plateau rim hides the sea band at eye height; only a
  thin sea sliver (433 px, 0.05% of the frame) remains low on the east side.
- **After, harbour (corrected in 358 after the 357 audit, wording corrected in
  359).** The rowboat pulled up on the east green and the row of net poles with
  hanging nets and coral floats sit beside the lighthouse and read as a
  harbour silhouette. The sea band is hidden behind the rise at this stand;
  only a thin distant horizon strip (4,304 px, 0.47%) is in frame.
- **After, shore.** Turquoise shallow water with foam at the foot of the
  plateau, the jetty on the north shore in front of the sea, golden distant
  hills on the horizon.
- **After, strand east / west.** The plateau rim carries low rock shelves at
  the water edge, sea rocks in the shallows, and the strand line of driftwood
  logs, kelp clumps and shells, with bright shallow sea beyond.

**Does the Cove now read as its own place?** By hand read of the before/after
stills: from the shore and both strand stands, yes. The sea ring with its foam
edge and bright turquoise shallows is the strongest carrier there — the ground
ends in water at those three stands — and the harbour group (jetty on the north
shore, rowboat and net poles east of the lighthouse) plus the rim strand line
(rock shelves, sea rocks, driftwood, kelp, shells) give the Cove a coast-only
prop family. At the arrival and harbour stands the sea does not read as a band
or coast: only a thin sliver at arrival (433 px, 0.05%) and a thin distant
horizon strip at harbour (4,304 px, 0.47%) are in frame; those stands show the
rowboat and net poles only as new coast props. The lighthouse stays the
landmark and is taller than every new prop (top 7.737586 m against 3.3725 m),
though pre-existing sky, portal-title and beacon-beam meshes reach higher. This
is one adult's read of 1280×720 frames, not a child playtest or a numeric readability
score.

## 3. Nothing else moved: position diff

`qa_356_cove_positions.gd` prints the Cove's `storybook_scenery` children
before and after: 16 tree colliders, both ridge rings (44 instances) and all
56 cloud puffs, plus the final shared RNG state and the child-count/layer
list. It ran on the clean `f2750c8` extract and on the tree at `e05d8b7`:

| Run | Log | Result |
| --- | --- | --- |
| Before (`f2750c8`) | `C:/Users/error/AppData/Local/Temp/356/before-out/positions/run.log` | 3 checks, 0 failures |
| After (`e05d8b7`) | `godot/build/qa/356-positions-after/qa_356_cove_positions.log` | 3 checks, 0 failures |

The two logs were filtered to `POS356_*` lines (169 lines each: 1 zone header,
16 `POS356_TREE`, 2 `POS356_RINGS`, 44 `POS356_RING_INSTANCE`, 1 `POS356_CLOUDS`,
56 `POS356_CLOUD`, 47 `POS356_LAYER`, header counters). `diff` exit 0, 0 lines
differ. `rng_state=-2905092805382076337` on both sides, `children=47` on both
sides. The pass never edits `storybook_scenery.gd` or draws from the shared
stream, so all tree colliders, ridge rings, clouds and the layer list are
identical. The check probe also confirms the sea-glass find at `(14, 6)` is
untaken at start, the dark lantern stays at `(0, 36)` and starts dark, and both
still work under real input (section 5).

## 4. Matched perf pair with host load

Probe `qa_356_cove_perf.gd` (identical SHA-256
`897212bc2af7aa330ae6ebd01f61a7e913fb379ea3cfed8fc30badd9b10608f8` in both
trees). Low preset, 1920×1080 window / 1152×648 viewport, vsync off, 180
frames per stand, warm cache, fresh process per run; two stands with the
child's third-person camera: **arrival** at `(0, ground+0.12, 30)` looking at
`(0, ground+2.4, 14)`, and **shore** at `(0, ground+0.12, -40)` looking at
`(4, 0, -52)`. Six measured runs per build, interleaved before/after in
alternating order (before-1, after-1, after-2, before-2, before-3, after-3,
after-4, before-4, before-5, after-5, after-6, before-6) after discarded
warm-ups. Every run exited 0 with 3 checks / 0 failures. Logs:
`C:/Users/error/AppData/Local/Temp/356/perf/{before,after}-{1..6}`.

Cache in every before log: `cold=false imported_files=17082
user_shader_cache_files=271`; every after log: `cold=false
imported_files=17130 user_shader_cache_files=271` (same user dir). Static
memory 347 MB before, 349–352 MB after. `over22=0` in all 24 stand samples.

Host load: run start / arrival before→after / shore before→after.

| Run | Build | Host start | Arrival host | Arrival fps / ms | Arrival draws / prims | Shore host | Shore fps / ms | Shore draws / prims |
| --- | --- | ---: | --- | --- | --- | --- | --- | --- |
| before-1 | `f2750c8` | 24% | 19→19% | 94.2 / 10.62 | 389 / 802,204 | 19→13% | 115.4 / 8.67 | 79 / 664,430 |
| before-2 | `f2750c8` | 21% | 23→30% | 96.8 / 10.33 | 390 / 802,636 | 23→16% | 123.3 / 8.11 | 79 / 664,430 |
| before-3 | `f2750c8` | 13% | 17→21% | 97.7 / 10.24 | 390 / 802,636 | 22→17% | 114.9 / 8.70 | 79 / 664,430 |
| before-4 | `f2750c8` | 25% | 26→26% | 98.1 / 10.20 | 389 / 802,204 | 24→26% | 123.0 / 8.13 | 79 / 664,430 |
| before-5 | `f2750c8` | 20% | 25→20% | 93.0 / 10.75 | 389 / 802,204 | 20→12% | 122.2 / 8.18 | 79 / 664,430 |
| before-6 | `f2750c8` | 11% | 15→17% | 96.9 / 10.32 | 389 / 803,632 | 22→14% | 116.6 / 8.58 | 79 / 664,430 |
| after-1 | `e05d8b7` | 14% | 8→11% | 95.8 / 10.43 | 399 / 812,290 | 11→21% | 111.6 / 8.96 | 86 / 673,030 |
| after-2 | `e05d8b7` | 22% | 10→16% | 96.7 / 10.34 | 398 / 811,858 | 14→24% | 110.7 / 9.03 | 86 / 673,030 |
| after-3 | `e05d8b7` | 15% | 6→9% | 95.1 / 10.51 | 398 / 811,858 | 8→15% | 112.3 / 8.90 | 86 / 673,030 |
| after-4 | `e05d8b7` | 19% | 13→23% | 96.0 / 10.42 | 398 / 811,858 | 20→11% | 110.7 / 9.03 | 86 / 673,030 |
| after-5 | `e05d8b7` | 3% | 24→15% | 93.1 / 10.74 | 398 / 813,286 | 9→14% | 111.6 / 8.96 | 86 / 673,030 |
| after-6 | `e05d8b7` | 26% | 7→17% | 97.1 / 10.30 | 398 / 813,286 | 20→13% | 112.8 / 8.87 | 86 / 673,030 |

**Means (6 runs per side).**

| Stand | Before fps / ms | After fps / ms | Change | Before range fps | After range fps |
| --- | --- | --- | --- | --- | --- |
| Arrival | 96.12 / 10.41 ms | 95.63 / 10.46 ms | −0.48 fps (−0.50%), +0.05 ms | 93.0–98.1 | 93.1–97.1 |
| Shore | 119.23 / 8.40 ms | 111.62 / 8.96 ms | −7.62 fps (−6.39%), +0.56 ms | 114.9–123.3 | 110.7–112.8 |

- **Arrival: −0.48 fps (−0.50%).** The before and after ranges overlap
  almost completely (93.0–98.1 vs 93.1–97.1); the difference is smaller than
  the run spread on both sides.
- **Shore: −7.62 fps (−6.39%), +0.56 ms (356's own runs).** This drop is
  **real**: every after run (110.7–112.8 fps) is below every before run
  (114.9–123.3 fps), the ranges do not overlap, and it comes with the new draw
  and primitive counts at this stand: draws 79 → 86, prims 664,430 → 673,030
  (+8,600). The shore stand looks straight at the sea ring, jetty and rim
  strand. The 357 audit's clean equal-cache paired rerun measured a larger drop
  in the same direction: **118.23 → 106.95 fps (−11.28 fps, −9.5%, +0.888 ms,
  95% CI 0.724–1.053 ms, 6/6 blocks)**; see `docs/qa/357-audit.md` and the
  sea-cost fix and re-measurement in `docs/qa/358-cove-fix.md`.
- Draws and prims at arrival: draws 389–390 → 398–399, prims
  802,204–803,632 → 811,858–813,286 (+9,820 mean).
- Host load over all logged run-start/stand readings: before 11–30%, after
  3–26% (every reading is in the table). Every run met the 45 fps floor
  (lowest mean 93.0 fps); no frame over 22.2 ms in any run (`over22=0`,
  ms_max 13.53–18.45). p95 arrival before 12.83–13.55 vs after 12.81–13.63;
  shore before 10.94–11.73 vs after 11.45–11.89.
- Both stands use the Far horizon sky-static shore ring at r 150–205 as the
  distant coast; nothing fog- or exposure-related changed.

## 5. Probe totals and checks

New probes (not suite entries), all committed in `e05d8b7`:

- `qa_356_cove_check.gd`: **90 PASS / 0 FAIL, exit 0**
  (`godot/build/qa/356-after-check/qa_356_cove_check.log`). Checks: every new
  node exists, adds no collision body, no ZapTarget, no light, no particles,
  casts no shadow (358 correction: the 356 helper collected only
  `MeshInstance3D`, so its shadow checks skipped the six
  `MultiMeshInstance3D` nodes; the 358 check covers all 9 geometry nodes, see
  `docs/qa/358-cove-fix.md`); `CoveSea` is 1 mesh node / 1 surface, vertex colours on all
  672 vertices, radius 250 m, foam band, shallow turquoise band, deep blue at
  the horizon, at y = -1.50 below the plateau; lighthouse stays at `(0, 14)`,
  foot y 0.56, top 7.74 m and taller than the tallest new object (3.37 m);
  sea-glass find at `(14, 6)`, starts untaken; clearances: **min trail ribbon
  edge 3.33 m** (needs 1.4, `CoveNetPoles`), **min take-circle 2.91 m**
  (needs 1.45, `CoveStrandShells/sparkle`), **min sea-glass find 12.27 m**
  (needs 2.6), **min portal trigger 4.85 m** (needs 2.35, `CoveRockShelves`),
  **min other Cove object 5.92 m** (needs 1.5); story lines 3 (≤ 6) and
  intro/outro unchanged; real-input walk along the main line to the lighthouse
  (reaches `(0.0, 18.0)`), real-input walk to the sea-glass find (reaches
  `(13.9, 7.6)`), find in reach (1.63 m, needs 2.20), prompt shows, holding
  the hand takes it; dark lantern exists at `(0, 36)`, starts dark, holding the
  hand lights it. Summary line: `COVE356_CHECK objects=90 min_trail=3.33(CoveNetPoles)
  min_pick=2.91(CoveStrandShells/sparkle) min_find=12.27(CoveNetPoles)
  min_portal=4.85(CoveRockShelves) min_other=5.92(CoveStrandWeed/friend)`.
- `qa_356_cove_views.gd`: 11 PASS / 0 FAIL, exit 0 (after stills in
  `godot/build/qa/356-cove/stills/`; before run 11/0 on the `f2750c8`
  extract).
- `qa_356_cove_positions.gd`: 3 PASS / 0 FAIL in 356 (see 358 correction
  below); 169-line diff empty. **358 correction:** the probe crashed at line
  121 on `island.secrets` (a Dictionary) before section 4 ran, and still
  reported 3/0. The fixed probe prints section 4 and fails loudly on a script
  error; its result is in `docs/qa/358-cove-fix.md`.
- `qa_356_cove_perf.gd`: 3 PASS / 0 FAIL, exit 0 in all 12 measured runs plus
  warm-ups.

Existing gates:

- `qa_340_crouch.gd`: **94 PASS / 0 FAIL, exit 0**
  (`godot/build/qa/356-crouch/qa_340_crouch.log`, run separately, not a suite
  entry).
- Full suite on committed tree `e05d8b7` (2026-12-16 08:46:33 UTC):
  **`entries=75 pass-lines=3459 fail-lines=0 exit=0 verdict=SUITE PASSED`**,
  `commit=e05d8b782be89f0eacd380bc9a1dae6c5a377487`, 75 logs recounted,
  3,459 `^PASS`, 0 `^FAIL`; log dir `godot/build/qa/356-suite/`. Subtotals:
  `art_style` 44/0, `game_feel` 43/0, `reachability` 128 PASS / 0 FAIL with
  `REACH327_SUMMARY taken=126/126 failures=0`, `bridge_cross` 8/0,
  `ground_sites` 50/0, `version_stamp` 9/0. The summary's `tree=dirty` comes
  from this record doc being written while the suite ran; no code file
  differed from `e05d8b7`.
- Clean-tree rerun on committed tree `b9849ef` (2026-12-16 09:09:14 UTC):
  **`entries=75 pass-lines=3459 fail-lines=0 exit=0 verdict=SUITE PASSED`**,
  `commit=b9849ef5cc514dd6661f98006676fb5a9ca5a6c8`, `tree=clean`; 75 logs
  recounted, 3,459 `^PASS`, 0 `^FAIL`; same subtotals (`art_style` 44/0,
  `game_feel` 43/0, `reachability` 128 PASS / 0 FAIL, `REACH327_SUMMARY
  taken=126/126 failures=0`, `bridge_cross` 8/0, `ground_sites` 50/0,
  `version_stamp` 9/0); log dir `godot/build/qa/356-suite2/`.

Credits: new section "Project-generated Cove read pass (piece 356)" in
`godot/ASSET_CREDITS.md` (all nine sha256, triangles, bytes, builder and
shader hashes) and matching row in `docs/licence-audit.md`. All nine models
are original project work, author Starlight Hollow project (kidseib2), MIT
licence; no third-party asset added. `godot/VERSION` =
`godot-alpha.11.67`; no fog, exposure, light or hour code touched.

## 6. Could not prove

- No child or human playtest and no numeric readability score; "the Cove now
  reads as its own place" is one adult's read of the ten 1280×720 stills.
- Perf: one machine, two stands, Low preset, warm cache only; no cold cache,
  high preset, profiler frame split or GPU timing. The arrival difference
  (−0.48 fps) is smaller than the run spread; the shore drop (−7.62 fps,
  −6.39%) is real at this stand and I did not test a mitigation.
- The before tree was a clean extract whose imported-file count differs from
  the after tree (17082 vs 17130; same 271-file user shader cache); it is not
  loaded game content, and both ran warm.
- No pixel-level occlusion or line-of-sight check; clearances are numeric and
  stills are hand-read. No reachability change was made, so the suite's
  existing reach probe covers the walk lines; the 356 check only confirms the
  new objects add no collider and the two real-input walks still arrive.
- "No per-frame work" rests on inspection: `_add_cove_read_356()` runs once at
  island build and adds no tick, signal or input handler; no profiler
  allocation trace was taken.
- Position diff covers only the Cove's `storybook_scenery` layers; the shared
  file was not edited at all, so no other zone could be re-rolled.
- No export, packed build or seal was made or tested, by brief; no audio was
  added or listened to.
