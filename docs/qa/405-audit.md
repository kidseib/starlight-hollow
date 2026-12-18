# 405 — independent audit of piece 404

Date: 18 December 2026
Branch: `godot-development`
Start HEAD = origin: `b6b6c4577e4fac176f753f3bfc2546f4a5f810ec` (tree clean),
version `godot-alpha.11.72`.
Audited: piece 404 — code commits `e75f22c0f40ecc48bf58c67cfdd2f750a2208d`
and `4e48ea1b41953f0e855ac8773156cef061784eed`, record
`b6b6c4577e4fac176f753f3bfc2546f4a5f810ec` (`docs/qa/404-story-protection.md`,
`HANDOFF.md`, `MISSION_STATE.md`); scope
`50e1d1770e3b324eec06bd57aa4ddc7c2cc3b870..b6b6c45`; record
`docs/qa/404-story-protection.md`.
Own logs and tools (gitignored): `godot/build/qa/405-work/` — `old/` and `new/`
(qa_404 probe runs), `regress/` (eight probes, incl. `probe386-rerun/`),
`smokes/`, `custom/` (own extra checks), `tools/` (`old404.sh`,
`run_regress405.ps1`, `run_smokes405.ps1`, `run_all405.sh`,
`probe405_extra.gd`, `zipcheck.js`, `pack405.ts`), `seal-now.txt`,
`seal-after.txt`, `sha256check-now.txt`. Own clean-tree gate logs:
`godot/build/qa/405/` (console `godot/build/qa/405-work/suite-console.log`,
exit `suite-exit.txt`). No runtime, probe, test, smoke, version, export, seal
or zip was changed by this audit; the only repository changes are docs.

## Verdicts

| Area | Verdict | Summary |
| --- | --- | --- |
| Scope | **PASS** | `50e1d17..b6b6c45` = 10 files, 934+/48− (`e75f22c` 6 files 608+/47−, `4e48ea1` 2 files 13+, record `b6b6c45` 3 files 313+/1−). Runtime is `godot/world/meadow.gd` only (36+/5−: 30+/5− + 6+). `quest_campaign_smoke.gd` 7+ is a wait-only loop before its unchanged assertion. No assets, `godot/VERSION` or `godot/project.godot` change. |
| Rule 1 (non-story drop) | **PASS WITH CORRECTION** | In `_record` the drop `story_playing and (_opening_speech_protected() or not _opening_arc())` covers every non-story line that reaches `_record` (Honey quips, market, lessons, quests, zone hints, forced find lines) everywhere after Play, including the armed arc, and returns before `_speak`, so a parked story line survives that path. `_speak` guards the direct callers only outside the arc; inside the armed arc `station.narrated` (shape station lesson lines) can still cut a playing story line (measured 302/2889 ms). `MOSSY_FACT` is gated `not _opening_arc()` at both call sites. The pre-Play armed arc (`play_started_ms == 0`) keeps its old policy as briefed. Record §2 heading/§9 clarified (docs only). |
| Rule 2 (Leafwhisk park) | **PASS WITH CORRECTION** | `_is_leafwhisk_clip` matches `catalog.lines.whisk[0]` (`call-site-648cb2db`, 4111 ms). A story line that arrives while Leafwhisk plays parks in the one pending slot in the arc and outside it; Leafwhisk plays whole, the story line starts 0–9 ms after and plays whole (5,386–5,396/5,340 ms); no stuck park (`_finish_recording` drains `queued_recording`). A later non-story line while Leafwhisk still plays is unguarded and clears the parked story line (measured 436/4111 ms, parked line never starts); record §9 notes this, §3 now cross-references it. |
| Test updates | **PASS** | `qa_402` case D/E only (A–C untouched, 2+2 checks stay 2+2, count 21); `qa_396` case E only (A–D untouched, 2 checks stay 2, count 23); `qa_392` case (c) only (1 check stays 1, count 21, arc cases and `outside_queue` untouched). Assertions updated to the new rule, not lowered; `quest_campaign_smoke` wait-only, assertion unchanged. |
| Probe, regressions, smokes | **PASS** | Own qa_404 probe: old clean `50e1d17` worktree **19 checks / 11 failures / exit 1 / 19 s**, HEAD `b6b6c45` **19 / 0 / exit 0 / 36 s**, stderr 0 B both. Own regressions: qa_402 21/0, qa_404 19/0, qa_396 23/0, qa_392 21/0, qa_388 20/0, qa_386 25/0 on rerun (first run 25 checks / 1 failure: puff hint badge 1496 ms vs 1500 ms threshold, unrelated to 404), qa_382 20/0, qa_380 12/0. Own smokes all exit 0: opening 48/0, narration_lifecycle 15/0, honey PASS, island_hours 288/0, adventure 140/0, narration 6/0, opening_quiet 6/0. |
| Own clean-tree suite | **PASS** | On clean `b6b6c45`: **tree=clean, 76 entries / 3,461 PASS / 0 FAIL / exit 0 / SUITE PASSED** (summary 2026-12-18 12:36:45 UTC), console 76 `ok` / 0 `FAIL`, per-log counts identical to `build/qa/404` (0 diffs). |
| 11.72 seal, zip, pack | **PASS** | EXE, `BUILD.txt`, `SHA256SUMS`, zip sha256 and `godot/VERSION` unchanged before and after; seal 20 files, `sha256sum -c` 19/19 OK, `seal_check -Seal` exit 0 `SEAL LOGS OK`; zip 135,672,870 B sha256 `12bd72e8…`, 20 entries, 0 `qa`/`test`/`tools` entries, names match the seal folder. Pack 2,200 entries, 0 bad MD5; 0 `tests/`, 0 `tools/`, 0 entries for the new probes; 22 pre-existing `world/qa_*` entries; `world/meadow.gdc` has no `_is_leafwhisk_clip` (404 is not in the pack). |

