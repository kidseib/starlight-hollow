# 252 — finishing the measuring-tool repair

**State checked first.** `git rev-parse HEAD` and `origin/godot-development` both
gave `836a0e9ba8d0360d5694624c540ddbe7bfee78f8`, branch `godot-development`,
`git status --porcelain` empty, `godot/project.godot` says
`godot-alpha.11.56`. Build 11.56 stays sealed: this piece read
`godot/build/windows-11.56-final/` only, wrote nothing there and cut no build.

**What changed.** Four QA scripts and one old note. No game code, no game value,
no version string:

- `godot/tools/qa/qa_182_mats.gd` — the turn view is the game's own camera after
  a real injection, and the run prints the yaw and pitch it aims at beside the
  yaw and pitch the view is at.
- `godot/tools/qa/qa_base.gd` — the `canvas_gain=` number is off the measured
  line, and one comment no longer says a 1920 window draws a 1152-wide canvas.
- `godot/world/qa_first_five.gd` — its `LOOK_GAIN` line says `source=MODEL` and
  no longer prints `canvas=`.
- `godot/tests/character_beats_smoke.gd` — the silent `0.0027` fallback is gone;
  it measures, or it prints an explicit unmeasured marker and a named model.
- `docs/qa/250-harness.md` — the five overstated lines audit 251 named are
  marked, and the `qa_base._pitch_to` gap is recorded.

Commands, from the repo root, with
`GODOT=$PWD/.toolchain/Godot_v4.7.2-stable_win64_console.exe`:

```bash
"$GODOT" --path godot --audio-driver Dummy --resolution 1920x1080 \
  --script res://tools/qa/qa_182_mats.gd -- "$PWD/docs/qa/252"
"$GODOT" --path godot --audio-driver Dummy --resolution 1152x648 \
  --script res://tools/qa/qa_182_mats.gd -- "$PWD/docs/qa/252"
"$GODOT" --path godot --audio-driver Dummy --resolution 1920x1080 \
  --script res://tests/character_beats_smoke.gd
# same at 1152x648, and once headless, which is how the suite runs it
"$GODOT" --path godot --audio-driver Dummy --resolution 1920x1080 -- \
  --qa-first-five --qa-out="$PWD/docs/qa/252/route-1920x1080" \
  --qa-first-five-budget=120 --data-root=/tmp/slh252-1920x1080
# same at 1152x648
```

Logs are in `docs/qa/252/`: `before-mats-*`, `after-mats-*`, `before-beats-*`,
`after-beats-*`, `after-route-*`.

---

## 1. `qa_182_mats` aimed its camera wrong — **FIXED**

**What was wrong.** The scan built its own camera from absolute world -Z:

```gdscript
look_camera.look_at(eye + Vector3(-sin(angle), 0.0, -cos(angle)), Vector3.UP)
```

That is a turn from world forward, not from her view. Audit 251 measured the
camera it produced at yaw 0.0440 while the view a real 22 px turn shows is at
0.6750: **36.16 deg off at 1920**, 33.03 at 1152, with the sign reversed, and it
ignored her own yaw of 0.5096.

**What I changed.** The turn is no longer built, it is injected: 22 px go through
`Input.parse_input_event` (the same path `qa_first_five` turns with), and the
game's own camera is read after the physics frame that applies the turn. The
control view is the same camera read before the injection, and her heading and
pitch are put back afterwards. The scan runs on two copies of the live camera,
one at the control transform and one at the turned transform, so the frustum
tested is the frustum the child sees.

The run now prints the aim beside the view:

```
MATS182 TURN px=22.0 expect=-0.043956 measured=-0.043956 window_scale=1.6216 gain=0.001998 sensitivity=1.20
MATS182 AIM yaw=0.6750 pitch=-0.4044 view_yaw=0.6750 view_pitch=-0.4044 d_deg=0.0000 explorer_yaw=0.5096 look_pitch=0.0000 control_yaw=0.7190 turn_deg=-2.5185 pos_delta=0.1815
```

**Before**, `docs/qa/252/before-mats-1920x1080.log` (and `-1152x648`):

```
MATS182 TURN px=22.0 expect=0.043956 window_scale=1.6216 canvas_gain=0.003240
MATS182 SCAN meshes=1344 in_turn_view=1246 new_materials=199
```

**After**, 1920x1080 and 1152x648:

| Window | aim yaw | view yaw | aim pitch | view pitch | d_deg | turn measured | turn expected | explorer yaw | control yaw |
|---|---|---|---|---|---|---|---|---|---|
| 1920x1080 | 0.6750 | 0.6750 | -0.4044 | -0.4044 | 0.0000 | -0.043956 | -0.043956 | 0.5096 | 0.7190 |
| 1152x648 | 0.6477 | 0.6477 | -0.4044 | -0.4044 | 0.0000 | -0.071280 | -0.071280 | 0.5096 | 0.7190 |

