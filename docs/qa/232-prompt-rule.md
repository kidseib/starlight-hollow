# 232 — the prompt follows the prompt, not a caption timer

Piece 231's audit found a real defect: the HUD drew the interaction prompt only
while `caption_time <= 0`, the same field that times a caption card. Any line
that started the timer without putting a card on the screen therefore held every
prompt in the game down for the whole line, with nothing on screen to say why.
The bundle's `✦  Hold to lift the bundle` was the case it measured; the rule is
the HUD's, so it was every prompt.

This piece changes that one condition, makes `SpeechPolicy.waiting()` return the
same shape the literal it replaced returned, and retakes the 229 still that was
captioned as showing the prompt.

State before: `HEAD = origin = 1173db5f2734be11287e2e930d5f94de9f8e3db1`, branch
`godot-development`, tree clean.

## 1. What the rule was

`godot/ui/hud.gd:488` (before this piece):

```gdscript
if not prompt_text.is_empty() and caption_time <= 0.0:
	_badge(Vector2(size.x * 0.5, size.y - (286.0 if explorer.touch_mode else 76.0)), prompt_text, ...)
```

The intent is visible in the comment above it: *"The prompt badge is hidden while
a caption is up, so the bottom margin only has to clear the control hint and the
safe area."* The prompt badge is 76 px up from the bottom edge; the caption card
sits 60 px up from it, and at the smallest caption width the card is narrower
than a long prompt badge. So a prompt under a card would show at the card's sides.
Hiding it while a card is up is right. The bug is that the condition asked the
**timer**, not the **card**.

## 2. Every writer and every reader of `caption_time`

Found by searching the whole tree for the field. Lines are the tree this piece
started from; the draw condition moved to 495 when the comment above it grew.

**Writers — 3 in the HUD, 1 warm-up, 7 in probes.**

| file:line | what it writes | when |
| --- | --- | --- |
| `godot/ui/hud.gd:20` | `0.0` | the field's initial value |
| `godot/ui/hud.gd:425` | `maxf(2.0, duration + 0.35)` | `say()` — every spoken line, through `_speak` |
| `godot/ui/hud.gd:437` | `0.05` | `advance_caption()` — a tap that misses every button |
| `godot/ui/hud.gd:251` | `maxf(0, caption_time - delta)` | `_process`, only while `playing or _captioned_hold` |
| `godot/world/meadow.gd:856` | restores the value it saved at 821 | the glyph warm-up, one frame, then puts it back |
| `godot/tools/qa/qa_benchmark.gd:196`, `qa_first_five.gd:490`, `qa_accessibility_capture.gd:32` and `:62`, `qa_peaks_spire_capture.gd:252`, `qa_storysong_stage_capture.gd:215`, `qa_falls_wheel_capture.gd:246`, `qa_cove_lighthouse_capture.gd:281` | `0.0` | stills probes, to photograph a frame with no caption |

**Readers — 2 in the HUD, 2 in probes.**

| file:line | what it reads it for |
| --- | --- |
| `godot/ui/hud.gd:252` | `caption_card.visible = caption_time > 0 and (playing or _captioned_hold) and captions_enabled` — the card itself |
| `godot/ui/hud.gd:436` | the `advance_caption()` guard: only a line with more than 0.4 s left can be advanced |
| `godot/ui/hud.gd:488` | **the prompt's visibility — the defect** |
| `godot/tools/qa/qa_176_stills.gd:31`, `qa_231_prompt.gd:40` | print it, and wait for it to drain before a still |

So the prompt was the **only** thing on screen whose visibility followed the
timer rather than the card. `say()` already knows this: it sets the card visible
directly for the opening (`hud.gd:430`) *because* `_process` would do it one frame
later, and the 176 audit did not want a captionless first frame.

Why the timer and the card disagree at all: `_process` shows the card only while
`(playing or _captioned_hold) and captions_enabled`. A line spoken with captions
switched off in the comfort settings starts the timer and never shows a card. That
is how 231 met it: its `t0` line reads `caption_time=3.37 card=false`, and the
shared QA settings file had captions off. Piece 231 called it "a race with the
narrator"; it is not a race, it is a state a child can choose in Comfort settings.

## 3. What changed, and why

`godot/ui/hud.gd` — one condition, plus the comment that says why:

```gdscript
# ... A card that is really up still holds the badge: the badge is wider than the
# card and sits inside its band, so it would poke out at the sides.
if not prompt_text.is_empty() and not caption_card.visible:
```

The prompt now depends on the prompt's own state: it has text, and no card is on
screen. The card's own rule is untouched, so a caption that *is* up still holds
the badge exactly as before — that is the behaviour kept on purpose, and the
probe measures it (case B below).

