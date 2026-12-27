# Piece 633 — probe trust (`qa_372`, `qa_541`, probe logs name their binary)

Base: `4a6463c` (piece 632), branch `godot-development`, repo `C:\Users\error\freebuff\projects\StarlightHollow`.
No build, no `godot/VERSION`. No game behaviour, art or collider changed: the only
non-probe edit is a probe handshake in `island_runtime.gd` (a flag, a signal and
`await_scene_settled()`, never called by gameplay). Every check bar is unchanged.

## 1. `qa_372_market_check` — red jar foot gap and `MarketLanternSpire bodies`

### The red (632 batch, `docs/qa/632/guards/qa_372.log`)

`ERROR: FAIL: no jar overlaps or puts a vertex inside any collider box (nearest footprint gap -0.01 m at instance 6, 0 vertices inside)`
(`collider_foot_min=-0.006`). Immediate rerun on the same tree
(`docs/qa/632/guards/qa_372_rerun.log`): **94 / 0**, `collider_foot_min=0.003`,
spire `bodies=2`. The 632 record also lists spire reads of `bodies=0` (batch),
`bodies=1` (625) and `bodies=2` (rerun) on the same tree.

### Root cause A — the probe compared XZ footprints and ignored height

The old check measured every jar against every collider with
`_aabb_overlap_xz_dist(px, pz, foot, col.mn, col.mx)`: the jar's foot circle in
XZ against the collider's world-AABB footprint, **with no vertical band**. The
jars sit on the meadow floor, about y −0.95 (jar 6, `SPOTS[6] = (12.5, 3.5,
scale 0.60)`): the diagnostics read `jar_y=[-0.9362..-0.2650]`. The collider
nearest in XZ was the `FunPickup7` ZapTarget box at y `[0.2563..1.2563]` — its
bottom is **0.52 m above the top of jar 6**. They cannot touch at any height.
`col_hits` already applied a y-overlap test; the footprint-gap measure did not.

So the answer to "does the jar really sit 6 mm into the ground": **no.** No jar
is inside any collider. The jar mesh is planted 3.2 cm into the terrain by
design (`bottom_gap=[-0.0332..-0.0320]`, a separate diagnostic that passes);
the −0.006 m was a footprint gap to a box that floats half a metre above the
jar. No art was changed.

### Root cause B — the pick-up box is a moving, spinning cube measured by its AABB

`FunPickup*` boxes are children of the pick-up node that `fun_pass.gd::_process`
bobs (`y = base + sin(t*2.7 + i*1.13) * 0.11`) and spins (`rotation.y +=
delta * 1.2` or `0.75`). The probe took the box's world AABB once per run; a
spinning 1.0 m cube's AABB half-extent varies 0.5..0.707, and the bobbing moves
its y. Three pre-fix diagnostic runs at HEAD
(`docs/633/repeats/before-qa_372_oldprobe-{1,2,3}.log`) read jar 6 gap
**+0.0229, +0.0371, +0.0389 m** to the same `FunPickup7` box — same tree,
three answers. That is the same variance 632 recorded (+0.032, +0.023, +0.026,
+0.024, +0.017, −0.006, +0.003 m).

### Root cause C — the spire was read before the build finished

`island_runtime.gd` attaches camera occluders in a deferred
`_refresh_camera_occluders_541()` pass and re-runs it over the next 4 process
frames and once after a 0.5 s timer (`attach_camera_occluder` rebuilds a shape
whose mesh changed). Probes read after a fixed 0.6–0.8 s wait. Under load that
wait can end before the last pass, so the spire's `CameraOccluder` (layer 128)
could be missing (`bodies=1`, or 0 in a pre-occluder read) or present
(`bodies=2`). That is the half-built-scene read.

### Fix

* `qa_372_market_check.gd`:
  * `_shape_extra()` records for a `BoxShape3D` its inverse transform, half
    extents and `yaw_only`; `FunPass/FunPickup` boxes are flagged `anim`.
  * `_jar_col_gap()` skips a collider whose height range does not meet the
    jar's `[origin.y .. origin.y + jar_top*sc]` (such a collider never counted
    in `col_hits` either). A yaw-only box is measured **exactly** in the box's
    own frame (circle-to-oriented-box XZ distance in box local space). An
    animated `FunPickup` box is measured by its **swept worst case over all
    yaws**: `centre_dist_xz − foot − sqrt(hx² + hz²)`. That number does not
    change with spin phase or frame rate, and if the swept box ever reached the
    jar it would still be negative and fail. Other shapes keep the AABB
    footprint measure.
  * `_point_inside_col()` tests jar vertices against the real shape the same
    way (oriented box for yaw-only boxes, swept half-diagonal footprint for
    animated pick-ups) instead of the spinning AABB.
  * `AUD372_JAR_NEAREST` is now always printed, with instance, owner, kind and
    path; `AUD372_JAR_NEAR` still prints any collider within 0.08 m.
  * New bar result for jar 6: **no collider with a height overlap is within
    0.176 m** of any jar foot; nearest is `SpireFoot:CylinderShape3D` at
    instance 0 (`gap=0.1765`), identical in all 5 post-fix runs.
