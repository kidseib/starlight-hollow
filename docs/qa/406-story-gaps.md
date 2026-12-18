# 406 — Close the two story-speech gaps left by the 405 audit of 404

Date: 18 December 2026  
Branch: `godot-development`  
Start HEAD = origin: `448288a7cbdffb101cdfc096434a341dcc779ddf` (`448288a`), tree clean, version `godot-alpha.11.72`.  
Code commit: `ded259774470c71773f0aead8721fd6472aa63c1` (`ded2597`): 4 files, 439+/9− (`godot/world/meadow.gd` 49 changed lines, `godot/tests/narration_smoke.gd` 8+, `godot/tools/qa/qa_406_story_gaps.gd` 390+ + `.uid` 1+), then this record commit on top.

No version bump, no export, no seal or zip change. `godot/VERSION` is still
`godot-alpha.11.72`.

## 1. What changed

| File | Change |
| --- | --- |
| `godot/world/meadow.gd` (49 changed lines) | `_speak` guard now applies inside the armed arc too (gap 1) and drops a later non-story line while Leafwhisk plays with a story line parked behind it (gap 2). New `_leafwhisk_story_waits()`. `_record` and `_queue_or_record` drop a later non-story line in that Leafwhisk state with `why=leafwhisk_story_waits`. See §2–§4. |
| `godot/tests/narration_smoke.gd` (8+) | Wait up to 30 s for the opening lines that `_enter()` starts to finish before the two `_speak` calls; checks unchanged. See §3. |
| `godot/tests/slice_smoke.gd` (8+) | Wait up to 30 s for the opening story lines to finish before the shape station checks; checks unchanged (20 PASS). See §8. |
| `godot/tools/qa/qa_406_story_gaps.gd` (390 lines) + `.uid` | New headless probe (not in `run_suite.sh`): station line in the armed arc, and Leafwhisk + parked story + later non-story line in the arc and outside it. See §5. |

Unchanged: story classification (`_is_story_clip`), the single pending slot and
its story-vs-story rule (a newer story line replaces the older parked one,
`SPEECH388 park` / `drop ... why=story_waits`), Leafwhisk playing whole, the
parked story line playing whole after it, WAIT conversation lines in
`line_queue`, `_story_intro` guide WAIT, the `opening-spark-hint` hold, the
owner-slot rule, `_finish_recording`, the 392 pre-Play / direct-`_begin_play()`
harness carve-out (`_opening_speech_protected()` false there), and the
380/382/386/388/392/396/402/404 protections and timings. The carve-out covers
only the gap-1 story-line guard in `_speak`: the gap-2 `_leafwhisk_story_waits()`
guards have no `_opening_speech_protected()` / `_opening_arc()` gate, so they
also apply in the pre-Play armed arc and in direct-`_begin_play()` harnesses
(407 audit, measured).

## 2. Why drop (not park) for the new non-story lines

Both gaps use **drop**, with the existing `SPEECH388 drop` log:

- **Gap 1 (station lesson line in the armed arc):** the 392/402/404 rule already
  drops every other non-story line that meets a playing story line inside the
  arc (and outside it). `station.narrated` carries lesson prompt/praise/retry/hint
  lines, which belong to the moment of the zap. Parking one in the one pending
  slot could replace a parked story line, and it would speak a lesson answer
  minutes late; queuing it in `line_queue` is reserved for WAIT conversation
  lines. Dropping it matches the rule through `_record` with reason
  `non_story_cuts_story`, and returns before the pending clear, so a parked story
  line stays.
- **Gap 2 (later non-story line while Leafwhisk plays with a parked story
  line):** parking the new non-story line would replace the parked story line in
  the one pending slot, which is the loss this piece must stop. Queuing it in
  `line_queue` would not delay the parked story line (`_finish_recording` drains
  `queued_recording` before `line_queue`), but it would keep an unrelated line
  and play it late after the parked story line. Dropping it keeps Leafwhisk
  whole, keeps the parked story line in the slot, and keeps the parked story
  line next on the channel. It has its own log reason
  `leafwhisk_story_waits`. WAIT conversation lines still wait in `line_queue`
  (they do not cut Leafwhisk and do not clear the parked story line).

