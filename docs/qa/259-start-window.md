# 259 — the game opens in the display's window, and `beat_gate_pass` is telling the truth

Work toward 11.57. **No build was cut**, `godot/VERSION` is still
`godot-alpha.11.56`, `godot/build/windows-11.56-final/` was not opened, and no
save key or save format moved. The 2,500 ms veil ceiling and every frame band are
unchanged.

Start: `HEAD = origin = 20a2335`, branch `godot-development`, tree clean.

Machine: AMD Ryzen Z1, 12 logical cores, AMD Radeon Graphics (integrated), Godot
4.7.2, OpenGL 3.3 compatibility, Windows. Display 1920x1080, usable 1920x1044.

## Job 1 — the start window is the display

**Verdict: done and measured.** The game opens in a window the size of the
display's usable area (1920x1044 here) instead of the 1280x720 override. The
entry veil at that window is **2,138 ms median against 2,534 ms** in the old
start, all five new runs under the 2,500 ms ceiling, and the route's handoff
check passes in all five where it failed in all five old runs. Stretch and scale
are untouched, so the child's view is the same view at a bigger window.

### What it does

`project.godot` still asks for the old window
(`window_width_override=1280`, `window_height_override=720`) — that is now only
the fallback. After the video settings load, `hud._start_window()` asks
`VideoQuality.start_window()` for the display's usable rect:

```
START_WINDOW before=1280x720 ask=(1920, 1044) got=1920x1044 ok=true screen=(1920, 1080) usable=(1920, 1044) mode=0 vsync=1
```

- **Never above the display.** The request is `min(usable, screen)`, so a
  1280x720 handheld asks for 1280x~720, not for anything larger.
- **Fallback is the old window.** If the desktop refuses, `ok=false` and the
  window keeps the size it had, which is the 1280x720 start. The request is
  repeated up to three frames because the first size request after boot is
  sometimes swallowed (a note `qa_region_tour.gd` already carries).
  **Corrected by audit 260:** this held for a refusal only at the time: a request
  the desktop *clamped* left the window at the clamped size, not at the old one,
  because `start_window()` never set the old size back. **Corrected again by
  261:** a clamp now restores the old size and position and reports `clamped=…`,
  so a clamp and a refusal land in the same place. No clamp was forced, here, in
  260 or in 261, so the sentence is code, not a measurement.
- **A runner's own size wins.** A QA run that passes `--resolution` is left
  alone — the engine consumes that switch before scripts see the arguments, so
  the signal is the window itself:
  `START_WINDOW skipped=runner sized it window=1152x648 project=(1280, 720)`.
  Runs started by a QA runner (`STARLIGHT_QA_GRABBER` set) are left alone too:
  `START_WINDOW skipped=qa window=1280x720 vsync=1`.
- **A child's fullscreen choice wins.** `VideoQuality.set_fullscreen()` runs
  first; if it is on, `START_WINDOW skipped=fullscreen`.
- **No stretch or scale change.** `window/stretch/mode="canvas_items"` and
  `aspect="expand"` are as they were, so the canvas is still the 1152x648 base
  scaled up: the route reports `render=1152x648` in the old window and
  `render=1191x648` in the new one. Every HUD element keeps its anchor rule; the
  canvas is 39 px wider, not a different layout system.

### Old start against new, five rounds, one batch

`godot/tools/qa/windows/qa_259_start.ps1 -Rounds 5`. Each round runs the packaged
first-five route twice: **old** = the project's own window (1280x720), **new** =
no size on the command line, so the game sizes itself to the display. One tree,
one cache (48 shader files, 23 AMD), same desktop: 262–269 processes before every
run, the same count in both halves.

| Round | Old window | Old veil | New window | New veil | Change |
| --- | --- | --- | --- | --- | --- |
| 1 | 1280x720 | 2,593 | 1920x1044 | 2,128 | −465 |
| 2 | 1280x720 | 2,534 | 1920x1044 | 2,147 | −387 |
| 3 | 1280x720 | 2,565 | 1920x1044 | 2,138 | −427 |
| 4 | 1280x720 | 2,531 | 1920x1044 | 2,154 | −377 |
| 5 | 1280x720 | 2,505 | 1920x1044 | 2,135 | −370 |
| **median** | | **2,534** | | **2,138** | **−396 (−15.6%)** |

