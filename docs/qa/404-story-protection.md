# 404 — Protect story lines from non-story speech anywhere in play and behind Leafwhisk

Date: 18 December 2026  
Branch: `godot-development`  
Start HEAD = origin: `50e1d1770e3b324eec06bd57aa4ddc7c2cc3b870` (`50e1d17`), tree clean, version `godot-alpha.11.72`.  
Code commits: `e75f22c0f40ecc48bf58c67cfdd2f750a2208d` (6 files, 608+/47−) and `4e48ea1b41953f0e855ac8773156cef061784eed` (2 files, 13+); total 7 files, 621+/47−, then this record commit on top.

No game behaviour change beyond the speech rules below, no version bump, no
export, no seal or zip change. `godot/VERSION` is still `godot-alpha.11.72`.

## 1. What changed

| File | Change |
| --- | --- |
| `godot/world/meadow.gd` (36+/5−: 30+/5− in `e75f22c`, 6+ in `4e48ea1`) | `_record`, `_speak`, new `_is_leafwhisk_clip`, `_story_intro`. See §2, §3 and §5. |
| `godot/tests/quest_campaign_smoke.gd` (7+) | Wait up to 8 s for the adventure objective clip after arrival (`4e48ea1`); assertion unchanged. See §5. |
| `godot/tools/qa/qa_404_story_protection.gd` (515 lines) + `.uid` | New headless probe (not in `run_suite.sh`): outside-arc non-story drop, parked-story survival, Leafwhisk park in the armed arc and outside it. |
| `godot/tools/qa/qa_402_story_outside_arc.gd` (47+/28−) | Cases D and E updated on purpose to the 404 rules; count stays 21, cases A–C untouched. |
| `godot/tools/qa/qa_396_story_vs_story.gd` (11+/11−) | Case E updated on purpose to the 404 non-story drop rule; count stays 23, cases A–D untouched. |
| `godot/tools/qa/qa_392_opening_speech.gd` (4+/3−) | Case (c) outside market expectation updated on purpose to the 404 drop rule; count stays 21, arc cases unchanged. |

Unchanged by design: story classification (`_is_story_clip`: zone lantern
light/leave, `story-*`, `opening-*` except the five hint ids), WAIT conversation
lines in `line_queue`, the single pending slot (`queued_recording`, newer
replaces older, same `SPEECH388 park` / `drop ... why=story_waits` logs),
`_finish_recording` draining the pending slot first, the `opening-spark-hint`
hold, the arc zone-intro park, the 392 owner-slot rule
(`owner_slot_full_story`), `_queue_or_record`, `_on_island_narrated`, and the
380/382/386/388/392/396/402 protections and timing numbers.

## 2. Rule 1: a non-story line never cuts a playing story line anywhere in play (through `_record`, and direct `_speak` outside the arc)

The 392 drop rule (`_note_speech_drop(parsed.clip, "non_story_cuts_story")`)
was gated on `_opening_speech_protected()`. In `_record` the guard is now:

```gdscript
if story_playing and (_opening_speech_protected() or not _opening_arc()):
    _note_speech_drop(parsed.clip, "non_story_cuts_story")
    return
```

- In the armed opening arc (`play_started_ms > 0`), the rule is the same as
  392/402: a cut-style non-story line meeting a playing story line is dropped.
- Outside the opening arc (`not _opening_arc()`), the same drop now applies
  anywhere in play, so Honey idle quips, market lines, lessons, quests and any
  other non-story line are dropped instead of cutting the story line.
- The guard returns before `_speak`, which is what used to clear
  `queued_recording` for a non-forced line; a parked story line is therefore
  not cleared by a non-story line. It stays in the one pending slot and plays
  whole right after the playing story line ends.
- The 392 carve-out for a harness that calls `_begin_play()` directly
  (`_opening_arc()` true, `play_started_ms == 0`) is kept, so
  `narration_lifecycle_smoke` keeps its old policy.
