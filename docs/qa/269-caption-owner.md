# 269 — the caption frame, split: neither half owns it

**Target (not moved):** `second_pass_bud` and `second_pass_ring` under 100 ms wall,
no frame in the first 60 s above 100 ms, `physical_carry` under 100 ms,
`beat_gate_pass` and its 22.2 ms / 1 bar as written, the 2,500 ms veil.

**Result: the line is not the owner.** With the voice stream skipped and the
caption left unchanged, the stationary frame still costs **847–942 ms**. With the
voice on and a new line landing, it costs **849–928 ms**. The two overlap
completely. The caption and the voice are both excluded.

## 1. Job 1: the runner can pass a switch, and the log proves it

`qa.ps1` now takes `-Env KEY=VALUE` (a string array). Each pair is set in the
runner's own environment before any child starts, so the child inherits it, and
the runner echoes `env  KEY=VALUE` next to the run it belongs to. A malformed
pair throws instead of being ignored.

Proof, `build/qa/269-env`:

```
env  STARLIGHT_QA_NO_VOICE=1
ENV269 NO_VOICE='1' CAPTION_TEXT_ONLY=''
PASS: STARLIGHT_QA_NO_VOICE reached the Godot process
PASS: a switch that was not asked for is not set
SCENARIOS PASSED
```

`tools/qa/qa_269_env.gd` is that proof and it stays in the tree, so no later run
can claim a switch it did not get. 268's silent failure cannot repeat.

## 2. Job 2: the split, six runs

Two switches, both off in play (`world/meadow.gd`, where a line is spoken):
`STARLIGHT_QA_NO_VOICE=1` skips `voice.stream`/`voice.play()` and keeps the
caption; `STARLIGHT_QA_CAPTION_TEXT_ONLY=1` keeps the voice and lays out eight
characters instead of the whole line.

267's probe, unchanged: body on the reveal stand `(3.8, 7.8)`, aimed at the
golden bud, one frame per step, the frame 0.4 s after a pause.

| run | switch | that frame | caption length | caption timer |
|---|---|---|---|---|
| off1 | none | **902** | 41 (a line landed) | 0.85 |
| off2 | none | **849** | 41 | 0.88 |
| off3 | none | **928** | 41 | 0.82 |
| on1 | `NO_VOICE=1` | **847** | 60 (no line) | 0.00 |
| on2 | `NO_VOICE=1` | **942** | 60 | 0.00 |
| on3 | `NO_VOICE=1` | 815 | 60 | 0.00 |

All values in ms. Noise on this frame is 77 ms (268), so the two sides are
**inside the noise of each other**: 849–928 with the line against 815–942
without it. **Neither the voice stream nor the caption text owns the frame.**

## 3. What else it is not

- **Not the pause.** A frame after a 0.2 s pause reads **9 ms** and after a 1.0 s
  pause **10 ms**, in the same run that later reads 815 ms. The cost does not
  follow the wait.
- **Not the card.** `card=false` on every probe frame.
- **Not audio mixing.** Every QA run uses `--audio-driver Dummy`.

The expensive frame appears **once**, about 7.6 s into the probe, and a six-second
watch that ends at 6 s prints nothing over 60 ms. So it is a **one-off event at a
particular time**, not a per-pause or per-line cost. The next test is a timed
watch that spans it: print every frame over 100 ms for 20 s with the clock, and
the event's period and moment will name it.

## 4. Job 3: the route's reveal frame, instrumented

`TRACE_SLOW` now prints the caption stack beside the frame: `caption`,
`caption_prev`, `voice` (the clip that is playing) and `card`. One traced route
run, 1920x1080 (`build/qa/269/route1`):

```
TRACE_SLOW at=34.70 ms=1042.4 ... caption=11 caption_prev=11 voice=- card=true stage=second_pass_bud
TRACE_SLOW at=38.70 ms=984.3 ... caption=78 caption_prev=78 voice=hour-hint.ogg card=true stage=second_pass_ring
```

Read plainly: on the reveal frame the caption is **11 characters before and
after**, **no voice clip is playing**, and the card is up. **No line lands on the
reveal frame.** The ring frame has a caption and a voice, and it is the same
size. So the route's second is not a line either, and the probe's stationary
frame is not the same event as the route's.

**The trace still does not name the route's reveal cost.** That is said plainly
rather than guessed: the frame carries no new caption, no voice, and 1,530 draws
against 786 on the ring frame, and 266 already showed that removing 115 of those
draws buys 28 ms.

## 5. What this piece shipped

- `qa.ps1 -Env` and `tools/qa/qa_269_env.gd` — the plumbing and its proof.
- Two measurement switches in `world/meadow.gd`, off in play.
- `TRACE_SLOW` now carries `caption_prev`, `voice` and `card`.
- **No game fix.** Nothing was named that could be fixed, and a fix for an
  unnamed cost is a guess. The veil is untouched, the target is not met, and the
  stall frames are unchanged: `second_pass_bud` **1,042 ms** in this run,
  `second_pass_ring` **984 ms**, `physical_carry` under 100 ms.

## 6. The exact next test

One run of the route with a **timed watch across the reveal**: print every frame
over 100 ms for 20 s around the reveal with its clock, its `caption_prev`, its
`voice`, its `card`, its draw count and its stage. The probe's expensive frame
appears once at a particular time and a six-second watch missed it; the route's
appears once at 34.7 s. A watch that spans the moment, with the fields this piece
added, is the cheapest way to see whether both are the same one-off event.
