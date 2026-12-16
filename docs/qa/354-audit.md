# 354 audit — independent audit of piece 353 (Grove fix pass)

Audit date: 16 December 2026. Repo `StarlightHollow`, branch `godot-development`,
start HEAD = origin = `71a59f962749bb36bd83c56cc1998e4004ce2a09`, tree clean,
version `godot-alpha.11.67`.

Audit only: this file is the only tracked addition. No art, game, probe, gate,
version, export or seal change. The private probes, clean extracts, warm caches
and logs are in ignored `godot/build/qa/354-*` folders and `C:/Users/error/AppData/Local/Temp/354/` (below, `Temp` means `C:/Users/error/AppData/Local/Temp`).

## Verdicts

| # | Claim | Verdict |
| --- | --- | --- |
| 1 | Shared random stream restored: 20 tree colliders, 2 ridge rings (44 instances), 56 clouds and pickup 15 base match `1ba5ffe`, RNG state same, only the 3 layers missing | **Proven** — my own 126-line diff from clean extracts is empty at 6 decimals, and both sides end at `rng_state=3496584422768266163` |
| 2 | Discard is not a trick: no visual, collider, draw or measurable frame cost in the Grove | **Proven** (substance) — no discarded node is attached; Grove children 55 → 52, bodies stay 33, draws equal or lower, no frame-time difference detected; one wording caveat: temporary meshes and one petal material are created and dropped before the return |
| 3 | Pickup 15 never moved, clear 1.45 m circle, nearest trunk 7.78 m, two 1280×720 stills show it alone on open grass, real input takes it in 23 frames | **Proven** — my own probe reads base `(-19.583580, 0.464850, -12.162348)`, 0 colliders in the take circle, nearest trunk 7.78 m, 23 frames with real input; both stills opened |
| 4 | Perf: the 4-vs-4 raw gap came from one fast first pre-351 run; steady runs level; old 351 vs fixed overlapping | **Proven** — my pre-registered, warm-started, counterbalanced 6-runs-per-build test finds no detectable slowdown of fixed `71a59f9` against `1ba5ffe` or old `166ced6` at either stand; detection floor is 0.90 ms / 2.5 fps at main and 1.78 ms / 6.3 fps at approach (80% power) |
| 5 | Suite, gates and scope: full suite on clean `71a59f9` and unchanged assets, credits, licence, fog/exposure, version/export/seal | **Proven** — own clean suite 75 / 3,459 / 0 / exit 0 / SUITE PASSED; separate crouch 94/0; assets, credits, licence, version and seal unchanged |
| 6 | Wording fixes in `docs/qa/351-zone-read.md`, no other number silently changed | **Proven** — diff `ace3085..71a59f9` is only the correction note and the two corrected lines |

## Commands and log locations

| Run | Command | Logs / output |
| --- | --- | --- |
| Clean source extracts | `git archive <commit> \| tar -x -C Temp/354/<name>` for `1ba5ffe` (`before`), `166ced6` (`old351`), `71a59f9` (`after`) | `C:/Users/error/AppData/Local/Temp/354/{before,old351,after}/godot` |
| Warm cache for extracts | copied `godot/.godot` from the clean project after the suite into all three extracts | 17,052 imported files + 270 shader cache files in each; `Temp/354/copy-cache.log` |
| Full suite on clean `71a59f9` | `powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/354-suite` | `godot/build/qa/354-suite/` (75 logs, `suite-summary.txt`); console `Temp/354-suite-console.log` |
| Crouch probe (not a suite entry) | `powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/354-crouch -Scenario tools/qa/qa_340_crouch.gd` | `godot/build/qa/354-crouch/qa_340_crouch.log` |
| Private positions probe, before | from `Temp/354/before/godot`: `... qa.ps1 -Out C:\...\Temp\354\pos-before-out -Scenario build/qa/354-probe/audit354_positions.gd -Godot <abs console exe>` | `Temp/354/pos-before.log`, `pos-before.lines`; copies in `godot/build/qa/354-probes/` |
| Private positions probe, fixed | same command from `Temp/354/after/godot` | `Temp/354/pos-after.log`, `pos-after.lines`; copies in `godot/build/qa/354-probes/` |
| Private pickup probe, fixed | from `Temp/354/after/godot`: `... -Scenario build/qa/354-probe/audit354_pickup.gd` | `Temp/354/pickup-after.log`; copy in `godot/build/qa/354-probes/` |
| Own matched perf block | `bash C:/Users/error/AppData/Local/Temp/354/perf/run_perf.sh` (3 discarded warm-ups + 18 measured runs, direct engine command identical to `qa.ps1` scenario flags) | `Temp/354/perf/{DESIGN.txt,progress.txt,analyze.js,warmup-*.log,m??-*.log}`; copies in `godot/build/qa/354-perf/` |
| Static checks | `git diff`, `git show`, `sha256sum`, `stat`, `file`, Node GLB parser `Temp/354/glbcount.js`, PowerShell `System.Drawing` resize/crop script `Temp/354/make_view.ps1` | outputs cited below |