- A non-story line meeting a non-story line (including the Leafwhisk clip) is
  unchanged: it still cuts. No WAIT ordering, cue rule or queue cap changed.

`_speak` also has a guard for the two direct callers that bypass `_record`
(`station.narrated` lesson lines and `MOSSY_FACT`): outside the opening arc
(`not _opening_arc()`), a non-forced non-story clip that arrives while a story
line plays is dropped with the same `non_story_cuts_story` log, before the
pending clear. Inside the opening arc `_speak` keeps its old behaviour. The
first smoke pass had the guard active in the armed arc too and
`narration_smoke` failed 4 checks (its direct `_speak` calls were dropped
behind `story-open-three`); the guard was restricted to outside the arc, and
the smoke passes 6 PASS / 0 FAIL / exit 0. Inside the armed arc only
`station.narrated` (shape station lesson lines) reaches `_speak`, and it can
still cut a playing story line there (see §9; 405 measured 302/2889 ms).

**Arrival objective (`_story_intro`, `4e48ea1`).** When `island.regional_ending`
is pending and the island quest is not complete, `_story_intro` replaces the
arrival line with the quest guide (`chapter93-story-guide` in Words, a
non-story line). Under the new drop rule that guide was dropped behind the
playing `opening-lantern-words` look-ahead line, and the first full suite
failed one check: `quest_campaign_smoke.gd` `Arrival speaks the adventure
objective in words`. The fix keeps the story line whole and queues the guide
behind it: if `voice.playing` and the playing clip is a story line, the guide
line is wrapped with `SpeechPolicy.waiting(line)` (the existing WAIT policy)
and enters `line_queue`, so it speaks when the story line ends. The smoke
waits up to 8 s for the guide clip before its existing assertion (no assertion
lowered or removed); targeted run **214 PASS / 0 FAIL / exit 0 / 56 s**, stderr
0 B.

## 3. Rule 2: Leafwhisk clip plays whole, then the story line plays whole

The Leafwhisk hint clip (`catalog.lines.whisk[0]` = `call-site-648cb2db`,
4,111 ms) is non-story. It plays in **all of play**:

- in the armed opening arc: `_on_rescue_hint` calls `_record(catalog.lines.whisk)`
  when the child is near the tangled vines;
- outside the arc: the Q tool switch in `meadow.gd` (`explorer.tool_changed`,
  `if not _opening_arc(): _record(catalog.lines.whisk if whisk else ...)`)
  calls it whenever the child switches to the Leafwhisk.

In `_record`, the story-vs-story park guard now also matches this non-story
clip:

```gdscript
if voice.playing and _is_story_clip(parsed.clip) \
        and (_is_story_clip(_voice_stream_id()) or _is_leafwhisk_clip(_voice_stream_id())):
    _park_story_line(line, "story_waits")
    return
```

`_is_leafwhisk_clip(clip_id)` is `clip_id == str(catalog.lines.whisk[0])`. A
story line that arrives while Leafwhisk plays parks in the one pending slot
(log `SPEECH388 park clip=<story> playing=call-site-648cb2db`); Leafwhisk plays
whole; at its end `_finish_recording` drains `queued_recording` first, so the
story line starts after Leafwhisk ends and plays whole. Forced story lines park
the same way. This applies in the armed arc and outside it. The non-story
cut policy for other speakers (a non-story line meeting Leafwhisk) is
unchanged: a later non-story line while Leafwhisk still plays cuts Leafwhisk
and clears a story line parked behind it (see §9; 405 measured 436/4111 ms).

## 4. Probe `godot/tools/qa/qa_404_story_protection.gd`

Headless `SceneTree` probe on a fresh save (`user://qa-404-<ticks>`), Dummy
audio, real clips. It enters with `game._enter()`, holds Honey quips with
`_protect_handoff(600.0)`, runs one Leafwhisk case in the armed opening arc,
then sets `progress.story["star-lantern-lit"]` and runs the out-of-arc cases.
It reports `SPEECH404` rows, `MEASURE404` per case, PASS/FAIL and
`QA qa_404: N check(s), M failure(s)`. Not in `run_suite.sh`.

