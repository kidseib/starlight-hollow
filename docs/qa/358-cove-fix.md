# 358 — Cove fix pass: close the six 357 audit findings

Date: 16 December 2026  
Branch: `godot-development`  
Start HEAD: `01c2ffc` (clean, origin equal), version `godot-alpha.11.67`.  
Commits (in order): `20f0da2` (unshaded one-ripple sea shader, credits hash,
runtime comment), `64f8783` (356 record corrections), `6d8325d` (probe fixes:
positions crash and completion guard, shadow check covers MultiMeshInstance3D,
perf probe vsync re-assert), record commits on top.  
No version bump, export or seal folder touched. No pickup, find, trail, portal,
collider, walk line, story, take, reach, crouch, save, input or movement code
changed. No fog or exposure ceiling changed. Sea-glass find stays `(14, 6)`,
dark lantern stays `(0, 36)`, lighthouse stays `(0, 14)`. All nine 356 GLBs and
`tools/blender/build_cove_coast.py` are unchanged.

This pass fixes the findings of `docs/qa/357-audit.md` on the 356 Cove pass. It
adds no new art direction and moves no object. Each section gives what was
wrong, what changed, and the evidence.

## 1. Shore sea cost — bigger than recorded, and now recovered

**What was wrong.** The 356 record reported a shore drop of −7.62 fps (−6.39%,
+0.56 ms) from its own six runs. The 357 audit's clean equal-cache paired run
found a larger drop: **118.23 → 106.95 fps (−11.28 fps, −9.5%, +0.888 ms, 95%
CI 0.724–1.053 ms, 6/6 blocks)**. Its attribution (sea hidden saves 0.662 ms,
4/4; the same geometry with a `StandardMaterial3D` saves 0.412 ms, 4/4; the
other eight new props show no detectable cost) put the cost on the sea ring's
shaded fill from a lit custom shader: opaque, depth-writing, per-pixel three
sine terms plus Burley diffuse, Schlick-GGX specular, glint and emission. 356
did not reduce it.

**What changed.** `godot/world/cove_sea.gdshader` now uses
`render_mode unshaded, cull_disabled` with one ripple sine and a small glint,
instead of a lit PBR shader with three sines plus glint and emission. Its
brightness factor (1.12) was tuned against the 356 look on the shore, strand
east and strand west stands. The vertex-colour bands in `cove-sea.glb` are
unchanged (pale foam `#b8f2e6` at the shore, bright shallow turquoise `#6fdcd4`,
then teal to deep blue `#22618e`), so the look still reads as sea. Shader
SHA-256 changed from `669463e1…` (356) to
`3ebda8b6488b8a52bcb971a7e3c053adaad117fade46c1d5adc8f9eeb1ccec8c`
(358); `godot/ASSET_CREDITS.md` carries the new hash and the old one.
**360 note:** this one-ripple shader was measured 13–24% low in red and 7–9%
low in green against 356 and was replaced in 360 by an unshaded crossed-ripple
shader with per-channel gains and a grazing-angle sky tint (SHA-256
`f4ef6600…`, see `docs/qa/360-guard-and-sea-look.md`); the 358 speed recovery
stands. `cove-sea.glb` is unchanged: 672 triangles, 26,624 bytes, SHA-256
`736d285811ff1f7fcfd4fd2174477c8f608fbee0bdb57860b35add042b3a3993`.

**Steps tried, in the order the brief asked.** Step 1 (cheaper ripple maths,
no lit PBR pass) was measured first and recovered the whole sea-ring cost, so
step 2 (smaller ring, or near/far split with a cheaper far material) and step 3
(dropping work a far band cannot show) were **not built**: they were not needed
and the ring is unchanged.

