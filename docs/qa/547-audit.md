# Piece 547 — independent audit of the tree before build 11.92

23 December 2026. Branch `godot-development`, start HEAD `19236de991e17983d1613bfdafcb4e7346189aeb`
(pulled, `git status` clean). No game code, scene, test, probe, prompt or version was edited in this
piece. No export, no build stamp. Only this record and the handoff/state entries were written.

## Verdict: **GO for the 11.92 Windows build**

The game code at `86c7122` (identical to HEAD for every game file; HEAD only adds docs) passes the full
98-entry suite on a clean tree (98 entries, 4,624 pass lines, 0 fail lines, exit 0), `godot/VERSION` and
`project.godot` stay `godot-alpha.11.75`, the tree is clean and has no 11.92 stamp. I found **one real
low-severity defect in the new press-tolerance code** (two rapid presses can zap a persistent target
twice; see D1) and **several false numbers/claims in the 545/546 records** (see F1–F8). Neither changes
the built binary; D1 is my recommendation to fix in the next piece, and the record numbers should be
corrected there too. The owner decides whether to build now with D1 open or hold for the small fix.

---

## 1. Diffs for 545 and 546; claims checked against code

Read: `git diff a5b6f3d 0af356a -- godot/player/explorer.gd`; `git diff a5b6f3d e8d5c9f -- godot/ui/hud.gd
godot/world/meadow.gd`; `git diff a5b6f3d 858850a -- godot/world/adventure/island_runtime.gd`;
`git diff 858850a 86c7122 -- godot/world/adventure/island_runtime.gd`;
`git show --stat` of `b681d0f c5dc1ee 1d55049 0af356a e8d5c9f 86c7122`; the 545/546 records; the logs under
`godot/build/qa/545-*`, `build/qa/546-*`.

### Press tolerance (`godot/player/explorer.gd`)

- `ZAP_TOLERANCE := 0.30` at line 64. `zap_buffer`, `zap_reach_target`, `zap_reach_left`, `zap_grace_fired`
  exist. Buffers are cleared in `set_active` (683), while grabbing (859), on beat-look (1567) and on tool
  switch (1585).
- **Can one press fire two actions?** A single press cannot: the `pending_zap` branch (1180+) either zaps
  one hit (`if hit != null`, 1193) or sets one buffer (`elif zap_buffer <= 0.0`, 1198); the buffer branch
  (1210+) fires once and clears both buffer and reach. Reach memory is cleared when it fires. Proven by
  code and by the guard logs (`qa_545_press_tolerance` old `31 checks / 13 failures`, final `32 / 0`, 23 s;
  two early presses zap the page once).
- **Can a buffered press reach a target that was never in reach?** No. The buffer branch fires only on
  `current_target` (the ray hit under the reticle now, `explorer.gd:1213-1216`). Reach memory
  (`zap_reach_target`) only holds a target that was under the ray within 0.30 s. `_assist_target()` runs
  only while `pending_zap` is true, so it does not feed the buffer.
- **Can it fire through a blocked aim line?** No. `aim_blocked` clears `zap_reach_left`/`zap_reach_target`
  every tick (lines 1130-1134); `_zap_target_in_reach()` returns null while `aim_blocked` (1591-1596);
  `current_target` is null whenever `aim_blocked` (line 1112 only sets `aim_blocked` when `target == null`),
  so the buffer branch has nothing to zap while the line is blocked. The `aim_491` blocked-shot probe is
  41/0 at HEAD (`build/qa/546-p-aim_491`, 13 s).
- **Is whisk gating still in force?** Yes. Whisk clicks require `hit.has_meta("whisk")` (1204-1208), and a
  reach-memory hit goes through that same branch, so it is gated too. A buffer is only ever set when
  `not using_whisk` (1198 is inside the non-whisk branch) and `_switch_tool` clears it (1585), so a live
  buffer cannot exist while the whisk is out.

### **D1 — real defect (low severity): a live buffer is not cleared when a later press fires a target**

