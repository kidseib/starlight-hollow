# 383 — independent audit of 382 (opening speech order fixes after audit 381)

Date: 17 December 2026
Branch: `godot-development`
Start HEAD = origin: `d56e018894560015ffbc202ae41881dcccf7357c` (tree clean).
Audited commits: `dec760dd39c87e30662fa755a972a63a010154bb` (code + probe) and
`d56e018894560015ffbc202ae41881dcccf7357c` (record), on top of
`6ca7f83c754f06eaf248c0821c2d6e92fc651fae` (audit 381).
Correction commit (docs only): `c993bf4` (`382: correct measured details in
the opening speech order record`).
Version `godot-alpha.11.68`. No version bump, export, seal, art or feature
change in this piece. Audit logs, probes and runs (all gitignored):
`godot/build/qa/383-audit/`.

## Verdict

**PASS WITH CORRECTIONS.** The four opening speech order fixes in
`godot/world/meadow.gd` are real, are the only runtime change, work in the four
measured cases on the old tree `6ca7f83` and on HEAD, and leave speech outside
the opening arc unchanged. The record had measurable wrong statements; they
are corrected in `c993bf4` (docs only), listed in §5. No fix piece was made.

One residual code risk is recorded in §2.5 and §2.6 and is not fixed here: a
deferred opening line lives in the single `queued_recording` slot, which any
later non-forced `_record` line clears, so a deferred line can be lost before
it plays; and the "protected" clips are protected only from the specific
opening cues 382 names, not from every line (the starling discovery and a
forced secret find still cut them). In normal play the residual loss needs a
second cue inside a 3.4–4.8 s window after the lantern or third sunbeam; it is
reachable in odd play. The owner should decide whether a small follow-up piece
is wanted.

## 1. Commits and scope

`git diff --stat 6ca7f83..d56e018` = 6 files, 616 insertions, 7 deletions:

| file | commit | change |
| --- | --- | --- |
| `godot/world/meadow.gd` | `dec760d` | 92+/6−, 8 hunks |
| `godot/tools/qa/qa_382_speech_order.gd` | `dec760d` | new probe, 305 lines, not in `run_suite.sh` |
| `godot/tools/qa/qa_382_speech_order.gd.uid` | `dec760d` | 1 line |
| `docs/qa/382-opening-speech-order.md` | `d56e018` | new record, 213 lines |
| `HANDOFF.md`, `MISSION_STATE.md` | `d56e018` | 382 entries (2+/3+/1−) |

The `meadow.gd` diff is the five claimed areas:

1. `opening.rescue_hint` connects to `_on_rescue_hint` instead of a lambda.
2. `_finish_recording` holds `line_queue` after an opening voice clip while
   `_opening_arc()` and not `progress.opening_ready()`.
3. Helpers `_voice_stream_id`, `_is_zone_lantern_clip`, `_is_opening_voice_clip`,
   `_is_protected_opening_clip`, `_defer_opening_line`, `_on_island_narrated`,
   `_on_rescue_hint`.
4. `_opening_found` and `_on_rescue_cleared` defer the forced reward when the
   playing clip is protected and the slot is free; `_opening_complete` defers
   `opening.guide_line()` when `opening-three` is playing (`queued_recording`,
   or `line_queue.push_front` if the slot is occupied); `island.narrated` now
   connects to `_on_island_narrated`.
5. `_drop_stale_opening_lines` also drops queued `story-open-*` lines.

No other runtime file changed. `godot/VERSION` and `godot/project.godot` both
read `godot-alpha.11.68`. Seal `godot/build/windows-11.68-final/BUILD.txt`
sha256 `cae39c1edc50a18871edd97c00d93b926e714635d889c41fa1afcd860a4b8615`
matches 381; file time 02:24 UTC. No story text, caption, baked voice, pickup,
portal, lantern, save-key, art, camera, ceiling or pin file changed. The probe
is not in `run_suite.sh`.

The old-tree worktree from 382 is still registered at
`C:/Users/error/AppData/Local/Temp/382/old`, detached at `6ca7f83`, with the
copied probes (contents match HEAD: `qa_382_speech_order.gd`,
`qa_381_speech.gd`, `qa_380_flow.gd` modulo CRLF) and modified `.import` files
from import. It is outside the project tree; the main tree stayed clean.

## 2. Review of the waiting and dropping rules

### 2.1 What the code does

