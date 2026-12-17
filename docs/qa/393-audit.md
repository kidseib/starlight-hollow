# 393 — independent audit of piece 392 (widened opening speech protection)

Date: 17 December 2026
Branch: `godot-development`
Start HEAD = origin: `4185ee50d6e626e5e1a7cafa8e09a4549354bbee` (tree clean),
version `godot-alpha.11.70`.
Audited: `docs/qa/392-widen-opening-speech.md`, commits `acf6335`
(`392: widen opening speech protection to every non-story line`), `2560583`
(`392: keep WAIT conversation lines queued behind a story line`) and `4185ee5`
(`392: record the widened opening speech protection and its measurements`), the
probe `godot/tools/qa/qa_392_opening_speech.gd`, the 392 logs and the 392
entries in `HANDOFF.md` and `MISSION_STATE.md`.
Own logs, tools, probe runs, custom checks, smokes, regressions and suite
(gitignored): `godot/build/qa/393-audit/` — `probe-new/`, `probe-old/`,
`check/`, `smokes/`, `regress/`, `voicecheck/`, `suite/`, `tools/`
(`check393.gd`, `run_smokes393.ps1`, `run_regress393.ps1`), `logs/`
(`old-import.log`, `smokes.log`, `regress.log`, `voicecheck-console.log`,
`suite-console.log`). The old-code probe ran in a temporary detached worktree
at `f8b95b7` in the system temp folder, removed after the run. No runtime,
probe, version, art, story, caption, voice, export or seal file was changed by
this audit; the only repository changes are docs.

## Verdicts

| Area | Verdict | Summary |
| --- | --- | --- |
| 1. Scope | **PASS** | `f8b95b7..4185ee5` is 6 files, 853+/45−. `acf6335` adds `qa_392_opening_speech.gd` (508 lines) + 1-line `.uid` (`uid://8xs5stxe8di7`) and changes `godot/world/meadow.gd`; `2560583` changes `godot/world/meadow.gd` only; `4185ee5` is docs only (`docs/qa/392-widen-opening-speech.md`, `HANDOFF.md`, `MISSION_STATE.md`). Runtime change is `godot/world/meadow.gd` only (90+/44− against `f8b95b7`). Probe not in `run_suite.sh`, not in any build. Version stays `godot-alpha.11.70`; no stamp, export or rebuild; 11.70 seal/zip hashes unchanged from the 391 audit. |
| 2. Code read | **PASS WITH NOTES** | Story classification is default-non-story: only zone lantern light/leave lines, `story-*`, and `opening-*` minus five hint ids are story (own check: 24 story / 21 non-story ids, 0 wrong). In the armed opening arc `_record` drops a cut-style non-story line that meets a playing story line (`non_story_cuts_story`); `_queue_or_record` drops it instead of queueing; the zone-lantern owner line is dropped when the one pending slot is full behind a story (`owner_slot_full_story`). WAIT lines are checked first and stay in `line_queue`; `opening-spark-hint` is held in `line_queue`; zone-intro park, pending slot and story-vs-story rules are unchanged. The Play gate (`play_started_ms > 0`, set by `_enter`) leaves no real-play hole found: the title/cinematic run only after `_enter`, cinematic lines are spoken directly by `_speak_cold_open`, and boot records nothing. Notes: `_queue_or_record`'s opening block is now gated by `_opening_speech_protected()` (not `_opening_arc()`), so in the arc before Play (direct-`_begin_play` harnesses) the park and story-beats-cue branches are off; WAIT and spark-hint lines behind an `opening-*` story clip in the unfinished arc stay queued past that clip's end because of the 382 `_finish_recording` guard (measured). |
| 3. Own checks | **PASS** | Own probe on HEAD `4185ee5` (same `godot/` tree as `2560583`): 21 checks / 0 failures / 48 s / exit 0. Own probe on an `f8b95b7` worktree: 21 checks / 10 failures / 62 s / exit 1 (named cuts 303–470 of 2889 ms; parked intro never played). Own custom check: classification 0 wrong, a new cue `zz-new-cue-393` dropped while `story-open-four` played, WAIT line heard after `story-open-four`, WAIT line still queued 2.5 s after `opening-lantern-words` ended, spark hint heard after `story-open-four` and still queued after `opening-lantern-words`. Smokes all exit 0: opening 48/0, narration_lifecycle 15/0, honey PASS, island_hours 288/0, adventure 140/0, narration 6/0, opening_quiet 6/0. Probes all exit 0: 380 12/0 (52 s), 382 20/0 (58 s), 383 23/0 (82 s), 386 25/0 (108 s), 388 20/0 (55 s). Targeted `qa_voice_channel`: exit 0, `SCENARIOS PASSED`, 8/0 (25 s). Own clean-tree full suite on HEAD `4185ee5` (docs-only diff from `2560583`; `git diff 2560583..4185ee5 -- godot/` empty): `tree=clean`, **76 entries / 3,461 PASS / 0 FAIL / exit 0 / SUITE PASSED**, per-log counts identical to 392's suite2. |
| 4. Record | **PASS WITH CORRECTIONS** | All measured tables, counts, exit codes, commit ids and suite numbers in the 392 record match the retained logs and own re-runs. Corrections (docs only, §4): WAIT and spark-hint behind an `opening-*` story clip stay queued past its end (not "speaks after the story ends" in every case); "three cases ... never cut" overstates the story-line case; `_queue_or_record`'s park/beat gate now uses `_opening_speech_protected()`; a new non-story line must avoid story markers and existing `opening-*` instruction lines are story class; `qa_voice_channel`'s `landmark-cove` is now dropped as non-story (test still 8/0); probe run provenance; record commit hash and audit note. |

