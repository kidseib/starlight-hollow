# 272 — the process lives, the main loop dies

**Target (not moved):** bud and ring under 100 ms, the reveal frame under 100 ms,
no first-60-s frame above 100 ms, `physical_carry` under 100 ms,
`beat_gate_pass` 22.2 ms / 1 bar, the veil not over 2,500 ms. Noise 77 ms.

**Answer to Job 1, plainly: the whole process was NOT stopped. The main loop
alone was blocked.** A watchdog thread ticked every ~10 ms straight through both
stalls, in all three runs.

## 1. The watchdog

A `Thread` starts with the trace (`WATCHDOG started tick_ms=10`), records
`Time.get_ticks_usec()` into memory under a mutex every 10 ms, and is stopped and
dumped when the trace is written (`WATCHDOG stopped`). The `WIDE` line now
carries `wd_ticks`, `wd_gap_ms` and `wd_gap_at` over the window 1 s before the
frame to 1.5 s after it, plus `frames_drawn`.

Three route runs, 1920x1080:

| run | stall (s) | ms | prev | next | wd_ticks | **wd_gap_ms** | frames_drawn | script |
|---|---|---|---|---|---|---|---|---|
| w1 | 36.23 | **1,007.7** | 8.0 | 26.5 | 237 | **11.7** | 6,771 | 1.9 |
| w1 | 40.22 | **968.3** | 5.6 | 24.6 | 237 | **11.5** | 7,196 | 1.8 |
| w2 | 35.30 | **989.7** | 9.0 | 30.5 | 237 | **11.6** | 4,768 | 1.6 |
| w2 | 39.30 | **976.4** | 11.5 | 25.0 | 238 | **11.8** | 5,053 | 1.8 |
| w3 | 35.29 | **996.6** | 9.1 | 25.1 | 237 | **12.1** | 4,669 | 1.5 |
| w3 | 39.29 | **980.9** | 13.5 | 25.5 | 237 | **11.8** | 4,959 | 1.8 |

237 ticks in a 2.4 s window is one tick every ~10.1 ms. **The largest gap the
watchdog ever saw, on any of the three runs, is 12.1 ms.** The thread never lost
the second. So the OS did not suspend the process, the driver did not reset, and
nothing stopped the other threads: **the main loop alone was blocked for about a
second, twice**, with the watchdog's gap `wd_gap_at` landing inside the same
window as the stall (for w1, 37.699 s and 40.166 s — the tick either side of it).

## 2. Job 2: the driver is innocent

One run each on another rendering path, same scene, same route, at 1920x1080.
These are command-line switches only and they are **off in play**; the switches
are printed in each run's own summary as `extra='…'`:

| path | switches | stall 1 | stall 2 | wd_gap_ms | veil |
|---|---|---|---|---|---|
| Vulkan (default) | `--qa-trace` | **1,007.7 / 989.7 / 996.6** | 968.3 / 976.4 / 980.9 | 11.5–12.1 | 1,941 / 2,147 / 2,235 |
| OpenGL compatibility | `--qa-trace --rendering-driver opengl3 --rendering-method gl_compatibility` | **1,206.6** | 970.7 | 11.5–11.8 | 1,934 |
| Direct3D 12 | `--qa-trace --rendering-driver d3d12` | **1,006.9** | 990.8 | 11.5 | 2,214 |

Three drivers, the same two ~1 s blocks, the same watchdog reading. **The freeze
follows the game, not the driver.** The veils are all under 2,500 ms; the OpenGL
run's veil, 1,934 ms, is the lowest of the six.

## 3. What that leaves

The block is on the main thread, inside the frame, and it is **not** counted by
the engine's own process time: `script` reads 1.4–1.9 ms on a frame that takes
1,000 ms. `Performance.TIME_PROCESS` measures `_process`, so **a block inside
`_physics_process`, a physics step, a signal handler or a deferred call is
invisible to it** — and that is now the leading candidate.

Everything else is ruled out by a number, not by an opinion:

| candidate | number that rules it out |
|---|---|
| OS suspend / driver reset | watchdog gap never over **12.1 ms** |
| rendering driver | freeze on **Vulkan, OpenGL and D3D12** |
| resolution / fill rate | **same at 1280x720** (1,022.6 / 1,014.3) |
| draws | `draw_delta` **0 or −1** |
| resource / shader / texture creation | `res_delta=0`, `node_delta=0`, `vmem_delta=0.00` |
| a timer of ours | no 1 s timer or join in the reveal or travel path |
| the save write | 14 marks at **1.3–4.8 ms**, 2.4 ms on a 565 ms frame |
| the cover's path | same freeze with `REVEAL_ALL_VISIBLE=1` |
| the caption | `say_ms` 0.02–0.31, caption length unchanged on the frame |
| the voice | no clip on the bud frame; unchanged clip on the ring frame |

## 4. Not shipped

Nothing was named that could be fixed, so **no game code changed** and there are
no ABBA pairs. A fix here would be a guess.

## 5. Stills: one useful image, and the capture path now proves itself

The probe now prints `save_png`'s result and the byte size of every shot, as
`qa_176_stills.gd` does, and checks the opening cover is gone before the first.

- `272-01-meadow-start.png` — **725,131 bytes**, 1280x720. Opened: the meadow, the
  child on a golden pad, the arch and the Great Tree. **A real still.**
- `272-02-reveal-bud.png` — **82,291 bytes**. Saved correctly, but **the camera sits
  inside foliage**, so the shot is a green blur. Not usable.
- The market shot and the six group pairs were **not taken**: the travel to the
  market never arrived inside the probe's 900-frame wait and the run was stopped
  after nine minutes.

So: **one standard still of three, none of the six group pairs.** The capture path
works now; the camera and the travel wait are what still fail. This is the fourth
piece the stills are owed, and the reason is specific and written down.

## 6. The exact next test

One probe, one run, on the route: measure the main loop itself, not `_process`.

1. In `_physics_process`, record `Time.get_ticks_usec()` at entry and at exit.
2. In the trace's `_process`, record the same. The gap between the previous
   frame's exit and this frame's entry is where the second goes; the gap inside a
   step names the step.
3. Print both on the stall frame, plus `Performance.TIME_PHYSICS_PROCESS` and
   `Performance.TIME_PROCESS`, so the engine's own numbers and the wall clock are
   read side by side.

That separates "physics step", "idle step" and "between the two" in one run, and
whoever owns that span owns the freeze.
