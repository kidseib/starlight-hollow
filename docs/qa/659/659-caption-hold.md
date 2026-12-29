# 659 — rework of the 657 Words caption hold

Date: 2026-12-29 (UTC). Tree: `godot-development` at `8345750` plus this piece.
Build 11.117 is sealed and untouched; nothing was exported.

Outcome in one line: the hold now arms when the caption on the card has not had
its own display time (`caption_card.visible` and `caption_time > 0.50` with a
line waiting behind it), not when the caption was never drawn. It is cleared to
"owed" while the explorer is inactive or a menu/Codex is open and re-arms on
resume; the release calls `_finish_recording(true)` so it cannot re-arm in the
same call.

## 1. What changed

`godot/world/meadow.gd`:

- `CAPTION_TAIL = 0.35` (unchanged tail) and `CAPTION_HOLD_MARGIN = 0.15`, so
  the arm threshold is `caption_time > 0.50`. A normal finish sits at ~0.35;
  a stalled finish sits near 5.5 (this now includes the 658 audit's case: the
  caption was drawn on one frame, the clip ended on the next, `caption_time`
  was still 5.24-5.67).
- `caption_hold_needed()`: requires a valid HUD, `captions_enabled`, a visible
  `caption_card`, `caption_time > 0.50`, and a waiting line (`cut_line`,
  `queued_recording` or `line_queue`). It no longer reads `hud.caption_unseen()`.
  It records `caption_hold_pending = true`, `caption_hold_owed = false`.
- New `caption_hold_owed`: a hold cleared because the explorer became inactive
  or a menu/Codex opened. Set in `_process` by `_caption_hold_process()`, which
  also clears `caption_hold_pending` there. On resume (explorer active, no
  modal, captions on, card visible) it re-arms through `caption_hold_needed()`
  while `caption_time > 0.50`; if the caption is already at or below the
  threshold at resume, it releases at once. `_speak` (both branches),
  `_cancel_narration` and `_return_to_title_from_ending` clear both flags.
- Release: `_caption_hold_process()` calls `_finish_recording(true)`;
  `_finish_recording(skip_hold := false)` only calls `caption_hold_needed()`
  when `not skip_hold`. The release cannot re-arm in the same call.
- Release condition is unchanged: card hidden/captions off, or
  `caption_time <= 0.35`. The caption's 5.69 s timer is not shortened; the
  queued line waits until the caption reaches the same 0.35 s tail.
- `hud.gd` is unchanged from 657 (its `_caption_drawn`/`caption_unseen()` are
  still there but the hold no longer uses them).

`godot/tools/qa/qa_opening_loop.gd`: the probe's checks are unchanged. The
state line now also prints `hold=` and `owed=`, and a watcher keeps printing
`WORDS_ARRIVAL` changes after the 1.0 s check window (every change or 0.5 s,
up to 14 s) until the worksheet guide (`chapter93-story-guide`) plays, so the
log shows the held caption and the guide that follows.

`docs/qa/657/657-words-caption.md`: corrected. The claim that the Words check
read 0 failures on all post-fix runs is marked wrong (the 658 audit read FAIL on
`ae78f56`), the §4 paragraph now says what the 657 runs actually showed, and
the §7 "stalls shorter than the clip" note now says that case failed and is
fixed here.

## 2. Headless rule check (`logs/hold-probe.log`, 24 checks / 0 failures)

`docs/qa/659/scripts/probe_hold_659.gd` drives the real `hud.gd` and
`meadow.gd` (no game): `run: Godot --headless --path godot --script
docs/qa/659/scripts/probe_hold_659.gd`. All 24 checks PASS:

- normal finish (caption_time 0.40) does not arm; margin edge: 0.50 no, 0.51 yes;
- the 658 case (drawn caption, 5.67 s left, line queued) arms the hold;
- no waiting line -> no hold; `cut_line` alone arms; captions off/hidden card
  never arms;
- release at 0.34 clears the hold and pops the queue once; a hidden-card
  release while `caption_time` is 5.00 does **not** re-arm in the same call;
- pause (`ex.active = false`): clears to `owed`, queue stays (rec=1); after
  resume the hold re-arms, then releases at the tail;
- resume with the caption already at 0.20 releases at once;
- modal open (`hud.import_window`) clears to `owed`, closing re-arms, tail
  releases.

## 3. Probe runs (dev project, windowed 1200x690, Dummy audio)

Command per run (`docs/qa/659/scripts/run-659.sh`): 8 `yes` CPU burners for the
busy runs, then `STARLIGHT_QA_GRABBER=0 Godot --path godot --audio-driver Dummy
--qa-no-focus-pause --windowed --rendering-driver d3d12 --resolution 1200x690
--position 0,0 --script res://tools/qa/qa_opening_loop.gd`. Logs in `logs/`.