## 3. Gap 1: direct `_speak` callers in the armed arc

`_speak` guard (404 was `not force and clip != null and voice.playing and not _opening_arc() and _is_story_clip(playing)`):

```gdscript
if not force and clip != null and voice.playing:
    var incoming := clip.resource_path.get_file().get_basename()
    if not _is_story_clip(incoming):
        if _leafwhisk_story_waits():
            _note_speech_drop(incoming, "leafwhisk_story_waits")
            return
        if (_opening_speech_protected() or not _opening_arc()) \
                and _is_story_clip(_voice_stream_id()):
            _note_speech_drop(incoming, "non_story_cuts_story")
            return
```

Inside the armed opening arc started through the real Play/Enter step
(`play_started_ms > 0`, `_opening_speech_protected()` true) a non-story direct
`_speak` call no longer cuts a playing story line. `station.narrated` is the
direct caller that reaches `_speak` in the arc; both `MOSSY_FACT` call sites are
already gated `if not _opening_arc()`. Outside the arc the rule is the same as
404. The pre-Play armed arc and a harness that calls `_begin_play()` directly
keep the old policy (`_opening_speech_protected()` false), so
`narration_lifecycle_smoke` is unchanged.

**`narration_smoke`**: after `_enter()` the opening story lines are playing, so
the smoke now waits (up to 30 s wall clock, `process_frame`) until the voice is
stopped and `line_queue` and `queued_recording` are empty, then makes the same
two `_speak` calls. Checks unchanged, 6 PASS / 0 FAIL / exit 0.

**Old vs new (probe `qa_406`, case `arc_station_narrated_dropped`):**
`story-open-four` (2,889 ms) plays in the armed arc and
`station.narrated.emit(market-price-b886636c, ...)` arrives at +300 ms.

| | Old `448288a` | New `ded2597` |
| --- | --- | --- |
| Story line | **cut at 304/2889 ms**, channel becomes `market-price-b886636c` | **whole 2889/2889 ms** (probe); 2964/2889 in regress run |
| Station line | started and played | **not started**; `SPEECH388 drop clip=market-price-b886636c playing=story-open-four why=non_story_cuts_story` |
| Pending / depth / line_queue | 0 / 0 / 0 | 0 / 0 / 0 |

Outside the arc the story-line drop rule for direct `_speak` callers is the same
as 404 (`_record` callers were already governed by the 404 `_record` drop
guard). The 406 Leafwhisk guard is new outside the arc too: direct `_speak` and
`_queue_or_record` now also drop a non-story line in the Leafwhisk +
parked-story state (`why=leafwhisk_story_waits`); `qa_406` exercises the
`_record` path there, not these two (the 407 audit measured the direct-`_speak`
path). In the arc the change forced a test-only wait in `slice_smoke`; see §8.

## 4. Gap 2: later non-story line while Leafwhisk plays with a parked story line

New helper:

```gdscript
func _leafwhisk_story_waits() -> bool:
    if not voice.playing or not _is_leafwhisk_clip(_voice_stream_id()):
        return false
    if not (queued_recording is Array) or queued_recording.is_empty():
        return false
    return _is_story_clip(str(queued_recording[0]))
```

- `_record`: after the story-line park guard (a newer story line still parks and
  replaces the older parked line), a non-story line is dropped with
  `_note_speech_drop(parsed.clip, "leafwhisk_story_waits")` and returns before
  `_speak`, so Leafwhisk is not cut and the parked story line is not cleared.
  The `_record` and `_queue_or_record` guards have no `force` check, like the 404
  story drop guard, so a forced non-story line is dropped too. The `_speak`
  guard keeps `not force`, but no caller other than `_record` passes `force` to
  `_speak`, and `_record` drops a forced non-story line before `_speak` in this
  state.
