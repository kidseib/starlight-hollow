# 250 — making the measuring tools tell the truth

**State checked first.** `git rev-parse HEAD` and `origin/godot-development` both
gave `a631a6a55dabdc0c7b19d7421214bcd613faf2f0`, branch `godot-development`,
`git status --porcelain` empty, `godot/VERSION` = `godot-alpha.11.56`. Build
11.56 stays sealed: nothing under `godot/build/windows-11.56-final/`, no zip and
no export was touched, and no build was cut.

**What changed.** Three QA scripts only. No game code, no game value, no version
string:

- `godot/tools/qa/qa_base.gd` — the look gain is measured only on an active
  explorer and prints its own source; new `look_window_scale()`,
  `look_model_gain()` and `_ensure_look_gain()`.
- `godot/tools/qa/qa_182_mats.gd` — the turned camera uses the window gain and
  the right direction, and the frustum test uses the mesh's world point.
- `godot/world/qa_first_five.gd` — the route converts pixels through the window
  scale and aims the pitch the aim ray actually uses.

A temporary probe, `godot/tools/qa/qa_250_harness.gd`, measured the before and
after states at two window sizes. It is deleted, as 242, 244, 247 and 248 did;
its logs are in `docs/qa/250/`.

---

## 1. `qa_base` measured the look gain at the wrong moment

**What was wrong.** `_measure_look_gain()` ran in `_boot()` right after the Play
click, while the cold open still holds the explorer inactive. `Explorer._input`
returns at `if not active: return`, so the 200 px injection moved nothing, and
the code then printed `LOOK_GAIN unmeasured ... using 0.0027` and carried on with
`0.0027` for the whole run. Every probe that extends `qa_base` aimed with a
constant that reads like a measurement.

**What I changed.** The function now refuses to inject at all while the explorer
is inactive, prints why, and leaves `look_gain` at 0 with `look_gain_measured`
false. `_turn_to()` and `_pitch_to()` call `_ensure_look_gain()` before they
inject, so the gain is measured at the first frame the explorer can look, and a
measured line is printed with `source=measured`. If a run still cannot measure,
`_aim_gain()` prints `source=MODEL` once and says it is the model, never a
measurement.

The boot measurement does not wait for the cold open on purpose: 71 suite
entries start there, and `qa_176_stills` / `qa_178_stills` assert that
`game.cinematic.playing` is true on their first frame. Waiting would change what
those entries test. So the boot line is an explicit marker and the measured
number prints at the first aim.

**Command.**

```bash
"$GODOT" --path godot --audio-driver Dummy --resolution 1920x1080 --fixed-fps 60 \
  --script res://tools/qa/qa_250_harness.gd -- "$PWD/docs/qa/250"
# and the same with --resolution 1152x648
```

**Before** (`docs/qa/250/before-1920x1080.log`, `before-1152x648.log`, both at
`a631a6a`):

```
LOOK_GAIN unmeasured (injected motion did not move the view); using 0.0027
LOOK_GAIN per_px=0.002700 sensitivity=1.20
P250_BOOT look_gain=0.002700 active=false
```

**After** (`docs/qa/250/after-1920x1080.log`, `after-1152x648.log`):

```
LOOK_GAIN unmeasured (explorer inactive: the cold open still holds it)
LOOK_GAIN per_px=0.001998 source=measured window_scale=1.6216 canvas_gain=0.003240 sensitivity=1.20
LOOK_GAIN per_px=0.003240 source=measured window_scale=1.0000 canvas_gain=0.003240 sensitivity=1.20
```

**The number.** On this machine, at a comfort sensitivity of 1.20, one injected
window pixel turns the view **0.001998 rad at a 1920-wide window** (scale
1.6216) and **0.003240 rad at canvas size 1152x648** (scale 1.0). The measured
value equals the model at both sizes.

## 2. The two look scripts converted window pixels as canvas pixels