- **Material trial, single process, shore stand.** `cove_attr`-style cycling
  probe (`godot/build/qa/358-probe/cove_cycle.gd`, private, ignored): one
  process, one shore stand, 5 cycles, each mode 120 frames in a rotated order
  so slow host drift cancels; Low preset, 1920×1080 window / 1152×648 viewport,
  vsync=0, `max_fps=0` printed before each sample. Modes: N = 356 shader, S =
  `StandardMaterial3D` lit, U = `StandardMaterial3D` unshaded, C = the new
  unshaded one-ripple shader, H = sea hidden. Run log
  `C:/Users/error/AppData/Local/Temp/358/cycle/N.log` (2026-12-16). Means over
  the 5 cycles (ms mean per 120 frames):

  | Mode | Mean ms | Cycles (ms) |
  | --- | ---: | --- |
  | N 356 lit shader | 9.154 | 9.782, 9.416, 8.900, 8.797, 8.876 |
  | S standard lit | 8.411 | 9.016, 7.893, 8.493, 8.263, 8.388 |
  | U standard unshaded | 8.398 | 8.214, 8.585, 8.442, 8.380, 8.371 |
  | C new unshaded one-ripple | 8.385 | 8.143, 8.624, 8.449, 8.380, 8.331 |
  | H sea hidden | 8.385 | 8.830, 7.857, 8.559, 8.294, 8.385 |

  Paired inside each cycle: **N − C mean +0.769 ms, positive in 5/5 cycles
  (+0.417 to +1.639 ms)**; **C − H mean 0.000 ms**; U − H and S − H are likewise
  within noise. The sea ring with the new shader costs the same as hiding it;
  the lit custom shader was the cost.