`godot/player/explorer.gd:1193-1197`: when `pending_zap` lands on `hit != null`, the code zaps the target
and clears the reach memory, but **does not clear `zap_buffer`**. If the earlier press had left a live
buffer (first press off-target), the buffer branch at lines 1210-1217 fires again on the next physics
tick if the target is still under the reticle (persistent targets: Wick's bench, lessons, pads, etc.). The
545 record says "A second press inside the running buffer does not start a second one" — true for the
buffer, but the existing buffer still adds a second zap after the second press zapped the target.

Proven with a scratch headless script (`godot/build/qa/547-work/double_zap.gd`, log `double_zap.log`):
first-person stand 2 m in front of Wick's bench, reticle on `WickBenchTarget`, `zap_buffer = 0.25` and
`pending_zap = true` (the state after an off-target press followed by an on-target press inside 0.30 s):
`bench activated first=true n=1` then `bench activated first=false n=2`, `final hits=2 buffer=0.000`.
The same script without a live buffer fires once. `qa_545_press_tolerance` only tests two off-target
presses, so the suite does not cover this case.

Not a one-press double action; needs two presses within 0.30 s, first off-target and second on-target,
on a target that survives its own `zap()`. The bench page is still paid once (guard log), so no save or
progression damage is shown; the visible effect is a repeated activation/line (e.g. Wick's caption line
played twice). **I judge it non-blocking for 11.92**; the fix is one `zap_buffer = 0.0` in the hit branch.

Observation (not asked, recorded for honesty): the buffer branch (1210-1217) calls `zap()` and rumble
only — no `zap_fired.emit()`, no `_zap_flash()`, no recoil and no `hit` sound on a buffered late hit
(the reach-memory late hit does fire `zap_fired` at press time with `zap_grace_fired` for the hit sound).

### Prompt hold (`godot/ui/hud.gd`, `meadow.gd`)

- `set_prompt(value, hold := false)` (hud.gd:1001-1015): non-empty replaces at once and cancels the hold;
  empty with `hold` and a visible prompt sets `prompt_hold_left = Explorer.ZAP_TOLERANCE` once; plain
  `set_prompt("")` clears at once. Confirmed.
- Only `meadow._update_prompt` passes `hold` — its four calls at `meadow.gd:3376, 3397, 3416, 3466`, all
  `not _find_hands_owned()`. The other two `set_prompt` calls in `meadow.gd` (1003, 1013) do not pass it;
  no other file passes a second argument. Confirmed.
- Logs: `qa_238_secrets` 83 / 0 (104 s) on `1d55049`; `qa_429_hint_prompt` 19 / 0 (12 s) on `e8d5c9f`;
  `qa_232_prompt` old tree 20 / 5, new 20 / 3 (both fix dirs), as the record says.

### Play button / `meadow._enter()`

- Hud Play button: `enter_button.pressed.connect(func() -> void: entered.emit())` (`hud.gd:233`), the
  signal connects to `_enter` (`meadow.gd:235` `hud.entered.connect(_enter)`). Pad/key start and pause
  resume also call `_enter()` (`meadow.gd:533-535`).
- `_enter()` (meadow.gd:559) calls `hud.hide_menu()` first (562-565), before every path: a playing
  cinematic (`finish()` + return), cold open (`cinematic.play()` + return), headless cold open, and
  `_begin_play()`. A returning save (`opening_ready()` true) skips the cold open and goes into
  `_begin_play()`'s hidden warm-up (`warmup_running` / `await _warm_hidden_views()` at 1181-1188) with the
  title card already hidden. `show_menu` is only called from `_pause()` (1284); the warm-up does not show
  it again. **The Play button cannot leave the player on the title card.**
- Guard logs agree: old windowed `7 checks / 2 failures` (control after 69 frames), old headless `7 / 0`,
  new windowed `7 / 0` (control after 68 frames), new headless `7 / 0`. Not clicked by hand with a real
  mouse (record says so).

### 546 record claims (bench, Part B, probes, suite)

Backed by the logs and code:
- `island_hours_smoke` headless on `86c7122`: `godot/build/qa/546-suite/island_hours.log` 290 PASS / 0
  FAIL; `build/qa/546-ihh2.log` 290 / 0 (545 final tree `build/qa/546-ihh.log` 289 / 1). The folder
  `godot/build/qa/546-ih/island_hours_smoke.log` is the 545 **windowed `-Scenario`** log (256 PASS / 34
  FAIL), not the headless run; the record says the windowed run was not rerun.
- Part B: flicker 63 / 0 exit 0; guard_fixture 4 checks / 2 failure(s) exit 1 with 2 `ERROR: FAIL:` lines
  and 2 PASS; adventure 140 / 0; quest 78 / 0; quest_campaign 214 / 0 (`build/qa/546-pb/summary.txt` and
  logs).
- Named probes: press_tolerance windowed 32 / 0 (`godot/build/qa/546-p-press_tolerance`), headless
  31 checks / 5 failures (`build/qa/546-probes/press_tolerance.log`); title_start windowed 7 / 0
  (`godot/build/qa/546-p-title_start`) and headless 7 / 0 (`title_start_hl.log`); aim_491 41 / 0; finds
  83 / 0; hint_prompt 19 / 0; prompt_order windowed 24 / 0 (`godot/build/qa/546-p-prompt_order`), headless
  stops after 12 checks with exit 127 (`build/qa/546-probes/summary.txt`).
- Part C suite numbers: all match (see §5).

**False / unsupported in the 546 record (F1–F4):**
- **F1.** "nearest footprint corner 0.67 m outside paddle-three's box" (`docs/qa/546-bench-and-suite.md`,
  Part A) is not reproduced. Measured with the real shapes: bench solid footprint `1.5 x 0.66 m` at
  `(-2.6, 0.243, 19.4)`, yaw 0.805 (1.48 m from the 545 spot); the paddle-three `ZapTarget` box is
  `1.5 x 2.0 x 1.5 m` about `(-4.0, 21.0)`. Exact gap: **0.31 m** from the solid footprint to that box,
  **0.26 m** from the crank target box (`1.6 x 1.0 m`) to it (headless `bench_check.gd` +
  `gaps.mjs`, logs `godot/build/qa/547-work/`). Still clear (no overlap), but the 0.67 m figure is wrong.
- **F2.** "The front stand (-1.16, 20.79) is 0.6 m from the foot of the mill steps" (546 record, Not
  proven) is not reproduced. The front stand is **0.06 m** in plan from the `FallsSteps` landing collider
  (`island_runtime.gd:1896-1900`: box `2.2 x 0.18 x 2.2` centred `(0, y, 20.63)`, footprint
  x −1.1..1.1, z 19.53..21.73, y 1.21..1.39); the bench body is 0.86 m from it with no 3D overlap (the
  landing is ~1.0 m above the bench top). The visible steps slabs end near z 22.2 — none is 0.6 m away.
- **F3.** "reachable on grass (the island_hours walk to the bench and the chase-cam view pass)" (546
  record, Not proven): `island_hours_smoke.gd:313` **teleports** the explorer to
  `bench + basis.z * 2.0 + (0, 0.08, 0)` and checks the ray (`The bench crank is visible from its ordinary
  approach`, PASS). It has no walk to the bench. The walk check is `qa_falls_wheel_capture.gd:55`,
  `"The player can walk from the mill landing to Wick's bench"`, and that probe was **not run** in the
  545 or 546 logs (no log in `godot/build/qa/545*`, `546*`, `build/qa/545*`, `546*` contains that line).
  Bench reachability by walking is therefore not proven in this tree's evidence. (The bench is on open
  grass ground 0.24, 1.1 m below the landing shelf; a drop from the shelf or another route would have to
  be walked by hand.)