**Verdict: PASS WITH CORRECTIONS.** Piece 404 implements the briefed rules
correctly on every path its probe and the regression suite cover, its numbers
match the logs on disk, and its test edits are honest. Five docs-only
corrections were made in `docs/qa/404-story-protection.md` (qualified Rule 1
heading, Leafwhisk cross-reference, the earlier-regress evidence sentence, the
pack sentence, and the `MOSSY_FACT`/`station.narrated` clarification). Two
real gaps remain, both disclosed in the record's §9: inside the armed arc
`station.narrated` can still cut a story line, and a later non-story line while
Leafwhisk plays clears a story line parked behind Leafwhisk. No runtime fix was
made in this audit.

## 1. Scope `50e1d17..b6b6c45`

`git diff --numstat 50e1d17..b6b6c45` = **10 files, 934+/48−**:

| Commit | Files | What |
| --- | --- | --- |
| `e75f22c` (6 files, 608+/47−) | `godot/world/meadow.gd` 30+/5−, `godot/tools/qa/qa_404_story_protection.gd` 515+ + `.uid` 1+, `qa_392_opening_speech.gd` 4+/3−, `qa_396_story_vs_story.gd` 11+/11−, `qa_402_story_outside_arc.gd` 47+/28− | Runtime speech rules, new non-suite probe, three test expectations updated on purpose. |
| `4e48ea1` (2 files, 13+) | `godot/world/meadow.gd` 6+, `godot/tests/quest_campaign_smoke.gd` 7+ | Arrival guide queue in `_story_intro`; smoke waits for the guide clip. |
| `b6b6c45` (3 files, 313+/1−) | `docs/qa/404-story-protection.md` 308+, `HANDOFF.md` 2+, `MISSION_STATE.md` 3+/1− | Record only. |

Runtime is `godot/world/meadow.gd` only (36+/5− total). `godot/tests/`
contains only the `quest_campaign_smoke.gd` wait; no asset, `godot/VERSION`
or `godot/project.godot` changed (`git diff 50e1d17..b6b6c45 -- godot/VERSION
godot/project.godot` empty, version still `godot-alpha.11.72`).

`quest_campaign_smoke.gd` diff: inside `if quest.definition.has("finale"):`,
a loop waits up to 8 s for `game.voice.stream` path base to equal
`quest.definition.guide[0]`; the existing `_check(...)` line is unchanged.
No assertion was lowered or removed: if the guide never plays, the check still
fails. It is a wait-only change.

