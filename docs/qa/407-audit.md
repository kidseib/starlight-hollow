# 407 — independent audit of piece 406

Date: 18 December 2026
Branch: `godot-development`
Start HEAD = origin: `39f8f9324a54122111dfa45a85cf29c92b944269` (`39f8f93`, tree clean),
version `godot-alpha.11.72`.
Audited: piece 406 — `448288a..39f8f93`: code commit
`ded259774470c71773f0aead8721fd6472aa63c1` (`ded2597`), test commit
`43d22a4` (`406: wait for the opening story lines before the slice shape
station checks`), record commits `b95c104` and `39f8f93` (`docs/qa/406-story-gaps.md`,
`HANDOFF.md`, `MISSION_STATE.md`).

No runtime, test, probe, version, export or seal/zip file was changed by this
audit; the only repository changes are docs.

## Verdicts

| Area | Verdict | Summary |
| --- | --- | --- |
| Scope | **PASS** | `448288a..39f8f93` = 8 files, 760+/10− (`ded2597` 4 files 439+/9−, `43d22a4` 1 file 8+, `b95c104` + `39f8f93` docs only). Runtime is `godot/world/meadow.gd` only (40+/9−, 49 changed lines). `godot/tests/narration_smoke.gd` 8+ and `godot/tests/slice_smoke.gd` 8+ are wait-only. No asset, `godot/VERSION` or `godot/project.godot` change. |
| Gap 1 (direct `_speak` in the armed arc) | **PASS** | `_speak` now runs the non-story guard inside the armed arc when `_opening_speech_protected()` is true, drops with `why=non_story_cuts_story` before the pending clear, and keeps the pre-Play / direct-`_begin_play()` carve-out (own measure: carve-out station line still cuts `story-open-four` at 304/2889 ms). `station.narrated` is the only direct `_speak` caller in the arc; both `MOSSY_FACT` calls are gated `if not _opening_arc()`. Own probe: story whole 2940/2889 ms, station line not started. |
| Gap 2 (Leafwhisk + parked story + later non-story line) | **PASS WITH OPEN GAP** | New `_leafwhisk_story_waits()` (Leafwhisk playing and `queued_recording[0]` a story clip). `_record` drops a non-story line after the story-park branch; `_speak` drops a direct non-story caller; `_queue_or_record` drops a non-story non-WAIT line (WAIT still queues). Leafwhisk plays whole, the parked story line stays in the one slot and plays whole 0–10 ms later; no new park, no stuck park. Own probe: Leafwhisk 4111/4111 ms (arc) and 4110/4111 ms (outside), parked story whole 5386/5340 and 5387/5340 ms; market line dropped. Own extra checks also pass the direct-`_speak` path, a WAIT line, and a FORCE line. Separate pre-existing gap remains open (story parked behind a non-Leafwhisk clip, §10). |
| Test edits | **PASS** | `narration_smoke.gd` and `slice_smoke.gd` add only a wait loop (up to 30 s for voice stopped and `line_queue`/`queued_recording` empty) before the unchanged checks. Diffs are 8+ each, no other line touched. Same checks and counts: `narration_smoke` 6 PASS / 0 FAIL, `slice_smoke` 20 PASS / 0 FAIL (20 PASS in 405 too). |
| Probe `qa_406_story_gaps.gd` | **PASS** | 16 checks (2 setup, 3 case A, 5 case B, 1 arc-end, 5 case C); honest, covers both gaps and the outside-arc case; not in `run_suite.sh`; extends `SceneTree` directly (no `qa_base` guard). Own clean `448288a` worktree: **16 checks / 8 failures / exit 1 / 9 s / stderr 0 B**. Own HEAD `39f8f93`: **16 / 0 / exit 0 / 29 s / stderr 0 B**. Record numbers match its logs and are within run variance of mine. |
| Regressions | **PASS** | Own runs all exit 0: qa_406 16/0, qa_404 19/0, qa_402 21/0, qa_396 23/0, qa_392 21/0, qa_388 20/0, qa_386 25/0 on the first run (puff hint 1610 ms), qa_382 20/0, qa_380 12/0. |
| Smokes | **PASS** | Own runs all exit 0: slice 20/0, opening 48/0, narration_lifecycle 15/0, honey `PASS`, island_hours 288/0, adventure 140/0, narration 6/0, opening_quiet 6/0. |
| Own clean-tree suite | **PASS** | On clean `39f8f93`: **tree=clean, 76 entries / 3,461 PASS / 0 FAIL / exit 0 / SUITE PASSED** (summary 2026-12-18 15:18:58 UTC), console 76 `ok` / 0 `FAIL`, per-log counts identical to `build/qa/406` (0 diffs), `quest_campaign` 214/0 with no hang. |
| 11.72 seal, zip, pack | **PASS** | EXE, `BUILD.txt`, `SHA256SUMS`, zip sha256 `12bd72e8…` and `godot/VERSION` unchanged before and after; seal 20 files, `sha256sum -c` 19/19 OK, `seal_check` exit 0 `SEAL LOGS OK`; zip 20 entries match the seal folder, 0 `qa`/`test`/`tools` entries; pack 2,200 entries, 0 bad MD5, 0 tests, 0 tools, 0 entries for `qa_406_story_gaps`, and `world/meadow.gdc` has no `_leafwhisk_story_waits`/`leafwhisk_story_waits`/`SPEECH406`. |
| Record `docs/qa/406-story-gaps.md` | **PASS WITH CORRECTIONS** | Rule descriptions, probe numbers, regression/smoke tables, suite summary and seal rows match the code and the logs on disk. Five statements were corrected docs-only (§9): wrong queue-order reason for dropping in gap 2, an overbroad "no other out-of-arc behaviour changed" sentence, the carve-out scope for gap 2, an earlier-run console path that was overwritten, and the `force` sentence for `_speak`. |