- **F4.** 545 record Suite section: "Run 2 ... one failure, `hint_prompt`". `godot/build/qa/545-suite2/`
  also contains `island_hours.log` dated 19:17 with **289 PASS / 1 FAIL** ("The bench crank is visible from
  its ordinary approach"), the same open bench failure as run 3. Run 1 (`545-suite/`) also has that
  289 / 1 `island_hours` failure (18:51) besides the `finds` 2 failures the record names. Also the record
  says runs 1/2 stopped at 37/82 of 98 entries, while the folders hold 44 and 86 entry logs (all with
  run-time stamps); if one log is one entry, those stop counts are off.

Other 545 record claims checked and true: press-tolerance logs (`545-redA2` 31 / 13, `545-fix5` 32 / 0
23 s, `545-fix5-qa_491` 41 / 0 11 s); title-start logs (red windowed 7 / 2, `P545_ACTIVE frames=69`;
green windowed 7 / 0, frames=68; headless both 7 / 0); `qa_238_secrets` 83 / 0; `qa_429_hint_prompt`
19 / 0; `qa_232_prompt` old 20 / 5, new 20 / 3; D26 runs `545-d26` and `545-d26b` both 24 / 0; suite run 3
summary exactly as written (`entries=98`, `pass-lines=4125`, `fail-lines=1`, `exit=1`,
`verdict=SUITE FAILED: 7 script(s)`, `commit=e8d5c9f57a4272aa50207dc8913604fa089de4bb`, `tree=dirty`; 91
ok + 7 FAIL entries: `island_hours`, `aim_491`, `flicker`, `guard_fixture`, `adventure`, `quest`,
`quest_campaign`).

**F5.** 545 record Part D "nearest corner 1.32" at the 545 spot: `scan2.log`/`scan3.log` at that spot give
min corner **1.42** with a slightly larger footprint box (0.78 m half-width) than the real 0.75 m, so
1.32 is not reproduced (the real solid corner is ≥ 1.42). F6: 545 record "the walk to the bench passes"
— no such walk log exists (same point as F3). F7: `MISSION_STATE.md` 545 entry says `qa_540_prompt_order`
was 24 / 0 "also on `e8d5c9f`"; there is no log for it on `e8d5c9f` (only `545-d26` and `545-d26b` exist;
the 545 record itself correctly says it was not rerun on `e8d5c9f`). F8: 545 handoff says the guard green
was on `1d55049`; the 32 / 0 log is `545-fix5` on `0af356a` (an earlier 32 / 0 was `545-green2` on
`b681d0f`).

## 2. `meadow._enter()` on every path and the Play button

Covered in §1 (Play button). Result: **PASS**. `_enter` hides the title card and shade at the top on every
path: cold open, returning save, headless, pause resume. The hidden warm-up runs after `hide_menu()` and
never calls `show_menu()`; `hide_menu()` hides `start_card` and `intro_shade` and the book/options panels.
The returning save can no longer sit on the title card through the 0.66–0.82 s warm-up. Guard logs:
windowed old 7 / 2 → new 7 / 0; headless both 7 / 0. Not hand-clicked with a real mouse.

## 3. Camera occluders from 541 (and 540 cascade)

Read: `island_runtime.gd:2261-2420` (`_cascade_guard_shape`, `attach_camera_occluder`,
`CAMERA_OCCLUDERS_541`, `MEADOW_CAMERA_OCCLUDERS_541`, `_is_scenery_solid_541`,
`_refresh_camera_occluders_541`, `_add_camera_occluders_541`); `meadow_world.gd:295-320, 2222-2240`;
`docs/qa/541/qa_541_cam_occluders-final.log`; `docs/qa/541-camera-occluders.md`;
`godot/tools/qa/qa_541_cam_occluders.gd`.

- **541 occluders:** `attach_camera_occluder` builds a `ConcavePolygonShape3D` from the mesh's own
  `ARRAY_VERTEX` + `ARRAY_INDEX` triangles (local space, parented to the mesh), named `CameraOccluder`,
  `collision_layer = 128` (bit 8), `collision_mask = 0`, `meta camera_occluder = true`; it rebuilds the
  shape when the mesh's triangle count changed after a late merge and is called after the merge pass and
  again over 4 frames and after 0.5 s. Confirmed.
- **540 cascade:** `FallsCascadeCameraOccluder` (island_runtime.gd:2480-2487) is `StaticBody3D`, layer
  128, mask 0, meta true, shape `_cascade_guard_shape` (2261-2281) built from the cascade meshes' own
  vertex/index triangles. Confirmed.
- **Zone coverage:** `CAMERA_OCCLUDERS_541` lists all 7 zones (`hollow`, `grove`, `words`, `falls`,
  `peaks`, `cove`, `meadow`), and every solid `StaticBatch*` in every zone is covered by the prefix
  search, plus meadow extras (`MEADOW_CAMERA_OCCLUDERS_541`, stalls, `StaticBatch_*` chunks). The final
  probe log (`docs/qa/541/qa_541_cam_occluders-final.log`, 11 checks / 0 failures, 84 s) reports per
  zone: hollow / meadow / grove / words / falls / peaks / cove each `inside_poses=0, meshes=0`, the four
  D18 spots clear (`blocked=true`, arm 3.07–3.93 m, camera 0.22–0.54 m clear). Words has 6 pocket poses
  in `words-story/StaticBatch0` and `StaticBatch5` (own-triangle occluder present, boom enters through an
  opening in the shell); `MillSluice` is excluded by design (recorded in 541); head-inside/head-touch
  poses are counted separately (16 + 61). **No zone is missing occluders where the probe found the
  camera entering solid scenery.**
- Note: the older 508 Meadow reed and pond-bridge occluders (`meadow_world.gd:295-320, 2222-2240`) are
  layer 128 with the meta but use cylinder/box proxies, not the mesh's own triangles; they are not the
  541 occluders.

## 4. Bench move: water, props, triggers, other objects moved

Independent headless script `godot/build/qa/547-work/bench_check.gd` on HEAD (code = `86c7122`), log
`godot/build/qa/547-work/bench_check.log`; exact gaps in `gaps.mjs`. Result:

- Bench: `(-2.6, 0.243, 19.4)`, yaw 0.805 (crank +z toward `(0, 21.9)`). Solid body `1.5 x 0.66 x 0.96`
  (y 0.24..1.20); crank target box `1.6 x 1.0 x 1.65` (y 0.32..1.97).
- **Water:** pool rim ratio 1.746 at the bench centre, 1.632 at the nearest solid footprint corner (all
  four corners 1.632–1.901, i.e. all outside the 3.3 × 2.4 m ellipse about (−7.6, 16.6) yaw 0.4); the
  whole solid footprint is outside the water. Pool edge guard body (`FallsPoolEdgeGuard`, layer 16) is
  2.30 m from the solid footprint.
- **Other props / quest triggers (oriented box gaps, no overlap):** nearest is `falls-paddle-three`'s
  pickup box at **0.31 m** from the solid footprint and **0.26 m** from the crank target box (tight but
  clear); the wheel `QuestTarget` box at (0, 18) is 0.86 m / 0.78 m; `FallsSteps` landing box is 0.86 m
  with no vertical overlap (see F2); Wick is 2.91 m away. No body or trigger box intersects the bench.
- **No other object moved:** the 546 diff (`858850a..86c7122`) in `island_runtime.gd` changes only the
  bench block (`bench_at`, `bench_landing`, `rotation.y`) and its comment; commit `86c7122` is
  `island_runtime.gd` + 4 stills. The 545 bench diff (`a5b6f3d..858850a`) changes only the bench offset
  and comments.
- Result: bench not inside water, not inside another prop, not inside a quest trigger. (The 0.67 m and
  0.6 m numbers in the 546 record are wrong; see F1/F2. Walk-in reachability is unproven; see F3.)

## 5. Suite evidence `build/qa/546-suite`

Read: `godot/build/qa/546-suite/suite-summary.txt`, all 98 `*.log` in that folder, `build/qa/546-suite.out`.

- 98 log files; 98 `ok` lines in the console output; 0 `FAIL` entry lines.
- Sum over logs of lines beginning `PASS`: **4,624**; lines beginning `FAIL`: **0** (the suite counts
  `^PASS` / `^FAIL`; a plain grep of "PASS" anywhere gives 4,705 because of log text, so the record's
  number matches the suite's own rule). `guard_fixture` is `ok` as designed: exit 1, 2 failure(s), 2 PASS
  lines and 2 `ERROR: FAIL:` lines (which do not start with `FAIL`).
- Summary verbatim: `suite run 2026-12-23 05:15:01 UTC / commit=86c7122b3db65bd60205ceeb25c53fdbdc72bde5 /
  tree=clean / entries=98 / pass-lines=4624 / fail-lines=0 / exit=0 / verdict=SUITE PASSED`.
- The record's numbers (98, 4624, 0, exit 0, commit `86c7122`, tree clean) **match the logs**.

## 6. Repo state

- `git pull origin godot-development`: already up to date. HEAD = origin =
  `19236de991e17983d1613bfdafcb4e7346189aeb`, `git status --short` empty.
- `git diff --stat 86c7122 HEAD`: only `HANDOFF.md`, `MISSION_STATE.md`,
  `docs/qa/546-bench-and-suite.md` — docs only; all game code at HEAD equals `86c7122`.
- `godot/VERSION` = `godot-alpha.11.75`; `godot/project.godot` `config/version` = `godot-alpha.11.75`;
  no `11.92` reference in those files or the handoff/state.
- No build stamp in the main tree: no `BUILD.txt` for 11.92; the only tracked `BUILD.txt` is the old
  `docs/qa/builds/11.35-look/BUILD.txt` and the only tracked stamp-named script is
  `godot/tests/version_stamp_smoke.gd`; no ignored `BUILD.txt` under `godot/build/` newer than 22 Dec.

## 7. Grade and separation

**GO for 11.92** — suite, version, tree and stamp checks pass on the exact code; the camera-occluder
and Play/`_enter` checks pass; the bench is clear of water, props and triggers.

- **Proven:** 545/546 code diffs; one press fires at most one action, blocked line blocked, whisk gating
  intact; Play leaves the title on every path; 541 occluders layer 128 + meta + own triangles on all 7
  zones with 0 inside poses; bench clear of water (rim 1.75/1.63) and no overlap with nearby
  props/triggers (nearest 0.26–0.31 m); suite 98/4,624/0 exit 0 on clean `86c7122`; version 11.75, no
  stamp, clean tree; 546 probe and Part B numbers; 545 guard/suite-run-3 numbers.
- **Claimed but not proven:** bench walk-in reachability (`qa_falls_wheel_capture` not run); real mouse
  click of Play; hand walk of the bench spot and the 541 occluder spots; human review of 542–546 stills.
- **False / wrong:** 546 record 0.67 m (actual 0.31 m solid / 0.26 m target) and 0.6 m (actual 0.06 m
  to the steps landing collider in plan) and "the island_hours walk to the bench" (it teleports); 545
  record "Run 2 one failure, hint_prompt" (island_hours was also red, 289/1) and stop counts 37/82
  (folders hold 44/86 logs); 545 "nearest corner 1.32" (scan gives 1.42); 545 "the walk to the bench
  passes" (no log); MISSION_STATE "D26 also on e8d5c9f" (no log); handoff guard green on `1d55049`
  (32/0 log is on `0af356a`/earlier `b681d0f`).
- **Defect:** D1, `godot/player/explorer.gd:1193-1197` (live `zap_buffer` not cleared when a later press
  fires a target) — real, low severity, reproduced headless, non-blocking in my judgement.

## What the owner needs to decide

1. Build 11.92 now with D1 open (recommended: the defect is a narrow two-press case and does not touch
   saves), or hold for the one-line `zap_buffer = 0.0` fix and a re-run of the affected probes/suite.
2. Have `qa_falls_wheel_capture` run (or a hand walk of the bench from the mill landing) before the
   build if bench walk-in reachability is required evidence; the 546 record's "island_hours walk" is
   not real.
3. Correct the false numbers/claims in the 545/546 records and `MISSION_STATE.md` in the next docs piece
   (not done here, per the no-fix rule of this piece).
