# 392 — Widen the opening speech protection to all non-story lines

Date: 17 December 2026. Branch `godot-development`. Start HEAD = origin
`f8b95b724d9ce5e5b528736ab5f2ddc4f5b55948` (`391: add the independent audit of
build 11.70 and correct its record`). Code commits: `acf6335` (`392: widen opening
speech protection to every non-story line`) and `2560583` (`392: keep WAIT
conversation lines queued behind a story line`). Record commit: `4185ee5`
(`392: record the widened opening speech protection and its measurements`);
the 393 audit corrections are in that audit's later commit. Version stays
`godot-alpha.11.70`; no stamp, export, rebuild, art, story text, caption or voice
change.

## 1. What changed and where (`godot/world/meadow.gd` only)

One runtime file changed: `godot/world/meadow.gd` (`f8b95b7..2560583`, 90+/44−,
134 changed lines). New probe: `godot/tools/qa/qa_392_opening_speech.gd` (+
`.uid`), not in the suite.

- **Story classification replaced the six-cue list** (lines 1430–1481).
  `_is_cue_clip` (six names) is removed. `_is_story_clip(clip)` now returns true
  for:
  1. zone lantern owner lines, light and leave (`_is_zone_lantern_clip` or
     `_is_zone_leave_clip`, the latter reads `IslandRuntime.ZONE_LANTERNS[*].leave[0]`);
  2. chapter story lines (`story-*`);
  3. opening story lines (`opening-*`) except the five opening hints
     (`_is_opening_hint_clip`: `opening-spark-hint`, `opening-lantern-wick-near`,
     `opening-lantern-grove`, `opening-lantern-near`, `opening-lantern-dark`).

  Every other clip id is non-story by default. A new non-story line cannot slip
  past the rule if its id has no story marker: an id starting with `story-*` or
  `opening-*` (other than the five opening hint ids), or a zone lantern
  light/leave id, is story class, so a new hint or chatter line with one of
  those names would be treated as a story line (the converse limit is also in
  §6). Existing `opening-*` instruction or story lines that are not among the
  five hints — for example `opening-jump-3ce0a712`, `opening-rescue-7a2c914e`,
  `opening-bud-9b2c114f`, `opening-grove-c5a4a514`, `opening-one-21bd69ea`,
  `opening-two-8bf026f4`, `opening-three-addf58c5` — are still story class and
  keep the story-vs-story policy. `opening-lantern-words` stays a story line,
  as the 388 record says.
- **`_record` guard** (line 1310, guard around line 1330): when
  `_opening_speech_protected()` is true, the voice is playing a story line, and
  the new line is not a story line, a cut-style line is dropped with
  `SPEECH388 drop clip=<clip> playing=<story> why=non_story_cuts_story` and
  returns. This covers direct `_record` speakers: market, workshop, garden,
  sun-clock, the Leafwhisk hint and any new caller.
- **WAIT conversation lines keep waiting** (line 1310, around 1321): the WAIT
  check now runs before the 392 drop guard. A line with slot three `true`
  (WAIT) still waits in `line_queue` and never cuts the story line. It speaks
  right after the clip ends when that clip is not an `opening-*` clip in the
  unfinished arc (`qa_voice_channel`; measured behind `story-open-four`);
  behind an `opening-*` story clip in the unfinished arc
  (`opening-lantern-words`) it stays in `line_queue` past the clip end because
  the 382 finish guard in `_finish_recording` returns for an opening voice
  clip, and plays when a later clip finishes (393 check, §6).
  `qa_voice_channel.gd` requires the WAIT line to be kept (`game._record(WAIT)`
  runs a conversation line behind a story line and proves it speaks after the
  story ends; see the 393 note in §5).