Run command:
`.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --path godot --audio-driver Dummy --qa-no-focus-pause --script res://tools/qa/qa_404_story_protection.gd`

Old run: clean detached worktree at `50e1d17` in the system temp folder
(`C:\Users\error\AppData\Local\Temp\starlight404old`, import exit 0, probe file
copied in identical; worktree removed after the run). Logs in
`godot/build/qa/404-work/old/probe.log`; new logs in
`godot/build/qa/404-work/new/probe.log` and the final regress run
`godot/build/qa/404-work/regress2/probe404/probe.log`; stderr 0 B all.

Whole rule: `shown_ms >= clip_len_ms − 180`. Parked gap accepted −20..700 ms.

| Case | Old `50e1d17` (exit 1) | New final `4e48ea1` (exit 0) |
| --- | --- | --- |
| `arc_leafwhisk_story_waits`: in the armed arc, Leafwhisk (`call-site-648cb2db`, 4111 ms) plays, `_record(opening-lantern-words)` at +300 ms | Leafwhisk **cut at 302/4111 ms**; words starts 0 ms gap; pending empty, depth 0, line_queue 0 (3 failed: clip whole, park, starts after full clip) | Leafwhisk **whole 4139/4111 ms**; `SPEECH388 park clip=opening-lantern-words playing=call-site-648cb2db`; pending `opening-lantern-words`, depth 1, line_queue 0; words starts **0 ms** after Leafwhisk, **whole 5380/5340 ms**; max depth 1, max line_queue 0 |
| `outside_market_dropped`: outside arc `story-open-four` (2889 ms) plays, `market.narrated.emit(market-price-b886636c)` at +300 ms | story **cut at 305/2889 ms**; market started=true; pending empty, depth 0 (1 failed: story whole; not parked passed) | story **whole 2910/2889 ms**; `SPEECH388 drop clip=market-price-b886636c playing=story-open-four why=non_story_cuts_story`; market started=false; pending empty, depth 0, line_queue 0 |
| `outside_parked_story_survives_non_story`: outside arc story plays; `_record(opening-lantern-words)` parks; then `_record(market-price-b886636c)` at ~+430 ms | first park depth 1; after market: pending **empty, depth 0** (parked line cleared), market **started=true**, story **cut at 437/2889 ms**, parked words never starts (4 failed: parked survives, story whole, market silent, parked plays) | first park `opening-lantern-words` depth 1; after market: still pending `opening-lantern-words`, depth 1, line_queue 0; `SPEECH388 drop clip=market-price-b886636c playing=story-open-four why=non_story_cuts_story`; story **whole 2896/2889 ms**; market started=false; parked words starts **0 ms** after story, **whole 5389/5340 ms**; max depth 1, max line_queue 0 |
| `outside_leafwhisk_story_waits`: outside arc Leafwhisk plays, `_record(opening-lantern-words)` at +300 ms | Leafwhisk **cut at 302/4111 ms**; words starts 0 ms gap; pending empty, depth 0 (3 failed) | Leafwhisk **whole 4166/4111 ms**; `SPEECH388 park clip=opening-lantern-words playing=call-site-648cb2db`; pending `opening-lantern-words`, depth 1, line_queue 0; words starts **8 ms** after Leafwhisk, **whole 5380/5340 ms**; max depth 1, max line_queue 0 |

Totals: old **19 checks / 11 failures / exit 1**; final `4e48ea1` **19 checks
/ 0 failures / exit 0** (stderr 0 B both). The setup checks (armed arc through
`_enter()`, arc over and not speech-protected after `star-lantern-lit`,
classification sample) pass on both. (The first new run on `e75f22c` also gave
19/0; the final run in `regress2` on the committed `4e48ea1` tree is the one
quoted above.)

## 5. Test changes on purpose (no assertion lowered, counts unchanged)

