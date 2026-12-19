# 434 — Close the remaining speech-policy open items from 404/406/408

Date: 19 December 2026.
Branch: `godot-development`.
Start HEAD = origin: `21605738ef8e68eec198158a0d908de2639bdf30` (`2160573`), tree clean, version `godot-alpha.11.75`.
Code commit: `14f051999b6e2016caf5f88dd922aa5e173d8004` (`14f0519`), pushed; this record and the HANDOFF/MISSION_STATE update are a docs-only commit after it.

No version bump, no export, no seal or zip change, no desktop change, no workflow dispatch or `[release]` push. `godot/VERSION` is still `godot-alpha.11.75`. The 429 hint/prompt changes (`meadow.gd` `_load_island` clear, wind-hint suffix guard, crouch veil gate; `qa_429_hint_prompt.gd`) are untouched and `qa_429` still passes 19/0.

## 1. Sources and scope

Read before editing: `HANDOFF.md`, `MISSION_STATE.md`, `docs/qa/405-audit.md`, `docs/qa/407-audit.md`, `docs/qa/404-story-protection.md`, `docs/qa/406-story-gaps.md`, plus `docs/qa/408-parked-clip-guard.md` and `docs/qa/409-audit.md` for the current rule and its still-open list.

Changed in code commit `14f0519` (5 files, +333/−19):

| File | Change |
| --- | --- |
| `godot/world/meadow.gd` (+13/−19) | A story line now parks behind any playing clip, not only a story line, Leafwhisk or a clip with a story parked behind it (new `_record` line 1360; `_queue_or_record` line 4084). Removed the unused `_leafwhisk_story_waits()` wrapper. `_is_leafwhisk_clip()` stays for the legacy `leafwhisk_story_waits` drop reason (line 1482). Comments updated. |
| `godot/tools/qa/qa_386_flow.gd` (+14) | New bounded `_wait_hint_drawn(text, want_ms, max_ms)` helper (line 53). At the pinwheel the probe now holds the same stand until the watcher has really seen the puff hint drawn for 1,600 ms (line 710) before puffing. The check threshold is unchanged at 1,500 ms (line 863). |
| `godot/tools/qa/qa_434_speech_gaps.gd` (+304) + `.gd.uid` (+1) | New `qa_base` probe, `_complete()`, 12 checks. |
| `godot/tools/qa/run_suite.sh` (+1) | Adds `speech_gaps` at line 94, before `guard_fixture`. Suite is now 81 entries. |

Unchanged hashes after the code commit (same as start HEAD): `.github/workflows/godot-playtest.yml` `21799015cf982abf6112f33335a598600a05cdb14aeffc547956894350d242d4`; `godot/VERSION` `94881564b54a36d2039601e30b78d260037e5e45398b2e91148f5030eed80828`; `godot/project.godot` `276f99be8fc52d4168c7bec86a6dabcae9c1f24167fd1ed8ae6a554187a27e72`; `godot/tools/qa/windows/check_pack.ps1` `b387b5eea4e7193db06e809d571ba3c7d27c9bcc0a67a072b422a70a96f76f2c`; `pack_allowlist.txt` `7595d5f0a6000f1e3daf929d25ca089ab0811707aba10567efe49902e01418cc`; `build.ps1` `29d4c0e7323e962b02c76412fff4c3e87d30e046ff9f01a1542ac4b0fd59b68f`; `export_presets.cfg` `b2e67ac3591ff02d0a6e7b7feb54974cdb14d0bb037be83f2b8ae57a53eda63c`; `qa.ps1` `e4dfdc0cb0e16cb9ebd8f4fb706f8af357b8ead8cae61aeca6dd323c9cc84cbe`. `godot/world/meadow.gd` after the commit: `57a1a01bf26a227744244a64fedc5aa1166a95fe40c47f535bdde712bbef8f93`. `git diff --check` exit 0; 0 tracked exe/zip/pck.

## 2. Confirmation at start HEAD `2160573` and decisions on all six items

### Item 1 — shape-station voice line is silent during a story line in the armed arc: intended trade-off, left unchanged