**What was wrong.** One injected pixel's motion is divided by the window's
stretch scale before `Explorer._input` sees it, so the gain a probe needs is
`Explorer.look_gain_per_pixel() / window_scale`, not
`Explorer.look_gain_per_pixel()`. Both scripts used the canvas gain, so at
1920x1080 they asked for 1.62x the angle the pixels deliver.

**What I changed.** `qa_base` gained `look_window_scale()` (window width over
canvas width; the probe checked it against `get_screen_transform().get_scale()`
and both read 1.6216 / 1.0000).

> **Corrected by audit 251.** The scale is right, the wording is not: at a
> 1920-wide window the visible canvas is **1184** wide (1920 / 1.6216), not 1152.
> 1152x648 is the base canvas, and it is also the visible canvas at that window
> size only when the window is 1152 wide. The comment in `qa_base` said the
> window draws "the 1152x648 canvas"; piece 252 fixes that comment. `qa_182_mats` divides the canvas gain by it and
prints the pixels and the angle it expects; `qa_first_five` does the same in
`look_gain` and prints `px=`, `expect=` and `measured=` for its first three yaw
injections and its first three pitch injections.

**Command.** The two probe runs above, plus:

```bash
"$GODOT" --path godot --audio-driver Dummy --resolution 1920x1080 \
  --script res://tools/qa/qa_182_mats.gd -- "$PWD/docs/qa/250"

"$GODOT" --path godot --audio-driver Dummy --resolution 1920x1080 -- \
  --qa-first-five --qa-out=<dir> --qa-first-five-budget=120 --data-root=<tmp>
# and the same with --resolution 1152x648
```

**Before.** `docs/qa/247/scripts/qa_first_five.log`:
`FIRSTFIVE LOOK_GAIN per_px=0.002700 step=0.0027 sensitivity=1.00`.
`docs/qa/248/qa_182_mats-859397b.log`:
`MATS182 LOOK_GAIN per_px=0.003240 step=0.0027 sensitivity=1.20`.
Both are canvas gains presented as per-injected-pixel gains. The probe measured
the truth directly: 100 injected pixels turned **0.199800 rad at 1920x1080**
(scale 1.6216) and **0.324000 rad at 1152x648** (scale 1.0, ratio 1.0000 to the
model at both).

**After, route, 1920x1080** (`docs/qa/250/route/final-d-1920x1080.log`):

```
FIRSTFIVE LOOK_GAIN per_px=0.001665 canvas=0.002700 window_scale=1.6216 step=0.0027 sensitivity=1.00
FIRSTFIVE LOOK_TURN px=-355.21 expect=0.591422 measured=0.591422 window_scale=1.6216
FIRSTFIVE LOOK_TURN px=457.94 expect=-0.762475 measured=-0.762475 window_scale=1.6216
FIRSTFIVE LOOK_PITCH px=-428.99 expect=0.714266 measured=0.714818 camera=-0.1509 window_scale=1.6216
```

**After, route, 1152x648** (`docs/qa/250/route/final-e-1152x648.log`):

```
FIRSTFIVE LOOK_GAIN per_px=0.002700 canvas=0.002700 window_scale=1.0000 step=0.0027 sensitivity=1.00
FIRSTFIVE LOOK_TURN px=-219.05 expect=0.591422 measured=0.591422 window_scale=1.0000
FIRSTFIVE LOOK_TURN px=282.40 expect=-0.762475 measured=-0.762475 window_scale=1.0000
FIRSTFIVE LOOK_PITCH px=-264.87 expect=0.715159 measured=0.715159 window_scale=1.0000
```

**They agree.** The same angle needs 355.21 px at 1920 and 219.05 px at 1152, a
ratio of 1.6216 — the window scale — and the measured turn is the expected
angle at both sizes. The pitch is within 0.0006 rad at 1920 and exact at 1152.

**Side effect.** Yaw injections fell from 77 to 22–25 per route, because one
injection now lands the asked-for angle instead of 62% of it.

## 3. `qa_182_mats` reported `candidates=0`

**What it is: a probe bug, in two parts. Not content.**