- **Formal paired run, same design as 357.** Two clean `git archive` extracts
  with the same warm `godot/.godot` copy (17,160 imported files): **B =
  `f2750c8`** (pre-356, the same before build 357 used) and **A = 358 fixed
  tree at `6d8325d`**; probe `qa_356_cove_perf.gd` identical in both trees,
  SHA-256 `cdcd8ccc3653300185232f4517a5e68ff3fdbd4182204853aed4121dd0595618`
  (the 357/356 probe hash was `897212bc…`; 358 re-asserts vsync off and
  `Engine.max_fps = 0` immediately before each stand sample and prints
  `QA356_VSYNC stand=... vsync=0 max_fps=0 focused=... screen_refresh=...`,
  because the warm-up veil can restore the previous vsync mode after the
  scenario starts). The runtime files changed in 358 (`cove_sea.gdshader`,
  `island_runtime.gd` comment) are identical in this tree and at the final
  HEAD. Low preset, 1920×1080 window / 1152×648 viewport, 180 frames per stand,
  warm cache, fresh process per run; arrival `(0, ground+0.12, 30)` looking at
  `(0, ground+2.4, 14)`, shore `(0, ground+0.12, -40)` looking at
  `(4, 0, -52)`. Host CPU load and static memory are logged before/after every
  stand in every run. Every run (valid or not) logged the same cache
  `cold=false imported_files=17160 user_shader_cache_files=274`.

  **Present-cap rule (fixed before the formal runs).** Some runs on this host
  pin the shore stand to the 60.5 Hz present cap: a unique signature of mean
  **16.51–16.53 ms with p95 16.89–17.09 and max 17.09–17.51** at shore, while
  `vsync=0 max_fps=0 focused=true screen_refresh=120` is logged and the same
  run's arrival is uncapped (84.5–86.9 fps). Arrival is never capped. A block
  with a capped or failed run is logged and discarded, then repeated in the
  same A/B order (odd slots AB, even slots BA, 3 each) until 6 valid paired
  blocks exist. No valid run was dropped.

  | Formal run | What happened | Logs |
  | --- | --- | --- |
  | `perfvalid2` (aborted) | Warm-ups `wu1-A`: arrival 91.1/10.97, shore 112.4/8.90; `wu2-B`: 87.7/11.41, 111.9/8.94. Slot 1 attempt 1: A capped at shore (60.5/16.52, host 21>20%), B uncapped 114.3/8.75. Attempt 2: A uncapped 110.2/9.07, B capped (60.5/16.53, host 16>19%). Attempt 3: A capped (60.6/16.51, host 25>15%), B uncapped 112.5/8.89. The script was stopped during attempt 4 after three invalid slot-1 attempts; none of these runs is used. | `Temp/358/perfvalid2/` |
  | `perfvalid3` (6 valid blocks) | Warm-up `wu1-A` capped at both stands (arrival 60.5/16.52, shore 60.5/16.52); `wu2-B` uncapped (88.0/11.36, 112.5/8.89). Slots 1–4 valid first try. Slot 5 attempt 1 capped at shore in both runs: A 84.5/11.84 arrival then 60.5/16.52 shore (p95 17.09, max 17.51, host 25>24%); B 86.4/11.58 arrival then 60.5/16.52 shore (p95 17.02, max 17.35, host 17>14%). Slot 5 attempt 2 valid. Slot 6 valid first try. All valid and capped runs printed `focused=true screen_refresh=120 vsync=0 max_fps=0`; the cap is not focus loss, and its cause was not identified. | `Temp/358/perfvalid3/` (`blocks.txt`, `progress.txt`, 16 run logs; analysis `Temp/358/analyze_valid.ps1`) |

  Valid runs (A = 358 fixed at `6d8325d`, B = `f2750c8`; all exit 0, 3 checks /
  0 failures, no script error, `over22=0`):

  | Slot / attempt / order | Run | Build | Start host | Arrival host | Arrival fps / ms | Arrival draws | Shore host | Shore fps / ms (p95 / max) | Shore draws |
  | --- | --- | --- | ---: | --- | --- | ---: | --- | --- | ---: |
  | 1 / 1 / A B | s01-1A | A | 20% / 352 MB | 15>17% | 88.5 / 11.30 | 399 | 13>22% | 108.8 / 9.19 (11.95 / 15.12) | 86 |
  | 1 / 1 / A B | s01-1B | B | 18% / 347 MB | 20>16% | 90.2 / 11.08 | 389 | 14>25% | 109.3 / 9.15 (12.29 / 14.77) | 79 |
  | 2 / 1 / B A | s02-1B | B | 22% / 347 MB | 25>25% | 89.2 / 11.21 | 389 | 18>17% | 111.5 / 8.97 (11.80 / 14.76) | 79 |
  | 2 / 1 / B A | s02-1A | A | 19% / 352 MB | 30>25% | 87.6 / 11.42 | 398 | 20>13% | 110.7 / 9.03 (11.80 / 15.08) | 86 |
  | 3 / 1 / A B | s03-1A | A | 19% / 348 MB | 19>14% | 88.8 / 11.26 | 398 | 19>23% | 110.9 / 9.01 (11.97 / 16.07) | 86 |
  | 3 / 1 / A B | s03-1B | B | 11% / 347 MB | 16>22% | 89.5 / 11.17 | 389 | 10>17% | 113.5 / 8.81 (11.62 / 15.59) | 79 |
  | 4 / 1 / B A | s04-1B | B | 20% / 347 MB | 26>18% | 89.4 / 11.18 | 389 | 25>17% | 112.0 / 8.93 (11.92 / 14.90) | 79 |
  | 4 / 1 / B A | s04-1A | A | 26% / 352 MB | 22>18% | 88.2 / 11.34 | 399 | 15>23% | 107.5 / 9.30 (12.17 / 15.29) | 86 |
  | 5 / 2 / A B | s05-2A | A | 15% / 352 MB | 23>8% | 84.5 / 11.84 | 399 | 25>19% | 107.2 / 9.33 (12.10 / 15.25) | 86 |
  | 5 / 2 / A B | s05-2B | B | 15% / 347 MB | 31>18% | 88.6 / 11.29 | 389 | 11>20% | 114.2 / 8.75 (11.53 / 14.58) | 79 |
  | 6 / 1 / B A | s06-1B | B | 20% / 347 MB | 21>20% | 88.8 / 11.26 | 389 | 15>26% | 114.1 / 8.77 (11.56 / 14.44) | 79 |
  | 6 / 1 / B A | s06-1A | A | 20% / 348 MB | 23>26% | 88.0 / 11.36 | 399 | 14>28% | 110.2 / 9.07 (11.95 / 16.32) | 86 |

  Host CPU load over all valid runs: start 11–26%, stands 8–31%; memory 347 MB
  (B) / 348–352 MB (A). All valid runs unlocked at the 120 Hz panel, `over22=0`,
  and max frame times were 14.44–16.32 ms at shore and 17.16–18.71 ms at
  arrival.

  **Means and paired tests** (paired within block, A−B, n=6, t(0.975,5) =
  2.570582, 80% floor factor (2.570582+0.919544)/√6 = 1.4248·SD):

  | Stand | Build | fps mean (range) | ms mean (range) | Paired A−B ms [95% CI] | 80% floor | A slower | fps change [95% CI] |
  | --- | --- | --- | --- | --- | ---: | --- | --- |
  | arrival | B | 89.28 (88.6–90.2) | 11.198 (11.08–11.29) | — | — | — | — |
  | arrival | A | 87.60 (84.5–88.8) | 11.420 (11.26–11.84) | **+0.222 [0.044, 0.400]**, SD 0.170 | 0.242 ms | 6/6 | −1.68 fps (−1.89%) [−3.00, −0.37] |
  | shore | B | 112.43 (109.3–114.2) | 8.897 (8.75–9.15) | — | — | — | — |
  | shore | A | 109.22 (107.2–110.9) | 9.155 (9.01–9.33) | **+0.258 [0.044, 0.472]**, SD 0.204 | 0.291 ms | 6/6 | −3.22 fps (−2.86%) [−5.79, −0.64] |

  Shore paired block differences (A−B ms, slots 1–6): +0.040, +0.060,
  +0.200, +0.370, +0.580, +0.300. Arrival paired block differences: +0.220,
  +0.210, +0.090, +0.160, +0.550, +0.100.

  **Before (357 on `f2750c8`..`aa4f0a9`) → after (358 on
  `f2750c8`..`6d8325d`), shore:** +0.888 ms [0.724, 1.053], −11.28 fps
  (−9.5%) → **+0.258 ms [0.044, 0.472], −3.22 fps (−2.86%)**; the paired
  shore cost fell by **0.630 ms**, and the fps drop by **8.06 fps**. That
  recovered 71% of the 357 shore drop. The residual +0.258 ms is below the
  pre-registered 80% detectable floor (0.291 ms) and is the rest of the 356
  pass — one sea draw call plus the eight props (draws 79 → 86, +8,600 prims
  at shore; arrival 389 → 398–399, +~9,000 prims) — not the lit sea shader
  (cycling probe: new shader vs sea hidden = 0.000 ms). The paired cycling
  probe gave N−C +0.769 ms, consistent with the drop recovered here. Arrival
  shows the same small rest-of-pass cost (+0.222 ms, also under its 0.242 ms
  80% floor), not a sea change (357 arrival A−B was +0.110 ms [−0.172, 0.392],
  no detectable change; the two runs differ in host).

  **Absolute margin after (358 valid runs).** Shore A mean 109.22 fps
  (9.155 ms), range 107.2–110.9 fps; worst run 107.2 fps is **32.2 fps above
  the 75 fps budget** (mean 4.18 ms below the 13.333 ms budget) and 62.2 fps
  above the 45 fps floor; `over22=0` in all 12 valid runs. Arrival A mean 87.60
  fps, worst 84.5 fps is 9.5 fps above 75 fps. The shore remains safely above
  the 75 fps gate and the residual is small; the lit sea shader cost is no
  longer detectable, and the whole 356 pass now adds only +0.258 ms, below the
  80% floor.

