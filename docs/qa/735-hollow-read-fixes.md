# Piece 735 - Hollow read fixes (11.128, no build)

> Corrected 2027-01-01 for the 736 audit's record low items: the draw-jitter example,
> the court-walk sentence, the `explorer.gd` line cites and the baseline camera height
> now match the logs (`docs/qa/736-audit-735.md` section 7; `docs/qa/737-hollow-camera-aim-fixes.md`).
> Piece 739 fixes one more quote in the draw paragraph (738 audit 6a.1): the dress-on
> minus dress-off delta is +3 in mid too; only wishing is +2 (`docs/qa/738-audit-737.md`).

Date: 2027-01-01 (UTC). Branch `godot-development`. Start HEAD
`dc129616fa1258356c749ee965358ca52ce20d69` = `origin/godot-development` (pull: already
up to date), tracked tree clean. The four Hollow low items from the 734 audit, in
player-feeling order. No VERSION change, no preset, no bar, no pin, no build and no export.
Product commit `e1b697ef3d57641fea176e3e1e801373cb18618b` (2 files, +35/-3 `explorer.gd`,
+15/-1 `island_runtime.gd`). All evidence is under `docs/qa/735/` (`scripts/`, `logs/`,
`suite/`, `before/`, `after/`); scratch trees and run folders are outside the repo under
`build/735-*`.

## 1. What changed and why

Product delta `dc12961..e1b697e` (no docs): **2 files**, both shared. Other zones' files
are byte-identical. No VERSION, preset, bar, pin, allowlist, test or suite list changed.
`git diff dc12961..e1b697e -- godot/VERSION godot/project.godot godot/export_presets.cfg
godot/tools tests data godot/data .github` is empty.

### 1a. Raised court orbs read in play (734 low 1; biggest)

`godot/world/adventure/island_runtime.gd` in `_add_hollow_dress_727()` (Hollow-only,
`id == "hollow"`), lines 833, 841-846, 847: under each of the six court orbs `Glow0..5`
(centre ground + 0.80 m, radius 0.12, material `#ffcf90`, unchanged) there is now a low
stone seat on the kerb top (`GlowSeat0..5`: 8-sided column, radius 0.16 m, height 0.05 m,
bottom +0.140 m = kerb top, top +0.190 m) and a thin stem (`GlowStem0..5`: 6-sided column,
radius 0.035 m, height 0.51 m, bottom +0.185 m inside the seat, top +0.695 m, 0.015 m
into the orb bottom at +0.680 m). Both reuse the dress group's existing court stone
material (`#bd9c9e`, the same `stone` material instance as the kerbs, flags and apron):
no new material, no new batch, no collider, no light, no shadow caster. The stem is the
same court colour as the kerb; its cylindrical shading and the lit seat top make the
0.54 m lift read. The orb height, size, count and material stay at the 731 values.

