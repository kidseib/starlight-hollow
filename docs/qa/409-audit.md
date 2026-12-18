# 409 — independent audit of piece 408

Date: 18 December 2026
Branch: `godot-development`
Start HEAD = origin: `2ed3b6ee146b53e4cc60594667cff1e2c1452c64` (`2ed3b6e`, tree clean),
version `godot-alpha.11.72`.
Audited: piece 408 — `e24d1a3..2ed3b6e`: code + probe commit
`1b296de` (`408: drop a non-story line while any clip plays with a parked story
line`), record commits `319c0e0` and `2ed3b6e` (`docs/qa/408-parked-clip-guard.md`,
`HANDOFF.md`, `MISSION_STATE.md`).

No runtime, test, probe, version, export or seal/zip file was changed by this
audit; the only repository changes are docs.

## Verdicts

| Area | Verdict | Summary |
| --- | --- | --- |
| Scope | **PASS** | `e24d1a3..2ed3b6e` = 6 files, 861+/18−: `1b296de` 3 files, 565+/17− (`godot/world/meadow.gd` 33+/17− = 50 changed lines, new `godot/tools/qa/qa_408_parked_clip_guard.gd` 531+ + `.uid` 1+), `319c0e0` + `2ed3b6e` docs only (`docs/qa/408-parked-clip-guard.md` 293+, `HANDOFF.md` 2+, `MISSION_STATE.md` 3+/1−). No `godot/VERSION` or `godot/project.godot` change, no test edited, `qa_408` not in `run_suite.sh` or `qa.ps1`. |
| Runtime diff (`meadow.gd`) | **PASS** | New `_parked_story_waits()` is exactly the brief's state (voice playing, playing clip not story, `queued_recording[0]` a story clip) and `_parked_story_waits_reason()` returns `leafwhisk_story_waits` for Leafwhisk else `parked_story_waits`. `_speak`, `_record` and `_queue_or_record` drop a later non-story line with that reason before any pending clear, do not cut the clip, do not clear the parked story line. Story-vs-story replace extended to the parked state (`_record` anywhere; `_queue_or_record` inside the armed arc). WAIT lines still queue; FORCE non-story lines are dropped in the state; `_speak` keeps `not force`; 404/406 protections, the pre-Play / direct-`_begin_play()` gap-1 carve-out and every prior trade-off stay. No new stuck park. |
| Probe `qa_408_parked_clip_guard.gd` | **PASS WITH LIMITS** | 27 checks (2 setup, 5 per parked case, 4 replace case, 5 per Leafwhisk case, 1 arc-end), honest, fails on old clean `e24d1a3` and passes on HEAD. Own runs: old worktree **27 / 10 / exit 1 / 33 s / stderr 0 B**; HEAD **27 / 0 / exit 0 / 47 s / stderr 0 B**. Headless, Dummy audio, extends `SceneTree` directly (no `qa_base` guard), not in the suite; outside-arc case seeds `queued_recording`; replace case covers `_record` only; a cosmetic print typo in the Classification label (§3). |
| Regressions | **PASS** | Own runs on clean `2ed3b6e`, all exit 0: qa_408 27/0, qa_406 16/0, qa_404 19/0, qa_402 21/0, qa_396 23/0, qa_392 21/0, qa_388 20/0, qa_386 25/0 on the first run (`puff_hint_drawn_ms=1505`), qa_382 20/0, qa_380 12/0. |
| Smokes | **PASS** | Own runs all exit 0: slice 20/0, opening 48/0, narration_lifecycle 15/0, honey `PASS`, island_hours 288/0, adventure 140/0, narration 6/0, opening_quiet 6/0. |
| Own clean-tree suite | **PASS** | On clean `2ed3b6e`: **tree=clean, 76 entries / 3,461 PASS / 0 FAIL / exit 0 / SUITE PASSED** (summary 2026-12-18 16:56:07 UTC), console 76 `ok` / 0 `FAIL`, per-log counts identical to `build/qa/408` (0 diffs), `quest_campaign` 214/0 with no hang, `version_stamp` 9/0 at 11.72, `game_feel` 43/0, `reachability` 128/0, `voice_channel` 8/0, `guard_fixture` expected exit 1 / 2 failures. |
| 11.72 seal, zip, pack | **PASS** | EXE, `BUILD.txt`, `SHA256SUMS`, zip sha256 `12bd72e8…` and `godot/VERSION` unchanged; seal 20 files, `sha256sum -c` 19/19 OK exit 0, `seal_check` exit 0 `SEAL LOGS OK`; zip 20 entries match the seal folder, 0 `qa`/`test`/`tools` entries; pack 2,200 entries, 0 bad MD5, 0 tests, 0 tools, 22 pre-existing `world/qa_*` entries, 0 entries for `qa_408_parked_clip_guard` (or 406/404/402/396/392 probes), and `world/meadow.gdc` has no `_parked_story_waits`/`parked_story_waits`/`_leafwhisk_story_waits`/`SPEECH408` (still `SPEECH388`). |
| Record `docs/qa/408-parked-clip-guard.md` | **PASS WITH CORRECTIONS** | All measurements, regression/smoke tables, suite summary and seal rows match the code and the logs on disk. Five statements were corrected docs-only (§8): the arc gate on the `_queue_or_record` story-park extension, the puff-hint history list (404 passed at 1546 ms; 1496 ms was the 405 audit), the earlier dirty-run evidence, the unused `_leafwhisk_story_waits()` wrapper, and the WAIT/382 finish-guard note plus probe limits. |