## 2. `meadow.gd` diff read against the brief

`git diff 50e1d17..b6b6c45 -- godot/world/meadow.gd` has five hunks:

1. `_speak` (outside-arc guard):
```gdscript
if not force and clip != null and voice.playing and not _opening_arc() \
        and _is_story_clip(_voice_stream_id()):
    var incoming := clip.resource_path.get_file().get_basename()
    if not _is_story_clip(incoming):
        _note_speech_drop(incoming, "non_story_cuts_story")
        return
```
It returns before the `if not force: queued_recording = []` clear, so a parked
story line survives a dropped direct `_speak` call. `station.narrated` connects
to `_speak` (meadow.gd:284); the two `MOSSY_FACT` `_speak` calls sit inside
`if not _opening_arc():` (meadow.gd:323, 2546), so they never fire in the arc.

2. `_record` park guard: `if voice.playing and _is_story_clip(parsed.clip) and
(_is_story_clip(_voice_stream_id()) or _is_leafwhisk_clip(_voice_stream_id()))`
→ `_park_story_line(line, "story_waits")`; return.

3. `_record` drop guard: `if story_playing and (_opening_speech_protected() or
not _opening_arc()): _note_speech_drop(parsed.clip, "non_story_cuts_story")`;
return. It runs after the WAIT branch (WAIT conversation lines still queue in
`line_queue`) and before `_speak` (so a parked story line is not cleared on
this path). It applies to every non-story line that reaches `_record`,
including forced lines (`FORCE`), and to every non-story line that reaches
`_on_island_narrated` (Honey quips, zone hints, lessons, quests, island
events). `explorer.tool_changed` (meadow.gd:274-281) calls `_record` with
`catalog.lines.whisk`/`bolt` only when `not _opening_arc()`.

4. New `_is_leafwhisk_clip(clip_id)`: `clip_id == str(catalog.lines.whisk[0])`
(`content.json`: `"whisk": ["call-site-648cb2db", …]`, 4,111 ms).

5. `_story_intro`: `if voice.playing and _is_story_clip(_voice_stream_id()):
line = SpeechPolicy.waiting(line)` before `_record(line)`. `_story_intro`
returns false in the opening arc and for Meadow/Grove, so this is outside-arc
only. The guide (`chapter93-story-guide` in Words, `quests.json:359`) enters
`line_queue` through the WAIT branch; `_finish_recording` drains
`queued_recording` first and then `line_queue`, so the guide waits behind any
parked story line too.

Read against the brief:

- **Everywhere in play after Play:** `_enter()` sets `play_started_ms` before
  `_begin_play()` (meadow.gd:545-557), and `_opening_arc()` is false until the
  ask flag is written inside `_begin_play()`. So the only states with
  `_opening_speech_protected() == false` are (a) outside the arc (where
  `not _opening_arc()` makes the drop true), (b) a resumed mid-opening save
  sitting at the title card before Play (`_opening_arc()` true,
  `play_started_ms == 0`), and (c) a harness that calls `_begin_play()`
  directly. (b) is the "armed opening arc before Play" window the brief says
  keeps its existing behaviour; (c) is the documented 392 harness carve-out.
- **All non-story lines:** through `_record` yes. Through direct `_speak`,
  the guard is gated `not _opening_arc()`, so inside the armed arc
  `station.narrated` (shape station lesson prompt/praise/retry/hint,
  `shape_station.gd:149-213`) is not guarded. Measured in my extra probe:
  `story-open-four` cut at 302/2889 ms, market line played whole (§8). This is
  the old arc behaviour the brief allows for the armed arc, and
  `narration_smoke` relies on it (direct `_speak` praise over
  `story-open-three` after `_enter()`); the 404 record's §9 discloses it, but
  its §2 heading "a non-story line never cuts a playing story line anywhere in
  play" overstates the rule. Heading corrected docs-only.
- **Parked line preserved:** on the `_record` drop path, yes (returns before
  `_speak`). On the Leafwhisk path, only until another non-story line arrives
  (§3, §8).
