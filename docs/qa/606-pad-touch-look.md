# Piece 606 — measure pad and touch look speed, and keep the mouse-only gain

26 December 2026. Branch `godot-development`, start HEAD `6937091` (605 record,
tree clean and level with origin; `git status` empty, `HEAD` = `origin`).
Code and guard commit **`511af18`** ("606: measure pad/touch/mouse look and
restore pad and touch rates doubled by 594"); this record and the suite logs are
the next commit. No build, no stamp (`godot/VERSION` stays `godot-alpha.11.75`),
no export, nothing on the Desktop changed. No threshold, bar or existing probe
check moved.

**Result:** at the 594 default sensitivity 2.0, a full gamepad stick turned at
**4.200 rad/s** (360 deg in 1.496 s) and a touch drag at **0.009 rad per injected
window px** (0.010 rad/canvas px), both **twice** the pre-594 rates (2.100 rad/s
and 0.0045 rad injected / 0.005 rad canvas). The mouse stays at its new 594
value (0.2785 deg/px, 0.004860 rad/px). I scaled only the pad and touch call
sites by 0.5, so full stick is back at **2.100 rad/s** (in the 2-3 rad/s comfort
band, 360 deg in 2.992 s) and touch is back at **0.0045 rad per injected px**
(0.005 rad/canvas px), while the comfort slider still scales every input.

## 1. What was measured and how

New probe: `godot/tools/qa/qa_606_pad_touch_look.gd` (alias `audit606_look` in
`run_suite.sh`). It boots a new profile with no saved comfort settings (same
new-profile pattern as `qa_594_look_sensitivity.gd`, settings file deleted at
start and restored at end), so `explorer.sensitivity` is the shipped default.
Windowed D3D12 at 1280x720 on the real tree; `window_scale=1.1111`
(`root.get_visible_rect().size.x = 1152`, measured with
`look_window_scale()`). Each input is measured **3 times** and the turn is summed
step by step (`angle_difference`), so a turn past a half turn cannot wrap and
read short.

| Input | How it is driven |
|---|---|
| Mouse | Real `InputEventMouseMotion` events via `Input.parse_input_event` in `qa_base._mouse_move()`, with `qa_look_input = true` so the captured-pointer path handles them. 30 events of 12 window px each (360 px over ~0.49 s, ~720 px/s). The gain line is also measured through `qa_base._measure_look_gain()` (200 px, same real chain). |
| Pad | The same per-physics-tick call the game makes when a pad is connected: `explorer._look(Vector2(1.0 * delta * 2.1 * PAD_LOOK_SCALE, 0.0))` for 30 physics ticks, with `delta = explorer.get_physics_process_delta_time()`. **No physical pad is attached to this machine**, so `Input.get_connected_joypads()` is empty and `_stick()` returns zero; `_stick` at axis 1.0 gives full stick (1, 0) from its deadzone formula `clampf((1.0 - 0.19) / 0.81, 0, 1)`. `PAD_LOOK_SCALE` is read from the game's own script constants (1.0 before 606, 0.5 after). This measures the shipped call site's maths, not a real thumbstick. |
| Touch | Real `InputEventScreenTouch` down at a free look spot (42% width, 55% height of the canvas, converted with `_window_point()`), then 30 real `InputEventScreenDrag` events of `relative = (12, 0)` window px each (360 px over ~0.48 s, ~720 px/s), then a touch up. `touch_mode` is reset after the run. |

Note on units: the game applies the canvas touch step `0.005 rad` to the
`event.relative` it receives; the window stretches a 1152-wide canvas into
1280 px, and Godot divides an injected window pixel by `window_scale` (the mouse
gain line shows the same division: 0.0027 x 2.0 / 1.1111 = 0.004860 rad/px).
So the same physical rate reads 0.0045 rad per injected window px where the
canvas formula is 0.005 rad per canvas px. The record gives both where useful.

## 2. Pre-594 baseline, measured on the old tree

`git log` shows the 594 code commit is `ad993eb` ("Fix ordered-list items
10-12..."), and its parent is **`c5c8d19`** (593 record). (`5403878` is the 603
record, *after* 594, so it is not the pre-594 tree.) A detached `git worktree` at
`c5c8d19` was created under `godot/build/qa/`, the same probe file was copied in
untracked, run with the project 4.7.2 console binary, and the worktree removed.
Log: `docs/qa/606/probes/baseline-c5c8d19.log`.

At `c5c8d19` the default sensitivity is **1.000**:

| Input | Runs 1 / 2 / 3 | Value |
|---|---|---|
| Pad, full stick | turned 1.0500 rad in 0.5000 physics s each | **2.100 rad/s** every run; 360 deg = **2.992 s**; wall-rate 2.084-2.156 rad/s |
| Touch, 360 px drag | turned 1.6200 rad each | **0.004500 rad per injected px** (0.005 rad/canvas px) every run; 3.249-3.384 rad/s at 720 px/s |
| Mouse, 360 px move | turned 0.8748 rad each | **0.002430 rad/px = 0.1392 deg/px** every run; 1.763-1.796 rad/s at 720 px/s |
| Ratios | | pad/mouse rate 1.169; touch/mouse per px 1.852; pad/touch rate 0.621 |

The yaw per input is identical across the 3 runs; only wall-clock rad/s moves
1-3 % with frame pacing (the physics-delta pad rate is exact at 2.100 rad/s).
The probe's 4 failures on this old tree are the 594 gate checks written for the
new tree (default is 1.0 not 2.0, mouse is 0.1392 not >= 0.25 deg/px, and the
slider ratio checks assume the 2.0 default); the measured rates above are the
baseline.

## 3. Current tree before the 606 change (`6937091`)

Same probe, same window, new profile: default sensitivity **2.000**
(`docs/qa/606/probes/before-current.log`). Full path `godot/build/qa/606-head`
in a detached worktree at `6937091` so the log comes from the same probe
version as the other two. Probe verdict: 9 checks, 2 failures (pad band and
touch gain).

| Input | Runs 1 / 2 / 3 | Value |
|---|---|---|
| Pad, full stick | turned 2.1000 rad in 0.5000 physics s each | **4.200 rad/s** every run; 360 deg = **1.496 s**; wall-rate 4.236-4.335 rad/s; `pad_scale=1.00` |
| Touch, 360 px drag | turned 3.2400 rad each | **0.009000 rad per injected px** (0.010 rad/canvas px) every run; 6.658-6.855 rad/s at 720 px/s |
| Mouse, 360 px move | turned 1.7496 rad each | **0.004860 rad/px = 0.2785 deg/px** every run; 3.474-3.581 rad/s at 720 px/s |
| Ratios | | pad/mouse rate 1.173; touch/mouse per px 1.852; pad/touch rate 0.624 |

This confirms the 594 side effect by measurement, not memory: the mouse doubled
from 0.1392 to 0.2785 deg/px as intended, and the pad and touch doubled with it
(2.1 -> 4.2 rad/s equals 360 deg in 2.992 -> 1.496 s; touch 0.0045 -> 0.009 rad
per injected px equals 0.258 -> 0.516 deg per window px).

## 4. Judgement

**Too fast for pad and touch, fine for the mouse.**

- A full-stick pad turn at **4.200 rad/s** completes a full 360 deg turn in
  **1.496 s**. The comfort target for a third-person camera on a small screen is
  about **2-3 rad/s** at full stick (360 deg in about 2.1-3.1 s). 4.2 rad/s sits
  40-110 % above that band, and on a 7-inch Ally screen a small thumb motion
  swings the camera far. The pre-594 rate of 2.100 rad/s is inside the band
  (360 deg in 2.99 s) and is what the player had before 594.
- A touch drag at **0.009 rad per injected px** (0.516 deg per window px) turns
  a half turn (180 deg) in **349 px**; before 594 it took **698 px**
  (0.0045 rad/px, 0.258 deg/px). A thumb swiping across an Ally screen would
  double its rotation from the same gesture. Restoring 0.0045 rad/px is the
  right touch feel.
- The mouse at **0.2785 deg/px** is the 594 value that fixed mouse feel; a
  180 deg turn needs ~646 window px, which is still a normal mouse sweep. Do
  not touch it.

So the comfort sensitivity setting should **keep scaling every look input**
(the on-screen wording says "Look sensitivity", and the codex says "Look around
with the mouse / with the right stick / by dragging"), but the pad and touch
call sites should not inherit the 594 *default doubling*: scale them by 0.5 so
the 2.0 default lands back at the old 2.1 rad/s / 0.005 rad per canvas px, while
the slider still speeds them up or slows them down.

## 5. What changed

Only `godot/player/explorer.gd` (no other game code, no probe tolerance
moved):

| File | Change |
|---|---|
| `godot/player/explorer.gd` | New constants `PAD_LOOK_SCALE := 0.5` and `TOUCH_LOOK_SCALE := 0.5` (with the 606 comment). The pad line becomes `_look(_stick(joy[0], JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y) * delta * 2.1 * PAD_LOOK_SCALE)`; the touch drag line becomes `_look(event.relative * 0.005 * TOUCH_LOOK_SCALE)`. `_look()` is unchanged: it still multiplies every input by `sensitivity`, so the comfort slider still scales mouse, pad and touch together, and the mouse path (`event.relative * LOOK_STEP` then `_look`) keeps its 594 gain exactly. |
| `godot/tools/qa/qa_606_pad_touch_look.gd` (+ `.uid`) | New probe and guard (measure + 9 checks, see section 1). It reads `PAD_LOOK_SCALE` from the game's script constants so the same probe measures the old tree (absent -> 1.0) and the new tree (0.5). |
| `godot/tools/qa/run_suite.sh` | Registered `"audit606_look|window|tools/qa/qa_606_pad_touch_look.gd"`. |

Slider behaviour stays consistent with the wording: at sensitivity 3.0 the pad
turns 1.5x the 2.0 default, at 1.0 it turns 0.5x (measured 3.150 and 1.050 rad/s
against the 2.100 default). The on-screen text was not changed: keyboard has no
look keys (the codex lists mouse / right stick / drag for looking), and the
"Look sensitivity" slider still scales all three look inputs.

## 6. After the change (`511af18` + probe)

Log: `docs/qa/606/probes/after-fixed.log`. Probe verdict: **9 checks, 0
failures**, exit 0, 15 s.

| Input | Runs 1 / 2 / 3 | Value |
|---|---|---|
| Pad, full stick | turned 1.0500 rad in 0.5000 physics s each | **2.100 rad/s** every run; 360 deg = **2.992 s**; wall-rate 2.099-2.172 rad/s; `pad_scale=0.50` |
| Touch, 360 px drag | turned 1.6200 rad each | **0.004500 rad per injected px** (0.005 rad/canvas px) every run; 3.294-3.390 rad/s at 720 px/s |
| Mouse, 360 px move | turned 1.7496 rad each | **0.004860 rad/px = 0.2785 deg/px** every run; 3.553-3.631 rad/s at 720 px/s |
| Slider | sensitivity 3.0 / 1.0 | pad 3.150 rad/s (1.500x default) / 1.050 rad/s (0.500x default) |
| Ratios | | pad/mouse rate 0.578; touch/mouse per px 0.926; pad/touch rate 0.619 |

The custom values are identical to the pre-594 baseline for pad and touch and
identical to the 594 value for the mouse. As before, the turn per input is
exactly repeatable across the 3 runs; only wall-clock rad/s varies 1-3 % with
frame pacing.

## 7. Neighbour probes (windowed, on the fixed working tree)

All ran with `qa.ps1 -Scenario ...` at 1280x720 on the fixed tree; logs are in
`docs/qa/606/probes/qa_*.log`:

| Probe | Checks | Failures | Log |
|---|---|---|---|
| `qa_491_3p_aim` | 41 | 0 | `qa_491_3p_aim.log` |
| `qa_579_aim_quest_objects` | 21 | 0 | `qa_579_aim_quest_objects.log` |
| `qa_579_vines_pointer` | 12 | 0 | `qa_579_vines_pointer.log` |
| `qa_594_peaks_wrong_pad` | 11 | 0 | `qa_594_peaks_wrong_pad.log` |
| `qa_594_look_sensitivity` | 10 | 0 | `qa_594_look_sensitivity.log` |
| `qa_594_dusk_contrast` | 14 | 0 | `qa_594_dusk_contrast.log` |
| `qa_327_reach` | 128 | 0 | `qa_327_reach.log` |
| `qa_pad_arc` | 30 | 0 | `qa_pad_arc.log` |
| `qa_599_desktop_menus` | 23 | 0 | `qa_599_desktop_menus.log` |
| `qa_feel` | 13 | 0 | `qa_feel.log` |

`qa_594_look_sensitivity` still passes all 10 checks: default 2.0,
`LOOK_STEP` 0.0027, measured mouse gain >= 0.25 deg/px, slider 0.25-3.0 and
live. `qa_feel` still passes its pad-turn dust check and camera settle checks.

## 8. Full suite (clean tree, `511af18`)

`powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa.ps1 -Out
build/qa/606-suite` from `godot/`. Summary
(`docs/qa/606/suite/suite-summary.txt`):

- suite run 2026-12-26 03:13:03 UTC, `commit=511af18...`, `tree=clean`
- **entries=123** (122 before + the new `audit606_look`), **pass-lines=5034**,
  **fail-lines=0**, **exit=0**, `verdict=SUITE PASSED`
- Recounted from the 123 per-test logs copied to `docs/qa/606/suite/`
  (+ `suite-summary.txt` and `console.log`): 123 logs, 5034 `^PASS`,
  0 `^FAIL`; `audit606_look.log` shows 9 checks, 0 failures.

## 9. Not proven

- **No real gamepad or touchscreen was used.** This machine has no physical pad
  and no touch screen. The pad rate is measured through the exact shipped
  `_physics_process` expression and the game's own `PAD_LOOK_SCALE` constant,
  and touch through real `InputEventScreenDrag` events through the game's touch
  handler, but a real thumbstick deadzone, a real Ally screen's DPI/size, and a
  real thumb's drag speed are not exercised. A probe cannot replace a real
  thumb on a real Ally.
- Sensitivity above/below 2.0 is measured only on the pad (3.0 and 1.0); touch
  at 3.0/1.0 follows the same `_look()` multiplier in code and is not separately
  measured across the range.
- Wall-clock rad/s varies 1-3 % with frame pacing; the quoted exact rates are the
  physics-delta / per-pixel yaw values. Real display frame pacing on an Ally was
  not measured.
- Not tested: keyboard look (there is no keyboard look binding; the codex lists
  mouse, right stick and drag), glide/aim/camera behaviour on real hardware, and
  the 594 mouse feel on an Ally trackpad/mouse (unchanged from 594).
