# Piece 603 — the Grove opening lantern speech "cut" is a probe timing bug, not a game cut

26 December 2026. Branch `godot-development`, start HEAD `2d9ff33`
(`602`), tree clean and level with origin. No game code, scene, art, prompt
or perf bar changed. No build, no stamp, no Desktop change. `godot/VERSION`
is unchanged. The probe `godot/tools/qa/qa_388_grove_speech.gd` is the only
code file changed (commit `6537087`). During the suite another chat committed
and pushed `f52c005` (`604`, exit-leak diagnosis); the suite ran on that tree
with our probe fix as its parent. This record is the next commit.

**Verdict: the probe was wrong.** The game plays `opening-lantern-grove` for
its full 5,225 ms and keeps its caption on screen until the line ends. The
probe stamped the line's start at its first `_process` poll after the caption
appeared. The line starts inside the long travel/build frame (the new zone is
built in one blocked frame), so that first poll lands 1.95–3.16 s into the
clip. The old measurement turned that missed pre-roll into a false "cut".

## 1. Before numbers

Sealed Desktop 11.103 EXE, `qa_388_grove_speech` alone, in
`docs/601/repeat/` (piece 602):

| run | checks / failures | exit | opening-lantern-grove shown |
|---|---|---|---|
| repeat run 1 | 21 / 2 | 1 | 3,172 ms of 5,225 ms |
| repeat run 2 | 21 / 2 | 1 | 3,217 ms of 5,225 ms |
| repeat run 3 | 21 / 2 | 1 | 3,171 ms of 5,225 ms |
| 601 first single run | 21 / 2 | 1 | 3,165 ms of 5,225 ms |
| 601 rerun (green) | 21 / 0 | 0 | `opening-lantern-grove` dropped at arrival (`non_story_cuts_story`) |

The same two failure lines each time: `opening-lantern-grove is heard whole,
or is dropped in favour of a story-grove-arrive that plays whole` and `No hint
or chatter cue is cut short at the Grove
(opening-lantern-grove(3172/5225))`. `cut_cues` never held any other clip.

## 2. What really happens (proof, with still)

The travel path is one blocked frame: `_travel_behind_veil` → `_travel` →
`_load_island` → `_cancel_narration`, `_record(leave)` (the leaving line,
`moss-leave-meadow`, 2,279 ms), then the Grove build. When the build takes
longer than the leaving line, `voice.playing` is already false when
`starlight_lantern.refresh_island` runs `_queue_or_record(opening-lantern-
grove)` inside the same blocked frame. The line is spoken and starts playing
there; the caption is set by `hud.say(caption, clip.get_length())` (hold =
clip length + 0.35 s) and the next line starts only on `voice.finished` at the
clip's natural end. No game code cuts it.

Temporary diagnostic copy of the probe (run 2, `docs/qa/603/proof/
diag-run2-cut-moment.log`) recorded the clip's own playback position at the
first poll that saw the caption:

```
SPEECH388 ev=start since_play_s=33.44 clip=opening-lantern-grove clip_len_ms=5225 voice=true pre_roll_ms=1952 ...
DIAG603 cut_moment since_play_s=36.56 observed_ms=3111 pre_roll_ms=1952 voice_playing=true voice_pos_ms=5016 caption_time=3.77 caption=[The Grove storybook is just ahead. Its warm pages are keeping something safe.] clip=opening-lantern-grove
SPEECH388 ev=end since_play_s=37.28 shown_ms=5791 observed_ms=3839 pre_roll_ms=1952 clip_len_ms=5225 clip=opening-lantern-grove
```

- At the moment the old check called the cut (3,111 ms after its observed
  start), the caption is still up, `caption_time` is 3.77 s and the voice is
  at **5,016 ms of 5,225 ms** — 209 ms before the clip's own end.
- At first sight the clip had already played **1,952 ms** before the poll.
  Diagnostic run 1 (`diag-run1-superseded.log`) measured `pre_roll_ms=3160`
  and `shown_ms=6128` of 5,225 ms.
- Still viewed: `docs/qa/603/stills/603-grove-cut-moment.png` (1280×720,
  Letterleaf Grove) shows the caption "The Grove storybook is just ahead. Its
  warm pages are keeping something safe." on screen with the Grove name
  card, Guide pill and control hints. Stills `603-grove-arrival.png` and
  `603-grove-approach.png` are the same run's arrival and approach frames.

## 3. What changed and why

`godot/tools/qa/qa_388_grove_speech.gd` only:

- On a new caption, if the voice is playing the same clip id, record
  `pre_roll_ms = round(game.voice.get_playback_position() * 1000)`.
- `shown_ms` = `observed_ms` (poll-to-poll wall time, as before) +
  `pre_roll_ms`. `observed_ms` and `pre_roll_ms` are printed and kept in each
  row.
- The log prints and the header comment explain the missed first frames.
- The tolerance stays **180 ms**. No check wording, threshold or game rule
  changed. The five known red probes were not touched.

Why the old check was invalid: it measured the caption from the first frame
the watcher polled, not from when the game spoke the line. A blocked frame at
the start of a line (here the zone build) hides the first 1.95–3.16 s of the
clip from the watcher while the clip is already playing; the old code charged
that time to the game as a cut.

## 4. After numbers

