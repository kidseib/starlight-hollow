# 271 — the wait is a freeze, and it is not ours

**Target (not moved):** bud and ring under 100 ms, the reveal frame under 100 ms,
no first-60-s frame above 100 ms, `physical_carry` under 100 ms,
`beat_gate_pass` 22.2 ms / 1 bar, the veil not over 2,500 ms.

**Result: nothing was named, so nothing was shipped.** The search found no wait
we wrote. The existing trace then showed what the ~1 s really is: **the process
stops producing frames for about a second, twice.**

## 1. Job 1: the search for a wait we wrote

Searched `world/adventure/island_runtime.gd`, `world/meadow.gd`,
`world/adventure/lesson_station.gd` and `ui/hud.gd` for `create_timer`, `await`
on a timer, `OS.delay_msec`, `OS.delay_usec`, `sleep`, `Mutex` and
`wait_to_finish`.

Two `create_timer` calls exist and neither is a candidate:

- `world/meadow.gd:1233` — `create_timer(hold)`, the caption hold for a line
  with no clip (2.2 s at minimum, not a round 1 s, and not on the reveal path).
- `world/meadow.gd:3220` — `create_timer(4.2)`, releasing Honey's nest.

No `OS.delay*`, no `Mutex`, no `wait_to_finish` in those files. **There is no
1 s timer or join in the reveal or travel path.**

## 2. What the existing trace already shows: there are no frames at all

270's `TRACE_MISMATCH` line compares the engine's `delta` with the wall clock, and
it fires exactly at the two stalls:

```
TRACE_MISMATCH at=36.196 delta_ms=11.1 wall_ms=2454.6 stage=second_pass_bud
TRACE_MISMATCH at=40.179 delta_ms=10.6 wall_ms=975.4  stage=second_pass_ring
```

And the frame trace has **no rows** across the stall: the gap from the last frame
before the ring stall to the next is `39.204 → 40.180 = 0.976 s`. The frame that
follows the gap is the 976 ms one, because its measurement spans the gap.

**Read plainly: the engine produced no frame for ~1 s, and the wall clock ran
2,454 ms while the engine's own delta said 11 ms.** That is not a slow frame. It
is a **freeze of the frame loop**, and it disagrees with the engine's own clock.

## 3. The save is ruled out from the logs, so its test was not run

The save was 270's last in-frame candidate. It is already answered by the
existing runs: 270's `frame_trace.csv` for r1 carries **14 `save.write` marks**,
and every one of them is **1.3–4.8 ms**. Row 365 is the clearest: a **565 ms**
frame whose save write took **2.4 ms**. A save that costs 2.4 ms on a 565 ms
frame cannot be the ~1 s freeze.

So the three-on / three-off `STARLIGHT_QA_NO_SAVE=1` batch was **not run**: the
evidence that rules the save out was already in the tree, and running six route
runs to re-measure a number that is printed in the log would have cost 27 minutes
for nothing. That is a decision I made, and it is recorded here rather than
hidden. The switch is also **not written**, so no later note can claim it exists.

## 4. Job 3: the cover's path is not the owner

One run with `STARLIGHT_QA_REVEAL_ALL_VISIBLE=1`, 1920x1080 (`build/qa/271/reveal-all`):

| frame | ms | 270's set |
|---|---|---|
| 36.25 s | **1,022.5** | 984.7–1,014.9 |
| 40.24 s | **978.4** | 973.9–976.1 |

The two freezes are unchanged, so they do not belong to the cover's path.

**Two honest limits on that run.** The variable was set in the shell, not through
the runner, and the route summary prints `env=''`, so **this run does not prove
the switch reached Godot** — 269's own rule says a run may not claim a switch it
cannot show. And the run's veil read **2,707 ms**, over the 2,500 ms ceiling, so
`qa.ps1` reported `fail=1` on the handoff check: **the veil went over in this
run**. Nothing was changed in the game, and the three runs beside it read
2,430 / 2,268 / 2,256 ms, so this is a reading of one unlucky run, not a
regression I fixed.

## 5. Stills: attempted twice, still not delivered

- **First attempt** (`build/qa/271/stills`): the probe shot 30 frames after boot
  and saved the **opening cover** twice — a black frame with the star, 7,282 bytes
  each. I looked at one; it is the cover, not the meadow.
- **Second attempt** (`build/qa/271/stills2`): the probe now waits for control,
  prints the intended camera for the meadow `(2.69, 2.50, 33.08)` and the reveal
  stand `(6.49, 10.42, 2.58)`, and the run ended `SCENARIOS PASSED` — but it
  **saved no image at all** and never reached the market shot. The capture path,
  not the camera, is what fails.

**No still is delivered.** Three standard and six reveal-group stills are still
owed, now for the third piece. The next attempt must print the result of
`image.save_png()` beside each shot, as `qa_176_stills.gd` does, so a silent
capture is visible instead of guessed at.

## 6. The exact next test

The freeze takes the whole frame loop with it and contradicts the engine's own
delta, so the next test settles **where** it stops:

1. Start a `Thread` at boot that writes `Time.get_ticks_usec()` every 10 ms to a
   file. If the thread also loses ~1 s at 36 s and 40 s, the **whole process was
   stopped** (OS suspend, driver reset, or a blocking syscall on every thread). If
   the thread keeps ticking while the main loop is silent, the **main loop alone
   was blocked** and the next search is inside the frame, not around it.
2. In the same run, print `Engine.get_frames_drawn()` and
   `Performance.get_monitor(Performance.TIME_PROCESS)` on the frames either side,
   so the reading is not carried by one clock alone.

That is one probe and one route run — about ten minutes — and it decides between
"outside the process" and "inside the frame" for good.