The aim yaw and control yaw are audit 251's own readings (0.6750, 0.6477, 0.7190)
and her yaw is its 0.5096. `d_deg` is 0.0000 because the aim *is* the game's
camera: the number that matters is that the turn it uses is the turn the view
takes, -0.043956 at 1920 and -0.071280 at 1152, equal to the 22 px the gain
predicts. `pos_delta` is the arc the chase camera must orbit (0.18 m at 1920),
which is why the turned view is not the control view plus a rotation in place.

## 2. The candidate set — **REPLACED, and it is not the audit's 6/10**

**What was wrong.** Because of the camera above, `candidates=199` was a real
frustum count of a view 36 deg from the child's, and about 96% of it was not from
the turn (audit 251: 194 of 200 at 1920, 197 of 207 at 1152).

**Before** (`before-mats-1920x1080.log`, `before-mats-1152x648.log`):

```
1920  MATS182 SCAN meshes=1344 in_turn_view=1246 new_materials=199
1920  MATS182 candidates=199
1152  MATS182 SCAN meshes=1344 in_turn_view=1247 new_materials=204
1152  MATS182 candidates=204
```

**After** (`after-mats-1920x1080.log`, `after-mats-1152x648.log`):

```
1920  MATS182 SCAN meshes=1344 in_turn_view=854 new_materials=20
1920  MATS182 candidates=20
1152  MATS182 SCAN meshes=1344 in_turn_view=860 new_materials=31
1152  MATS182 candidates=31
```

**How that compares with the 6 and 10 audit 251 measured.** It does not match
them. It matches audit 251's *other* measurement of the same turn — 21 at 1920
and 33 at 1152, from a basis turned by the yaw delta — to within 1 or 2.

Audit 251's probe is not in the tree, so I cannot read how its 6 was counted. I
can say what it is not: it is not the camera moving. Its own REALTURN count and
its basis count differ by 15 on the same run, and a third count, `MATS182 LATE`,
shows the answer does not depend on the camera settling:

```
1920  MATS182 LATE late_yaw=0.7190 late_camera_moved=0.1797 new_against_late=20
1152  MATS182 LATE late_yaw=0.7190 late_camera_moved=0.2914 new_against_late=32
```

`LATE` counts against the control view read one frame after her heading goes
back: the basis is the control's, the position is still the turn's, and the
count is 20 and 32, the same as the turn's. So neither camera settling nor the
meter of chase-camera orbit produces a count of 6.

The honest statement of this piece: **20 at 1920 and 31 at 1152 is the count of
materials the game's own camera newly draws after a real 22 px turn**, measured
through the same path a player's mouse takes, with the act of measuring
accounted for. It agrees with the audit's basis count (21 / 33) and not with its
injection count (6 / 10). Two of three counts of the same thing agree, and the
one that disagrees is the one whose probe is gone.

**The 60 per-material timings now measure the true set.** The list holds 20
materials at 1920 and 31 at 1152, below the 60 cap, so the timings cover the
whole true set and no longer sample a 200-material set that is 96% wrong:

| Window | before `MATS182_TOTAL` | after `MATS182_TOTAL` |
|---|---|---|
| 1920x1080 | `materials=60 sum_cost=35.0 mean=0.6` | `materials=20 sum_cost=7.6 mean=0.4` |
| 1152x648 | `materials=60 sum_cost=84.9 mean=1.4` | `materials=31 sum_cost=57.2 mean=1.8` |

These are still first-draw frame deltas on one machine, one run, with the noise
250 and 251 both recorded (mean 0.4 to 1.8 ms over the same materials). Do not
read the drop from 60 to 20 as a speed-up: it is a smaller set, not faster
drawing.

## 3. `canvas_gain` — **REMOVED from every printed line**

**What was wrong.** `canvas_gain=0.003240` sat on a `per_px=` line as if it were
a measured per-pixel number. It is `Explorer.look_gain_per_pixel()`, the value
the game asks for a *canvas* pixel, read from a function, not measured.

**What I changed.** The number is gone from all three places it was printed:

- `qa_base`: `LOOK_GAIN per_px=0.001998 source=measured window_scale=1.6216 sensitivity=1.20`
- `qa_182_mats`: `MATS182 TURN ... gain=0.001998 sensitivity=1.20` (the source word is on the `LOOK_GAIN` line printed immediately above it, from `qa_base`)
- `qa_first_five`: `FIRSTFIVE LOOK_GAIN per_px=0.001665 source=MODEL window_scale=1.6216 step=0.0027 sensitivity=1.00`

