# 258 — two loose ends from 257: the jump's real air time, and why 1152 reads slower

Work toward 11.57. **No build was cut**, `godot/VERSION` is still
`godot-alpha.11.56`, `godot/build/windows-11.56-final/` was not opened, and no
save key or save format moved.

Start: `HEAD = origin = 87f9fed`, branch `godot-development`, tree clean.

Machine: AMD Ryzen Z1, 12 logical cores, AMD Radeon Graphics (integrated), Godot
4.7.2, OpenGL 3.3 compatibility, Windows. Desktop is 1920x1080 at 150% scaling
(a 1280x720 logical desktop).

## Job 1 — the jump is 1.03 s, and the suite was reading the wall clock

**Verdict: the game's air time is 1.03 s (62 physics frames). The 0.89 s was a
wall-clock reading, not a jump the game makes. 257 touched no jump code and the
jump did not change. The harness caused it: it timed a physics event with
`Time.get_ticks_msec()`. It now counts physics frames. Band and expected numbers
unchanged.**

`movement_feel_smoke.gd:114-134` held the answer. `_measure_jump` awaits up to
150 physics frames and times the stretch with `Time.get_ticks_msec()`, so the
number it prints is however much wall clock the machine spent, not how long the
jump lasted in the game.

### What the physics really does

`Explorer.JUMP_SPEED 7.4`, `GRAVITY 16.5`, `APEX_GRAVITY 0.58` under
`APEX_WINDOW`, and the harness releases jump at frame 32, which lands at the
apex: **62 frames = 1.033 s at 60 ticks**, apex 1.75 m. Probe
`godot/tools/qa/qa_258_jump.gd` runs exactly that jump and reports the frame
count beside the wall time:

```
JUMP258 jump=1 frames=62 sim_s=1.033 wall_ms=1032 wall_per_frame=16.65 worst_gap_ms=31.4 apex=1.75 landed=true
JUMP258 jump=5 frames=62 sim_s=1.033 wall_ms=1035 wall_per_frame=16.69 worst_gap_ms=20.8 apex=1.75 landed=true
```

**62 frames on every jump of every run**, at both window sizes and under CPU
load:

| Where | Jumps | Frames | Wall clock | Apex |
| --- | --- | --- | --- | --- |
| headless, idle | 10 | 62, 62, 62, 62, 62, 62, 62, 62, 62, 62 | 1,028–1,035 ms | 1.75 m |
| headless, 6 of 12 cores busy | 20 | 62 in all 20 | 1,028–1,035 ms | 1.75 m |
| windowed 1920x1080 | 10 | 62 in all 10 | 1,013–1,040 ms | 1.75 m |
| windowed 1152x648 | 10 | 62 in all 10 | 1,019–1,040 ms | 1.75 m |

Logs: `docs/qa/258/jump-headless-idle.log`, `jump-loaded6-r1.log`,
`jump-loaded6-r2.log`, `jump-1920.log`, `jump-1152.log`. The loaded runs are
driven by `godot/tools/qa/windows/qa_258_jump.ps1 -Load 6`.

### The wall clock is not the physics clock

In headless the engine paces physics to real time, and the probe proves it: 600
awaited physics frames are 600 engine steps and 9,992 ms of wall clock (16.654 ms
per frame). But the same 62-frame jump timed with `--fixed-fps 60`, where engine
time is no longer the wall clock, reads:

```
JUMP258 clock awaited=600 engine_steps=600 wall_ms=735.6 wall_per_frame=1.226 sim_ms=10000.0
JUMP258 jump=1 frames=62 sim_s=1.033 wall_ms=104 wall_per_frame=1.68
JUMP258 jump=10 frames=62 sim_s=1.033 wall_ms=63 wall_per_frame=1.02
```

**The same 62-frame, 1.033 s jump, read by the harness's own clock, is 63–104 ms
in that run.** A wall-clock reading of a physics event is therefore not a reading
of the game at all — it can be an order of magnitude short, and it moves with
whatever the process's frame pacing is doing.

