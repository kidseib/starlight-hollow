# 268 — the state behind the stationary second: a line arrives

**Target (not moved):** `second_pass_bud` and `second_pass_ring` under 100 ms wall,
no frame in the first 60 s above 100 ms, `physical_carry` under 100 ms,
`beat_gate_pass` and its 22.2 ms / 1 bar as written, the 2,500 ms veil.

**Answer: the 650–800 ms stationary frame is the frame a narration line lands on.**
The only thing that changes on that frame is the caption: its text goes from 60
characters to 41 and its timer resets from 4.33 s to 0.79 s. Every other frame in
a six-second watch reads 8–13 ms and none is over 60 ms.

**The one fix the name suggested was tested and did not work, so nothing shipped.**

## 1. The base case, with state read on the same frame

Probe `tools/qa/qa_267_first_look.gd` (267's probe, extended): a body on the
route's own reveal stand `(3.8, 7.8)`, aimed at the golden bud `(0.0, 16.1, 4.0)`,
one frame per step, with the caption state printed beside every frame time.

| frame | ms | card | caption length | caption timer |
|---|---|---|---|---|
| settled | 9 | false | 60 | 4.45 |
| first look at the bud view | 8 | false | 60 | 4.33 |
| second | 9 | false | 60 | 4.33 |
| third | 10 | false | 60 | 4.33 |
| **the frame 0.4 s after the pause** | **680** | false | **41** | **0.79** |
| rebuilt first look | 9 | false | 41 | 0.00 |
| rebuilt second | 10 | false | 41 | 0.00 |
| waited first look | 8 | false | 41 | 0.00 |

A second run of the same probe read **726 ms** on the same frame with the same
change (60 → 41 characters). A third read **649 ms**. **Spread of the expensive
frame: 649–726 ms, three runs.** Every other frame in all three runs was
7–13 ms, and a six-second watch at the same camera printed **no frame over
60 ms**. So this is not a running cost and not a periodic one; it is the frame
the line arrives on.

## 2. What the name suggested, and why it was wrong

The HUD warms its glyphs under the veil at sizes `16, 17, 19, 20, 26`, and the
caption's own sizes are `CAPTION_FONT_SIZES = [22, 27, 33]`. Two of the three
caption sizes were never warmed (the veil's separate caption pass does `22` and
`26`), so the obvious owner was "the alphabet rasterized at 27 px on the frame the
line lands".

Measured (`build/qa/268-fix1`, the same probe, both sizes added to the warm):

| | before the change | after |
|---|---|---|
| the stationary frame | 649–726 ms | **809 ms** |
| `PERF warmup total` (veil) | ~2,200 ms | **2,742 ms** |

It did not remove the cost and it pushed the veil **242 ms over its 2,500 ms
ceiling**. **Reverted**: `ui/hud.gd` and `world/meadow.gd` are back to their
previous warm sizes, and the tree carries no change from that attempt.

## 3. So what is left inside "a line arrives"

A spoken line does three things on its frame: it sets the caption text, it fits
the caption card, and it starts the voice. Two of the three can be ruled out:

- **The card** is not drawn on that frame at all (`card = false` in every run,
  because the QA harness runs with captions off in the card and only the label
  text is set).
- **Audio mixing** is out: every QA run here passes `--audio-driver Dummy`, so
  nothing is mixed.

That leaves the caption label's text layout and the **voice stream's first load
and decode**, and this probe cannot separate them: there is no switch that skips
the voice stream while keeping the caption, and the reverse switch
(`STARLIGHT_QA_NO_CAPTION=1`) was in my batch but the runner has no `-Env`
parameter, so that run executed without the variable — that mistake is mine and
it is why this piece stops one step short of the name.

## 4. What the real route says, and it does not match

On the route's own stall frame (266, `build/qa/266/base1`) the caption reads
**`caption=11`**, not a fresh line, and the physical lesson's frame three seconds
earlier reads `caption=78` and costs **47 ms**. So "a line arrives" is the shape
of the probe's stationary frame, and it is **not** what the route's reveal frame
is doing. The two are different shapes, and this piece did not close the gap.

Said plainly: **the stationary lever named itself — a narration line — and the
route's second is something else.** 267's finding stands (the view is 8 ms; the
walk creates the cost), and the walk's version of it is still unnamed.

## 5. What this piece did not do

- **No fix shipped.** The one candidate was measured, it failed, it was reverted.
- **No ABBA batch**, because there was no side to pair.
- **No stills.** The three standard stills and the six group stills are still
  owed; the probe runs took no captures.
- **The route's reveal frame is unchanged:** `second_pass_bud` 987–1,015 ms,
  `second_pass_ring` 978–1,175 ms, `physical_carry` 20–24 ms. **The target is not
  met.**

## 6. The next test, exactly

Add a switch that skips only the **voice stream** (`AdventureSound`/voice play)
and keeps the caption text. One run of this probe with it on says whether the
650–800 ms is the stream or the text. Then the same switch on the route says
whether the walk's version of the cost is the same owner. That is one switch and
two runs, and it is written into `HANDOFF.md`.