**Verdict: PASS WITH CORRECTIONS.** Piece 408 replaces the Leafwhisk-only
pending-slot check with the general `_parked_story_waits()` state exactly as
briefed, without cutting the playing clip or clearing the parked story line in
any path checked. The probe fails on clean `e24d1a3` (10 failures) and passes
on `2ed3b6e` (27/0), all regressions and smokes pass, the own clean-tree suite
is 3,461 PASS / 0 FAIL / exit 0 on a clean tree, and the sealed 11.72 build,
zip and pack are untouched. Five docs-only corrections were made in the 408
record. No runtime defect was found in the 408 change.

## 1. Scope `e24d1a3..2ed3b6e`

`git diff --numstat e24d1a3..2ed3b6e` = **6 files, 861+/18−**:

| Commit | Files | What |
| --- | --- | --- |
| `1b296de` (3 files, 565+/17−) | `godot/world/meadow.gd` 33+/17−, `godot/tools/qa/qa_408_parked_clip_guard.gd` 531+ + `.uid` 1+ | Runtime guard, new probe. |
| `319c0e0` (3 files, 272+/1−) | `docs/qa/408-parked-clip-guard.md` 267+, `HANDOFF.md` 2+, `MISSION_STATE.md` 4+/1− | Record. |
| `2ed3b6e` (3 files, 31+/5−) | `docs/qa/408-parked-clip-guard.md` +26/−3, `HANDOFF.md` 1+/1−, `MISSION_STATE.md` 1+/1− | Clean-tree suite note. |

Runtime is `godot/world/meadow.gd` only. `git diff e24d1a3..2ed3b6e --
godot/VERSION godot/project.godot` is empty; version is still
`godot-alpha.11.72`. No test, existing probe, asset, script or tool is touched.
`qa_408` is new and not referenced by `godot/tools/qa/run_suite.sh` or
`godot/tools/qa/windows/qa.ps1` (grep 0 matches).

## 2. `meadow.gd` diff read against the brief

The diff has five hunks (`_speak` comment + guard, `_record` park condition and
drop guard, two helpers, `_queue_or_record` drop guard and park term).

1. New helpers, byte-for-byte as quoted in the record:
```gdscript
func _parked_story_waits() -> bool:
	if not voice.playing or _is_story_clip(_voice_stream_id()):
		return false
	if not (queued_recording is Array) or queued_recording.is_empty():
		return false
	return _is_story_clip(str(queued_recording[0]))

func _parked_story_waits_reason() -> String:
	return "leafwhisk_story_waits" if _is_leafwhisk_clip(_voice_stream_id()) else "parked_story_waits"
```
`_leafwhisk_story_waits()` is now `_parked_story_waits() and
_is_leafwhisk_clip(_voice_stream_id())`. It has **no callers** in tracked code
after 408 (grep: only its definition); the three guards call
`_parked_story_waits()` directly. Dead but harmless; the record's "thin
wrapper" is true but did not say it is unused (corrected, §8).