* `island_runtime.gd`: `occluder_refresh_pending` (default true) is set when a
  refresh starts and cleared with `signal occluder_refresh_finished` when the
  last pass (the 0.5 s re-check) ends; `await_scene_settled()` waits for that
  signal, then one process frame and one physics frame.
  `qa_372` calls it after its boot wait, before reading the spire, jars or
  colliders.
* Bars unchanged: `col_min >= 0.0`, `col_hits == 0`, `vo_inside == 0`, spire
  "exactly two bodies: layer 1 play footprint + layer 128 camera occluder".
  The measured quantity for the footprint-gap is now the real 3D clearance
  instead of an XZ-only AABB gap; this raises the reported number for jar 6
  from a spin-dependent value around 0.02 to a fixed 0.1765 and cannot hide an
  overlap (overlap in any yaw or height range still gives a negative gap).

### `qa_372` before / after

| when | probe | run | result | jar nearest | spire bodies |
|---|---|---|---|---|---|
| 632 batch (`4a6463c`) | old | red | 94 / 1 | −0.006 (i6 FunPickup7) | 2 in that log; 0 recorded in 632 doc |
| 632 rerun | old | green | 94 / 0 | +0.003 | 2 |
| 633 pre-fix diag 1 | old + print | green | 94 / 0 | +0.0229 (i6 FunPickup7) | 2 |
| 633 pre-fix diag 2 | old + print | green | 94 / 0 | +0.0371 (i6 FunPickup7) | 2 |
| 633 pre-fix diag 3 | old + print | green | 94 / 0 | +0.0389 (i6 FunPickup7) | 2 |
| 633 post-fix n1 | new | green | 94 / 0 | 0.1765 (i0 SpireFoot) | 2 |
| 633 post-fix n2 | new | green | 94 / 0 | 0.1765 | 2 |
| 633 post-fix n3 | new | green | 94 / 0 | 0.1765 | 2 |
| 633 post-fix L1 (loaded) | new | green | 94 / 0 | 0.1765 | 2 |
| 633 post-fix L2 (loaded) | new | green | 94 / 0 | 0.1765 | 2 |