**Verdict: PASS WITH CORRECTIONS.** Piece 406 implements both briefed rules
correctly on every path checked, its two test edits are wait-only and honest,
its probe fails on clean `448288a` and passes on the change, all regressions and
smokes pass, the own clean-tree suite is 3,461 PASS / 0 FAIL / exit 0, and the
sealed 11.72 build and zip are untouched. Five docs-only corrections were made
in the 406 record. One pre-existing gap outside the 406 brief stays open: a
story line parked behind a non-Leafwhisk non-story clip can still be cleared by
a later non-story line (§10).

## 1. Scope `448288a..39f8f93`

`git diff --numstat 448288a..39f8f93` = **8 files, 760+/10−**:

| Commit | Files | What |
| --- | --- | --- |
| `ded2597` (4 files, 439+/9−) | `godot/world/meadow.gd` 40+/9−, `godot/tests/narration_smoke.gd` 8+, `godot/tools/qa/qa_406_story_gaps.gd` 390+ + `.uid` 1+ | Runtime gap 1 + gap 2, new probe, narration smoke wait. |
| `43d22a4` (1 file, 8+) | `godot/tests/slice_smoke.gd` 8+ | Wait-only fix for the forced `slice` conflict. |
| `b95c104` + `39f8f93` (3 files, 313+/1−) | `docs/qa/406-story-gaps.md` 304+, `HANDOFF.md` 4+, `MISSION_STATE.md` 5+/1− | Record only. |

Runtime is `godot/world/meadow.gd` only. `git diff 448288a..39f8f93 --
godot/VERSION godot/project.godot` is empty; version is still
`godot-alpha.11.72`. `git show --stat ded2597` = 4 files 439+/9−; `git show
--stat 43d22a4` = `slice_smoke.gd` 8+. Only `qa_406_story_gaps.gd` (+`.uid`)
is new; no existing probe was edited.

## 2. `meadow.gd` diff read against the brief

`git diff 448288a..39f8f93 -- godot/world/meadow.gd` has four hunks:

1. `_speak` guard (gap 1 + gap 2):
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
Both returns happen before `if not force: queued_recording = []`, so a parked
story line survives a dropped direct call. Inside the armed arc started through
the real Play/Enter step (`_opening_speech_protected()` true) a direct non-story
`_speak` no longer cuts a playing story line. Outside the arc the story-line
rule is as in 404. The pre-Play armed arc and a direct-`_begin_play()` harness
(`_opening_speech_protected()` false) keep the old gap-1 policy; own measure §7
case A shows `station.narrated` still cuts `story-open-four` at 304/2889 ms
there.

