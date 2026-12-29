# 662 — `_story_intro()` waits for the Words caption when its clip ended early

Date: 2026-12-29. Tree: `godot-development` at `aff1bea` plus this piece.
No export; the 11.117 build and `docs/qa/660/` were not touched. Max's 661 work
(hold only for zone arrival captions; ending and Storysong lines never arm it)
is unchanged; this piece adds to it and does not edit it.

Outcome in one line: when a Words travel frame runs long enough that the Dummy
arrival clip ends before `_story_intro()` runs, the intro line used to be spoken
at once over the arrival caption. Now `_story_intro()` sees the arrival caption
is still owed its display time, queues the intro behind it in the same
`line_queue` as the playing case, and the 659 hold releases it at the caption's
tail. The hint is read, then the guide plays once.

## 1. The hole (Max's 661 busy1, and its forced reproduction)

`_story_intro()` (`meadow.gd`) only parked the guide when `voice.playing` was
true (`SpeechPolicy.waiting` → `line_queue`). If the clip had already ended,
it fell through to `_record(line)` → `_speak`, which replaced the caption card
at once. The hold could not help: when the clip had ended there was nothing
queued behind it yet, so `caption_hold_needed()` returned false.

### Forced reproduction: `logs/before-repro.log`, `logs/before-repro-stderr.log`

QA hook in `_build_island()` (`meadow.gd`), inert unless set:
`STARLIGHT_QA_ARRIVAL_STALL_MS=4000` blocks the travel frame right after the
Words arrival line is recorded, then stops the voice stream (the ended clip as
the next frame sees it; a plain busy wait keeps `voice.playing` true until the
main thread processes a frame — `logs/before-arrival.log` shows that: after
4000 ms without the stop, `voice_playing=true` and the run passed).
`STARLIGHT_QA_STORY_TRACE=1` prints the `_story_intro()` state. The 662 branch
was disabled for this one run (`if false and owed_arrival:`), everything else
is the fixed tree; 1200x690 windowed, Dummy audio, `qa_opening_loop.gd`.

```
STORY_INTRO zone=words line=chapter93-story-guide voice_playing=false stream=opening-lantern-words ct=5.69 card=true queue=0 parked=[] hold=false owed_arrival=true
WORDS_ARRIVAL_STALL ms=4000 clip=opening-lantern-words voice_playing=false stream=opening-lantern-words ct=5.69
WORDS_ARRIVAL t=0.001 caption='Find the three missing pages. Put the sun first, then the dog, then the hat.' card=true caption_time=5.36 voice_playing=true voice_clip=chapter93-story-guide queue=0 hold=false owed=false parked=[] story_flag=true captions_enabled=true frame=3900
ERROR: FAIL: No worksheet instruction is visible at Words arrival (caption='Find the three missing pages. Put the sun first, then the dog, then the hat.' prompt='')
```

The Words hint ("The Words glade is full of songs…") was never read. The run
read 37 checks / 2 failures: Words arrival and the payoff frame (host noise,
23.5 ms). This is the same state Max found at `WORDS_ARRIVAL t=0.000` in
`docs/qa/661/logs/busy1.log` (`caption='Find the three missing pages…'`,
`voice_clip=chapter93-story-guide queue=0 hold=false owed=false`).

## 2. What changed (`godot/world/meadow.gd` only)

- New `_arrival_caption_owed()`: true when the voice is idle (not playing, not
  paused), no Honey chirp timer is on the card, `story_ending_active` is false,
  captions are on, the caption card is visible, `caption_time` is above
  `CAPTION_TAIL + CAPTION_HOLD_MARGIN` (0.50, the 659 threshold), and
  `_hold_clip_allowed()` (661: an arrival caption only — `opening-*`, a zone
  lantern owner line, or the zone story intro; never an ending or Storysong
  line; with no stream the 659 rule probe case is allowed).
- In `_story_intro()`, before `_record(line)`: if `not voice.playing` and
  `_arrival_caption_owed()`, append the intro line to `line_queue` (the same
  queue the playing case uses through `SpeechPolicy.waiting`) and call
  `caption_hold_needed()`. If it arms (always, under the same conditions), the
  intro waits; otherwise the append is removed and `_record(line)` runs as
  before. On release, `_finish_recording(true)` → `line_queue.pop_front()` →
  `_record(intro)`: the guide plays once, sound and caption, after the caption
  reaches its 0.35 s tail.
