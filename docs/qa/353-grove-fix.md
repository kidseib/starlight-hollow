# 353 — Grove fix pass: close the three 352 audit findings

Date: 16 December 2026  
Branch: `godot-development`  
Start HEAD: `ace3085` (audit doc only, origin equal), version `godot-alpha.11.67`.  
Commits: `f843b28` (restore shared random stream, pickup 15 and perf probes,
two 351 wording corrections), the record commit, and the checkpoint commit on
top.  
No version bump, export or seal folder touched. The Grove's 351 art
(`GroveStorybookShrine`, `GroveStorycaps`, the moss-green `GroveEdges`) is
unchanged. Only `godot/world/storybook_scenery.gd`, QA probes and records
changed.

## 1. Shared random stream restored (finding 1)

**Cause.** 351 both skipped the Grove's tiny-mushroom and petal builders and,
for every zone, moved `_build_petals()` before `_build_trees()`. Both changes
changed how many values were drawn from the shared `rng` before trees, ridge
rings and clouds were built, so the Grove's random trees (16 of 20 tree
colliders), both ridge rings and all 56 cloud puffs were re-rolled. The order
change also hit every non-Grove zone.

**Fix.** `godot/world/storybook_scenery.gd` again runs the builders in their
original `1ba5ffe` order: `_build_mushrooms()`, `_build_trees()`,
`_build_petals()`, `_build_horizon()`, `_build_clouds()`. For the Grove only,
`_discard_layers` is true while the mushroom and petal builders run. Both
builders make every random draw exactly as before. They still create their
temporary meshes and MultiMesh resources (and `_build_petals()` one
`StandardMaterial3D`), then return before creating or attaching any node or
attaching any material; those temporary resources are dropped and freed on
return. The Grove therefore adds no attached tiny-mushroom or petal nodes or
materials (still 3 layers fewer than pre-351) but leaves the shared stream
where it was. Other zones build all layers as before 351. No collider, pickup,
story, portal, input, movement, take, reach, crouch or save code changed.

**Proof.** `godot/tools/qa/qa_353_grove_positions.gd` prints the Grove's 20
tree colliders, both ridge rings (head + every instance transform and colour)
and all 56 cloud instance transforms, plus the final shared RNG state and
pickup 15's base. It ran on a `1ba5ffe` extract (`C:/Users/error/AppData/Local/Temp/351-head/godot`,
verified equal to `1ba5ffe` file for file) and on the fixed tree:

| Run | Log | Result |
| --- | --- | --- |
| Before (`1ba5ffe`) | `C:/Users/error/AppData/Local/Temp/353/pos-before/qa_353_grove_positions.log` | 6 checks, 0 failures |
| After (fixed) | `godot/build/qa/353-positions-after/qa_353_grove_positions.log` | 6 checks, 0 failures |

The two logs were filtered to the position lines and diffed (126 lines each):
`POS353_TREE` 20 lines, `POS353_RINGS` 2, `POS353_RING_INSTANCE` 44,
`POS353_CLOUDS` 1, `POS353_CLOUD` 56, `POS353_PICKUP15` 1, plus the
`POS353_ZONE` header. **The diff is empty except for the layer count:**
`children=55` before vs `children=52` after, the three removed shared layers.
The shared RNG state is identical on both sides:
`rng_state=3496584422768266163`.

So the 20 Grove tree colliders, both ridge rings and all 56 clouds are exactly
back at their pre-351 positions and transforms. No tree was moved for a gap;
the pre-351 tree layout already leaves the shrine and caps clear. The fixed
`qa_351_grove_check.gd` still reads 36 PASS / 0 FAIL on the restored layout:
shrine clearances pickup 6.69 m, trail centre 5.36 m, watcher 3.54 m, no
non-terrain collider under the 2.62 m dais; caps ≥ 2.57 m from a pickup,
≥ 2.42 m from a trail centre, 0 colliders overlapped.

## 2. Pickup 15 is clear, visible and reachable (finding 2)

**Cause.** The offending tree was one of the re-rolled 351 trees. Restoring
the pre-351 tree positions (section 1) removes that trunk without moving any
tree separately or changing any explicit gap. Pickup 15 was never moved.