Callers: `_speak` is called from `station.narrated` (meadow.gd:284), the two
`MOSSY_FACT` sites (meadow.gd:324, 2571, both inside `if not _opening_arc():`),
and `_record` (meadow.gd:1379, which passes `force` for FORCE lines). All other
`narrated` signals connect to `_record` or `_on_island_narrated`
(`market`, `workshop`, `garden`, `sun_clock`, `sky_writer`, `star_finale`,
`island.narrated`); lesson stations emit through `island.narrated`. So the only
direct `_speak` caller reachable in the armed arc is the shape station.

2. New helper `_leafwhisk_story_waits()`:
```gdscript
func _leafwhisk_story_waits() -> bool:
    if not voice.playing or not _is_leafwhisk_clip(_voice_stream_id()):
        return false
    if not (queued_recording is Array) or queued_recording.is_empty():
        return false
    return _is_story_clip(str(queued_recording[0]))
```
It reads the one pending slot and never parks anything, so it cannot create a
park or an infinite wait: it is true only while Leafwhisk (`call-site-648cb2db`,
4,111 ms) is playing. It has no `_opening_arc()`/`_opening_speech_protected()`
gate, so gap 2 also applies in the pre-Play armed arc and in a direct-
`_begin_play()` harness (own measure §7 case B: Leafwhisk whole 4099/4111 ms,
parked story kept and whole 5381/5340 ms, market line dropped). The record's
§1/§10 now say so.

3. `_record`: after the story-park branch (a newer story line still parks and
replaces the older pending line) and before the 404 story drop guard:
```gdscript
if not _is_story_clip(parsed.clip) and _leafwhisk_story_waits():
    _note_speech_drop(parsed.clip, "leafwhisk_story_waits")
    return
```
No `force` check, so a FORCE non-story line is dropped too (matches 404's
`_record` rule for a playing story line). WAIT conversation lines still queue
in the early WAIT branch.

4. `_queue_or_record`: when `voice.playing` and `_leafwhisk_story_waits()` and
the incoming line is not a story line and not WAIT, it drops with
`leafwhisk_story_waits` and returns; a WAIT line still falls through to
`line_queue.append`.

Edge checks (own extra probe §7):

- **No forced drop of story lines:** the park branch still runs first in
  `_record`; `_speak` skips the whole guard for `force` (and only `_record`
  passes `force`), so story lines still park, never drop.
- **No lost parked line on the new paths:** every new branch returns before
  `_speak`'s `queued_recording = []`, and `_speak`'s `not force` clear is never
  reached from a dropped `_record` line.
- **No stuck park:** `_finish_recording` still drains `queued_recording` first;
  `_leafwhisk_story_waits()` turns false when Leafwhisk ends, so nothing new
  stays held.
- **Leafwhisk with no parked story:** unchanged; a later non-story line still
  cuts Leafwhisk (own measure §7 case F: cut 806/4111 ms, market whole
  4408/4412 ms).
- **WAIT line while Leafwhisk + parked story:** queues (`line_queue` 1), then
  plays after the parked story line (`wait_gap_ms=6`, whole 4465/4412 ms; §7
  case D), so it is not lost and does not delay the parked story.
- **Direct `_speak` outside the arc in the Leafwhisk state:** dropped (own
  measure §7 case C: `station.narrated` dropped, Leafwhisk whole 4174/4111 ms,
  parked story whole 5388/5340 ms). `qa_406` covers only the `_record` path
  there; this is one of the record corrections.
- **Trade-off:** a direct station/lesson line that meets a playing story line
  in the armed arc is dropped, not delayed. The shape station still sets its
  state and shows its visuals, but its prompt/praise/retry/hint voice is silent
  while a story line plays. This is the drop policy the brief chose.

## 3. Test edits: honest or not

- `godot/tests/narration_smoke.gd`: one hunk after `game._enter()`; a comment
  and a loop `while Time.get_ticks_msec() < deadline and (game.voice.playing or
  not game.line_queue.is_empty() or not game.queued_recording.is_empty()):
  await process_frame` (deadline 30 s), then `await _frames(2)`. The six checks
  and their calls are unchanged. Reason: after `_enter()` the opening story
  lines play, and the new gap-1 rule would drop the first `_speak` praise line
  if it were called while a story line still played. Own run: 6 PASS / 0 FAIL,
  exit 0.