Nothing else in the caption path changed: no timer value, no `say()`, no
`advance_caption()`, no text, no story order, no line. The fix is one predicate.

Two consequences worth writing down:

- **Captions off now shows prompts while the voice speaks.** That is the fix, not
  a side effect: a child with text off was losing the only on-screen hint they had.
- **An empty caption still holds the prompt.** If a clip plays with `caption == ""`,
  `say()` still runs, the timer starts and the card is shown (empty). That card is
  really on screen, so the new rule still holds the badge. This piece does not
  change that; it is named under "what is not proven" as the remaining edge.

## 4. The probe, before and after

`godot/tools/qa/qa_232_prompt.gd` — 19 checks, run twice on the same tree: once
with `hud.gd` and `speech_policy.gd` stashed back to `1173db5`, once with the
change. Logs: `godot/build/qa/232-before/run.log` (6 failures) and
`godot/build/qa/232-after/run.log` (**0 failures, 49 s**).

The prompt is measured in **pixels**, not by re-reading the condition: the frame
is grabbed twice with time stopped (`Engine.time_scale = 0`), once with the
world's own prompt text and once with the prompt cleared, and the badge's
rectangle is compared. The rectangle is mapped from the HUD's 1184×648 layout
into the 1920×1050 saved frame — reading it in HUD coordinates measured grass,
which the first attempts did and the logs keep.

```gdscript
const DRAWN_MIN := 200   # a painted badge changes ~21,300 px; the same frozen
                         # frame changes 11-61 px on its own
```

Each measurement prints the same-frame noise floor beside its count:

| case | before | after |
| --- | --- | --- |
| A. bundle at 2 m, timer 3.27 s, card hidden (captions off) | `px=51 drawn=false` | `px=21323 drawn=true` |
| A. same, half a second later, timer 2.71 s | `px=36 drawn=false` | `px=21340 drawn=true` |
| B. same line, captions on, card up at 3.29 s | `px=13 drawn=false` | `px=26 drawn=false` |
| C. card gone, timer 0.00 | `px=21310 drawn=true` | `px=21310 drawn=true` |

So: the blocked case is reproduced before the change (prompt text set, timer
running, card hidden, **51 px — no prompt drawn**) and the same case after it
draws the badge (21,323 px, more than 300 times the noise floor). The opposite
case is unchanged in both runs: a visible caption still holds the prompt down,
13 px before and 26 px after, both under the floor.

The four `S232_STATE` lines carry the state the case is about, e.g.

```
S232_STATE tag=blocked prompt='✦  Hold to lift the bundle' caption_time=3.27 card=false enabled=false active=true hud=(1184.0, 648.0) caption='One sunbeam! Mossy Puff sneezed it out. Two more'
```

### `waiting()` — the 231 audit's `S231_WAIT_SHAPE equal=false`

`godot/world/adventure/speech_policy.gd` `waiting()` appended, so a three-slot
input became four slots where the literal it replaced — `[line[0], line[1], true]`
— made three. It now copies the two slots it replaces and drops the rest:

```gdscript
static func waiting(line: Array) -> Array:
	var out: Array = []
	if line.size() > 0: out.append(line[0])
	if line.size() > 1: out.append(line[1])
	out.append(true)
	return out
```

Measured against the old literal, element for element, with types:

| input | before | after |
| --- | --- | --- |
| two slots | `["…","…",true]` equal | `["…","…",true]` **equal** |
| three slots, WAIT (`true`) | `["…","…",true,true]` **equal=false** | `["…","…",true]` **equal** |
| three slots, FORCE (`"must"`) | `["…","…","must",true]` **equal=false** | `["…","…",true]` **equal** |
| two empty strings | equal | equal |

Every caller passes two slots today, so nothing a child hears changes; the
function now agrees with the literal it replaced for every shape the literal
could take. `forced()` is unchanged: its one call site builds `spec.found + ["must"]`
from a two-slot line, and that is what the old code did there.

### The still

`docs/qa/229-crouch-pickup/229-thing-2m-prompt.png` was captioned "the prompt
line up" and showed no prompt. It is replaced by the frame the after-run measured
at 21,339 px, taken at the same stand (`(-6.50, 0, 28.40)`, 2.00 m, aimed at the
bundle), the same 1920×1080 request and the same 1920×1050 saved size, with the
prompt painted and no card: `S232_SHOT name=229-thing-2m-prompt size=(1920, 1050)
card=false caption_time=0.00`. The old picture's missing prompt was this defect —
the Meadow had spoken a line whose card was hidden.

`docs/qa/229-crouch-pickup.md` also said the stills are 1184×648; they are
**1920×1050** (the HUD lays out at 1184×648 and the window frame is larger). The
sentence is corrected; no other part of that note was rewritten.