- **Armed opening arc unchanged as asked:** `_record` inside the arc behaves
  as 392/402 (story line drops non-story lines through `_record`; story lines
  park behind story lines), `_speak` inside the arc is untouched, WAIT lines,
  classification, the single pending slot, `_finish_recording`, zone-intro
  park, spark-hint hold, owner-slot rule, `_queue_or_record` and
  `_on_island_narrated` are unchanged (none of those lines is in the diff).
  The only new arc behaviour is the Leafwhisk park, as briefed.
- **`_queue_or_record` outside the arc** (e.g. `meadow_lantern` ask/hint lines
  after the arc has ended): with `_opening_speech_protected()` false it
  appends the line to `line_queue`. It does not cut a playing story line and
  does not clear a parked one (line queue and pending slot are separate, and
  `_finish_recording` drains the pending slot first).
- **Trade-off:** a forced non-story find-reward line (`_opening_found` uses
  `SpeechPolicy.forced`) is dropped while a story line plays outside the arc,
  not delayed; measured in §8 (`FORCE` market line dropped, story whole
  2932/2889 ms, pending empty).

## 3. Leafwhisk park rule

- The clip plays in the arc via `_on_rescue_hint` (`_record(catalog.lines.whisk)`),
  and outside it via the Q tool switch (`explorer.tool_changed`).
- In `_record`, a story line that arrives while `_voice_stream_id()` is
  `call-site-648cb2db` calls `_park_story_line(line, "story_waits")`: pending
  slot depth 1, `line_queue` 0, log
  `SPEECH388 park clip=opening-lantern-words playing=call-site-648cb2db`.
  Forced story lines park the same way (no `force` check in the guard).
- `_finish_recording` drains `queued_recording` first, so when Leafwhisk ends
  (or is cut by anything) the parked story line starts; no stuck park was found
  or produced in any run.
- Own runs: old `50e1d17` worktree cuts Leafwhisk at 303/4111 ms (arc) and
  304/4111 ms (outside), pending empty; new `b6b6c45` plays it whole
  (4113/4111 arc, 4187/4111 outside), story line gaps 0 ms, story whole
  5388/5340 and 5396/5340 ms; regress run 4145/4111, 4172/4111, gaps 0/9 ms,
  5388/5340, 5386/5340.
- **Open collision (measured, §8):** the drop guard only checks whether the
  *playing* clip is a story line. While Leafwhisk plays with a story line
  parked behind it, a later non-story line (e.g. a second Q switch to the
  Starbolt, a market line) is not dropped; `_speak` clears
  `queued_recording` and cuts Leafwhisk. Measured: Leafwhisk cut at 436/4111
  ms, parked `opening-lantern-words` gone (pending empty, depth 0), market
  line started, parked story never started. The record notes this in §9; §3
  now cross-references it.

## 4. Test edits: honest or not

- **`qa_402_story_outside_arc.gd`** (`-U0` hunks: header + case D + case E
  only; cases A–C untouched). Case D renamed `outside_non_story_dropped`, same
  two checks (old: late line starts and story is cut / not parked; new: story
  whole and late line not started / not parked or queued). Case E renamed
  `leafwhisk_story_parks_behind_clip`; old two checks (story line cuts
  Leafwhisk and starts within 300 ms / not parked) become two checks (Leafwhisk
  plays whole / story line parks depth 1 and plays whole after it, depth 1,
  line_queue 0). Count stays 21. Not weakened: the new checks are stricter
  (whole-clip, gap, whole-line, depth) than the old ones they replace, and the
  old expectation is the rule 404 changes on purpose.
- **`qa_396_story_vs_story.gd`** (header + case E only; A–D untouched). Old
  case E expected the market line to cut the story; new expects story whole
  and market not started, plus the same "not parked" check. Two checks stay
  two; count 23.
- **`qa_392_opening_speech.gd`** (header + case (c) only). One check replaced
  with the 404 expectation (market dropped, story whole) instead of (market
  cuts, gap <= 300 ms, story not whole). Count 21; arc cases and
  `outside_queue` untouched; the measurement row still uses the old tag
  `outside_market_cuts_story`, with the updated label text.