- `godot/tests/slice_smoke.gd`: one hunk after the sunbeams collect; same wait
  loop on `meadow` before the station approach. No assertion changed, added or
  dropped; the 20 PASS checks are the same, and `PASS: Second miss plays
  triangle hint` is present. Reason: on `ded2597` the armed arc still played
  `story-open-three`, so the new gap-1 rule dropped `physical-prompt-…`,
  `encourage-…` and `physical-hint-…`, and the hint check failed. Own run:
  20 PASS / 0 FAIL, exit 0.
- Neither file touches runtime behaviour; both waits are bounded at 30 s so a
  broken build still fails instead of hanging. Counts: `build/qa/405/slice.log`
  20 PASS, own `slice_smoke` 20 PASS; `narration_smoke` 6 PASS.

## 4. Probe `godot/tools/qa/qa_406_story_gaps.gd`

Read: it extends `SceneTree` directly (no `qa_base`), instantiates the meadow on
a fresh `user://qa-406-<ticks>` save, calls `game._enter()` (real Play/Enter
step), `_protect_handoff(600.0)`, then case A (station line in the arc), case B
(Leafwhisk + parked story + later market line in the arc), sets
`progress.story["star-lantern-lit"] = true`, and case C (same Leafwhisk case
outside the arc). It prints `SPEECH406`, `MEASURE406`, PASS/FAIL and
`QA qa_406: N check(s), M failure(s)`, and quits 1 on any failure. `grep qa_406`
in `godot/tools/qa/run_suite.sh` and `qa.ps1` gives 0 matches.

Checks (16): 2 setup (arc armed; story/non-story classification of the four clip
ids), case A 3 (story whole and keeps the channel; station line never starts;
not parked or queued), each Leafwhisk case 5 (Leafwhisk whole; story parks depth
1 `line_queue` 0; later line dropped and parked story kept; parked story starts
after Leafwhisk ends and plays whole; max depth 1 and `max_line_queue` 0), plus
1 check that `star-lantern-lit` ends the arc and clears protection. Whole rule
`shown_ms >= clip_len_ms - 180`; parked gap accepted -20..700 ms.

Own runs (headless, Dummy audio, `--qa-no-focus-pause`):

Old: clean detached worktree at `448288a` in `%TEMP%/starlight407old` (import
exit 0, probe copied in identical, worktree removed after; logs
`407-work/old/`). New: committed `39f8f93` (`407-work/new/`, plus regression run
`407-work/regress/probe406/`).

| | Old `448288a` | New `39f8f93` | Record (old / new probe / new regress) |
| --- | --- | --- | --- |
| Totals | **16 checks / 8 failures / exit 1** | **16 / 0 / exit 0** | 16/8/1 / 16/0/0 |
| Time / stderr | 9 s / 0 B | 29 s / 0 B | 0 B all |
| Case A story | cut 303/2889 ms, channel `market-price-b886636c`, station line started | whole 2940/2889 ms, keeps channel, station line not started, pending empty depth 0 | 304/2889 / 2889/2889 / 2964/2889 |
| Case B Leafwhisk | cut 808/4111 ms, parked cleared depth 0, market started | whole 4111/4111 ms, parked depth 1, market dropped, parked gap 0 whole 5386/5340 ms, max depth 1 | 806/4111 / 4098/4111 / 4105/4111, gap 0, 5388/5340 |
| Case C Leafwhisk | cut 802/4111 ms, parked cleared depth 0, market started | whole 4110/4111 ms, parked depth 1, market dropped, parked gap 9 ms whole 5387/5340 ms, max depth 1 | 807/4111 / 4111/4111 / 4111/4111, gap 0, 5387–5389/5340 |

The old failures are: case A 2 (story cut, station line started) and case B/C 3
each (Leafwhisk cut, parked line cleared with market started, parked story
never started); the setup checks and the "parks behind Leafwhisk" check pass on
both. The record's probe numbers match its logs on disk
(`406-work/old/probe.log`, `406-work/new-probe.log`,
`406-work/regress/probe406/probe.log`) and my re-runs within run variance.