**Clearance.** `godot/tools/qa/qa_353_pickup15.gd`, log
`godot/build/qa/353-pickup15/qa_353_pickup15.log`: 11 checks, 0 failures.
- Pickup index 15, node `FunPickup15`, base
  `(-19.58358, 0.46485, -12.16235)`, ground `-0.415`, height above ground
  `0.88 m`, `walk_in=true`, `crouch_only=false`. Its base line is identical
  before and after (`POS353_PICKUP15`).
- The 1.45 m walk-in take circle (cylinder radius 1.45 m, height 1.8 m,
  ground+0.9 m) intersects **0** non-terrain colliders.
- The 352 audit's 0.55 m sphere at 0.4 m and 0.9 m above ground reads 0 hits
  at both heights.
- The nearest tree trunk surface is **7.78 m** from the pickup
  (`@StaticBody3D@4109`). The old re-rolled trunk at `(-18.94, -12.10)`,
  r 0.40 m, is gone.

**Stills.** Both 1280×720 stills were opened:
- `godot/build/qa/353-pickup15/353-pickup15-approach.png` — the child stands on
  the trail 4 m back along the path direction from the nearest route point
  (`stand=(-23.23, -0.31, -12.16)`, looking at the pickup). The child's camera
  eye is `(-27, 3, -11)`; the pickup projects to `(624.7, 247.0)` of the
  1152×648 viewport, `in_frustum=true`, and the ray from the camera to the
  pickup is clear (`clear_line=true`). The gold orb and its vertical ring sit
  on open grass with the child in front on the trail; the existing green
  creature is below the orb and the companion bee is to the right, neither
  covering it.
- `godot/build/qa/353-pickup15/353-pickup15-above.png` — a fixed camera 9 m
  above and 4.5 m south of the pickup looking down (`fov 50`). It shows the
  orb and ring alone on the grass, the child on the trail to the left, the
  green creature below-left and the bee below-right; no trunk or foliage is
  near it.

**Reachable.** With real forward input from the approach stand, the child
starts 3.65 m away and takes pickup 15 in 23 frames (minimum flat gap 1.39 m,
end gap 1.10 m): `taken_before=false`, `taken_after=true`, stays in `grove`,
`travel=false`. The full suite's reach probe also reads
`REACH327_SUMMARY taken=126/126 failures=0`.

## 3. Perf cost: what it was and whether it is reclaimed (finding 3)

**What changed in the counters after the fix.** With the pre-351 stream
restored, the Grove's draws and primitives are flat or lower:
- main stand: draws 671 before → 670 after; prims 868,116–868,356 before →
  867,632–867,752 after;
- approach stand: draws 488–489 before → 487–489 after; prims 807,508–807,796
  before → 806,904–807,768 after;
- close detail still (re-shot on the fixed tree): draws 403 before 351 → 407 on
  the 351 tree → **402** now, prims 787,338.

The 351 tree's close-detail draw rise (403 → 407) is gone; main and close are
each one draw below pre-351.

