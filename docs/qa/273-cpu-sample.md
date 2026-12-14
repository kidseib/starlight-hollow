# 273 — the CPU is busy, and the engine counts part of the second

**Target (not moved):** bud and ring under 100 ms, the reveal frame under 100 ms,
no first-60-s frame above 100 ms, `physical_carry` under 100 ms,
`beat_gate_pass` 22.2 ms / 1 bar, the veil not over 2,500 ms. Noise 77 ms.

**The answer to the cheap question: while the main loop is stuck, the CPU is
BUSY — about 1.2 cores — and on the bud frame the engine's own counters account
for 411 ms of process and 286 ms of physics of the 1,011 ms.**

## 1. Job 1: the CPU sample, from outside the game

`tools/qa/windows/qa_273_cpu.ps1` samples the Godot processes' `TotalProcessorTime`
every 250 ms while the route runs and writes `unix_ms,cpu_total_ms,cpu_pct,procs`.
The game prints `WATCHDOG started … unix_ms=<N>` at trace start, so the two clocks
line up to the millisecond. Raw samples around the stalls (`build/qa/273/cpu.csv`,
`at` = seconds after the anchor):

```
at=34.19 cpu_pct=181.2   at=37.26 cpu_pct=211.8
at=34.47 cpu_pct=122.8   at=37.54 cpu_pct=131.6
at=34.76 cpu_pct=168.2   at=37.82 cpu_pct=145.6
at=35.03 cpu_pct=107.2   at=38.10 cpu_pct=179.9
at=35.32 cpu_pct=115.1   <- bud stall      at=38.38 cpu_pct=185.5
at=35.60 cpu_pct=116.4   at=38.65 cpu_pct=130.7
at=35.88 cpu_pct=130.7   at=38.93 cpu_pct=160.3
at=36.15 cpu_pct=103.4   at=39.21 cpu_pct=147.5  <- ring stall
at=36.43 cpu_pct=162.4   at=39.50 cpu_pct=86.5
                         at=39.77 cpu_pct=134.6
```

| window | samples | mean CPU |
|---|---|---|
| 2 s before the bud stall | 7 | **158.7 %** |
| the bud stall's second | 4 | **116.4 %** |
| 2 s before the ring stall | 7 | **154.4 %** |
| the ring stall's second | 3 | **118.2 %** |

There is **no collapse and no spike**: the process keeps using about 1.16–1.18
cores through both stalls, only about a quarter less than before them. **It is
not waiting idle.** A main thread blocked in a wait that frees the CPU (a
compositor, a fence, a sleep) would drop the total towards the renderer's own
share; it does not.

## 2. Job 2: entry and exit stamps, beside the engine's own counters

`qa_first_five` now stamps `Time.get_ticks_usec()` at the entry and exit of its
idle callback and prints `idle_in_ms` (the span inside the callback), `idle_gap_ms`
(the span from the previous callback's exit to this one's entry), and the engine's
`mon_phys`, `mon_proc`, `mon_nav` on the same frame.

| run | stall | frame ms | idle_in_ms | **idle_gap_ms** | mon_phys | mon_proc | mon_nav |
|---|---|---|---|---|---|---|---|
| a1 | 35.33 | 1,011.6 | 0.88 | **1,010.9** | **286.36** | **411.06** | 0.00 |
| a1 | 39.32 | 983.6 | 0.87 | **982.9** | 2.36 | 13.03 | 0.01 |
| a1 | 30.10 | 214.1 | 0.82 | 213.3 | 3.76 | 8.06 | 0.00 |
| vs | 35.26 | 1,000.4 | 0.90 | 999.6 | **242.27** | **384.57** | 0.00 |
| vs | 39.25 | 979.3 | 0.97 | 978.3 | 2.59 | 11.40 | 0.01 |

Read it plainly:

- **The idle callback is innocent.** `idle_in_ms` is **0.87–0.97 ms** on every
  stall. Our own `_process` costs under a millisecond every time.
- **The second is in the gap between callbacks**, not inside ours: `idle_gap_ms`
  1,010.9 / 982.9 / 999.6 / 978.3.
- **On the bud stall the engine itself counted 242–286 ms of physics and 385–411 ms
  of process** inside that gap. That is real work in the process and physics
  phases, and it is **not GDScript**: `script` reads 1.6–1.8 ms.
- **On the ring stall the engine counted almost nothing** (2.4–2.6 ms physics,
  11.4–13.0 ms process) while 978 ms passed — the same pattern 271 saw.
- Navigation processing is **0.00–0.01 ms** on every frame.

So the two stalls are **not the same shape**. The bud stall is a heavy process and
physics step; the ring stall is a second in a span that no engine counter covers.

## 3. Job 3: the cheap exclusions

| exclusion | what was run | stall 1 | stall 2 | veil |
|---|---|---|---|---|
| audio server off | **already in every run**: `--audio-driver Dummy`, printed in every command | n/a | n/a | n/a |
| vsync off | `--qa-trace --disable-vsync` (command line only, off in play) | **1,000.4** | **979.3** | 1,940 |
| physics interpolation off | **this build has no switch** — `--help` lists no such flag | n/a | n/a | n/a |

Vsync changes nothing, so presentation is not the cause either. Audio was never
in the picture: every QA run has used the Dummy driver. Physics interpolation has
no command-line switch in Godot 4.7.2, so that one **could not be tested** and is
not claimed.

## 4. What this means, and what is next

The second is **counted work in the process and physics phases on the bud frame**
(385–411 ms process, 242–286 ms physics, two runs agreeing within 30 ms) plus
**~300 ms in neither counter**, and on the ring frame it is **all in neither
counter**. Both keep the CPU at about 1.2 cores.

**Nothing was shipped**: no owner was named, and no ABBA pairs were run.

**Exact next test:** the process and physics phases are engine-wide, so break them
down the same way the caption was broken down. In the same run, print for the
stall frame:

1. `Performance.get_monitor(Performance.TIME_PROCESS)` **and** a stamp inside
   every `_physics_process` of the island runtime and the child, so the physics
   milliseconds are attributed to a node.
2. `Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS)` and
   `PHYSICS_3D_COLLISION_PAIRS` on the same frame — a step that spends 280 ms is
   either many bodies or one expensive shape query.
3. The engine's `TIME_PROCESS` split by calling `OS.get_ticks_usec()` around
   `game.island._physics_process` if it exists, else around the child's step.

One run, ten minutes, and the 280 ms physics step has a name.

## 5. Stills: not taken this piece

Six route runs and the CPU sampler held the machine for this piece's measurements.
The capture path works (272 proved it with a 725,131-byte real still); the reveal
camera is still inside foliage and the market travel still has no working wait.
**Three standard stills and six group pairs remain owed**, and the fix for each is
already written down: move the reveal eye out of the foliage and wait on the
zone's arrival, not a frame count.
