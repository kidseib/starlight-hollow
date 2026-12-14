# 270 — the trace names the shape, not yet the owner

**Target (not moved):** bud and ring under 100 ms, the reveal frame under 100 ms,
no first-60-s frame above 100 ms, `physical_carry` under 100 ms,
`beat_gate_pass` 22.2 ms / 1 bar, the veil not over 2,500 ms.

## 1. The timed watch, three runs

Widened `TRACE_SLOW`: every frame over 100 ms now prints `WIDE` with the clock,
the frame before and after, `draw_delta`, `vmem_delta`, `node_delta`, `res_delta`,
frame setup time, `caption` and `caption_prev`, `say_ms` (the cost of `hud.say`),
the voice clip and its playing/paused state, the card, the caption timer, the
stage and its marks. Godot 4.7.2 exposes **no** pipeline-compilation monitor —
checked: neither `RENDER_PIPELINE_COMPILATIONS_CANVAS` nor `..._SKETCH` exists in
this build — so a shader compile can only be inferred from video memory and
frame setup time.

Three traced route runs, 1920x1080. Every run has **exactly two** frames over
100 ms, at the same point on the clock each time:

| run | reveal frame (s) | ms | prev | next | script | draws | draw Δ | res Δ | node Δ | vmem Δ | setup |
|---|---|---|---|---|---|---|---|---|---|---|---|
| r1 | 36.20 | **1,014.9** | 11.6 | 25.6 | 1.7 | 1,526 | 0 | 0 | 0 | 0.00 | 0.54 |
| r2 | 36.21 | **988.5** | 9.5 | 26.8 | 1.8 | 1,526 | 0 | 0 | 0 | 0.00 | 0.58 |
| r3 | 35.27 | **984.7** | 12.3 | 25.5 | 1.6 | 1,527 | 0 | 0 | 0 | 0.00 | 0.60 |
| r1 | 40.18 | **976.1** | 10.4 | 25.3 | 1.7 | 793 | −1 | 0 | 0 | 0.00 | 1.05 |
| r2 | 40.21 | **973.9** | 11.7 | 23.1 | 1.4 | 794 | 0 | 0 | 0 | 0.00 | 0.93 |
| r3 | 39.26 | **976.1** | 11.5 | 24.9 | 1.9 | 791 | 0 | 0 | 0 | 0.00 | 0.85 |

**They are the same two events in all three runs**, within 1 s of the same clock
and within the 77 ms noise of each other's time. Nothing else in the first 60 s
crosses 100 ms (`TRACE_SLOW` count = 2 per run).

## 2. What the frame says is NOT on it

- **No caption work.** `caption=11 caption_prev=11` on the bud frame, `78/78` on
  the ring frame, `say_ms` **0.02–0.31 ms**. No line lands, and setting a line
  costs a third of a millisecond.
- **No voice change.** Bud: `voice=-  voice_playing=false`. Ring:
  `voice=hour-hint.ogg  voice_playing=true`, the same clip before and after.
- **No resource, node or texture created.** `res_delta=0`, `node_delta=0`,
  `vmem_delta=0.00` on all six frames. The lazy-resource and shader-compile
  hypothesis is **ruled out**: a compile would move video memory and frame setup
  time, and neither moves.
- **No draw-count change.** `draw_delta` 0 or −1. The 1,526 draws were already
  drawn on the frame before it.
- **Not script.** 1.4–1.9 ms of 1,000.
- **Not pixels.** The same route at **1280x720** (56% of the pixels) costs
  **1,022.6** and **1,014.3 ms** — unchanged, not smaller.

## 3. What the shape says

A frame whose own work is 1.7 ms of script and 0.5–1.0 ms of frame setup, with
8–12 ms frames on both sides of it and no draw, resource, node or memory change,
takes **about one second**. Halving the resolution does not shorten it. So the
process **waited about 1,000 ms twice, four seconds apart, at a fixed point in
the route**, and the wait is not in anything the engine reports.

That is the honest finding: the trace **names the shape and rules out every
candidate it can measure**, but it does **not** name an owner, so nothing was
shipped. A ~1,000 ms fixed wait with no allocation looks like a synchronous wait
on something outside the frame — a blocking file write with a slow flush, a
driver/present stall, or a wait on an external process — and the trace cannot
tell those apart yet.

**The probe's 7.6 s event was not measured with these fields**, so whether it is
the same kind of event as the route's is still unknown. It is not claimed to be.

## 4. The exact next test

Two cheap runs, both on the route:

1. **Mark the reveal's own steps.** Add `QaFirstFive.mark` stamps around the
   cover lift, the camera move, the zone build and **the save write** — the save
   is the only remaining in-frame candidate that leaves resources, nodes and video
   memory untouched. `marks=-` on both frames today, so no mark covers them.
2. **Run once with the cover lift skipped** (`STARLIGHT_QA_REVEAL_ALL_VISIBLE=1`
   already exists, piece 267). If the two stalls shrink, the wait belongs to the
   cover's own path; if they do not, it belongs to whatever the reveal triggers.

## 5. Suite

Full suite on this tree: **71 entries, 3,252 `PASS:` lines, 0 `FAIL:`, exit 0,
SUITE PASSED** (`build/qa/269-suite`). It started on `f30eb0d` and finished after
this piece's print-only trace edits landed, so its summary says `tree=dirty`;
every entry is green and the edits are additive prints behind `--qa-trace`.

## 6. Not done

- **No ABBA pairs**: nothing shipped, so there is no side to pair.
- **No stills**: the suite held the machine for 40 minutes and the four route
  runs took the rest. Three standard and six reveal-group stills are still owed.
- The veil stayed under its ceiling in all three runs: **2,430 / 2,268 / 2,256 ms**.
  `physical_carry` **19.4 ms**. Route pass 47, fail 0, `exit=1` because
  `beat_gate_pass` is false, as written.
- **One more thing the run says, which matters:** the route report's own stage
  timers read `second_pass_bud` **145.6 ms** and `second_pass_ring` **131.0 ms**,
  while the trace sees a ~1,000 ms frame on the same stage. The stage timer and
  the frame clock disagree, so the ~1 s wait sits outside the stage's measured
  window. That is another reason to stamp marks around the stage's own steps
  before naming an owner.
