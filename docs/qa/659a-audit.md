# 659a — re-audit of the reworked caption hold (659)

Date: 2026-12-29 (UTC). Repo: `godot-development` at `ec5ca2e` (tree clean apart
from the pre-existing untracked `godot/tools/qa/qa_*.gd.uid`). Read-only: I
changed no game file, probe or log, and made no export. My own runs and script
are under the gitignored `godot/build/qa/659a/` (`run_busy.sh`, `busy1.log`,
`busy1-stderr.log`, `busy2.log`, `busy2-stderr.log`, `summary.txt`).

## Verdict

**GO for 11.118.** All four must-fixes from `docs/qa/658-audit.md` are closed.
My two busy runs (8 `yes` burners) both pass the Words arrival check (37/0 and
37/1; the one failure is the host-sensitive payoff frame, not this change). The
standing build gate (full headless suite + Windows export) was not run in this
pass and still applies before publishing.

## What I ran

| run | command | result |
|---|---|---|
| busy1 | `qa_opening_loop.gd`, windowed 1200x690, Dummy audio, 8 `yes`, HEAD `ec5ca2e` | 37 checks / **0 failures**, exit 0, 168 s; PAYOFF max 21.10 ms |
| busy2 | same, 8 `yes`, HEAD `ec5ca2e` | 37 checks / **1 failure** (payoff only, 42.3 ms, 29 over), exit 1, 154 s; stderr = that one FAIL line |
| hold probe | `docs/qa/659/scripts/probe_hold_659.gd --headless` on real `hud.gd` + `meadow.gd` | 24 checks / 0 failures (reproduced; same as High's `hold-probe.log`) |

Read from High's logs: `busy1..3`, `idle1`, `pause1`, `hold-probe.log`. The
numbers in `docs/qa/659/659-caption-hold.md` §2-§4 match those logs, including
the stderr byte sizes (342 / 0 / 342) and the failing check names.

## 1. Arm condition (`caption_card.visible`, `caption_time > 0.50`, line waiting)

**Yes, it covers the case that beat 657.** 658's run had the caption drawn once
and the clip end on the next frame with `caption_time` 5.24-5.67. The new rule
does not read `caption_unseen()`: it checks the card is visible, `caption_time`
is above `0.35 + 0.15`, and a line waits (`cut_line`, `queued_recording` or
`line_queue`). That is true in the 658 case and in both cases below.

My busy runs (both armed at arrival with the clip already ended, the guide in
`line_queue`):

```
busy1 WORDS_ARRIVAL t=0.000 ... card=true caption_time=5.67 voice_playing=false voice_clip=opening-lantern-words queue=1 hold=true owed=false
busy1 WORDS_ARRIVAL t=6.618 ... card=true caption_time=0.35 voice_playing=false ... queue=1 hold=true
busy1 WORDS_ARRIVAL t=6.649 ... caption='Find the three missing pages. Put the sun first, then the dog, then the hat.' card=true caption_time=5.35 voice_playing=true voice_clip=chapter93-story-guide queue=0 hold=false
busy2 WORDS_ARRIVAL t=0.001 ... card=true caption_time=5.68 voice_playing=false ... queue=1 hold=true
busy2 WORDS_ARRIVAL t=6.356 ... card=true caption_time=0.34 ... queue=1 hold=true
busy2 WORDS_ARRIVAL t=6.379 ... caption='Find the three missing pages. ...' card=true caption_time=5.37 voice_playing=true voice_clip=chapter93-story-guide queue=0 hold=false
```

`PASS: No worksheet instruction is visible at Words arrival` in both runs, and
`PASS` for Grove arrival in both. Held caption, then the guide, with no `owed`
state and no failure besides payoff.

**Does it ever hold a line it should not?** I found no wrong hold in play:

- **Captions off:** `caption_hold_needed()` returns false on `not
  captions_enabled` or a hidden card (probe: "captions off: hidden card never
  arms"); the owed branch releases and drops the owed flag when captions are
  off. No hold.
- **No waiting line:** returns false (probe). A single arrival line with nothing
  behind it is never held.
- **A child's own zap:** the zap line is not held. During a hold the channel is
  silent (`voice.playing == false`), so `_record` takes the zap line straight to
  `_speak`: it clears both hold flags and speaks at once; `_speak` clears
  `queued_recording` only, so the guide in `line_queue` is kept and plays after
  the zap line ends (and after the zap caption's tail if that caption also ends
  above 0.50). That is the game answering the child at once.
- **A very short clip:** `hud.say` sets `caption_time = maxf(2.0, clip + 0.35)`.
  A clip shorter than about 1.5 s therefore finishes with `caption_time > 0.50`
  on any host, so a line waiting behind it now waits until the caption reaches
  its 0.35 s tail (up to ~1.65 s later). This is a rule-level change in normal
  play, not only under load. It is benign: the short caption keeps the 2.0 s
  minimum the HUD already gives it. I saw no short clip with a waiting line in
  the opening route; it was not measured in the game.
- **A mildly busy host:** any clip that loses more than ~0.15 s of process delta
  (frames longer than the engine's ~0.136 s cap) ends above 0.50 and holds the
  waiting line to the caption's tail. The caption then gets its full timer in
  process time; the next line is a little later, never lost.
- **Dummy audio note:** under Dummy audio the 5.32 s Words clip ends at t=2.445
  with `caption_time=3.24`, so even the idle run arms the hold (guide at 5.358,
  after the full 5.67 s). On a real output device the clip should end at the
  ~0.35 tail and no hold should arm; that path is covered by the rule probe
  (0.40 no hold, 0.50 no, 0.51 yes), not by a real-audio run.

## 2. Pause, Codex and modal

**Code:** `_caption_hold_process()` is called from `_process` (2459) before the
inactive early return. `blocked = not explorer.active or hud.modal_open()`. While
blocked, an armed hold is cleared (`caption_hold_pending = false`,
`caption_hold_owed = true`) and nothing is released or popped. `_pause()` sets
`explorer.set_active(false)`; the Codex sets active false and `modal_open()` true
(`codex.visible`). On resume the owed branch re-arms through
`caption_hold_needed()` when the card is back and `caption_time > 0.50`, else
releases with `_finish_recording(true)`. With captions off it releases without a
card.

**High's log** (`docs/qa/659/logs/pause1.log`, 8 `yes`):

```
PAUSE659 hold_seen=true hold=true owed=false active=true caption_time=5.14 queue=1 voice_playing=false
PAUSE659 paused=true active=false menu=true modal=false card=true hold=true owed=false caption_time=5.14 queue=1
PAUSE659 during_pause guide_playing=false hold=false owed=true active=false caption_time=5.14 queue=1 voice_playing=false
PAUSE659 resumed=true active=true menu=false hold=true owed=false caption_time=5.10 queue=1
PAUSE659 after_resume guide_playing=true active=true hold=false owed=false caption_time=5.36 queue=0 voice_playing=true
```

The hold cleared to owed, the timer froze (5.14), no guide voice or caption
played during 2.5 s of pause, it re-armed on resume, and the guide played after
the caption's stay. All five `PAUSE659` checks PASS. My hold probe reproduces
the pause and modal cases (`paused ... owed=true ... rec=1`,
`resumed_rearmed ... hold=true`, `modal ... owed=true`, `modal_closed ...
hold=true`, then release at the tail).

**The probe's route failure is a probe limitation, not a defect.** The route
check `_check(forced_control_frames == 0, "The route never forces the explorer
active")` counts every frame with the explorer inactive after play began. The
659 pause probe deliberately presses Escape and sits in the pause card for
2.5 s, so its own pause produces the counted frames (148 ≈ 2.5 s). The base
probe has no pause and passes that check in my two busy runs and in idle1.
Nothing in the game keeps the explorer inactive outside the pause card.

## 3. Release cannot re-arm; flags clear on new speech

- Release: `_caption_hold_process()` sets `caption_hold_pending = false` and
  calls `_finish_recording(true)`. `_finish_recording(skip_hold := false)` runs
  `if not skip_hold and caption_hold_needed(): return`; with `skip_hold = true`
  the arm check is skipped, so the release cannot re-arm in the same call. The
  probe confirms: `hidden_card_release card=false ct=5.00 hold=false` and it
  popped the queued line once.
- Signal order: `voice.finished` connects to `_finish_recording` (no argument →
  `skip_hold = false`); `_finish_chirp` calls `_finish_recording()`; only the
  release passes `true`.
- No stale held line: `_speak` clears `caption_hold_pending` and
  `caption_hold_owed` in both branches (chirp 1441-1442, clip 1476-1477);
  `_cancel_narration` clears both (1567-1568); `_return_to_title_from_ending`
  clears both (5346-5347). Travel calls `_cancel_narration("travel to ...")`
  (2631), which also empties `queued_recording`, `line_queue` and `cut_line`, so
  nothing held survives a travel. A new line during a hold (zap, chirp, forced
  line, or `_record` from any scene) clears the flags and speaks at once; a WAIT
  line in `line_queue` stays FIFO and plays after the current line, which is the
  existing queue rule. I found no path where a held line plays late after a
  cancel, travel or a replaced line.
- Owed edge (code only): pause, turn captions off in the grown-up corner, resume
  → the owed branch sees `not captions_enabled`, clears owed and releases; the
  guide speaks without a caption.
- Pre-existing and unchanged: the 382 opening-arc guard in `_finish_recording`
  (`_opening_arc() and not progress.opening_ready() and
  _is_opening_voice_clip(_voice_stream_id())`) can return without popping. It
  reads the same ended clip id at release as it did at the natural finish
  before 659. The opening route has 3 sunbeams (`opening_ready()` true), so it
  did not fire in any run.

## 4. The 657 record correction

Truthful against the logs:

- `docs/qa/657/logs/busy4.log`: 38 checks / 2 failures; Words PASS;
  `caption_hold_queue` t=87.110, `caption_hold_release` t=94.072,
  `record_enter clip=chapter93-story-guide` t=94.078. `busy4-stderr.log` has the
  payoff FAIL (38.1 ms) and the trace's script-error guard. Matches.
- `final-busy.log`: 37/1, payoff 45.7 ms. `final-run1..6.log`: 37/1 each,
  payoff 23.0-25.1 ms. `before-run1..3.log`: 0/1/1 failures (payoff 21.08 once,
  24.83 and 22.97). `busy2.log`: 37/2, Words FAIL; `busy3.log`: 38/3, Words FAIL.
  The 658 audit run (37/2, Words FAIL at `ae78f56`) matches my report.
- What was false is now marked wrong in the header, §4 and §7; the §7 note names
  the shorter-stall case as the one that failed and says 659 fixes it.
- Nit: the correction header cites `docs/658-audit.md`; the file is
  `docs/qa/658-audit.md`.

## 5. What the rework could have broken

- **Ending return:** `_return_to_title_from_ending()` clears both flags before
  the title is shown (5346-5347). Checked in code; not run.
- **Ending under a stall (new edge, unproven):** `_begin_ending()` and
  `_wake_star_tree()` set `queued_recording` right after `_record`. If that line
  ends above 0.50 (a stall), the hold parks the `thanks` / `invite` line.
  `_run_story_ending` waits with `_story_ending_wait_voice`, which waits only on
  `voice.playing`; under the hold `voice.playing` is false, so the ending can
  move to its next `_record` (which clears `queued_recording`) or to `_travel`
  (which cancels narration) and the parked line is dropped. This needs a stall
  in the ending line; the ending was not stalled or measured in 659 or here.
- **Star finale beats and Storysong scenes:** they emit through
  `narrated` → `_record`/`_queue_or_record` and do not await the voice
  (`star_finale._next_line` uses `script_at` timing; `grove_story` emits on
  events). A normal WAIT line behind a clip waits to the caption tail; under a
  stall, a scene that emits its next line inside the hold window would leave
  the parked line to play after the new line. Not measured; read from the code.
- **Travel away / re-entry:** travel clears both flags and all queues through
  `_cancel_narration`; re-entry re-runs `refresh_island` and `_story_intro`,
  and the story flag stops the guide being queued again. Checked in code; no
  new run.
- **Normal single arrivals:** `idle1.log`: the Words caption is on the card with
  `caption_time` 5.67 at arrival, the Dummy clip ends at 2.445, the hold arms at
  2.462, the caption stays unchanged to 5.341 (0.35) and the guide plays at
  5.358. Text, look and the 5.69 s timer are unchanged; the caption now always
  shows for its full timer, which is better than 11.117 under Dummy audio.
- **Grove arrival:** check PASS in my busy1 and busy2.

## 6. Rule for build 11.118

**GO.** Take the ordinary gates before publishing: the full headless suite and
a Windows export were not part of this read-only pass.

Plainly: on the golden path the child is better off than in 11.117. At Words the
caption now always gets its full display time before the worksheet guide, on an
idle host and under 8-burner load (2/2 of my runs, 3/3 of High's). I saw no new
downside on the measured path. The remaining limits are those already named:
under a stall the Words voice clip is not replayed (the child reads the caption
in silence, then hears the guide); the ending and Storysong lines under a stall
are unproven; all runs used Dummy audio.

## What holds / what I could not check

Holds: the 658 arm-rule failure is fixed and reproduced as fixed by me; pause,
Codex and modal do not speak under the menu and re-arm; release cannot re-arm;
no stale held line path found; the 657 record correction is accurate; the normal
arrival keeps its caption for the full timer.

Not checked: the full suite and the Windows export; a run with real audio
output; the ending and Storysong lines under a forced stall; a short clip with a
waiting line in the real game; a travel-away or re-entry run.

## Commit

This file only: `docs/qa/659a-audit.md`.
