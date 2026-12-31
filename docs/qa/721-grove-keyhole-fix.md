# 721 — Grove keyhole moved back north (720 must-fix) and StopTufts rings around the Grove stops

Date: 31 December 2026.
Branch: `godot-development`. Start HEAD `1d0bdd3` (= origin, the 720 audit
record) after `git pull --ff-only`: already up to date; tracked tree clean
(pre-existing untracked foreign files remain unstaged; `docs/qa/720-audit-719.md`
was not edited or committed by this piece). Product commit `970a298`. Version
`godot-alpha.11.125` unchanged. No QA bar, tolerance, check, gate, script list,
build, export, seal or Desktop copy was changed. Two product files only:
`godot/world/adventure/island_runtime.gd` (`_add_meadow_answer`, called only
inside `if id == "grove"`) and `godot/world/adventure/grove_story.gd` (new
`_build_stop_tufts`, called from `_build_clearing_cover`).
`godot/world/storybook_scenery.gd` was **not touched**: `ZONE_FLOW["grove"]`
stays grass 0.16 / flowers 0.16 exactly as 719 left it.

## 1. Keyhole moved back north — the 720 must-fix

720 found `qa_meadow_route` (in `godot/tools/qa/run_suite.sh`) red on `86790aa`:
`The light waits where the child lands`, 3D landing gap 10.03 m against the
`< 10.0` bar, because 719 moved the keyhole south to z 22.60. No bar was
changed.

- `_add_meadow_answer()`: offset `arrival + Vector3(-2.8, 0.0, -4.4)` ->
  `arrival + Vector3(-2.8, 0.0, -4.2)`. With the hoop's 5.0 m forward offset
  the hoop point moves from `(-2.800, 2.100, 22.600)` to
  `(-2.800, 2.100, 22.800)`. `x` stays -2.800; `KEYHOLE_X` and the `qa_444`
  pinned range (x in [-2.85, -2.75], axis >= 2.5, spawn < 10.0) were not
  touched.

Own windowed probe `docs/qa/721/scripts/probe_721.gd` (D3D12, AMD Radeon,
1280x720 request, fresh data root; `docs/qa/721/logs/probe-721-before.log`
taken on `1d0bdd3` with the two product files stashed, `probe-721-after.log`
on the fixed tree):

| Keyhole measure | Before (`86790aa`) | After (`970a298`) |
| --- | ---: | ---: |
| Hoop point `answer.point()` (x, y, z) | (-2.800, 2.100, 22.600) | **(-2.800, 2.100, 22.800)** |
| Arriving child `explorer.global_position` | (0.000, -0.080, 32.000) | (0.000, -0.080, 32.000) |
| **3D gap to landing spot** | **10.047 m** | **9.861 m** |
| 3D gap to `definition.spawn` (0, -0.100, 32) | 10.052 m | 9.865 m |
| 2D spawn distance (`qa_444`) | 9.808 m | 9.617 m |
| Distance to arrival axis (spawn -> arch) | 2.800 m | 2.800 m |
| Distance to the bowed S-trail (probe model) | 2.373 m | 2.272 m |
| Keyhole colliders (bodies) | 0 | 0 |

Probe checks: before **7 checks / 1 failure** (the 3D gap under 10 m check,
10.047 m), after **10 checks / 0 failures** (adds StopTufts ring and grounding
checks). `qa_meadow_route` on the fixed tree: **39 PASS / 0 FAIL**,
`ROUTE_ANSWER arrive=(0.0, 0.0, 32.0) spot=(-3.0, 2.0, 23.0) gap=9.9
screen=true clear=true`.

## 2. StopTufts — a tuft ring around each Grove station/puzzle stop

The 720 audit's stop still (`docs/qa/719/after/719-after-stop-day.png`, the 719
"stop" probe view at station `grove-b`) read close to plain underfoot, and the
same held at `grove-sun`. Fix: `GroveStory._build_stop_tufts()` builds its own
`MultiMeshInstance3D` named **`StopTufts`** right after `ClearingTufts` in
`_build_clearing_cover()` (after the shared `StorybookScenery` scatter is built
and after the same physics frame):

- **36 fixed-offset tufts per stop, 7 stops = 252 tufts.** Stops are every
  Grove station and puzzle from `content.json`: `grove-b` (-24, 22), `grove-f`
  (17, 12), `grove-sun` (-4, -10), `grove-m` (24, -22), `grove-cat` (-24, -26),
  `grove-bramble` (31.61, 14.05), `grove-sounds` (-7.06, -35.29).