2. `_speak`: inside `if not force and clip != null and voice.playing:` a
non-story incoming clip is dropped with `_parked_story_waits_reason()` when
`_parked_story_waits()` is true, before `if not force: queued_recording = []`.
The 406 story-line guard below it is unchanged. Callers: `station.narrated`
(`meadow.gd:284`), the two `MOSSY_FACT` sites (`324`, `2587`, gated
`if not _opening_arc()`), and `_record` (`1380`). Only `station.narrated`
reaches `_speak` directly in the armed arc; its clips are lesson AudioStreams
(never null). A null-clip call still skips the guard, but `_record` drops
empty-clip lines in the parked state before `_speak`, and no direct caller
passes null. Same as 406/407.

3. `_record`: the story-park condition now also parks when
`_parked_story_waits()` is true (no arc gate), so a newer story line arriving
while any non-story clip plays with a parked story replaces the parked line in
the one slot (`_park_story_line`, existing `SPEECH388 park` / `drop ...
why=story_waits` logs) instead of cutting the clip. Then a non-story line
(any policy, FORCE included; no `force` check) is dropped with
`_parked_story_waits_reason()` and returns before `_speak`. WAIT lines still
queue in the early WAIT branch (`line_queue.append`), unchanged.

4. `_queue_or_record`: with `voice.playing`, a non-story non-WAIT line is
dropped with the same reason when `_parked_story_waits()` (no arc gate). Inside
`if _opening_speech_protected():` the story branch now also parks when
`_parked_story_waits()` (so a story line in the armed arc replaces).
**Outside** the protected arc the story branch is skipped as before and the
line is appended to `line_queue` (measured, §6 case K: parked
`opening-lantern-words` plays whole, then the queued `moss-light-meadow` plays
whole gap 0). The record's unqualified "A story line arriving in that state
parks" and "No arc gate" overstate this one branch (corrected, §8); the drop
guards have no gate, the `_queue_or_record` park extension is protected-arc
only, and `_record`'s park extension has no gate.

5. `_finish_recording`, `_park_story_line`, `_note_speech_drop`,
`_defer_opening_line`, `_on_island_narrated`, `_on_spark_hint`,
`_on_rescue_hint`, `_is_story_clip` and classification are unchanged.

Paths the generalisation newly intercepts (all intended by the brief): a
non-story line of any kind (`_record`: market, station lesson through
`island.narrated`, workshop, garden, sun-clock, sky-writer, star-finale, quest
guide, MOSSY_FACT via `island.narrated`; `_queue_or_record`: opening cues; direct
`_speak`: shape station, MOSSY_FACT outside the arc) while a non-story clip
plays with a story line parked behind it. The natural producer of that state is
the existing zone lantern owner defer (`_defer_opening_line`) while a non-story
opening hint plays (`opening-spark-hint`), and Leafwhisk anywhere; no other
out-of-arc producer exists (code read agrees with the record).

## 3. Probe `godot/tools/qa/qa_408_parked_clip_guard.gd`

Read: extends `SceneTree` directly (no `qa_base` script-error guard),
instantiates the meadow on a fresh `user://qa-408-<ticks>` save, `_enter()`
(real Play/Enter), `_protect_handoff(600.0)`, then `_parked_case` (arc hint +
parked moss + market), `_replace_case` (arc hint + parked moss + `_record`
words + market), `_leafwhisk_case` (arc), sets
`progress.story["star-lantern-lit"] = true`, then `_parked_case` with
`seed_parked = true` (outside arc; `queued_recording = MOSS_LINE.duplicate()`)
and `_leafwhisk_case` (outside arc). Prints `SPEECH408`, `MEASURE408`,
PASS/FAIL and `QA qa_408: N check(s), M failure(s)`; quits 1 on failure.

Checks (27): 2 setup (arc armed through Play/Enter; classification of the spark
hint, market line and Leafwhisk as non-story and moss/words as story), 5 per
parked case (clip whole and keeps channel; story parked depth 1, `line_queue`
0; later line dropped and parked story kept; parked story starts after the clip
ends gap −20..700 ms and plays whole; max depth 1 and `max_line_queue` 0), 4
for replace (clip whole; newer replaces older depth 1, older never starts;
later line dropped and replacement kept; replacement whole after the clip), 5
per Leafwhisk case, 1 arc-end check. Whole rule
`shown_ms >= clip_len_ms - 180`. Honest: the checked conditions are the failure
modes; no assertion is weakened or skipped.