- **`quest_campaign_smoke.gd`**: wait-only loop; assertion unchanged (see §1).

## 5. `qa_404_story_protection.gd` own runs

Old: clean detached worktree at `50e1d17` in `%TEMP%/starlight405old`
(import exit 0, probe file and `.uid` copied in identical, worktree removed
after the run; logs `405-work/old/`). New: committed `b6b6c45` (`405-work/new/`
and the regression run `405-work/regress/probe404/`). Headless, Dummy audio.

| | Old `50e1d17` | New `b6b6c45` | Record (old / new regress2) |
| --- | --- | --- | --- |
| Totals | **19 checks / 11 failures / exit 1** | **19 / 0 / exit 0** | 19/11/1 / 19/0/0 |
| Time / stderr | 19 s / 0 B | 36 s / 0 B | 0 B all |
| `arc_leafwhisk_story_waits` | Leafwhisk cut 303/4111 ms, words gap 0, pending empty, depth 0 | Leafwhisk whole 4113/4111 ms, words parked depth 1, gap 0 ms, whole 5388/5340 ms, max depth 1 | 302 / 4139, 5380 |
| `outside_market_dropped` | story cut 305/2889 ms, market started | story whole 2911/2889 ms, market not started, pending empty depth 0 | 305 / 2910 |
| `outside_parked_story_survives_non_story` | parked line cleared (pending empty depth 0), market started, story cut 435/2889 | parked line stays (pending `opening-lantern-words`, depth 1), market dropped, story whole 2889/2889, parked words gap 0 whole 5390/5340 | 437 / 2896, 5389 |
| `outside_leafwhisk_story_waits` | Leafwhisk cut 304/4111 ms, gap 0, pending empty | Leafwhisk whole 4187/4111 ms, words parked depth 1, gap 0 ms, whole 5396/5340 | 302 / 4166, gap 8, 5380 |

The record's table and totals match its own logs on disk (old 302/305/437/302;
regress2 4139/5380/2910/2896/5389/4166/8/5380) and my re-runs within run
variance. The probe is not in `run_suite.sh` (0 matches for `qa_404`).

## 6. Regressions and smokes on `b6b6c45` (own runs)

Regress script `405-work/tools/run_regress405.ps1` (same commands as 404's
script: 1920×1050 windowed with `STARLIGHT_QA_GRABBER=0`, Dummy audio,
`--qa-no-focus-pause`; `qa_392`, `qa_396`, `qa_402`, `qa_404` headless). Logs
`405-work/regress/`.

| Run | Own result | Time | Notes |
| --- | --- | ---: | --- |
| `qa_402_story_outside_arc.gd` | 21 / 0, exit 0, stderr 133 B | 45 s | D story whole 2960/2889, dropped depth 0; E Leafwhisk whole 4166/4111 ms, words gap 0 whole 5381/5340 ms, pending depth 1 |
| `qa_404_story_protection.gd` | 19 / 0, exit 0, stderr 0 B | 36 s | §5 |
| `qa_396_story_vs_story.gd` | 23 / 0, exit 0, stderr 133 B | 61 s | E story whole 2910/2889, late not started, pending empty depth 0 |
| `qa_392_opening_speech.gd` | 21 / 0, exit 0, stderr 0 B | 50 s | market dropped, story whole 2910/2889, depth 0; `outside_queue` story whole 2892/2889, hour-hint gap 0 |
| `qa_388_grove_speech.gd` | 20 / 0, exit 0, stderr 0 B | 58 s | arrival 35.04 s, `story-grove-arrive` 6181/6169, take delay 0.70 s, wick take whole 7152/5767, queue max 1 |
| `qa_386_flow.gd` (first run) | 25 checks / **1 failure**, exit 1, stderr 360 B | 110 s | `FAIL: The puff hint badge is really drawn on screen long enough to read (1496 ms)` vs the 1500 ms threshold (`dead_max_s=6.19`, `dead_stretches=2`, `captions=8`) |
| `qa_386_flow.gd` (rerun) | 25 / 0, exit 0, stderr 0 B | 109 s | `puff_hint_drawn_ms=1506`, `dead_max_s=6.21` |
| `qa_382_speech_order.gd` | 20 / 0, exit 0, stderr 0 B | 60 s | `c_spark_shown_ms=5592`, `hint_cuts_spark=false`, `a_lantern_shown_ms=3441` |
| `qa_380_flow.gd` | 12 / 0, exit 0, stderr 0 B | 55 s | `opening_ready` 28.10 s, `first_new_zone` 45.41 s |

