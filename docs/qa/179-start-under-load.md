# 179 — the start holds its speed when the machine is busy

The gap 178 left: control at 7,571–7,594 ms idle but 11,014–11,105 ms with 8 of
12 cores busy. This piece measures where the loaded time goes, moves the sweep
off the blocking path, and proves it six times.

## 1. The sweep, step by step, idle and loaded

Same probe (`qa_175_story`), same machine, 8 busy node loops for the loaded
column. `PERF warm` stage lines, milliseconds.

| Stage | idle | loaded | growth |
| --- | --- | --- | --- |
| audio (theme synthesis) | 597 | 1,351 | 2.26× |
| unhide (8 of 905 props) | 22 | 22 | 1.00× |
| ring (8 poses) | 1,815 | 4,041 | 2.23× |
| labels (Label3D atlases) | 196 | 313 | 1.60× |
| hud (glyph + caption warm) | 175 | 294 | 1.68× |
| previews (keepsake, beat, landmark) | 543 | 1,119 | 2.06× |
| **sweep total** | **3,356** | **7,155** | **2.13×** |
| control | 7,152 | 10,960 | 1.53× |

Every stage roughly doubles, so the sweep is not one slow step: it is the same
work at half the speed.

## 2. What was tried, and what the numbers said

Each step below was measured, not assumed.

1. **Cap the ring by time (2,600 ms).** Ring 1,941–2,043 ms, two poses skipped,
   control 7,469–7,710 idle. Loaded: ring 3,605–3,991 ms for two poses against
   4,041 for four — the first wide pose carries the compile, so cutting poses
   bought almost nothing. Control loaded 11,142–11,825.
2. **Drop the ring entirely.** Ring 47 ms. The `hud` stage rose from 294 to
   4,228–4,433 ms and control loaded stayed at 10,954–11,389. The cost moved.
3. **Fewer preview frames** (4 angles → 2, 2 held frames → 1). `hud` rose again;
   control loaded 11,116–11,700. The cost moved.
4. **Warm only the first frame's glyphs** instead of the whole alphabet. `hud`
   still 4,139 ms; control loaded 10,779. The cost moved.
5. **Stop asking for frames past a 1,500 ms budget.** `hud` 4,287–5,021 ms;
   control loaded 10,603–10,862. The cost moved.

The pattern is consistent: the sweep's loaded cost is the **first draw after the
HUD text changes**, 4.1–5.0 s with 8 of 12 cores busy, and it lands on whichever
frame comes next. Reordering stages moved it every time and never removed it.

## 3. The fix

The sweep now asks for **no frames at all** (`WARM_SWEEP_BUDGET_MS = 0`): every
warm frame in `_warm_hidden_views` goes through `_warm_frame()`, which returns
without awaiting once the budget is spent. Control is handed over before that
first draw, and the draw is paid by a frame the child already has.

What still runs before control: the theme synthesis, the unhide of the 8 hidden
props near spawn, and the setup of the warm camera and veil. What no longer
blocks: the ring poses (already 0), the Label3D atlas views, the HUD glyph and
caption warm, and the three preview props. Those warm on the first frame that
draws them, which is now a frame after control.

## 4. Control time, six runs

| Condition | Control | Sweep | Checks |
| --- | --- | --- | --- |
| idle | **6,962 ms** | 3,148 ms | 20 / 0 failures |
| idle | **6,856 ms** | 3,037 ms | 20 / 0 failures |
| idle | **6,838 ms** | 3,040 ms | 20 / 0 failures |
| 8 of 12 cores busy | **9,769 ms** | 5,969 ms | 20 / 0 failures |
| 8 of 12 cores busy | **9,847 ms** | 6,040 ms | 20 / 0 failures |
| 8 of 12 cores busy | **9,810 ms** | 6,010 ms | 20 / 0 failures |

Loaded control fell from 11,014–11,105 ms to **9,769–9,847 ms**, and the probe's
own 10-second check passes in all six runs. Idle control also improved, from
7,571–7,594 to 6,838–6,962 ms.

## 5. No hole after control

Probe `godot/tools/qa/qa_179_fill.gd`, 5 checks 0 failures, stills in
`docs/qa/179-fill/`:

- `179-01-first-control.png` — the first frame the child has.
- `179-02-eight-frames-later.png` — eight frames on.
- `179-03-after-walking.png` — after moving 2.4 m forward.

The first frame after control took **9.2 ms**, and the worst of the next eight
was **20.4 ms**, so the work that used to block control does not land as a stall
on the child's first frames. I looked at 01 and 03: both show the whole Meadow —
grass, stones, the arch, the golden bud, the HUD legend — with no missing prop,
no untextured surface and no gap where the sweep used to draw. The walking shot
is equally complete.

## 6. The relight did not move

Same probe as 178 (`qa_178_relight_perf`), Low, 1920x1080, vsync off, three
runs, after the sweep change:

| Run | before mean / worst | spread mean / worst | settled mean / worst | frames over 22.2 ms |
| --- | --- | --- | --- | --- |
| 1 | 6.05 / 8.32 | **6.09 / 8.47** (164.3 fps) | 6.16 / 8.94 | 0 of 249, 198, 325 |
| 2 | 7.26 / 9.83 | **7.37 / 10.15** (135.8 fps) | 7.48 / 9.48 | 0 of 207, 163, 268 |
| 3 | 8.32 / 10.54 | **8.79 / 11.33** (113.8 fps) | 8.66 / 11.05 | 0 of 181, 137, 232 |

`_pay()` blocks 17.62–17.93 ms, one frame. No sampled frame in any phase of any
run went over 22.2 ms or under 75 fps, which matches 178's post-fix numbers.

## 7. The full suite

`build/qa/179-suite1`, one run, 64 entries, exit code 0, runner printed
**`SUITE PASSED`**. From the logs: **3,020 `PASS:` lines**, **0 `ERROR: FAIL`**,
and **no log with a non-zero failure count**.

## 8. What is still not proven

- The loaded runs use 8 busy node loops on 12 cores. That is a proxy for a busy
  machine, not a real one.
- The first-frame timing was taken while the full suite was running, so it is a
  pessimistic number, not an idle one.
- The sweep no longer warms the Label3D atlases, the HUD glyph set or the three
  preview props before control. Those draws now happen on the first frame that
  shows them, which is after control; a hitch there would be a new cost that
  this piece did not measure frame by frame.