## 2. Arrival still shows no sea — record corrected, not the art

**What was wrong.** The 356 record said the after arrival still showed "a
turquoise-to-teal sea band fills the horizon behind the lighthouse, with a pale
foam line at the plateau edge" and that "the ground now ends in water, not
sky". The 357 audit showed the arrival still changed only 8,497 pixels (0.92%)
against before, with no sea band, foam line or coast behind the lighthouse, and
the harbour still changed 2.2% with the sea band hidden behind the rise.

**Choice.** I corrected the record and did **not** raise the water, widen the
ring or reshape the rise. Why: the sea sits at y = −1.5 beyond the plateau rim
(shore radius about 44–55 m). At the arrival stand the child's eye is about
2.5–3 m above the ground; the plateau crest (about 0.5–1.0 m high, 70–75 m
away) hides every sea point beyond it. Making the sea visible there would need
the water near +0.6 m (close to the plateau height, which would look flooded
and change the coast) or reshaping the terrain rise — and terrain is shared
collision and placement ground for existing props, stations and walk lines,
which this pass must not move, and it would be new art direction. Correcting
the claim serves the child better than an unverified terrain change: the coast
is already clearly visible from the shore and both strand stands (three of the
five stills).

**What changed.**
- `docs/qa/356-cove.md` section 2: the arrival and harbour after-still
  descriptions now say the sea band/coast is not visible behind the lighthouse
  (359 correction: arrival keeps a thin sea sliver of 433 px, 0.05%, low on the
  east side; harbour keeps a thin distant horizon strip of 4,304 px, 0.47%);
  the "Does the Cove now read as its own place" paragraph says the sea reads
  from shore and both strand stands, and the arrival/harbour stands show the
  rowboat and net poles only as new coast props. Section 1 and section 5 get
  matching notes.