**The 392 change is sound for the measured opening-arc protection: every
non-story line that can cut a story line inside the armed opening arc is now
dropped or (for WAIT and the spark hint) held, a new unmarked cue name cannot
slip past, and no suite, smoke or flow regression fails. No game code change is
required by this audit; the corrections are documentation only.**

## 1. Scope (commands and findings)

- Start: `git status --porcelain` empty; `HEAD` = `origin/godot-development` =
  `4185ee50d6e626e5e1a7cafa8e09a4549354bbee`; `git log --oneline -8`:
  `4185ee5 392: record ...`, `2560583 392: keep WAIT conversation lines
  queued behind a story line`, `acf6335 392: widen opening speech protection to
  every non-story line`, `f8b95b7 391: add the independent audit of build 11.70
  and correct its record`.
- `git diff --stat f8b95b7..4185ee5`: 6 files, 853+/45− (`HANDOFF.md` 2+,
  `MISSION_STATE.md` 3+/1−, `docs/qa/392-widen-opening-speech.md` 249+,
  `godot/tools/qa/qa_392_opening_speech.gd` 508+, `.uid` 1+, `godot/world/meadow.gd`
  90+/44−). `git show --numstat 2560583`: `13 10 godot/world/meadow.gd` only.
  `git diff --stat 2560583..4185ee5`: the three docs files only (254+/1−), and
  `git diff --stat 2560583..4185ee5 -- godot/` is empty, so the `godot/` tree
  of `4185ee5` equals `2560583`.
- Commit times (UTC): `acf6335` 21:28:24, `2560583` 22:00:10, `4185ee5`
  22:31:24.
- Runtime change: `godot/world/meadow.gd` only (`git diff --name-only
  f8b95b7..2560583` = `meadow.gd` + probe files). No art, story text, caption,
  voice, ceiling, style pin, export preset or suite file changed.
- Probe: `qa_392_opening_speech.gd` 508 lines, `.uid` one line
  (`uid://8xs5stxe8di7`); `grep -n '392\|38[0-9]' godot/tools/qa/run_suite.sh`
  has 0 matches; the only suite mention of `voice_channel` is line 60.
- Version: `godot/VERSION` = `godot-alpha.11.70`; `godot/project.godot` line 6
  = `config/version="godot-alpha.11.70"`; neither is in the diff. Re-hashed
  this audit: 11.70 EXE `4a1d5696…db55499`, `SHA256SUMS` `bf21e77b…`,
  `BUILD.txt` `9461af08…`, ally zip `c73e5de8…` — all unchanged from the 391
  audit; 392 is not in any build.