The qa_386 failure is the known marginal puff-hint badge timing (400's audit
saw 1499 ms on the same check; 404's own log had 1544 ms; the 404 change
touches only speech in `meadow.gd` and nothing in the hint-badge path). The
rerun passed with 1506 ms. Both runs are in `405-work/regress/`.

Smokes (`run_smokes405.ps1`, headless Dummy audio, `adventure_smoke` adds
`--fixed-fps 60`), all exit 0:

| Smoke | Own result | stderr bytes | Record |
| --- | --- | ---: | --- |
| `opening_smoke` | 48 PASS / 0 FAIL | 250 | 48/0 |
| `narration_lifecycle_smoke` | 15 / 0 | 133 | 15/0 |
| `honey_personality_smoke` | `QA honey_personality: PASS` | 250 | PASS |
| `island_hours_smoke` | 288 / 0 | 1,168 | 288/0 |
| `adventure_smoke` | 140 / 0 | 133 | 140/0 |
| `narration_smoke` | 6 / 0 | 250 | 6/0 |
| `opening_quiet_smoke` | 6 / 0 | 250 | 6/0 |

The 133–250 B stderr is the intermittent exit teardown leak (`ObjectDB
instances were leaked at exit` / `resources still in use at exit`), also seen
in 403; 1,168 B on `island_hours_smoke` is the existing LandmarkArt warning.
All exit 0.

## 7. Own clean-tree suite

`powershell.exe -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/405` on committed clean `b6b6c45`
(console `405-work/suite-console.log`, runner exit 0 in
`405-work/suite-exit.txt`):