- `_speak`: a direct non-story caller is dropped with the same reason before
  the pending clear.
- `_queue_or_record`: a non-story, non-WAIT line is dropped with the same
  reason instead of being queued; a WAIT line still waits in `line_queue`.

Leafwhisk keeps playing whole; `_finish_recording` drains `queued_recording`
first, so the parked story line starts right after Leafwhisk ends and plays
whole. The story-vs-story rule is unchanged: a newer story line arriving while
Leafwhisk plays still parks in the single slot and replaces the older one. No
new park is created and no line is forced to wait indefinitely.

**Old vs new (probe `qa_406`):** Leafwhisk (`call-site-648cb2db`, 4,111 ms)
plays; `_record(opening-lantern-words)` arrives at +300 ms (parks); then
`market.narrated.emit(market-price-b886636c)` arrives at +800 ms while Leafwhisk
still plays.

| | Old `448288a` | New `ded2597` |
| --- | --- | --- |
| Armed arc: Leafwhisk | **cut at 806/4111 ms** | **whole 4098/4111 ms** (new probe); 4105/4111 in regress run |
| Armed arc: parked story line | **cleared** (`pending` empty, depth 0); never starts | stays `opening-lantern-words` (depth 1, `line_queue` 0); starts 0 ms after Leafwhisk, **whole 5388/5340 ms** (regress 5388/5340) |
| Armed arc: later market line | started, channel `market-price-b886636c` | **not started**; `SPEECH388 drop clip=market-price-b886636c playing=call-site-648cb2db why=leafwhisk_story_waits` |
| Outside arc: Leafwhisk | **cut at 807/4111 ms** | **whole 4111/4111 ms** (regress 4111/4111) |
| Outside arc: parked story line | **cleared**; never starts | stays `opening-lantern-words` (depth 1, `line_queue` 0); starts 0–10 ms after Leafwhisk, **whole 5387/5340 ms** (regress 5389/5340) |
| Outside arc: later market line | started | **not started**; same drop log |
| Queue | depth 1, `line_queue` 0 | max depth 1, max `line_queue` 0 both cases |

## 5. Probe `godot/tools/qa/qa_406_story_gaps.gd`

Headless `SceneTree` probe on a fresh save (`user://qa-406-<ticks>`), Dummy
audio, real clips. Enters with `game._enter()` (armed opening arc),
`_protect_handoff(600.0)`, then runs case A (station line in the arc), case B
(Leafwhisk + parked story + later non-story line in the arc), sets
`progress.story["star-lantern-lit"] = true`, and runs case C (same Leafwhisk
case outside the arc). It prints `SPEECH406` rows, `MEASURE406`, PASS/FAIL and
`QA qa_406: N check(s), M failure(s)`. Not in `run_suite.sh`.

Run command:
`.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --path godot --audio-driver Dummy --qa-no-focus-pause --script res://tools/qa/qa_406_story_gaps.gd`

Old run: clean detached worktree at `448288a` in the system temp folder
(`C:\Users\error\AppData\Local\Temp\starlight406old`, probe copied in identical,
import exit 0, worktree removed after). Logs: old
`godot/build/qa/406-work/old/probe.log` (stderr 0 B on the final run),
new `godot/build/qa/406-work/new-probe.log` (stderr 0 B), and the regression
run `godot/build/qa/406-work/regress/probe406/probe.log`.

Totals: old **16 checks / 8 failures / exit 1**; new **16 / 0 / exit 0**.
Old failures: case A 2 (story cut, station line started) and case B/C 3 each
(Leafwhisk cut, parked line cleared and market started, parked story never
starts). The setup checks and the "parks behind Leafwhisk" check pass on both.
Whole rule: `shown_ms >= clip_len_ms − 180`; parked gap accepted −20..700 ms.