(Full logs and the line per run: `docs/qa/633/repeats/`, `summary.txt`. Load =
6 busy bun loops beside the engine, confirmed present (`nload=7`, one bun was
another chat's). Wall time under load: 43 s and 28 s vs 20–21 s normal.)

## 2. `qa_541_cam_occluders` — 10/1, 9/2, 11/0 on the same HEAD

### What it depends on

The probe has 11 checks: one per zone ("the chase camera enters no solid
scenery mesh"), 7 zones, plus 4 D18 spots; a zone that fails one pose drops a
check and adds a failure, hence 10/1 and 9/2. The sweep reads two things the
game writes late or out of band:

1. **The zone build's camera occluders.** `_travel_to()` waits a fixed 0.8 s
   and 8 frames, but the build's occluder pass is deferred and finished after
   4 process frames and a 0.5 s timer. Under load the fixed wait can end before
   the last pass; the sweep then tests a collider set without the last batches
   (the merged `words-story`, late station props, the meadow chunk batches), and
   a pose that is actually blocked reads as inside a mesh or the reverse. Same
   mechanism that gave `qa_372` `bodies=0/1/2`.
2. **Lesson-station layer writes.** `_sweep()` sets `LessonStation.set_focus(true)`
   and writes `collision_layer` on bodies, then immediately reads the physics
   space with ray/shape casts. Layer changes reach the physics server on the
   next physics step; without it the casts can see the pre-write layers.

### Fix

* `qa_541_cam_occluders.gd::_travel_to`: after the build wait, `await
  game.island.await_scene_settled()` (waits for the occluder refresh signal +
  one process frame + one physics frame).
* `qa_541_cam_occluders.gd::_sweep`: `await physics_frame` after the station
  focus/layer writes and before the first cast into the physics space.
* Nothing accepted was widened: every zone check still demands
  `inside_poses == 0` and the same solid-mesh definition; D18 spots still
  demand a clear camera; the check count is still 11.

### `qa_541` before / after

| when | probe | result |
|---|---|---|
| reported before 633 (same HEAD, varying machine load) | old | 10/1, 9/2, 11/0 |
| 632 guard batch | old | 11 / 0 |
| 633 pre-fix, loaded, 6 bun loops (`before-qa_541_oldprobe-L0.log`) | old | 11 / 0 (133 s) — the reported reds did not reproduce in this one run |
| 633 post-fix n1 | new | 11 / 0 (66 s) |
| 633 post-fix n2 | new | 11 / 0 (66 s) |
| 633 post-fix n3 | new | 11 / 0 (66 s) |
| 633 post-fix L1 (loaded) | new | 11 / 0 (97 s, nload=7) |
| 633 post-fix L2 (loaded) | new | 11 / 0 (137 s, nload=7) |

All 7 zones read `inside_poses=0` in every post-fix run; all 11 checks pass in
all 5 runs. The old probe's one loaded run also passed, so the before-side
proof for this probe is the reported 10/1 and 9/2 observations plus the code
path: a fixed 0.8 s wait against a build pass that finishes after 4 frames +
0.5 s, and physics casts before a physics step after layer writes. Both are
now awaited explicitly. What I did **not** do: reproduce a real 10/1 on demand
in a fresh run; see Not proven.

## 3. Probe logs name the pack/EXE and its hash

* `qa_base.gd::_report_bin()` prints one line per probe run, before the
  probe's own output:

  `PROBE_BIN mode=<project|main-pack|packed|exported-exe> engine=<running exe> engine_sha256=<sha256> pack=<EXE or -> pack_sha256=<sha256> version=<res://VERSION or project setting> engine_version=<...>`

  It reads `--main-pack` from `OS.get_cmdline_args()`; an exported build reports
  itself as pack. **635 fix (634g audit):** the engine strips `--main-pack` from
  `OS.get_cmdline_args()`, so a bare `--main-pack` run read `mode=project
  pack=- version=?`. `_report_bin()` now detects a mounted pack
  (`res://project.binary`, no `res://project.godot`), takes the pack path from
  `STARLIGHT_PROBE_PACK` (exported by `scripts/probes.sh`), and reads the
  version from the project setting when `res://VERSION` is not packed; a pack
  run without that env var reports `mode=packed pack=-`. Examples
  (`docs/qa/633/bin/`):
  `PROBE_BIN mode=project engine=C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64.exe engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 pack=- pack_sha256=- version=godot-alpha.11.75 engine_version=4.7.2-stable (official)`.
  It is in every `qa_base.gd` probe (including `qa_372`, `qa_541` and all fast
  guards) and in all five `qa_372`/`qa_541` repeat logs.
* Standalone probes that extend `SceneTree` directly got the same inline
  `_report_bin()`: `godot/tests/island_hours_smoke.gd` and
  `godot/tools/qa/qa_490_hub_guard.gd` (both proven, logs in `docs/qa/633/bin/`).
* `scripts/probes.sh` (new maintained copy of the 624f sealed-EXE runner; that
  one only knew the path) now computes the SHA-256 of the sealed EXE and of the
  engine exe (the console wrapper's sibling, which is what `OS.get_executable_path()`
  reports) once, writes a `PROBE_BIN_RUNNER ...` line at the top of every probe
  log, a `PROBES_BIN ...` line plus per-run `pack_sha256= engine_sha256=` in
  `probe-runs.txt`. Syntax checked (`bash -n`); the shell computation of the
  engine sibling was run and gives `ab1824f8…`. **Not run against a sealed EXE
  this piece** (no build allowed here).
* Still without a bin line: probes not in the above list that extend
  `SceneTree` directly and are run outside `scripts/probes.sh` (e.g. the suite
  scripts in `run_suite.sh` / `qa.ps1` that do not extend `qa_base.gd`).

## 4. Still load-sensitive (residue)

* `await_scene_settled()` waits until `occluder_refresh_finished`, and the flag
  defaults to true. If the refresh is never scheduled, the wait never returns:
  do not run `qa_372` or `qa_541` with `STARLIGHT_QA_NO_MERGE=1` (its
  `_batch_static_art()` returns before the refresh is scheduled), nor on an
  island removed from the tree before its deferred `_batch_static_art` runs.
  Gameplay never calls it.
* `qa_541` OUT_OF_SCOPE lists three auto-names (`@Node3D@974/`, `@Node3D@1236/`,
  `@Node3D@1970/`). They depend on Godot's auto-name counter at build time; the
  build order is deterministic, but if a future change creates nodes in a
  different order these strings must be re-pinned. Not observed varying in 5
  runs.
* `qa_541` reads `game.island.id` and world state after `_travel_to`; the
  handshake covers the occluder pass only. Other late writes in the build
  (if any are added later) would need the same flag.
* `qa_372`'s `AUD372_JAR_NEAREST` for an animated pick-up is a swept worst case;
  it is stable and conservative, not a live phase sample.
* `await_scene_settled()` always costs at least one process + physics frame,
  and waits out the remaining part of the 0.5 s timer if still pending.

## 5. Fast guards + `island_hours`

(see `docs/qa/633/guards/summary.txt`; logs beside it)

All 14 guards `exit=0`, run one at a time on the final tree, each log carries `PROBE_BIN`:

| guard | mode | time | result |
|---|---|---|---|
| windperch (`qa_611_windperch`) | headless | 19 s | 40 / 0 |
| hub_guard (`qa_490_hub_guard`) | headless | 8 s | 39 / 0 |
| island_hours (`island_hours_smoke`) | headless | 31 s | 290 PASS / 0 FAIL (`Island hours smoke: 0 failure(s)`) |
| reach (`qa_327_reach`) | headless | 220 s | 128 / 0 |
| feel (`qa_feel`) | window | 48 s | 13 / 0 |
| aim (`qa_579_aim_quest_objects`) | window | 47 s | 21 / 0 |
| vines (`qa_579_vines_pointer`) | window | 22 s | 12 / 0 |
| closing (`qa_599_closing_card`) | window | 35 s | 23 / 0 |
| menus (`qa_599_desktop_menus`) | window | 48 s | 23 / 0 |
| cam_occluders (`qa_541_cam_occluders`) | window | 80 s | 11 / 0 |
| qa_372 (`qa_372_market_check`) | window | 27 s | 94 / 0 |
| qa_553 (`qa_553_d29_star_seed`) | headless | 14 s | 19 / 0 |
| qa_623d_pickups | window | 21 s | 1 / 0 |
| qa_meadow_route | headless | 59 s | 39 / 0 |

With the 5 repeat runs each of `qa_372` and `qa_541` (10 runs, all green), `qa_372` was run 6 times and `qa_541` 6 times after the fix, 2 of each under load, all green.

## 6. Not proven

* `qa_541`'s reported 10/1 and 9/2 were not reproduced in a fresh run of the
  old probe (one loaded old-probe run read 11/0). The fix removes the two
  timing dependencies found in the code; it is proven green in 5/5 runs
  (3 normal, 2 loaded) but the before-side causality rests on the reported
  counts and the code reading, not on a captured 10/1 log.
* `qa_372` was not red in my three pre-fix diagnostic runs either; its root
  cause is proven by the numbers (spin-dependent gap +0.0229/+0.0371/+0.0389
  and the −0.006 in 632; jar 6 y band −0.936..−0.265 vs FunPickup7
  0.256..1.256), not by reproducing the exact −0.006 red.
* `scripts/probes.sh` was not run against a sealed EXE (no build permitted);
  only its syntax, engine hash derivation and the probe-side `PROBE_BIN` line
  (project mode) were exercised. Since 635 the main-pack path is exercised on
  the sealed 11.110 EXE (634g): `PROBE_BIN mode=main-pack ... pack=<11.110
  EXE> pack_sha256=<sha256> version=godot-alpha.11.110` when
  `STARLIGHT_PROBE_PACK` is set, `mode=packed pack=-` without it. Still not
  exercised: `probes.sh` itself end to end against a sealed EXE.
* The machine was shared with another chat's read-only perf checks; run times
  vary for that reason as well as the artificial load.

## 7. Files changed

* `godot/tools/qa/qa_372_market_check.gd` — exact OBB / swept pick-up jar gap,
  vertex-in-shape test, `AUD372_JAR_NEAREST`, `await_scene_settled()`.
* `godot/tools/qa/qa_541_cam_occluders.gd` — `await_scene_settled()` in
  `_travel_to`, `await physics_frame` after station layer writes.
* `godot/world/adventure/island_runtime.gd` — `occluder_refresh_pending`,
  `occluder_refresh_finished`, `_finish_occluder_refresh()`,
  `await_scene_settled()` (probe handshake only).
* `godot/tools/qa/qa_base.gd` — `_report_bin()` called from `_initialize()`.
* `godot/tests/island_hours_smoke.gd`, `godot/tools/qa/qa_490_hub_guard.gd` — inline `_report_bin()`.
* `scripts/probes.sh` — new: sealed-EXE runner with pack/engine hashes in every
  log and in `probe-runs.txt`.
* `docs/qa/633-probe-trust.md`, `docs/qa/633/{repeats,guards,bin}/`.