- No runtime, terrain, water or prop change. The lighthouse, trails, pickups,
  find and lantern are untouched.

**Evidence.** Re-cut 358 after stills at the same five stands
(`godot/build/qa/358-cove/stills/`, 1280×720, `qa_356_cove_views.gd` 11/0);
pixel counts against the 356 before stills are in section 7.

## 3. `qa_356_cove_positions.gd:121` crash — fixed and fails loudly

**What was wrong.** `island.secrets` is a `Dictionary`; section 4 indexed it as
an array (`island.secrets[i]`) and crashed at line 121. The error aborted
`_scenario()` before pickups, secrets, find, curios, portal, lantern,
stations, friends, beachcomber, landmark and shard printed, yet `qa_base.gd`'s
runner carried on, printed `3 check(s), 0 failure(s)` and exited 0.

**What changed.**
- `godot/tools/qa/qa_356_cove_positions.gd`: section 4 now iterates
  `island.secrets.keys()` sorted, and prints every Cove object. The Cove has
  no `fun_pass` stream (it is null in the Cove, as the 357 probe log showed),
  so pickups print only when the stream exists. Friend positions print X/Z
  from the live node and Y from the definition `at`, because the live Y carries
  the existing idle bob. Checks now include secret count, the sea-glass find
  at `(14, 6)` untaken, and the dark lantern at `(0, 36)` dark. The probe calls
  `_complete()` on its last line (360: universal completion stamp).
- `godot/tools/qa/qa_base.gd`: new `_scenario_completed()` hook. `_run()` calls
  it after `await _scenario()`. **359 correction: the hook was opt-in in 358** —
  its default returned `true`, and only a probe that overrode it and never set
  its flag (because a script error aborted the coroutine) was recorded as
  `FAIL: the probe reached its own end (no script error aborted it)`, increased
  failures and exited 1. A generic crashed probe still printed `0 failure(s)`,
  exited 0 and the runner printed `ok` (the 359 audit's unguarded fixture: 2
  checks, 0 failures, exit 0).
- **360 correction: the guard is now universal.** `qa_base.gd` defaults the
  completion stamp to `false`; every probe must call `_complete()` on the last
  line of `_scenario()`, so a probe that dies part-way never stamps it and
  `_run()` records `FAIL: the probe reached its own end (no script error
  aborted it)`, adds a failure and exits 1. A probe that returns early on
  purpose must call `_allow_early_exit()` in that branch; the opt-out is
  explicit in the probe's own code. All 23 suite probes that extend `qa_base`
  now stamp `_complete()` (the intentional early exits in `qa_197_settings.gd`
  and `qa_238_secrets.gd` call `_allow_early_exit()`), and the suite carries the
  unguarded crash fixture `guard_fixture` (`qa_360_fixture_unguarded.gd`), which
  must exit non-zero with a failure and the guard's FAIL line. Proof and totals:
  `docs/qa/360-guard-and-sea-look.md`; the 358 private probe record below is
  kept as history only.
- **Guard proof (358, historical).** Private probe
  `godot/build/qa/358-probe/crash_probe.gd` (ignored) opted in (`_completed` +
  override) and then hit a runtime script error. Result:
  `SCRIPT ERROR: Cannot call method 'get_path' on a null value.`, `ERROR: FAIL:
  the probe reached its own end (no script error aborted it)`,
  `QA crash_probe: 3 check(s), 1 failure(s)`, **exit 1** (log
  `C:/Users/error/AppData/Local/Temp/358/crash/run.log`). In 358 that guard was
  opt-in only; 360 makes the same failure happen for every un-stamped probe.