## 6. Regressions on `ded2597`

Regress script `godot/build/qa/406-work/run_regress406.ps1` (windowed
1920×1050 with `STARLIGHT_QA_GRABBER=0`, Dummy audio, `--qa-no-focus-pause`;
`qa_392`, `qa_396`, `qa_402`, `qa_404`, `qa_406` headless). Logs in
`godot/build/qa/406-work/regress/`. No existing probe except the new one was
edited.

| Run | Result | Time | Notes |
| --- | --- | ---: | --- |
| `qa_406_story_gaps.gd` | 16 / 0, exit 0 | 28 s | new probe, §5; stderr 0 B |
| `qa_404_story_protection.gd` | 19 / 0, exit 0 | 36 s | unchanged; stderr 0 B |
| `qa_402_story_outside_arc.gd` | 21 / 0, exit 0 | 43 s | unchanged; stderr 0 B |
| `qa_396_story_vs_story.gd` | 23 / 0, exit 0 | 61 s | unchanged; stderr 133 B |
| `qa_392_opening_speech.gd` | 21 / 0, exit 0 | 50 s | unchanged; stderr 0 B |
| `qa_388_grove_speech.gd` | 20 / 0, exit 0 | 57 s | arrival 34.93 s, `story-grove-arrive` 6208/6169, take delay 0.72, wick 7106/5767, queue max 1; stderr 0 B |
| `qa_386_flow.gd` (first run) | 25 checks / **1 failure**, exit 1 | 111 s | `FAIL: The puff hint badge is really drawn on screen long enough to read (1499 ms)` vs the 1500 ms threshold; `dead_max_s=6.21`, `dead_stretches=2`, `captions=8`; stderr 360 B |
| `qa_386_flow.gd` (rerun) | 25 / 0, exit 0 | 106 s | `puff_hint_drawn_ms=1518`, `dead_max_s=6.22`; stderr 0 B |
| `qa_382_speech_order.gd` | 20 / 0, exit 0 | 60 s | `a_lantern_shown_ms=3458`, stderr 0 B |
| `qa_380_flow.gd` | 12 / 0, exit 0 | 55 s | unchanged; stderr 0 B |

The `qa_386` first-run failure is the same known marginal puff-hint badge
timing seen in 400 (1499 ms), 404 (1544 ms) and 405 (1496/1506 ms); 406 does not
touch that code path. Both logs are in `406-work/regress/` (`probe386/`,
`probe386-rerun/`).

## 7. Smokes on `ded2597`

`godot/build/qa/406-work/run_smokes406.ps1`, logs `406-work/smokes/`, headless
Dummy audio, `adventure_smoke` adds `--fixed-fps 60`. All exit 0:

| Smoke | Result | Time |
| --- | --- | ---: |
| `opening_smoke` | 48 PASS / 0 FAIL | 6 s |
| `narration_lifecycle_smoke` | 15 / 0 | 15 s |
| `honey_personality_smoke` | `QA honey_personality: PASS` | 5 s |
| `island_hours_smoke` | 288 / 0 | 23 s |
| `adventure_smoke` | 140 / 0 | 52 s |
| `narration_smoke` | 6 / 0 (wait-only change, §3) | 20 s |
| `opening_quiet_smoke` | 6 / 0 | 7 s |

The 133–250 B intermittent exit teardown leak seen in earlier pieces is not a
failure; exit 0 in all.

## 8. Full suite on the clean committed tree

`powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/406`

**Final result: PASSED, exit 0 (clean-tree suite on `43d22a4`).** Final run `godot/build/qa/406/suite-summary.txt`: `suite run 2026-12-18 14:37:13 UTC`, `commit=43d22a4f733ac51572124d3ecee9a7c9b002ecc4`, `tree=clean`, `entries=76`, `pass-lines=3461`, `fail-lines=0`, `exit=0`, `verdict=SUITE PASSED`. Console `406-work/suite-console.log`: 76 entries `ok`, 0 `FAIL`, `slice (0 failures)`, `quest_campaign (0 failures)`, `guard_fixture` expected loud crash, `SUITE_EXIT=0`. This run had no `quest_campaign` hang.