**Audit 260 re-ran this exact batch** (`qa_259_start.ps1 -Rounds 5`, one batch,
output `godot/build/qa/260/start`): old **2,098 / 2,564 / 2,476 / 2,499 / 2,701
(median 2,499)**, new **2,139 / 2,134 / 2,125 / 2,183 / 2,147 (median 2,139)**,
**−360 ms**. The **new** start reproduces to the millisecond (2,139 against
2,138). The **old** start does not: its spread was 603 ms in that batch against
88 ms here, and **3 of its 5 runs are already under the 2,500 ms ceiling with 47
checks and 0 failures** (2,098 / 2,476 / 2,499). So this note's "0 of 5" under
the ceiling and "fails in all five old runs" are not stable results — the old
window sits on the ceiling, and whether it fails is a coin toss on that batch.

| | Old start | New start |
| --- | --- | --- |
| Veil, five runs | 2,505–2,593, median **2,534** | 2,128–2,154, median **2,138** |
| Under the 2,500 ms ceiling | 0 of 5 | **5 of 5** |
| Route checks | 47 checks, **1 failure each** (the veil) | 47 checks, **0 failures each** |
| Worst frame in the route | 143.9–150.0 ms | 137.1–150.0 ms |
| Stage `turn` | 1,915–1,962 | 1,616–1,639 |
| Stage `labels` | 416–523 | 359–385 |
| Frame rate the route measured | 116.7–122.0 fps | 94.5–97.3 fps |

The two stages that carry the entry (the island's first wide draw and the label
atlases) are 16–20% cheaper at the display window, which is 258's finding
reproduced from the other direction. **Audit 260:** on its batch's medians they
are **−15.8%** (`turn` 1,951 → 1,642) and **−14.4%** (`labels` 431 → 369), and
its old `labels` spread **369–484**, not this note's 416–523. The entry case is now **2,138 ms median,
362 ms inside the ceiling**, and the route's handoff check passes at the shipped
start for the first time.

The frame rate column is lower at the new window because the route disables
vsync for its measured slice and the larger window has more pixels to present;
the frame budget it is gated on is a 22.2 ms bar, and the worst frame did not
get worse (job 2).

### The route at both sizes under the new code

One run each, fresh save roots, `--resolution` given so the start window keeps the
requested size (the new code prints `skipped=runner sized it`), same machine:

| Window | Render | Veil | Handoff check | Route | Worst frame | p95 | fps |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1920x1080 (window 1920x1050) | 1184x648 | **2,053 ms** | **pass** | 47 checks, 0 failures | 143.8 ms | 11.7 ms | 117.6 |
| 1152x648 | 1152x648 | **2,470 ms** | **pass** | 47 checks, 0 failures | 146.5 ms | 10.4 ms | 128.3 |