**Matched interleaved quad.** Same probe (`qa_351_grove_perf.gd`, identical
SHA-256 in both trees), Low preset, 1920×1080 window / 1152×648 viewport,
vsync off, 180 frames per stand, warm cache (`cold=false`), fresh output
directories. Before = `1ba5ffe` extract; after = fixed tree `f843b28`. Order:
before-1, after-1, after-2, before-2, before-3, after-3, after-4, before-4.
Logs: `C:/Users/error/AppData/Local/Temp/353/perf/`. Every run exited 0 and
passed its 3 checks. Cache in every before log: `imported_files=2104
user_shader_cache_files=270`; in every after log: `imported_files=17036
user_shader_cache_files=270` (same user dir). The imported-file count is the
`.godot/imported` folder in each tree, mostly QA screenshots under ignored
`build/qa/`; it is not loaded game content (352 audit's finding). Both trees
had warm cache and the same 270-file user shader cache.

Main stand (`(0, 30)` looking at `(0, 2, 0)`):

| Run | Tree | Host start | Host stand before→after | FPS mean | ms mean / p95 / max | over 22.2 ms | Draws | Prims |
| --- | --- | ---: | --- | ---: | --- | ---: | ---: | ---: |
| before-1 | `1ba5ffe` | 34% | 25→20% | 70.6 | 14.17 / 16.82 / 30.85 | 2 | 671 | 868,116 |
| before-2 | `1ba5ffe` | 14% | 9→18% | 53.2 | 18.79 / 22.21 / 29.53 | 9 | 671 | 868,356 |
| before-3 | `1ba5ffe` | 20% | 34→22% | 54.5 | 18.35 / 20.37 / 29.96 | 2 | 671 | 868,356 |
| before-4 | `1ba5ffe` | 18% | 25→56% | 53.4 | 18.74 / 22.62 / 29.82 | 13 | 671 | 868,116 |
| after-1 | fixed | 20% | 22→20% | 53.6 | 18.67 / 21.06 / 29.20 | 2 | 670 | 867,752 |
| after-2 | fixed | 11% | 26→32% | 54.1 | 18.47 / 20.98 / 29.09 | 2 | 670 | 867,752 |
| after-3 | fixed | 26% | 13→25% | 52.6 | 19.00 / 21.45 / 30.31 | 5 | 670 | 867,752 |
| after-4 | fixed | 18% | 31→17% | 54.4 | 18.38 / 20.63 / 30.34 | 2 | 670 | 867,752 |

Approach stand (`(2.8, 11)` looking at `(-5, 3.4, 1)`):

| Run | Tree | Host start | Host stand before→after | FPS mean | ms mean / p95 / max | over 22.2 ms | Draws | Prims |
| --- | --- | ---: | --- | ---: | --- | ---: | ---: | ---: |
| before-1 | `1ba5ffe` | 34% | 24→24% | 77.2 | 12.96 / 15.60 / 24.72 | 2 | 488 | 807,508 |
| before-2 | `1ba5ffe` | 14% | 23→13% | 62.9 | 15.89 / 17.51 / 26.04 | 2 | 489 | 807,796 |
| before-3 | `1ba5ffe` | 20% | 17→22% | 64.4 | 15.52 / 17.38 / 24.94 | 2 | 489 | 807,796 |
| before-4 | `1ba5ffe` | 18% | 16→10% | 62.7 | 15.95 / 17.50 / 25.18 | 2 | 489 | 807,796 |
| after-1 | fixed | 20% | 10→19% | 62.9 | 15.89 / 17.57 / 25.84 | 2 | 488 | 807,192 |
| after-2 | fixed | 11% | 11→17% | 63.0 | 15.88 / 17.97 / 25.04 | 2 | 489 | 807,768 |
| after-3 | fixed | 26% | 13→25% | 61.7 | 16.20 / 18.04 / 25.07 | 2 | 487 | 806,904 |
| after-4 | fixed | 18% | 14→15% | 65.2 | 15.33 / 17.17 / 24.93 | 2 | 487 | 806,904 |

**Means — all four runs per side.**
- Main: before 57.93 fps (17.51 ms), after 53.68 fps (18.63 ms): after is
  **4.25 fps / 7.3% slower** than the pre-351 mean, +1.12 ms.
- Approach: before 66.80 fps (15.08 ms), after 63.20 fps (15.83 ms): after is
  **3.60 fps / 5.4% slower**, +0.74 ms.
- Frames over 22.2 ms: main 26 before vs 11 after; approach 8 vs 8. The 45 fps
  floor was met in every run (worst mean 52.6).
- Host load recorded during stands: 9–56% before, 10–32% after; run start
  14–34% before, 11–31% after.

The raw quad therefore still looks slower after, mainly because **before-1 was
an outlier** at 70.6 / 77.2 fps. Excluding that one run, the later pre-351 runs
match all four after runs:
- main: before-2..4 mean 53.70 fps (18.63 ms) vs after-1..4 mean 53.68 fps
  (18.63 ms) — difference −0.02 fps / +0.00 ms;
- approach: before-2..4 mean 63.33 fps (15.79 ms) vs after-1..4 mean 63.20 fps
  (15.83 ms) — difference −0.13 fps / +0.04 ms.

**Diagnostic — trying to find the cost.** `qa_353_grove_perf_diag.gd`
(`godot/build/qa/353-perf-diag/qa_353_grove_perf_diag.log`, 3 checks, 0
failures) sits on the fixed tree and toggles the two new nodes, the shared rim
material and the cloud layer in one process, 180 frames per variant. Node
readings: `shrine=true caps=true clouds=true material=true rim=true
shrine_cast=0 caps_cast=0`, so both new nodes already have shadow casting off.

| Variant | Main FPS / ms | Approach FPS / ms | Main draws / prims | Approach draws / prims |
| --- | --- | --- | --- | --- |
| base-a (all art on) | 72.2 / 13.85 | 67.9 / 14.74 | 670 / 867,512 | 487 / 806,904 |
| shrine-off | 68.5 / 14.60 | 64.1 / 15.61 | 670 / 865,912 | 486 / 804,664 |
| caps-off | 66.0 / 15.15 | 63.6 / 15.73 | 669 / 866,570 | 487 / 806,444 |
| new-off (both) | 63.4 / 15.77 | 61.5 / 16.26 | 668 / 864,330 | 485 / 803,804 |
| rim-off | 59.9 / 16.69 | 61.0 / 16.41 | 671 / 868,088 | 487 / 806,904 |
| clouds-off | 59.7 / 16.76 | 59.0 / 16.95 | 670 / 858,504 | 486 / 797,496 |
| base-b (all art on, last) | 58.5 / 17.09 | 58.4 / 17.13 | 670 / 867,460 | 488 / 807,304 |

The variants track **time**, not feature: the first variant with all art on
was fastest (72.2 fps) and the last variant with all art on was slowest
(58.5 fps), a 13.7 fps drift in about 50 s with host at 21%/16%. Hiding the
11-cap MultiMesh, the shrine (separate GLB draws), both, the shared rim or the
clouds did not beat the final all-on baseline. The new art adds 2 draws and
about 3,200 main prims; it costs no measurable frame time in this probe.

**Old 351 vs fixed, paired.** In the same session the old 351 tree (`166ced6`,
re-rolled background, `imported_files=2102`) and the fixed tree (`after-5`,
`after-6`) were run in the order old-1, after-5, after-6, old-2 (logs in
`C:/Users/error/AppData/Local/Temp/353/oldperf/`):
- old-1: main 51.5 fps (19.41 ms), approach 57.7 (17.32 ms), host 23→19% /
  33→21%;
- old-2: main 53.5 fps (18.68 ms), approach 63.6 (15.72 ms), host 17→27% /
  21→12%;
- after-5: main 54.3 fps (18.43 ms), approach 64.6 (15.49 ms), host 25→27% /
  16→18%;
- after-6: main 53.9 fps (18.56 ms), approach 62.6 (15.98 ms), host 19→18% /
  11→23%.
Old mean 52.5 / 60.65 fps vs fixed 54.1 / 63.6 fps in that pair; the ranges
overlap (old 51.5–53.5 main, 57.7–63.6 approach), so this is consistent with
the restored background being no slower, but it does not prove a speedup from
the restoration alone.

**Verdict.** The raw 4-vs-4 quad mean is **still 7.3% slower at main and 5.4%
slower at approach after the fix** (main 53.68 vs 57.93 fps; approach 63.20 vs
66.80 fps). That gap is carried by the single fast pre-351 run before-1; the
other three pre-351 runs and all four fixed runs are level (main 53.70 vs
53.68 fps, approach 63.33 vs 63.20 fps). The diagnostic shows a 72 → 58 fps
host drift inside one process, so I do not claim the 351 cost is proven
reclaimed, and I do not claim the new art is proven free. What is measured:
draws are flat or one lower, prims are flat or lower, the new nodes cast no
shadows, the diagnostic shows no feature-attributable cost, the pre-351 stream
restoration leaves the old 351 vs fixed comparison overlapping, and the
steady-state matched runs are level. The audit's ~6% deficit did not
reproduce in the steady runs; the raw mean still shows it.

## 4. Two wording corrections in `docs/qa/351-zone-read.md`

1. §6 first suite commit: "The first suite run on `1bee9f0` read 3,456 pass
   lines" → "`b3ec1d2`". The saved
   `godot/build/qa/351-suite/suite-summary.txt` reads
   `commit=b3ec1d2e7b119234f12ccc946d2bf0b0e4676c1b`.
2. §3 trail width: "(0.94 m beyond the 1.8 m trail ribbon edge)" →
   "(the trail ribbon half-width is 1.13–1.37 m, so the dais edge is at least
   1.37 m beyond the ribbon edge)". In `godot/world/adventure/island_paths.gd`
   `HALF_WIDTH := 1.25` and `width := HALF_WIDTH + sin(t * 7.0) * 0.12`
   (1.13–1.37 m); `FEATHER := 0.55` is declared but unused, so there is no
   1.8 m ribbon. The clearance numbers (4.07 m pickup, 2.74 m trail centre,
   0.92 m watcher) were right and are unchanged.