## 2. Code read (`godot/world/meadow.gd` at `4185ee5`)

### 2.1 Story classification (lines 1430–1479)

- `_is_cue_clip` and its six names are removed.
- `_is_story_clip(clip)` returns true for: zone lantern light lines
  (`_is_zone_lantern_clip`, `ZONE_LANTERNS[*].light[0]`), zone lantern leave
  lines (`_is_zone_leave_clip`, `ZONE_LANTERNS[*].leave[0]`), `story-*`, and
  `opening-*` except the five hint ids in `_is_opening_hint_clip`
  (`opening-spark-hint`, `opening-lantern-wick-near`, `opening-lantern-grove`,
  `opening-lantern-near`, `opening-lantern-dark`). Every other id is
  non-story. Own check: 24 ids expected story / 21 ids expected non-story,
  0 wrong (`CHECK393 classify yes=24 no=21 bad=`).
- All eight zones' light and leave ids are covered (`moss-light/leave-meadow`,
  `grove`, `hollow`, `tally-*falls/peaks`, `boat-*words/cove`);
  `opening-lantern-words` stays story.
- Caveat: a new *non-story* line named `story-*`, `opening-*` (other than the
  five hints) or a zone lantern light/leave id is story class and follows the
  story-vs-story policy. Existing `opening-*` instruction/story lines
  (`opening-jump-3ce0a712`, `opening-rescue-7a2c914e`, `opening-bud-9b2c114f`,
  `opening-grove-c5a4a514`, `opening-one-21bd69ea`, `opening-two-8bf026f4`,
  `opening-three-addf58c5`) are in that class (same as 388).

### 2.2 `_record` (line 1310)

- Order: parse; WAIT check (`parsed.policy == WAIT and voice.playing` →
  append `[clip, caption]` to `line_queue` and return) now runs **before** the
  drop guard; then the 392 guard:
  `if _opening_speech_protected() and voice.playing and not _is_story_clip(parsed.clip) and _is_story_clip(_voice_stream_id())` → `_note_speech_drop(clip,
  "non_story_cuts_story")` and return; then the normal narration log, `note_line`
  and `_speak`.
- The guard drops CUT and FORCE (`"must"`) non-story lines that meet a playing
  story line; it does not depend on the clip name. Own check fired a made-up id
  `zz-new-cue-393` during `story-open-four`: log
  `SPEECH388 drop clip=zz-new-cue-393 playing=story-open-four why=non_story_cuts_story`,
  the stream stayed `story-open-four` and the story played out.
- A story line that calls `_record` directly is not dropped: it still replaces
  a playing story line (the unchanged 388 story-vs-story policy).

### 2.3 `_queue_or_record` (line 3976)

- With `voice.playing` and `_opening_speech_protected()`:
  - story clip + playing story or protected opening clip → `_park_story_line`
    (`story_waits`, replacing the older pending line);
  - story clip + any other playing line → `_record(line)` (beats the cue);
  - non-story clip + playing story clip + policy not WAIT → dropped
    (`non_story_cuts_story`);
  - everything else (WAIT line, non-story meeting a non-story, etc.) →
    `line_queue.append(line)`.
- The guard here is `_opening_speech_protected()`, not 388's `_opening_arc()`.
  Therefore in an opening-arc harness with `play_started_ms == 0` (direct
  `_begin_play`), the park branch and story-beats-cue branch are off and lines
  are appended to `line_queue` as before 388. With the rule armed, the 388
  behaviour is preserved and measured (pending replacement, story whole).

### 2.4 `_on_island_narrated` (line 1504), zone intro and owner line

- Honey/empty clip returns in the arc (382, unchanged).
- Zone lantern clip while playing: `_defer_opening_line` parks it when the one
  pending slot is free (unchanged); if the slot is full and
  `_opening_speech_protected()` and the playing clip is a story line → dropped
  with `why=owner_slot_full_story` and return. Otherwise falls through to
  `_record` (story beats a non-story cue, as before).