- Confirmed in code: `station.narrated` connects to `_speak` (`meadow.gd:284`). `_speak` (`meadow.gd:1264–1284`) drops an incoming non-story clip when `(_opening_speech_protected() or not _opening_arc())` and a story line is playing. Inside the armed opening arc (`_opening_arc()` true, `play_started_ms > 0`) the shape station's prompt/praise/retry/hint line is therefore dropped, while the station's own state and visuals still respond.
- Why it stays: this is the 406 drop decision. A non-story lesson line belongs to the moment of the zap; parking it in the one pending slot could replace a parked story line, and `line_queue` is for WAIT conversation lines. `qa_406` case A asserts that the story plays whole, keeps the channel, the station line never starts, and nothing is parked or queued (16/0 keeps after this piece). Changing it would change that rule and break `qa_406`'s checks.

### Item 2 — FORCE non-story lines are dropped in some states: intended trade-off, left unchanged

- Confirmed in code: `_record` passes `force` only to `_speak` (`meadow.gd:1382`), and `_speak` keeps `not force` on its guards. But the guards in `_record` (`meadow.gd:1367–1375`) have no `force` exemption: a FORCE non-story line is dropped while a story line plays, and while a clip plays with a story line parked behind it. Real FORCE callers are find rewards (`_opening_found` `meadow.gd:1640`, `_discover` `meadow.gd:3149`, the star reward at `meadow.gd:3524`).
- Why it stays: the 404/406 rule protects a playing story line and the one parked story slot. Making FORCE cut the story line would break protection; parking it would evict a parked story line in the single slot; queueing it would play a stale find reward late, and `qa_392`'s registered-cues case already asserts that a forced secret line does not start during the story or in the 2.5 s after it. So the story protection wins over the general FORCE description in `speech_policy.gd` in these states.

### Item 3 — a story line cuts a non-Leafwhisk clip when no story is parked: real defect, fixed

- Confirmed in code at `2160573`: `_record`'s story-park condition was `voice.playing and _is_story_clip(parsed.clip) and (_is_story_clip(_voice_stream_id()) or _is_leafwhisk_clip(_voice_stream_id()) or _parked_story_waits())`. A story line arriving while a non-Leafwhisk non-story clip played with nothing parked (for example `opening-spark-hint`, 3,504 ms) did not park: it fell through and cut the playing clip at once. The same clip-name split existed in `_queue_or_record` (`_is_story_clip(playing) or _is_protected_opening_clip(playing) or _parked_story_waits()`). 408 had generalised the parked-story guard to any clip but left this Leafwhisk-only name check in the park rule.
- Fix, smallest with the existing park rule: `_record` now parks every story line while any clip is playing (`if voice.playing and _is_story_clip(parsed.clip): _park_story_line(line, "story_waits")`), and the `_queue_or_record` protected-arc story branch does the same (`meadow.gd:4084`). The playing clip plays whole, the story line waits in the one pending slot (depth 1, `line_queue` 0), and plays whole after the clip ends. The 406/408 drop guards still protect the parked story line; a newer story line still replaces an older parked one; WAIT lines still queue; no new park is created and nothing is left held. `_is_leafwhisk_clip()` remains only for the 406 log reason.

### Item 4 — pre-Play / direct `_begin_play` carve-out (station line cuts `story-open-four` at 304/2889 ms): intended carve-out, left unchanged

- Confirmed in code: `_opening_speech_protected()` is `_opening_arc() and play_started_ms > 0` (`meadow.gd:1502–1503`), and `_speak`'s story-line guard uses it (`meadow.gd:1282`). `_enter()` sets `play_started_ms` before `_begin_play()` (`meadow.gd:545–557`), and in normal play nothing starts a story line before Play: `_begin_play()` is reached only from `_enter()` or `cinematic.finished` started by `_enter()`, and the headless cold open also runs only inside `_enter()`. Only a harness that calls `_begin_play()` directly reaches the carve-out, and `narration_lifecycle_smoke` relies on that old policy (15/0 keeps). Not reachable in a normal child session.

### Item 5 — `_leafwhisk_story_waits()` is unused: dead code, removed

