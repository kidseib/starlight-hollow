# 657 — the Words hint caption on arrival (`qa_opening_loop`)

Date: 2026-12-29 (UTC). Tree: `godot-development` at `474f97c` plus this piece.
Build 11.117 is sealed and untouched; nothing was exported.

Outcome in one line: in normal play the child **could** miss the Words arrival
caption, on a slow frame. The probe was right and the game was wrong. Fixed in
the game; the probe's check is unchanged; the probe now prints its state.

> **Correction (piece 658 audit and piece 659).** This 657 fix was not enough.
> The 658 audit (`docs/658-audit.md`, run on `ae78f56`, 8 `yes` burners) found
> that the Words caption still fails on a busy host: a stall shorter than the
> clip drew the caption on one frame, the clip ended on the next frame, the
> hold did not arm (it keyed on `caption_unseen()`, which was already false),
> and the queued worksheet guide replaced the caption 0.24 s later. The claim
> in §4 below that the Words check read 0 failures on all post-fix runs is
> therefore wrong, and the §7 note about stalls shorter than the clip is the
> case that still failed. Piece 659 reworked the hold and records the new proof
> in `docs/qa/659/659-caption-hold.md`.

## 1. Reproduction first

Command (dev project, windowed, 1200x690, Dummy audio; logs in `logs/`):

```
STARLIGHT_QA_GRABBER=0 Godot_v4.7.2-stable_win64_console.exe --path godot \
  --audio-driver Dummy --qa-no-focus-pause --windowed --rendering-driver d3d12 \
  --resolution 1200x690 --position 0,0 --script res://tools/qa/qa_opening_loop.gd
```

`qa_opening_loop` on the unchanged tree, three runs, idle host
(`logs/before-run1..3.log`, `logs/before-console.txt`):

| run | checks / failures | failing checks, in the order they occur | PAYOFF_FRAME | sec |
|---|---|---|---|---|
| 1 | 37 / 0 | none | max=21.08 over=0 samples=628 | 133 |
| 2 | 37 / 1 | 1. payoff frame (after the Words check, which passed) | max=24.83 over=[24.8, 23.8, 24.2] samples=630 | 129 |
| 3 | 37 / 1 | 1. payoff frame (Words check passed) | max=22.97 over=[23.0] samples=630 | 126 |

The Words arrival check passed in all three idle runs. The payoff check is the
host-load-sensitive one (22.2 ms budget, max 21.1-24.8 ms on this host).

Busy host: 8 CPU-burner processes (`yes > /dev/null &` x8) beside the probe.
Reproduced twice, on the pre-fix game code (`logs/busy2.log`, `logs/busy3.log`):

| run | checks / failures | failing checks, in time order | Words check |
|---|---|---|---|
| busy2 | 37 / 2 | 1. `No worksheet instruction is visible at Words arrival (caption='Find the three missing pages. Put the sun first, then the dog, then the hat.' prompt='')` (t ~87 s)  2. payoff frame max=38.15 ms (t ~103 s) | FAIL |
| busy3 | 38 / 3 (with the temporary trace; see notes) | 1. Words arrival caption (same text)  2. payoff frame max=38.32 ms  3. script-error guard, from the temporary trace calling `_opening_arc()` before `island` exists (that trace was removed; not in the shipped change) | FAIL |

(`logs/busy1*` is an aborted first attempt with a GDScript type error in the
temporary probe edit; it is not a measurement.)

So the Words failure does not need a probe-timing excuse: the probe reads the
caption 1.0 s after the island flips to Words, and what it reads is the
worksheet guide line. The state sample below shows why.

## 2. Can the child miss it? (caption path and arrival trigger)

Yes. The caption is not one-shot, and it has a time limit, and it races with the
next queued caption.

Caption path (`godot/ui/hud.gd`):

- `say(line, duration)` sets `caption.text`, `caption_time = maxf(2.0, duration + 0.35)`
  and shows `caption_card` when `captions_enabled and (playing or _captioned_hold)`.
  `_speak` calls it with `clip_length`, so the Words line gets 5.34 + 0.35 = 5.69 s.