| run | load | checks / failures | failing checks | PAYOFF_FRAME | sec |
|---|---|---|---|---|---|
| idle1 | 0 | 37 / 0 | none | max=21.73 over=0 samples=631 | 124 |
| busy1 | 8 `yes` | 37 / 1 | payoff frame only (34.6 ms, 21 over) | max=34.61 samples=612 | 149 |
| busy2 | 8 `yes` | 37 / 0 | none | max=20.11 over=0 samples=775 | 147 |
| busy3 | 8 `yes` | 37 / 1 | payoff frame only (41.9 ms, 26 over) | max=41.86 samples=744 | 149 |
| pause1 (`qa_659_pause_hold.gd`) | 8 `yes` | 42 / 2 | payoff frame (45.6 ms) and the probe's own "never forces the explorer active" route check (148 inactive frames = the deliberate 2.5 s pause) | max=45.64 samples=778 | 155 |

The Words arrival check (`PASS: No worksheet instruction is visible at Words
arrival`) passed in **every** run: idle1, busy1, busy2, busy3, pause1. In the
three busy runs the probe read the Words caption at the 1.0 s check (not the
guide), and the watcher then showed the caption held to its 0.35 s tail and the
guide playing after it. The Grove arrival check (`PASS: No worksheet
instruction is visible at Grove arrival`) also passed in all four
`qa_opening_loop` runs.

### Busy-run `WORDS_ARRIVAL` states

| run | t=0.000 (arrival) | hold state | tail | guide after |
|---|---|---|---|---|
| busy1 | caption=Words, card=true, caption_time=5.67, voice_playing=false, voice_clip=opening-lantern-words, queue=1, hold=true | hold=true from t=0.000 through t=6.602 (caption_time 5.67 -> 0.35) | t=6.602 caption_time=0.35, hold=true, queue=1 | t=6.625 caption='Find the three missing pages…', caption_time=5.36, voice_playing=true, voice_clip=chapter93-story-guide, queue=0, hold=false |
| busy2 | caption=Words, card=true, caption_time=5.68, voice_playing=false, queue=1, hold=true | hold=true t=0.000 -> t=6.276 (5.68 -> 0.34) | t=6.276 caption_time=0.34, hold=true, queue=1 | t=6.298 guide caption, caption_time=5.37, voice_playing=true, voice_clip=chapter93-story-guide, queue=0, hold=false |
| busy3 | caption=Words, card=true, caption_time=5.68, voice_playing=false, queue=1, hold=true | hold=true t=0.000 -> t=6.409 (5.68 -> 0.34) | t=6.409 caption_time=0.34, hold=true, queue=1 | t=6.432 guide caption, caption_time=5.36, voice_playing=true, voice_clip=chapter93-story-guide, queue=0, hold=false |

(`logs/busy1.log`, `logs/busy2.log`, `logs/busy3.log`; stderr 342 / 0 / 342
bytes: only the payoff `ERROR: FAIL` lines on busy1 and busy3.)

### Pause during the hold (`logs/pause1.log`)

`docs/qa/659/scripts/qa_659_pause_hold.gd` is a copy of `qa_opening_loop.gd`
with a pause block after the Words check (run with 8 `yes`):

| step | state |
|---|---|
| hold armed | `PAUSE659 hold_seen=true hold=true owed=false active=true caption_time=5.14 queue=1 voice_playing=false` |
| Escape pressed, 4 frames | `paused=true active=false menu=true modal=false card=true hold=true owed=false caption_time=5.14 queue=1` (card still up for that frame) |
| 2.5 s paused | `guide_playing=false hold=false owed=true active=false caption_time=5.14 queue=1 voice_playing=false` (hold cleared to owed, caption hidden, timer frozen, no guide, no voice) |
| Escape to resume | `resumed=true active=true menu=false hold=true owed=false caption_time=5.10 queue=1` (re-armed) |
| after resume | `guide_playing=true active=true hold=false owed=false caption_time=5.36 queue=0 voice_playing=true caption='Find the three missing pages…'` at `WORDS_ARRIVAL t=8.402` |

All five `PAUSE659` checks PASS: hold armed; Escape opens the pause card; the
queued guide does not play under the pause card; Escape resumes control; the
guide plays after resume once the caption has had its stay. The two failures
are the payoff frame and the route's "never forces the explorer active" check,
which counts the probe's own deliberate inactive frames (148).

### Normal single-arrival case (`logs/idle1.log`)

`WORDS_ARRIVAL t=0.000`: caption='The Words glade is full of songs. The dark
lantern is waiting past the animals.', card=true, caption_time=5.67,
voice_playing=true, voice_clip=opening-lantern-words, queue=1, hold=false.
The Dummy audio clip ended at `t=2.445` with `caption_time=3.24`, so the hold
armed at `t=2.462`; the caption stayed on the card unchanged to
`t=5.341 caption_time=0.35`, and the guide replaced it at `t=5.358`
(caption='Find the three missing pages…', caption_time=5.36,
voice_clip=chapter93-story-guide, hold=false). Text, card, look and 5.69 s
timer are unchanged; the child reads the Words line for its full stay, then
hears/reads the guide. On a real audio device playing at real time the clip
ends at the ~0.35 tail and no hold arms (unit probe: caption_time 0.40 -> no
hold). The same hold behaviour appeared in all four `qa_opening_loop` runs.