- **Real result.** Fixed probe run directly with the runner flags
  (`STARLIGHT_QA_GRABBER=0 <Godot> --path <tree>/godot --audio-driver Dummy
  --resolution 1280x720 --qa-no-focus-pause --script
  res://tools/qa/qa_356_cove_positions.gd -- <out>`) on the clean `f2750c8`
  extract (`Temp/358/before/godot`, same probe files copied in) and on the 358
  tree:

  | Tree | Result | `POS356_*` lines | Log |
  | --- | --- | ---: | --- |
  | `f2750c8` clean extract | **11 checks / 0 failures, exit 0** | 199 | `C:/Users/error/AppData/Local/Temp/358/pos-before/run.log` |
  | 358 tree (`6d8325d`) | **11 checks / 0 failures, exit 0** | 199 | `C:/Users/error/AppData/Local/Temp/358/pos-after/run.log` |

  `diff` of the two `POS356_*` files is **0 lines** (`Temp/358/pos.diff`).
  It covers `children=47`, `rng_state=-2905092805382076337`, 16 tree colliders,
  2 ridge rings (44 instances), 56 cloud puffs, 3 secrets, 1 find at
  `(14.0000, 0.8310, 6.0000)` untaken, 3 curios, 1 portal at `(0, 46)`, lantern
  at `(0, 36)` point `(0, 0.4557, 36)` lit=false, 8 stations, 4 friends, the
  beachcomber, landmark at `(0, 0.5623, 14)` and shard
  `(38.2547, 1.1371, 1.3905)`. Nothing else moved.

## 4. Shadow check now covers the MultiMeshes

**What was wrong.** `qa_356_cove_check.gd` checked shadows with `_mesh_nodes()`,
which collected only `MeshInstance3D`. The six `MultiMeshInstance3D` nodes
(`CoveRockShelves`, `CoveSeaRocks`, `CoveStrandDriftwood`, `CoveStrandWeed`,
`CoveStrandShells`, `CoveNetPoles`) were skipped, so the "casts no shadow"
check was vacuous for them.

**What changed.** Added `_geometry_nodes()` using `GeometryInstance3D`
(`MeshInstance3D` and `MultiMeshInstance3D` both inherit it, and `cast_shadow`
lives there). Each of the nine new nodes must have at least one geometry node
and every geometry node must have `cast_shadow == SHADOW_CASTING_SETTING_OFF`.
The probe prints what it covered:
`COVE356_SHADOW geometry_nodes=9 mesh_nodes=3 multimesh_nodes=6 all_shadow_off=true`.
The check message for the lighthouse now says "stays taller than every new
prop" (finding 5). Check count is unchanged.

**Evidence.** `qa_356_cove_check.gd`: **90 PASS / 0 FAIL, exit 0**; summary
`COVE356_CHECK objects=90 min_trail=3.33(CoveNetPoles) min_pick=2.91(CoveStrandShells/sparkle)
min_find=12.27(CoveNetPoles) min_portal=4.85(CoveRockShelves) min_other=5.92(CoveStrandWeed/friend)`.

Clean-tree suite log: `godot/build/qa/358-suite/qa_356_cove_check.log`
(90 PASS / 0 FAIL; see section 8). Direct run log before the suite:
`Temp/358/check/run.log`.

## 5. "Tallest thing" corrected

**What was wrong.** The 356 record called the lighthouse "the tallest thing".
It is taller than every new 356 prop, but pre-existing scene meshes reach
higher: `HourStars` 47.96 m, sky-static hills 19.5–24.5 m, the portal title
plane 11.6–11.9 m, and landmark-group meshes up to 13.63 m (the beacon beam is
hidden while unlit).

**What changed.** `docs/qa/356-cove.md` section 2 now says the lighthouse stays
the landmark and is taller than every new prop (top **7.74 m**, 7.737586,
against the tallest new prop **3.37 m**, 3.3725, margin 4.37 m), while
pre-existing sky, portal-title and beacon-beam meshes reach higher. The
`island_runtime.gd` comment and the check message were reworded the same way.
Lighthouse position `(0, 14)`, foot `0.5623` and top `7.737586` are unchanged;
no prop moved.

## 6. GLB rebuild wording corrected