Earlier run on `ded2597` before the slice fix: **FAILED (1 script: `slice`), exit 1.** `godot/build/qa/406/suite-summary.txt`:
`suite run 2026-12-18 14:12:03 UTC`, `commit=ded259774470c71773f0aead8721fd6472aa63c1`, `tree=clean`, `entries=76`, `pass-lines=3460`, `fail-lines=0`, `exit=1`, `verdict=SUITE FAILED: 1 script(s)`. The console output of this earlier run was overwritten by the final passing run's `406-work/suite-console.log` and was not kept; the preserved evidence is `406-work/second-failed/suite-summary.txt` (exit 1, one script failed) and `second-failed/slice.log` (19 PASS, 1 failure, `Slice smoke: 1 failure(s)`). The expected 3,461 PASS is 3,460 because the one failed assertion in `slice` is the missing PASS line. `quest_campaign` passed in this run (`Quest campaign smoke: 0 failure(s)`).

**Why `slice` failed before the fix:**
`godot/tests/slice_smoke.gd` presses Enter, walks to the shape station and zaps two misses.
In the armed opening arc `story-open-three` is still playing, so under the new gap-1
rule the direct station lines are dropped:
`SPEECH388 drop clip=physical-prompt-meadow-shape playing=story-open-three why=non_story_cuts_story`,
`... encourage-eda25cda ...`, `... physical-hint-meadow-shape ...`.
The hint line `physical-hint-meadow-shape` never plays, so
`slice_smoke.gd:166` `meadow.get_node("Explorer/Voice").stream == station.lesson.hint`
(`Second miss plays triangle hint`) is false. The failure reproduces
deterministically standalone (`406-work/slice-rerun/slice.log`, exit 1, same
drops). `slice_smoke` expects the station hint to cut the playing story line in
the arc - the old gap-1 behaviour this piece removes. The 405 suite log passed
(`405/slice.log`) because the hint cut `story-open-three` there.

**Fix (test only, `43d22a4`):** `godot/tests/slice_smoke.gd` now waits up to
30 s before the station approach until `meadow.voice.playing` is false and
`line_queue` and `queued_recording` are empty (the same wait-only pattern as
`narration_smoke.gd`), then runs the unchanged shape station checks. No
assertion added, weakened or dropped (20 PASS in 405 and 20 PASS after), no
runtime change. Standalone slice run on `43d22a4`
(`406-work/slice-fixed/slice.log`): `Slice smoke: 0 failure(s)`, 20 PASS,
exit 0, `PASS: Second miss plays triangle hint`.

## 9. 11.72 seal and zip (unchanged before and after)

| File | sha256 before | sha256 after |
| --- | --- | --- |
| `godot/build/StarlightHollow-ally-11.72.zip` | `12bd72e85825b48fdeada388bc0e33f2eeb9798ac9cf267d98ab3322eb1a7dba` | `12bd72e85825b48fdeada388bc0e33f2eeb9798ac9cf267d98ab3322eb1a7dba` |
| `godot/build/windows-11.72-final/StarlightHollow.exe` | `73374f8b6bb0919bf39a18daffd38bd01cf8d51219e52e58afbb7012eeff3ab3` | `73374f8b6bb0919bf39a18daffd38bd01cf8d51219e52e58afbb7012eeff3ab3` |
| `godot/build/windows-11.72-final/SHA256SUMS` | `1d4467c6b3e1f2573ccf5473327e3a7a6d57e6413b1e2523ec9893bbbf24a902` | `1d4467c6b3e1f2573ccf5473327e3a7a6d57e6413b1e2523ec9893bbbf24a902` |
| `godot/build/windows-11.72-final/BUILD.txt` | `1ad2e1ed7532fd866e6d729d4d0bd868e3c8f2b76365c2a4e95990185caddc91` | `1ad2e1ed7532fd866e6d729d4d0bd868e3c8f2b76365c2a4e95990185caddc91` |