- `_is_zone_lantern_clip` checks any `IslandRuntime.ZONE_LANTERNS` `light[0]`
  clip (7 zones); `_is_opening_voice_clip` = clip begins with `opening-`, or is
  `catalog.lines.whisk[0]` (`call-site-648cb2db`), or a zone lantern clip;
  `_is_protected_opening_clip` = zone lantern clip, whisk hint, or
  `opening-three*`.
- `_defer_opening_line(line)` writes the single `queued_recording` slot only
  when it is empty; otherwise it returns false and the caller speaks now.
- `_on_island_narrated` (all islands): inside `_opening_arc()`, drops lines
  whose clip is `honey-*` or empty, defers a zone lantern line while
  `voice.playing`, else `_record(line)`. Outside the arc it is `_record(line)`.
- `_on_rescue_hint`: inside the arc, while `voice.playing` and the current clip
  is an opening voice clip, defers the Leafwhisk line; else `_record`.
- `_opening_found` / `_on_rescue_cleared`: forced reward; deferred only when
  inside the arc, `voice.playing`, the current clip is protected and the slot
  is free; else `_record(SpeechPolicy.forced(line))` as in 380.
- `_opening_complete`: after `_drop_stale_opening_lines()`, if the current clip
  is protected and playing, guide goes to `queued_recording` or
  `line_queue.push_front`; else `_record(guide)`.
- `_finish_recording`: if `queued_recording` is non-empty it plays first;
  otherwise it returns without popping `line_queue` when inside the arc, not
  `opening_ready()`, and the just-ended clip is an opening voice clip.
- `_drop_stale_opening_lines` keeps non-opening lines and `opening-spark-found`;
  it now also drops `story-open-*`.

### 2.2 Normal route (verified)

On the 380 route the cold-open queue is `[story-open-four, story-open-five,
story-first-wick]`. The spark line (forced) cuts `story-open-three`; after it
the guard holds `line_queue`; the Leafwhisk hint, rescue line, one/two/three
sunbeams, Grove guide and lantern line all play in full or take the channel at
their beat; `story-open-four`/`five` never start and are dropped at
`_opening_complete`; `story-first-wick` is kept and plays after the guide once
`opening_ready()` is true; the zone lantern line waits behind `story-first-wick`
and plays in full; the leaving line follows. Own flow logs show this on both
trees (§3).

### 2.3 Dropped lines: `story-open-four`, `story-open-five`