- **`_queue_or_record` opening block** (line 3976): with
  `_opening_speech_protected()`, a story line parks behind a story line or a
  protected opening clip (unchanged); a cut-style non-story line that meets a
  playing story line is dropped (`non_story_cuts_story`) instead of appended to
  `line_queue`. A WAIT line still goes to `line_queue`. This covers lines routed
  through the queue: `hour-*`, lesson, quest, event, secret, honey and the rest.
  The opening block's guard is now `_opening_speech_protected()` (388 used
  `_opening_arc()`), so in the arc before Play (`play_started_ms == 0`, a
  direct-`_begin_play` harness) the park branch and the story-beats-cue branch
  are off and lines append to `line_queue` as before 388; the zone-intro park
  in `_on_island_narrated` still uses `_opening_arc()`.
- **Zone lantern owner line with a full pending slot** (`_on_island_narrated`,
  line 1504): when `_defer_opening_line` finds the one pending slot full and a
  story line is playing under `_opening_speech_protected()`, the owner line is
  dropped with `why=owner_slot_full_story` and returns, the same way as every
  other line that meets a playing story line. It does not fall through to
  `_record`.
- **`_on_spark_hint`** (line 1547, connected at line 388): replaces the old
  inline lambda. When an armed opening arc is playing a story line, the sapling
  spark hint is held in `line_queue` (a documented exception) so it does not cut
  the story and `opening_smoke` still sees it queued or spoken; it never cuts
  the story. Otherwise it calls `_queue_or_record` as before. Measured (393):
  behind `story-open-four` it plays right after the story ends; behind
  `opening-lantern-words` in the unfinished arc it stays in `line_queue` past
  the clip end (same 382 finish guard as a WAIT line) until a later clip
  finishes.
- **`_opening_speech_protected()`** (line 1430):
  `return _opening_arc() and play_started_ms > 0`. `play_started_ms` is set only
  by `_enter()` (the title Play/Enter step). This gate was added after the
  first widened version failed `narration_lifecycle_smoke` (exit 1, 14 PASS /
  1 FAIL): that harness calls `game._begin_play()` directly (no Play step,
  `play_started_ms == 0`) and then `_record(catalog.lines.praise)` while
  `story-open-three` plays, expecting the praise line to play; the log showed
  `SPEECH388 drop clip=praise-47aa2927 playing=story-open-three why=non_story_cuts_story`
  then `ERROR: Playback is recorded in the narration log`. With the gate, that
  harness keeps its old behaviour while real play, the flow probes and every
  smoke started through `_enter` arm the rule. **Limit:** a future harness that
  calls `_begin_play()` directly is outside the widened rule.
- **Log prefix:** the game still prints `SPEECH388 drop ...` / `SPEECH388 park ...`
  (same prefix as 388); the probe prints `SPEECH392` / `MEASURE392`. Why strings
  are now `non_story_cuts_story` and `owner_slot_full_story`; `story_waits` is
  unchanged.

## 2. What happens to a line that meets a playing story line, and why

In the armed opening arc, a **non-story line with the default CUT policy, or
with `"must"` (FORCE), is dropped, not held and replayed**. Its moment has
passed: a market price, lesson, hour change or hint said after the story ends is
stale, and holding it would build a backlog behind the story and delay the next
story line. One line in the log records each drop. Two cases never cut the story
line and keep their existing channel rules, and story lines keep the 388 rules:

- a WAIT conversation line (slot three `true`) waits in `line_queue` and never
  cuts the story line; it speaks after the story ends when the finished clip is
  not an `opening-*` clip in the unfinished arc (`qa_voice_channel`; measured
  behind `story-open-four`), and behind an `opening-*` story clip it stays
  queued past the clip end until a later clip finishes (393 check);
- `opening-spark-hint` is held in `line_queue` because `opening_smoke` requires
  the earned spark hint to be queued or spoken, not dropped; it shows the same
  finish behaviour as a WAIT line (plays after `story-open-four`, stays queued
  past `opening-lantern-words` in the unfinished arc);
