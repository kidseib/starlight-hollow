# 389 — independent audit of piece 388 (Grove arrival speech pile-up fix)

Date: 17 December 2026
Branch: `godot-development`
Start HEAD = origin: `3b9b6c5cbf592e1fff92f6e6498d8d10edfbcc53` (tree clean),
version `godot-alpha.11.69`.
Audited: `docs/qa/388-grove-arrival-speech.md`, commits `6926e7a` (code +
probe) and `3b9b6c5` (record), the probe `qa_388_grove_speech.gd`, the 388
logs/stills, and the 388 entries in `HANDOFF.md` and `MISSION_STATE.md`.

Own logs, tools and runs (gitignored): `godot/build/qa/389-audit/` —
`grove-old/`, `grove-new/`, `probe388-new/`, `probe380/`, `probe382/`,
`probe383/`, `probe386/`, `check-*.log`, `regress.log`, `suite/`
(`suite-summary.txt`, 76 logs), `suite-console.log`, `tools/`, `logs/`
(`old-import.log`), and the `grove-old` worktree in the system temp folder
(`.../Temp/389/old`, removed after the runs). No runtime, probe, version, art,
story, caption, voice, export or seal file was changed by this audit; the only
repository changes are docs.

## Verdicts

| Area | Verdict | Summary |
| --- | --- | --- |
| 1. Scope | **PASS** | `a3c44d5..3b9b6c5` is 6 files, 787+/7−. `6926e7a` touches only `godot/world/meadow.gd` (101+/6−, 107 changed lines, six hunks), the new probe `qa_388_grove_speech.gd` (431 lines) and its 1-line `.uid`; `3b9b6c5` is docs only (`docs/qa/388-grove-arrival-speech.md`, `HANDOFF.md`, `MISSION_STATE.md`). The probe is not in `run_suite.sh`; version stays `godot-alpha.11.69`; no art, ceiling, style pin, story text, caption or voice change. |
| 2. Diff safety | **PASS WITH NOTES** | The fix does what the probe measures: the leaving line is recorded inside `_load_island` right after `_cancel_narration`, and in the opening arc the six classified cue patterns (`hour-hint`, `opening-lantern-wick-near`, `opening-lantern-grove`, `event-*`, `secret-*`, `honey-*`) no longer cut a playing story-class clip; the zone story intro parks in the one `queued_recording` slot behind a story line; a story line meeting a cue takes the channel. The 382 protections and 380/383/386 timings hold. Notes: the rule applies only inside `_opening_arc()`; other non-story lines that call `_record` (hour-change `hour-*`, Leafwhisk hint `call-site-*`, lesson/market/workshop/garden/sun-clock/quest lines) are not in the cue list and can still cut a playing story line in the arc; a zone-lantern owner line falls through to `_record` when the pending slot is full; only the parked-story slot is capped (`line_queue` still exists); moving `_record(leave)` changes which island receives `note_line(leave)`. No code defect found in the measured path. |
| 3. Own checks | **PASS** | Flow probe: old `a3c44d5` worktree **20 checks / 7 failures / 62 s / exit 1**; HEAD `3b9b6c5` **20 / 0 / 55 s / exit 0** (twice). Regressions on committed HEAD, all exit 0: `qa_380_flow.gd` 12/0 (52 s), `qa_382_speech_order.gd` 20/0 (58 s), 383 speech probe 23/0 (82 s), `qa_386_flow.gd` 25/0 (108 s); headless `opening_smoke` 48/0, `narration_lifecycle_smoke` 15/0, `honey_personality` PASS, `island_hours_smoke` 288/0, `adventure_smoke` 140/0, `narration_smoke` 6/0, `opening_quiet_smoke` 6/0. Own clean-tree suite on `3b9b6c5`: 19:34:24–19:55:44 UTC, **tree=clean, 76 entries, 3,461 PASS, 0 FAIL, exit 0, SUITE PASSED**, per-log counts identical to 388's suite (0 diffs), `game_feel` 43/0, `version_stamp` 9/0, `reachability` 128/0 (214 s). |
| 4. Record and checkpoints | **PASS WITH CORRECTIONS** | The measured before/after tables, the probe totals and most regression numbers match the logs and own re-runs. Corrections (docs only, §4): the design call is broader than the code (out-of-arc scope, unclassified non-story lines, one parked-story slot only); "leave line, guardian line and take line all went through the one pending slot" is false for the retained after run (only the take line was parked; guardian started as the leave line ended); "on a later visit the line can still play" needs a new session; mixed metrics/baselines in §6 (45.53 s is 384's gate run, 47.44 is 387's `ev=wick`, 39.76 is 387's `ev=zone`); flow/stills/regress ran before the 18:44:15 UTC commit and the retained after log is the last of three runs; still-03 timing 9.9 s; intermediate `island_hours` failure not kept; record commit hash; audit 389 note. HANDOFF/MISSION 388 entries aligned. |

**The 388 fix is sound for the measured pile-up: the guardian story line plays
whole at the Grove, the leaving line plays whole, the wick-take line starts
0.7–0.8 s after the pickup, hints chatter lines that collide with the story are
dropped, and no regression fails. The record's rule is stated wider than the
code enforces; the corrections are docs-only and no game code was changed.**

## 1. Scope (commands and findings)

- Start: `git status --porcelain` empty; `HEAD` = `origin/godot-development` =
  `3b9b6c5cbf592e1fff92f6e6498d8d10edfbcc53`; `git log --oneline -4`:
  `3b9b6c5 388: record the Grove arrival speech fix`,
  `6926e7a 388: let Grove story lines finish before hints and wick lines`,
  `a3c44d5 387: add the independent audit of the 386 ten-minute flow pass and
  correct its record`.
- `git diff --stat a3c44d5..3b9b6c5`: 6 files, 787+/7− (`HANDOFF.md` 2+,
  `MISSION_STATE.md` 3+1−, `docs/qa/388-grove-arrival-speech.md` 249+,
  `godot/tools/qa/qa_388_grove_speech.gd` 431+, `qa_388_grove_speech.gd.uid`
  1+, `godot/world/meadow.gd` 101+/6−).
- `git show --numstat 6926e7a`: `431 0 godot/tools/qa/qa_388_grove_speech.gd`,
  `1 0 godot/tools/qa/qa_388_grove_speech.gd.uid`,
  `101 6 godot/world/meadow.gd`; six `@@` hunks in `meadow.gd` (`_record`,
  new helpers 1419–1477, `_on_island_narrated`, `_load_island`, `_travel`,
  `_queue_or_record`).
- `git show --stat 3b9b6c5` / `git diff --stat 6926e7a..3b9b6c5`: the same
  three docs files, 254+/1− — docs only, so the `godot/` tree of `3b9b6c5`
  equals `6926e7a`.
- `godot/VERSION` = `godot-alpha.11.69`; `godot/project.godot` line 6 =
  `config/version="godot-alpha.11.69"`; neither is in the diff.
- Probe: `qa_388_grove_speech.gd` 431 lines, `.uid` one line
  (`uid://ba14kwhtiltas`); `grep -n '38[0-9]' godot/tools/qa/run_suite.sh` has
  0 matches.
- No other file changed: no `tools/blender`, `assets/`, story/caption/voice
  catalog, credits, licences, ceilings, style pins, export preset, suite list
  or CI file is in the diff.
- Commit times (UTC): `6926e7a` 18:44:15 (10:44:15 −0800), `3b9b6c5`
  19:07:01 (11:07:01 −0800). 388's flow probe ran on the editing tree before
  the code commit: `grove-before` log mtime 18:18:53 UTC, retained
  `grove-after` log mtime 18:43:34 UTC (41 s before the commit);
  `regress.log` 18:29–18:42 UTC; the suite ran 19:05:48 UTC on committed
  `6926e7a` (before the record commit). `grove-after/launch.txt` has three
  lines (`exit=1`, `exit=0`, `exit=0`): the retained log and stills are the
  last `exit=0` run; earlier after logs/stills are overwritten.

## 2. Diff safety (code read)

### 2.1 Travel order (`_travel` 2844, `_load_island` 2055)

- `_travel` now reads `leave := _leaving_line(previous)` before
  `_load_island(id, previous, leave)`. `_load_island` calls
  `_cancel_narration("travel to " + id)` (stops the voice, clears
  `queued_recording` and `line_queue`) and then `_record(leave)`, before the
  old island is retired and the new one is built. `_travel` still returns
  right after `_refresh_status()` when `leave` is non-empty, so `_story_intro()`
  and `_guide()` are skipped exactly as before.
- Result on the Grove arrival: `moss-leave-meadow` is on the channel before
  `island` changes; `star_lantern.refresh_island(island)` later emits
  `opening-lantern-grove` through `_queue_or_record`, which now sees a playing
  story line and drops the cue (`cue_cuts_story`). The old order emitted
  `opening-lantern-grove` into the idle channel inside `_load_island` and cut
  it in the same frame with `_record(leave)`.
- Words arrival (code read): `opening-lantern-words` is an `opening-*` story
  clip; while `moss-leave-grove` plays it parks in `queued_recording` and
  plays after the leave line. Not flow-measured in 388 or here.
- Boot / load: the other `_load_island` caller is `_ready` at `_load_island(progress.zone)`
  with the default `leave = []`; it behaves as before. There is no reset path
  that calls `_travel` or `_load_island` with a stale leave line.
- Side effect of the move: `_record(leave)` calls `island.note_line(leave)`
  on the **leaving** island instead of the arriving one (and NarrationLog
  files the leave line under the old zone id). `note_line` only affects the
  oddities two-hander hold: if that zone's argument is in its last-line hold,
  `duet_hold` is cleared, so `wick-honey` is not saved and the argument replays
  next session instead of being marked heard. That zone is outside the opening
  arc; reasoned from code, not measured.

### 2.2 Helpers and the rule actually enforced

- `_is_cue_clip` (1428): `hour-hint`, `opening-lantern-wick-near`,
  `opening-lantern-grove`, `event-*`, `secret-*`, `honey-*`.
- `_is_story_clip` (1443): not empty, not a cue, not `opening-spark-hint`;
  true for any zone lantern light clip (`_is_zone_lantern_clip`) or leave clip
  (`ZONE_LANTERNS[*].leave[0]`), and for `story-*` or `opening-*`.
- `_is_zone_intro_clip` (1457): the island's `definition.story.intro[0]`; for
  the Grove this is `story-grove-arrive` (confirmed in `content.json`).
- `_park_story_line` (1467): replaces `queued_recording`, logs a dropped older
  pending line with `SPEECH388 drop ... why=story_waits`, prints
  `SPEECH388 park clip=... playing=...`.
- `_note_speech_drop` (1476): prints `SPEECH388 drop clip=... playing=...
  why=...`.

### 2.3 `_record` (1312)

- Guard added before the policy branch: if `_opening_arc()` and
  `voice.playing` and the new clip is a cue and the playing stream id
  (`_voice_stream_id()`) is a story clip, the line is dropped and logged.
  This fires before CUT/WAIT/FORCE, so a `secret-*` line (`_discover` sends it
  with `SpeechPolicy.forced`) is also dropped rather than cutting the story.
- `_record` still handles the line that wins the channel through `_speak`:
  a non-force `_speak` clears `queued_recording` (no SPEECH388 log), and
  WAIT-policy lines append to `line_queue` when the voice plays.
- The guard is the fixed cue list, not "any non-story line". Lines outside the
  list (below) keep the old policy.

### 2.4 `_queue_or_record` (3931) and `_on_island_narrated` (1480)

- `_queue_or_record`, opening arc and voice playing:
  - cue + playing story clip -> dropped and logged (`cue_cuts_story`);
  - story clip + playing story clip or protected opening clip -> parked in
    `queued_recording` (older pending replaced and logged);
  - story clip + any other playing line -> `_record(line)` takes the channel
    at once (cuts a cue);
  - any other combination (cue + playing cue, `opening-spark-hint`,
    `meadow-return-ask/hint`) -> `line_queue.append(line)`.
- Outside `_opening_arc()`, `_queue_or_record` is unchanged (append when the
  voice plays, `_record` otherwise).
- `_on_island_narrated`, opening arc: `honey-*` or empty clip returns (382,
  unchanged); zone lantern clip while playing calls `_defer_opening_line`
  (382, unchanged) and if the slot is full falls through to `_record(line)`
  (CUT, can cut the playing line); zone intro clip while playing a story clip
  parks with `_park_story_line`; everything else goes to `_record(line)`.
- Consequence: a `story-*` line calling `_record` directly can still cut a
  playing story line (the record states this policy is kept; `story-page-mossy`
  is one such line). Story lines still win over every classified cue.

### 2.5 What the rules do not cover (found by this audit; reported, not fixed)

- **Scope is the opening arc only.** `_opening_arc()` is true only in
  Meadow/Grove/Words before `star-lantern-lit` and with
  `opening-lantern-ask` saved. In Falls, Peaks, Cove, Hollow or after the sky
  lantern is lit, `_record`, `_on_island_narrated` and `_queue_or_record` use
  the old policies: a cue, lesson or hint can cut a story line again (for
  example a later zone's `story-*` intro while an hour/hint/event line plays).
- **Only the six cue patterns are blocked.** These non-story lines are not in
  `_is_cue_clip` and can still cut a playing story line inside the arc:
  - hourglass time-change lines `hour-dawn`, `hour-green-noon`, ... (emitted
    by `island.hour.changed` -> `narrated` -> `_on_island_narrated` ->
    `_record`; CUT). The hourglass is beside the Grove path and is zappable
    while `story-grove-arrive` plays; the line is not the `hour-hint` clip.
  - The Leafwhisk hint `call-site-648cb2db` via `_on_rescue_hint`
    (`_record`, CUT). It defers only behind `_is_opening_voice_clip` lines
    (`opening-*`, the whisk hint itself, zone lantern owner lines), so it can
    cut `story-open-one/two/three` if the child reaches a tangle before freeing
    the First Spark (the tangle is ~17 m from spawn at `(0, 0, 30)`; the line
    is reachable from control at 4.59 s before `story-open-three` ends at
    ~8.7 s). It is unchanged from 382 for this path; 388 did not block it.
  - Lesson lines, quest lines, market/workshop/garden/sun-clock lines (they
    connect `narrated` to `_record` or call `_record` directly; none is in the
    cue list; CUT/FORCE/WAIT).
- **"One pending line" caps only `queued_recording`.** That slot is single,
  but `line_queue` still exists and can stack lines: cue meeting a cue in the
  arc (`_queue_or_record` falls through to append), `opening-spark-hint`, the
  Meadow return-lantern ask/hint, WAIT-policy lines, and anything outside the
  arc. The probe checks queue depth only at the Grove, where it stayed at 1
  in both runs.
- **Zone-lantern owner line when the slot is full.** In
  `_on_island_narrated`, if the voice plays and `queued_recording` is already
  occupied, `_defer_opening_line` returns false and the code reaches
  `_record(line)` (CUT), which cuts the playing line (a cue or a story line).
  Not seen in the runs.
- **Dropped lines are absent for that save/session.** `secret-arch-6b3d7e21`
  is a discovery line; the discovery is saved (`progress.discoveries`) and the
  line is not replayed later. `hour-hint` has a 24 s cooldown; the `event-*`
  whisper pool is per visit; `opening-lantern-grove` is once per
  `StarlightLanternQuest` node (one session, `spoke_grove_arrival` is not
  persisted), so in the same session a later Grove visit does not emit it
  again; a later visit in a new session emits it again when the save is still
  before the lit lantern and it plays only if the channel is free. None of
  these lines gates progress; the wick take line (`opening-lantern-wick-take`)
  is parked, not dropped, and the zone lantern light/leave lines are story
  class.

### 2.6 380/382/383/386 protection check

- 382: `qa_382_speech_order.gd` 20/0 on committed HEAD (own run, 58 s, exit
  0), including First Spark not cut by the whisk hint, no Honey quip cut, the
  zone lantern owner line surviving a sunbeam zap within 2.5 s, `opening-three`
  surviving to the guide line, and a quiet cold-open queue.
- 383 probe: 23/0, 82 s, exit 0 (includes Honey quip dropped in the arc and
  reaching the channel again after `star-lantern-lit`).
- 380: 12/0, 52 s, exit 0 (own run; opening_ready 28.06 s, first_new_zone
  45.31 s against 388's 27.95 / 45.10).
- 386: 25/0, 108 s, exit 0 (own run; `grove_arrive` 40.35 s,
  `ev=wick` 47.80 s, `route=wick_taken` 47.90 s, `grove_lantern_lit` 57.76 s,
  `dead_max_s` 6.17, puff hint 1,568 ms).
- Headless smokes: opening 48/0, narration_lifecycle 15/0, honey_personality
  PASS, island_hours 288/0, adventure 140/0, narration 6/0, opening_quiet
  6/0, all exit 0.

## 3. Own runs

All runs on this machine, editor project, Dummy audio, injected keyboard/mouse
only; flow probes 1920×1050, `STARLIGHT_QA_GRABBER=0`, real title card and
Play click, fresh isolated save root per probe run (`qa_base` builds a unique
`user://qa-<unix>-<ticks>` base and the probe configures its `root` under it).

### 3.1 Grove speech probe, before and after

- Old: detached worktree at `a3c44d5` (`.../Temp/389/old`), final probe
  (`qa_388_grove_speech.gd` + `.uid`) copied in unchanged, `--import` headless
  exit 0 (`logs/old-import.log`). `tools/run_probe389.ps1 -Tag grove-old`
  -> **20 checks / 7 failures / 62 s / exit 1**; stderr 2,671 B = the seven
  `ERROR: FAIL` lines (checks 1–5, 7, 8). `MEASURE388`:
  `arrival_s=34.98 wick_take_s=42.58 opening_lantern_grove_started=false
  story_grove_arrive_start_s=37.12 shown_ms=558 len_ms=6169
  hour_hint_started=true shown_ms=477 wick_near_started=true start_s=46.20
  shown_ms=4561 wick_take_start_s=50.76 delay_s=8.18 shown_ms=7109 len_ms=5767
  queue_max=2 queue_max_at_s=42.58 cut_cues=hour-hint(477/4911)`.
- New: HEAD `3b9b6c5` (clean tree), same script -> **20 checks / 0 failures /
  55 s / exit 0**; stderr 0 B. `MEASURE388`: `arrival_s=35.04 wick_take_s=42.70
  opening_lantern_grove_started=false shown_ms=-1 whole=false
  superseded=true story_grove_arrive_start_s=37.23 shown_ms=6235 len_ms=6169
  hour_hint_started=false wick_near_started=false start_s=-1.00
  wick_take_start_s=43.47 delay_s=0.77 shown_ms=7117 len_ms=5767 queue_max=1
  queue_max_at_s=42.70 cut_cues=`. Second own run (`probe388-new`): 20/0 /
  55 s / exit 0, `arrival_s=35.12`, story shown 6,241 ms, delay 0.73 s,
  queue_max 1.
- Own after log events: drops
  `opening-lantern-grove playing=moss-leave-meadow`,
  `hour-hint`, `secret-arch-6b3d7e21`, `opening-lantern-wick-near`,
  `event-whisper-2` all `playing=story-grove-arrive why=cue_cuts_story`;
  one park `opening-lantern-wick-take playing=story-grove-arrive`; queue depth
  0 at arrival, 1 at 42.70 s (pending), 0 at 43.47 s; `moss-leave-meadow`
  shown 2,219 ms of 2,279; `story-grove-arrive` 6,235 of 6,169;
  `opening-lantern-wick-take` 7,117 of 5,767 (the caption stays up after the
  clip ends, as in 388); no cue cut; stills written (3).
- Own old log events match 388's retained old log in shape: `moss-leave-meadow`
  34.98, `story-grove-arrive` 37.12 cut at 37.62 (shown 558) by
  `secret-arch-6b3d7e21`, `hour-hint` 41.62 shown 477 cut by
  `event-whisper-2`, wick taken 42.58, queue depth 2 at 42.58, wick-near
  starts 46.20 shown 4,561, wick-take starts 50.76 shown 7,109.
- 386's numbers reproduce within host pace: 388's old/new run values are
  34.85/36.92/568/8.08/queue 2 and 35.02/37.24/6,205/0.71/queue 1; own are
  34.98/37.12/558/8.18/queue 2 and 35.04/37.23/6,235/0.77/queue 1.

### 3.2 Regression runs on committed HEAD `3b9b6c5`

`godot/build/qa/389-audit/regress.log`, 19:20:19–19:34:15 UTC, every command
exit 0:

| run | result | time | notes |
| --- | --- | ---: | --- |
| `qa_380_flow.gd` | 12 checks, 0 failures | 52 s (55 s wall) | stderr 0 B; opening_ready 28.06 s, first_new_zone 45.31 s |
| `qa_382_speech_order.gd` (qa.ps1) | 20 checks, 0 failures | 58 s | exit 0 |
| 383 speech probe (`build/qa/383-audit/tools/qa_383_speech_order.gd`) | 23 checks, 0 failures | 82 s | exit 0 |
| `qa_386_flow.gd` | 25 checks, 0 failures | 108 s (112 s wall) | stderr 0 B; numbers in §2.6 |
| `qa_388_grove_speech.gd` | 20 checks, 0 failures | 55 s (58 s wall) | stderr 0 B |
| headless `opening_smoke` | 48/0 | — | exit 0 |
| headless `narration_lifecycle_smoke` | 15/0 | — | exit 0 |
| headless `honey_personality_smoke` | `QA honey_personality: PASS` | — | exit 0 |
| headless `island_hours_smoke` | 288/0 | — | exit 0 |
| headless `adventure_smoke` | 140/0 | — | exit 0 |
| headless `narration_smoke` | 6/0 | — | exit 0 |
| headless `opening_quiet_smoke` | 6/0 | — | exit 0 |

### 3.3 Own clean-tree full suite on committed `3b9b6c5`

`powershell.exe -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/389-audit/suite`, started 19:34:24
UTC, summary 19:55:44 UTC; no tracked file was edited while it ran (audit draft
stayed in gitignored output; `git status --porcelain` empty at start and end):

```
suite run 2026-12-17 19:55:44 UTC
commit=3b9b6c5cbf592e1fff92f6e6498d8d10edfbcc53
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Runner exit 0; own recount 76 logs, 3,461 `^PASS`, 0 `^FAIL`; console 76 `ok`
lines, 0 runner failures. Per-log PASS/FAIL counts are **identical to every log
in 388's `suite/`** (0 diffs). Key logs: `game_feel.log` 43/0;
`version_stamp.log` 9/0 at `godot-alpha.11.69`; `reachability.log` 128/0,
`REACH327_SUMMARY taken=126/126 failures=0`, 214 s. `qa_388_grove_speech.gd`
is not in `run_suite.sh` and adds no entry.

## 4. Record verification and corrections

Matching the retained 388 logs and own runs (details in §1–§3): scope, probe
lines, `.uid`, not in suite, version; old/new probe totals, the seven old
failures and 20 old/new passes; old table times 34.85/36.92/37.49/41.47/41.94/
42.32/45.85/50.40, shown 568/3984/467/3915/4552/7062, queue depth 1 at 37.46,
2 at 42.32, delay 8.08, hour-hint cut 467/4911; after table times 35.02/37.24/
42.73/43.44, shown 2,213/6,205/7,175, delay 0.71, queue max 1, the five drop
lines and one park line; the design and helper descriptions apart from the
points below; §4 check table; §5 still descriptions (all six JPGs read; after
01 = "Go on. The Grove is listening.", before 02 = paper-star secret line,
after 02 = two-line guardian line, both 03 = wick-take line; `view-*.jpg`
written 11:07:00 local, 1 s before the record commit, from the final PNGs);
§6 smoke/probe totals; §7 suite summary and key logs.

Corrections made in this audit (docs only; no code, probe or artefact touched):

1. **Rule stated wider than the code** (intro/§2, new "What the rules do not
   cover", §8). "Never cut by a hint, quip, chatter line or other non-story
   cue" and "one pending line at most" hold only inside `_opening_arc()`, only
   for the six cue patterns, and only for the single parked-story slot
   `queued_recording`; `line_queue` still exists. Hour-change lines
   (`hour-*`), the Leafwhisk hint `call-site-648cb2db`, lesson/quest/market/
   workshop/garden/sun-clock lines and a zone-lantern owner line when the slot
   is occupied can still cut a playing story line inside the arc; outside the
   arc all 388 rules are off. Also `_note_speech_drop` does not log a pending
   slot cleared by a non-force `_speak` or `_cancel_narration`.
2. **"leave line, guardian line and take line all went through the one
   pending slot"** (§3) is false for the retained after log: the only `park`
   line is `opening-lantern-wick-take`; `moss-leave-meadow` is started directly
   by `_load_island`, and `story-grove-arrive` starts at 37.24 s as the leave
   line ends with no `park` line. The zone-intro park rule in §2 item 4 was
   therefore not exercised by the measured after run (code read only). §3 now
   says this.
3. **Guardian trigger time** (§8): 2.07 s after arrival is the before run
   (36.92 − 34.85); the retained after run fired it 2.22 s after arrival
   (37.24 − 35.02; own 2.19 s), as the leave line ended, so it played
   directly. §8 now states both and keeps the later-trigger cases as code
   reads.
4. **"On a later visit where the channel is free, the line can still play"**
   (§3): `spoke_grove_arrival` is once per `StarlightLanternQuest` node (one
   session) and is not saved, so a same-session revisit does not emit
   `opening-lantern-grove` again; only a new session (reload) with the save
   still before the lit lantern emits it again, and it plays if the channel
   is free (code read). §3 now says this.
5. **§6 mixed metrics and mislabelled baseline.** `45.53 s` is 384's gate run
   at `945a186` (`docs/qa/384-cut-11.69.md`), not 387's run (387's probe380
   log: first_new_zone 45.00 s, opening_ready 28.02 s); `wick 47.68` is
   `route=wick_taken` while `47.44` is 387's `ev=wick` (388 `ev=wick` is
   47.56 s; 387 `route=wick_taken` is 47.54 s); `39.76` is 387's `ev=zone`
   caption time while `40.11` is `beat=grove_arrive` (387 beat: 40.03 s). The table now compares like with like and adds the own re-run
   values (40.35, 47.80/47.90, 57.76, dead_max 6.17, puff hint 1,568 ms).
6. **Run provenance** (§4, §6, §8, intro of §6): the two flow logs and stills
   and `regress.log` were made on the editing tree before the `6926e7a`
   commit (18:44:15 UTC); the retained `grove-after/grove.log` (18:43:34 UTC)
   is the last of three entries in `grove-after/launch.txt` (`exit=1`,
   `exit=0`, `exit=0`) — the earlier after logs/stills are not kept; the suite
   ran after the commit on clean `6926e7a` (19:05:48 UTC). Own re-runs on
   committed `3b9b6c5` are recorded (§3).
7. **Still-03 timing** (§5): the before still is at 52.24 s = 9.9 s after the
   §1 pickup time 42.32 s (9.8 s after the `route=wick_taken` stamp 42.44 s);
   "6.96 s later on the old tree" now says "later than on the new tree"
   (50.40 vs 43.44 s).
8. **Intermediate `island_hours_smoke` failure** (§6): the final run is 288/0
   (retained log, own re-run and suite); the earlier intermediate-version
   failure is not kept and cannot be verified — the row now says so.
9. **Probe metric** (§4): "heard whole" is measured by caption duration with
   a 180 ms tolerance; a voice cut that left the caption unchanged would not
   be caught by it.
10. **Hashes and audit note** (§10, §11): record commit hash `3b9b6c5` added;
    §11 points to this audit.

Unverifiable from the retained files (limits, not errors): the earlier after
flow run (`exit=1` in `launch.txt`), the earlier intermediate version and its
2 `island_hours_smoke` failures; the Words arrival and the out-of-arc /
unclassified-line cut paths (code read, not measured); the internal claim
that the old `travel` cut `opening-lantern-grove` in the same frame (old code
read supports it; the before watcher shows `started=false`).

## 5. Residual risks and notes (not fixed)

- Hourglass time-change lines (`hour-dawn`, ...), Leafwhisk hint
  (`call-site-648cb2db`), lesson/quest/market/workshop/garden/sun-clock lines
  and a zone-lantern owner line with a full pending slot can still cut a
  playing story line inside the arc.
- Outside the opening arc (later zones, post-lit play) the 388 protections do
  not apply.
- `_park_story_line` can replace any pending line in `queued_recording`
  (including a 382-deferred whisk hint, owner line or guide) and logs it as a
  drop; `_speak` (non-force) and `_cancel_narration` clear a pending line
  without a SPEECH388 log.
- Dropped optional lines stay lost for that save/session (secret discovery
  line, hourglass hint, Grove look-ahead hint); none is needed to play on.
- Moving `_record(leave)` inside `_load_island` changes `note_line(leave)` to
  the leaving island (oddities duet hold effect; stated in §2.1, not measured).
- The probe checks queue depth only at the Grove and “heard whole” by caption
  duration with 180 ms tolerance.
- The earlier after run (exit 1) was not kept; host pace shifts beats by
  0.1–0.5 s between runs (compare like with like).
- `meadow.gd` still carries the 646 vs 672 ms comment from 386 and
  `found_secret.gd` the stale bind comment; `clear_hint()` on any wind prop,
  hint carry across travel and the crouch veil gate remain as recorded in 387.

## 6. Proven and not proven

**Proven from git, files and own runs:**

- Scope: `a3c44d5..3b9b6c5` = 6 files, 787+/7−; runtime change is
  `godot/world/meadow.gd` only through `6926e7a` (101+/6−, 107 changed lines,
  six hunks); new probe 431 lines + `.uid` not in the suite; version unchanged;
  `3b9b6c5` docs only; `godot/` tree of `3b9b6c5` equals `6926e7a`.
- Old/new probe result on `a3c44d5` (own worktree) and on HEAD: 20/7/62 s/exit 1
  vs 20/0/55 s/exit 0; own after run reproduces the measured order: leave whole
  (2,219/2,279 ms), guardian story whole (6,235/6,169 ms), five drops, one park
  (`opening-lantern-wick-take`), take starts 0.77 s (second run 0.73 s) after
  pickup, queue max 1, no cue cut.
- Code read: travel order, cue/story classification, `_record` guard,
  `_on_island_narrated` Honey/zone-lantern/zone-intro rules, `_queue_or_record`
  rules; and the gaps listed in §2.5.
- Regressions on committed HEAD all exit 0: 380 12/0, 382 20/0, 383 23/0, 386
  25/0, the seven headless smokes (48/15/PASS/288/140/6/6); own clean-tree suite
  on `3b9b6c5` 76 entries / 3,461 PASS / 0 FAIL / exit 0 / tree=clean,
  per-log counts identical to 388's suite.
- 388's retained logs, stills and suite summary agree with the record after
  the listed corrections.

**Not proven:**

- No child or human playtest, no voice listened to (Dummy audio), no gamepad,
  touch or ROG Ally hardware.
- Input was injected keyboard/mouse on the editor project, not in a packed EXE
  (388 made no export or seal; none was made here).
- The probe is the fastest natural route (glide step skipped, so absolute
  times sit earlier than 380/386), not a wandering or slow child; the Grove
  arrival only.
- Words arrival and the later zones are not flow-measured; the unclassified
  line cut paths and the duet note_line side effect are code reads, not
  measured; the guardian trigger while the leave line still plays (park) was
  not exercised by the retained after run.
- The earlier after run (`exit=1`), earlier probe versions and the intermediate
  `island_hours_smoke` failure are not kept.
- No new performance numbers, export, seal or CI.

**Fit:** 388's fix is correct, small and safe to keep for the measured Grove
arrival. No code change is required by this audit; the corrections are
documentation only.

## 7. Commits

- Start HEAD = origin: `3b9b6c5cbf592e1fff92f6e6498d8d10edfbcc53`
- audit commit (docs only: this file, `docs/qa/388-grove-arrival-speech.md`,
  `HANDOFF.md`, `MISSION_STATE.md`) on top of `3b9b6c5`, pushed to
  `origin godot-development`.

## 8. Files

- `docs/qa/389-audit.md` — this record.
- `docs/qa/388-grove-arrival-speech.md` — corrections listed in §4.
- `HANDOFF.md`, `MISSION_STATE.md` — 389 checkpoint entries; 388 entries
  aligned with §4.
- `godot/build/qa/389-audit/` — own logs, tools, probes, stills and suite
  (ignored build output).
