# 226 — the entry beat: a lantern on the veil, and the honest answer about motion

Piece 226, 12 December 2026. Branch `godot-development`, start
`35331c7509bcb05e77817e47abd6b3f620d97f77` (HEAD = origin, tree clean).

**The result in one paragraph.** The dark beat now carries a **lantern mark** — a
honey glow, a turning arc and a wick, drawn in the veil's own canvas layer, no
font and no asset — and it has been **photographed while the veil is up**, which
219 could not do. The mark is **still** during the stop, because the main loop
runs no frame while the island builds and draws; it only moves when a frame runs.
Splitting the island into 12 reveal batches gives it 12 frames to move in (six
distinct stills, phases 0.00 → 1.22) but **does not shorten the stop** and costs
the cold entry about 0.7 s, so **batching is off by default** and the beat is the
mark alone. The entry's time is unchanged: 4.2–6.3 s of held mark, then the glade.

## 1. What the player sees now, second by second

| time | what is on screen | measured |
| --- | --- | --- |
| 0 | the Meadow, walking | — |
| 0.00 s | the veil paints: `#111321` with the lantern mark at centre | the veil's own frame, 871 / 935 ms after the portal |
| 0.9 s | the mark, held | the build and the zone's first draw block the loop |
| 0.9 → 5.1 s | the same mark, held | longest no-frame gap **4,230 / 6,264 ms** |
| 5.1 s | the glade, whole | three frames of 103–146 ms behind the veil |
| 5.4 s | the glade, moving | veil lifts after two frames under 45 ms |

The mark is centred, about 40 px across at 1080p, in the game's lantern palette
(`#ffd489` glow and arc, `#fff2d8` wick). **It does not move during the stop.**
That is the honest cost of a blocked main thread: a frame that is never presented
cannot animate anything, and no shader, thread or sprite sheet changes that. The
mark's motion costs frames, and frames are what the stop takes away.

![the veil with its lantern mark, photographed from the batch run](226-veil.png)

The still above is `veil-beat-3.png` from a run with `STARLIGHT_QA_ENTRY_BATCH=1`,
captured by `STARLIGHT_QA_VEIL_SHOT=<dir>` at batch 3. Before this piece nobody
had seen the veil; now there are six stills of it, one per batch.

## 2. First entry, before and after

Both measured on exported EXEs, windowed 1920×1050, portal path with the veil,
two runs per zone, per-frame CSV (`STARLIGHT_QA_ENTRY_LOG=1`). "First frame" is
the veil's own frame; "longest gap" is the biggest wall-clock gap between two
presented frames, with the frame's own delta subtracted — that gap is the freeze.

| zone | state | first frame | **longest gap** | total to 120 frames |
| --- | --- | --- | --- | --- |
| words | before (219 veil) | 930.6 / 983.5 | — no CSV | 12,317.2 / 10,063.6 |
| words | **after (lantern mark)** | 934.6 / 871.1 | **6,263.6 / 4,230.2** | 11,766.2 / 9,058.5 |
| words | after, batches on | 888.2 | **5,005.0** | 12,993.1 |
| grove | before | 843.3 / 861.1 | — no CSV | 9,524.9 / 10,067.2 |
| grove | **after (lantern mark)** | 795.9 / 800.9 | **3,398.7 / 3,145.8** | 9,757.7 / 9,361.5 |
| grove | after, batches on | 819.7 | **3,167.3** | 10,313.9 |
| words | after, cached return | **36.8** | **21.6** | 1,616.8 |

Read it as: **the time did not change** (the mark costs one small `_draw`; the
totals move by the usual ±1 s run-to-run spread), and the gap is the same 3.1–6.3 s
that 219 measured. The before runs have no gap figure because their CSV folder was
not created and the probe wrote nothing — the before totals are from the summary
line, and the gap claim for "before" rests on 219's own table (1.85–4.2 s).

## 3. The three ways to move a mark while the loop is blocked

| option | what happened |
| --- | --- |
| a `Tween`/`_process` clock on the veil | **Works, but only between frames.** This is what ships: the mark reads `Time`/`delta`, so it jumps forward by exactly the time the loop was frozen. With no frames it holds. |
| a shader animated from `TIME` | **Does not move.** The vertex/fragment time uniform only advances when a frame is submitted; a blocked loop submits nothing, so the veil's pixels do not change. Not tried further: the mechanism cannot help. |
| a sprite sheet cycled from a thread or a `SubViewport` | **Not possible cheaply, and 11.22b already paid for the lesson**: a second viewport re-renders the scene and cost 14.6 s → 22.4 s. A worker thread can change an image's pixels but cannot present a frame. |
| **split the work so frames run** | **Built and measured** (§4): real motion, no shorter stop. |

## 4. The batching — built, measured, kept behind a switch