Own runs (headless, Dummy audio, `--qa-no-focus-pause`; clean detached worktree
at `e24d1a3` in `%TEMP%/starlight409old`, probe copied in identical, `--import`
exit 0, worktree removed after; logs `409-work/old/`, `409-work/new/`,
`409-work/regress/probe408/`):

| | Old `e24d1a3` | New `2ed3b6e` (my run / regress run) | Record (old / new) |
| --- | --- | --- | --- |
| Totals | **27 checks / 10 failures / exit 1 / 33 s / stderr 0 B** | **27 / 0 / exit 0 / 47 s / 0 B** (regress 27/0, 48 s, 0 B) | 27/10/1 / 27/0/0 |
| Arc hint + parked moss + market | Hint **cut 810/3504**; parked cleared depth 0; market started; moss never started | Hint whole **3442/3504**; parked kept depth 1; market dropped `why=parked_story_waits`; moss gap 0 whole **3441/3431** | 806/3504 / 3458/3504, 3435/3431 |
| Arc replace | Hint **cut 1206/3504**; slot cleared; words whole 5354/5340 | Hint whole **3517/3504**; pending `opening-lantern-words` depth 1; older never starts; market dropped; words gap 0 whole **5389/5340** | 1208/3504 / 3525/3504, 5389/5340 |
| Arc Leafwhisk | Passes: 4181/4111, parked 5388/5340 | Passes: **4173/4111**, parked **5390/5340** | 4176/4111, 5387/5340 / 4173/4111, 5390/5340 |
| Outside hint (seeded) | Hint **cut 807/3504**; parked cleared; market started | Hint whole **3465/3504**; parked kept; market dropped `why=parked_story_waits`; moss gap 0 whole **3433/3431** | 806/3504 / 3465/3504, 3435/3431 |
| Outside Leafwhisk | Passes: 4127/4111, parked 5387/5340 | Passes: **4182/4111**, parked **5382/5340** | 4120/4111, 5390/5340 / 4165/4111, 5389/5340 |

Old failures (10): arc hint 3, arc replace 4, outside hint 3; setup, both
Leafwhisk cases and arc-end pass on both. Old drop/park lines match the
record's description (the replace case's market line dropped against
`opening-lantern-words` with `why=non_story_cuts_story`). New drop/park lines
match the record's nine lines exactly. Record numbers match its logs on disk
(`408-work/old/probe.log`, `new/probe.log`, `regress/probe408/probe.log`) and my
re-runs within run variance.

Probe limits: headless, Dummy audio, five clip ids plus the market line; shown
ms are wall-clock. Outside-arc `opening-spark-hint` state is seeded in the
pending slot (disclosed). The probe covers `_record` for the replace case only;
it has no WAIT, FORCE, direct `_speak`, `_queue_or_record` or carve-out case
(own checks §6 cover those). Cosmetic: the Classification PASS label prints
`call-site-648cb2db` in both the non-story and the story group; the assertion
itself is `not _is_story_clip(WHISK_CLIP)`. No `qa_base` error guard; not in
the suite.

## 4. Regressions and smokes on `2ed3b6e` (own runs)

Scripts `409-work/tools/run_regress409.ps1` and `run_smokes409.ps1`
(1920×1050 windowed with `STARLIGHT_QA_GRABBER=0`, Dummy audio,
`--qa-no-focus-pause`; `qa_408`, `qa_406`, `qa_404`, `qa_402`, `qa_396`,
`qa_392` headless). Logs `409-work/regress/`, `409-work/smokes/`.