- Ring 4.0 to 6.0 m around each stop: evenly spaced angles (staggered by half
  a step) plus a fixed seed (`20261231`) local RNG inside this function only;
  the shared scatter RNG and the `ClearingTufts` RNG (seed 20261203) are not
  drawn from. Same blade tuft mesh and colours as `ClearingTufts`.
- **No collider** (no StaticBody3D added). Grounded with `_ground(x, z) + 0.01`.
- `ClearingTufts` stays 150 (the 444 bar 140..160), and the global Grove grass
  flow stays 0.16.

Probe lines (`QA721 stop_ring` / `QA721 stop_tufts`, after):

| Stop | at | tufts | nearest m | furthest m |
| --- | --- | ---: | ---: | ---: |
| `grove-b` | (-24.00, 22.00) | 36 | 4.01 | 5.94 |
| `grove-f` | (17.00, 12.00) | 36 | 4.04 | 5.96 |
| `grove-sun` | (-4.00, -10.00) | 36 | 4.04 | 5.92 |
| `grove-m` | (24.00, -22.00) | 36 | 4.08 | 5.96 |
| `grove-cat` | (-24.00, -26.00) | 36 | 4.06 | 5.97 |
| `grove-bramble` | (31.61, 14.05) | 36 | 4.16 | 6.00 |
| `grove-sounds` | (-7.06, -35.29) | 36 | 4.08 | 5.95 |
| **all** | | **252** | **4.01** | **6.00** |

Ground gap of all 252 tufts: **+0.010 to +0.010 m** (mesh bottom above the
terrain; `worst_at=grove-b@(-19.5,22.2)`).

## 3. Scatter, props, trees and colliders did not move

Own probe before/after (`QA721 dress`, `QA721 solids`, `SOLID721` lines):

| Item | 86790aa | 970a298 |
| --- | ---: | ---: |
| `ScatterGrass` | 2,370 | 2,370 |
| `ScatterFlowerStems` / `Heads` | 407 / 407 | 407 / 407 |
| `ScatterShrubs` / `Rocks` / `Trees` | 16 / 21 / 26 | 16 / 21 / 26 |
| `ScatterBlossoms` / `Clouds` | 4 / 56 | 4 / 56 |
| `RidgeNear` / `RidgeFar` / fireflies | 20 / 24 / 20 | 20 / 24 / 20 |
| `ClearingTufts` / `GroveStorycaps` / `GroveEdges` | 150 / 11 / absent | 150 / 11 / absent |
| `StopTufts` | 0 (no node) | **252** |
| StaticBody3D (non-terrain) total | 108 | 108 |

- Categories identical: `scatter=29, prop=6, target=56, glide=14, pot=3`
  (35 prop-like solids).
- Normalised `SOLID721` diff before vs after: **0 changes** to scatter, prop,
  glide or pot colliders; the only differing rows are target y wobble of
  ±0.01 m on 34 target bodies (the same run-to-run wobble 720 noted in 719's
  logs).
- `qa_444` (after, 24/0) still reports `guardian x=-7.40 axis=7.40`,
  `keyhole x=-2.80 axis=2.80 spawn=9.62`, `edges=false`, `tufts=150`; the only
  lines that differ from 719's after log are the keyhole spawn 9.81 -> 9.62
  and its pass text 9.8 -> 9.6 m.
- The 719 probe re-run on the fixed tree (`docs/qa/721/logs/probe-719-after-721tree.log`,
  `bash docs/qa/719/scripts/run-719.sh after`; the tracked 719 stills/logs were
  restored with `git checkout -- docs/qa/719` afterwards): **51 checks / 0
  failures**. Its `QA719 dress`, `QA719 stops`, `QA719 ground`, `QA719 overlap`,
  `QA719 pickups_clear` and `QA719 world` lines are identical to 719's kept
  after log; `SOLID719` differs on one target gap (0.42 -> 0.43);
  `keyhole=(-2.80,22.80,2.10) k_axis=2.80 k_spawn=9.62 k_route=2.27 k_bodies=0`.
- **Other zones byte-identical:** `git diff 1d0bdd3 970a298 -- godot/world/storybook_scenery.gd`
  is empty; only the two Grove-only product edits above exist. `qa_493`
  `FLOWGUARD` line sets for all 7 zones are identical between the 86790aa run
  (`docs/qa/719/logs/focused-after-zone_flow.log`) and the 970a298 run
  (`docs/qa/721/logs/focused-after-zone_flow.log`), diff 0 lines.