Neither size got worse: the 1920 veil is 2,053 ms against 258's 2,076–2,175 and
the 1152 veil is 2,470 ms against 258's 2,501–2,618. **The 1152 size is still on
the ceiling** — this one run passed by 30 ms, which is inside the spread that size
showed in 258, so it is not claimed as fixed. The worst frame is unchanged
(143.8 / 146.5 ms against 258's 137–150).

## Job 2 — `beat_gate_pass`: what it tests, what it reads, why it is false

**Verdict: the gate is right and the game is slow.** `beat_gate_pass` is false
because the route really does produce four to seven frames of 128–150 ms inside
its measured beats, in **14 of 14 runs**, at the same three route stages. It is
not a naming fault, not a measurement fault, and not 257's or 258's doing. The
bar is unchanged.

### What it tests

`qa_first_five.gd:956-981`. A frame counts as "in a beat" when the route's own
stage marker for its moment is one of nine names: `mossy_vines`, `golden_bud`,
`grove_arch`, `physical_lesson`, `physical_carry`, `replay_ring`,
`practice_carry`, `second_pass_ring`, `second_pass_bud`. The marker holds until
the next `_stage()` call, so a beat window is the whole stretch between two
stages. **Corrected by audit 260:** 20.9 s to 29.9 s is `physical_lesson`;
`physical_carry` runs **29.94 s to 31.86 s**, about 190 frames. The four stalls
below still land inside `physical_carry`, `second_pass_bud` and
`second_pass_ring`.

```gdscript
var beat_gate_pass := beat_p95 <= 22.2 and beat_over_budget <= 1
```

Two conditions, both in milliseconds against the 45 fps budget:

- `beat_p95 <= 22.2` — the 95th percentile of the frames inside those windows.
- `beat_over_budget <= 1` — at most **one** frame inside those windows may exceed
  22.2 ms. The owner rule in the comment above it: a single one-off hitch is
  tolerable, a repeatable one is not.

`beat_gate_pass` then feeds `performance_pass` together with mean fps 75, the
whole-route p95, `over_budget <= max(3, ceil(frames * 0.001))` and `handoff_pass`.

### What value it reads

| Run (258's batch) | fps | beat p95 | beat frames over 22.2 ms | limit | gate |
| --- | --- | --- | --- | --- | --- |
| r1 1920x1080 | 115.6 | **11.67** | **7** | 1 | false |
| r1 1152x648 | 123.1 | 10.55 | 4 | 1 | false |
| r2 1920x1080 | 116.1 | 11.67 | 4 | 1 | false |
| r2 1152x648 | 126.5 | 10.42 | 4 | 1 | false |
| r3 1920x1080 | 116.0 | 11.67 | 4 | 1 | false |
| r3 1152x648 | 126.8 | 10.61 | 6 | 1 | false |
| r4 1920x1080 | 115.0 | 11.67 | 6 | 1 | false |
| r4 1152x648 | 124.6 | 10.61 | 4 | 1 | false |
| r5 1920x1080 | 114.7 | 11.67 | 4 | 1 | false |
| r5 1152x648 | 126.7 | 10.07 | 4 | 1 | false |

**The p95 passes every time (10.07–11.67 ms against 22.2). The count fails every
time: 4–7 against a limit of 1.** The whole-route count is also over its own
limit in 3 of the 10 (`frames_over_budget` 7, 6 and 6 against a limit of 5), so
`performance_pass` fails on two counts, not one.

### Why: the same four stalls at three beats, in every run

The worst frames of the 10 runs in 258 and the 4 in this piece (`>100 ms` only;
this note's heading said "14 runs in this piece" — 10 of them are 258's):

| Run | The frames over 100 ms |
| --- | --- |
| 258 r1 1920x1080 | 144.6 @35.6 `second_pass_bud`, 144.5 @37.9 `second_pass_bud`, 143.9 @31.1 `physical_carry`, 140.1 @30.8 `physical_carry`, 138.5 @39.8 `second_pass_ring` |
| 258 r1 1152x648 | 147.6 @40.1 `second_pass_ring`, 145.2 @35.9 `second_pass_bud`, 140.2 @30.9 `physical_carry`, 120.3 @31.3 `physical_carry` |
| 258 r2–r5, both sizes | the same four: `physical_carry` ~30.9–31.3, `second_pass_bud` ~35.5–37.1, `second_pass_ring` ~39.7–41.3 |
| 259 background window | 142.1 @40.2, 138.7 @36.0, 133.3 @30.9, 128.6 @30.6 |
| 259 foreground window | 148.0 @40.3, 138.1 @36.1, 133.3 @31.0, 130.0 @30.8 |
| 259 sprite warm on (`STARLIGHT_QA_SPRITE_WARM=1`) | 146.0 @31.1, 142.5 @30.7, 141.7 @40.7, 131.3 @36.4 |
| 259 `--fixed-fps 60` | 148.1 @40.6, 145.3 @37.9, 143.3 @30.9, 140.8 @36.4, 118.9 @31.2 |

| audit 260, 10 fresh runs, both windows | the same four at `physical_carry` 30.8–31.4, `second_pass_bud` 35.5–37.4, `second_pass_ring` 39.7–41.6; worst 143.4–150.0 ms; 4–7 frames over the 22.2 ms bar in **10 of 10** |

Four stalls of **128–150 ms**, in the same three stages, at the same order, in
**14 of 14 runs**, at both window sizes, at both window states, with 257's sprite
warm both off and on, and with the frame clock pinned — and in **10 of 10 more**
runs re-made by audit 260 (24 of 24 across both pieces). The route's own record of
them is `beat_repeat_spikes: true` and `beat_stage_max_ms` of ~131–150 ms for
exactly `physical_carry`, `second_pass_bud` and `second_pass_ring`.

What those frames spent their time on, from the same report: `process` 8–18 ms,
`physics` 2–4 ms, `setup` ~0.5 ms, and the rest of the 140 ms in the render or
present. **Corrected by audit 260:** "process 8–18 ms" describes two of the four
frames only. The same column reads **481.7 and 813.6 ms** on the other two of
its runs' four stalls, which is the same impossible reading this note already
distrusts below; the column is not usable and the sentence should not rest on it. The 35.6 s frame reports 1,618 draw calls against ~500 in an ordinary
frame. The two `physical_carry` frames at 30.8 and 31.1 s sit beside the
`opening-spark-found` and `praise` voice events and a save. So the stalls are
first-time render work at those moments, not script and not physics — but I could
not name the resource.

### Ruled out

- **Not focus or the desktop.** Same tree, same batch, one run with the window
  brought to the front and one left behind: fps **117.0 against 160.6**, p95
  **11.67 against 8.51**, and **the same four stalls** (130.0/133.3/138.1/148.0
  against 128.6/133.3/138.7/142.1). The gate reads false in both.
- **Not 257's sprite stage.** With `STARLIGHT_QA_SPRITE_WARM=1` the same four
  appear (131.3–146.0 ms) and the count rises to 12 because that run was slower
  overall (veil 7,349 ms, load 8.9%).
- **Not `--fixed-fps`.** Pinned at 60 fps the route still reads 148.1 ms and the
  gate is false.
- **Not the route's pacing.** `qa_first_five.gd:191` disables vsync before the
  measured slice on purpose, so the ledger is uncapped (94–160 fps) rather than
  capped at one vblank. A boot probe confirms the *game* restores vsync after the
  entry sweep (`docs/qa/259-window-probe.log`: `vsync=1` before and after the
  veil); the 0 in the route report is the route's own choice.

### Where 256's `true` came from

`docs/qa/256/route-1920x1080/first_five.json` and its 1152 sibling read
`fps_mean` **60.000000**, every one of the twelve worst frames **16.6667 ms**,
`frames_over_budget 0`, `beat_frames_over_budget 0`, `beat_p95` 16.6667 — a run
whose whole ledger is a 60 fps cap, in which nothing can cross 22.2 ms. It also
measured a **shorter route**: 2,280 frames over 25.3 s, where today's route is
4,428 frames over 42.6 s (`physical_lesson` at 14.2 s then, 20.9 s now). It is
not a like-for-like reading of today's beats, and I could not reproduce it on
this tree in any mode I tried, `--fixed-fps 60` included (112.8 fps, gate false).

### What changed in the tool (and what did not)

- The report now records `focus_window`, `vsync_mode` and `engine_max_fps`, so a
  reader can see how the ledger was paced.
- The route brings its own window forward by default, with
  `--qa-first-five-no-focus` as the opt-out. A background window's fps is not the
  child's fps, and the value belongs in the report; measured, it changes fps and
  p95 and **does not** change the gate.
- **The gate, its two conditions and both bars are untouched.** Nothing was
  loosened, and the game's bar was not moved.

## Suite

`godot/build/qa/259-suite` on `20a2335` **with this piece's four file changes in
the tree** (`suite-summary.txt` says `tree=dirty`; the files are
`video_quality.gd`, `hud.gd` and `qa_first_five.gd` plus a new probe, and no
route or save behaviour changed):

```
commit=20a23351da386cd8ed026c98baab9c227045d0a5
tree=dirty
entries=71
pass-lines=3252
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**71 entries, 3,252 pass-lines, 0 `FAIL:` lines, exit 0, `SUITE PASSED`.** The
windowed entries also show the start window keeping a runner's own size, which
is what the whole suite depends on:

```
START_WINDOW skipped=qa window=1280x720 vsync=1
```

## Files

| File | Change |
| --- | --- |
| `godot/ui/video_quality.gd` | new `start_window()`: the display's usable area, capped to the display, reported back so a refusal is visible |
| `godot/ui/hud.gd` | `_start_window()` at boot: display size, old window as the fallback, a runner's size and a child's fullscreen respected, one `START_WINDOW` line |
| `godot/world/qa_first_five.gd` | the route holds the foreground by default (`--qa-first-five-no-focus` opts out) and the report records `focus_window`, `vsync_mode`, `engine_max_fps` |
| `godot/tools/qa/windows/qa_259_start.ps1` | new driver: old start against new start, five rounds, one batch |
| `godot/tools/qa/qa_259_window.gd` | new probe: window, vsync and frame rate before and after the entry sweep |

Evidence: `docs/qa/259/` (`start2/` summaries and logs, `focus/`, `spritewarm/`,
`fixedfps/`), `docs/qa/259-window-probe.log`.

## Not proved

- **Nobody played it.** Every input is injected; no child, no pad, no touch. The
  larger start window is seen in the route's numbers, not by a person.
- **One machine, one display.** The 1280x720 handheld case is argued from
  `min(usable, screen)` and was not run on a 1280x720 display.
- **A refused request was not forced.** The fallback exists in code and prints
  `ok=`; the window manager on this machine accepted every request.
- **What the 140 ms frames spend their time on is not named.** Not script, not
  physics, not the sprite warm, not focus, not the frame clock — and two of them
  report `process_ms` of 890 and 453 on a 144 ms frame, which cannot be a
  per-frame reading in this build, so I did not use that column.
- **`beat_gate_pass` is still false**, by design, because the stalls are real.