```text
suite run 2026-12-18 12:36:45 UTC
commit=b6b6c4577e4fac176f753f3bfc2546f4a5f810ec
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Gate folder `godot/build/qa/405/`: 76 `*.log` + `suite-summary.txt`; 3,461
`^PASS`, 0 `^FAIL`; console 76 `ok`, 0 `FAIL`; per-log PASS/FAIL counts
identical to `build/qa/404` (0 diffs). Key logs: `version_stamp` 9/0 at
`godot-alpha.11.72`, `game_feel` 43/0, `reachability` 128/0 (`126/126 taken,
0 failures`, 214 s), `voice_channel` 8/0, `quest_campaign` 214/0 (`0
failure(s)`), `guard_fixture` expected loud crash (2 PASS lines, exit 1 in
its own run, `ok guard_fixture (expected loud crash: exit=1 failures=2)` in the
console). `git status --porcelain` empty before and after.

## 8. Own extra checks of the rule edges

`405-work/tools/probe405_extra.gd` (not a tracked probe; headless Dummy audio,
exit 0, stderr 0 B; log `405-work/custom/probe405_extra.log`). Setup through
`_enter()`: `arc=true protected=true play_started_ms=4400`.

| Case | Result |
| --- | --- |
| `arc_station_speak_while_story` | In the armed arc, `station.narrated.emit(market clip)` while `story-open-four` plays: story **cut at 302/2889 ms**, culprit started and played whole. The `_speak` guard does not apply inside the arc. |
| `outside_leafwhisk_parked_then_nonstory` | Outside the arc: Leafwhisk plays, story line parks (`pending=opening-lantern-words`, depth 1), then a market line arrives: Leafwhisk **cut at 436/4111 ms**, parked story **cleared** (pending empty, depth 0), market started, parked story never started. |
| `outside_forced_nonstory_dropped` | Outside the arc, a `SpeechPolicy.forced` (FORCE) market line while `story-open-four` plays is dropped (`SPEECH388 drop … why=non_story_cuts_story`); story whole 2932/2889 ms, culprit not started, pending empty depth 0. |
| `outside_mossy_fact_dropped` | Outside the arc, `_speak(creature-intro-44a7651a)` while a story plays is dropped; story whole 3000/2889 ms, culprit not started. |
| `outside_station_speak_dropped` | Outside the arc, `station.narrated.emit(market clip)` while a story plays is dropped; story whole 2917/2889 ms, culprit not started. |

## 9. 11.72 seal, zip and pack (own checks)

| File | Measured sha256 | Result |
| --- | --- | --- |
| `godot/build/windows-11.72-final/StarlightHollow.exe` | `73374f8b6bb0919bf39a18daffd38bd01cf8d51219e52e58afbb7012eeff3ab3` | unchanged |
| `SHA256SUMS` | `1d4467c6b3e1f2573ccf5473327e3a7a6d57e6413b1e2523ec9893bbbf24a902` | unchanged |
| `BUILD.txt` | `1ad2e1ed7532fd866e6d729d4d0bd868e3c8f2b76365c2a4e95990185caddc91` | unchanged |
| `godot/build/StarlightHollow-ally-11.72.zip` | `12bd72e85825b48fdeada388bc0e33f2eeb9798ac9cf267d98ab3322eb1a7dba` | unchanged (matches brief) |
| `godot/VERSION` | `30889b7ae383e450f6157b1849b878cf84ffe5796b770f5f7670076a4697a194` (`godot-alpha.11.72`) | unchanged |

- Seal folder 20 files; `sha256sum -c SHA256SUMS` 19/19 OK exit 0;
  `seal_check.ps1 -Seal godot/build/windows-11.72-final` exit 0
  `SEAL LOGS OK` (headless 11,388 B, window 13,789 B, gl fallback 3,590 B,
  build console 1,893 B, gate summary present).
- `seal-now.txt` vs `seal-after.txt` (sha256 of every file in the seal folder,
  taken before and after all runs) diff empty. The seal and zip were only read.
- Zip: 135,672,870 B, sha256 `12bd72e8…`, 20 entries, names match the seal
  folder exactly, 0 entries matching `qa`/`test`/`tools`.
- Pack (own parser on the sealed EXE, `pack405.ts`): header at 109,175,808,
  2,200 entries, 0 bad MD5; `tests/` entries 0, `tools/` entries 0, 0 entries
  for `qa_404_story_protection`, `qa_402_story_outside_arc`,
  `qa_396_story_vs_story` or `qa_392_opening_speech`. The 22 `qa_*` entries
  are the pre-existing 11 `world/qa_*.gd` scripts and their `.remap`/`.gdc`
  pairs (including the pre-seal `world/qa_first_five.gdc` recorded in 403).
  `world/meadow.gdc` 107,278 B (md5 `17a54fd0…`) has no `_is_leafwhisk_clip`,
  so the sealed pack does not carry 404; it still has `story_waits`,
  `non_story_cuts_story` and `SPEECH388` from 396/402. Direct string scans of
  the EXE: 0 hits for `res://tools/qa`, `res://tests`, `qa_404`, `qa_402`,
  `qa_396`, `qa_392`, `qa_base.gd`, `qa_401`, `qa_404_story_protection`,
  `first_five.ps1`; 4 hits for `qa_first_five` (the old script above, already
  recorded in 403).
- `run_suite.sh` has no reference to `qa_392`, `qa_396`, `qa_402` or `qa_404`.

## 10. Corrections made (docs only)

`docs/qa/404-story-protection.md`:

1. §2 heading: "Rule 1: a non-story line never cuts a playing story line
   anywhere in play" → "Rule 1: a non-story line never cuts a playing story
   line anywhere in play (through `_record`, and direct `_speak` outside the
   arc)"; the paragraph now says the arc keeps its old direct-`_speak`
   behaviour.
2. §3 Leafwhisk section: added the cross-reference that a later non-story line
   while Leafwhisk plays still cuts Leafwhisk and clears a parked story line
   behind it (§9).