## 4. Full regression suite (`godot/tools/qa/run_suite.sh`)

Run on the live fixed tree at commit `970a298` with the repo's Windows engine
(`docs/qa/721/scripts/run-suite-721.sh`, logs in `build/qa-721/`, output kept
at `docs/qa/721/logs/suite-after.log`).

Two full runs on `970a298811a25757474923dded043e745ef6746a` completed with
the same totals (run 1: 09:03-09:57 UTC in `build/qa-721/`; run 2:
09:55-10:49 UTC in `build/qa-721-full/`, the log kept at
`docs/qa/721/logs/suite-after.log` and the summary at
`docs/qa/721/logs/suite-summary.txt`):

```
suite run 2026-12-31 10:49:01 UTC
commit=970a298811a25757474923dded043e745ef6746a
tree=dirty
entries=127
pass-lines=5346
fail-lines=0
exit=0
verdict=SUITE PASSED
```

- **Entries 127 / pass-lines 5,346 / fail-lines 0 / `SUITE_EXIT=0` /
  `SUITE PASSED`.** 127 `ok` lines, 0 `FAIL` lines. The only log with an
  expected failure line is `guard_fixture` (expected loud crash, exit 1).
- `qa_meadow_route` (the 720 must-fix, `run_suite.sh` line 39):
  `ok   meadow_route (0 failures)`; its log says 39 PASS / 0 FAIL,
  `ROUTE_ANSWER arrive=(0.0, 0.0, 32.0) spot=(-3.0, 2.0, 23.0) gap=9.9`.
- The three slow full tests (`--fixed-fps 60`) are included and pass:
  `ok   adventure`, `ok   quest`, `ok   quest_campaign` (0 failures each).
- `tree=dirty` in the summary comes from pre-existing untracked files inside
  `godot/` (the `.uid` files listed before this piece); the tracked tree was
  clean at `970a298` and no bar, tolerance, check or script list was edited.
  Run 2 also had the untracked 721 log/script files in the tree.

## 5. Focused probes — after (`docs/qa/721/logs/focused-after-*.log`)

Same 16 probes 719 ran, plus `qa_meadow_route`. Headless, fresh data root each.

| Probe | exit | PASS / FAIL | Note |
| --- | ---: | --- | --- |
| `qa_441_look_cuts` | 0 | 37 / 0 | |
| `qa_443_words_landmarks` | 0 | 49 / 0 | |
| `qa_444_look_cuts_2` | 0 | 24 / 0 | keyhole spawn 9.62; only diff vs 719 after |
| `qa_meadow_route` | 0 | **39 / 0** | 720 must-fix; `gap=9.9` (was 38 / 1 on 86790aa) |
| `qa_362_words_check` | 1 | 59 / 1 | pre-existing `WordsStoryArch adds no collider`, unchanged |
| `qa_366_falls_check` | 1 | 52 / 4 | 4 pre-existing failures, unchanged |
| `qa_611_windperch` | 0 | 40 / 0 | |
| `qa_493_zone_flow` | 0 | 7 checks / 0 | `FLOWGUARD zone=grove line=31.4 m checked=28.0 m samples=57 blocked=0`; all 7 zones identical to 86790aa |
| `collision_smoke` | 0 | 103 / 0 | |
| `island_hours_smoke` | 0 | 290 / 0 | |
| `qa_ground_sites` | 0 | 50 / 0 | guardian hit still `GuardianBody`; `GroveStorycaps` 11 |
| `qa_crown_density` | 0 | 8 / 0 | |
| `collision_audit` | 0 | 0 failure(s) | |
| `qa_village_stalls` | 0 | 18 / 0 | |
| `qa_path_lanterns` | 0 | 7 / 0 | `posts=4 lit=3` |
| `qa_490_hub_guard` | 0 | 39 checks / 0 | |
| `first_sixty_smoke` | 0 | 23 / 0 | `reached=30/40 interactions=26 per_minute=26.0 max_gap=3.3` |

Every probe except `qa_444` matches the 719 after log's PASS/FAIL/FAIL-text
line set with 0 differing lines after normalising auto node ids; `qa_444`
differs only on the two keyhole spawn lines above. `qa_362` (1) and `qa_366`
(4) are pre-existing, are not in `run_suite.sh`, and were not fixed here.