A 353 correction note at the top of the 351 record points to the 352 audit and
this file for the restored stream, pickup 15 and perf verdict.

## 5. Checks and suite

- `qa_353_grove_positions.gd` on the fixed tree: 6 PASS / 0 FAIL, exit 0
  (`godot/build/qa/353-positions-after/`); before extract same probe: 6/0.
- `qa_353_pickup15.gd`: 11 PASS / 0 FAIL, exit 0
  (`godot/build/qa/353-pickup15/`).
- `qa_353_grove_perf_diag.gd`: 3 PASS / 0 FAIL, exit 0
  (`godot/build/qa/353-perf-diag/`).
- `qa_351_grove_check.gd` on the restored Grove layout: 36 PASS / 0 FAIL,
  exit 0 (`godot/build/qa/353-grove-check/`).
- Fresh Grove stills on the fixed tree (`qa_351_grove_views.gd`, 7 PASS / 0
  FAIL): `godot/build/qa/353-grove-views/` — main draws 670 / prims 862,156;
  mid 490 / 805,634; close 402 / 787,338. All three opened: the storybook and
  quill still read from arrival, centre path and close stand, with the
  restored pre-351 trees, ridge rings and clouds around them.
- `qa_340_crouch.gd`: 94 PASS / 0 FAIL, exit 0
  (`godot/build/qa/353-crouch/`).