`story-open-four` ("Light it and the path opens. That is all.", 9 words,
2.889 s clip) and `story-open-five` ("Take what the light leaves. You will
need it.", 9 words, 2.697 s clip) are only dropped when an opening line
finishes before they play, or at opening completion. A child who waits without
zapping the spark still hears them (the guard does not apply to the
non-opening `story-open-*` clips, so they drain normally). On the fast route
they are now never heard: in the before runs `story-open-four` was shown
0.14 s before the rescue line cut it, and `story-open-five` 2.31 s (382 pair) /
2.31 s (own pair) before "One sunbeam!" cut it; in the after runs both are
gone. The lost content is one instruction sentence ("Light it and the path
opens. That is all.") and one flavour line. The ask ("The way north is shut.
The first lantern is past the market."), the kept `story-first-wick` line,
the HUD objective and the marker still name the task. This is a real but
small content trade-off; it is disclosed in the 382 record and is acceptable
for a full `opening-three` and full reward lines, with the owner informed that
two authored lines are now silent on the fast route.

### 2.4 Can a line wait forever?

No permanent stall was found. The `_finish_recording` guard only holds
`line_queue`; it releases when `progress.opening_ready()` is true (three
sunbeams) or when a non-opening clip finishes (verified: after the third
sunbeam the guard is false and `story-first-wick` plays). The opening cannot
be left without the three sunbeams, so the hold ends in every playthrough.
Two notes:

- The hold is not limited to a "short gap": after a forced opening line (e.g.
  the spark), a child who wanders without triggering another opening voice cue
  hears no queued line at all, including `story-first-wick` ("The first lantern
  is dark. Its wick hides in the Grove storybook."), until an opening line
  ends or the opening completes. In the measured route it plays at 37.71 s
  (382 pair) / 36.40 s (own pair) after the guide.
- `_voice_stream_id()` reads the stream still assigned to `voice.stream`; a
  null-clip chirp does not assign a stream, so after a chirp it reports the
  previous voice clip. No chirp source exists in the arc on this content
  (`content.json` and `quests.json` have 0 empty clip ids and 0 `honey-` ids;
  Honey quips/chirps are dropped before `_speak`; `MOSSY_FACT` is guarded by
  `not _opening_arc()`). Not observed; recorded as a code note.

### 2.5 Can a line go missing? (residual risk, not fixed)

Yes, through the new deferral: a deferred line is stored in `queued_recording`,
and `_speak()` clears `queued_recording = []` on every non-forced line. Own
headless probe (`qa_383_edges.gd`) shows a lantern line deferred behind a
playing opening line (`queued_recording` holds 2 elements = one line) and
cleared before it plays (`before=2 after=0`) when a CUT line
(`moss-leave-meadow`) lands first. The deferred line is gone; the CUT line
plays. The same slot holds a deferred reward or the deferred Grove guide.

Reachable odd-play path: `_opening_complete` runs `_set_opening_visibility()`,
which turns hub objects and lesson focus on as soon as `opening_ready()` is
true, while `opening-three` still plays for 4.75 s and the guide is deferred in
`queued_recording`. A non-forced line during that window — the starling
discovery `_opening_starling` (automatic at 2.4 m, at (17, 2.2) about 17 m
from the Star Tree), a market/workshop/garden/sun-clock line, or a Honey
`say()` hint — cuts `opening-three` and clears the deferred guide line
("The Grove Arch is awake! Walk through when you are ready."), which is not
re-queued anywhere. In the old code the guide was recorded directly and heard;
so this is a narrow new loss path. Also, when the slot is already occupied,
`_defer_opening_line` returns false and the caller speaks at once, cutting the
protected clip (documented fallback, not a new loss).

### 2.6 Can a forced or protected line still be cut?

Yes. "Protected" means protected from the four 382 cues only. Own headless
probe shows:

- `_opening_starling()` (CUT `_record`) cuts a playing `moss-light-meadow`
  line: caption becomes "A little starling was hiding behind the Star Tree."
- `_discover("meadow-nest")` (existing 380 FORCE secret-find path) cuts it:
  caption becomes "A Snuggle Nest! ...".
- The 381 probe F raw forced `_record` still cuts it (21/0 rerun).
- Any other non-deferred CUT line (e.g. Honey `say()` quest/lesson line,
  market/garden/workshop/sun-clock `narrated`, raw `_record`) cuts it.

Outside the measured cues this is the pre-existing one-channel rule; no new
line can be cut by a line that 382 moved. Recorded so no reader takes
"protected" as "never cut".

### 2.7 Honey quips in the opening arc

`_on_island_narrated` drops every line with a `honey-*` clip or an empty clip
while `_opening_arc()` is true. A content/quest scan found no `honey-` clip
ids outside `honey_lines.json` and no empty clip ids in `content.json` or
`quests.json`, so only Honey's quip bank (ambient, queued clue, `quip()` and
`quip_later`) is affected. Her quest/lesson `say()` lines use catalog clips
(`retry`, `praise`, item hints) and still play. `quip()` still sets cooldown,
emits `spoke` and runs `perform(text, 3.2)` (face changes) while the channel
drops the line, so she silently changes face during the arc.

The arc runs from the Play click until `star-lantern-lit` (the Starlight
Lantern in Words), i.e. through Meadow, Grove and Words chapter 1, not only the
first minutes. Honey's ambient personality is therefore absent for that whole
stretch, while her help lines remain; quips return after `star-lantern-lit`
(own probe). `honey_personality_smoke` tests Honey directly on
`honey.spoke` and `quip_enabled`, not through `meadow._on_island_narrated`, so
it passes; the first attempt's `quip_enabled = false` would have failed its
direct forced quip check (the replaced first-attempt commit `ecbd079` differs
from `dec760d` by `meadow.gd` 6+/4−; its suite log shows 4 FAILs). No conflict
with the smoke test; the long silence is a product trade-off for the owner to
judge.

### 2.8 Outside the opening arc

Unchanged. `_on_island_narrated` calls `_record(line)`; a zone lantern line is
recorded at once (own probe: `moss-light-grove` caption with empty
`queued_recording`); Honey and empty lines record; the finish guard is
inactive. Verified.

## 3. Own probes and runs

All windowed probes run at 1280×720, `--audio-driver Dummy`,
`--qa-no-focus-pause`, `STARLIGHT_QA_GRABBER=0`, isolated settings root under
the run base, base Play click (with fallback; see below). Flow runs at
1920×1050 with fresh save and default settings. Logs under
`godot/build/qa/383-audit/`.

| run | tree | checks | failures | time | exit |
| --- | --- | ---: | ---: | ---: | ---: |
| own `qa_383_speech_order.gd` | HEAD (`c993bf4`) | 23 | 0 | 84 s | 0 |
| own `qa_383_speech_order.gd` | old `6ca7f83` | 23 | 6 | 70 s | 1 |
| 382 `qa_382_speech_order.gd` | HEAD | 20 | 0 | 62 s | 0 |
| 382 `qa_382_speech_order.gd` | old `6ca7f83` | 20 | 5 | 65 s | 1 |
| 381 `qa_381_speech.gd` | HEAD | 21 | 0 | 11 s | 0 |
| own headless `qa_383_edges.gd` | HEAD | 21 | 0 | not timed | 0 |
| `qa_380_flow.gd` | HEAD | 12 | 0 | 52 s | 0 |
| `qa_380_flow.gd` | old `6ca7f83` | 12 | 0 | 52 s | 0 |

- Own probe reproduces all four cases: old fails (c) (spark shown 3,508 ms,
  cut by hint), (d) (quip started, shown 405 ms, cut by Two sunbeams),
  (b) two checks (`opening-three` never visible), (a) (lantern shown 725 ms)
  and the extra arc-quip drop; new passes all 23 (c spark 5,587 ms full, hint
  4,171 ms; d quip started=false, 0 ms, caption stays on rescue; b
  `opening-three` 4,801 ms then guide; a lantern 3,461 ms full then
  `opening-three`, zap 1.02 s after lantern; arc quip dropped; quips return
  after `star-lantern-lit`).
- 382 probe reproduces its own result: old 20/5 (same five failures as its
  record), new 20/0 with the same timings (lantern 3,429 ms, spark 5,560 ms,
  hint 4,181 ms, opening-three 4,756 ms, d started=false). Note: the 382
  probe's guide `shown_ms=4834` in the after log is a teardown gap, not the
  guide length (clip 3.532 s); §5.
- 381 probe 21/0: forced takes the channel at once, keeps `line_queue` and
  `queued_recording`, guards quiet in the arc and speak after
  `star-lantern-lit`, `collect()` silent, raw forced still cuts the lantern
  line.
- Own headless edge probe (21/0, empty stderr) prints: guard holds
  `line_queue` 3→3 behind `opening-spark-found`, drains after `opening_ready`
  (2, caption "Light it and the path opens..."); defer holds lantern line
  (`queued_recording` one line) and plays it when the opening line ends; a
  later CUT clears the deferred line (2→0, caption "Go on. The Grove is
  listening."); starling and secret-find cut a playing lantern line; Leafwhisk
  hint defers behind `opening-spark-found` and records at once over
  `story-open-three`; Honey and empty-clip lines are dropped in the arc and
  Honey plays after `star-lantern-lit`; outside the arc the Grove lantern line
  records at once with empty queue.
- Play click: both 382 probe logs, the 381 probe log and all own probe logs
  print `QA: Play button signal fallback` once, so one of the two Play presses
  in each probe fell back to `button.pressed.emit()`. The flow logs (382
  before/after and own old/new) have no fallback line: the flow's Play click
  was real on both trees.

Own flow pair (seconds from Play; old `6ca7f83` → new HEAD):

| beat / caption | own old | own new |
| --- | ---: | ---: |
| control | 4.59 | 4.59 |
| First Spark caption | 7.56 | 7.58 |
| Leafwhisk hint | 11.28 | 13.13 |
| rescue ready (`ev=rescue`) | 15.56 | 15.43 |
| `story-open-four` | 15.42, cut after 0.14 s | absent |
| rescue line caption | 15.56 | 17.33 |
| `story-open-five` | 20.17, cut after 2.31 s | absent |
| One sunbeam | 22.48 | 22.35 |
| Honey quip | 25.32, cut after 0.41 s | absent |
| Two sunbeams | 25.73 | 25.60 |
| Three sunbeams (`opening-three`) | never heard | 27.87 |
| `opening_ready` beat | 28.31 | 28.16 |
| Grove Arch guide | 28.02 | 32.71 |
| `story-first-wick` intro | 31.64 | 36.40 |
| Meadow lantern lit | 37.57 | 37.39 |
| lantern owner line | 37.57 | 40.92 |
| leaving caption | 45.22 | 44.98 |
| first new zone (zone change) | 45.22 | 44.98 |
| `first_new_zone` beat | 45.50 | 45.27 |
| sortie / run time | 47.5 s / 52 s | 47.2 s / 52 s |

Same pattern as 382: reward lines stay at the beat (gameplay beats within
0.13–0.24 s of old on this pair), Leafwhisk waits behind spark (+1.85 s),
rescue caption +1.77 s, guide +4.69 s, intro +4.76 s, lantern owner +3.35 s,
`opening-three` now heard full, both cold-open story lines and the Honey quip
gone. Both runs 12 checks / 0 failures, exit 0, empty stderr, 14 stills each;
`title_to_play_ms` 1088 / 1097; no `Play button signal fallback`; all 12
checks pass. Dropped lines and shifts judged in §2.3.

## 4. Checks on a clean committed tree

Own headless checks on HEAD `c993bf4` (tree clean; logs in
`godot/build/qa/383-audit/checks/`):

- `tests/opening_smoke.gd`: `Opening smoke: 0 failure(s)`, 0 `^FAIL`, exit 0
  (stderr 249 B: 4 ObjectDB instances leaked + 2 resources still in use at
  exit teardown warning, same as 382's check log).
- `tests/narration_lifecycle_smoke.gd`: `Narration lifecycle smoke: 0
  failure(s)`, exit 0, empty stderr.
- `tests/honey_personality_smoke.gd`: `QA honey_personality: PASS`, exit 0,
  empty stderr.

Full clean-tree suite on committed `c993bf4` (the audit draft was kept
outside the tree in `godot/build/qa/383-audit/` while it ran, so the tree was
clean; output `godot/build/qa/383-audit/suite/`, console
`suite-console.log`):

- `suite-summary.txt`: suite run 2026-12-17 14:45:11 UTC,
  `commit=c993bf4ff80bebaa4a80bae8988d198ac91b49fc`, `tree=clean`,
  `entries=76`, `pass-lines=3461`, `fail-lines=0`, `exit=0`,
  `verdict=SUITE PASSED`; background command exit 0.
- Own recount of the 76 logs: 3,461 `^PASS` lines, 0 `^FAIL` lines, one
  `ERROR: FAIL` at `guard_fixture.log:55` (expected loud-crash fixture);
  console has 76 `ok` entries.
- `opening.log`: `Opening smoke: 0 failure(s)`; `narration_lifecycle.log`:
  `Narration lifecycle smoke: 0 failure(s)`; `honey_personality.log`:
  `QA honey_personality: PASS`; `game_feel.log`: 43 PASS / 0 FAIL;
  `reachability.log`: `REACH327_SUMMARY taken=126/126 failures=0`,
  `QA qa_327_reach: 128 check(s), 0 failure(s), 214 s`; `version_stamp.log`:
  9 PASS, `Version stamp smoke: 0 failure(s)`; `close_clean.log`: 0 `^ERROR`.

## 5. Corrections to `docs/qa/382-opening-speech-order.md`

Docs-only commit `c993bf4` (`382: correct measured details in the opening
speech order record`, 33+/19−):

1. Scope: the probe is 305 lines plus its 1-line `.uid` (306 insertions total),
   not "306 lines" for the probe.
2. §2 probe method: "cinematic skipped by probe input" → the base
   `_skip_cinematic()` helper calls `game.cinematic.finish()` directly.
3. §2 probe method: "real Play click" → both probe logs print
   `QA: Play button signal fallback` once, so one Play press fell back to
   `button.pressed.emit()`; not a pure real click in the probe. The flow runs
   still have no fallback.
4. §2 probe method: "fresh isolated save/settings root" → settings and
   scenario 1 are under the isolated root, but scenario 2 sets
   `user://qa-382-lantern-first-<usec>` and the base cleanup does not remove
   those files (they remain in user data).
5. §2 scenario detail: "(c) real spark zap" → `opening.spark_target.zap()`
   direct signal call; the hint and rescue are emitted directly too.
6. §2 scenario detail: "(d) real `honey.quip("meadow", true)` then the second
   sunbeam 0.39 s later" → the quip is the real Honey path, the second sunbeam
   is `opening.found.emit("meadow-sunbeam-trail", ...)`, not a zap; and "calls
   the real `lantern._pay()`" → `lantern._pay()` called directly (not a held
   zap), with the measured time from `_pay()` to the completed bud zap 1.04 s.
7. §2 table (b) after: "`opening-grove` ... is shown 4,180 ms" → wrong. The
   log's end event is `shown_ms=4834` and is the teardown gap when the probe
   frees the game for scenario 2 about 0.4 s after the guide starts; the clip
   is 3.532 s long. The cell now says this.
8. §3: "`story-open-five`, the latter itself cut in the old flow's earlier
   run" → in the recorded before run it is cut after 2.31 s by One sunbeam
   (started 21.01 s, clip 2.697 s). Corrected. The earlier same-pattern pair
   numbers (51/52 s) and the earlier "butterfly quip cut at 406 ms" are marked
   as having no retained logs.
9. §6 reproduce: added the one-time old-worktree import step (`--headless
   --path <old>/godot --import`), without which the old-tree step cannot load
   the probes.

No other number in the tables, probe counts or suite block was wrong. The
382 record's checks and suite recount were verified from its logs: 76 logs,
3,461 `^PASS`, 0 `^FAIL`, one `ERROR: FAIL` in `guard_fixture.log`, console 76
`ok` entries and `SUITE_EXIT=0`; `version_stamp` 9/0 at `godot-alpha.11.68`,
`game_feel` 43/0, `reachability` 128/0 with `REACH327_SUMMARY taken=126/126
failures=0`, 214 s; `close_clean.log` 0 `^ERROR`. The first-failed suite
summary (`13:30:53 UTC`, commit `ecbd079…`, tree=clean, fail-lines=4,
`SUITE FAILED: 1 script(s)`) and its `honey_personality` log with 4 `FAIL`
lines match the record; `ecbd079` exists as the replaced first-attempt commit
(parent `6ca7f83`), not in branch history, and differs from `dec760d` by
`meadow.gd` 6+/4−.

## 6. Proven, claimed, false, not proven

**Proven from git, files and own runs:**

- Scope: `6ca7f83..d56e018` = 6 files; `meadow.gd` is the only runtime change
  (92+/6−, the five areas in §1); probe not in `run_suite.sh`; version 11.68;
  seal hash unchanged; no story/caption/voice/save-key/art/camera change.
- Four fixes work: own probe old 23/6 (four cases + arc quip), new 23/0; 382
  probe old 20/5, new 20/0; 381 probe 21/0; headless edge probe 21/0; flow
  12/0 on both trees with the same shifts as the record.
- Outside the opening arc unchanged (own edge probe).
- Honey drop only hits Honey quip lines on this content; quips return after
  `star-lantern-lit`; `honey_personality_smoke` PASS.
- `opening_smoke` 0, `narration_lifecycle_smoke` 0 on clean HEAD.
- Clean-tree suite on `c993bf4` (see §4).

**Claimed by 382 and confirmed:** old/new probe numbers and timings, flow
numbers and table, 381 probe 21/0, clean-tree suite on `dec760d`
(76/3,461/0/exit 0/tree clean/SUITE PASSED), version/seal unchanged, only
`meadow.gd` + probe changed.

**False in the 382 record (corrected in `c993bf4`):** the probe's "real Play
click", "cinematic skipped by probe input", "real spark zap", "fresh isolated
save/settings root", "calls the real `lantern._pay()`" (method wording); the
`opening-grove` "shown 4,180 ms"; the `story-open-five` "earlier run" note; the
probe line count wording. Unverifiable claims are marked in the record
(earlier pair logs, earlier butterfly quip log); the opening-smoke 1-failure
intermediate state has no retained log either (only the final 0-failure log).

**Not proven:** no child or human playtest; Dummy audio (no listening or
loudness); injected input, not a child's hand; the flow is the fast ~47 s
route, not five minutes of wandering; packed EXE not re-run (no version bump);
host timing varies (382's pair ran faster than own pair; absolute caption
times move, the pattern holds).

## 7. Commits

- start HEAD = origin: `d56e018894560015ffbc202ae41881dcccf7357c`
- `c993bf4` — `382: correct measured details in the opening speech order record`
  (docs only: `docs/qa/382-opening-speech-order.md`)
- audit record commit (docs only: this file, `HANDOFF.md`, `MISSION_STATE.md`)
  on top of `c993bf4`; the clean-tree suite ran on `c993bf4` before the audit
  record commit, with this draft held outside the tree.