1. `_in_view()` tested `item.get_aabb().get_center()`. A mesh's AABB is in its
   own local space, so the frustum test was run on a point near the mesh's
   origin (often near the world origin), not on the mesh. Almost every mesh
   failed the test in both cameras, so nothing could be "new".
2. The turned camera was aimed with `Vector3(sin(-a), 0, cos(-a))`, which points
   along +Z, while the explorer looks down -Z at yaw 0: it looked backwards over
   her shoulder. It also turned by the canvas gain instead of the window gain.

**How I know which one it was.** The probe ran the candidate scan four ways at
the same spot (`docs/qa/250/before-1920x1080.log`):

```
P250_SCAN meshes=1349 old_dir_local=0 old_dir_global=3 new_dir_local=0 new_dir_global=199
```

Local-space AABB alone empties the set in both directions (0), so that is the
cause of `candidates=0`. The backwards camera is a second bug: with world points
and the wrong direction the set is 3 instead of 199.

**What I changed.** `_in_view()` uses `item.global_transform *
item.get_aabb().get_center()`; the turned camera aims down -Z at the window-gain
angle; the scan prints how many meshes it looked at, how many the turned view
holds and how many materials are new.

**Before** (`docs/qa/248/qa_182_mats-859397b.log`, unchanged tree, `a631a6a` has
the same script):

```
MATS182 candidates=0
FAIL: The turn brings new material into view
FAIL: At least one material was timed
QA qa_182_mats: 4 check(s), 2 failure(s)
```

**After** (`docs/qa/250/final-qa_182_mats.log`):

```
MATS182 TURN px=22.0 expect=0.043956 window_scale=1.6216 canvas_gain=0.003240
MATS182 SCAN meshes=1344 in_turn_view=1245 new_materials=199
MATS182 candidates=199
MATS182_TOTAL materials=60 sum_cost=104.5 mean=1.7
QA qa_182_mats: 4 check(s), 0 failure(s), 34 s
```

22 px used to turn 0.071280 rad (canvas gain); the game turns 0.043956.

> **Corrected by audit 251.** `candidates=199` is **not** the material the turn
> brings into view. The camera that found it was built from absolute world -Z,
> so it sat 36.16 deg from the view a real 22 px turn shows at 1920 (33.03 at
> 1152), ignored her yaw 0.5096 and turned the wrong way. 199 is a real count of
> a wrongly aimed camera. Audit 251 counted the turn's own set as 6 at 1920 and
> 10 at 1152. Piece 252 aims the scan at the game's own camera after a real
> injection and now prints the true count; see `docs/qa/252-harness.md`.

**One more fault found once the set was not empty.** The per-material line used
`%d` for a `RID`, so all 60 lines printed the format string and a
`String formatting error: a number is required.` Now `%s` with `str(rid)`. This
fault was invisible while `candidates=0`.

## 4. The 37 route look fallbacks

**What they were.** Two mistakes in `qa_first_five._pitch_to()`, both about
watching the wrong quantity:

1. It compared the wanted pitch with `explorer.camera.rotation.x`. In third
   person that is the chase camera's own angle, which saturates: the rig rotates
   its offset by `clampf(look_pitch, -0.9, 0.9)` and then looks at the head. The
   pitch the input writes and the aim ray reads is `explorer.look_pitch`. So the
   loop kept asking for more, drove `look_pitch` to its ±1.32 limit, and then
   could not correct: the camera read never reached the target again, and every
   later pitch in the run inherited the pinned value.
2. It computed the wanted pitch from `explorer.camera.global_position`, which in
   third person sits about 4 m behind and 1.8 m above the head, while the aim
   ray starts at the head plus 0.45 m. Even a converged pitch therefore
   under-aimed by a lot for high targets.

**The evidence, with the first fault already fixed but not the second**
(`docs/qa/250/route/diag2-1920x1080.log`):