- Zone intro clip while playing a story line: `_park_story_line` in the arc
  (guard still `_opening_arc()`, unchanged).
- Other narrated lines go to `_record` and are subject to §2.2.

### 2.5 `_on_spark_hint` (line 1547, connected at line 388)

- When armed and a story line plays, `opening-spark-hint` is appended to
  `line_queue` (held, never cuts); otherwise `_queue_or_record(line)` as
  before. The old inline lambda is gone.

### 2.6 The Play gate (`_opening_speech_protected`, line 1430)

- `return _opening_arc() and play_started_ms > 0`. `play_started_ms` is set
  only by `_enter()` (the title Play button `hud.entered` / start key / probe
  entry). In real play `_enter` sets it before `cinematic.play()` and before
  `finished.emit() -> _begin_play`; the opening cinematic's lines are spoken by
  `_speak_cold_open` (direct `hud.say`/voice, not `_record`), and `_ready` /
  `_load_island` at boot record no line. No real-play story line before Play
  was found (code read). The rule is off outside `_opening_arc()` (Falls,
  Peaks, Cove, Hollow, post-lit play) and in an opening-arc harness that calls
  `_begin_play` directly without `_enter` (`narration_lifecycle_smoke`): that
  smoke still passes 15/0 but its bare praise line plays outside the 392 rule.
- Measured arming: own check `CHECK393 armed=true arc=true play_started_ms=6154`;
  the 392 probe's first check passes on both old and new code.

### 2.7 WAIT line and spark hint after the story ends (own measurement)

The 382 guard in `_finish_recording` returns without draining `line_queue` when
`_opening_arc() and not progress.opening_ready() and _is_opening_voice_clip(_voice_stream_id())`.
Because a WAIT line stays in `line_queue` (392) instead of being dropped, it
behaves as follows (own headless check, `check/check.log`, exit 0):

| case | queued | heard after the story clip ends | queue left after 2.5 s |
| --- | --- | --- | --- |
| WAIT behind `story-open-four` | 1 | **yes** | 0 |
| WAIT behind `opening-lantern-words` (story clip in unfinished arc) | 1 | **no** | 1 |
| `opening-spark-hint` behind `story-open-four` | 1 | **yes** | 0 |
| `opening-spark-hint` behind `opening-lantern-words` | 1 | **no** | 1 |

So WAIT lines and the spark hint never cut the story, but behind an `opening-*`
story clip in the unfinished opening arc they wait past its end until a later
line finishes. This is existing 382 `_finish_recording` behaviour, not introduced
by 392 and not a regression; the 392 record overstates it as "speaks after the
story ends" (§4 correction 1).

### 2.8 388/382/383/386 protections (code read and own runs)

- 388 cases in the probe: registered cues and hour-hint dropped; pending
  replacement logged; parked zone intro plays after the story line (own probe:
  gap 0 ms).
- 382 protections: own `qa_382_speech_order.gd` 20/0: First Spark not cut,
  Honey quip not cut, zone lantern line survives a sunbeam zap (measured
  `moss-light-meadow` shown 3453 ms, zap after 1.04 s), opening-three survives
  to the guide, quiet cold-open queue.
- 383 probe 23/0 (Honey quips dropped in arc and reach the channel after
  `star-lantern-lit`); 386 flow 25/0; 380 flow 12/0; 388 Grove probe 20/0
  (natural Grove arrival under 392: `moss-leave-meadow` and
  `story-grove-arrive` whole 6166 of 6169 ms; five drops
  `opening-lantern-grove`, `hour-hint`, `secret-arch-6b3d7e21`,
  `opening-lantern-wick-near`, `event-whisper-2`; one park
  `opening-lantern-wick-take`; take delay 0.64 s; queue max 1).
- Story-vs-story in the natural opening (own 388 probe log): `opening-spark-found`
  cuts `story-open-three` at 1405 of 4172 ms and `opening-two` cuts
  `opening-one` at 340 of 4305 ms. Both are the unchanged 388 behaviour and the
  record states it in §6.

## 3. Own runs