`qa_first_five` still divides the canvas gain by the window scale inside the
script, because that is how its model is built; the `LOOK_TURN` lines validate
the model in the same run (0.591422 expected and measured at both sizes). The
governing rule now holds in all three scripts: a printed `per_px` number is
either `source=measured` or `source=MODEL`, and no third number rides beside it
looking like data.

The `qa_base` comment was also wrong in the way audit 251 said: at a 1920-wide
window the visible canvas is 1184 wide (1920 / 1.6216), not 1152. The comment now
says that, and the scale itself was already right.

## 4. `character_beats_smoke.gd` kept a silent `0.0027` fallback — **FIXED**

**What was wrong.** `var look_gain := 0.0027` and a `_measure_look_gain()` that
printed the constant with no marker when its injection moved nothing. When audit
251 ran the suite the measurement worked (`0.004512`) and the fallback did not
trigger, which is exactly why it survived: the trap only springs on another
machine or window.

**It springs on this machine.** Run windowed, before this piece, at both sizes:

```
LOOK_GAIN per_px=0.002700 sensitivity=1.20
Character beats smoke: 0 failure(s), mouse look moves=27 fallbacks=0     (1920)
Character beats smoke: 0 failure(s), mouse look moves=32 fallbacks=0     (1152)
```

The measurement had failed and the run printed the project's step as if it were
the measured gain. It passed only because the aim loop iterates and a 35% wrong
step still arrives.

**What I changed.** `look_gain` starts at 0.0, `look_gain_measured` says whether
a measurement landed, and `_measure_look_gain()` makes up to three attempts (a
windowed boot can drop the first injection) before it prints
`LOOK_GAIN unmeasured ...` and leaves the gain at 0. `_aim_gain()` then prints
the model once, by name, with the window scale:

```gdscript
print("LOOK_GAIN per_px=%.6f source=MODEL (unmeasured; step x slider / window scale %.4f)" % [...])
```

One `_mouse_move()` helper now injects for the measurement and for the aim, so a
gain measured here is the gain this test aims with.

**After**, windowed, both sizes:

```
LOOK_GAIN unmeasured (200 injected pixels did not move the view, 3 attempts)
LOOK_GAIN per_px=0.001998 source=MODEL (unmeasured; step x slider / window scale 1.6216)   (1920)
LOOK_GAIN per_px=0.003240 source=MODEL (unmeasured; step x slider / window scale 1.0000)   (1152)
Character beats smoke: 0 failure(s), mouse look moves=16 fallbacks=0
```

**After**, headless, which is how the suite runs it:

```
LOOK_GAIN per_px=0.004512 source=measured sensitivity=1.20
Character beats smoke: 0 failure(s), mouse look moves=232 fallbacks=0
```