### The suite entry, run many times both ways

`movement_feel_smoke.gd` as 257 left it (wall clock), 12 runs — six headless, three
at 1920x1080, three at 1152x648:

| Runs | Air time printed | Result |
| --- | --- | --- |
| headless x6 | 1.03, 1.02, 1.02, 1.03, 1.03, 1.03 s | 0 failures each |
| 1920x1080 x3 | 1.01, 1.01, 1.01 s | 4 unrelated failures each (below) |
| 1152x648 x3 | 1.03, 1.03, 1.03 s | 4 unrelated failures each (below) |

**0.89 s did not appear in any of the 12**, nor in any probe jump (52 in total).
Six of the probe jumps and twenty more under load are the same jump as the entry's
and all read 1.028–1.035 s.

The four windowed failures are **not** this piece and not the air time: `The feel
harness starts on the floor`, `Run reaches 95% top speed in <=0.15 s (frame 30)`,
`Camera settles after the lead (0.2094 rad)`, `Glide buys at least 80% more ground
(13.64 vs 7.70 m)`. The entry is a headless entry (`movement_feel||` in
`run_suite.sh`, so `qa.ps1` runs it with `--headless`) and its staging depends on
the first-view sweep not running; a windowed process runs the sweep and the
staging drifts. The air-time check passed in all six windowed runs.

### The change: the reading is a count of physics frames

`godot/tests/movement_feel_smoke.gd`: `_measure_jump` counts the frames it awaits
and reports `frames / Engine.physics_ticks_per_second`. The message now prints
both, so a future reader sees the count and the seconds:

```
PASS: Jump returns to the floor (1.03 s, 62 frames)
PASS: Jump air time is 0.90-1.15 s (1.03 s, 62 frames)
```

**The band is 0.90–1.15 s and it was not widened; the expected numbers did not
move.** Ten runs with the change — six headless, two at 1920x1080, two at
1152x648 — read **62 frames and 1.03 s every time**, logs in
`docs/qa/258/feel/frames-*.log`. A real change to the jump still fails: the
check now measures the jump itself, and a 53-frame jump would read 0.88 s and
fail, which is exactly the signal we want.

### What I could not explain (job 1)

**Why that one suite reading was 890 ms.** At the machine's 16.65 ms per physics
frame, 0.89 s is the wall clock of 53 frames; the jump is 62 frames in every run I
can make, and load makes the wall reading **longer**, not shorter (20 jumps under
6 busy cores read 1.028–1.035 s). So it was not a shorter jump and not a busy
machine. I could not reproduce the value. What I can state is the class: the old
reading was a wall clock, and a wall clock can read a 62-frame jump as anything
from 63 ms to 1.04 s depending on how the process was paced — the fixed-fps run
above is that same defect at its extreme. The suite entry can no longer print a
number the game did not produce.

## Job 2 — the 73 ms at 1152: the window, not the pixels

**Verdict: not the tree, not the resolution, and not this piece. The cost follows
the *window*: any window smaller than the screen pays about 450 ms, DWM is idle,
and both sizes draw the same number of pixels. I did not find the mechanism
inside the engine's present path, and there is nothing to fix in game code, so
it is left as it is and the ceiling was not raised. On a quiet desktop the veil
is 2,076–2,175 ms at 1920×1080 (under its ceiling) and 2,501–2,618 ms at
1152×648 (over by 1–118 ms).**

### 257 compared two batches; this compares them one after the other

257 ran five runs at 1920 and then five at 1152, in two batches at different
desktop load. `qa_258_sizes.ps1` takes turns: 1920, 1152, 1920, 1152 … five
rounds, one tree, one cache, one desktop.

| Round | 1920×1080 veil | 1152×648 veil | difference |
| --- | --- | --- | --- |
| 1 | 2,100 | 2,598 | +498 |
| 2 | 2,142 | 2,501 | +359 |
| 3 | 2,161 | 2,583 | +422 |
| 4 | 2,121 | 2,612 | +491 |
| 5 | 2,125 | 2,512 | +387 |
| **median** | **2,125** | **2,583** | **+458** |