Private probes (ignored, not suite entries): `godot/build/qa/354-probe/audit354_positions.gd`
(sha256 `17c0cc043a0659e23930b02263c55af86e670af6abeab09bb3c3a4b7ddb4d8fe`, identical
in both extracts) and `audit354_pickup.gd` (sha256
`a445fb50d787c9a3c0334be3af9ed80b53aecc9a2a0d608234d8d8e3976f73ee`). The shared
perf probe `qa_351_grove_perf.gd` has sha256
`8db4f9664d9534d76a4226e82c6911f028c6baf603011ac61b01ce80a4e71742` in all three
trees.

## 1. Shared random stream restored — proven

- **Clean copies.** Fresh `git archive` extracts of `1ba5ffe` and `71a59f9` were
  made in `Temp/354/before` and `Temp/354/after`; only the same warm `.godot`
  cache and the same private audit probe were copied in. My probe, not 353's,
  printed the lines.
- **Position diff.** Each log has 126 filtered position/counter lines: 20
  `AUD354_TREE`, 1 `AUD354_TREES count=20`, 2 `AUD354_RING`, 1
  `AUD354_RINGS count=2`, 44 `AUD354_RING_INSTANCE` (position, scale, colour),
  56 `AUD354_CLOUD`, 1 `AUD354_CLOUDS count=56`, and 1 `AUD354_PICKUP15`. The
  diff is **empty**:

  ```
  $ diff Temp/354/pos-before.lines Temp/354/pos-after.lines | wc -l
  0
  ```

  Positions are printed to 6 decimal places (353's diff used 4). Every tree,
  ridge instance, cloud puff and pickup base matches; no position differs.
- **Stream and layer count.** Before: `children=55 rng_state=3496584422768266163`,
  `MultiMeshInstance3D:13`. After: `children=52 rng_state=3496584422768266163`,
  `MultiMeshInstance3D:10`. All other direct child classes are identical
  (`CPUParticles3D:1 MeshInstance3D:8 StaticBody3D:33`). The other zone
  (`words`) has `children=48 all_multimesh=13 tiny_mush_layers=2 petal_layers=1`
  on both sides, so the discard is Grove-only and the flag is reset.
- **Colliders.** `AUD354_BODIES total=33 cylinders=20 spheres=13` on both sides.
- **Probe result.** 6 checks, 0 failures, exit 0 on both trees (`Temp/354/pos-before.log`,
  `Temp/354/pos-after.log`).

**Verdict: proven.**

## 2. The discard is not a trick — proven (one wording caveat)

**What the code does.** In `godot/world/storybook_scenery.gd`, `_ready()` now
runs the original `1ba5ffe` order `_build_mushrooms()`, `_build_trees()`,
`_build_petals()`, `_build_horizon()`, `_build_clouds()`, with
`_discard_layers = zone_id == "grove"` true only around the mushroom and petal
builders and reset false before the horizon and clouds. `_build_trees()` never
reads `_discard_layers`.

- `_build_mushrooms()` still creates two 22-instance `MultiMesh` resources and
  the cylinder/sphere meshes, consumes the same `_spot()`/`rng` draws, fills all
  transforms and colours, then `if _discard_layers: return` before
  `MultiMeshInstance3D.new()`, the material assignments and `add_child()`.
- `_build_petals()` still creates `PlaneMesh`, a `StandardMaterial3D` named
  `surface`, and a 180-instance `MultiMesh`, consumes the same `_spot()`/`rng`
  draws and palette draws, fills transforms/colours, then `if _discard_layers:
  return` before `MultiMeshInstance3D.new()`, `node.material_override = surface`
  and `add_child()`.
- So the temporary meshes/MultiMeshes and the petal `StandardMaterial3D` are
  local values that drop and free on return; no node is added, no collider is
  made, no render instance exists, and no material is attached to the tree.
  The 353 record's phrase "return before creating any node or material" is
  literally inexact for those temporary resources, but the substantive claim
  holds: zero attached nodes/colliders/materials.

**Measured effect in my runs.**

- Attached children 55 → 52, all three missing children are the tiny-mushroom
  stem, tiny-mushroom cap and petal `MultiMeshInstance3D` layers; the scan finds
  `tiny_mush_layers=0 petal_layers=0` in the Grove after (2 and 1 before), and
  `all_multimesh=10` after vs 13 before. No empty `Node3D`/body exists: the 52
  children are 10 `MultiMeshInstance3D`, 33 `StaticBody3D` (20 tree cylinders,
  13 rock spheres), 8 `MeshInstance3D` and 1 `CPUParticles3D`.
- `Performance.OBJECT_ORPHAN_NODE_COUNT` reads 776 on both trees; no orphan node
  leak from the discard. `AUD354_BODIES` is 33 on both sides.
- Draw/primitives cost: fixed main 670 draws / 867,512–867,752 prims vs pre-351
  main 671 / 868,116–868,356; fixed approach 487–488 / 806,904–807,192 vs
  pre-351 488–489 / 807,508–807,796. The fixed tree is one draw lower at main
  and equal or lower at approach.
- Frame cost: my paired perf test in §4 shows no detectable difference from
  `1ba5ffe` (main +0.012 ms mean, 95% CI −0.649…+0.672 ms; approach −0.183 ms,
  95% CI −1.491…+1.124 ms). The builder runs once in `_ready()` at island build;
  it adds no tick, signal, script or input handler. One-time allocation cost was
  not separately timed (see could not prove).

**Verdict: proven (substance); record wording caveat above.**

## 3. Pickup 15 — proven

- **Same base, never moved.** My probe on clean `71a59f9` reads
  `FunPickup15` base `(-19.583580, 0.464850, -12.162348)`, ground `-0.4151`,
  height above ground `0.880 m`, `walk_in=true`, `crouch_only=false`,
  `taken=false`, `visible=true`. The position diff in §1 shows the same base on
  `1ba5ffe` and `71a59f9`; `git diff 166ced6..71a59f9` has no pickup/content
  file change (only `storybook_scenery.gd` in game code), so 353 did not move
  it.
- **Clearances (own probe).** `take_radius=1.45`: `disc_solid=0 disc_terrain=1`
  (the 1.8 m-high take cylinder intersects only terrain). The 352 audit's
  0.55 m sphere at 0.4 m and 0.9 m gives `low_solid=0 high_solid=0` and empty
  hit lists at both heights. Nearest tree trunk surface is **7.78 m**
  (`@StaticBody3D@4109` at `(-27.26,-9.31)`, r 0.41; next 11.22 m and 12.04 m).
- **Stills opened.** `godot/build/qa/353-pickup15/353-pickup15-approach.png` and
  `353-pickup15-above.png` are both `PNG image data, 1280 x 720`. My crops and
  downscale are in `Temp/354/view/` (`approach-small.jpg`, `approach-crop.png`,
  `above-small.jpg`, `above-crop.png`). I opened both: in the approach view the
  child is in the foreground, the gold orb with its vertical ring sits on open
  grass, the existing green creature is below-left and the bee is to the right,
  neither covers the orb; in the above view the orb and ring sit alone on open
  grass, with the green creature to the left and the bee below-right, no trunk
  or foliage near.
- **Sight and real-input walk.** My approach stand is
  `(-23.234,-0.310,-12.162)` (nearest route 15, same construction as 353):
  camera eye `(-26.905,3.441,-11.312)`, pickup `(-19.584,0.465,-12.162)`,
  `in_frustum=true`, `in_frame=true`, screen `(624.9,243.7)` of `(1152,648)`,
  `clear_line=true` (ray: no hit). With real `W` input from that stand:
  `start_gap=3.65 frames=23 min_gap=1.39 end_gap=1.10 taken_before=false
  taken_after=true zone=grove travel=false fallbacks=0`. Matches the record's
  23 frames and stays in the Grove.
- **Probe result.** 9 checks, 0 failures, exit 0 (`Temp/354/pickup-after.log`).
  A windowed run still prints 12 known `SCRIPT ERROR` lines from
  `qa_draw_groups.gd:79` (existing tidy item, not new).

**Verdict: proven.**

## 4. Perf — design stated before numbers, then my results

### Design (fixed before any perf run; full text in `Temp/354/perf/DESIGN.txt`, written 22:37 local before the first perf command at 23:06 local)

- **Builds.** Clean `git archive` extracts of B = `1ba5ffe`, O = `166ced6`
  (old 351), F = `71a59f9` (fixed 353), each given the same warm `.godot` cache
  copy. Same Godot console binary and identical probe
  `qa_351_grove_perf.gd` sha256 `8db4f966…`. Low preset, 1920×1080 window,
  1152×648 viewport, vsync off, 180 frames per stand, fresh process per run,
  main `(0,30)` and approach `(2.8,11)` stands. Cache and host load logged by the
  probe for every run.
- **Warm start.** Three discarded warm-up runs in the order F, O, B, then the
  measured block. This controls the 72 → 58 fps in-process drift 353 saw and
  starts all builds equally warm.
- **Fixed measured order.** All six permutations, one block each:
  block 1 B O F; block 2 F O B; block 3 O F B; block 4 B F O; block 5 F B O;
  block 6 O B F. Six measured runs per build (18 total); each build appears
  twice in first, second and third position. No outlier run is dropped.
- **Analysis fixed before launch.** Pair within each block: F−B, F−O, O−B for
  mean frame time and fps; report mean paired difference, SD, 95% CI
  (t, df = 5), count of blocks where the first-named build was slower, and a
  detection floor at 80% power, alpha 0.05 two-sided, n = 6:
  `(t(0.975,5)+t(0.80,5)) * SD / sqrt(6) = 1.4256 * SD` (I also report the
  95% CI half-width). A slower verdict requires the CI to exclude zero in the
  slower direction with consistent block signs.
- **Pre-launch launcher amendment (written before any perf run).** The qa.ps1
  scenario wrapper spends ~115 s per run in `--headless --import`; all three
  caches were already warm and equal, so each run called the same console binary
  directly with the same scenario flags:
  `STARLIGHT_QA_GRABBER=0 <Godot> --path <tree>/godot --audio-driver Dummy
  --resolution 1280x720 --qa-no-focus-pause --script
  res://tools/qa/qa_351_grove_perf.gd -- <out-dir>`. No perf number existed when
  this amendment was written.

### Runs

All 21 runs exited 0 and each had 3 checks / 0 failures. Every run logged the
same cache: `cold=false imported_files=17052 user_shader_cache_files=270`.
Host load is `start` / `main before>after` / `approach before>after`.

| Tag | Build | Start host | Main host | Approach host | Main fps / ms | Main draws / prims | Approach fps / ms | Approach draws / prims |
| --- | --- | ---: | --- | --- | --- | --- | --- | --- |
| warmup-F | F | 14% | 27>16 | 26>20 | 72.0 / 13.89 | 670 / 867,512 | 78.3 / 12.77 | 488 / 807,192 |
| warmup-O | O | 23% | 15>10 | 17>14 | 55.4 / 18.04 | 671 / 865,346 | 64.3 / 15.56 | 488 / 806,150 |
| warmup-B | B | 34% | 31>15 | 14>19 | 52.7 / 18.97 | 671 / 868,116 | 60.3 / 16.58 | 489 / 807,796 |
| m01-B | B | 23% | 25>23 | 13>13 | 52.6 / 19.03 | 671 / 868,116 | 61.8 / 16.19 | 489 / 807,796 |
| m02-O | O | 14% | 18>23 | 21>18 | 52.6 / 18.99 | 671 / 865,346 | 61.9 / 16.16 | 489 / 806,438 |
| m03-F | F | 24% | 31>27 | 42>20 | 53.4 / 18.72 | 670 / 867,512 | 62.8 / 15.93 | 488 / 807,192 |
| m04-F | F | 20% | 27>23 | 21>27 | 52.8 / 18.95 | 670 / 867,512 | 63.0 / 15.88 | 488 / 807,192 |
| m05-O | O | 24% | 18>18 | 17>23 | 49.0 / 20.42 | 671 / 865,586 | 62.5 / 16.01 | 489 / 806,438 |
| m06-B | B | 14% | 9>27 | 11>15 | 53.1 / 18.85 | 671 / 868,356 | 55.6 / 17.98 | 489 / 807,796 |
| m07-O | O | 28% | 17>20 | 19>22 | 48.7 / 20.54 | 671 / 865,586 | 61.6 / 16.24 | 489 / 806,438 |
| m08-F | F | 27% | 21>9 | 11>14 | 51.2 / 19.51 | 670 / 867,752 | 62.2 / 16.07 | 487 / 806,904 |
| m09-B | B | 17% | 14>6 | 8>11 | 54.7 / 18.27 | 671 / 868,116 | 64.6 / 15.47 | 489 / 807,796 |
| m10-B | B | 20% | 17>17 | 22>14 | 51.7 / 19.33 | 671 / 868,356 | 59.7 / 16.74 | 489 / 807,796 |
| m11-F | F | 17% | 32>21 | 20>20 | 52.4 / 19.07 | 670 / 867,632 | 64.2 / 15.57 | 488 / 807,192 |
| m12-O | O | 28% | 15>31 | 30>18 | 53.6 / 18.67 | 671 / 865,346 | 61.3 / 16.31 | 489 / 806,438 |
| m13-F | F | 12% | 13>21 | 16>27 | 52.7 / 18.97 | 670 / 867,512 | 60.5 / 16.54 | 488 / 807,192 |
| m14-B | B | 15% | 23>34 | 22>30 | 51.5 / 19.43 | 671 / 868,116 | 63.2 / 15.83 | 489 / 807,796 |
| m15-O | O | 13% | 23>19 | 34>21 | 50.7 / 19.74 | 671 / 865,586 | 57.9 / 17.27 | 489 / 806,438 |
| m16-O | O | 18% | 19>26 | 29>20 | 50.8 / 19.69 | 671 / 865,346 | 58.6 / 17.06 | 488 / 806,150 |
| m17-B | B | 16% | 28>30 | 22>12 | 50.8 / 19.68 | 671 / 868,116 | 56.9 / 17.56 | 488 / 807,508 |
| m18-F | F | 15% | 7>22 | 16>19 | 51.4 / 19.44 | 670 / 867,752 | 53.5 / 18.68 | 488 / 807,192 |

(Table rows are ordered by tag for reading; the fixed block order above was used
for measurement and pairing. The three warm-up rows are excluded from all stats.)

### Per-build measured means (6 runs each)

| Build | Main fps mean / median / range | Main ms mean | Main draws / prims | Approach fps mean / median / range | Approach ms mean | Approach draws / prims |
| --- | --- | ---: | --- | --- | ---: | --- |
| B = `1ba5ffe` | 52.40 / 52.15 / 50.8–54.7 | 19.10 | 671 / 868,116–868,356 | 60.30 / 60.75 / 55.6–64.6 | 16.63 | 488–489 / 807,508–807,796 |
| O = `166ced6` | 50.90 / 50.75 / 48.7–53.6 | 19.68 | 671 / 865,346–865,586 | 60.63 / 61.45 / 57.9–62.5 | 16.51 | 488–489 / 806,150–806,438 |
| F = `71a59f9` | 52.32 / 52.55 / 51.2–53.4 | 19.11 | 670 / 867,512–867,752 | 61.03 / 62.50 / 53.5–64.2 | 16.45 | 487–488 / 806,904–807,192 |

Host CPU ranges over all logged readings: B 6–34%, O 13–34%, F 7–42%.
The first discarded warm-up F ran at 72.0 / 78.3 fps, then O 55.4 / 64.3 and
B 52.7 / 60.3; the fast first-process effect is real and is why warm-ups and
position balance were fixed in advance. Host load did not cleanly explain every
run (for example m06-B had low host readings and a slow approach 55.6 fps,
while m03-F had a 42% reading and 62.8 fps); run-to-run noise remains, so the
paired CIs, not single runs, are the result.

### Paired within-block differences (n = 6; 95% CI t5; positive ms = slower)

| Stand | Pair | Mean diff | SD | 95% CI | CI half | 80% detection floor | First-named slower blocks |
| --- | --- | ---: | ---: | --- | ---: | ---: | ---: |
| main | F−B ms | +0.012 | 0.629 | −0.649…+0.672 | 0.660 | 0.897 | 2/6 |
| main | F−B fps | −0.083 | 1.745 | −1.915…+1.748 | 1.831 | 2.487 | 2/6 |
| main | F−O ms | −0.565 | 0.663 | −1.260…+0.130 | 0.695 | 0.944 | 1/6 |
| main | F−O fps | +1.417 | 1.737 | −0.406…+3.240 | 1.823 | 2.475 | 1/6 |
| main | O−B ms | +0.577 | 1.110 | −0.588…+1.741 | 1.164 | 1.581 | 4/6 |
| main | O−B fps | −1.500 | 2.952 | −4.598…+1.598 | 3.098 | 4.206 | 3/6 |
| approach | F−B ms | −0.183 | 1.246 | −1.491…+1.124 | 1.308 | 1.775 | 3/6 |
| approach | F−B fps | +0.733 | 4.413 | −3.898…+5.365 | 4.632 | 6.288 | 3/6 |
| approach | F−O ms | −0.063 | 0.869 | −0.976…+0.849 | 0.912 | 1.239 | 1/6 |
| approach | F−O fps | +0.400 | 2.886 | −2.628…+3.428 | 3.028 | 4.112 | 1/6 |
| approach | O−B ms | −0.120 | 1.174 | −1.353…+1.113 | 1.233 | 1.673 | 2/6 |
| approach | O−B fps | +0.333 | 4.231 | −4.106…+4.773 | 4.440 | 6.028 | 2/6 |

### Answer from my own numbers

- **Fixed `71a59f9` is not slower than `1ba5ffe` at either stand in this test.**
  Main: F−B +0.012 ms mean (+0.06% frame time; −0.08 fps), 95% CI
  −0.649…+0.672 ms, F slower in only 2 of 6 blocks. Approach: F−B −0.183 ms
  (F faster by 1.1%; +0.73 fps), 95% CI −1.491…+1.124 ms, F slower in 3 of 6
  blocks. Both CIs include zero. **Cannot separate any small gap from host/run
  noise.** Smallest gap this test could detect at 80% power: **0.90 ms
  (≈4.7%, ≈2.5 fps) at main** and **1.78 ms (≈10.7%, ≈6.3 fps) at approach**;
  the 95% CI half-widths are 0.66 ms (≈3.5%, ≈1.8 fps) and 1.31 ms (≈7.9%,
  ≈4.6 fps).
- **Fixed is not slower than old 351 `166ced6` either.** F−O is −0.565 ms mean
  at main (F faster; CI −1.260…+0.130 ms; F slower in 1/6 blocks) and −0.063 ms
  at approach (CI −0.976…+0.849; F slower in 1/6). Point estimates lean fixed
  faster at both stands, but both CIs include zero; the test also cannot prove
  a speedup, with detection floors 0.94 ms (≈2.4 fps) at main and 1.24 ms
  (≈4.1 fps) at approach.
- **353's explanation, tested independently.** The first-process fast start is
  reproduced by my discarded warm-up (F 72.0 / 78.3 fps, close to 353's fast
  before-1 70.6 / 77.2). After balanced warm-ups, all measured means are level
  (main 52.40 vs 52.32 fps; approach 60.30 vs 61.03 fps), and neither fixed
  against pre-351 nor fixed against old 351 is slower. 353's saved quad logs
  match its record table (arithmetic and host readings verified), but its
  three-runs-vs-four split was chosen after seeing the numbers; my pre-registered
  balanced test reaches the "no slower" answer without that split. The test
  cannot prove exact equality or that old 351 is truly slower; sub-floor gaps
  above remain possible.

**Verdict: proven (no measurable slowdown), with the detection limits above.**

## 5. Suite, gates and scope — proven

- **Full suite on clean `71a59f9`.** Own run, `godot/build/qa/354-suite/suite-summary.txt`:
  `suite run 2026-12-16 06:52:23 UTC`, `commit=71a59f962749bb36bd83c56cc1998e4004ce2a09`,
  `tree=clean`, `entries=75`, `pass-lines=3459`, `fail-lines=0`, `exit=0`,
  `verdict=SUITE PASSED`; background process exit code 0. Recount of the 75 logs:
  3,459 `^PASS`, 0 `^FAIL`. Subtotals: `art_style` 44/0, `game_feel` 43/0,
  `reachability` 128 PASS/0 FAIL with `REACH327_SUMMARY taken=126/126 failures=0`
  (126 pickups plus 2 other checks), `bridge_cross` 8/0, `ground_sites` 50/0,
  `version_stamp` 9/0.
- **Crouch.** `qa_340_crouch` is not in `run_suite.sh`; separate own run on clean
  `71a59f9`: `QA qa_340_crouch: 94 check(s), 0 failure(s), 38 s`, 94 PASS,
  0 FAIL, exit 0 (`godot/build/qa/354-crouch/qa_340_crouch.log`). It prints 12
  known `SCRIPT ERROR` lines from `qa_draw_groups.gd:79`; this is the carried
  350/352 tidy item, untouched by 353.
- **No check loosened by `f843b28`.** `git diff --name-status 166ced6..71a59f9`
  changes/creates only docs, the three new 353 probes (not in `run_suite.sh`),
  and `godot/world/storybook_scenery.gd`. `git diff 166ced6..71a59f9` is empty
  for `run_suite.sh`, `qa.ps1`, `qa_base.gd`, `qa_ground_sites.gd`, all other
  existing probes and game data. The suite entry count is 75 and the pass-line
  count still 3,459; 353 only touched the discard guard in `_ready()` and the
  two builders.
- **Assets unchanged.** Own `sha256sum`, `stat` and Node GLB parser:

  | File | Bytes | SHA-256 | Tris | Verts | Materials |
  | --- | ---: | --- | ---: | ---: | ---: |
  | `godot/assets/models/grove-storybook-shrine.glb` | 190,796 | `194dd5fc95bcc92981a41039919d7ed8ea9c04a014f1f7db63ee952419bb086c` | 2,240 | 4,400 | 1 |
  | `godot/assets/models/grove-storycap.glb` | 80,244 | `2ae8bf3c18d840af549ba494ab50f3828f817c9ee84e603a5cf9df3f78c2d009` | 860 | 1,844 | 1 |

  Both have no images/textures; generator `Khronos glTF Blender I/O v4.5.48`.
  Builder `tools/blender/build_grove_shrine.py` sha256
  `376a6be2aa1ed4fc29f7d4b68fbe67aed6505afb1ce809843fe6d9bfb1844588` matches the
  record. Credits rows (`godot/ASSET_CREDITS.md` §"Project-generated Grove read
  pass (piece 351)", lines 390–420) and licence row (`docs/licence-audit.md:88`)
  are byte-unchanged across `166ced6..71a59f9` and still match. No asset or
  builder file changed.
- **No fog/exposure, bump, export or seal.** `godot/VERSION` is still
  `godot-alpha.11.67`; diffs for `VERSION`, `project.godot` and
  `export_presets.cfg` are empty across `166ced6..71a59f9`. The only game-code
  change between `166ced6` and `71a59f9` is `storybook_scenery.gd` (discard flag
  + builder guards + comments; no fog/exposure/glow/tonemap/`apply_hour` hit).
  No release/export/seal file is in the diff; the newest seal folder
  `godot/build/windows-11.67-final` has local mtime 15 Dec 14:36, before the
  353 commits (15 Dec 22:07 local and later).

**Verdict: proven.**

## 6. Wording fixes in the 351 record — proven

`git diff ace3085..71a59f9 -- docs/qa/351-zone-read.md` is +14/−2 lines and
contains only these changes:

- A correction note at the top names "The 352 audit and the 353 fix
  pass" and points to `docs/qa/353-grove-fix.md`; it records the restored
  shared stream, clear pickup 15, the 352 perf non-reproduction, and the two
  in-place wording corrections. (The note names the 352 audit but does not give
  its file path; `docs/qa/352-audit.md` is the file it refers to.)
- Line 237: first-suite commit `1bee9f0` → `b3ec1d2`. The saved
  `godot/build/qa/351-suite/suite-summary.txt` reads
  `commit=b3ec1d2e7b119234f12ccc946d2bf0b0e4676c1b`, `pass-lines=3456`, matching
  the record's 3,456 count.
- Lines 92–94: "0.94 m beyond the 1.8 m trail ribbon edge" → "the trail ribbon
  half-width is 1.13–1.37 m, so the dais edge is at least 1.37 m beyond the
  ribbon edge". This matches `godot/world/adventure/island_paths.gd` (`HALF_WIDTH
  := 1.25`, `width := HALF_WIDTH + sin(t * 7.0) * 0.12` = 1.13–1.37 m;
  `FEATHER := 0.55` is unused).
- No other hunk or number in the record changed.

**Verdict: proven.**

## Record accuracy notes (not fixed here)

1. `docs/qa/353-grove-fix.md` §1 says both builders "return before creating any
   node or material". They return before creating/attaching `MultiMeshInstance3D`
   nodes, but temporary meshes/MultiMeshes are created in both and a
   `StandardMaterial3D` is created in `_build_petals()` before the guard and then
   dropped. No attached node, material, collider or draw remains (proven above).
2. The 351 correction note names the 352 audit but only gives the 353 file path;
   minor documentation link point, not a number error.

## Could not prove

- **Perf limits.** One host and GPU, Low preset, warm cache only, two stands,
  180-frame windows; no cold cache, High preset, second machine, profiler frame
  breakdown or GPU timing. Host load varied 6–42% and run noise remains, so a
  true gap smaller than my detection floor cannot be ruled out: **main < ≈0.90
  ms / ≈2.5 fps (≈4.7%)** and **approach < ≈1.78 ms / ≈6.3 fps (≈10.7%)** at
  80% power (95% CI half-widths 0.66 ms and 1.31 ms). In particular I cannot
  prove fixed is faster than old 351 (F−O CIs include zero; approach m06-B was a
  slow 55.6 fps run included by design), nor prove exact zero cost, nor
  uniquely attribute 353's own before-1 outlier from its old logs alone (my
  warm-up reproduces the fast first-process pattern, which supports it).
- **Discard build-time cost.** The temporary meshes/MultiMeshes and petal
  material are allocated once per island build and freed; I did not time island
  load or run an allocation profiler, so only the no-attached-node and
  no-measurable-per-frame-cost parts are measured.
- **Visual limits.** Pickup 15 stills are two 1280×720 frames read by one adult,
  not a child/human readability test; no pixel-level occlusion proof beyond the
  opened stills, frustum/screen projection and collider ray. The green creature
  and bee are in frame nearby and do not cover the orb.
- **Scope of the position diff.** My own diff covers the Grove's 20 tree
  colliders, 44 ridge-ring instances, 56 clouds, pickup 15 base and RNG state;
  I did not run a per-instance before/after diff for all 40 pickups or the other
  five zones (I checked Words retains its 3 layers and relied on the unchanged
  content data and builder order for the rest).
- **Not tested by brief.** No child/human playtest, no hardware controller or
  touch test, no audio listened to, no Windows export/packed build/seal, no
  runtime luminance measurement for fog/exposure (checked by diff/grep only).