All runs on this machine, editor project (`godot/`), Dummy audio; flow probes
1920×1050 with injected keyboard/mouse, `STARLIGHT_QA_GRABBER=0`.

### 3.1 Probe `qa_392_opening_speech.gd` (same file, unchanged)

- **New code, HEAD `4185ee5`** (same `godot/` tree as `2560583`; clean tree):
  `--headless --path godot --audio-driver Dummy --qa-no-focus-pause --script
  res://tools/qa/qa_392_opening_speech.gd`, 22:37:00–22:37:48 UTC, **21
  checks / 0 failures / exit 0 / 48 s**, stderr 0 B. In-arc named lines dropped
  (`non_story_cuts_story`), story `story-open-four` whole at 2937–2966 of
  2889 ms (all eight), owner case 2947 ms with `owner_slot_full_story` and
  parked intro gap 0 ms, registered cues 2882 ms, pending slot 2892 ms with
  older never starting and newer at 0 ms, outside market cuts at 314 ms (gap
  12 ms), outside hour-hint queues and starts at 0 ms (story 2923 ms).
- **Old code `f8b95b7`** (temporary detached worktree in the system temp
  folder, probe files copied in, `--import` exit 0 in 96 s): 22:40:27–22:41:29
  UTC, **21 checks / 10 failures / 11 passes / exit 1 / 62 s**, stderr 0 B.
  The ten failures are the eight named lines, the zone-lantern owner line with
  a full pending slot, and the parked zone intro that never played. Old cuts:
  hour 316, whisk 304, lesson 304, quest 304, market 303, workshop 305, garden
  312, sun 305, owner 470 of 2889 ms; parked intro started=false
  (`gap_after_story_end_ms=-1`). Registered cues, pending slot and both
  outside checks passed. Worktree removed after the run.
- Matches the 392 retained logs (old 21/10/exit 1/62 s; new 21/0/exit 0/48 s)
  and the record table within host pace.

### 3.2 Custom check `tools/check393.gd` (own)

Headless, `--path godot --script res://build/qa/393-audit/tools/check393.gd`,
exit 0, 31 s, `at_ms=27607`, stderr 133 B (`WARNING: 6 ObjectDB instances were
leaked at exit`, no `ERROR` line, exit 0 — the intermittent teardown warning
also seen in 391):

- classification: 24 story ids and 21 non-story ids all correct, 0 bad
  (`CHECK393 classify yes=24 no=21 bad=`);
- WAIT line behind `story-open-four`: queued=1, heard after end, queue left 0;
- WAIT line behind `opening-lantern-words`: queued=1, **not heard within
  2.5 s**, queue left 1;
- `opening-spark-hint` behind `story-open-four`: queued=1, heard after end,
  queue left 0; behind `opening-lantern-words`: queued=1, **not heard within
  2.5 s**, queue left 1;
- new cue `zz-new-cue-393` during `story-open-four`: dropped
  (`why=non_story_cuts_story`), story continued.

### 3.3 Regressions on committed HEAD `4185ee5` (all exit 0)

Headless smokes (`logs/smokes.log`, 22:42:39–22:44:32 UTC):

| run | result | exit |
| --- | --- | ---: |
| `opening_smoke` | 48 PASS / 0 FAIL | 0 |
| `narration_lifecycle_smoke` | 15 / 0 | 0 |
| `honey_personality_smoke` | `QA honey_personality: PASS` | 0 |
| `island_hours_smoke` | 288 / 0 | 0 |
| `adventure_smoke` (`--fixed-fps 60`) | 140 / 0 | 0 |
| `narration_smoke` | 6 / 0 | 0 |
| `opening_quiet_smoke` | 6 / 0 | 0 |

Flow/speech probes (`logs/regress.log`, 22:44:33–22:50:46 UTC, stderr 0 B for
all):