So the difference is real and repeatable, and it is **not** the batch: it follows
the window inside a single batch. Later batches added three more runs at each
size — the three-size batch (1920 = 2,104 and 2,175; 1280×720 = 2,558 and 3,165;
1152 = 2,604 and 2,587) and one more pair (1920 = 2,076, 1152 = 2,618). Eight
runs at each size:

| Size | Veils | Median |
| --- | --- | --- |
| 1920×1080 | 2,076 / 2,100 / 2,104 / 2,121 / 2,125 / 2,142 / 2,161 / 2,175 | **2,123** |
| 1152×648 | 2,501 / 2,512 / 2,583 / 2,587 / 2,598 / 2,604 / 2,612 / 2,618 | **2,593** |

### It is not the number of pixels

The report did not record what the 3D pass actually draws, so this piece added
`render_width` / `render_height` to `qa_first_five.gd` and the driver reads them
from `first_five.json`:

| Window asked | Window actually made | 3D pixels drawn | veil |
| --- | --- | --- | --- |
| 1920×1080 | 1920×1050 | **1184×648** | 2,100 |
| 1152×648 | 1152×648 | **1152×648** | 2,598 |

`project.godot` has `window/stretch/mode="canvas_items"` with a 1152×648 base
viewport and `aspect="expand"`, so the 3D pass renders at the base canvas and
the window is a *scale* of it. The larger window draws **2.8% more** pixels than
the smaller one and is 500 ms faster. A resolution explanation is impossible:
the two cases are the same 0.75 megapixels.

A third size settles the shape of the effect: **1280×720**, two runs, veil
**2,558** and 3,165 (the second ran while this agent's own window was busy). That
is the 1152 number, not the 1920 number. So the effect is a **step at “a window
smaller than the screen”**, not a gradient in area — 1280×720 and 1152×648 sit
within 40 ms of each other and 460 ms above 1920×1050.

### Every stage rises together, and the desktop is idle

| Stage | 1920 (5 runs) | 1152 (5 runs) |
| --- | --- | --- |
| turn | 1,567–1,639 | 1,960–2,020 |
| sprites | 8–10 | 9–10 |
| labels | 350–371 | 391–457 |
| hud | 44–62 | 47–61 |

The scene is the same 3,092 nodes and ~509 draw calls at both sizes, and the
retired sprite stage stays at 8–10 ms. The two moving stages are the island's
first wide draw (a driver compile on the main thread) and the label atlases
(font rasterization on the main thread); both are single-threaded work, and both
cost about 20% more in the smaller window. That is the signature of the main
thread being slowed, not of a stage that changed.

**DWM's own CPU was 0.00 cores in every run** (`dwm_cores` in the summaries), so
the desktop compositor is not the work. The extra CPU appears inside the engine
process instead: the route's own frame times are *lower* at 1152 (mean 8.13 ms
against 8.65 ms) and it runs more frames in the same wall time (4,720 against
4,428), so the game is not short of frames — one thread of it is simply slower
while the window is small.

**257's load column cannot decide this, and my first pass at it could not
either.** The driver starts `Godot_v4.7.2-stable_win64_console.exe`, which is a
launcher with 0 CPU; the engine is its *child*, so the column 257 called
“background CPU” was the all-process total minus a process that had done
nothing — it included the game. Re-measured that way the step still shows
(1.9% at 1920 against 9.0% at 1152 in one interleaved pair), but it cannot say
whether the second is the game or the desktop, and the corrected column I built
for it read 0 because the engine child has already exited when it is sampled.
What is left is the observation above: DWM idle, pixels equal, tree identical,
main thread ~20% slower, and no stage that changed.

### What stands in the way of a fix

The cost is in the path between the game's finished frame and the window when
that window is smaller than the screen. That path is the OpenGL driver and the
engine's display server; no game code in this tree is in it, and nothing in the
sweep, the scene, the draw count or the resolution moves with it. Naming it
needs a GPU/driver trace on this machine (RenderDoc or the AMD profiler), which
this tree cannot produce.