So the answer to the question asked: **yes**, a missed measurement now prints
`LOOK_GAIN unmeasured (200 injected pixels did not move the view, 3 attempts)`
and then a line that says `source=MODEL`. The constant is no longer in the file.
Its windowed injection still does not move the view at boot on this machine; I
did not find why (the aim path's injection works in the same run), and the run
now says so instead of hiding it. `mouse look moves` fell from 27 to 16 because
the aim now converges sooner.

The `SCRIPT ERROR: Trying to cast a freed object` at `meadow.gd:732` in these
logs is pre-existing: it is in the before logs and in the suite logs, and it is
game code, not this piece.

## 5. The 250 note — **CORRECTED**

Five lines called out by audit 251, each with a "Corrected by audit 251" block
under it in `docs/qa/250-harness.md`:

| 250 said | Audit 251 found | Now |
|---|---|---|
| `candidates=199` is the turn's set | it is a camera 36 deg off; the turn adds 6 / 10 by its count, 21 / 33 by its other count | marked false; points at this note |
| "all 37 fallbacks were pitch" | the old script counted yaw and pitch into one number, so no before log can split them | marked not shown, with the evidence that pitch is the likely cause |
| "the route frees the First Spark" (250 lists it as newly passing) | it passed before; the practice ring is what correct aim starts | marked false |
| turns 25, both sizes | 23 at 1920, 25 at 1152 | marked a run number, not a constant |
| "1152x648 canvas" at a 1920 window | the visible canvas there is 1184 wide | marked, and the `qa_base` comment fixed |

Also recorded in the 250 note, and left alone here: `qa_base._pitch_to()` still
converges on `explorer.camera.rotation.x`, the clamped chase-camera quantity 250
removed from the route. 163 scripts extend `qa_base`, so a pitch target above the
camera clamp is not reachable through the shared harness. That is a piece of its
own; this piece does not touch it.

---

## What a reader may trust after this

**Measurements — quote these.**

- `MATS182 TURN ... expect= measured=` at both sizes: 22 injected window pixels,
  the angle they should turn, and the angle the game's camera turned.
- `MATS182 AIM ... view_yaw= view_pitch=` and `control_yaw=`: the game's own view
  before and after the turn, read from the live camera.
- `MATS182 SCAN meshes= in_turn_view= new_materials=` and `MATS182 candidates=`
  as of this piece: a real world-point frustum count of the view the turn shows.
- `LOOK_GAIN ... source=measured` and `MATS182_TOTAL materials= sum_cost= mean=`:
  the first is a 200 px injection read from the view's own yaw; the second is
  first-draw frame deltas on one machine, one run, with the noise both 250 and
  251 recorded.
- `LOOK_GAIN ... source=MODEL` and `FIRSTFIVE LOOK_GAIN ... source=MODEL`: named
  models, printed by name, never a measurement.

**Not measurements — do not quote.**

- Audit 251's 6 and 10 as "the turn's set". This piece cannot reproduce them; it
  gets 20 and 31, and the audit's own basis count (21 / 33) agrees with that.
- `MATS182 LATE` is a diagnostic, not a game view.
- `pitch_ceilings`: how often a pitch could not be shown, not how far it fell
  short.
- Anything under 60 materials in `MATS182_TOTAL` as a frame-time speed-up.

**Route, for the record.** `qa_first_five`'s printed line changed only in its
labels, and the route is unchanged in what it measures:
`look_fallbacks=0, pitch_ceilings=0, move_fallbacks=0, teleports=0,
soft_locks=0` at both sizes, `turn_injections=24` at 1920 and 23 at 1152,
`pitch_injections=5` and 6. Failures were 11 at 1920 and 9 at 1152 in this run
(the audit had 9 at both): two walking checks, "The sapling hint is earned by
walking, not teleporting" and "Walking to the answer stone picks up the spoken
answer", flipped and flipped back, and this run's `worst_fps` was 6.7 while the
suite was starting. None of the route's failures is a fallback, and none is
caused by a print label.

## Suite

```
suite run 2026-12-13 18:07:37 UTC
commit=9b192c6e86fca49af077e9921d5db0af7d293ed4
tree=clean
entries=71
pass-lines=3245
fail-lines=0
exit=0
verdict=SUITE PASSED
```

`docs/qa/252/suite-summary.txt` is that file, and
`docs/qa/252/suite-character_beats.log` is the one entry this piece touched. It
printed `LOOK_GAIN per_px=0.004512 source=measured sensitivity=1.20` and
`Character beats smoke: 0 failure(s), mouse look moves=232 fallbacks=0`.

**71 entries, 3,245 pass-lines, 0 fail-lines, exit 0 — the same as 249, 250 and
251.** The counts cannot move from this piece's other changes: `qa_182_mats` and
`qa_first_five` are not suite entries, and `qa_base` is a harness whose lines are
not `PASS` lines (the suite counts lines that start with `PASS`).
`character_beats` is a suite entry and its printed `LOOK_GAIN` line changed shape;
its checks and its `PASS` lines did not, so the counts stayed put.

The earlier run of this suite was cut off at 10 of 71 entries when this session's
runner restarted mid-turn. It was thrown away, not counted, and this is a fresh
run of all 71 entries in a fresh folder.

## Verification summary

| Run | Result |
|---|---|
| `qa_182_mats`, before, 1920x1080 | `candidates=199`, `in_turn_view=1246`, 4 checks 0 failures |
| `qa_182_mats`, before, 1152x648 | `candidates=204`, `in_turn_view=1247`, 4 checks 0 failures |
| `qa_182_mats`, after, 1920x1080 | `candidates=20`, aim yaw 0.6750 = view yaw 0.6750, turn -0.043956 = expected, 4 checks 0 failures |
| `qa_182_mats`, after, 1152x648 | `candidates=31`, aim yaw 0.6477 = view yaw 0.6477, turn -0.071280 = expected, 4 checks 0 failures |
| `character_beats`, before, windowed, both sizes | `LOOK_GAIN per_px=0.002700` with no marker (the fallback), 0 failures |
| `character_beats`, after, windowed, both sizes | `LOOK_GAIN unmeasured ...` then `source=MODEL`, 0 failures |
| `character_beats`, after, headless | `LOOK_GAIN per_px=0.004512 source=measured`, 0 failures |
| Route, after, both sizes | `look_fallbacks=0`, `pitch_ceilings=0`, labels only changed |
| Full suite | 71 entries, 3,245 pass-lines, 0 fail-lines, exit 0, `SUITE PASSED` |
