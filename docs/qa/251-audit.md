# 251 — audit of piece 250

250 made a large claim about our own measuring tools. This piece tests that
claim on its own runs. It changes no code, no version string and no build.

**State checked first.** `git rev-parse HEAD` and `origin/godot-development` both
gave `eb29fd6eb35bf00a8f13bb21fe9f235c10dc8939`, branch `godot-development`,
`git status --porcelain` empty, `godot/VERSION` and `godot/project.godot` both
`godot-alpha.11.56`. Build 11.56 stays sealed: this piece read
`godot/build/windows-11.56-final/` and its zip only, wrote neither, and
`sha256sum -c SHA256SUMS` still gives **18 of 18 OK** in that folder.

**What 250 changed.** `git diff --name-status a631a6a eb29fd6` lists the note,
its 13 log files, and exactly three scripts: `godot/tools/qa/qa_base.gd`,
`godot/tools/qa/qa_182_mats.gd`, `godot/world/qa_first_five.gd`. No game file,
no asset, no version string moved (`git diff a631a6a eb29fd6 -- godot/VERSION
godot/project.godot` is empty). 250 says its probe
`godot/tools/qa/qa_250_harness.gd` was deleted; it is not in the commit and not
in the tree, so its numbers cannot be re-run from the tree. **PROVEN.**

This audit used its own temporary probe, `godot/tools/qa/qa_251_audit.gd`,
written for this piece and deleted before the commit. It measures the gain from
`explorer.rotation.y`, not from the game's gain function, and it counts
candidate materials three ways. Its logs are `docs/qa/251/probe-1920x1080.log`
and `probe-1152x648.log`.

Commands, in `godot/`:

```bash
"$GODOT" --path . --audio-driver Dummy --resolution 1920x1080 --fixed-fps 60 \
  --script res://tools/qa/qa_251_audit.gd -- ../docs/qa/251
# same at 1152x648
"$GODOT" --path . --audio-driver Dummy --resolution 1920x1080 --fixed-fps 60 \
  --script res://tools/qa/qa_182_mats.gd -- ../docs/qa/251
"$GODOT" --path . --audio-driver Dummy --resolution 1920x1080 -- \
  --qa-first-five --qa-out=../docs/qa/251/route-1920x1080 \
  --qa-first-five-budget=180 --data-root=../docs/qa/251/data-1920x1080
# same at 1152x648
```

The "before" runs put the three `a631a6a` versions back with `git show`, ran,
then restored them with `git checkout --`; `git status` after the restore showed
only this piece's new files.

---

## 1. Look gain — **PROVEN**

My probe boots with no Play click of its own and reads the state after the
harness's boot:

```
A251 BOOT look_gain=0.000000 measured=false active=false
LOOK_GAIN unmeasured (explorer inactive: the cold open still holds it)
```

The boot injection is refused, nothing is measured, and the fallback constant is
not left in `look_gain`. Then, with the explorer active, the probe injects
**200 window pixels** and reads the view's own yaw:

| Window | 100 px | 200 px | per px | printed `per_px` | model |
|---|---|---|---|---|---|
| 1920x1080 | -0.199800 | -0.399600 | 0.001998 | 0.001998 | 0.001998 |
| 1152x648 | -0.324000 | -0.648000 | 0.003240 | 0.003240 | 0.003240 |

- 100 px turns half of 200 px at both sizes (delta 0.000000). The chain is linear.
- `|per_px|` equals `LOOK_STEP x sensitivity / window_scale` at both sizes to
  0.00002, and equals the printed `source=measured` number to 0.00002.
- A second 200 px measurement after all the other work agrees to 0.000000.
- The probe confirms the physical claim: with the explorer inactive, a 200 px
  injection moves the view by **0.000000**.