- **`qa_402_story_outside_arc.gd`**: case D is now `outside_non_story_dropped`
  (same 2 checks: story whole plus market not started; non-story not parked);
  case E is now `leafwhisk_story_parks_behind_clip` (same 2 checks: Leafwhisk
  plays whole; story line parks in depth 1 and plays whole 0 ms after
  Leafwhisk ends). Header comment updated. Count stays **21**, cases A–C
  untouched. Final run on `4e48ea1`: **21/0 / exit 0 / 43 s** (headless; stderr
  133 B intermittent teardown leak). Case D: story whole 2966/2889,
  late_started=false, pending empty depth 0. Case E: Leafwhisk whole
  4173/4111 ms, words parked depth 1, starts 0 ms after, whole 5397/5340 ms.
  Cases A–C: story whole 2896–2959/2889, words/wick whole and gap 0–9 ms,
  depth 1.
- **`qa_396_story_vs_story.gd`**: case E (`outside_non_story_dropped`) now
  expects the market line dropped and the story line whole (same 2 checks;
  header updated). Count stays **23**, arc cases A–D untouched. Final run:
  **23/0 / exit 0 / 61 s** (headless; stderr 133 B); case E story whole
  2904/2889, late_started=false, pending empty depth 0.
- **`qa_392_opening_speech.gd`**: case (c) outside market check now expects
  the market line dropped and the story line whole (same 1 check; header
  updated). Count stays **21**; arc cases and outside `hour-hint` queue
  unchanged. Final run: **21/0 / exit 0 / 50 s** (headless; stderr 0 B);
  `outside_market_cuts_story` story whole 2923/2889, culprit_started=false,
  dropped=true, queue depth 0; `outside_queue` story whole 2890/2889,
  queued_at_trigger=true, `hour-hint` starts 0 ms after story ends.
- **`quest_campaign_smoke.gd`** (`4e48ea1`, 7+): only a wait of up to 8 s for
  `quest.definition.guide[0]` to be the playing clip after arrival, before the
  existing `Arrival speaks the adventure objective in <id>` check; no assertion
  changed or removed. Needed because the story look-ahead line now plays whole
  before the Words arrival guide (see §2). Final suite `quest_campaign`:
  **214 PASS / 0 FAIL**, exit 0.
- No other test-wait times were changed. `narration_smoke`'s first failed run
  (4 failures) was caused by the `_speak` guard firing inside the armed arc;
  the guard was limited to outside the arc to keep the arc behaviour unchanged,
  and the smoke passes 6/0 unchanged.

## 6. Regressions on the final committed tree `4e48ea1`

Regress script `godot/build/qa/404-work/run_regress2.ps1` (windowed 1920×1050
with `STARLIGHT_QA_GRABBER=0`, Dummy audio, `--qa-no-focus-pause`; `qa_392`,
`qa_396`, `qa_402`, `qa_404` headless). Logs in
`godot/build/qa/404-work/regress2/`.

| Run | Result | Time | Notes |
| --- | --- | ---: | --- |
| `qa_402_story_outside_arc.gd` | 21 / 0, exit 0 | 43 s | adjusted cases D/E, §5; stderr 133 B |
| `qa_404_story_protection.gd` | 19 / 0, exit 0 | 36 s | new probe, §4; stderr 0 B |
| `qa_396_story_vs_story.gd` | 23 / 0, exit 0 | 61 s | adjusted case E; stderr 133 B |
| `qa_392_opening_speech.gd` | 21 / 0, exit 0 | 50 s | adjusted case (c); outside queue unchanged |
| `qa_388_grove_speech.gd` | 20 / 0, exit 0 | 57 s | arrival 34.85 s, `story-grove-arrive` 6183/6169 ms, take delay 0.71 s, wick take whole 7079/5767 ms, queue max 1 |
| `qa_386_flow.gd` | 25 / 0, exit 0 | 111 s | `dead_max_s=6.18`, `dead_stretches=2`, `captions=8`, `puff_hint_drawn_ms=1544` |
| `qa_382_speech_order.gd` | 20 / 0, exit 0 | 60 s | `c_spark_shown_ms=5600`, `hint_cuts_spark=false` |
| `qa_380_flow.gd` | 12 / 0, exit 0 | 55 s | `opening_ready` 28.22 s, `first_new_zone` 45.13 s |