- `_process(delta)` counts `caption_time` down while the child is active and
  shows the card while `caption_time > 0` and captions are enabled and the
  startup cover is not up. There is **no one-shot flag**: any later `say()`
  replaces the text and resets `caption_time` (a tap on empty also shortens it
  to 0.05 s through `advance_caption`).
- So the caption is guaranteed only as long as nothing else calls `say()`.

Arrival trigger (`godot/world/meadow.gd` `_travel`, `_story_intro`,
starlight_lantern.gd `refresh_island`):

1. `_load_island("words")` runs `_cancel_narration`, builds the island, and
   `star_lantern.refresh_island` calls `_queue_or_record(["opening-lantern-words",
   "The Words glade is full of songs. The dark lantern is waiting past the animals."])`.
   That is a story clip, so with a quiet channel `_speak` plays it and the
   caption is the Words hint, `caption_time = 5.69`.
2. Later in the same frame `_travel` calls `_story_intro()`. For Words the story
   intro flag `story-words-arrive` is set, and because the regional ending is
   live the line becomes the quest guide `chapter93-story-guide` ("Find the three
   missing pages. Put the sun first, then the dog, then the hat.").
   If `voice.playing` and the playing clip is a story clip, the guide is wrapped
   in `SpeechPolicy.waiting()` and `_record` appends it to `line_queue` (queue=1).
   If the voice is no longer playing at that instant, the guide is spoken at once
   and cuts the Words line.
3. `_finish_recording()` (the voice `finished` handler) pops `line_queue` when a
   clip ends.

Trace, busy3 run, frame 3624 (the Words travel frame, 6.9 s long under the 8x
load; `CAPTION_TRACE` lines from the temporary, env-gated game trace, now
removed):

| t (s) | step | state printed |
|---|---|---|
| 83.554 | `lantern_words_before_queue` | voice_playing=false, voice_clip=opening-starling-dbb4bdaf, caption=starling line, caption_time=4.90 |
| 83.560 | `lantern_words_after_queue` | voice_playing=true, voice_clip=opening-lantern-words, caption='The Words glade is full of songs. The dark lantern is waiting past the animals.', card=true, caption_time=5.69, queue=0 |
| 87.232 | `travel_before_story_intro id=words` | voice_playing=true, voice_clip=opening-lantern-words, caption_time=5.69 (frame still 3624) |
| 87.237 | `story_intro_before_choice clip=story-words-arrive` | voice_playing=true, clip=opening-lantern-words, story=true -> WAIT |
| 87.239 | `story_intro_after_record chose=chapter93-story-guide` | voice_playing=true, voice_clip=opening-lantern-words, caption unchanged, queue=1 |
| 90.468 | `finish_entry` (still frame 3624) | voice_playing=false, voice_clip=opening-lantern-words: the 5.34 s clip ended in real time during the 6.9 s frame, so `finished` was delivered |
| 90.472 | `finish_pop_queue` | `line_queue` = [chapter93-story-guide] popped -> `record_enter clip=chapter93-story-guide` 90.473, caption_time=5.36 |
| frame 3625, t=0.000 | probe's first `WORDS_ARRIVAL` sample | caption='Find the three missing pages. Put the sun first, then the dog, then the hat.', card=true, caption_time=5.36, voice_clip=chapter93-story-guide, queue=0 |

So the Words caption was set at 83.560 and replaced at 90.473, before any frame
drew it: the child saw the worksheet guide line at the first drawn frame of the
Words arrival. The probe check `_assert_opening_quiet("Words arrival")` reads
`hud.caption.text` once, 1.0 s after arrival, and caught exactly that. On an idle
host the travel frame is short; the clip ends on a later frame after the caption
has been on screen for its full 5.34 s, and the guide then replaces it as
designed (the child hears the Words line, then the guide line).

Verdict: **real miss in play** on a slow frame (one frame of ~5.3 s or more at
Words travel), not a probe timing fault. The probe's check and threshold are
untouched; the probe only gained state prints.

During diagnosis two temporary script errors were logged (`meadow.gd:4020/4053`,
`_opening_arc` on a null `island`) by the temporary `CAPTION_TRACE` helper at
boot (busy3, busy4); that helper is not part of the change.

## 3. The fix

Game (`godot/ui/hud.gd`, `godot/world/meadow.gd`):

- `hud.gd`: `_caption_drawn` (false from `say()` until a processed frame has the
  card visible; `_process` sets it when `caption_card.visible`), and
  `caption_unseen()` -> `caption_time > 0 and caption_card.visible and not _caption_drawn`.
  The two clear branches of `say()` also reset it.
- `meadow.gd` `_finish_recording()`: before replaying a cut line or popping
  `queued_recording` / `line_queue`, `caption_hold_needed()` returns true when
  the caption currently on the card is unseen (`hud.caption_unseen()`) and a
  line is waiting behind it. Then the queue is not popped; `caption_hold_pending`
  is set.
- `meadow.gd` `_process(delta)`: while `caption_hold_pending`, once the card is
  hidden or `hud.caption_time <= 0.35` (the tail a clip leaves at its natural
  end), the hold is cleared and `_finish_recording()` runs, popping the queued
  line. `_speak` (both branches) and `_cancel_narration` clear the hold when a
  new line takes the channel.
- No text, look, position, font, caption duration, threshold or sample count
  changed. On a normal frame the caption is drawn before its clip ends, so the
  hold never arms and behaviour is exactly as before.

Probe (`godot/tools/qa/qa_opening_loop.gd`): the fixed `await _seconds(1.0)`
before the Words check is replaced with the same 1.0 s wall-clock wait that
prints `WORDS_ARRIVAL t=... caption='...' card=... caption_time=... voice_playing=...
voice_clip=... queue=... parked=... story_flag=... captions_enabled=... frame=...`
whenever any of that changes (helper `_words_caption_state()`). The
`_assert_opening_quiet("Words arrival")` check itself is unchanged.

## 4. Proof

Traced busy run with the fix (`logs/busy4.log`, 8 `yes`, temporary trace still
in): the same stall re-armed the hold instead of popping the guide:
`caption_hold_queue` at t=87.110 (frame 3641, voice_playing=false,
voice_clip=opening-lantern-words, caption_time=5.69, queue=1); the probe's
`WORDS_ARRIVAL` window showed the Words caption with card=true, caption_time
5.67 -> 5.15, voice_playing=false, queue=1; `PASS: No worksheet instruction is
visible at Words arrival`; `caption_hold_release` at frame 3910 t=94.072
(caption_time=0.33), then `finish_pop_queue` -> `record_enter
clip=chapter93-story-guide` t=94.075/94.078: the guide played after the Words
caption had its time. (busy4 read 38 checks / 2 failures: payoff frame and the
trace's own script-error guard.)

Final code (trace removed), idle host, three runs (`logs/final-run1..3.log`,
`logs/final-runs-console.txt`):

| run | checks / failures | Words arrival check | failing check | PAYOFF_FRAME | sec |
|---|---|---|---|---|---|
| 1 | 37 / 1 | PASS (`The Words glade is full of songs...`, queue=1) | payoff frame 23.8 ms | max=23.82 over=[23.8, 22.7] samples=630 | 125 |
| 2 | 37 / 1 | PASS (same caption, queue=1) | payoff frame 23.2 ms | max=23.19 over=[23.2] samples=631 | 126 |
| 3 | 37 / 1 | PASS (same caption, queue=1) | payoff frame 24.9 ms | max=24.91 over=[24.9, 23.0] samples=630 | 126 |

Three further idle runs of the same final code (`logs/final-run4..6.log`,
`logs/final-runs2-console.txt`):

| run | checks / failures | Words arrival check | failing check | PAYOFF_FRAME | sec |
|---|---|---|---|---|---|
| 4 | 37 / 1 | PASS | payoff frame 25.1 ms | max=25.05 over=[25.1] samples=631 | 127 |
| 5 | 37 / 1 | PASS | payoff frame 23.0 ms | max=22.98 over=[23.0] samples=630 | 126 |
| 6 | 37 / 1 | PASS | payoff frame 24.7 ms | max=24.66 over=[24.7, 22.9] samples=630 | 126 |

Busy host, final code (`logs/final-busy.log`, 8 `yes`, `logs/final-busy-load.txt`):

| run | checks / failures | Words arrival check | failing check | PAYOFF_FRAME | sec |
|---|---|---|---|---|---|
| final-busy | 37 / 1 | PASS, caption held as designed: `WORDS_ARRIVAL t=0.001` caption='The Words glade is full of songs...', card=true, caption_time=5.68, voice_playing=false, voice_clip=opening-lantern-words, queue=1; at t=1.044 caption_time=5.14, queue=1 | payoff frame 45.7 ms | max=45.66 over=23 over=[29.5, 45.7, 42.0, ...] samples=733 | 146 |

**Corrected in 659:** the table above shows the Words arrival check passing in
these specific runs (three idle, one busy, plus the traced busy run), where it
read FAIL on 2 of 2 busy pre-fix runs. It was **not** true that the check
passed on all post-fix runs. The 658 audit ran the same code (`ae78f56`) with 8
`yes` burners and read FAIL: the stall was shorter than the clip, so the
caption was drawn once before the clip ended, the hold keyed on
`caption_unseen()` never armed, and the guide replaced the caption 0.24 s
later (`docs/qa/658-audit.md`, busy run 37 checks / 2 failures). The 657 fix
only covered a stall that ended the clip before any frame drew the caption.
The probe as a whole also did **not** read 0 failures: its payoff-frame check
(22.2 ms budget) failed on this host in every post-fix run, idle (23.0-25.1 ms)
and busy (45.7 ms), and also failed 2 of 3 pre-fix idle runs (24.8, 23.0 ms;
it passed once at 21.08 ms). That check is the known host-load-sensitive
measurement, it is outside this change, and its threshold and samples were not
touched.

## 5. Still

`stills/657-words-hint-caption-1200x690.png` (1200x690 PNG, engine grab from
final-run1 at Words arrival, after `_assert_opening_quiet("Words arrival")`):
the child at the Storysong Glade with the Words hint caption on screen ("The
Words glade is full of songs. The dark lantern is waiting past the animals."),
the Storysong Glade card and the prompt band visible.

## 6. Smoke (dev project, final code; `logs/smoke-console.txt`)

| probe | mode | result | sec |
|---|---|---|---|
| `qa_third_person` | headless | 54 checks / 0 failures | 35 |
| `qa_third_person` | windowed 1200x690 | 56 checks / 0 failures | 49 |
| boot (`--qa-build-170`) | headless | exit 0, `BUILD170_EXPORT ok=true checks=37 failures=0` | 29 |
| boot (`--qa-build-170`) | windowed 1200x690 | exit 0, `BUILD170_EXPORT ok=true checks=38 failures=0` | 52 |
| `qa_492_hit_miss_guard` (`hit_miss`) | headless | 36 checks / 0 failures | 6 |

All five wrote 0 bytes to stderr.

## 7. What is still not proven

- The sealed 11.117 EXE still carries the old behaviour; no export was made, so
  the fix is only in the dev tree.
- All runs use the Dummy audio driver. The race needs the voice clip to reach
  its natural end during a long frame; that was seen with Dummy audio and is
  not measured on a real output device in normal play.
- The hold was exercised only by the >= 5.34 s arrival-frame stall (8 `yes`
  load); stalls shorter than the clip (caption shown late) were not measured in
  657, and the 658 audit measured them: they **failed** (caption drawn once,
  clip ends next frame, hold never armed, guide replaces the caption). Piece
  659 fixes that path and measures it.
- In the stalled case the caption is held for its 5.34 s of display time, but the
  voice clip is not replayed (it had already played to its end during the
  stall);   the trace shows the queue and the guide afterwards, not the child's
  hearing. (Piece 659 keeps this limit.)
- The payoff-frame check (`PAYOFF_FRAME`) passes on this host only when the host
  is quiet (21.08 ms once before the change); it failed in all six post-fix idle
  runs at 23.0-25.1 ms. A "0 failures" probe read was therefore not obtained
  today.
- No thin/touch input, no other zone arrival (Grove, Falls, Peaks, Cove) was
  re-measured for the same queue-versus-caption hold; the guard is generic in
  `_finish_recording`, only Words arrival was tested.

## 8. Commit

Code fix: `996599b` — `fix(657): hold the Words arrival caption until it has been drawn` (hud.gd, meadow.gd, qa_opening_loop.gd). This record and its logs/stills/scripts are the next commit; both pushed to `godot-development` on top of `474f97c`.