**What was wrong.** The 356 record's table and credits could be read as saying
all nine GLBs rebuild byte for byte. The 357 audit rebuilt them twice: all nine
give identical geometry, vertex attributes, triangle sets and winding, and the
same file sizes and triangle counts, but only `cove-sea.glb` matches byte for
byte. The other eight differ byte-for-byte on each rebuild because Blender
repeats vary the triangle index order and tiny UV values (maximum UV delta
1.79e-7; no texture uses UVs).

**What changed.** Corrected wording, not the builder: `docs/qa/356-cove.md`
gained an explicit rebuild paragraph under the model table, and section 1's
shader hash carries the 358 note. The nine GLBs are **not** rebuilt or changed
in 358, so their real SHA-256, triangle and byte rows in `docs/qa/356-cove.md`,
`godot/ASSET_CREDITS.md` and `docs/licence-audit.md` stay as committed and
still match the files (total 5,814 triangles, 496,908 bytes; builder SHA-256
`e1fb6f68…` unchanged). Making the builder byte-deterministic was not done: it
would mean replacing Blender's join/export ordering with an explicit
deterministic re-index and UV quantisation, rebuilding all nine files and
refreshing every hash row; it is not needed for the game or the look.

## 7. Stills after 358

The five 1280×720 stills re-shot at the same stands with the new shader are in
`godot/build/qa/358-cove/stills/` (`qa_356_cove_views.gd`, 11/0). They show the
same bands and look: pale foam at the shore, bright shallow turquoise, teal to
deep blue, with one soft ripple wave. Mean RGB of sea-coloured pixels in the
top 250 rows on the look probe (`Temp/358/look3`, same process, N then C):

| Stand | 356 shader mean RGB | 358 shader mean RGB |
| --- | --- | --- |
| shore | 159, 208, 192 | 151, 202, 191 |
| strand east | 151, 208, 196 | 139, 201, 195 |
| strand west | 150, 208, 198 | 136, 199, 196 |

**Pixel counts against the 356 stills** (same metric as 357: a pixel counts as
changed if the sum of absolute RGB differences is over 24; 1280×720 = 921,600
pixels):

| Stand | 358 vs 356 before | 358 vs 356 after |
| --- | --- | --- |
| arrival | 8,743 (0.95%), bbox 143,258..1275,444 | 1,210 (0.13%), bbox 192,263..1271,425 |
| harbour | 20,322 (2.21%), bbox 42,40..1249,412 | 4,793 (0.52%), bbox 89,40..1233,398 |
| shore | 151,637 (16.45%), bbox 0,45..1279,464 | 95,405 (10.35%), bbox 0,45..1279,408 |
| strand east | 82,494 (8.95%), bbox 82,17..1279,406 | 68,291 (7.41%), bbox 82,17..1279,394 |
| strand west | 104,251 (11.31%), bbox 0,53..1106,408 | 81,022 (8.79%), bbox 5,53..1105,408 |

The 358 arrival still again changes only under 1% against 356 before and
0.13% against 356 after: I viewed it downscaled and it shows sky, hills,
the lighthouse and the lower harbour pieces only — **no sea band, foam line or
coast behind the lighthouse**; our 359 frozen probe measures a thin sea sliver
low on the east side (433 px, 0.05%). Harbour shows the rowboat, net poles and
thin distant sea slivers unchanged (0.52% against 356 after; our 359 probe
measures 4,304 px, 0.47%). Shore and both strand
stills show the sea bands, foam line and the single soft ripple; the change
against 356 after is the new shader's tone and ripple (10.35% / 7.41% / 8.79%).
(`Temp/358/pixdiff.ps1`; downscaled stills in `Temp/358/view/`.)

## 8. Gates and suite

- **Clean-tree full suite** on commit
  `4c6c374b3a050ad3c24d46e89b4c421a67a8949a` (tree clean; the only later
  commit is this record update): `powershell.exe -NoProfile
  -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out
  build/qa/358-suite`. `godot/build/qa/358-suite/suite-summary.txt`:
  `suite run 2026-12-16 11:45:43 UTC`, `commit=4c6c374...`,
  `tree=clean`, `entries=75`, `pass-lines=3459`, `fail-lines=0`, `exit=0`,
  `verdict=SUITE PASSED`. Recount of the 75 logs: **3,459 `^PASS`, 0
  `^FAIL`**, and 0 logs with `SCRIPT ERROR`. Subtotals: `art_style` **44/0**,
  `game_feel` **43/0**, `reachability` **128 checks / 0 failures**
  (`QA qa_327_reach: 128 check(s), 0 failure(s)`; the brief wrote 126/126 but
  the gate reports 128 checks / 0 failures — same as the 357 suite — and the
  suite total is the required 3,459), `bridge_cross` **8/0**,
  `ground_sites` **50/0**, `version_stamp` **9/0**.