- Confirmed: the function at old `meadow.gd:1467` had no callers in tracked code (only its definition; the three guards call `_parked_story_waits()` directly). Removed with its comment. `_is_leafwhisk_clip()` is still called by `_parked_story_waits_reason()`, so it stays.

### Item 6 — `qa_386`'s 1,500 ms puff-hint check is marginal: real probe timing flaw, fixed in the probe

- Confirmed: `qa_386_flow.gd`'s watcher counts a hint as drawn only while `hud.hint_text` is set and the caption card is hidden. At the pinwheel the hint is first drawn ~650 ms, then covered by a caption card, then drawn again after the card clears; the probe puffed only ~850 ms into that second draw, so the total landed near 1,500 ms and historical runs read 1,496–1,610 ms (400 1,499; 404 1,544; 405 1,496 fail / 1,506; 406 1,499 fail / 1,518; 407 1,610; 408 1,499 fail / 1,530; 409 1,505). The threshold itself was not the problem: the child only got about 1.5 s, and the probe's own shot/timing decided the last ~50 ms.
- Fix: a bounded `_wait_hint_drawn("✧  Puff the wind here", 1600, 6000)` helper holds the same pinwheel stand until the watcher has really seen the badge drawn for 1,600 ms before the F puff. The check `>= 1500` at line 863 is unchanged, not lowered. If the badge is missing, covered or cleared, the wait times out and the check still fails.

## 3. Probe proof for the item 3 fix

`godot/tools/qa/qa_434_speech_gaps.gd` extends `qa_base`, uses `_complete()`, and is in `run_suite.sh` as `speech_gaps` (line 94, before `guard_fixture`). Run:

```text
.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --path godot \
  --audio-driver Dummy --qa-no-focus-pause \
  --script res://tools/qa/qa_434_speech_gaps.gd -- <out-dir>
```

12 checks: 1 from `qa_base._press_play` ("Play button leaves the title screen"), 2 setup (armed opening arc through Play/Enter; classification of the spark hint as non-story and the two story lines as story), 4 per case (clip whole and keeps channel; story parked depth 1 and `line_queue` 0; parked story starts after the clip ends within −20..700 ms and plays whole; max depth 1 and `max_line_queue` 0), 1 arc-end check.

- Case A (armed arc, natural producer): `opening-spark-hint` (non-story, 3,504 ms) starts through `game._record`; `opening-lantern-words` (story) arrives through `game._record` at +300 ms.
- Case B (outside the arc): `star-lantern-lit` is set; `moss-light-meadow` (story) arrives at +300 ms. Seeded state, stated plainly: the spark hint is an opening-arc cue in normal play, so outside the arc the probe starts it with `_record`.

| Runtime | Exit | Checks / failures | Summary line | Log |
| --- | ---: | --- | --- | --- |
| Pre-change (`2160573` code + new probe) | 1 | **12 / 6** (6 PASS lines) | `QA qa_434_speech_gaps: 12 check(s), 6 failure(s), 13 s` | `godot/build/qa/434-work/pre/probe.log`, `probe.err.log` |
| Post-change (`14f0519`) | 0 | **12 / 0** (12 PASS lines) | `QA qa_434_speech_gaps: 12 check(s), 0 failure(s), 19 s` | `godot/build/qa/434-work/post/probe.log`, `probe.err.log` |

Pre-change measured facts (`MEASURE434`):

- Arc: `opening-spark-hint` cut at **304/3504 ms** (`clip_whole=false`), channel became `opening-lantern-words`, `parked=` depth 0, story started at gap 0 ms and played 5306/5340 ms. Failures: clip cut/channel, story not parked, story did not start after the clip.
- Outside arc: hint cut at **303/3504 ms**, channel became `moss-light-meadow`, `parked=` depth 0, story started at gap 0 ms and played 3435/3431 ms. Same three failures.

Post-change measured facts:

- Arc: hint whole **3527/3504 ms**, channel stayed `opening-spark-hint`, story parked `opening-lantern-words` depth 1 `line_queue` 0, story gap **0 ms**, story whole **5387/5340 ms**, max depth 1, max `line_queue` 0.
- Outside arc: hint whole **3462/3504 ms**, channel stayed `opening-spark-hint`, story parked `moss-light-meadow` depth 1 `line_queue` 0, story gap **0 ms**, story whole **3429/3431 ms**, max depth 1, max `line_queue` 0.
- Both runs print `WARNING: 6 ObjectDB instances were leaked at exit` on stderr (existing teardown leak); no other stderr failure.