```
FIRSTFIVE PITCH_CEILING at=0.4427 want=0.5777 look_pitch=1.3200 stage=first_control
FIRSTFIVE PITCH_CEILING at=0.4460 want=1.0777 look_pitch=1.3200 stage=golden_bud
FF250_PITCHFALLBACK n=17 stage=replay_ring active=true mouse=0 pos=(11.0, -1.0, 22.0) want=0.4867 px=-25.93 moved=false
```

`look_pitch` is pinned at its 1.32 limit while the camera shows 0.44 and the ask
is 0.49 — every later pitch fails on the first injection.

> **Corrected by audit 251.** "All of them were pitch" is **not shown**. The old
> script counted yaw and pitch into one `look_fallbacks` number and printed no
> line per fallback, so no before log can split the 37. What the evidence does
> show is 177 pitch injections against 84 turn injections and a pitch that pins
> at its limit, so pitch is the likely cause; piece 250's `diag2` log came from
> an instrumented script that is not in the tree. The fallback count itself did
> go 36 → 0. Between them the route still walked to every waypoint, so the child
> was never wedged.

**What I changed.** `_pitch_to()` now reads `explorer.look_pitch`, aims from the
head in third person (`global_position + 1.45 m`, where the aim ray starts),
and counts a pitch the view cannot show as `pitch_ceilings`, printed by name,
instead of as a fallback: `look_fallbacks` keeps meaning "an injected event did
not arrive".

**Before** (`docs/qa/247/scripts/first_five.json`):
`turn_injections=77, pitch_injections=171, look_fallbacks=37, move_fallbacks=0`.

**After** (`docs/qa/250/route/final-d-1920x1080.log` and
`final-e-1152x648.log`, both sizes):
`turn_injections=25, pitch_injections=6, look_fallbacks=0, pitch_ceilings=0,
move_fallbacks=0`.

> **Corrected by audit 251.** Turns are **23** at 1920x1080 and 25 at 1152x648
> in its runs. The turn count is a run number, not a constant.

**What moved with it.** Route failures went from 12 to 9. The three that now
pass are "Zapping the gold-ringed sign starts practice", "Practice re-arms the
board and hides its ring" and "The route reached the lesson with injected mouse
and W input, with no fallback path", and `practice_started` goes false → true.

> **Corrected by audit 251.** "The route frees the First Spark with a real zap"
> and "The First Spark survives the same disk reload" **passed before** — audit
> 251's before run has `lesson_first_solved=true` and neither name among its 12
> failures, and 247's json agrees. The practice ring is what correct aim starts;
> the Spark was already freed. This note overstated the change. The 9 that still fail: the handoff veil (3079 ms against a 2500 ms
ceiling), the two cold-open line and cue checks (`cold_open_lines` is `[]`),
Mossy's Leafwhisk hold, the Grove arch, and the three sunbeam checks. None of
them is a fallback and I did not investigate them further here.

---

## What a reader should trust after this

**Measurements — you may quote these.**

- Any line with `source=measured`: `LOOK_GAIN per_px=... window_scale=...
  canvas_gain=... sensitivity=...`. It is 200 injected pixels through the game's
  own look chain, with the heading put back. 0.001998 at a 1920-wide window and
  0.003240 at canvas size on this machine, slider 1.20.
- `FIRSTFIVE LOOK_TURN px=... expect=... measured=...` and the matching
  `LOOK_PITCH` lines: injected pixels, the angle predicted from the window
  scale, and the angle the view actually turned.
- `MATS182 SCAN meshes=... in_turn_view=... new_materials=...` and
  `MATS182 candidates=...`: real frustum tests on world points with the camera
  turned in the explorer's own direction.

  > **Corrected by audit 251.** The frustum test and the world points are real,
  > but the camera was 36 deg from the child's view, so the 199 is **not** "the
  > turn's set" and the 60 first-draw timings that follow were not either. Piece
  > 252 replaces the camera with the game's own.
- `turn_injections`, `pitch_injections`, `look_fallbacks`, `move_fallbacks`,
  `pitch_ceilings` in `first_five.json`: real injected events, and a fallback
  only when an injected event did not move the view.