**The marker works.** At boot the line is `LOOK_GAIN unmeasured (explorer
inactive: the cold open still holds it)`; `look_gain` stays 0 and
`look_gain_measured` stays false. `_aim_gain()` prints `source=MODEL` once if a
run still cannot measure. In `qa_base` no path prints a number it did not
measure without a word.

**Two smaller points.**

- The gain is negative in sign: +1 injected px turns the yaw **-0.001998 rad** at
  1920. 250 prints it positive. Its callers divide a signed angle by it, so the
  route lands, but a reader who multiplies pixels by the printed number gets the
  wrong sign.
- The window scale is right, but the note's words are not: at a 1920x1080 window
  `root.get_visible_rect().size.x` is **1184**, not 1152, and 1920/1184 =
  1.6216. The base canvas is 1152x648; the visible canvas at 1920 is 1184 wide.
  Three independent reads agree: window/canvas 1.6216, `get_screen_transform()`
  1.6216, `look_window_scale()` 1.6216.

**Paths that still print a number they did not measure** (all found by reading,
none in `qa_base`):

- `godot/world/qa_first_five.gd:140` prints `FIRSTFIVE LOOK_GAIN per_px=` with
  no source. It is the game's gain function divided by the scale — a model. Its
  own `LOOK_TURN expect=... measured=...` lines validate it in the same run.
- `godot/tools/qa/qa_182_mats.gd:91` prints `MATS182 LOOK_GAIN per_px=` with no
  source. It is the same model, and this script never measures a turn against
  it (see item 2).
- `godot/tests/character_beats_smoke.gd` keeps `var look_gain := 0.0027` and a
  `_measure_look_gain()` that prints the constant **with no marker** when the
  200 px injection moves nothing. It is the only remaining silent fallback in
  the look path. It is a suite entry (`run_suite.sh` line 45). On this machine
  its measurement works: in this suite run it printed
  `LOOK_GAIN per_px=0.004512 sensitivity=1.20`, so the silent path did not run
  here. (That window is smaller than the canvas, scale 0.718, which is why its
  per-pixel gain is larger than the canvas gain.)

---

## 2. Pixel scale — **PROVEN on `qa_first_five`, FALSE on `qa_182_mats`**

**The route.** My own runs, fresh, both window sizes:

```
1920  FIRSTFIVE LOOK_GAIN per_px=0.001665 canvas=0.002700 window_scale=1.6216
1920  FIRSTFIVE LOOK_TURN px=-355.21 expect=0.591422 measured=0.591422 window_scale=1.6216
1920  FIRSTFIVE LOOK_TURN px=457.94 expect=-0.762475 measured=-0.762475 window_scale=1.6216
1920  FIRSTFIVE LOOK_PITCH px=-430.07 expect=0.716064 measured=0.716617 camera=-0.1511
1152  FIRSTFIVE LOOK_GAIN per_px=0.002700 canvas=0.002700 window_scale=1.0000
1152  FIRSTFIVE LOOK_TURN px=-219.05 expect=0.591422 measured=0.591422 window_scale=1.0000
1152  FIRSTFIVE LOOK_TURN px=282.40 expect=-0.762475 measured=-0.762475 window_scale=1.0000
1152  FIRSTFIVE LOOK_PITCH px=-263.90 expect=0.712524 measured=0.712524 camera=-0.1507
```

The same angle needs 355.21 px at 1920 and 219.05 px at 1152: ratio 1.6216, the
window scale. Yaw is exact at both sizes to 6 decimals. Pitch is 0.000553 rad
short at 1920 and exact at 1152. **250's claim holds for this script.**

**`qa_182_mats` does not agree.** Its turned camera is built from absolute world
directions:

```gdscript
look_camera.look_at(eye + Vector3(-sin(angle), 0.0, -cos(angle)), Vector3.UP)
```

That is the world -Z direction turned by `+angle`. It is not the explorer's own
view. Two errors are in it:

1. It ignores her yaw. At the point the scan runs (boot, control, a few
   frames — the probe's read at the same point), her explorer yaw is
   **0.5096 rad** and her camera's world yaw is **0.7190 rad**.
2. The sign is reversed: +22 injected px turn the view by **-0.043956 rad** at
   1920, and the code turns the camera by **+0.043956**.

My probe reads the camera the game really shows after the injection:

| Window | her camera yaw | real yaw after 22 px | `qa_182_mats` camera yaw | error |
|---|---|---|---|---|
| 1920x1080 | 0.7190 | 0.6750 | 0.0440 | **36.16°** |
| 1152x648 | 0.7190 | 0.6477 | 0.0713 | **33.03°** |

So 250's aim fix is right in one of the two scripts it changed, and wrong in the
other. The note says both were fixed; the probe shows otherwise.

---

## 3. `candidates=0` — cause **PROVEN**, fix **PARTIAL**, the 199 set **FALSE**

**What was wrong is as 250 says.** With the `a631a6a` scripts my run gives:

```
MATS182 LOOK_GAIN per_px=0.003240 step=0.0027 sensitivity=1.20
MATS182 candidates=0
FAIL: The turn brings new material into view
FAIL: At least one material was timed
QA qa_182_mats: 4 check(s), 2 failure(s)
```

My probe confirms the two-part cause from outside: with local-space AABB points
**all 1344 visible meshes test as in view** in both cameras, so the "new" set is
empty; with world points the set is real. The fix from local to world points is
correct and needed. A probe bug, not content. **PROVEN.**

**The count is not what it claims.** With the current scripts, my runs:

```
1920  MATS182 SCAN meshes=1345 in_turn_view=1246 new_materials=199
1920  MATS182 candidates=199
1920  QA qa_182_mats: 4 check(s), 0 failure(s), 32 s
1152  MATS182 SCAN meshes=1345 in_turn_view=1247 new_materials=204
1152  MATS182 candidates=204
1152  QA qa_182_mats: 4 check(s), 0 failure(s), 36 s
```

The 199 exist and the four checks pass. But the view that found them is 36° from
the view a real 22 px turn gives. My probe counts the materials a real injection
adds, from the camera the game actually shows:

| Window | real turn's new materials | same-run `qa_182_mats`-style set | shared | in the set but not from the turn |
|---|---|---|---|---|
| 1920x1080 | **6** | 200 | 6 | **194** |
| 1152x648 | **10** | 207 | 10 | **197** |

(The probe builds the set the same way; the script's own separate run printed
199 at 1920 and 204 at 1152, so the counts move by a few between runs.)

Every material a real turn adds is inside the reported set, and between 96% and
97% of the set is not from the turn. The probe also reproduces the size from a
basis turned by the yaw delta: 21 at 1920 and 33 at 1152. All three counts agree
that the turn adds a handful, not two hundred.

So `candidates=199` is a real frustum count of a wrongly aimed camera. It is not
"the material the turn brings into view", and the 60 first-draw timings that
follow it are not the turn's set either. `MATS182_TOTAL materials=60 sum_cost=10.7
mean=0.2` at 1920 and `sum_cost=83.3 mean=1.4` at 1152 in my runs show how much
the cost side moves run to run; 250's `mean=1.7` is one sample of that noise.

Content was never the problem, and still is not. **Not content: PROVEN. The set:
FALSE.**

---

## 4. The route look fallbacks — fallbacks **PROVEN**, "all pitch" **CLAIMED ONLY**, "frees the First Spark" **FALSE**

My "before" run puts the `a631a6a` scripts back and runs the route at 1920; the
"after" runs are fresh at both sizes.

| Run | turn injections | pitch injections | look fallbacks | pitch ceilings | failures |
|---|---|---|---|---|---|
| before, 1920x1080 | 84 | 177 | **36** | — | **12** |
| after, 1920x1080 | 23 | 6 | **0** | 0 | **9** |
| after, 1152x648 | 25 | 6 | **0** | 0 | **9** |

`move_fallbacks=0`, `teleports=0`, `soft_locks=0` in all three. 247's own json
had `turn=77, pitch=171, look_fallbacks=37`; my before run gives 36, the same
count within run variance. The fallback count is gone. **PROVEN.**

**The mechanism is proven.** My probe injects 900 px of pitch on an active
explorer: `look_pitch` pins at **1.3200** and the chase camera's
`rotation.x` reaches only **-0.6808**. The old `_pitch_to()` compared
`explorer.camera.rotation.x` against the ask, so once the view saturated the
comparison could never close and the loop kept injecting. That is the defect
250 describes, reproduced from outside.

**"All of them were pitch, none was yaw" is CLAIMED ONLY.** The old
`qa_first_five` counted both loops into one `look_fallbacks` variable and printed
no line per fallback; my before log has zero fallback lines (old code prints
none). The split cannot be read from any before log. The evidence supports pitch
as the cause — 177 pitch injections against 84 turn injections, and the pinned
pitch cannot converge — but no run counts the two apart. 250's `diag2` log is
from an instrumented script that is not in the tree.

**Failures 12 → 9 is real, at both sizes. The reason 250 gives is half wrong.**
Comparing the check names:

- Now passing, which failed before: "Zapping the gold-ringed sign starts
  practice", "Practice re-arms the board and hides its ring", and "The route
  reached the lesson with injected mouse and W input, with no fallback path".
  `practice_started` goes **false → true**. These three flips are consistent
  with correct aim, and only with it.
- 250 also says "The route frees the First Spark with a real zap" and "The First
  Spark survives the same disk reload" began to pass. **They passed before.** My
  before run has `lesson_first_solved=true` and neither name among its 12
  failures, and 247's json has the same 12 names with the First Spark check
  passing. The replay-ring practice is the thing correct aim starts; the Spark
  was already freed. **250 overstates this.**
- The checks count also grows 40 → 47 because the practice path is now reached,
  which is why 3 cleared failures give 47 checks and 9 left.

**The child was never wedged.** Before and after: `soft_locks=0`,
`move_fallbacks=0`, `teleports=0`, `route_complete=false` for the same reason in
both (the pre-existing sunbeam and veil checks), and the walk checks pass at both
sizes. The route reaches the lesson in the before run too. **PROVEN.**

---

## What a reader may trust after 250

**Measurements — quote these.**

- `LOOK_GAIN per_px=... source=measured ...` from `qa_base`. It is 200 injected
  window pixels read from the view's own yaw, and it agrees with an independent
  measurement to 0.00002. 0.001998 at 1920x1080, 0.003240 at 1152x648 on this
  machine, slider 1.20.
- `FIRSTFIVE LOOK_TURN px= expect= measured=` and `LOOK_PITCH` lines at both
  window sizes. Exact for yaw, within 0.0006 rad for pitch.
- `turn_injections`, `pitch_injections`, `look_fallbacks`, `pitch_ceilings`,
  `move_fallbacks`, `teleports`, `soft_locks` in `first_five.json`. Injected
  events and named fallbacks; `look_fallbacks=0` at both sizes.
- `MATS182 SCAN meshes= in_turn_view=` — a real world-point frustum count.
- `MATS182_TOTAL materials= sum_cost= mean=` — first-draw frame deltas, one
  machine, one run, strong noise (my 1920 run: mean 0.2; 250: 1.7; my 1152 run:
  1.4). Do not quote as a speed.
- The 71-entry suite counts.

**Models or fallbacks — do not quote as measurements.**

- `FIRSTFIVE LOOK_GAIN per_px=` and `MATS182 LOOK_GAIN per_px=` — the game's
  gain function divided by the window scale. No source word. The route validates
  its own number in the same run; `qa_182_mats` does not.
- `MATS182 candidates=` and its `TURN expect=` — the count belongs to a camera
  36° off the child's view (item 3). The number is measured; the name is wrong.
- `canvas_gain=` on a `per_px=` line — what the game asks per canvas pixel, not
  what an injected window pixel gets.
- `source=MODEL` — the model, printed by name.
- `character_beats_smoke`'s `LOOK_GAIN per_px=0.002700` when its injection fails
  — a silent fallback. It did not trigger here.
- `pitch_ceilings` — how often a pitch could not be shown, not how far it fell
  short.
- `qa_base._pitch_to()` (used by **163** scripts that extend `qa_base`) still
  converges on `explorer.camera.rotation.x`, the same saturated quantity 250
  removed from the route, and falls back through `Explorer._look` when it does
  not move. `qa_first_five` was fixed; the shared harness was not. A pitch
  target above the camera clamp is not reachable through it.

**Not suite entries at all.** `qa_182_mats` and `qa_first_five` appear nowhere in
`run_suite.sh`. The only look-related suite entry is `character_beats`
(`tests/character_beats_smoke.gd`). A green suite says nothing about any number
in this note except its own counts. 250 says this; it is true.

**Numbers we have been quoting that were never measured.**

- `0.0027` (and `0.002700`) as the per-injected-pixel gain, printed by every
  `qa_base` probe before 250, including 247's route logs. It was a fallback from
  a dead injection, not a measurement. At sensitivity 1.2 it was 83% of the real
  canvas gain, and at a 1920 window it asked 35% more per pixel than the view
  delivers (0.0027 against 0.001998), so every such aim under-turned.
- `0.003240` as the per-pixel gain at a 1920 window. It is the canvas gain;
  the window gain is 0.001998.
- `candidates=199` as "the material the turn brings into view". A real 22 px turn
  adds 6 (1920) or 10 (1152).
- `turns 25` — my runs give 23 at 1920 and 25 at 1152. It is a run number, not a
  constant.
- "1152x648 canvas" at a 1920 window — the visible canvas there is 1184 wide.

---

## Suite

```
suite run 2026-12-13 17:11:03 UTC
commit=eb29fd6eb35bf00a8f13bb21fe9f235c10dc8939
tree=dirty
entries=71
pass-lines=3245
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**71 entries, 3,245 pass-lines, 0 fail-lines, exit 0 — the same as 249 and the
same as 250.** The counts cannot move for this piece: it changed no code, and
none of the four scripts involved (`qa_base`, `qa_182_mats`, `qa_first_five`, the
probe) is a suite entry. The count is evidence that the tree is healthy, not
evidence about any 250 claim.

`tree=dirty` is this piece's untracked note and logs at the time the summary was
written; the tracked tree is exactly `eb29fd6`. The audit probe was deleted
before the commit, so no code from this piece remains.

## Verdict

| Item | 250 says | This audit |
|---|---|---|
| 1. Look gain | measured, source printed, fallback marked | **PROVEN** (sign and canvas width caveats) |
| 2. Pixel scale | both scripts agree to 1.0000 | **PROVEN for `qa_first_five`; FALSE for `qa_182_mats`** (36.2° / 33.0° off) |
| 3. `candidates=0` | probe bug, now 199, not content | **cause PROVEN, not content PROVEN, fix PARTIAL, the 199 set FALSE** (real turn: 6 / 10) |
| 4. 37 fallbacks | all pitch, failures 12→9, Spark freed | **fallbacks PROVEN (36→0), 12→9 PROVEN, "all pitch" CLAIMED ONLY, "Spark freed" FALSE** |

The note overstates the aim fix in `qa_182_mats`, the meaning of `candidates=199`,
the "all were pitch" split and the First Spark. It understates one thing that
matters more: `qa_base._pitch_to` still watches the clamped chase camera, and 163
scripts use it. The biggest claim — that a printed gain is a measurement with a
printed source — holds.