| Run | Own result | Time | Notes |
| --- | --- | ---: | --- |
| `qa_408_parked_clip_guard.gd` | 27 / 0, exit 0, stderr 0 B | 48 s | §3 |
| `qa_406_story_gaps.gd` | 16 / 0, exit 0, stderr 0 B | 28 s | unchanged |
| `qa_404_story_protection.gd` | 19 / 0, exit 0, stderr 0 B | 36 s | unchanged |
| `qa_402_story_outside_arc.gd` | 21 / 0, exit 0, stderr 133 B | 43 s | unchanged |
| `qa_396_story_vs_story.gd` | 23 / 0, exit 0, stderr 133 B | 60 s | unchanged |
| `qa_392_opening_speech.gd` | 21 / 0, exit 0, stderr 0 B | 51 s | unchanged |
| `qa_388_grove_speech.gd` | 20 / 0, exit 0, stderr 0 B | 57 s | arrival 34.88 s, `story-grove-arrive` 6209/6169, take delay 0.75, wick 7098/5767, queue max 1 |
| `qa_386_flow.gd` (first run) | 25 / 0, exit 0, stderr 0 B | 110 s | `puff_hint_drawn_ms=1505`, `dead_max_s=6.18`, `dead_stretches=2`, `captions=8` |
| `qa_382_speech_order.gd` | 20 / 0, exit 0, stderr 0 B | 61 s | `a_lantern_shown_ms=3456` |
| `qa_380_flow.gd` | 12 / 0, exit 0, stderr 0 B | 55 s | unchanged |

`qa_386` passed on my first run (1505 ms). The record's first run failed at
1499 ms and its rerun passed at 1530 ms; still marginal (threshold 1500 ms).

| Smoke | Own result | Time | stderr bytes |
| --- | --- | ---: | ---: |
| `slice_smoke` | 20 PASS / 0 FAIL, exit 0 | 18 s | 133 |
| `opening_smoke` | 48 / 0, exit 0 | 6 s | 0 |
| `narration_lifecycle_smoke` | 15 / 0, exit 0 | 13 s | 133 |
| `honey_personality_smoke` | `QA honey_personality: PASS`, exit 0 | 5 s | 250 |
| `island_hours_smoke` | 288 / 0, exit 0 | 23 s | 1,168 |
| `adventure_smoke` | 140 / 0, exit 0 | 50 s | 0 |
| `narration_smoke` | 6 / 0, exit 0 | 20 s | 0 |
| `opening_quiet_smoke` | 6 / 0, exit 0 | 7 s | 250 |

The 133–250 B stderr is the intermittent exit teardown leak; 1,168 B on
`island_hours_smoke` is the existing LandmarkArt warning. All exit 0.

## 5. Own clean-tree suite

`powershell.exe -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/409` on clean committed `2ed3b6e`
(console `409-work/suite-console.log`, runner exit 0 in
`409-work/suite-exit.txt`):