Smokes (`godot/build/qa/404-work/run_smokes_final.ps1`, logs
`godot/build/qa/404-work/smokes-final/`, run on committed `4e48ea1`):

| Run | Result | Exit |
| --- | --- | ---: |
| `opening_smoke` | 48 PASS / 0 FAIL | 0 |
| `narration_lifecycle_smoke` | 15 / 0 | 0 |
| `honey_personality_smoke` | `QA honey_personality: PASS` | 0 |
| `island_hours_smoke` | 288 / 0 | 0 |
| `adventure_smoke` (fixed-fps 60) | 140 / 0 | 0 |
| `narration_smoke` | 6 / 0 | 0 |
| `opening_quiet_smoke` | 6 / 0 | 0 |

The earlier smoke pass on `e75f22c` gave the same counts
(`godot/build/qa/404-work/smokes/`). The earlier regress pass
(`godot/build/qa/404-work/regress/`) has complete logs with the same counts
for seven probes, but its `probe402/probe.log` stops after a `SPEECH388 park`
line with no QA result and its `regress.log` holds only an interrupted start
line, so the `regress2` runs above are the evidence for all eight.

## 7. Full suite on the clean committed tree

`powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/404`

**First attempt on `e75f22c`** (moved to
`godot/build/qa/404-work/first-failed/`, console
`godot/build/qa/404-work/suite-console-first-failed.log`) reported
`tree=dirty` (an untracked record draft was in the tree), 76 entries, 3,460
PASS, 0 FAIL lines, exit 1: **`FAIL quest_campaign (exit=1 failures=1)`**,
`FAIL: Arrival speaks the adventure objective in words`. The draft was moved
to gitignored `404-work/`, the cause was fixed in `4e48ea1` (§2), and the
suite was rerun on the clean tree.

**Final run on clean committed `4e48ea1b41953f0e855ac8773156cef061784eed`**
(console log `godot/build/qa/404-work/suite-console.log`, summary
`godot/build/qa/404/suite-summary.txt`, gate folder 76 logs +
`suite-summary.txt`; summary date 11:44:30 UTC 18 Dec 2026):

