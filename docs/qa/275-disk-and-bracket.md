# 275 — the bracket puts both stalls in the engine's own frame, and the disk is silent

**Target (not moved):** bud and ring under 100 ms, the reveal frame under 100 ms,
no first-60-s frame above 100 ms, `physical_carry` under 100 ms,
`beat_gate_pass` 22.2 ms / 1 bar, the veil under 2,500 ms. Noise 77 ms.

## 0. Stills: the 274 run did take them, and 274's report was wrong

**Correction, plainly.** 274 said the stills run "saved nothing". It saved
fifteen images. The log was read while it was still being written and the run was
then stopped, so the report was wrong, not the probe. The files are real, dated
01:03, and I opened them:

| file | bytes | what it shows |
|---|---|---|
| `274-01-meadow-start.png` | 725,046 | the meadow, the child on a golden pad, the arch, the Great Tree |
| `274-02-reveal-bud.png` | 701,079 | **the authored stand** — the child on the ground, pennants, lamp, stalls, the Great Tree behind; not foliage |
| `274-03-market.png` | 226,602 | a real image, but an **empty field with one lamp and stepping stones** — the 265 camera does not sit in the market |
| `274-04` … `274-09` group pairs | 723,670–729,144 each | before/after pairs for **FunPass**, **meadow-curios**, **unnamedNode3D**, **meadow-color**, **meadow-friends**, **IslandHour** |

So: **two standard stills are good** (meadow start, reveal stand), **the market
shot is real but shows the wrong place**, and **six group pairs exist**. The
market camera is the piece's remaining stills fault, and it is a camera problem,
not a capture problem.

## 1. Job 1: the subtraction bracket

Two nodes at the ends of the process list — one at `process_priority = -1000`, one
at `+1000` — bracket every other script step. `brk_head_ms` is the span from the
first script step to the last; `brk_tail_ms` is the span from the last script step
of one frame to the first of the next, which is the engine's own frame tail.
`unaccounted_ms` is the frame time minus `idle_in + mon_phys + mon_proc`.

One traced route run, 1920x1080 (`build/qa/275/b1`), veil **2,060 ms**, pass 47 /
fail 0, switches `extra='--qa-trace'`:

| reading | bud frame | ring frame |
|---|---|---|
| frame | **1,008.0 ms** at 35.26 s | **985.2 ms** at 39.24 s |
| **`brk_head_ms`** (script span) | **1.3** | **1.3** |
| **`brk_tail_ms`** (engine's frame tail) | **1,006.1** | **983.4** |
| `idle_in_ms` | 1.03 | 0.87 |
| `mon_phys` | 300.14 | 2.48 |
| `mon_proc` | 434.71 | 19.49 |
| `unaccounted_ms` | **272.1** | **962.3** |

**Read plainly: all of both seconds is in `brk_tail`.** Our scripts run for
**1.3 ms** on each stalled frame; the span from the last script step to the first
step of the next frame carries **1,006.1 ms** and **983.4 ms**. Every millisecond
of both stalls is inside the engine's own frame, after every script step has
returned and before the next one starts.

## 2. Job 2: the disk is silent

`tools/qa/windows/qa_275_io.ps1` samples the Godot processes' `ReadTransferCount`
and `ReadOperationCount` through `Win32_Process` every 250 ms, aligned to the
game's `WATCHDOG started unix_ms=` anchor. Raw samples across both stalls:

```
at=33.36 read_bytes=0 read_ops=0     at=37.61 read_bytes=0 read_ops=0
at=34.52 read_bytes=0 read_ops=0     at=38.40 read_bytes=0 read_ops=0
at=35.30 read_bytes=0 read_ops=0  <- bud stall (35.26)
at=35.68 read_bytes=0 read_ops=0     at=39.16 read_bytes=0 read_ops=0
at=36.08 read_bytes=0 read_ops=0     at=39.53 read_bytes=0 read_ops=0  <- ring stall (39.24)
at=36.47 read_bytes=0 read_ops=0     at=40.28 read_bytes=0 read_ops=0
at=37.23 read_bytes=0 read_ops=0     at=41.43 read_bytes=0 read_ops=0
```

**Mean read bytes and mean read operations are both 0 in the stalled second and 0
in the two seconds before it.** There is no burst and no blocking read: a burst
would show here, and a blocking read would show a read operation followed by a
zero sample run. **The disk is not the cause**, so the synced-path suspicion has
no support from the process's own counters.

## 3. Job 3: the plain-disk run — not completed

The copy failed twice and there was no time left to make it work:

1. `robocopy godot C:\SH275\godot /E /XD build` returned **exit 16** twice
   ("serious error, no files copied") and created no folder. Robocopy is present
   at `/c/WINDOWS/system32/robocopy`; the failure is in the arguments, not in the
   tool.
2. The fallback `cp -r` per top-level directory stopped after **189 MB** with
   `project.godot` missing and `.godot` absent, so the copy was never runnable.

**So the plain-disk run was not made**, and no stall time from `C:\` is reported.

The reason this matters less than it did: **the disk sampler already shows zero
reads** through both stalls in the normal location, so a second copy on the same
physical disk would not have tested anything the counters did not.

## 3a. The stills fault that is left

Only the **market camera**. The travel now arrives (the probe's own
`TRAVEL274` line is in 274's log) and the outskirts it shows are empty; the 265
camera `(-1.5, 3.4, 7.0)` is not in the market. Fix: shoot the market from the
place `PLACES191` prints in the log — `market_lamp=(6.9, 0.0, 4.4)`,
`beacon=(-17.6, 0.0, 2.8)` — standing 6 m from the lamp at eye height, the same
way the meadow shot stands on the ground.

## 4. What this means

Two independent answers point at the same place:

- the bracket says **1,006.1 / 983.4 ms sit after the last script step**;
- the disk sampler says **nothing is read**.

Together with 273's CPU sample (about 1.2 cores throughout) the reading is: the
engine's own frame does the work, with the CPU busy and the disk silent. On the
bud frame the engine's physics and process counters claim 300 + 435 ms of it and
still leave **272.1 ms** unexplained; on the ring frame they claim 22 ms of 985
and leave **962.3 ms** unexplained.

**Nothing was shipped**: no owner was named, so there are no ABBA pairs. This
piece's only code changes are QA-only: the two bracket nodes, two extra trace
columns, and the I/O sampler. All are off unless the trace runs.

## 5. What is left, and the tool for it

The remaining suspect is **the engine's own C++ frame** — work between the last
script step and the first, which no `Performance` monitor in this build covers and
which the disk sampler rules out as I/O.

To see inside it we need a **profiler attached to the process while it stalls**,
from outside the engine. Two options, in the order I would use them:

1. **Windows Performance Recorder + Windows Performance Analyzer** (`wpr` / `wpa`,
   already on Windows, no build needed): record a CPU sample trace with stacks for
   the Godot process, run the route, and read the ~1 s frames in the flame graph.
   This needs no custom engine and can start today.
2. **Tracy**, if a build with it is acceptable: Godot supports Tracy in builds
   compiled with the profiler, and it gives engine-level zones (physics step,
   render, present) with nanosecond timing. It needs a custom Godot binary, which
   this piece did not build and must not.

**Recommendation:** run option 1 first. It is free, needs no build, and answers the
one question left: which C++ function, by name, holds the second.