## 5. Regressions and smokes on `39f8f93` (own runs)

Regress script `407-work/tools/run_regress407.ps1` (1920×1050 windowed with
`STARLIGHT_QA_GRABBER=0`, Dummy audio, `--qa-no-focus-pause`; `qa_406`, `qa_404`,
`qa_402`, `qa_396`, `qa_392` headless). Logs `407-work/regress/`.

| Run | Own result | Time | Notes |
| --- | --- | ---: | --- |
| `qa_406_story_gaps.gd` | 16 / 0, exit 0, stderr 0 B | 27 s | §4 |
| `qa_404_story_protection.gd` | 19 / 0, exit 0, stderr 0 B | 37 s | unchanged |
| `qa_402_story_outside_arc.gd` | 21 / 0, exit 0, stderr 133 B | 45 s | unchanged |
| `qa_396_story_vs_story.gd` | 23 / 0, exit 0, stderr 133 B | 61 s | unchanged |
| `qa_392_opening_speech.gd` | 21 / 0, exit 0, stderr 0 B | 52 s | unchanged |
| `qa_388_grove_speech.gd` | 20 / 0, exit 0, stderr 0 B | 61 s | arrival 35.45 s, `story-grove-arrive` 6176/6169, take delay 0.58, wick 7238/5767, queue max 1 |
| `qa_386_flow.gd` (first run) | 25 / 0, exit 0, stderr 0 B | 114 s | `puff_hint_drawn_ms=1610`, `dead_max_s=6.18`, `dead_stretches=2`, `captions=8` |
| `qa_382_speech_order.gd` | 20 / 0, exit 0, stderr 0 B | 64 s | `a_lantern_shown_ms=3445`, `c_spark_shown_ms=5593` |
| `qa_380_flow.gd` | 12 / 0, exit 0, stderr 0 B | 59 s | unchanged |

`qa_386` passed on the first run here (1610 ms). The record's first run failed
at 1499 ms and its rerun passed at 1518 ms; the check is still marginal
(threshold 1500 ms; 400 saw 1499, 404 1544, 405 1496/1506; 407 1610).

Smokes (`407-work/tools/run_smokes407.ps1`, headless Dummy audio,
`adventure_smoke` adds `--fixed-fps 60`), logs `407-work/smokes/`, all exit 0:

| Smoke | Own result | Time | stderr bytes |
| --- | --- | ---: | ---: |
| `slice_smoke` | 20 PASS / 0 FAIL | 21 s | 133 |
| `opening_smoke` | 48 / 0 | 7 s | 250 |
| `narration_lifecycle_smoke` | 15 / 0 | 17 s | 0 |
| `honey_personality_smoke` | `QA honey_personality: PASS` | 6 s | 250 |
| `island_hours_smoke` | 288 / 0 | 23 s | 1,168 |
| `adventure_smoke` | 140 / 0 | 52 s | 0 |
| `narration_smoke` | 6 / 0 | 20 s | 0 |
| `opening_quiet_smoke` | 6 / 0 | 7 s | 0 |

The 133–250 B stderr is the intermittent exit teardown leak; 1,168 B on
`island_hours_smoke` is the existing LandmarkArt warning. All exit 0.

## 6. Own clean-tree suite

`powershell.exe -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/407` on committed clean `39f8f93`
(console `407-work/suite-console.log`, runner exit 0 in
`407-work/suite-exit.txt`):