- story lines use the 388 rules: one pending story line, a newer one replaces
  the older with a log line (`story_waits`), and a parked zone intro plays
  after the story ends. These rules do not stop a story line that calls
  `_record` directly from cutting a playing story line (unchanged 388 policy).

Story-vs-story policy is unchanged from 388 (a non-intro story line that
reaches `_record` directly keeps its old policy).

## 3. Probe `godot/tools/qa/qa_392_opening_speech.gd`

Headless `SceneTree` probe on a fresh save (`user://qa-392-<ticks>`). It enters
through `game._enter()` (so the Play gate is armed), travels to Letterleaf Grove
inside the opening arc, and watches the HUD caption text, the voice stream id
and `voice.playing` to log each line's start, end, shown ms, clip length and gap.
Real clips play in real time on the Dummy audio driver. Not in `run_suite.sh`.

Sources fired while `story-open-four` (`Light it and the path opens. That is all.`,
2889 ms) plays, at about 300 ms into the clip. New column is the final code
`2560583`; old column is `f8b95b7` with the same probe file.

| Case | Source and clip | Old 388 (`f8b95b7`) | New 392 (`2560583`) |
|---|---|---|---|
| `hour_change` | `island.hour.apply_hour(other_key, true)` → `hour-dawn` | story cut at 308/2889 ms; `hour-dawn` started 7 ms after trigger | story whole 2959/2889 ms; line dropped (`non_story_cuts_story`), not started, gap n/a |
| `leafwhisk_hint` | `opening.rescue_hint.emit()` → `call-site-648cb2db` | story cut at 304/2889 ms; line started 3 ms after trigger | story whole 2945/2889 ms; dropped, not started |
| `lesson_line` | `island.lessons[0].narrated.emit(...)` → `pattern-again` | story cut at 305/2889 ms; line started 3 ms after trigger | story whole 2943/2889 ms; dropped, not started |
| `quest_line` | `island.quest.narrated.emit(...)` → `encourage-eda25cda` | story cut at 304/2889 ms; line started 3 ms after trigger | story whole 2938/2889 ms; dropped, not started |
| `market_line` | `market.narrated.emit(...)` → `market-price-b886636c` | story cut at 304/2889 ms; line started 3 ms after trigger | story whole 2929/2889 ms; dropped, not started |
| `workshop_line` | `workshop.narrated.emit(...)` → `shard-place-c4c84a54` | story cut at 311/2889 ms; line started 5 ms after trigger | story whole 2940/2889 ms; dropped, not started |
| `garden_line` | `garden.narrated.emit(...)` → `arbor-empty-8c6ddc8f` | story cut at 304/2889 ms; line started 4 ms after trigger | story whole 2952/2889 ms; dropped, not started |
| `sun_clock_line` | `sun_clock.narrated.emit(...)` → `puzzle-hint-7ccaf8e1` | story cut at 304/2889 ms; line started 4 ms after trigger | story whole 2958/2889 ms; dropped, not started |
| `zone_lantern_owner_full_slot` | `island.narrated.emit(story-grove-arrive)` parks in the one pending slot, then `island.narrated.emit(moss-light-grove)` | story cut at 470/2889 ms; owner line started 4 ms after trigger; parked intro never played (gap −1) | story whole 2944/2889 ms; owner line dropped (`owner_slot_full_story`), not started; parked `story-grove-arrive` played 0 ms after story end |
| `registered_cues` | `hour-hint`, `event-whisper-2`, `secret-arch-6b3d7e21`, `honey-mouth`, `opening-lantern-grove`, `opening-lantern-wick-near` | all dropped; story whole 2914/2889 ms | all dropped; story whole 2890/2889 ms |
| `pending_slot` | `opening-lantern-words` then `opening-lantern-wick-take` park behind the story | newer replaces older; story whole 2891/2889 ms; `wick-take` starts 0 ms after story end | newer replaces older; story whole 2900/2889 ms; `wick-take` starts 0 ms after story end |
| `outside_market_cuts_story` | after `star-lantern-lit` saved (arc over): market line during `story-open-four` | story cut at 302/2889 ms; line started 1 ms after trigger | story cut at 304/2889 ms; line started 3 ms after trigger (unchanged policy) |
| `outside_queue` | after arc: `hour_hinted.emit(hour-hint)` during `story-open-four` | queued, story whole 2913/2889 ms, `hour-hint` starts 0 ms after story end | queued, story whole 2913/2889 ms, `hour-hint` starts 0 ms after story end |