The one lever the tree owns is **the window the game starts in.**
`project.godot` asks for a **1280×720** window (`window_width_override`), and
that size pays the full ~460 ms — the shipped configuration is the slow case,
and its veil is 2,558 ms against a 2,500 ceiling before the child has done
anything. Starting the game in a window the size of the screen removes it, but
that is a player-visible change (the game would open maximised or full screen)
and it is the owner's decision, not a measurement fix, so it was not made here
and the ceiling stayed at 2,500.

### The route today, at both sizes

Same tree, same five rounds: **1920×1080 gives 47 checks and 0 failures**, with
`handoff_pass` true (`veil 2100 ms`) and `performance_pass` false only because
`beat_gate_pass` is false (7 frames over budget inside measured beats, max
144.6 ms). **1152×648 gives 47 checks and 1 failure**, the handoff check: `FAIL:
Handoff: veil 2598 ms (ceiling 2500), press to control 6394 ms`. A 1152 run exits
1 for that reason alone; a 1920 run also exits 1, for `beat_gate_pass`, which is
false in every run on this tree before and after 257, as noted.

## The suite

`godot/build/qa/258-suite` on `87f9fed` **with this piece's two file changes in
the tree** (`suite-summary.txt` says `tree=dirty`, and the two files are
`movement_feel_smoke.gd` and `qa_first_five.gd` — no game code):

```
commit=87f9fed6120ce6d0a39e1e37a5a5c7a7c6e32b70
tree=dirty
entries=71
pass-lines=3252
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**71 entries, 3,252 pass-lines, 0 `FAIL:` lines, exit 0, `SUITE PASSED`.** Where
257 was red, 258 is green:

```
PASS: Jump returns to the floor (1.03 s, 62 frames)
PASS: Jump air time is 0.90-1.15 s (1.03 s, 62 frames)
```

## Files

| File | Change |
| --- | --- |
| `godot/tests/movement_feel_smoke.gd` | the jump's air time is counted in physics frames instead of the wall clock, and both numbers are printed; band and expected numbers unchanged |
| `godot/world/qa_first_five.gd` | the route report gains `render_width` / `render_height` so a veil number can be compared with the pixels that were really drawn |
| `godot/tools/qa/qa_258_jump.gd` | new probe: the same jump, counted in frames and timed on the wall clock, plus whether the physics clock is the wall clock |
| `godot/tools/qa/windows/qa_258_jump.ps1` | new driver: the jump probe with N busy cores on the machine |
| `godot/tools/qa/windows/qa_258_sizes.ps1` | new driver: the packaged first-five route, two window sizes alternating inside one batch, cache state, desktop load, top CPU consumers |

Evidence: `docs/qa/258/` — the six jump logs and the two loaded summaries, the
`feel/` logs (12 runs on the old reading, 10 on the new one), and the three
route summaries (`sizes-interleaved.txt`, `sizes-three.txt`).

## Not proved

- **Nobody played it.** Every input is injected; no child, no pad, no touch.
- **One machine, one adapter** (AMD Radeon Graphics), one tree.
- **The 890 ms suite reading was not reproduced**, and I could not name what
  produced it; what I could prove is that the game's jump is 62 frames in every
  run I can make, and that the old reading was a wall clock (63–104 ms for the
  same jump under `--fixed-fps 60`).
- **The mechanism of the smaller-window cost was not found.** No GPU/driver
trace was taken; the conclusion rests on the render size, the step shape, DWM's
zero CPU and the uniform 20% on both main-thread stages.
- **The `desktop_pct` column of the new driver is wrong** (it reads 0 for the
game because the engine child has exited by sampling time) and is not quoted as
evidence anywhere above.
- **The 1152 veil is still over 2,500 ms** on a quiet desktop, 8 runs of 8.
- **`beat_gate_pass` is false in every route run**, before and after 257, and
  this piece did not chase it.