Probe change at `6537087`, five runs alone (windowed D3D12 1280×720, one at a
time, fresh `-Out` each), logs in `docs/qa/603/probes/qa_388_grove_speech-
run1..5.log`:

| run | checks / failures | exit | opening-lantern-grove path | observed ms | pre-roll ms | shown ms |
|---|---|---|---|---|---|---|
| 1 | 21 / 0 | 0 | dropped at arrival (superseded) | - | - | - |
| 2 | 21 / 0 | 0 | dropped at arrival (superseded) | - | - | - |
| 3 | 21 / 0 | 0 | dropped at arrival (superseded) | - | - | - |
| 4 | 21 / 0 | 0 | heard whole | 3,351 | 2,045 | 5,396 of 5,225 |
| 5 | 21 / 0 | 0 | heard whole | 3,630 | 2,229 | 5,859 of 5,225 |

Run 4 is the old failing path: the old check would have called 3,351 ms a cut;
with the clip's own pre-roll it is whole (5,396 ms, 171 ms over because the
end poll landed a frame late). `cut_cues=` is empty in all five runs.

Other probes run alone after the change, all exit 0 (`docs/qa/603/probes/`):

| probe | checks / failures |
|---|---|
| `qa_581_hud_legibility` | 19 / 0 |
| `qa_581_book_named_click` | 23 / 0 |
| `qa_581_captions_clear` | 17 / 0 |
| `qa_571_l1_words_pills` | 15 / 0 |
| `qa_571_l1_grove_pills` | 11 / 0 |
| `qa_571_l1_meadow_pills` | 17 / 0 |
| `qa_382_speech_order` (speech neighbour) | 20 / 0 |
| `qa_495_first_guide` | 89 / 0 |
| `qa_534_whisk_clicks` | 59 / 0 |

`qa_387*` probes do not exist. `qa_388_grove_speech` is the only `qa_388*`.
`qa_380_flow` and `qa_386_flow` were not rerun alone (both are suite
entries and are in the suite log below).

## 5. Other Grove lanterns and other lands

- **Other Grove speech:** in the five runs every other row was shown for at
  least its clip length: `story-grove-arrive` min 6,210 / 6,169 (n=5),
  `opening-lantern-wick-take` min 6,764 / 5,767 (n=5), `opening-
  lantern-wick-near` never started, `hour-hint` never started,
  `opening-grove-c5a4a514` min 3,621 / 3,532, `opening-mossy-7e6e3a7f` min
  4,656 / 4,583, `opening-spark-found` min 5,581 / 5,516, `story-first-wick`
  min 4,554 / 4,548, `moss-light-meadow` min 4,686 / 3,431, `moss-leave-
  meadow` min 2,383 / 2,279. No Grove lantern or cue is cut.
- **Other lands:** every land uses the same one channel (`_speak` /
  `hud.say(caption, clip.get_length())`) and the same hold (clip length +
  0.35 s; next line on `voice.finished`). Every land's travel also starts the
  leaving line inside the blocked travel frame, so the same *probe
  observation* lateness can occur for any first poll on a blocked frame, but
  that is not a caption cut. The suite includes `story_protection`,
  `story_gaps`, `parked_clip_guard`, `speech_gaps` and `words_lines`; all are
  green in §6.
- **Not measured:** no probe measures the on-screen caption duration of a
  travel-arrival line in Words, Falls, Peaks, Cove or Hollow. Only the Grove
  arrival line was measured here.

## 6. Full suite, clean tree

`qa.ps1 -Out build/qa/603-suite` (started 00:14 UTC, summary 2026-12-26
00:59:49 UTC), `docs/qa/603/suite/suite-summary.txt`:

```
suite run 2026-12-26 00:59:49 UTC
commit=f52c0057e1bfa0b2a8e85f95a4d4673bb6a5935d
tree=clean
entries=121
pass-lines=5022
fail-lines=0
exit=0
verdict=SUITE PASSED
```

`commit=f52c005` is `6537087` (this probe fix) plus the other chat's `604`
commit, which landed while the suite ran. Recounted from the 121 per-test
logs kept in `docs/qa/603/suite/` (plus `suite-summary.txt` and
`console.log`): 121 `*.log` files, **5,022 `^PASS` lines**, **0 `^FAIL`
lines**. The five known reds (`qa_first_fifteen`, `qa_opening_loop`,
`qa_331_perf`, `qa_331_stills`, `qa_356_cove_check`) are non-suite probes and
were not touched.

## 7. Not proven

- **No run on the sealed 11.103 EXE.** 603 had no build or stamp; the five
  post-change runs are on the working tree with `qa.ps1` (windowed D3D12
  1280×720, Dummy audio driver). The proof still of the cut moment is from
  the working tree too.
- **Nothing heard by ear** (Dummy driver). The voice position read
  (`get_playback_position`) is the engine's playback clock.
- **Cold-open lines** `story-open-two` (min 2,550 / 2,948) and
  `story-open-three` (min 4,123 / 4,172) showed less than their clip length
  in these runs; they are before arrival, not part of the Grove checks, and
  were neither diagnosed nor changed here.
- **The same pre-roll can hide any line that starts in a blocked frame** from
  the probe's poll. This fix accounts for it in `qa_388_grove_speech` only;
  other probes with the same poll-start pattern were not swept.
- **No hand walk**, no pad/touch, no hardware other than this machine.