`seal-before.txt` vs `seal-after.txt` in `godot/build/qa/406-work/` diff empty;
`sha256sum -c SHA256SUMS` inside `godot/build/windows-11.72-final` OK.
`godot/VERSION` and `godot/project.godot` unchanged vs `448288a` (still
`godot-alpha.11.72`). The seal and zip were only read.

## 10. Not covered / left open

- `slice_smoke` forced conflict: fixed test-only in `43d22a4` by a wait for the
  opening story lines before the station checks (see §8); full clean-tree suite
  on `43d22a4` passes 76 entries / 3,461 PASS / 0 FAIL / exit 0. The `slice`
  assertion itself is unchanged.
- `quest_campaign_smoke` timing sensitivity (observed, not caused by 406): the
  first clean-tree suite attempt on `ded2597` hung in `quest_campaign_smoke`
  (moved to `406-work/first-failed/`): `A real zap picks up words-page-sun`
  failed, then a later script error at `quest_campaign_smoke.gd:112` left the
  test process alive so the suite never wrote its summary. The same smoke run
  with `448288a`'s `meadow.gd` restored failed identically (16 FAIL lines,
  log `406-work/base_run/`), an instrumented copy passed 214 PASS / 0 FAIL,
  and the unmodified rerun passed 214 PASS / 0 FAIL / exit 0
  (`406-work/quest_campaign_rerun/`). 406 touches only speech functions; the
  Words page pickup path is not changed. Root cause of the sensitivity was not
  found; it is an open item, not a 406 regression. The final suite on
  `43d22a4` completed without a hang and passed it (`Quest campaign smoke: 0
  failure(s)`).
- Probe limits: headless, Dummy audio, three clip ids (`story-open-four`,
  `opening-lantern-words`, `call-site-648cb2db`) plus the market line and the
  station stream; shown ms are not an audio-device measurement. `qa_406`
  extends `SceneTree` directly (no `qa_base` script-error guard) and is not in
  `run_suite.sh`.
- A WAIT conversation line still waits in `line_queue` while Leafwhisk plays
  with a parked story line (it neither cuts nor clears either line); that
  interleaving is not exercised by `qa_406`.
- A non-story line meeting a playing story line through `_record` in the
  pre-Play armed arc / direct `_begin_play()` harness keeps the old policy
  (unchanged carve-out). The gap-2 Leafwhisk guard is not carved out: it also
  applies in that harness (407 audit, measured).
- Non-story lines meeting non-story clips other than the Leafwhisk parked case
  are unchanged: a non-story line still cuts a non-story clip when no story line
  is parked behind it.
- No child or human playtest, no voice listening, no controller/touch/ROG Ally
  hardware run, no export or rebuild; the shipped 11.72 pack does not contain
  406 or any new probe.

## 11. Commits

- `ded259774470c71773f0aead8721fd6472aa63c1` `406: protect story lines from
  station lines in the arc and parked lines behind Leafwhisk`
  (`godot/world/meadow.gd`, `godot/tests/narration_smoke.gd`,
  `godot/tools/qa/qa_406_story_gaps.gd` + `.uid`).
- `b95c104` `406: record the story gap closures and measurements` (docs only:
  this record, `HANDOFF.md`, `MISSION_STATE.md`).
- `43d22a4` `406: wait for the opening story lines before the slice shape
  station checks` (`godot/tests/slice_smoke.gd` 8+, test only).
- This record update (docs only: this record, `HANDOFF.md`,
  `MISSION_STATE.md`); HEAD = origin, tree clean.