| run | result | time | notes |
| --- | --- | ---: | --- |
| `qa_380_flow.gd` | 12 / 0 | 52 s | own log: `beat=opening_ready 28.38 s`, `beat=first_new_zone 45.59 s` |
| `qa_382_speech_order.gd` | 20 / 0 | 58 s | zone lantern line shown 3,453 ms, sunbeam zap 1.04 s later |
| 383 speech probe | 23 / 0 | 82 s | Honey quip reaches channel after `star-lantern-lit` |
| `qa_386_flow.gd` | 25 / 0 | 108 s | `MEASURE386 dead_max_s=6.16 dead_stretches=2 puff_hint_drawn_ms=1542` |
| `qa_388_grove_speech.gd` | 20 / 0 | 55 s | Grove story 6166/6169 ms, take delay 0.64 s, queue max 1, 5 drops, 1 park |

Targeted suite script (`qa.ps1 -Out build/qa/393-audit/voicecheck -Scenario
tools/qa/qa_voice_channel.gd`, 22:51:23–22:52:55 UTC): `ok qa_voice_channel`,
`SCENARIOS PASSED`, exit 0, log `QA qa_voice_channel: 8 check(s), 0 failure(s),
25 s`; the log shows `SPEECH388 drop clip=landmark-cove playing=story-open-three
why=non_story_cuts_story` and `PASS: The queued line speaks once the story line
ends`.

### 3.4 Own clean-tree full suite on HEAD `4185ee5`

Command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/393-audit/suite`, run on the main
repository with a clean tree (`git status --porcelain` empty before and after;
no tracked file edited while it ran). First log `slice.log` 22:53:25 UTC;
summary written 23:14:31 UTC; runner exit 0; console
`logs/suite-console.log` ends `SUITE PASSED` then `suite_exit=0`.

```
suite run 2026-12-17 23:14:31 UTC
commit=4185ee50d6e626e5e1a7cafa8e09a4549354bbee
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**Note on the commit:** the own suite ran on HEAD `4185ee5` (the 392 record
commit), whose `godot/` tree equals `2560583` (`git diff --stat
2560583..4185ee5 -- godot/` is empty; the diff is three docs files). The 392's
own suite ran on `2560583` and its summary names `2560583`; this audit's suite
confirms the same tree under `4185ee5`.

Own recount: 76 logs, 3,461 `^PASS`, 0 `^FAIL`, one expected `ERROR: FAIL` at
`guard_fixture.log:55` (loud-crash fixture); console 76 `ok` lines, 0 runner
`FAIL`. Per-log PASS/FAIL counts are **identical to every log in 392's
`suite2`** (0 diffs). Key logs: `version_stamp.log` 9/0 at
`godot-alpha.11.70`; `game_feel.log` 43/0; `reachability.log` 128/0,
`REACH327_SUMMARY taken=126/126 failures=0`, 215 s; `voice_channel.log` 8/0,
17 s.

## 4. Record verification and corrections

All measured numbers in `docs/qa/392-widen-opening-speech.md` were checked
against the retained 392 logs and own re-runs. Verified and matching: scope
files, 90+/44− and 134 changed lines, 508-line probe and `.uid`, not in the
suite, version untouched; every row of the old/new probe table (old cuts
304–470 ms, old parked intro gap −1, new in-arc whole 2890–2959 ms, registered
cues, pending slot 2891/2900 ms, outside market 302→304, outside queue 2913);
probe totals 21/10/exit 1/62 s and 21/0/exit 0/48 s; smokes 48/15/PASS/288/140/
6/6 and probe counts 12/20/23/25/20; first suite summary `commit=acf6335`,
`tree=clean`, 76 entries, 3,459 PASS, 0 FAIL, exit 1, `SUITE FAILED: 1
script(s)`, voice_channel 8 checks / 2 failures; targeted voicecheck 8/0 24 s;
second suite summary `commit=2560583`, `tree=clean`, 76 entries, 3,461 PASS,
0 FAIL, exit 0, `SUITE PASSED`, voice_channel 17 s, game_feel 43/0,
reachability 128/0 (126/126, 214 s); suite timing 22:00:34–22:21:32 UTC (the
record says 22:00–22:21 UTC); regress times and counts; "not covered" list.

Corrections made in this audit (docs only; no code, probe or artefact touched):