## 4. `qa_386` determination measurement

`qa_386_flow.gd` was run windowed on the real desktop (1920×1050, `STARLIGHT_QA_GRABBER=0`, Dummy audio, `--qa-no-focus-pause`). The check itself is unchanged (`_hint_ms("✧  Puff the wind here") >= 1500`).

| Runtime | Exit | Checks / failures | Puff-hint measurement | Summary line | Log |
| --- | ---: | --- | --- | --- | --- |
| Pre-change (`2160573`, old probe) | 0 | 25 / 0 | `puff_hint_drawn_ms=1570` (this run passed; historical 1,496–1,610) | `QA qa_386_flow: 25 check(s), 0 failure(s), 107 s` | `godot/build/qa/434-work/pre386/run.log` |
| Post-change (`14f0519`, deterministic wait) | 0 | 25 / 0 | `beat=pinwheel_hint_held puff_hint_drawn_ms=1650`; final `puff_hint_drawn_ms=1664`; `dead_max_s=6.18`, `captions=8` | `QA qa_386_flow: 25 check(s), 0 failure(s), 108 s` | `godot/build/qa/434-work/post386/run.log` |

Both runs had 0 B stderr and 0 failures. The pre-change run happened to pass; the fix removes the dependence on the shot/scene timing, so the check now reads ≥1,600 ms before the puff instead of 1,496–1,610 ms.

## 5. Focused regressions and smokes

All headless with Dummy audio except `qa_386` (windowed, §4). Logs are in `godot/build/qa/434-work/regress/<name>/run.log` and `run.err.log`; each directory has `exit.txt` with the process exit code. Every run exited 0.

| Run | Exit | Result | Summary line / note | Stderr |
| --- | ---: | --- | --- | --- |
| `qa_404_story_protection.gd` | 0 | 19 / 0 | `QA qa_404_story_protection: 19 check(s), 0 failure(s), 33 s` | 133 B, 8 ObjectDB |
| `qa_406_story_gaps.gd` | 0 | 16 / 0 | `QA qa_406_story_gaps: 16 check(s), 0 failure(s), 25 s` | 0 B |
| `qa_408_parked_clip_guard.gd` | 0 | 27 / 0 | `QA qa_408_parked_clip_guard: 27 check(s), 0 failure(s), 45 s` | 133 B, 6 ObjectDB |
| `qa_429_hint_prompt.gd` | 0 | 19 / 0 | `QA qa_429_hint_prompt: 19 check(s), 0 failure(s), 4 s` | 133 B, 6 ObjectDB |
| `qa_402_story_outside_arc.gd` | 0 | 21 / 0 | `QA qa_402: 21 check(s), 0 failure(s)` | 133 B, 6 ObjectDB |
| `qa_392_opening_speech.gd` | 0 | 21 / 0 | `QA qa_392: 21 check(s), 0 failure(s)` | 0 B |
| `qa_396_story_vs_story.gd` | 0 | 23 / 0 | `QA qa_396: 23 check(s), 0 failure(s)` | 133 B, 6 ObjectDB |
| `qa_386_flow.gd` | 0 | 25 / 0 | §4 | 0 B |

| Smoke | Exit | PASS / FAIL | Summary line | Stderr |
| --- | ---: | --- | --- | ---: |
| `slice_smoke.gd` | 0 | 20 / 0 | `Slice smoke: 0 failure(s)` | 133 B |
| `opening_smoke.gd` | 0 | 48 / 0 | `Opening smoke: 0 failure(s)` | 0 B |
| `narration_lifecycle_smoke.gd` | 0 | 15 / 0 | `Narration lifecycle smoke: 0 failure(s)` | 133 B |
| `island_hours_smoke.gd` | 0 | 288 / 0 | `Island hours smoke: 0 failure(s)` | 1,168 B |
| `adventure_smoke.gd` (`--fixed-fps 60`) | 0 | 140 / 0 | `Adventure smoke: 0 failure(s)` | 250 B |
| `narration_smoke.gd` | 0 | 6 / 0 | `Narration smoke: 0 failure(s)` | 0 B |
| `opening_quiet_smoke.gd` | 0 | 6 / 0 | `Opening quiet smoke: 0 failure(s)` | 250 B |