3. §6 earlier-regress sentence: `404-work/regress/` has complete logs for
   seven probes, but its `probe402/probe.log` stops after a `SPEECH388 park`
   line with no QA result and `regress/regress.log` only has an interrupted
   start line; `404-work/smokes/` is complete and matches. The `regress2` runs
   are the evidence for all eight.
4. §9 pack sentence: "does not contain this change or any probe" → does not
   contain this change or any of the new probes/tools/tests; the pack still
   carries the 11 pre-existing `world/qa_*.gd` scripts (incl. pre-400
   `qa_first_five.gdc`), 0 `tests/`, 0 `tools/`, 0 new probe entries.
5. §9 `_speak` direct-caller sentence: both `MOSSY_FACT` call sites are gated
   `if not _opening_arc()`, so in the arc only `station.narrated` reaches
   `_speak` and can still cut a playing story line there (405 measured
   302/2889 ms); `narration_smoke` relies on that old direct `_speak` cut.

All other numbers and statements in the 404 record were checked against the
logs on disk (old/new probe logs, `regress2/`, `smokes-final/`,
`build/qa/404/`, `seal-*.txt`) and are correct within run variance. The 404
entries in `HANDOFF.md` and `MISSION_STATE.md` carry the same broad headline
but no false numbers; they were left as written, and this audit adds its own
checkpoint above them.

## 11. Not proven / left open

- **Gap, inside the armed arc:** `station.narrated` (shape station lesson
  lines) bypasses `_record` and reaches `_speak`, whose guard is outside the
  arc only; it can still cut a playing story line (measured 302/2889 ms).
  `narration_smoke` expects that old arc behaviour, and the brief keeps the
  armed arc's existing behaviour except as listed; the 404 record disclosed
  this in §9 but its headline overclaimed. Fixing it would need the guard
  inside the arc and a smoke/test change; not done in this audit.
- **Gap, Leafwhisk park:** a later non-story line while Leafwhisk still plays
  cuts Leafwhisk and clears a story line parked behind it (measured
  436/4111 ms, parked line lost). Disclosed in the 404 record §9; a fix needs
  a parked-story check in `_record`/`_speak` (do not clear a held story line
  for a non-story line). Not done in this audit.
- **Trade-off:** FORCE non-story lines (find rewards) are dropped while a
  story line plays outside the arc, not played after it; story line stays
  whole (measured, §8). Also `_speak` outside the arc drops `MOSSY_FACT` and
  station lines during a story line (measured, §8), and `_queue_or_record`
  outside the arc queues a non-story line in `line_queue` rather than dropping
  it (it does not cut or clear).
- **Carve-outs kept:** the pre-Play armed arc (resumed mid-opening save,
  `play_started_ms == 0`) and direct `_begin_play()` harnesses keep the old
  policy. The arrival guide WAIT in `_story_intro` changes that guide's
  timing behind a story line and is only covered by `quest_campaign_smoke`
  (Words), not by `qa_404`.
- **Probe limits:** headless, Dummy audio, four clip ids plus the market line
  and the station stream; shown ms are not an audio-device measurement.
  `qa_404` extends `SceneTree` directly (no `qa_base` script-error guard) and
  is not in `run_suite.sh`; the 268 `qa_base` probes were not each run.
- **Flaky boundary seen:** `qa_386` puff hint badge drawn 1496 ms vs its 1500
  ms threshold in my first run (exit 1), 1506 ms on rerun (exit 0); 404 does
  not touch that code path and 400/404 runs saw 1499/1544 ms. Not a 404
  regression, still a marginal check.
- **Teardown leak:** intermittent exit leak (4 ObjectDB / 2 resources, or 6
  ObjectDB in suite logs) 133–1,168 B stderr in probes/smokes; exit 0; not
  fixed.
- No child or human playtest, no voice listening, no controller/touch/ROG Ally
  hardware run, no export or rebuild; the sealed 11.72 pack does not carry
  404.

## 12. Files changed by this audit

- `docs/qa/405-audit.md` (new).
- `docs/qa/404-story-protection.md` (docs-only corrections, §10 above).
- `HANDOFF.md`, `MISSION_STATE.md` (405 checkpoint).