1. **WAIT line / spark hint behind an `opening-*` story clip** (§1 WAIT and
   `_on_spark_hint` bullets, §2, §6): the record said a WAIT line "speaks after
   the story ends" and that spark hint "can play after it". Own measurement
   (§2.7): behind `story-open-four` both play at the story end (queue left 0);
   behind an `opening-*` story clip in the unfinished arc (`opening-lantern-words`)
   both stay in `line_queue` past the clip end for at least 2.5 s (queue left 1)
   because the 382 `_finish_recording` guard returns for an opening voice clip,
   and play when a later clip finishes. The record now says this.
2. **"Three cases ... never cut the story line"** (§2): only WAIT lines and
   `opening-spark-hint` never cut; story lines use the 388 rules, which allow a
   story line that calls `_record` directly to cut a playing story line. §2 now
   says "Two cases never cut ... and story lines keep the 388 rules".
3. **Pending slot and zone-intro park wording** (§1, §6): `_queue_or_record`'s
   opening block is now gated by `_opening_speech_protected()` (388 used
   `_opening_arc()`). In the arc before Play (`play_started_ms == 0`, direct
   `_begin_play` harnesses) the story park and story-beats-cue branches are
   off and lines append to `line_queue`; `_on_island_narrated`'s zone-intro park
   still uses `_opening_arc()` and is unchanged. The record now says this.
4. **New clip naming condition** (§1, §6): "a new hint ... line name cannot
   slip past the rule" holds only for ids without a story marker. A new non-story
   line with `story-*`, `opening-*` (except the five hint ids) or a zone lantern
   light/leave id is story class and follows the story-vs-story policy; existing
   `opening-*` instruction lines (`opening-jump-3ce0a712`, etc.) are already in
   that class. The record now says this and lists the examples.
5. **`qa_voice_channel.gd` premise** (§5): its `STORY` clip `landmark-cove` is
   non-story under 392 and is now dropped (`SPEECH388 drop clip=landmark-cove
   playing=story-open-three why=non_story_cuts_story`) while the real opening
   story line `story-open-three` plays. The WAIT line waits behind
   `story-open-three` and speaks after it ends, so the script passes 8/0, but
   "A story line takes the voice channel" now observes the already-playing
   `story-open-three`, not `landmark-cove` taking the channel. Added as a note
   in §5.
6. **Probe run provenance** (§3): retained `probe-new/probe.log` was written
   22:00:03–04 UTC, 6 s before commit `2560583` (22:00:10 UTC), on the tree
   that became `2560583`; `probe-new/launch.txt` holds two `exit=0 secs=48` new
   lines (the earlier new log was overwritten); the old probe ran
   21:25:25–21:26:27 UTC before code commit `acf6335` (21:28:24 UTC). Added in
   §3; own re-runs on committed HEAD and an `f8b95b7` worktree reproduce both
   results.
7. **Record commit and audit note** (intro, §8, new §9): record commit
   `4185ee5` added; §9 points to this audit.

Unverifiable from the retained files (limits, not errors): the overwritten
earlier new probe log; that the probe file was never edited between the old run
and `acf6335` (the file exists only in `acf6335`); the internal claim that the
first `acf6335` guard dropped WAIT lines (the suite failure log and the fix
commit support it; the intermediate code is not kept as a separate file).

## 5. Residual risks and notes (not fixed)

- Story-vs-story policy is unchanged from 388: a story line calling `_record`
  directly can still cut a playing story line (own 388 probe shows
  `opening-spark-found` cutting `story-open-three` at 1405/4172 ms and
  `opening-two` cutting `opening-one` at 340/4305 ms). Only non-story lines
  are dropped by 392.
- Outside `_opening_arc()` (Falls, Peaks, Cove, Hollow, post-lit play) the rule
  is off and a non-story line can cut a story line; a direct-`_begin_play`
  harness in the arc is also outside the rule (including `_queue_or_record`'s
  park/beat branches).
- WAIT lines and `opening-spark-hint` behind an `opening-*` story clip in the
  unfinished arc stay queued past its end until a later clip finishes (own
  measurement); they never cut the story and are not dropped.