No failing check or flake appeared in any focused run. The 133–250 B stderr is the intermittent exit teardown leak; 1,168 B is the existing LandmarkArt warning seen in earlier records.

## 6. Clean-tree full suite

Command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/434`, one run on clean code commit `14f0519`, fresh output folder (`godot/build/qa/434/`; pre/post evidence was moved to `godot/build/qa/434-work/` before the run).

`godot/build/qa/434/suite-summary.txt`:

```text
suite run 2026-12-19 03:46:31 UTC
commit=14f051999b6e2016caf5f88dd922aa5e173d8004
tree=clean
entries=81
pass-lines=3554
fail-lines=0
exit=0
verdict=SUITE PASSED
```

- 81 log files; 3,554 `PASS` lines; 0 `FAIL` lines; 2 `ERROR: FAIL` lines, both in `guard_fixture.log` (the expected loud-crash fixture, console `ok guard_fixture (expected loud crash: exit=1 failures=2)`). Console: 81 `ok` lines, 0 `FAIL` lines, `ok   speech_gaps (0 failures)`, `SUITE PASSED` (`godot/build/qa/434-work/suite-console.log`).
- New entry `speech_gaps`: `godot/build/qa/434/speech_gaps.log` has 12 PASS / 0 FAIL, `QA qa_434_speech_gaps: 12 check(s), 0 failure(s), 19 s`. This entry adds 12 PASS lines to the 80-entry baseline 3,542 (`3542 + 12 = 3554`).
- Other key logs: `hint_prompt.log` 19/0 (`QA qa_429_hint_prompt: 19 check(s), 0 failure(s), 4 s`), `story_protection.log` 19/0, `story_gaps.log` 16/0, `parked_clip_guard.log` 27/0, `version_stamp.log` 9/0 at `godot-alpha.11.75`, `slice.log` 20/0, `quest_campaign.log` `Quest campaign smoke: 0 failure(s)` (no hang), `adventure.log` completed.
- Wall time from the first log mtime (`slice.log`, 03:22:35 UTC) to the summary mtime (03:46:31 UTC): **1,436 s (23 min 56 s)**.
- `git status --porcelain` was empty before the run (tree clean at `14f0519`); this record and the HANDOFF/MISSION_STATE update are written after it.

## 7. What is not proven / limits

- Headless and Dummy audio for the probes and smokes. No one listened to the clips, no child or human playtest, no controller/touch/ROG Ally hardware run.
- Item 3 is proven for `_record` and for the `_queue_or_record` protected-arc branch in the probe; the probe triggers the real `opening-spark-hint` clip with `_record` rather than walking to earn it, and the outside-arc case starts that opening hint with `_record` (seeded, stated above). No full walked playthrough was run.
- `qa_392` and `qa_396` were run as extra focused checks (21/0, 23/0); they are not in `run_suite.sh`.
- `qa_380_flow` was not rerun in this piece (not requested); `qa_386_flow` was run windowed only.
- No export, seal, zip, desktop copy, version bump or workflow dispatch. The sealed 11.75 build does not contain 434 or the new probe. A push-triggered CI run is outside the checks recorded here.
- The intermittent exit teardown leak warning remains (133–1,168 B stderr in some probes/smokes, exit 0); not fixed.

## 8. Commits

- `14f051999b6e2016caf5f88dd922aa5e173d8004` `434: park story lines behind any clip and drop the dead Leafwhisk guard` (`godot/world/meadow.gd`, `godot/tools/qa/qa_386_flow.gd`, `godot/tools/qa/qa_434_speech_gaps.gd` + `.uid`, `godot/tools/qa/run_suite.sh`; 5 files, +333/−19), pushed.
- This record update (docs only: this file, `HANDOFF.md`, `MISSION_STATE.md`); HEAD = origin, tree clean.