## 4. Smoke (`logs/smoke-console.txt`, dev project)

| probe | mode | result | sec | stderr |
|---|---|---|---|---|
| `qa_third_person` | headless | 54 checks / 0 failures | 35 | 0 |
| `qa_third_person` | windowed 1200x690 | 56 checks / 0 failures | 49 | 0 |
| boot (`--qa-build-170`) | headless | exit 0, `BUILD170_EXPORT ok=true checks=37 failures=0` | 29 | 0 |
| boot (`--qa-build-170`) | windowed 1200x690 | exit 0, `BUILD170_EXPORT ok=true checks=38 failures=0` | 52 | 0 |
| `qa_492_hit_miss_guard` (`hit_miss`) | headless | 36 checks / 0 failures | 6 | 0 |

## 5. Second zone arrival, ending, Storysong scenes

- **Grove arrival** (the probe's other zone arrival, checked by
  `_assert_opening_quiet("Grove arrival")`): PASS in idle1, busy1, busy2 and
  busy3 under the same burners. The probe prints no `WORDS_ARRIVAL`-style state
  for Grove; its check did not fail.
- **Guard reach:** `caption_hold_needed()` is called only from
  `_finish_recording()`, which every voice `finished`, every chirp timer
  (`_finish_chirp`) and the release path go through, for every zone and every
  caller of `_record`/`_speak`. So the arm/release rule is the same for all
  zones and for the Storysong scenes (`grove_story`, `falls_sluice`,
  `island_oddities`, `island_keepsake`, `character_beat`, `fun_pass`) and the
  ending lines.
- **Not exercised under load:** the ending (`_begin_ending`, `_wake_star_tree`,
  `_run_story_ending` with `moss-ending`/`boat-ending-*`) and the Storysong
  scene lines were not forced into a stall in this piece; only Words and Grove
  arrivals were measured. `_return_to_title_from_ending()` now clears both hold
  flags so a hold cannot survive to the title; the ending's own waits
  (`_story_ending_wait_voice`) still wait only on `voice.playing`.

## 6. Can the caption still be lost by any path found?

- A **forced or cut line** (`_speak(..., force)` or a CUT line that passes
  policy) still takes the channel at once and clears the hold by design: the
  child's own zap/travel/interaction replaces the caption early. That is the
  game answering the child, not a slow frame swallowing the caption.
- **Travel away** mid-hold calls `_cancel_narration()`, which clears the hold and
  drops the queued guide; the Words caption stays on the card for its timer.
  Pre-existing cancel behaviour.
- **Captions off** (`captions_enabled = false`): no card, no hold, voice only.
- **A tap on empty** during the caption (`advance_caption` -> 0.05) releases the
  hold at once; the child skipped the line herself.
- **Frame delta above ~5.34 s:** would hide the card before `finished`; Godot
  4.7.2 caps the process delta at ~0.136 s even after a 12 s stall (658 delta
  probe), and no run here showed a drained timer, so this path was not
  observed. The fix relies on that engine cap.
- In the stalled case the Words voice clip has already finished during the
  stall and is not replayed; the child reads the caption in silence and then
  hears the guide. Residual from 657, unchanged.
- Pause/modal: the hold is never released under the menu or Codex; it clears to
  owed and re-arms or releases after resume. Pausing and returning to the
  title is not a path (pause only closes, or the window closes).

## 7. What is not proven

- No export was made; the sealed 11.117 build still has the old 657 behaviour.
- All runs use the Dummy audio driver; real audio output was not measured.
- The ending and Storysong scene lines were not stalled and measured; only
  Words (3 busy + 1 idle + 1 pause) and Grove (same runs) arrivals were.
- The payoff-frame check (22.2 ms budget) is host-load sensitive and failed on
  busy1 (34.6 ms), busy3 (41.9 ms) and pause1 (45.6 ms); it passed on idle1
  (21.73 ms) and busy2 (20.11 ms). The probe as a whole read 0 failures in two
  runs (idle1, busy2), 1 in busy1 and busy3 (payoff only), and 2 in pause1
  (payoff plus the deliberate-pause inactive-frame check). Thresholds and
  sample counts were not changed.
- Child hearing and real-hardware feel were not tested.

## 8. Commit

Code + probe: `fix(659): hold the caption until it has had its display time`
(`godot/world/meadow.gd`, `godot/tools/qa/qa_opening_loop.gd`); docs: this
record, the 657 correction and `docs/qa/659/{logs,scripts}`.