```
suite run 2026-12-18 11:44:30 UTC
commit=4e48ea1b41953f0e855ac8773156cef061784eed
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Console: **76 `ok`, 0 `FAIL`**, `SUITE PASSED`. Key logs: `version_stamp` 9/0
at `godot-alpha.11.72`, `game_feel` 43/0, `reachability` 128/0 (126/126, 214
s), `voice_channel` 8/0, `quest_campaign` 0 failures (214 PASS), `guard_fixture`
expected exit 1 / 2 failures.

## 8. 11.72 seal and zip (unchanged before and after)

| File | sha256 before | sha256 after |
| --- | --- | --- |
| `godot/build/StarlightHollow-ally-11.72.zip` | `12bd72e85825b48fdeada388bc0e33f2eeb9798ac9cf267d98ab3322eb1a7dba` | `12bd72e85825b48fdeada388bc0e33f2eeb9798ac9cf267d98ab3322eb1a7dba` |
| `godot/build/windows-11.72-final/StarlightHollow.exe` | `73374f8b6bb0919bf39a18daffd38bd01cf8d51219e52e58afbb7012eeff3ab3` | `73374f8b6bb0919bf39a18daffd38bd01cf8d51219e52e58afbb7012eeff3ab3` |
| `godot/build/windows-11.72-final/SHA256SUMS` | `1d4467c6b3e1f2573ccf5473327e3a7a6d57e6413b1e2523ec9893bbbf24a902` | `1d4467c6b3e1f2573ccf5473327e3a7a6d57e6413b1e2523ec9893bbbf24a902` |
| `godot/build/windows-11.72-final/BUILD.txt` | `1ad2e1ed7532fd866e6d729d4d0bd868e3c8f2b76365c2a4e95990185caddc91` | `1ad2e1ed7532fd866e6d729d4d0bd868e3c8f2b76365c2a4e95990185caddc91` |

`seal-before.txt` and `seal-after.txt` in `godot/build/qa/404-work/` compare
equal (`diff` empty). `godot/VERSION` and `godot/project.godot` are unchanged
at `godot-alpha.11.72` (`git diff 50e1d17..HEAD -- godot/VERSION
godot/project.godot` empty). The seal and zip were only read.

## 9. Not covered / left open

- The probe runs headless on the Dummy audio driver with three clip ids
  (`story-open-four`, `opening-lantern-words`, `call-site-648cb2db`) plus the
  market line; it is not every clip or every caller, and shown ms are not an
  audio-device measurement. The arrival guide queue (`_story_intro`) is
  covered by `quest_campaign_smoke`, not by `qa_404`.
- The `_begin_play()` direct harness carve-out is kept on purpose: in the
  opening arc before `play_started_ms` is set, a non-story line can still cut a
  story line (narration_lifecycle_smoke behaviour). Real play always sets
  `play_started_ms` in `_enter()`.
- Inside the armed opening arc `_speak`'s direct callers keep their pre-404
  behaviour; the new `_speak` guard applies only outside the arc. Both
  `MOSSY_FACT` call sites are already gated `if not _opening_arc()`, so in the
  arc only `station.narrated` (shape station lesson lines) reaches `_speak`,
  and it can still cut a playing story line there (405 measured 302/2889 ms);
  `narration_smoke` relies on that old direct `_speak` cut in the arc. Direct
  `_record` lines in the arc are governed by the unchanged 392/396/402 guards.
- A non-story arrival guide that meets a playing story line now queues as WAIT
  in `line_queue` and speaks after the story line ends; this changes its timing
  (not its eventual speech) and was only exercised in the Words arrival by the
  campaign smoke.
- Non-story lines meeting non-story clips are unchanged: a non-story line that
  arrives while Leafwhisk plays still cuts Leafwhisk (and would clear a story
  line parked behind it through `_speak`). Only a playing story line is
  protected from non-story speech, as asked.
- WAIT lines, `opening-spark-hint`, zone-intro park and owner-slot rules were
  not changed; the probes cover the named cases, not every queue interleaving.
- No child or human playtest, no voice listening, no controller/touch/ROG Ally
  hardware run. No version bump, stamp, export, rebuild, seal or zip change;
  the shipped 11.72 pack does not contain this change or any of the new
  probes/tools/tests (the pack still carries the 11 pre-existing
  `world/qa_*.gd` scripts plus their `.remap`/`.gdc` files, including the
  pre-400 `world/qa_first_five.gdc`, as recorded in 399/403; 405 re-checked
  2,200 entries, 0 `tests/`, 0 `tools/`, 0 new probe entries).
- `qa_404` extends `SceneTree` directly (like `qa_402`), so it has no `qa_base`
  script-error guard; it prints its own `QA qa_404` count and exits 1 on
  failure. `qa_404` is not in `run_suite.sh`.

## 10. Commits

- `e75f22c0f40ecc48bf58c67cfdd2f750a2208d` `404: protect story lines from
  non-story speech and park behind Leafwhisk` (`godot/world/meadow.gd` 30+/5−,
  `qa_404_story_protection.gd` 515+ + `.uid` 1+,
  `qa_392_opening_speech.gd` 4+/3−, `qa_396_story_vs_story.gd` 11+/11−,
  `qa_402_story_outside_arc.gd` 47+/28−).
- `4e48ea1b41953f0e855ac8773156cef061784eed` `404: queue the arrival objective
  behind a playing story line` (`godot/world/meadow.gd` 6+,
  `godot/tests/quest_campaign_smoke.gd` 7+).
- This record commit (docs only: this record, `HANDOFF.md`, `MISSION_STATE.md`);
  HEAD = origin, tree clean.
