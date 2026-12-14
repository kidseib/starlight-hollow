# 274 — the physics phase is 292 ms with one body and one pair

**Target (not moved):** bud and ring under 100 ms, the reveal frame under 100 ms,
no first-60-s frame above 100 ms, `physical_carry` under 100 ms,
`beat_gate_pass` 22.2 ms / 1 bar, the veil under 2,500 ms. Noise 77 ms.

**Result: nothing named, nothing shipped.** The physics phase is now attributed —
and it is **not** our GDScript step and **not** a crowded physics space.

## 1. Stills: attempted, nothing delivered (fifth piece owed)

The probe fixed both known faults before running:

- **reveal camera** now stands at 267's authored stand `(3.8, y=-0.49, z=7.8)` —
  272's shot was green because the eye was placed at `(3.8, 7.8, -0.49)`, with y
  and z swapped, 7.8 m up inside the foliage;
- **travel** now waits on `game.save.zone` with a printed `TRAVEL274` line and a
  hard 30 s timeout instead of a frame count.

The run **never reached its first shot**: the log holds `run qa_274_stills` and
nothing else — no `SHOT274`, no `TRAVEL274`, no `FAIL:` — for nine minutes. It was
stopped at the twenty-minute mark, as this piece's timebox allowed. **No still was
taken**, so three standard and six group pairs are still owed, and the fault this
time is in the probe's own start, not in the capture path (272 proved the capture
path with a 725,131-byte real still).

## 2. Job 1: the physics step, attributed

`world/meadow.gd` holds the only `_physics_process` in `world/`. It now stamps
itself when `STARLIGHT_QA_PHYS_WATCH=1`, prints `PHYS274 watch=on` once so the run
proves the switch arrived, and prints every call over 5 ms with the node, the
3D active objects and the collision pairs.

One traced route run, 1920x1080, switch set through the shell and proven by
`PHYS274 watch=on` in the log (`build/qa/274/phys`):

| what | value |
|---|---|
| bud stall | **1,003.8 ms** at 35.36 s, `idle_gap_ms` 1,001.1, `idle_in_ms` 2.84 |
| `mon_phys` on that frame | **291.78 ms** |
| `mon_proc` on that frame | **428.79 ms** |
| **largest `PHYS274 node=meadow` call** | **10.2 ms** (every printed call 5.2–10.2 ms) |
| `physobj` / `pairs` on that frame | **1 / 1** |
| ring stall | 986.8 ms at 39.37 s, `mon_phys` **2.29**, `mon_proc` **17.74** |
| veil | **2,222 ms** (under 2,500) |

**Read plainly:** the physics phase spends **291.78 ms**, and the only GDScript
physics step in the world costs **at most 10.2 ms** of it. The physics space holds
**one active 3D body and one collision pair**. So the 292 ms is **neither many
bodies, nor many pairs, nor our step**. Job 2's monsters — trimesh shapes, huge
boxes, big areas — are **not** what this is: with one body and one pair, the
broadphase has almost nothing to pair, and no shape in the reveal area can cost
292 ms without more than one pair.

## 3. Job 2: the shape, not found

No pairs jump on the stall frame (`pairs` = 1 before, on and after it), so the
child is touching the same single body throughout and there is no shape to name.
No file or node is named here, because the numbers do not point at one.

## 4. Job 3: the ring frame, and the monitor that is missing

On the ring frame (39.37 s, 986.8 ms) every phase reads near zero:

| reading | value |
|---|---|
| `TIME_PROCESS` | 17.74 ms |
| `TIME_PHYSICS_PROCESS` | 2.29 ms |
| `TIME_NAVIGATION_PROCESS` | 0.00 ms |
| `TIME_AUDIO_PROCESS` | **does not exist in this build** (checked: parse error) |
| frame setup (CPU) | 0.54–1.05 ms |
| draws | 791, draw delta 0 |
| watchdog | 238 ticks, largest gap **11.7 ms** |
| CPU from outside (273) | about 1.18 cores |

So on the ring frame the main thread is **inside the engine's C++ frame and no
monitor covers it**. The missing monitor is one for the **render call and the
present/swap** — the fence wait after submitting the frame. `Performance` in Godot
4.7.2 exposes no `TIME_PRESENT`, no `TIME_SWAP_BUFFERS` and no swapchain timer;
`RenderingServer.get_frame_setup_time_cpu()` is the closest and it reads under
1 ms. A monitor the engine does not have cannot be printed, so the honest statement
is: **the ring's second is in a span this engine cannot report**, and on the bud
frame the physics phase reports 292 ms that this engine cannot break down further
either.

## 5. Not shipped

No owner was named, so **no game code changed** and there are no ABBA pairs. The
one code change in this piece is a QA-only stamp in `world/meadow.gd` that is off
unless `STARLIGHT_QA_PHYS_WATCH=1`, plus two extra columns in the QA trace.

## 6. The exact next test

Two facts now sit side by side: **292 ms of physics with one body and one pair**,
and **a ring frame with nothing counted at all**. The cheapest next step does not
need the engine's monitors:

1. Print `OS.get_ticks_usec()` at the **start and end of a whole main-loop
   iteration** from inside a node set with `process_priority = -1000` and
   `physics_process_priority = -1000`, so the stamp brackets every other node.
   The difference between that total and `idle_in + mon_phys + mon_proc` is the
   engine's own C++ frame, by subtraction.
2. In the same run, add a second node at priority `+1000` and print its gap from
   the first node's exit: that is the span between the last script step and the
   first script step of the next frame — the present/swap span.
3. Print `RenderingServer.get_frame_setup_time_cpu()` and
   `Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)` on the stall frame
   so a driver-side upload is visible if it is there.

That names which side of the frame the second is on for the first time, without a
monitor the build does not have.