- Dropped lines are absent for that save/session: a child gets no later copy
  of a dropped hint, quip, secret, lesson, quest, market, workshop, garden or
  sun-clock line when it collides with a story line (design intent in §2 of the
  392 record). None gates progress in the measured flows; a child playtest is
  still needed.
- A new non-story line with `story-*`, `opening-*` (not one of the five hints)
  or a zone lantern line id is treated as story; existing `opening-*`
  instruction lines already are.
- `line_queue` is still uncapped; only `queued_recording` (one pending story
  line) is single.
- Teardown warning `WARNING: 6 ObjectDB instances were leaked at exit` appeared
  in own check run stderr (133 B, no `ERROR` line, exit 0); intermittent, seen
  in 391 too, not fixed.

## 6. Proven and not proven

**Proven from git, files and own runs:**

- Scope: `f8b95b7..4185ee5` = 6 files, 853+/45−; runtime change is
  `godot/world/meadow.gd` only (90+/44−; `acf6335` + `2560583`); new probe
  508 lines + `.uid` not in the suite; `4185ee5` docs only; the `godot/` tree
  of `4185ee5` equals `2560583`; version `godot-alpha.11.70`; 11.70 seal/zip
  hashes unchanged; 392 not in any build.
- Code read: classification default-non-story with markers; `_record`
  WAIT-first then non-story drop; `_queue_or_record` drop/park/beat under the
  Play-armed gate; `_on_island_narrated` owner-slot-full drop and unchanged
  zone-intro park; `_on_spark_hint` hold; no real-play hole found in the Play
  gate; `_finish_recording` behaviour for opening voice clips.
- Own probe: new 21/0/exit 0/48 s; old `f8b95b7` 21/10/exit 1/62 s; values
  shape and ranges match the 392 record.
- Own custom check: 24/21 classification 0 bad; new cue dropped; WAIT/spark
  after `story-open-four` heard; WAIT/spark after `opening-lantern-words`
  still queued after 2.5 s.
- Regressions all exit 0: smokes 48/15/PASS/288/140/6/6; probes 12/20/23/25/20
  (380/382/383/386/388); targeted `qa_voice_channel` 8/0, `SCENARIOS PASSED`.
- Own clean-tree suite on `4185ee5` (= `2560583`'s `godot/` tree): 76 entries,
  3,461 PASS, 0 FAIL, exit 0, `tree=clean`, `SUITE PASSED`; per-log counts
  identical to 392's suite2.
- 392 retained logs and probe table agree with the record after the §4
  corrections.

**Not proven:**

- No child or human playtest; audio not heard (Dummy audio); no controller,
  touch or ROG Ally hardware.
- The probe uses one story clip (`story-open-four`) and synthetic triggers plus
  real game sources, not every clip in the game; the natural flows are covered
  by the flow probes on the editor project, not in a packed EXE (392 made no
  export or seal).
- The WAIT/spark-hint stall behind `opening-*` clips is measured in a headless
  check, not in a full natural route; whether it occurs in a child's opening
  is reasoned from code and not observed.
- Story-vs-story cuts and all out-of-arc behaviour are code reads plus the
  observed 388 probe events, not new measurements.
- No new performance A/B, no export, seal, zip or CI run.

**Fit:** 392 is correct, small and safe to keep for the opening-arc speech
protection; the corrected record is accurate for the measured scope. No code
change is required by this audit.

## 7. Commits

- Start HEAD = origin: `4185ee50d6e626e5e1a7cafa8e09a4549354bbee`
- audit commit (docs only: this file, `docs/qa/392-widen-opening-speech.md`,
  `HANDOFF.md`, `MISSION_STATE.md`) on top of `4185ee5`, pushed to
  `origin godot-development`.

## 8. Files

- `docs/qa/393-audit.md` — this record.
- `docs/qa/392-widen-opening-speech.md` — corrections listed in §4.
- `HANDOFF.md`, `MISSION_STATE.md` — 393 checkpoint entries; 392 entries
  aligned with §4.
- `godot/build/qa/393-audit/` — own logs, tools, probe runs, custom checks,
  smokes, regressions, voicecheck and suite (ignored build output).