## 5. Performance

The change is one boolean read in `_draw` instead of a float compare, plus one
`Array` build in `waiting()` that already allocated; no renderer, material,
shader or frame path is touched. Measured anyway, on the same machine.

**Route** (`qa_215_words_route.gd`, 1920×1080, `QA_QUALITY=low`), three runs,
`godot/build/qa/232/route/r1–r3.log`:

| run | fps mean | p99 | ms_max | slow seconds |
| --- | --- | --- | --- | --- |
| 1 | 94.6 | 16.4 ms | **128.0 ms** | **0 of 60** |
| 2 | 94.1 | 16.5 ms | **215.7 ms** | **0 of 60** |
| 3 | 100.4 | 15.2 ms | **207.5 ms** | **0 of 60** |

No slow second in any run, and no frame above the ~250 ms watch line; the
largest frame of the three is 215.7 ms (run 2).

**Cached returns** (`qa_219_entry.gd`, `--qa-zone`, 3 rounds, 2 runs per zone,
1920×1050, `godot/build/qa/232/entry/`), to the first frame, rounds 2 and 3:

| zone | run 1 | run 2 | worst frame | frames over 100 ms |
| --- | --- | --- | --- | --- |
| meadow | 18.9 / 20.5 | 32.1 / 18.4 | 31.3 | 0 |
| grove | 43.5 / 29.5 | 27.2 / 30.4 | 29.2 | 0 |
| falls | 34.6 / 36.7 | 80.9 / 37.6 | 73.4 | 0 |
| peaks | 34.3 / 27.2 | 31.9 / 27.0 | 24.2 | 0 |
| words | 29.9 / 30.6 | 33.0 / 29.6 | 25.9 | 0 |
| cove | 32.1 / 24.7 | 28.3 / 33.8 | 23.6 | 0 |

All six zones still hit their cache (`CACHE221 hit` at least three times in every
log), and **no cached visit has a frame over 100 ms** (24 visits). The Falls' run
2, round 2 is the outlier of the table: 80.9 ms to the first frame and one frame
between 45 and 100 ms, still inside the 100 ms line.

**Start** (`qa_180_fill.gd`, 1280×720), against the 8,000 ms bar for idle and the
10,000 ms bar for eight busy PowerShell loops:

| sample | total | processes | bar |
| --- | --- | --- | --- |
| idle, before any load of this batch | **8,733** | 274 → 275 | 8,000 — **733 ms over** |
| idle, after the loops were killed | **8,713** | 276 | 8,000 — **713 ms over** |
| 8 busy loops | **8,416** | 291 | under 10,000 by 1,584 |

Both idle reads are over the bar, and both ran at about 275 processes — the count
piece 230 called a busy batch (275) and well above its quiet read (265). So
neither read is a rested desktop: this batch had no quiet read, the 8,000 bar is
not claimed either way here, and the first sample already found 274 processes
before any of this batch's own work started. The eight-loop bar held with 1,584 ms
to spare.

## 6. Suite

`godot/tools/qa/windows/qa.ps1 -Out build/qa/232-suite` on `6d5853b`, tree clean:

```
suite run 2026-12-13 04:26:48 UTC
commit=6d5853be873abc9133d7b70e17e8abecb6a1cffe
tree=clean
entries=68
pass-lines=3094
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**68 entries and 3,094 pass-lines, 0 fail-lines — the same as 229 and 230.** This
page was outside the tree for that run (it is committed in the commit after it),
so the run's `commit=` names the code, the probe and the retaken still, and says
`tree=clean` about them.

## 7. What is not proven

- **No child played it.** The probe drives the real Meadow, the real HUD and the
  real bundle, but nobody walked up to it and looked.
- **One stand, one prompt source.** The rule is HUD-wide — it is the only
  condition that draws the prompt — but the measurement is the bundle's prompt.
  No other prompt (the star tree, a wishing light, a lesson sign) was photographed.
- **Captions off is the state reproduced.** That is a real Comfort setting and the
  state 231 measured. A caption that is enabled, running, and hidden for a frame
  (a `say()` landing after the HUD's `_process`, before its `_draw`) can show the
  prompt for one frame before the card takes its place. This probe does not
  measure that frame, and the change does not remove it.
- **An empty caption line still holds the prompt** for its timer, because an
  (empty) card is on screen. Not exercised, not changed.
- **The still's frame is 3 draws after the measurement.** The still is saved from
  the exact frame the count was read from, so the two cannot disagree, but the
  scene around it (a quip starting a moment later) is not frozen for the shot.
- **One sample per perf condition**, as every piece before it. The start bar is
  known to follow desktop load; both readings are reported below and neither is
  called quiet unless the process count says so.