- `MATS182_TOTAL materials=... mean=...`: first-draw frame deltas. They are
  measurements, but on one machine, one run, with visible noise (mean 1.7 ms
  over 60 materials; the floor frame was 9.9 ms).

**Models or named fallbacks — do not quote as a measurement.**

- `source=MODEL`: the step times the slider divided by the window scale. It only
  appears if the harness cannot measure at all (no active explorer, or a 200 px
  injection that moves nothing).
- `canvas_gain=` on the same line as a `per_px=` number: the canvas gain is what
  the game asks for a canvas pixel; it is not what an injected window pixel
  gets.
- `pitch_ceilings`: a pitch the view cannot show. The number says how often, not
  how far.
- `godot/tests/character_beats_smoke.gd` keeps its own measurement and its own
  silent `0.0027` fallback. It measures after the cold open, in first person, so
  its measurement works on this machine, but its fallback is not marked and it
  is not fixed here: this piece named `qa_base`, `qa_first_five` and
  `qa_182_mats`.

**Still guesses, or still open.**

- **Recorded by audit 251:** `qa_base._pitch_to()` still converges on
  `explorer.camera.rotation.x`, the same clamped chase-camera quantity this
  piece removed from the route, and falls back through `Explorer._look` when it
  does not move. 163 scripts extend `qa_base`, so a pitch target above the
  camera clamp is not reachable through the shared harness either. This piece
  changed `qa_first_five` and left the shared harness alone: that is a piece of
  its own, not fixed here.
- The game's aim ray and chase camera clamp the pitch to ±0.9 rad
  (`explorer.gd`), while `look_pitch` runs to ±1.32. A target that needs more
  than 0.9 rad from the head cannot be hit. The third-sunbeam check at the
  golden bud wants 1.0777 rad from the camera's old reference point; I did not
  work out what it needs from the head, so I cannot say whether the game, the
  route or the target placement is at fault. It fails before and after this
  piece.
- The 9 remaining route failures, and the veil timing bar, are pre-existing.
  Nothing here proves Windows runtime, hardware frame rates or child experience.
- `qa_182_mats` and `qa_first_five` are **not** suite entries. A green suite says
  nothing about either.
- The 71-entry suite is green at the same counts as `efd80ffb`
  (`docs/qa/250/suite-summary.txt`), but none of its entries drives the route,
  the material scan or a 1920-wide window, so it cannot confirm these fixes. The
  logs above do.

## Verification summary

| Run | Command | Result |
|---|---|---|
| Probe, before, 1920x1080 | `--script res://tools/qa/qa_250_harness.gd` | `per_px=0.002700` fallback; scan old=0/3, new=0/199 |
| Probe, before, 1152x648 | same | same fallback; scale 1.0000 |
| Probe, after, 1920x1080 | same | `per_px=0.001998 source=measured`; `P250_PX100 ratio=1.0000` |
| Probe, after, 1152x648 | same | `per_px=0.003240 source=measured`; `ratio=1.0000` |
| `qa_182_mats`, after | `--script res://tools/qa/qa_182_mats.gd` | 4 checks, 0 failures, `candidates=199` |
| Route, after, 1920x1080 | `-- --qa-first-five ...` | 9 failures, `look_fallbacks=0`, turns 25, pitches 6 |

> **Corrected by audit 251.** At 1920x1080 the turns are 23, not 25 (25 is the
> 1152x648 figure); pitches are 6 at both sizes and `look_fallbacks=0` stands.
| Route, after, 1152x648 | same, scaled window | 9 failures, `look_fallbacks=0`, turns 25, pitches 6 |
| Full suite | `qa.ps1 -Out 250-suite` | 71 entries, 3,245 pass-lines, 0 fail, exit 0 |

The suite ran with this change in the tree but not yet committed, so its summary
says `tree=dirty`; the code under test is exactly what is committed here. Its
per-entry logs are under `godot/build/qa/250-suite/` and are not committed. The
counts match the `efd80ffb` baseline (71 / 3,245 / 0, exit 0) with no entry
changed, because none of the three edited scripts is a suite entry and no game
code changed.