```text
suite run 2026-12-18 15:18:58 UTC
commit=39f8f9324a54122111dfa45a85cf29c92b944269
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Gate folder `godot/build/qa/407/`: 76 `*.log` + `suite-summary.txt`; 3,461
`^PASS`, 0 `^FAIL`; console 76 `ok`, 0 `FAIL`; per-log PASS/FAIL counts
identical to `build/qa/406` (0 diffs). Key logs: `version_stamp` 9/0 at
`godot-alpha.11.72`, `game_feel` 43/0, `reachability` 128/0 (126/126, 214 s),
`voice_channel` 8/0, `quest_campaign` 214/0 (`0 failure(s)`), `slice` 20/0,
`guard_fixture` expected loud crash (2 PASS, exit 1 in its own run, console `ok
guard_fixture (expected loud crash: exit=1 failures=2)`). `quest_campaign` did
not hang in this run. `git status --porcelain` empty before and after.

## 7. Own extra checks of the rule edges

`407-work/tools/probe407_extra.gd` (not a tracked probe; headless Dummy audio,
exit 0, stderr 0 B; log `407-work/custom/probe407_extra.log`).

| Case | Result |
| --- | --- |
| Setup carve (`_begin_play()` directly) | `arc=true protected=false play_started_ms=0` |
| A. Carve-out, gap 1: `station.narrated` while `story-open-four` plays | Story **cut 304/2889 ms**, market line started and played whole 4412 ms. Old gap-1 policy kept in the carve-out. |
| B. Carve-out, gap 2: Leafwhisk + parked story + market line | Leafwhisk **whole 4099/4111 ms**, parked `opening-lantern-words` kept, market dropped, parked story whole 5381/5340 ms, `line_queue` 0. Gap 2 applies in the carve-out. |
| G. Armed arc, non-Leafwhisk parked story (`opening-spark-hint` plays, `island.narrated` zone lantern line defers, then market line) | Hint cut at **809/3504 ms**; `moss-light-meadow` was parked (`pending=moss-light-meadow`) and then **cleared** (`pending` empty), never started; market line started. Pre-existing gap outside the 406 brief (§10). |
| C. Outside arc, direct `station.narrated` while Leafwhisk + parked story | Dropped (`why=leafwhisk_story_waits`), Leafwhisk whole 4174/4111 ms, parked story whole 5388/5340 ms. |
| D. Outside arc, WAIT line while Leafwhisk + parked story | `line_queue_at_trigger=1`; Leafwhisk whole 4097/4111 ms, parked story whole 5375/5340 ms, WAIT market line starts 6 ms after the parked story ends and plays whole 4465/4412 ms; `line_queue` 0. |
| E. Outside arc, FORCE non-story line while Leafwhisk + parked story | Dropped, Leafwhisk whole 4106/4111 ms, parked story whole 5386/5340 ms, `line_queue` 0. |
| F. Outside arc, Leafwhisk with no parked story + market line | Leafwhisk cut at 806/4111 ms, market line whole 4408/4412 ms. Unchanged non-story vs non-story rule. |

## 8. 11.72 seal, zip and pack (own checks)

| File | Measured sha256 | Result |
| --- | --- | --- |
| `godot/build/windows-11.72-final/StarlightHollow.exe` | `73374f8b6bb0919bf39a18daffd38bd01cf8d51219e52e58afbb7012eeff3ab3` | unchanged |
| `SHA256SUMS` | `1d4467c6b3e1f2573ccf5473327e3a7a6d57e6413b1e2523ec9893bbbf24a902` | unchanged |
| `BUILD.txt` | `1ad2e1ed7532fd866e6d729d4d0bd868e3c8f2b76365c2a4e95990185caddc91` | unchanged |
| `godot/build/StarlightHollow-ally-11.72.zip` | `12bd72e85825b48fdeada388bc0e33f2eeb9798ac9cf267d98ab3322eb1a7dba` | unchanged (matches brief) |
| `godot/VERSION` | `30889b7ae383e450f6157b1849b878cf84ffe5796b770f5f7670076a4697a194` (`godot-alpha.11.72`) | unchanged |

- Seal folder 20 files; `sha256sum -c SHA256SUMS` 19/19 OK exit 0;
  `seal_check.ps1 -Seal godot/build/windows-11.72-final` exit 0 `SEAL LOGS OK`
  (headless 11,388 B, window 13,789 B, gl fallback 3,590 B, build console
  1,893 B, gate summary present). `seal-before.txt` vs `seal-after.txt` (sha256
  of every file in the seal folder, taken before and after all runs) diff
  empty; `hashes-before.txt` vs `hashes-after.txt` diff empty. The seal and zip
  were only read.
- Zip: 135,672,870 B, sha256 `12bd72e8…`, 20 entries, names match the seal
  folder exactly, 0 entries matching `qa`/`test`/`tools`.
- Pack (own parser on the sealed EXE, `407-work/tools/pack407.ts`): header at
  109,175,808, 2,200 entries, 0 bad MD5; `tests/` entries 0, `tools/` entries 0,
  0 entries for `qa_406_story_gaps`, `qa_404_story_protection`,
  `qa_402_story_outside_arc`, `qa_396_story_vs_story` or
  `qa_392_opening_speech`. The 22 `qa_*` entries are the pre-existing 11
  `world/qa_*.gd` scripts and their `.remap`/`.gdc` pairs. `world/meadow.gdc`
  107,278 B (md5 `17a54fd066209f46c7ab698ef1af4f2c`) decompresses to 328,280 B
  with no `_leafwhisk_story_waits`, `leafwhisk_story_waits` or `SPEECH406`, and
  still with `SPEECH388`: the sealed pack does not carry 406. Direct string
  scans of the EXE: 0 hits for `qa_406`, `qa_404`, `qa_402`, `qa_396`,
  `qa_392`, `qa_base.gd`, `qa_406_story_gaps`, `_leafwhisk_story_waits`,
  `leafwhisk_story_waits`, `SPEECH406`, `res://tools/qa`, `res://tests`.