```text
suite run 2026-12-18 16:56:07 UTC
commit=2ed3b6ee146b53e4cc60594667cff1e2c1452c64
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Gate folder `godot/build/qa/409/`: 76 `*.log` + `suite-summary.txt`; 3,461
`^PASS`, 0 `^FAIL`; console 76 `ok`, 0 `FAIL`; per-log PASS/FAIL counts
identical to `build/qa/408` (0 diffs). Key logs: `version_stamp` 9/0 at
`godot-alpha.11.72`, `game_feel` 43/0, `reachability` 128/0, `voice_channel`
8/0, `quest_campaign` 214/0 (`Quest campaign smoke: 0 failure(s)`, no hang),
`slice` 20/0, `guard_fixture` expected loud crash (exit 1, 2 failures in its
own run, console `ok guard_fixture (expected loud crash: exit=1 failures=2)`).
`git status --porcelain` empty before and after.

## 6. Own extra edge checks of the rule

Custom probes in gitignored `409-work/tools/` (`probe409_extra.gd`, headless
Dummy audio, exit 0, stderr 0 B, log
`409-work/regress/probe409_extra/probe.log`; `probe409_wait.gd` 33 s, exit 0,
log `probe409_wait.log`).

| Case | Result |
| --- | --- |
| A. Arc armed, hint plays, **no** parked story, market line at 300 ms | Hint **cut 305/3504 ms**, market plays whole 4371/4412 ms, pending empty. Unchanged non-story vs non-story rule. |
| B. Arc armed, hint plays, **no** parked story, story line at 300 ms | Hint **cut 302/3504 ms**, `opening-lantern-words` whole 5340/5340 ms. Unchanged 404/406 rule. |
| C. Arc armed, hint + parked moss, `_queue_or_record` non-story cue `opening-lantern-grove` at 800 ms | Cue **dropped** (`why=parked_story_waits`), hint whole 3499/3504, parked kept depth 1, moss gap 0 whole 3435/3431, `line_queue` 0. |
| D. Arc armed, hint + parked moss, `_queue_or_record` story `opening-lantern-words` at 800 ms | **Replaces** parked moss in the slot (`SPEECH388 park`, moss dropped `why=story_waits`); hint whole 3518/3504, moss never starts, words gap 0 whole 5387/5340, `line_queue` 0. Covers the new `_queue_or_record` park term. |
| E. Arc armed, hint + parked moss, WAIT market line at 800 ms | **Queued** (`line_queue` 1, no drop line), hint whole 3484/3504, parked kept, moss gap 0 whole 3436/3431. The WAIT line is still in `line_queue` after moss ends (33 s rerun: `lq=1`, `arc=true ready=false opening_voice=true`): the existing 382 finish guard holds any `line_queue` line after an opening voice clip ends while the arc is not ready (same guard 393 recorded for WAIT behind `opening-lantern-words`; not new to 408). |
| F. Arc armed, hint + parked moss, FORCE market line at 800 ms | **Dropped** (`why=parked_story_waits`), hint whole 3460/3504, moss gap 0 whole 3434/3431. Trade-off as briefed. |
| G. Arc armed, hint + parked moss, direct `station.narrated` at 800 ms | **Dropped** (`why=parked_story_waits`), hint whole 3532/3504, moss gap 0 whole 3436/3431. Direct `_speak` path covered. |
| H. Arc armed, `story-open-four` plays, direct `station.narrated` at 300 ms | Story whole 2923/2889, station line **dropped** (`why=non_story_cuts_story`). 406 gap-1 trade-off kept. |
| I. Direct `_begin_play()` carve-out (`arc=true protected=false play_started_ms=0`), hint + parked moss + market line | Hint whole 3513/3504, parked kept, market **dropped** (`why=parked_story_waits`), moss gap 0 whole 3434/3431. The parked guard has no arc gate. |
| J. Same carve-out, `story-open-four` + `station.narrated` at 300 ms | Story **cut 305/2889 ms**, station line whole 4381/4412. Old gap-1 policy kept in the carve-out. |
| K. Outside arc, Leafwhisk + parked `opening-lantern-words` + `_queue_or_record` story `moss-light-meadow` at 800 ms | Leafwhisk whole; parked kept; line goes to `line_queue` (1), **not** replace; words gap 0 whole 5388/5340, then moss gap 0 whole 3444/3431. The `_queue_or_record` story-park term is protected-arc only (pre-existing 406 shape; not produced by normal play). |
| L. Outside arc, Leafwhisk + parked words + `_queue_or_record` non-story cue `meadow-return-hint` | Cue **dropped** (`why=leafwhisk_story_waits`), leafwhisk whole, parked kept, words whole 5396/5340, `line_queue` 0. |
| M. Outside arc, Leafwhisk + parked words + direct `station.narrated` | **Dropped** (`why=leafwhisk_story_waits`), leafwhisk whole, parked kept, words whole 5388/5340. |

No new park, no stuck park, no lost parked line in any path: every drop returns
before `_speak`'s pending clear and `_finish_recording` is unchanged.

## 7. 11.72 seal, zip and pack (own checks)

| File | Measured sha256 | Result |
| --- | --- | --- |
| `godot/build/windows-11.72-final/StarlightHollow.exe` | `73374f8b6bb0919bf39a18daffd38bd01cf8d51219e52e58afbb7012eeff3ab3` | unchanged |
| `SHA256SUMS` | `1d4467c6b3e1f2573ccf5473327e3a7a6d57e6413b1e2523ec9893bbbf24a902` | unchanged |
| `BUILD.txt` | `1ad2e1ed7532fd866e6d729d4d0bd868e3c8f2b76365c2a4e95990185caddc91` | unchanged |
| `godot/build/StarlightHollow-ally-11.72.zip` | `12bd72e85825b48fdeada388bc0e33f2eeb9798ac9cf267d98ab3322eb1a7dba` | unchanged (matches brief) |
| `godot/VERSION` | `30889b7ae383e450f6157b1849b878cf84ffe5796b770f5f7670076a4697a194` (`godot-alpha.11.72`) | unchanged |

- Seal folder 20 files; `sha256sum -c SHA256SUMS` 19/19 OK exit 0;
  `seal_check.ps1 -Seal godot/build/windows-11.72-final` exit 0 `SEAL LOGS OK`;
  `seal-before.txt` vs `seal-after.txt` and `hashes-before.txt` vs
  `hashes-after.txt` diff empty; the seal and zip were only read.
- Zip: 135,672,870 B, 20 entries, names match the seal folder, 0
  `qa`/`test`/`tool`/`408`/`407` entries.
- Pack (own parser `409-work/tools/pack409.ts` on the sealed EXE, log
  `409-work/pack409.log`): header at 109,175,808, 2,200 entries, 0 bad MD5;
  0 `tests/` entries, 0 `tools/` entries, 0 entries for
  `qa_408_parked_clip_guard`, `qa_406_story_gaps`, `qa_404_story_protection`,
  `qa_402_story_outside_arc`, `qa_396_story_vs_story` or
  `qa_392_opening_speech`; the 22 `qa_*` entries are the pre-existing
  `world/qa_*` scripts. `world/meadow.gdc` 107,278 B (md5
  `17a54fd066209f46c7ab698ef1af4f2c`) decompresses to 328,280 B with no
  `_parked_story_waits`, `parked_story_waits`, `_leafwhisk_story_waits`,
  `leafwhisk_story_waits` or `SPEECH408`, and still with `SPEECH388`,
  `non_story_cuts_story`, `owner_slot_full_story`: the sealed pack carries
  neither 406 nor 408. Direct string scans of the EXE: 0 hits for all the
  above names plus `qa_base.gd`, `SPEECH406`, `res://tools/qa`, `res://tests`.