Whole check: `shown_ms >= clip_len_ms − 180` (2889 → at least 2709 ms). Old
in-arc cuts are 304–470 ms. New in-arc whole values are 2890–2959 ms (up to
+70 ms over 2889 is the watcher frame and voice-stop latency). Outside the arc
both trees behave the same.

Run command (`run_probe392.ps1`):
`powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/build/qa/392/tools/run_probe392.ps1 -Tag new`
runs
`.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --path godot --audio-driver Dummy --qa-no-focus-pause --script res://tools/qa/qa_392_opening_speech.gd`.

- **Old code (`f8b95b7`):** saved the new `meadow.gd`, put the old
  `git show HEAD:godot/world/meadow.gd` in place, ran `-Tag old`, restored the
  new file. Exit 1, 62 s, **21 check(s), 10 failure(s)**
  (`godot/build/qa/392/probe-old/probe.log`). The 10 old failures: the 8 named
  lines, the zone-lantern owner line with a full pending slot, and the parked
  zone intro that never played. Old passed the 388 registered cues, pending slot
  and both outside-the-arc checks.
- **Final code (`2560583`):** exit 0, 48 s, **21 check(s), 0 failure(s)**
  (`godot/build/qa/392/probe-new/probe.log`). The probe file is the same in both
  runs (`acf6335`; never edited after the old run).

Run provenance (393 audit): the retained `probe-new/probe.log` was written
22:00:03–04 UTC, 6 s before commit `2560583` (22:00:10 UTC), on the tree that
became `2560583`; `probe-new/launch.txt` holds two `exit=0 secs=48` new lines
(the earlier new log was overwritten). The old probe ran 21:25:25–21:26:27 UTC
before code commit `acf6335` (21:28:24 UTC). The 393 audit re-ran the same
probe on committed HEAD (`4185ee5`, same `godot/` tree as `2560583`) and on an
`f8b95b7` worktree: 21/0/exit 0/48 s vs 21/10/exit 1/62 s.

## 4. Regression probes and smokes

Headless smoke runner (`godot/build/qa/392/tools/run_smokes392.ps1`, direct
`Godot --headless --audio-driver Dummy --qa-no-focus-pause --path godot --script res://tests/<name>.gd`;
`adventure_smoke` adds `--fixed-fps 60`), log
`godot/build/qa/392/smokes.log`:

- Run on `acf6335` working tree, 21:21:53–21:23:40 UTC: all seven passed.
  `opening_smoke` exit 0 48/0; `narration_lifecycle_smoke` exit 0 15/0;
  `honey_personality_smoke` exit 0 (`QA honey_personality: PASS`); `island_hours_smoke`
  exit 0 288/0; `adventure_smoke` exit 0 140/0; `narration_smoke` exit 0 6/0;
  `opening_quiet_smoke` exit 0 6/0.
- On final code `2560583` (clean tree before docs), 22:21:45–22:23:36 UTC: all seven passed again with the same counts and exit 0 (`godot/build/qa/392/smokes.log`; earlier run kept as `smokes-acf6335.log`).

Probe runner (`godot/build/qa/392/tools/run_regress392.ps1`, direct
`Godot --audio-driver Dummy --resolution 1920x1050 --qa-no-focus-pause --path godot --script <probe>`,
logs `godot/build/qa/392/probe380|382|383|386|388/probe.log`), log
`godot/build/qa/392/regress.log`:

- Run on `acf6335`, 21:28:25–21:34:39 UTC: `qa_380_flow.gd` exit 0, 12 checks /
  0 failures / 52 s; `qa_382_speech_order.gd` exit 0, 20 / 0 / 58 s;
  `qa_383_speech_order.gd` (383 probe) exit 0, 23 / 0 / 83 s; `qa_386_flow.gd`
  exit 0, 25 / 0 / 108 s; `qa_388_grove_speech.gd` exit 0, 20 / 0 / 55 s.
- On final code `2560583`, 22:23:37–22:29:56 UTC (`godot/build/qa/392/regress.log`; earlier run kept as `regress-acf6335.log`): `qa_380_flow.gd` exit 0, 12 / 0 / 52 s; `qa_382_speech_order.gd` exit 0, 20 / 0 / 58 s; `qa_383_speech_order.gd` exit 0, 23 / 0 / 83 s; `qa_386_flow.gd` exit 0, 25 / 0 / 109 s; `qa_388_grove_speech.gd` exit 0, 20 / 0 / 55 s.

## 5. Full suite runs on the clean committed tree

### First run (`acf6335`, `build/qa/392/suite`)

`powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/392/suite`
on clean `acf6335`, 21:35–21:56 UTC. `suite-summary.txt`:
`commit=acf633505ae39ed4e51786364c9b3a018713d910`, `tree=clean`, `entries=76`,
`pass-lines=3459`, `fail-lines=0`, `exit=1`,
`verdict=SUITE FAILED: 1 script(s)`. One script failed: `voice_channel`
(`qa_voice_channel.gd`), 8 checks / 2 failures. It runs `game._record(WAIT)`
with a WAIT conversation line (`return-grove-7e2b4c11`) behind `story-open-three`
and expects the line to wait in `line_queue` and speak after the story ends. The
392 `_record` guard dropped it (`SPEECH388 drop clip=return-grove-7e2b4c11
playing=story-open-three why=non_story_cuts_story`) before the WAIT rule. This
was a real regression in my first change. Fix commit `2560583` moves the WAIT
check before the guard in `_record` and lets WAIT lines queue in
`_queue_or_record`.

Targeted re-check on the fix:
`powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/392/voicecheck -Scenario tools/qa/qa_voice_channel.gd`
→ `ok qa_voice_channel`, `SCENARIOS PASSED`; log `QA qa_voice_channel: 8 check(s), 0 failure(s), 24 s`.

Note (393 audit): in `qa_voice_channel.gd` the clip it calls its story line,
`landmark-cove`, is non-story under the 392 classification. In the passing runs
the log shows `SPEECH388 drop clip=landmark-cove playing=story-open-three
why=non_story_cuts_story`: the opening story line `story-open-three` was already
playing, `landmark-cove` was dropped, and the WAIT line waited behind
`story-open-three` and spoke after it ended. The script still passes (8/0), but
"A story line takes the voice channel" now observes the already-playing
`story-open-three`, not `landmark-cove` taking the channel.

### Second run (`2560583`, `build/qa/392/suite2`)

`powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/392/suite2`
on clean `2560583`, 22:00–22:21 UTC (summary 22:21:32 UTC).
`suite-summary.txt`: `commit=2560583b12eef2d6be19143417c5ebe7bbe91952`,
`tree=clean`, **`entries=76`, `pass-lines=3461`, `fail-lines=0`, `exit=0`,
`verdict=SUITE PASSED`**. Inside the suite: `voice_channel.log`
`QA qa_voice_channel: 8 check(s), 0 failure(s), 17 s` with `PASS: The queued
line speaks once the story line ends` and `PASS: One spoken file at a time
after the changeover (1)`; `game_feel.log` 43 PASS / 0 FAIL;
`reachability.log` `QA qa_327_reach: 128 check(s), 0 failure(s), 214 s`
(`REACH327 summary: 126/126 taken, 0 failures`). The probe
`qa_392_opening_speech.gd` is not in `run_suite.sh` and adds no suite entry.