- `run_suite.sh` has no reference to `qa_392`, `qa_396`, `qa_402`, `qa_404` or
  `qa_406`.

## 9. Record `docs/qa/406-story-gaps.md`: what matched and what was corrected

Checked against the code and the logs on disk (`406-work/old/probe.log`,
`new-probe.log`, `regress/`, `smokes/`, `slice-rerun/`, `slice-fixed/`,
`first-failed/`, `second-failed/`, `base_run/`, `quest_campaign_rerun/`,
`debug_campaign.log`, `seal-before/after.txt`, `build/qa/406/`): every number in
§3–§9 matches its log, including the old/new Leafwhisk and story timings, the
regression and smoke tables, the `qa_386` 1499 ms first run and 1518 ms rerun,
the `slice` failure on `ded2597` (3,460 PASS, exit 1, 19 PASS vs 20 PASS), the
final suite summary (`43d22a4`, tree clean, 76/3,461/0/exit 0), the instrumented
`quest_campaign` run (214 PASS / 0 FAIL, `debug_campaign.log`) and the seal
hashes. The following statements were wrong or overstated and were corrected
docs-only in `docs/qa/406-story-gaps.md`:

1. **§2 gap-2 reason ("Queuing it in `line_queue` would make the parked story
   line wait behind an unrelated line")** — false given `_finish_recording`,
   which drains `queued_recording` before `line_queue`: a queued line would play
   after the parked story line, not before it. The sentence now says queuing
   would not delay the parked story line but would keep an unrelated line and
   play it late after the parked story line. The drop decision stands.
2. **§3 last sentence ("No other out-of-arc behaviour changed")** — overstated.
   Outside the arc the new gap-2 guards in `_speak` and `_queue_or_record` are
   new behaviour in the Leafwhisk + parked-story state (`why=leafwhisk_story_waits`);
   only the story-line drop rule for direct `_speak` callers is unchanged from
   404. `qa_406` exercises the `_record` path outside the arc (own case C covers
   the direct-`_speak` path). Corrected.
3. **§1 and §10 carve-out** — the carve-out covers only the gap-1 story-line
   guard in `_speak`. The gap-2 guards have no `_opening_speech_protected()` /
   `_opening_arc()` gate, so they also apply in the pre-Play armed arc and in a
   direct-`_begin_play()` harness (own case B measured it). Both sections now
   say so.
4. **§8 earlier-run console reference** — `406-work/suite-console.log` was
   overwritten by the final passing run and no longer holds the earlier run's
   console output; the earlier "75 entries ok, `FAIL slice`" line is not on
   disk. The preserved evidence is `406-work/second-failed/suite-summary.txt`
   (exit 1, one script failed) and `second-failed/slice.log` (19 PASS, one
   failure). Corrected to cite those. (The standalone `slice-rerun/slice.log`
   shows 19 PASS and `Slice smoke: 1 failure(s)`; its exit code was not saved in
   a separate file but follows from `quit(1 if errors else 0)`.)
5. **§4 force sentence ("The guard has no `force` check …")** — true for the
   `_record` and `_queue_or_record` guards, not for `_speak`, which keeps `not
   force`; no caller other than `_record` passes `force` to `_speak`, and
   `_record` drops a forced non-story line before `_speak` in this state.
   Qualified.

All other statements in the 406 record, the 406 entries in `HANDOFF.md` and
`MISSION_STATE.md` were checked and carry no false numbers; those entries were
left as written and this audit adds its own checkpoint above them.

## 10. Not proven / still open

- **Open gap (pre-existing, outside the 406 brief):** gap 2 protects only when
  the playing clip is the Leafwhisk clip. A story line parked behind another
  non-story clip in the armed arc is still cleared by a later non-story line.
  Measured (§7 case G): `opening-spark-hint` (3,504 ms) plays, the zone lantern
  line `moss-light-meadow` defers into `queued_recording` through
  `_defer_opening_line`, then a market line through `_record` cuts the hint at
  809 ms, clears the pending slot (`pending` empty depth 0) and the parked
  story line never starts. The 406 brief named the Leafwhisk clip only; fixing
  this needs a station-independent check for any parked story line.
- **Trade-off (by brief):** in the armed arc a direct station line meeting a
  playing story line is dropped, not delayed; the shape station's
  prompt/praise/retry/hint voice is silent during a playing story line (its
  state and visuals still respond). FORCE non-story find rewards are dropped,
  not delayed, while a story line plays or while Leafwhisk plays with a parked
  story line (own case E). `_queue_or_record` drops a non-story non-WAIT line
  in the Leafwhisk state instead of queuing it; a WAIT line still waits and
  plays after the parked story (own case D).
- **Unchanged non-story cut rule:** a later non-story line still cuts Leafwhisk
  when no story line is parked behind it (own case F: cut 806/4111 ms).
- **`quest_campaign_smoke` timing sensitivity (not caused by 406, not
  patched):** on `ded2597` the first clean-tree suite attempt hung in
  `quest_campaign_smoke` after `A real zap picks up words-page-sun` failed and
  a script error at `quest_campaign_smoke.gd:112` (`Invalid access to property
  or key 'book' on a base object of type 'Nil'`) left the process alive; the
  suite wrote no summary (`406-work/first-failed/`, 16 FAIL lines in its stderr
  log). The same smoke on `448288a`'s `meadow.gd` failed identically (16 FAIL
  lines, md5-identical stderr, `406-work/base_run/`); an instrumented copy
  passed 214 PASS / 0 FAIL (`406-work/debug_campaign.log`); the unmodified
  rerun passed 214 PASS / 0 FAIL / exit 0 (`406-work/quest_campaign_rerun/`).
  The suite on `43d22a4` and my own suite on `39f8f93` both completed without a
  hang and passed `quest_campaign` (214/0). The root cause of the sensitivity
  was not found.