Declared cost (measured, `after-731-world*.log` against `before-731-world.log`):
**+1008 triangles** in the Hollow dress (12 columns, 6 x 168 tris); rendered primitives
+1008 in all five Hollow views; bodies 198, camera occluders 122, lights 9,
shadow casters 306, moon solids 6, dress batches 3, dress bodies/lights/shadow 0/0/0:
all unchanged from before (bodies and occluders stay at the 731 pin). Static draw drivers per view (nodes, surfaces, instances, materials,
material keys) are identical before and after in all five views. Draw calls (6-frame
average) stay at the 731 numbers 374 / 161 / 214 / 275 / 393: the 4 after runs read
214/215/214/214 (observatory) and 275/277/275/277 (wishing); the 3 kept before logs all
read 214 and 275. The +/-2 average jitter is run-to-run, not a new draw node: the 736
audit's own second run on the clean clone read 372/121/214/275/392 (the mid view moved
40 draws with identical code), so draws are not stable at +-2 in every view. The
conclusion holds: there is no new draw node or material, `HollowDressBatch*` is still 3,
and the dress-on minus dress-off draw delta is the same in both trees (736 audit: +3 in
arrival/mid/observatory/path and +2 in wishing only (738 audit 6a.1; this piece's own world
logs all read +3/+3/+3/+2/+3).

Geometry (`before-fixes.log`, `after-fixes.log`; dress pieces 44 -> 56):
`Glow0..5` orb bottom +0.680 / top +0.920 (unchanged); every `GlowSeat` bottom +0.140,
top +0.190; every `GlowStem` bottom +0.185, top +0.695; shadow 0 on all 12; material
`#bd9c9e`; dress bodies 0, lights 0, shadow casters 0, material instances 3. No piece is
below ground or at foot level (lowest new piece bottom +0.140 m = the existing kerb top).
The stem sits at the kerb centre inside the ring. The 731 court walks
(`wish_court_from_path`, `wish_court_from_east`) still read 0 inside-foot frames, but
they do not watch the new seats or stems (the 731 watch list is `Moon*`, `MoonFoot*`,
`Flag*` only). No collider was added: the seats and stems sit on the outer court ring
kerbs, and a child who walks round to the outer side of the ring can clip the 0.19 m
seat and the 0.51 m stem (open low item; 736 audit low 1).

### 1b. Inside-box moon aim facing test (734 low 2)

`godot/player/explorer.gd` lines 381-391 (const block), 2037 (condition) and
2044-2048 (`_faces_inside_target`) at commit `e1b697e`: the opt-in
`inside_reachable` path (`_inside_zap_target()`) now returns the target only when
`_faces_inside_target()` is true: the camera's real forward direction (`-camera.global_basis.z`,
not the child's head) must be within **20 degrees** (`INSIDE_FACING_COS = 0.9396926`) of
the direction from the camera to the target centre. The third-person branch where the
camera centre ray itself hits the target box is unchanged: there the reticle is on the
target. Only the inside-box fallback (third person empty camera ray, first person eye
inside the box) gets the test. The 6.21 m box and 16.00 m reach are unchanged; only the
moon sets `inside_reachable`.

Measured (`before-aim.log` on the clean 11.128 tree `dc12961`, `after-aim.log` on this
tree; probe 735 aim, 34 checks): **before 8 failures, after 0 failures**. Before, the
away/side cases still fired the moon wonder and set the 8 s cooldown:
3 third-person 180-degree cases at camera angle 25.0 / 38.4 / 50.5 deg and 5 first-person
cases at 90.0-151.5 deg (the sixth away case, `arc190` first person 180 deg, hit the
Hourglass and fired `hour-dawn`, not the moon, before and after). After, all 9 away/side
cases fire nothing (moon line absent, `wonder_cooldown` stays 0); the 6 aimed controls at
the same stands (camera angle 0.0-0.8 deg) fire the moon. The unchanged 731 probe
(`probe_731.gd` aim, 16 approaches: walked_stand, arc150/170/190/210/230, lane_north,
far_outside in third and first person) reads **16 of 16 `wonder_fired=true`,
`hollow-wonder-moon`, 3 checks 0 failures before and after** (`before-731-aim.log`,
`after-731-aim.log`). No probe or check was weakened: `probe_731.gd` is byte-unchanged;
the away cases are new in `probe_735.gd`.

### 1c. Solid moon stones no longer push the chase and eye cameras (734 low 3)

`godot/world/adventure/island_runtime.gd` lines 794-796: each `MoonSolid0..5` body joins
the group `camera_ignored_solids` (layer 1, mask 0, no occluder meta, unchanged).
`godot/player/explorer.gd` lines 381-385, 1535, 1543, 2240, 2311-2320: the chase camera
cast (`_update_chase_camera` -> `chase_camera_safe_fraction`) and the first-person eye
resolve (`_resolve_camera_collision`) now build their exclude list with `_camera_exclude()`:
the child's own RID plus every body in `camera_ignored_solids`. The group is empty in
every other zone, so their camera queries are byte-identical. The stones stay solid for
the walking capsule (mask layer 1) and still block the aim ray (mask 3); no collider was
added, removed or moved.

Measured (`before-camera.log`, `after-camera.log`; chase camera settled, 18 frames):
- `lane_north` (10.0, 26.4) aimed at the moon target: before cam `(10.67, 0.15, 27.81)`,
  cam-to-head **1.59 m**, `cam_safe=0.355`, `blocked=true`, camera centre ray hit the
  moon target at **0.67 m**; after cam `(11.88, 0.71, 30.36)`, cam-to-head **4.47 m**
  (full boom), `cam_safe=1.000`, `blocked=false`, camera angle to target **0.5 deg**
  (was 12.0), camera centre ray hit at **3.38 m**. The x/z `(11.88, 30.36)` matches the
  732 audit's pre-731 baseline `(11.88, 30.38)` and the 3.38 m distance it measured; the
  y is 0.71 in this chase log and 0.60 in the 731 aim-log reading `(11.88, 0.60, 30.38)`
  (settle difference between the two probes).
- `arc150` (already full boom): unchanged, cam `(3.71, 0.71, 26.86)`, 4.47 m,
  `blocked=false`, angle 0.5 deg.
- `south_of_Moon3` boom crossing Moon3: before **0.70 m**, `cam_safe=0.156`,
  `blocked=true`; after **4.47 m**, `cam_safe=1.000`, `blocked=false`, cam
  `(15.44, 1.70, 28.20)`.
- `south_of_Moon0` boom crossing Moon0: before **0.78 m**, `cam_safe=0.174`,
  `blocked=true`; after **4.47 m**, `cam_safe=1.000`, `blocked=false`, cam
  `(9.48, 2.09, 20.40)`.
- Eye camera rule (`_resolve_camera_collision`, eye placed 0.68 m from the Moon0 axis,
  0.05 m inside the 0.56 m stone collider, direct 4-iteration resolve): before
  **push 0.096 m** (camera ended 0.78 m from the axis); after **push 0.000 m** (camera
  stays at 0.68 m). Live first person at 0.75 m from the axis: the 0.33 m body capsule
  pushes the child out to 0.86-0.87 m before the eye runs, so the 0.17 m eye sphere
  stays clear of the stone in normal play (min child-centre distance 0.89 m vs 0.73 m
  contact); the direct probe overlaps the eye to exercise the rule.
- Walks unchanged (`before-731-walks.log`, `after-731-walks.log`): all 16 walks
  (6 through-stone, 10 lane/court/approach) read `inside_foot_frames=0`, `holes=0`,
  `below=0`, `min_clear=0.02`, same `reached` and `max_stall` as before. The stones are
  still solid for the child.

### 1d. First-person per-frame point query (734 low 4): measured, left alone

`_inside_zap_target()` runs every aim tick in first person when no target is under the
reticle, in every zone. Probe 735 query mode (`before-query.log`, `after-query.log`;
2000 direct calls each, first person, no target under the reticle, 60 Hz estimate):

| Zone / spot | before avg | before per frame at 60 Hz | after avg | after per frame at 60 Hz |
| --- | ---: | ---: | ---: | ---: |
| Hollow path | 3.48 us | 0.0035 ms | 1.96 us | 0.0020 ms |
| Hollow court | 2.33 us | 0.0023 ms | 2.25 us | 0.0022 ms |
| Meadow hub | 2.17 us | 0.0022 ms | 1.82 us | 0.0018 ms |

The same function on the same machine reads 1.8-3.5 us per call (0.002-0.004 ms per
frame at 60 Hz, 0.01-0.02 % of a 16.67 ms frame) and the two runs differ by up to 1.5 us
with no code change. The saving from restricting or caching the query is therefore far
inside frame-time run noise (seat readings vary by 0.01-0.03 ms between runs), so per
the rule **the query was left alone**: item 4 has no product change and adds no risk.
`explorer.gd`'s only changes are the item 2 facing test and the item 3 camera exclude.

## 2. Focused checks

- `tests/slice_smoke.gd`: exit 0, **20 PASS / 0 FAIL**, `Slice smoke: 0 failure(s)`
  (`logs/focused-slice.log`).
- `tools/qa/qa_445_look_cuts_3.gd`: exit 0, **28 PASS / 0 FAIL**, Hollow scatter pins
  unchanged (grass 3011, flowers 414/414, shrubs 9, rocks 18, mushrooms 7/7, petals 43,
  blossoms 3, flies 11), material instances 195, lights path 5 / lanterns 4 / bells 3,
  court 5 pavers batched into 1 draw (`logs/focused-look_cuts_3.log`).
- Probes before and after (`docs/qa/735/logs/`): `before-aim.log` 34 checks / 8 failures
  (the 8 expected away-facing moon fires) vs `after-aim.log` 34 / 0; `before-fixes.log`
  11 / 1 (expected: no seat/stem on the before tree) vs `after-fixes.log` 29 / 0;
  `before-camera.log` and `after-camera.log` 3 / 0; `before-query.log` and
  `after-query.log` 3 / 0; `before-731-aim.log` and `after-731-aim.log` 3 / 0 with
  16/16 fires; `before-731-walks.log` and `after-731-walks.log` 16/16 walks with
  0 inside-foot frames; `before-731-world.log`/`before-731-world2.log`/`before-731-world3.log`
  and `after-731-world.log`/`after-731-world2.log`/`after-731-world3.log`/`after-731-world4.log`.
- No check that can never pass was found. The before-state failures are the two
  expected "fix not present yet" checks; there are no moved bars, pins or tolerances.

## 3. Full suite on this tree

`docs/qa/735/scripts/suite-735.sh`: `run_suite.sh` on this tree at `e1b697e`
(`godot-alpha.11.128`), `QA_LOG_DIR=docs/qa/735/suite`, no `-Fast`, no threshold touched.

Ran 2027-01-01 08:27:47 UTC - 09:20:13 UTC (52 min 26 s). Tracked dirty 0 before and
0 after (`logs/suite-start.txt`).

```
suite run 2027-01-01 09:20:13 UTC
commit=e1b697ef3d57641fea176e3e1e801373cb18618b
tree=dirty
entries=127
pass-lines=5346
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Console: 127 `ok` lines, 0 `FAIL` lines. All 127 entry logs kept in `docs/qa/735/suite/`
(5,346 lines starting `PASS`, 0 starting `FAIL`; the 2 `ERROR: FAIL` lines are the suite's
own loud-crash fixture `guard_fixture.log`, `ok guard_fixture (expected loud crash:
exit=1 failures=2)` as in 734). No flake, no rerun. `tree=dirty` in the summary is the
untracked QA evidence (`docs/qa/735/` and pre-existing untracked logs/uid files); the
tracked tree was clean before and after (`logs/suite-start.txt`). Gate `roll_stand`
(`docs/qa/735/suite/roll_stand.log`): `COST688 frames_seat frames=195 vsync_off=1
before_mean_ms=16.56 lit_frame_ms=16.36 after_mean_ms=16.68 p95_ms=17.18 max_ms=18.10
over_22_2=0`. Logs `docs/qa/735/logs/suite-console.log`, `suite-summary.txt`,
`suite-start-utc.txt`, `suite-end-utc.txt`, `suite-exit.txt`.

## 4. Seat frame time - 3 runs

`docs/qa/735/scripts/cost-735.sh`: `qa_roll_stand` (windowed 1280x720 D3D12) on this tree
at `e1b697e`, alone on the GPU, fresh data root and out dir per run. No ceiling or bar
raised; bar 16.66 / 16.66 / 16.67 ms.

| run | `after_mean_ms` | against bar | p95 | max | `over_22_2` | frames | PASS/FAIL | sec |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- | ---: |
| 1 | **16.76** | +0.10 | 17.02 | 19.24 | 0 | 270 | 116 / 0 | 175 |
| 2 | **16.70** | +0.04 | 17.25 | 17.58 | 0 | 195 | 116 / 0 | 194 |
| 3 | **16.68** | +0.01 | 17.14 | 17.54 | 0 | 195 | 116 / 0 | 206 |

All three runs: exit 0, `ROLL688 mesh draws=9 tris=1460 materials=3`, `vsync_off=1`.
`before_mean_ms` 10.45 / 16.53 / 16.52; `lit_frame_ms` 16.85 / 16.61 / 16.69; `COST688`
view pairs `add_draws` 5.58 / 9.08 / 5.67, `add_prims` 671.5 / 1621.0 / 636.0 (sampling,
not a pass bar). No ceiling or bar was raised and no run was rerun. Run 1 reads +0.10 ms
above its 16.66 ms bar (p95 17.02, max 19.24, `over_22_2=0`, 270 frame samples); run 2 is
+0.04 ms and run 3 +0.01 ms. The three-run spread is 0.08 ms, and the 735 product change
touches no Grove file or object (the +1008 triangles are Hollow dress only), so run 1's
+0.10 ms sits at the edge of run noise rather than below the 0.10 ms band the audits
quoted; it is reported as measured. Logs `docs/qa/735/logs/seat-{1,2,3}.log`,
`seat-summary.txt`.

## 5. Stills (`docs/qa/735/{before,after}/`)

12 PNG, 1280x720 RGB 8-bit, windowed D3D12 on this tree, HUD hidden, from
`docs/qa/735/scripts/probe_735.gd` stills mode (`before-stills.log`, `after-stills.log`,
3 checks 0 failures each). Day = `low-tide`, noon = `green-noon`. All 12 were viewed
(900 px wide JPEG previews).

| files | stand -> look | what I see |
| --- | --- | --- |
| `735-{before,after}-court-path-{day,noon}.png` | first person on the path `(0.8, 14.6)` -> orb `(5.59, ground+0.80, 13.39)` | before: two pale-yellow orbs float above the pink kerb slabs with a visible gap; after: each orb stands on a thin court-stone stem rising from a round seat on its kerb slab. Day and noon. |
| `735-{before,after}-court-approach-{day,noon}.png` | first person player height `(4.1, 15.5)` -> orb `(5.59, ground+0.80, 13.39)` (2.7 m) | before: the orb is a ball hanging in air over the pink slab; after: the seat ring on the slab, the stem and the orb read as one post-and-light, 0.54 m above the kerb. The closest, clearest view. |
| `735-{before,after}-moonstone-approach-{day,noon}.png` | third person `(10.0, 26.4)` -> moon target `(10.0, 1.65, 24.08)` (`lane_north`) | before: boom pulled in to 1.59 m, child huge, the camera crowded against the north moon stone at the right; after: full 4.47 m boom, the lane view of the stones, dome and orbit rings opens up. Day and noon. |

These are scripted stills from the running game, not a human look. The court-path view
is a first-person path view (the chase boom puts the court orbs too small in frame); the
approach view is player height 1.42 m. Not taken: motion, other times of day, other
distances.

## 6. Not proven

- **No human play.** Nobody looked at these stills in motion or played 11.128 plus 735;
  all numbers and pictures are scripted with Dummy audio.
- **No physical gamepad, touch, ROG Ally or handheld run.** No thermal, 4K or mobile run.
- **No rendered Hollow frame-time measurement.** The +1008 triangles / primitives are
  draw work (counted in `QA731 stats`), not a measured Hollow frame time; `COST688` covers
  the Grove stand seat window and pair only.
- **Dummy audio everywhere.** Nobody heard the moon wonder or any line.
- **Away/side-facing third-person 90 degrees is not an away case** in the probe: turning
  the child 90 deg can swing the chase boom so the camera centre ray lands on the target
  box, and that is the normal reticle-on-target path (unchanged). The tested away cases
  are third-person 180 deg (camera ray empty) and first-person 180/90 deg (eye inside the
  box, ray empty).
- **Eye camera overlap is exercised by direct call**, not live play: the 0.33 m body
  capsule keeps the 0.17 m eye sphere 0.16 m clear of the moon stone collider on the
  ground, so live frames read 0 push before and after; only the direct resolve at 0.68 m
  from the axis shows the 0.096 -> 0.000 m change.
- **Item 4 is unmeasured in a full frame**, only the per-call cost of
  `_inside_zap_target()` (1.8-3.5 us, 0.002-0.004 ms/frame) was measured; it is left
  unchanged as noise-level.
- **Open items carried:** the raised hoop has no collider (700); the lit hoop at noon
  clips red on the ridge (703); the Peaks crystal at `(-12.6, 5.6)` is blocked by a
  scatter tree (706); `qa_362_words_check` (59/1) and `qa_366_falls_check` (52/4) are
  outside `run_suite.sh`; perch rail and vane have no collider; a hard kill inside the
  1.5 s save delay loses the seat flag (693); the remaining 734 record/wording low items
  (shapes not measured by the pack probe, incomplete carried list, pre-final draft copy
  in the shipped 11.128 folder/zip, GL boot version line, still run variation) are
  unchanged and outside this piece.
- **No build or export:** this piece changed source only; no EXE, zip or Desktop folder
  was made or checked.