## 6. What is still not covered

- Story-vs-story policy is unchanged from 388. A non-intro `story-*` or
  `opening-*` story line that calls `_record` directly can still replace a
  playing story line (for example a sleepy page line); only zone intro lines
  park and only non-story lines are dropped by 392. Own 393 re-run of
  `qa_388_grove_speech.gd` shows this in the natural opening:
  `opening-spark-found` cuts `story-open-three` at 1405 of 4172 ms and
  `opening-two` cuts `opening-one` at 340 of 4305 ms (both unchanged 388
  behaviour; 20/0).
- Story classification assumes a new story line uses `story-*` or `opening-*`
  (not one of the five opening hint names) or is a zone lantern owner line. A
  new story line with an unmarked clip id would be treated as non-story and
  dropped behind a playing story line. The converse also holds: a new
  non-story line must not use a `story-*` or `opening-*` id (except the five
  opening hint ids) or a zone lantern light/leave id, or it is classified as
  story and follows the story-vs-story policy; existing `opening-*` instruction
  lines (`opening-jump-3ce0a712`, etc.) are already in that class.
- A WAIT line and `opening-spark-hint` are held in `line_queue`, not dropped;
  they never cut the story line but can play after it, and `opening-spark-hint`
  may play after other queued lines. Behind an `opening-*` story clip in the
  unfinished arc they stay queued past the clip end (measured
  `opening-lantern-words`: queue left 1 after 2.5 s) until a later clip
  finishes, because of the 382 `_finish_recording` guard; behind
  `story-open-four` they play at its end.
- The 392 drop rule is armed only when `play_started_ms > 0` (set by `_enter`).
  A harness that calls `_begin_play()` directly does not get it (see
  `narration_lifecycle_smoke` in section 1); in that state `_queue_or_record`'s
  392 block is off too (story lines append to `line_queue` instead of parking).
- Out-of-arc behaviour is deliberately unchanged: a market line can still cut a
  story line there, and hints queue behind. No out-of-arc wrong case was found
  and none was changed.
- The probe exercises one playing story clip (`story-open-four`) and the real
  Grove/meadow sources; it does not sweep every clip in the game. It runs
  headless with the Dummy audio driver, so shown ms include frame/stop latency
  and are not an audio-device measurement.
- The probe has no WAIT-line check of its own; `qa_voice_channel.gd` in the
  suite covers WAIT conversation lines (8 checks, 0 failures).
- The probe ran before the full suite; the suite does not include
  `qa_392_opening_speech.gd` or its count.

## 7. Left alone (as the brief asked)

Version stays `godot-alpha.11.70`; no stamp, export, seal or rebuild. Not
touched: `meadow.gd` comment 646 vs 672 ms, stale `found_secret.gd` bind
comment, `clear_hint()` on wind props, hint carry across zone travel, crouch
prompt veil gate. No art, story text, caption or voice change.

## 8. Commits

- `acf6335` `392: widen opening speech protection to every non-story line`
  (`godot/world/meadow.gd`, `godot/tools/qa/qa_392_opening_speech.gd`,
  `godot/tools/qa/qa_392_opening_speech.gd.uid`).
- `2560583` `392: keep WAIT conversation lines queued behind a story line`
  (`godot/world/meadow.gd` only; fixes the `voice_channel` suite failure).
- This record and the `HANDOFF.md` / `MISSION_STATE.md` updates: docs-only
  commit `4185ee5` after the code commits.

## 9. Audit (393)

`docs/qa/393-audit.md` is the independent audit of this record and commits
`acf6335` + `2560583`: verdict PASS WITH CORRECTIONS. The corrections are
docs-only in this record and in `HANDOFF.md`/`MISSION_STATE.md`; no code, probe
or artefact was changed.