- **Separate Cove check** on the same clean `4c6c374` tree (`qa.ps1 -Out
  build/qa/358-check -Scenario tools/qa/qa_356_cove_check.gd`):
  `qa_356_cove_check: 90 check(s), 0 failure(s)` — **90 PASS / 0 FAIL, exit
  0** (`godot/build/qa/358-check/qa_356_cove_check.log`), including
  `COVE356_SHADOW geometry_nodes=9 mesh_nodes=3 multimesh_nodes=6
  all_shadow_off=true`.
- **Crouch gate** on the same clean tree (`qa.ps1 -Out build/qa/358-crouch
  -Scenario tools/qa/qa_340_crouch.gd`): `qa_340_crouch: 94 check(s), 0
  failure(s)` — **94 PASS / 0 FAIL, exit 0**
  (`godot/build/qa/358-crouch/qa_340_crouch.log`).
- **Positions probe** (section 3): **11 checks / 0 failures, exit 0**, 199
  `POS356_*` lines, identical 0-line diff between the `f2750c8` extract and
  the 358 tree. It ran on the `6d8325d` tree; the runtime files it reads have
  not changed since `20f0da2`.
- `qa_356_cove_check` and `qa_340_crouch` are not suite entries (the 75-entry
  list is unchanged), so they ran with `-Scenario` on the same clean commit.
  `godot/VERSION` is still `godot-alpha.11.67`; no version, export or seal
  change.

## 9. Could not prove

- No child or human playtest and no numeric readability score. The look is one
  adult's read of 1280×720 stills; the 358 sea is darker than the 356 one on
  sea pixels — the 359 audit measured red 13–24% lower and green 7–9% lower,
  with 73–87% of sea pixels changed >24 (mean abs 18–21) — and its ripple is
  one wave direction instead of crossed waves; it still reads pale foam, bright
  turquoise and deep blue and still receives fog and exposure.
- No sea band or coast visible at the arrival or harbour stand: thin sea
  slivers remain (the 359 audit measured 433 px / 0.05% at arrival, 4,304 px /
  0.47% at harbour). This pass corrected the record instead of changing the
  terrain or water height. A different choice
  (raising water or opening the rise) was not built and was not tested; it
  would risk existing prop, station and walk-line heights.
- Perf: one host, one preset (Low), warm cache only, two stands, 180 frames per
  stand. No cold cache, High preset, GPU timer, profiler frame split or other
  hardware. The formal paired result covers 6 valid blocks; capped 60.5 Hz
  attempts are listed and excluded by the pre-registered cap rule, not counted
  as build times. The host's display refresh state can cap shore runs at
  60.5 Hz even with `vsync=0`, `max_fps=0`, the window focused and the panel
  reporting 120 Hz; the cause was not identified. The residual shore difference
  is +0.258 ms [0.044, 0.472], below its 0.291 ms 80% detectable floor, and is
  the rest of the 356 pass (one draw call for the sea plus the eight props),
  not the sea ring shader. The sea ring cost itself is recovered to within the
  cycling probe's noise (C − H mean 0.000 ms, 5 cycles).
- `StandardMaterial3D` unshaded and the new one-ripple shader are indistinguishable
  at this precision; the shader was kept to keep the ripple animation. No
  measurement separates one sine from zero sines on geometry alone.
- Shadow check covers the runtime `cast_shadow` property on all 9 new geometry
  nodes; it does not render a shadow map (the Low preset has no directional
  shadow maps, and the check does not test Medium/High where `VideoQuality`
  enables directional shadows).
- Position diff prints friend X/Z and definition Y; the existing idle bob on
  friend Y is not compared. No pixel-level occlusion or line-of-sight check.
- No export, packed build or seal was made or tested, by brief. No audio added
  or listened to. No version bump.