- The caption text, its 5.69 s timer and its look are unchanged; no new timer
  and no second guide call. `_guide()` is not called when `_story_intro()`
  returns true (it returns true on the parked path too).
- QA hooks, inert when unset: `STARLIGHT_QA_ARRIVAL_STALL_MS` (the forced long
  travel frame in `_build_island`) and `STARLIGHT_QA_STORY_TRACE` (one
  `STORY_INTRO` line).

## 3. After states for the forced 4000 ms travel frame (two runs)

`logs/after-stall-1.log`, `logs/after-stall-2.log`; same probe, 1200x690,
Dummy audio, `STARLIGHT_QA_ARRIVAL_STALL_MS=4000`.

```
STORY_INTRO zone=words line=chapter93-story-guide voice_playing=false stream=opening-lantern-words ct=5.69 card=true queue=0 parked=[] hold=false owed_arrival=true
WORDS_ARRIVAL_STALL ms=4000 clip=opening-lantern-words voice_playing=false stream=opening-lantern-words ct=5.69
```

| run | Words arrival check | at t=0 (first sample) | at tail | guide |
|---|---|---|---|---|
| after-stall-1 | PASS | `caption='The Words glade is full of songs. The dark lantern is waiting past the animals.' card=true ct=5.67 voice_playing=false voice_clip=opening-lantern-words queue=1 hold=true owed=false parked=[]` | `t=5.339 ct=0.34 queue=1 hold=true` | `t=5.355 caption='Find the three missing pages…' ct=5.36 voice_playing=true voice_clip=chapter93-story-guide queue=0 hold=false` |
| after-stall-2 | PASS | same, `hold=true queue=1` (captured at the tail: `t=5.351 ct=0.35 queue=1 hold=true`) | `t=5.351 ct=0.35` | `t=5.368` guide, `ct=5.36`, `voice_playing=true`, `queue=0`, `hold=false` |

Both runs: 37 checks / 1 failure, the payoff frame only (24.53 ms / 24.64 ms,
2 samples over 22.2 — host noise, same check failed on the baseline-style runs;
stderr 342 bytes = that one FAIL line). Words arrival PASS twice.

### Normal idle run, no stall (`logs/idle.log`)

37 checks / 1 failure (payoff frame 23.85 ms, 3 over). `STORY_INTRO …
voice_playing=true … owed_arrival=false`, then `_story_intro` takes the original
WAIT path: at `t=0.001` the Words line is on the card `ct=5.67 voice_playing=true
queue=1 hold=false`; at `t=5.369 ct=0.35 hold=true`; guide at `t=5.386`
`ct=5.36 voice_playing=true voice_clip=chapter93-story-guide queue=0`. Words
arrival PASS. So the new branch never fires while the clip is still playing.

## 4. Can the guide still show before the hint?

Paths checked in the code:

- **Words arrival, any frame length** — the 662 hole itself: travel frame longer
  than the clip → parked + hold (proved twice above). Clip still playing → WAIT
  in `line_queue` behind it (659 rule, proved in idle and 661's busy runs).
  Clip ends during a stalled frame after `_story_intro` queued it → hold arms at
  the clip's `finished` (659; 661 busy2–4).
- **Caption already gone** (`ct <= 0.50`, card hidden since t=0.59 at the
  earliest, or captions off): the hint has had its display time (or the child
  turned captions off); the guide speaks at once. No hint is replaced before it
  was read.
- **A Honey chirp is on the card** when the clip ends: chirps never hold (661);
  `_arrival_caption_owed()` is false and the guide replaces the quip. Not a
  hint.
- **Ending and Storysong lines**: `_story_intro()` is not on the ending path;
  `caption_hold_needed()` / `_arrival_caption_owed()` both return false for
  `story_ending_active` and for any clip `_hold_clip_allowed()` rejects.
  661's ending probe still reads 23 / 0 and A–D play once, in order (§5).
- **Other zones** outside the opening arc (Falls, Peaks, Cove, Hollow):
  `_story_intro()` runs at `_travel()` after the landing line (e.g. a leaving
  line or zone lantern line). With voice playing it queues as before; if that
  clip ends before the intro runs and its caption card still has time, it now
  waits for it. If the previous caption was not an arrival-class clip (a quip
  or Storysong line), the intro still speaks at once, as in 661.
- **Residual, read from the code, not driven:** if the Words arrival happens
  while `progress.opening_ready()` is false (not reachable by play, the arch
  opens on the third sunbeam), the hold's release hits the existing opening
  guard (`_finish_recording` returns for an `opening-*` clip before the arc is
  ready); the guide then stays in `line_queue` and plays at the next finished
  line instead of at the tail. No loss, late by one line.
- **Travel away during the hold** calls `_cancel_narration`, which clears the
  hold and `line_queue` (pre-existing behaviour; the words hint was still read
  for its full time if the hold was armed).

## 5. Smoke (dev project, no export; `logs/smoke-console.txt`)

| probe | mode | result | sec | stderr |
|---|---|---|---|---|
| 659 hold rule `docs/qa/659/scripts/probe_hold_659.gd` | headless | `HOLD659 done fails=0`, 24 PASS / 0 FAIL | 3 | 399 (exit leak `ERROR`/`WARNING` lines only) |
| `qa_third_person` | headless | 54 checks / 0 failures | 33 | 0 |
| `qa_third_person` | windowed 1200x690 | 56 checks / 0 failures | 43 | 0 |
| boot `--qa-build-170` | headless | `BUILD170_EXPORT ok=true checks=37 failures=0` | 28 | 0 |
| boot `--qa-build-170` | windowed 1200x690 | `BUILD170_EXPORT ok=true checks=38 failures=0` | 41 | 0 |
| `qa_492_hit_miss_guard` (`hit_miss`) | headless | 36 checks / 0 failures | 8 | 250 (exit leak `WARNING`/`ERROR` lines only) |
| 661 ending stall `docs/qa/661/scripts/probe_661_ending_stall.gd` | headless, Dummy audio | 23 checks / 0 failures | 81 | 0 |
| `finale_smoke` | headless | 63 checks / 0 failures | 2 | 0 |
| `qa_643_ending` | windowed 1200x690 | 69 checks / 0 failures | 74 | 0 |

661 ending marks from `logs/smoke-probe_661_ending_stall.log`:
A (`_wake_star_tree`, 5000 ms stall) `parked_by_hold=false`, played ending →
`chapter94-invite` → Honey after line, each once (`ending=1 invite=1 after=1`);
B (`_begin_ending`) `parked_by_hold=false`, `story-tree-finale` → thanks, each
once; C (`_begin_story_ending`) `saw_hold=false`, `moss-ending` →
`boat-ending-one` → `boat-ending-two`, each once, card and title shown; D
(pause/resume) ending → invite, each once. Ending probe marks
(`logs/smoke-qa_643_ending-windowed.log`): `start at=0.01` → `moss_line at=6.94`
→ `boat_two at=13.80` → `card at=17.39` → `title at=23.40`, `plays=1`, 69 / 0.
The smoke script hit the tool's 5-minute command limit before the ending probe;
`qa_643_ending` was run straight after and its line is in `smoke-console.txt`.

## 6. What is not proven

- No export; 11.117 unchanged. Real audio output was not measured (Dummy
  driver: its clips end in about 2.4 s regardless of real length).
- The forced long travel frame is QA code: a 4000 ms `OS.delay_msec` in the
  Words build plus `voice.stop()` to give the state the engine shows on the
  frame after a clip ended. In a real slow travel the end of the clip is
  delivered by the audio thread; the reproduced arrival state matches Max's
  `busy1` log, but no real hardware hitch was run. A run with 8 burners today
  (`logs/busy-before.log`, taken before the fix with a stall hook that did not
  stop the voice) passed Words arrival at `hold=true`, guide at `t=6.264`.
- Only the Words arrival was forced. Other zones' `_story_intro()` and the
  opening-not-ready residual above are read from the code.
- `qa_opening_loop` failed the payoff-frame check (22.2 ms budget) in every run
  here (23.5–24.6 ms, 1–3 samples); that check is host-load sensitive (661
  recorded 19.3–45.7 ms) and this piece adds no draw or light. Not a required
  662 gate and not fixed here.
- Child hearing and real-hardware feel were not tested.

## 7. Commit

`fix(662): story intro waits for the arrival caption when its clip ended early`
— `godot/world/meadow.gd` (`_arrival_caption_owed`, the `_story_intro` branch,
the two QA hooks) and `docs/qa/662/` (this record, `scripts/{run-662.sh,
smoke-662.sh}`, `logs/`).