## 8. Record `docs/qa/408-parked-clip-guard.md`: what matched and what was corrected

Checked against the code and the logs on disk (`408-work/old/`, `new/`,
`regress/`, `smokes/`, `seal-*.txt`, `suite-console*.log`, `build/qa/408/`):
every number in §4–§8 matches its log (probe old/new and regress timings,
regression and smoke tables, the `qa_386` 1499 ms first run and 1530 ms rerun,
the `qa_388` 6184/6169 story, `qa_382` 3453 ms, clean suite summary
`319c0e0` tree=clean 76/3,461/0/exit 0, seal hashes and
`seal-before-all.txt` vs `seal-final-all.txt` diff empty). The helper code
quoted in §2 matches the file exactly.

The following were wrong, overstated or incomplete and were corrected
docs-only in `docs/qa/408-parked-clip-guard.md`:

1. **§2 `_queue_or_record` bullet and §3 "No arc gate" bullet** — the claim
   that a story line arriving in the parked state parks and that the new check
   has no arc gate is true for the drop guards in `_speak`, `_record` and
   `_queue_or_record` and for the `_record` park extension, but the
   `_queue_or_record` park extension sits inside `if _opening_speech_protected():`.
   Outside the protected arc `_queue_or_record` queues a story line in
   `line_queue` instead of replacing (own case K: parked words plays whole,
   then moss plays whole gap 0; pre-existing 406 shape, no normal-play producer).
   Both sections now say so.
2. **§5 puff-hint history** — "404 (1496 ms)" is wrong: 404's own run passed at
   1546 ms (`404-work/regress/probe386/probe.log`; record 1544 ms); 1496 ms
   was the 405 audit's first run (`405-work/regress/probe386/probe.log`). 400's
   1499 ms is on disk (`build/qa/386/flow-400/flow.log`). Sentence corrected.
3. **§7 earlier-run evidence** — `408-work/suite-console.log` is the earlier
   run's console (mtime 16:10:41 UTC, before commit `319c0e0` at 16:11:27 UTC)
   but it is byte-identical to `suite-console-clean.log` and carries no tree
   status; the earlier `suite-summary.txt` with `tree=dirty` was overwritten
   by the clean rerun. The paragraph now says the dirty state itself is not on
   disk and cites the console timestamp as the evidence of the earlier run.
4. **§2 `_leafwhisk_story_waits()`** — described as a wrapper; it is now
   unused in tracked code (only its definition remains). Noted.
