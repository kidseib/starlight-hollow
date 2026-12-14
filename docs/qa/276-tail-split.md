# 276 — the tail split says: not the draw, not the swap

**Target (not moved):** bud and ring under 100 ms, the reveal frame under 100 ms,
no first-60-s frame above 100 ms, `physical_carry` under 100 ms,
`beat_gate_pass` 22.2 ms / 1 bar, the veil under 2,500 ms. Noise 77 ms.

## 1. Job 1: the three spans of the tail

`RenderingServer.frame_pre_draw` and `frame_post_draw` now stamp three spans on
every frame, printed on each stalled frame beside `brk_head_ms`, `brk_tail_ms`,
`setup_ms` and `unaccounted_ms`:

- `tail_render_ms` — pre_draw → post_draw: **build and submit the draw**;
- `tail_swap_ms` — post_draw → the next pre_draw: **swap and wait**;
- `tail_left_ms` — the last pre_draw → the next frame's first script step:
  **everything left**.

Run t1, 1920x1080, veil **2,133 ms**, switches `extra='--qa-trace'`:

| reading | bud frame (35.23 s) | ring frame (39.29 s) |
|---|---|---|
| frame | **1,011.4 ms** | **983.8 ms** |
| **`tail_render_ms`** | **8.7** | **8.3** |
| **`tail_swap_ms`** | **1.9** | **2.3** |
| **`tail_left_ms`** | **1,008.7** | **981.0** |
| `setup_ms` | 0.58 | 0.77 |
| `brk_head_ms` / `brk_tail_ms` | 1.1 / 1,009.4 | 1.3 / 981.8 |
| `unaccounted_ms` | 301.4 | 963.4 |

**Read plainly: the second is neither in the draw (8.7 ms) nor at the swap
(1.9 ms).** Building and submitting the frame costs under nine milliseconds and
the swap signal window costs under three. The second is in **the span the engine
keeps between the last script step of one frame and the first of the next**, and
the two signals this build has do not break that span up.

A third frame also crossed 100 ms in this run: **206.1 ms** at 36.17 s, with
`tail_render` 7.3, `tail_swap` 3.4 and `tail_left` 203.9 — the same shape, smaller.

## 2. Job 2: the market still, from the market — closed

The market is not a zone; it is the square in the meadow around `MARKET_LAMP`,
which `meadow_world.gd` prints at boot as `PLACES191 market_lamp=(6.9, 0.0, 4.4)`.
The probe stands six metres from the lamp on the ground and looks at it:
`build/qa/276/market/276-01-market.png`, **583,839 bytes**, 1280x720.

I opened it: cloth pennants overhead, the lamp glow, the stalls with their awnings
and goods on the right, the Great Tree behind, the child walking between them.
**The last stills fault is closed.** The set is now: meadow start, reveal stand,
market — plus the six group pairs from 274.

## 3. Job 3: the shader hypothesis

The submission itself is **8.7 ms**, so a compile inside the draw cannot be the
second. Two more readings agree:

- **The shader cache was already warm.** Every route run reports
  `cache_godot_before=48` — 48 cached files before the run started, every time —
  and the stall still happens on every run. A cold-cache compile is ruled out by
  that number, so no "warm second run" test was needed.
- **`--single-threaded-scene` changes nothing.** Run t2 with
  `extra='--qa-trace --single-threaded-scene'` (veil **2,247 ms**): **997.8 ms** at
  35.27 s and **988.3 ms** at 39.27 s, with `tail_render` 7.3 / 8.6 and
  `tail_swap` 3.5 / 2.2 — inside the noise of t1.
- **No memory movement.** `vmem_delta=0.00` and `draw_delta` 0 or −1 on every
  stalled frame, and `vmem` is 116.4 MB on the frame, the frame before and the
  frame after in every run of 270–276.

## 4. Job 4: the profiler could not be run

`wpr.exe` is on this machine at `C:\Windows\System32\wpr.exe`, but starting a trace
fails without administrator rights:

```
wpr -start CPU -filemode
Failed to enable the policy to profile system performance.
```

There is **no `xperf.exe` and no `wpaexporter.exe`** in `C:\Windows\System32`, so
even with a trace there is nothing here to read the stacks with. **No ETL was
produced** and `build/qa/276-wpr/` holds nothing.

## 5. The decision point

**After seven pieces of measurement, the tail is still unexplained.** Every
monitor this engine has is exhausted, and the numbers now say something narrow:
every millisecond of both stalls sits in the engine's own frame span between
script steps; the draw submission (8.7 ms) and the swap (1.9 ms) are not it; the
CPU is busy (about 1.2 cores); the disk is silent; nothing is created, drawn or
compiled; it repeats on Vulkan, OpenGL and Direct3D 12; and single-threaded scene
processing does not change it.

So this chase has reached its end. **I am not proposing more measurement.** The
next piece makes the design call already written in 267's note: cover the two
stalls with an authored beat so the second reads as intent — a held breath, a
camera settle, a light swell — and move to the queue.

## 6. What shipped

**No game code changed.** This piece added two QA signals, three trace columns, and
one small stills probe. The stills are the only player-facing artefact and they are
now complete.

Targets are unchanged and **not met**: bud 1,011.4 ms, ring 983.8 ms against a
100 ms goal. Veils this piece: **2,133** and **2,247 ms**, both under 2,500; the
stills run is not a timed run.