- **Marginal `qa_386` check:** the puff-hint badge must be drawn ≥ 1500 ms;
  400 saw 1499 ms, 404 1544 ms, 405 1496 ms (fail) / 1506 ms, 406 1499 ms
  (fail) / 1518 ms, 407 1610 ms (pass). Still marginal; 406 does not touch that
  path.
- **Carve-outs kept:** the pre-Play armed arc and direct-`_begin_play()`
  harnesses keep the old gap-1 policy (station line cuts a story line, own case
  A: 304/2889 ms); gap 2 applies there (own case B).
- **Probe limits:** headless, Dummy audio, four clip ids plus the market line
  and the station stream; shown ms are wall-clock, not an audio-device
  measurement. `qa_406` extends `SceneTree` directly (no `qa_base` script-error
  guard) and is not in `run_suite.sh`.
- **Teardown leak:** intermittent exit leak 133–1,168 B stderr in probes/smokes
  (`ObjectDB instances were leaked at exit`), exit 0; not fixed.
- No child or human playtest, no voice listening, no controller/touch/ROG Ally
  hardware run, no export or rebuild; the sealed 11.72 pack does not carry 406.

## 11. Files changed by this audit

- `docs/qa/407-audit.md` (new).
- `docs/qa/406-story-gaps.md` (docs-only corrections, §9 above).
- `HANDOFF.md`, `MISSION_STATE.md` (407 checkpoint).
