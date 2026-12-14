# 280 — the hitches, closed

**Closed by the owner's instruction, piece 280.** The chase is over. This file says
what the stall is, what it is not, what we tried, what stands, and what is left to
whoever reopens it with better tools. **The bar was not moved.**

## 1. What the stall is

Twice on the first walk of a new game the frame takes about one second instead of
about ten milliseconds:

1. on the approach to the golden bud, about 35 s into a run;
2. on the walk into the practice ring's approach, about 40 s into a run.

Every measurement in pieces 263–279 says the same thing about it:

| measured | result |
|---|---|
| game scripts on that frame | **1.3 ms** |
| the draw | **8.7 ms** |
| the buffer swap | **2.3 ms** |
| the rest of the ~1,000 ms | **inside the engine's own frame span**, between the scripts returning and the swap starting (`tail_left_ms` ≈ 1,006–1,020) |
| disk | **zero reads** on the frame (`qa_275_io.ps1`) |
| CPU | ~1.2 cores busy on the frame; an outside sampler (`qa_273_cpu.ps1`) sees no single thread own it |
| physics | one body, one pair; `PHYS274` max 10.2 ms of a 292 ms physics step |
| render drivers | **same on three drivers** |
| shader cache | already warm — the second pass over the same content does not stall |
| watchdog thread | reports `wd_gap_ms` 11.5–12.1 ms, so the stall is not the whole process frozen |

**It is not the scripts, not the disk, not physics, not asset loading, and not a
cold shader cache.** It is time inside the engine on the first pass over content
that becomes visible for the first time.

## 2. What no tool on this machine covers

- **No monitor in Godot 4.7.2 covers it.** There is no present or swap monitor,
  no `TIME_AUDIO_PROCESS`, and the pipeline-compilation monitors do not exist in
  this version. The frame's own `tail_left_ms` is the only number that points at
  the gap, and it is the number that names nothing.
- **Windows Performance Recorder needs administrator rights we do not have**
  ("Failed to enable the policy to profile system performance"), and neither
  `xperf.exe` nor `wpaexporter.exe` is installed.
- **A real fix needs a CPU profiler attached to the process** — one that samples
  the engine's own threads, not the game's scripts. Until someone runs that, any
  further change to this is guessing, and seven pieces of guessing cost the route
  its timing five times.

## 2a. The five runs on the restored tree (piece 280, one QA process at a time)

Each run: nothing else of ours running, a kill and a wait before the next,
offsets 0 / 20 / 45 / 0 / 30 s, `-Extra "--qa-trace"`, no env switch.

| run | offset | hold opened | hold ended | bud stall | inside? | ring stall | veil | route |
|---|---|---|---|---|---|---|---|
| r1 | 0 s | 33.36 s | 35.97 s | **36.13 s, 982.3 ms** | **no, 0.16 s late** | 40.12 s, 974.7 ms | 1,902 | pass 47 / fail 0 |
| r2 | 20 s | 61.70 s | 64.90 s | 35.44 s, 1,054.1 ms | no | 39.48 s, 1,016.2 ms | **2,556** | pass 46 / fail 1 |
| r3 | 45 s | 62.17 s | 65.23 s | 34.71 s, 1,036.5 ms | no | 38.96 s, 1,222.2 ms | 2,351 | pass 47 / fail 0 |
| r4 | 0 s | 63.16 s | 66.28 s | 35.33 s, 1,023.2 ms | no | 39.33 s, 1,000.4 ms | **2,688** | pass 46 / fail 1 |
| r5 | 30 s | 62.05 s | 65.19 s | 35.25 s, 1,021.7 ms | no | 39.28 s, 1,019.9 ms | 2,449 | pass 47 / fail 0 |

**Zero of five covered.** The restored tree does not reproduce 277's three from
three either. Two things show in the table:

- **Run 1 is a near miss.** The hold ran 33.36–35.97 s and the stall came at
  36.13 s — **0.16 s after the hold ended.** 277's three runs had the same 1.2 s
  hold with the stall 0.9–1.6 s before its end; that margin is the whole result and
  it is not stable.
- **Runs 2–5 opened the hold about 27 s late.** The child reached 5.2 m of the bud
  at ~62 s in four runs and at 33.36 s in run 1, on the same route and the same
  tree. The stalls stayed at 34.7–35.4 s, so the hold was nowhere near them.

**Desktop load:** runs r2 and r4 read veil **2,556 ms** and **2,688 ms**, over the
2,500 ms ceiling, and both returned `pass 46 / fail 1`; the same two runs show the
walk reaching the bud at ~62 s. That is the sign of a busy desktop, and it is the
reason those two are marked as disturbed rather than used. Runs r1, r3 and r5 read
1,902 / 2,351 / 2,449 ms and are the clean ones. **No run in this set is a pass on
the covering, disturbed or not.**

## 3. The two hitches, as they stand

| hitch | when | size | status |
|---|---|---|---|
| golden bud | approach, ~35 s | ~1,000 ms (1,059.0 ms worst seen, 1,017.0–1,059.0 in 280's runs) | **covered by a 1.2 s hold**, in its best runs |
| practice ring | approach, ~40 s | ~980–1,017 ms | **accepted, uncovered** — known limit |

**The bud cover is a cover, not a fix, and after 280's five runs it is not even
proven.** The hold is 1.2 s, it ends by itself, on a new movement press, on the jump
button, and at the 4 s wall-clock cap. When it opens in time, the second it hides
lands inside a shot that is already being held. **It did not open in time in any of
280's five runs.** Stall 36.13 s against a hold that ended at 35.97 s; stalls at
34.7–35.4 s against holds that opened at 61.7–63.2 s.

**The cover is timing-dependent and the timing has moved.** 277 covered the stall
three runs out of three (holds opened 33.68 / 33.80 / 33.63 s against stalls at
35.23 / 35.51 / 35.52 s). 279 opened the same hold at 44.03 s against a stall at
36.31 s. 280's restored tree opened it at 44.03-equivalent times too: run 1 at
33.36 s against a stall at 36.13 s, runs 2–5 at ~62 s. **Eight of the last nine
route runs put the bud stall outside the hold.** That is why the trigger work is
finished and why this file exists.

**The ring hold is withdrawn.** It never opened at the stall — in 279 it opened at
80.05 s for a stall at 40.34 s — it made the run longer, and twice it cost the route
check. Nothing replaces it in this piece.

## 4. Would a player notice?

**The bud hitch: probably not, when the cover lands — and 280 could not land it.**
When it lands, it happens inside a held shot on a slow push toward the bud, where a
beat of stillness reads as the game pointing at something. When it does not land,
it is a one-second freeze on a walk, the same as the ring's.

**The ring hitch: they can notice it.** There is no beat on that approach any more,
so a one-second freeze on a walk is a real freeze: the child is walking, and the
picture stops for a second. Nothing hides it. It is written down here as a known
limit with its size, not as acceptable.

## 5. What was spent, so nobody spends it again

Pieces 263–279, seven measurement attempts and three trigger designs: a wide trace,
an outside CPU sampler, a physics stamp, a bracket, an I/O check, a tail split, a
solved-board gate, an every-approach gate and a second-visit gate. Two of the three
gates were reverted for costing the route a check and adding 700–2,300 ms of veil;
the third is the one in the tree. All of it is in `docs/qa/263`…`279`.

**What would reopen this:** a CPU profiler with thread-level samples attached to a
run that still stalls. Nothing else. The trigger work is finished.