5. **§9 WAIT and probe limits** — added that a WAIT line queued in the new
   armed-arc state stays in `line_queue` after the parked zone lantern owner
   line ends by the existing 382 finish guard (own 33 s check; same guard 393
   recorded), and that the probe covers the replace case through `_record`
   only and has a cosmetic Classification label typo (`call-site-648cb2db`
   printed in both groups while asserted non-story).

All other statements in the 408 record, the 408 entries in `HANDOFF.md` and
`MISSION_STATE.md` were checked and carry no false numbers; those entries were
left as written and this audit adds its own checkpoint above them.

## 9. Proven, claimed, false, open

**Proven by this audit (own measurements and code read):**
- `_parked_story_waits()` shape and reason; all three guards drop a later
  non-story line with `parked_story_waits` (Leafwhisk keeps
  `leafwhisk_story_waits`) without cutting the clip or clearing the parked
  story line; hint/Leafwhisk whole, parked story whole gap 0–10 ms.
- `_record` and armed-arc `_queue_or_record` story lines replace the parked
  line in the one slot; older never starts; max depth 1, `line_queue` 0
  (qa_408 + own D).
- WAIT lines queue and do not cut or clear (own E); FORCE non-story lines are
  dropped in the state (own F); direct `_speak` dropped (own G, M); shape
  station still dropped during a playing story in the armed arc (own H);
  pre-Play / direct-`_begin_play()` carve-out keeps the old gap-1 policy (own
  J) and the parked guard applies there (own I, qa_408 outside arc).
- Non-story clip with no parked story is still cut by a non-story line (own A)
  and by a story line (own B).
- Probe old clean `e24d1a3` 27/10/exit 1, HEAD 27/0/exit 0, stderr 0 B; all 10
  regressions and 8 smokes exit 0; own clean-tree suite 76 entries / 3,461
  PASS / 0 FAIL / exit 0 / tree=clean / `commit=2ed3b6e` / SUITE PASSED.
- 11.72 seal, zip and pack unchanged; no 408 (or 406) code, probe or string in
  the pack or EXE.

**Claimed by 408 and confirmed:** probe numbers, regression/smoke tables,
clean-tree suite summary, seal/zip rows, helper code, drop/park log lines.

**False or overstated in the 408 record (all corrected docs-only, §8):**
- "A story line arriving in that state parks" / "No arc gate" for
  `_queue_or_record` outside the protected arc (§2/§3).
- "404 (1496 ms)" in the puff-hint history (§5).
- Earlier dirty-run evidence pointing at the console log (§7).
- `_leafwhisk_story_waits()` described as a wrapper with no note that it is
  unused (§2).
- Missing WAIT/382 hold note and probe limits (§9).

**Still open (none caused by 408; not fixed):**
- Outside the protected arc, `_queue_or_record` queues a story line instead of
  replacing a parked one (own K; pre-existing 406 shape; not produced by normal
  play today).
- A WAIT line queued in the armed-arc parked state is held in `line_queue`
  after the parked zone lantern owner line ends by the existing 382 finish
  guard (own E/33 s check; same as 393's WAIT-behind-`opening-lantern-words`
  finding).
- 404/406 trade-offs by brief: shape station voice silent during a playing
  story in the armed arc (own H); FORCE non-story find lines dropped in the
  parked state (own F); a story line cuts a non-Leafwhisk non-story clip with
  no parked story (own B); carve-out keeps the old gap-1 policy (own J).
- Pre-existing `quest_campaign_smoke` Words pickup timing sensitivity (did not
  hang in this run, 214/0; unchanged, not patched) and the marginal `qa_386`
  puff-hint check (408 first run 1499 fail / rerun 1530; 409 first run 1505;
  threshold 1500 ms).
- Probe limits: headless, Dummy audio, `SceneTree` direct (no `qa_base`
  guard), not in the suite, outside-arc state seeded, replace through `_record`
  only, cosmetic Classification label typo.
- Intermittent exit teardown leak 133–1,168 B stderr in probes/smokes, exit 0;
  not fixed.
- No child or human playtest, no voice listening, no controller/touch/ROG Ally
  hardware run, no export or rebuild; the sealed 11.72 pack does not carry 408.

## 10. Files changed by this audit

- `docs/qa/409-audit.md` (new).
- `docs/qa/408-parked-clip-guard.md` (docs-only corrections, §8 above).
- `HANDOFF.md`, `MISSION_STATE.md` (409 checkpoint).