`meadow._veil_hold_back()` hides every island surface except the first twelfth
right after `_travel` builds the zone (in the same frame, before the first draw),
and `_veil_reveal_batch()` shows the next twelfth per frame. With
`STARLIGHT_QA_ENTRY_BATCH=1` it reveals 1,226 surfaces (words) / 1,515 (grove) in
12 batches; the log records each batch's gap, the mark's draw count and its phase.

| | cold words | cold grove | cached words |
| --- | --- | --- | --- |
| one block (shipped) | 4,230 / 6,264 ms gap | 3,146 / 3,399 | 21.6 |
| **12 batches** | **5,005 ms gap, total 12,993** | **3,167, total 10,314** | **102.5 ms gap, total 1,999** |
| brief's bar | −350 ms total at worst, worst frame well under 1,000 ms | — | — |

**It failed its bar on the cold entry**: the worst gap stayed 3.2–5.0 s (the
compile of the first drawn batch is as large as the whole island's once the
renderer's base program set is in it — 224 measured that base at 2.1 s with ten
materials), and the cold total came out 0.7–1.2 s *worse*, outside the ±350 ms
noise. On a **cached** zone it works well: 12 real frames, worst 90–103 ms, the
mark turning through 0.56–1.22 rad, and six stills that differ. That is where the
photograph above comes from.

So: **batching is off for the player** (`STARLIGHT_QA_ENTRY_BATCH=1` turns it on),
and the two facts are recorded: it gives the veil motion, and it does not shorten
the stop. The brief said to revert it if it behaves like 220's layer slicing; it
did.

## 5. Route, start, cache and suite

**Route.** `qa_215_words_route.gd`, 1920×1080, vsync off, `QA_QUALITY=low`, three
runs after the change:

| run | fps mean | p99 | ms_max | below 45 | **slow seconds** | moved |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | 75.6 | 20.4 ms | 206.8 ms | 11 | **0 of 60** | 354.7 m |
| 2 | 75.1 | 20.6 ms | 148.4 ms | 13 | **0 of 60** | 356.2 m |
| 3 | 75.4 | 20.0 ms | 142.1 ms | 10 | **0 of 60** | 355.2 m |

No slow second and no frame near 456 ms; the worst frame is 206.8 ms, which is
run 1's own first second.

**Start.** `qa_180_fill`, 1280×720, `PERF control total`. **Idle bar 8,000 ms;
loaded bar 10,000 ms.**

| condition | run 1 | run 2 | bar | held? |
| --- | --- | --- | --- | --- |
| idle | **7,840** | **7,729** | 8,000 | **yes**, both |
| 8 busy loops | **9,423** | **9,059** | 10,000 | **yes**, both |

Neither bar moved and neither was crossed. The mark is not in the boot path.

**Cached return:** 36.8 ms to the first frame, longest gap 21.6 ms.

**Suite.** `build/qa/226-suite2`, run on the committed tree `f8804f2` (the code
commit is `73307e8`; `f8804f2` adds only `docs/qa/226-veil.png`, and the note is
a later commit that no test loads):

```
suite run 2026-12-12 20:19:44 UTC
commit=f8804f2356bdfb1bc54fdedf09648ff9420d0e37
tree=clean
entries=68
pass-lines=3094
fail-lines=0
exit=0
verdict=SUITE PASSED
```

The **first** suite run at `f8804f2` (`build/qa/226-suite`) reported
`SUITE FAILED: 1 script(s)` with `exit=1`. The script was `honey_personality`,
which printed `QA honey_personality: PASS` and then exited non-zero on its
shutdown warnings (`12 ObjectDB instances were leaked`, `2 resources still in
use`). Run alone on the same tree, `tests/honey_personality_smoke.gd` exited
**0**, so this was a shutdown flake in the runner, not a failing check. The
suite was re-run in a fresh folder rather than reported green on the first
result.

## 6. What is still not proven

- **The mark does not move during the stop.** The piece delivers a mark, not an
  animation, and it says so here rather than in a footnote. The still also makes
  the beat's real size plain: a child watches one small lantern for 4–6 s.
- **Why the first drawn batch compiles as much as the whole island.** No pipeline
  counter exists in this build (224), so this is measured as a difference again.
- **Whether the beat reads as "loading" to a child.** Nobody has played it. The
  stills are the first evidence anyone has had; a playtest is needed.
- **The probe process crashes on exit** (`exit=139`, 1,462 leaked-buffer lines).
  This is **not from this piece**: the 225 EXE without any 226 code does the same
  on the same path, after `ENTRY219 ok=true`. It is a shutdown defect in the QA
  probe, not in the game, and it is not fixed here.
- **One machine, one adapter, one window size, one cache state**; single runs of
  the entry vary by ±1 s, so only gaps of half a second or more are trusted.