- Full suite on the clean committed fix tree `f843b28` (2026-12-16 06:28:34
  UTC): **`entries=75 pass-lines=3459 fail-lines=0 exit=0 verdict=SUITE PASSED`**,
  `commit=f843b2811f6379eed1ff8e64cc00ba6b2f8a7da1`, `tree=clean`; 75 logs
  recounted, 3,459 `^PASS`, 0 `^FAIL`; log dir `godot/build/qa/353-suite/`.
  Subtotals: `art_style` 44/0, `game_feel` 43/0, `reachability` 126/126
  (`REACH327_SUMMARY taken=126/126 failures=0`, 128 PASS lines),
  `bridge_cross` 8/0, `ground_sites` 50/0, `version_stamp` 9/0.
- Assets unchanged: `grove-storybook-shrine.glb` 190,796 B, 2,240 tris,
  SHA-256 `194dd5fc95bcc92981a41039919d7ed8ea9c04a014f1f7db63ee952419bb086c`;
  `grove-storycap.glb` 80,244 B, 860 tris, SHA-256
  `2ae8bf3c18d840af549ba494ab50f3828f817c9ee84e603a5cf9df3f78c2d009`;
  builder SHA-256
  `376a6be2aa1ed4fc29f7d4b68fbe67aed6505afb1ce809843fe6d9bfb1844588`. The
  351 credits section in `godot/ASSET_CREDITS.md` and licence row in
  `docs/licence-audit.md` §2b are unchanged and still match.
- `godot/VERSION` = `godot-alpha.11.67`; no fog, exposure, light or hour code
  touched; no pickup, story, portal, input, movement, take, reach, crouch or
  save file touched.

## 6. Could not prove

- No child or human playtest and no visual-readability score; the stills are
  one adult's read of 1280×720 frames.
- No pixel-level line-of-sight proof for pickup 15 beyond the frustum and
  collider ray check and the two opened stills; the existing nearby creature
  and bee are in frame but do not cover the orb.
- Perf: one machine, two stands, Low preset, warm cache only; no cold cache,
  high preset, profiler frame split or GPU timing; the host drifted by ~14 fps
  within one ~50 s process and before-1 was a fast outlier, so a sub-1 fps
  cost cannot be separated and the raw mean still reads 7.3% / 5.4% slower.
  Old 351 vs fixed ranges overlap; no proven speedup from the stream
  restoration.
- No profiler allocation trace; "no per-frame work" rests on inspection: the
  changed code runs once at island build and adds no tick, signal or input
  handler.
- Only the Grove was position-diffed before vs after; non-Grove zones rely on
  the restored builder order matching `1ba5ffe` rather than a per-zone diff.
- No export, packed build or seal was made or tested, by brief.
- No audio was added or listened to.