## 6. Smoke set — after (`docs/qa/721/logs/smoke-after-*.log`)

| Run | exit | PASS / FAIL | Note |
| --- | ---: | --- | --- |
| `qa_roll_stand` windowed | 0 | 116 / 0 | `ROLL688 mesh draws=9 tris=1460 materials=3`; `COST688 frames_seat frames=195 before_mean_ms=16.52 lit_frame_ms=16.77 after_mean_ms=16.68 p95_ms=17.09 max_ms=17.23 over_22_2=0`; `COST688 view pairs=12 add_draws=5.75 add_prims=666.0` (noisy on this window, as 720 showed) |
| `qa_roll_stand` headless | 0 | 108 / 0 | `ROLL688 mesh draws=9 tris=1460 materials=3` |
| `qa_third_person` windowed | 0 | 56 / 0 | |
| `qa_third_person` headless | 0 | 54 / 0 | |
| boot `--qa-build-170` windowed | 0 | 38 / 0 | `BUILD170_EXPORT ok=true` |
| boot `--qa-build-170` headless | 0 | 37 / 0 | `BUILD170_EXPORT ok=true` |
| `qa_feel` windowed | 0 | 13 / 0 | |
| `qa_492_hit_miss_guard` headless | 0 | 36 checks / 0 | |

No frame-time claim: the seat window mean stays 16.68 ms (16.67 ms in 720's
audit), 0 frames over 22.2 ms.

## 7. Stills — 12 files in `docs/qa/721/{before,after}/`, all viewed

- `721-<tag>-arrival-{day,noon}.png`: child at (0, 30) looking at the lane.
  The gold keyhole hoop stays at the left edge of the lane (x -2.8 pinned by
  `qa_444`) and moves 0.2 m further north/away; the guardian, bunnies, arch,
  lane and thin meadow read the same. Day and noon both viewed.
- `721-<tag>-stop-{day,noon}.png`: the 719 "stop" probe view (child at
  (-19, 22) looking at station `grove-b` at (-24, 22)), so it compares with
  the 720 audit still. Before: mostly plain dark green around the station
  with a few scattered blades. After: the 4-6 m tuft ring is visible as
  clumps around the station (left of the signpost, along the path margin,
  right of the child), not bald and not crowded.
- `721-<tag>-sun-{day,noon}.png`: a `grove-sun` stop view (child at (-4, -4)
  looking at the station at (-4, -10)). Before: plain green in front of the
  sun-sign platform with the three letter pads. After: tuft ring visible
  around the platform (left of the signpost, by the tree, near the pads on
  the right), letter pads and arch unchanged.

## 8. Proven, trusted, not proven

- **Proved with own runs/commands:** keyhole point, 3D landing gap 10.047 ->
  9.861 m, 2D spawn 9.808 -> 9.617 m, axis 2.800 m, bowed-route 2.373 ->
  2.272 m, 0 bodies; `qa_meadow_route` 39/0 gap 9.9; `qa_444` 24/0; 719 probe
  51/0 on the fixed tree; 721 probe 10/0 after (7/1 before); StopTufts 252
  (36 x 7 stops) in rings 4.01-6.00 m, gap +0.010 m; scatter family counts,
  solid categories and the normalised solid list unchanged from `86790aa`
  apart from the 34 target y wobble rows; other zones' `qa_493` lines
  identical; the 16-probe focused set and the 8-run smoke set after; full
  `run_suite.sh` totals (section 4); all 12 stills at 960 px.
- **Trusted:** 720's before figure for `qa_meadow_route` (38/1 on `86790aa`)
  was not re-run here; the fixed-tree run is 39/0. The bow of the S-trail is
  the probe's 65-sample model, as in 719.
- **Not proven / needs a human:** a child or human look at the rings in motion
  and at the other 5 stops' camera angles (stills cover arrival, `grove-b`
  stop view and `grove-sun` only); frame time at the Grove probe cameras; no
  export, build, seal or Desktop copy was run or touched; one machine, one
  renderer (D3D12, AMD Radeon Graphics, Dummy audio, 1280x720 request), dawn
  and green-noon only. `run_suite.sh` writes `tree=clean` only when its
  `git status --porcelain` is empty inside `godot/`; the pre-existing untracked
  `.uid` files keep it reading `tree=dirty` here, as before.
