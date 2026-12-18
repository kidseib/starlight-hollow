# 396 — Park a later story line behind a playing story line in the opening arc

Date: 18 December 2026. Branch `godot-development`. Start HEAD = origin
`8bd2d37b23179efd0fa5fc32b338e013bb6cf0c7` (`395: add the independent audit of
the 11.71 cut and correct its record`), tree clean. Code commit:
`43ee0075e8dcabaf0d77a946dd4ab8877e0f23ac` (`396: park a later story line behind
a playing story line in the opening arc`). Record commit:
`181e03f94a44ac04602d27d72622c1628401f01c` (`396: record the parked story line
rule and its measurements`), docs only on top of `43ee007`; HEAD = origin, tree
clean. Version stays
`godot-alpha.11.71`; no stamp, export, seal, rebuild, art, story text, caption
or voice change.

## 1. What changed and where

Code commit `43ee0075e8dcabaf0d77a946dd4ab8877e0f23ac`: 5 files, 523+/2−.
Runtime change is `godot/world/meadow.gd` only, **8+/1− (9 changed lines)**. The
rest: new probe `godot/tools/qa/qa_396_story_vs_story.gd` (504 lines) + `.uid`
(`uid://cpswrv7jye0la`), not in `run_suite.sh`; two test waits adapted to the
intended new order (§4).

- **`_record` guard** (line 1310, guard around line 1335). The order is:
  1. parse (`SpeechPolicy.parse`); null returns;
  2. WAIT conversation line (`parsed.policy == WAIT and voice.playing`) appends
     to `line_queue` and returns — unchanged (392 rule);
  3. the opening-arc guard now reads:
     `if _opening_speech_protected() and voice.playing and _is_story_clip(_voice_stream_id()):`
     - new line is a story line (`_is_story_clip(parsed.clip)`):
       `_park_story_line(line, "story_waits")` and return;
     - otherwise: `_note_speech_drop(parsed.clip, "non_story_cuts_story")` and
       return (same 392 drop rule and why string);
  4. otherwise the normal narration log, `note_line` and `_speak`.

  This is the only runtime line that changed. It covers every caller that goes
  through `_record`: a direct `_record` story line, `_on_island_narrated` story
  lines other than the zone intro/owner branches, `_opening_found` reward lines
  and `_on_rescue_cleared`, `_opening_complete` guide lines, `_opening_starling`,
  and the closing lantern lines.
- **What happens to the later story line.** It is parked in the one pending
  slot (`queued_recording`) with `_park_story_line(line, "story_waits")`. The
  playing story line is not stopped and plays whole. At its end the unchanged
  `_finish_recording` drains `queued_recording` first (before `line_queue` and
  before the 382 opening-clip finish guard), so the parked story line starts 0 ms
  after the story line ends and plays whole. If the one pending slot already
  holds a line, `_park_story_line` drops the older pending line with
  `SPEECH388 drop clip=<old> playing=<playing> why=story_waits` and stores the
  newer line; one `SPEECH388 park clip=<new> playing=<playing>` line is printed
  for the parked line. Both logs are the existing 388 logs; no new prefix or
  why string was added.
- **Forced story lines also park.** `_record` does not exempt `SpeechPolicy.MODE
  FORCE` story lines (for example `opening-spark-found`, `opening-one`/`two`/
  `three`, `opening-mossy`, `opening-grove`). In the natural opening this means
  the First Spark reward line now waits for the playing `story-open-three` line
  to finish instead of cutting it at ~0.3 s (see §4 and §5).
- **Unchanged rules.** The 388 pending-slot limit (one `queued_recording` slot),
  the 388 zone-intro park (`_on_island_narrated`), the 388/392 non-story drop
  (`non_story_cuts_story`), the 392 classification (`_is_story_clip`,
  `_is_opening_hint_clip`, zone lantern light/leave, `story-*`, `opening-*`
  minus five hint ids), the 392 WAIT-first rule, the `opening-spark-hint` hold
  in `line_queue`, the zone-lantern owner park/full-slot drop
  (`owner_slot_full_story`), the `_opening_speech_protected()` gate
  (`_opening_arc() and play_started_ms > 0`), the 382 finish guard and
  `_queue_or_record` are unchanged. Outside the armed opening arc the old
  out-of-arc policy is unchanged: a story line can still cut a story line.

## 2. Why the later story line waits (and is not dropped or replayed)

A story line is a chapter beat (guardian line, lantern owner line, opening story
line, reward/progress line). Its words still make sense right after the current
story line, and the opening arc already has exactly one pending slot for story
lines (388: zone-intro park, wick-take park, opening-line park). Putting the
later story line there keeps the one-channel rule, keeps every story line whole
and in order, and uses the existing replacement log when a newer story beat
arrives before the slot drains. Non-story lines keep the 392 rule: a cut-style
non-story line that meets a playing story line is dropped (`non_story_cuts_story`)
because its moment has passed; a WAIT conversation line still waits in
`line_queue`; `opening-spark-hint` is still held in `line_queue`.

## 3. Probe `godot/tools/qa/qa_396_story_vs_story.gd`

Headless `SceneTree` probe on a fresh save (`user://qa-396-<ticks>`). It enters
through `game._enter()` (Play gate armed), waits for silence, plays a real story
clip, triggers the later line at 300 ms into it, and watches the HUD caption,
the voice stream id and `voice.playing` to measure each line's start, end,
shown ms, clip length, gap and queue depth (`line_queue.size()` plus the one
pending slot). Real clips play in real time on the Dummy audio driver. Not in
`run_suite.sh`.

Run command (`godot/build/qa/396/tools/run_probe396.ps1 -Tag old|new`):
`.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --path godot
--audio-driver Dummy --qa-no-focus-pause --script
res://tools/qa/qa_396_story_vs_story.gd`.
Old run: `8bd2d37` working tree, probe file new and untracked (`-Tag old`,
16:21:22 local = 00:21:22 UTC, exit 1, 44 s). New run: the tree that became
`43ee007`, with the same probe file (`-Tag new`, 00:22:29 UTC, exit 0, 57 s).
Both probe runs and the §5 regressions/smokes ran **before** code commit
`43ee007` (00:40:09 UTC); only the §6 suite ran on the committed `43ee007`. The
probe file was not edited between the two runs. The 397 audit re-ran both on
committed `8bd2d37` (worktree) and `181e03f` and reproduced both results.

Whole rule: `shown_ms >= clip_len_ms − 180`. Parked gap: start of later line
minus end of the playing line's row; accepted −20..700 ms (new measured 0 ms here;
the 397 audit measured 0 ms in four cases and 7 ms in `pending_replaced`).

| Case | Old `8bd2d37` | New `43ee007` |
|---|---|---|
| `direct_story_record`: direct `_record(opening-lantern-words)` while `story-open-four` (2889 ms) plays | story **cut at 305/2889 ms**; words started 0 ms after trigger; pending empty, depth 0; 2 of 4 checks failed (story whole, pending/depth) | story **whole 2884/2889 ms**; park logged `SPEECH388 park clip=opening-lantern-words playing=story-open-four`; pending `opening-lantern-words`, depth 1, line_queue 0; words starts **0 ms** after story end, **whole 5388/5340 ms**; max depth 1, max line_queue 0 |
| `pending_replaced`: direct `_record(opening-lantern-words)` then direct `_record(opening-lantern-wick-take)` while `story-open-four` plays | story **cut at 304/2889 ms**; words started, wick started 164 ms after the cut row; pending empty, depth 0; older_started=true; 4 of 5 checks failed | story **whole 2964/2889 ms**; first pending `opening-lantern-words`, then `SPEECH388 drop clip=opening-lantern-words playing=story-open-four why=story_waits` and `SPEECH388 park clip=opening-lantern-wick-take playing=story-open-four`; pending `opening-lantern-wick-take`, depth 1, line_queue 0; older never starts (older_started=false); wick starts **0 ms** after story end, **whole 5858/5767 ms**; max depth 1 |
| `forced_story_record`: `_record(SpeechPolicy.forced(opening-lantern-words))` while `story-open-four` plays | story **cut at 302/2889 ms**; words started 0 ms after trigger; pending empty; 2 of 4 checks failed | story **whole 2959/2889 ms**; words parked (pending `opening-lantern-words`, depth 1, line_queue 0); starts **0 ms** after story end, **whole 5390/5340 ms**; max depth 1 |
| `opening_story_playing`: `opening-lantern-words` (5340 ms) plays, direct `_record(story-grove-arrive)` | opening-lantern-words **cut at 306/5340 ms**; `story-grove-arrive` started 0 ms after trigger; pending empty; 2 of 4 checks failed | opening-lantern-words **whole 5381/5340 ms**; `SPEECH388 park clip=story-grove-arrive playing=opening-lantern-words`; pending `story-grove-arrive`, depth 1, line_queue 0; starts **0 ms** after it ends, **whole 6222/6169 ms**; max depth 1 |
| `outside_story_cuts`: after `star-lantern-lit`, direct `_record(opening-lantern-words)` while `story-open-four` plays | story cut at 304/2889 ms; words starts 3 ms after trigger; pending empty, depth 0 (passed) | story cut at 304/2889 ms; words starts 3 ms after trigger; pending empty, depth 0 (passed, unchanged policy) |

Totals: old **23 checks / 10 failures / exit 1 / 44 s**
(`godot/build/qa/396/probe-old/probe.log`: 13 PASS lines, 10 FAIL lines); new
**23 checks / 0 failures / exit 0 / 57 s**
(`godot/build/qa/396/probe-new/probe.log`: 23 PASS lines, 0 FAIL). The old
"starts after the story ends, gap 0 ms" checks passed only because the old code
cut the story at the trigger and the newer line started at once; the old
failures are the story-whole and pending/depth/older-never checks.

## 4. Test waits adapted because behaviour changed on purpose

No check was weakened: labels and assertions are the same; only the wait after
the intended park was made long enough for the queue to drain.

1. **`godot/tools/qa/qa_382_speech_order.gd`** (4+/1−): scenario 1(c) waits for
   the First Spark caption after `opening.spark_target.zap()`. With 396 the
   First Spark line (`opening-spark-found`, a story line) parks behind the
   playing `story-open-three` (4172 ms clip) and starts when that ends, so    the old 2.0 s wait failed: first 396 run of this probe **20 checks / 1 failure /
   exit 1 / 57 s**, `FAIL: (c) the First Spark line starts from a real zap`
   (the caption arrived after `story-open-three` ended; `c_spark_shown_ms=5597`,
   `hint_cuts_spark=false`). That first failure log is overwritten by the final
   run and not kept; the 397 audit reproduced it on the 396 code with a 2.0 s
   copy (20/1, exit 1, 57 s). The wait is now **8.0 s** (line 198) with a 396
   comment. Final run: **20/0 / exit 0 / 58 s**; `c_spark_shown_ms=5591`,
   `hint_cuts_spark=false hint_shown_ms=-1`, `b_opening_three_shown_ms=4840`,
   `a_lantern_shown_ms=3425`, `d_quip started=false`.
2. **`godot/tests/island_hours_smoke.gd`** (6+): the Page Puff sleepy-ending
   checks run while `opening-lantern-words` is playing. `story-page-mossy` is a
   story line and now parks (`SPEECH388 park clip=story-page-mossy
   playing=opening-lantern-words`) instead of cutting, so the old same-frame
   channel check failed: first 396 smoke run **286 PASS / 2 FAIL / exit 1**:
   `FAIL: Picking the sleepy ending plays the exact sleepy line and caption`
   and `FAIL: The sleepy line stays on the channel after the nearby lesson
   tick`. The smoke now waits up to 8 s for the exact clip and caption on the
   channel before the same two checks (line 560–566); both check labels are
   unchanged. Final run: **288 PASS / 0 FAIL / exit 0**. The first failed run's
   log is overwritten by the final run and not kept; the 397 audit did not
   re-run the smoke without the wait.
3. **383 speech probe** (`godot/build/qa/383-audit/tools/qa_383_speech_order.gd`,
   gitignored audit copy, not changed): same 2.0 s First Spark caption wait.
   Stock run on 396: **23 checks / 1 failure / exit 1 / 82 s**, the one failure
   `(c) the First Spark line starts from spark_target.zap()` (the next check,
   `hint_cuts_spark=false`, `c_spark_shown_ms=5595`, passes). For a clean
   regression number a 396 copy was made in gitignored
   `godot/build/qa/396/tools/qa_383_speech_order.gd` with only that wait changed
   from 2.0 to 8.0 s (line 165): **23/0 / exit 0 / 83 s**
   (`godot/build/qa/396/probe383-396/probe.log`). The 383 audit file itself was
   left untouched.

## 5. Regressions (all on the 396 code, working tree before code commit
`43ee007` at 00:40:09 UTC; runs 00:28:01–00:38:53 UTC)

Headless smokes (`godot/build/qa/396/tools/run_smokes396.ps1`, final clean log
`godot/build/qa/396/smokes.log`, 00:36:57–00:38:53 UTC on 18 Dec; direct
`Godot --headless --audio-driver Dummy --qa-no-focus-pause --path godot
--script res://tests/<name>.gd`; `adventure_smoke` adds `--fixed-fps 60`):

| run | result | exit |
|---|---|---:|
| `opening_smoke` | 48 PASS / 0 FAIL | 0 |
| `narration_lifecycle_smoke` | 15 / 0 | 0 |
| `honey_personality_smoke` | `QA honey_personality: PASS` | 0 |
| `island_hours_smoke` | 288 / 0 | 0 |
| `adventure_smoke` (`--fixed-fps 60`) | 140 / 0 | 0 |
| `narration_smoke` | 6 / 0 | 0 |
| `opening_quiet_smoke` | 6 / 0 | 0 |

(The first smoke run at 00:23:38–00:25:31 UTC had `island_hours_smoke` 286/2
before the §4 wait fix; the final log above is after the fix. All other six
passed in that first run with the same counts.)

Flow/speech probes (`godot/build/qa/396/tools/run_regress396.ps1`, log
`godot/build/qa/396/regress.log`, 00:28:01–00:35:04 UTC; windowed 1920×1050,
Dummy audio, `STARLIGHT_QA_GRABBER=0`, `--qa-no-focus-pause`; `qa_392` headless):

| run | result | time | measured notes (393/392 baseline in brackets) |
|---|---|---:|---|
| `qa_380_flow.gd` | 12 / 0, exit 0 | 52 s | `opening_ready` 28.35 s (393: 28.38), `first_new_zone` 45.63 s (393: 45.59) |
| `qa_382_speech_order.gd` | 20 / 0, exit 0 | 58 s | §4 wait 8.0 s; `c_spark_shown_ms=5591`, `b_opening_three_shown_ms=4840`, `a_lantern_shown_ms=3425` |
| 383 speech probe, stock | 23 checks / **1 failure**, exit 1 | 82 s | `(c) the First Spark line starts from spark_target.zap()` 2.0 s wait; `c_spark_shown_ms=5595` |
| 383 speech probe, 396 copy (8.0 s wait) | 23 / 0, exit 0 | 83 s | `a_lantern_shown_ms=3447`, same other checks |
| `qa_386_flow.gd` | 25 / 0, exit 0 | 108 s | `grove_arrive` 40.29 s, `ev=wick` 47.77 s / `wick_taken` 47.87 s, `grove_lantern_lit` 57.72 s, `dead_max_s=6.18`, `dead_stretches=2`, `captions=8`, `puff_hint_drawn_ms=1570` (393: dead_max 6.16, puff 1542) |
| `qa_388_grove_speech.gd` | 20 / 0, exit 0 | 55 s | arrival 35.08 s, `story-grove-arrive` start 37.29 s shown 6255/6169 ms, `wick_take` 42.83 s, `opening-lantern-wick-take` start 43.54 s delay 0.72 s shown 7151/5767 ms, queue max 1; 5 Grove drops and 1 park (same as 392); see note below |
| `qa_392_opening_speech.gd` | 21 / 0, exit 0 | 48 s | 392 cases unchanged: eight named lines dropped, `owner_slot_full_story`, zone intro parked gap 0 ms, pending slot gap 8 ms, outside market cuts 306/2889 ms gap 4 ms, outside `hour-hint` queues and starts 0 ms after story end |

Natural opening observation in the `qa_388` log (fast QA route; route checks
all pass): the opening rewards now park behind the story line instead of cutting
it — `SPEECH388 park clip=opening-spark-found playing=story-open-three`,
`park clip=opening-mossy-7e6e3a7f playing=opening-spark-found`,
`park clip=opening-one-21bd69ea playing=opening-mossy-7e6e3a7f`,
`park clip=opening-two-8bf026f4 playing=opening-one-21bd69ea` then `drop
clip=opening-two-8bf026f4 playing=opening-one-21bd69ea why=story_waits`,
`park clip=opening-three-addf58c5 playing=opening-one-21bd69ea` then `drop
clip=opening-three-addf58c5 playing=opening-one-21bd69ea why=story_waits`,
`park clip=opening-grove-c5a4a514 playing=opening-one-21bd69ea`, then at the
Grove the five cues dropped and `opening-lantern-wick-take` parked behind
`story-grove-arrive` as before. `opening-two` and `opening-three` are superseded
pending lines (the 388 single-pending-slot rule; the QA route collects
sunbeams faster than speech). `opening-grove` parks and plays after the story
line; `story-grove-arrive` and `opening-lantern-wick-take` measurements are
unchanged in range.

## 6. Full suite on the clean committed tree

`powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/396`
on clean committed `43ee0075e8dcabaf0d77a946dd4ab8877e0f23ac`, started
00:40:14 UTC, summary written 01:01:40 UTC 18 Dec 2026 (console log
`godot/build/qa/396/suite-console.log`, summary
`godot/build/qa/396/suite-summary.txt`). `suite-summary.txt`:

```
suite run 2026-12-18 01:01:40 UTC
commit=43ee0075e8dcabaf0d77a946dd4ab8877e0f23ac
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Console: 76 `ok` lines, 0 runner `FAIL` lines; `guard_fixture` is the one
expected loud crash (`ok guard_fixture (expected loud crash: exit=1
failures=1)`). Key suite logs: `version_stamp.log` 9 PASS / 0 FAIL at
`godot-alpha.11.71`; `game_feel.log` 43/0; `reachability.log`
`QA qa_327_reach: 128 check(s), 0 failure(s), 214 s` (`REACH327 summary:
126/126 taken, 0 failures`); `voice_channel.log` `QA qa_voice_channel: 8
check(s), 0 failure(s), 17 s`; `island_hours.log` 288 PASS / 0 FAIL with the
§4 wait loop. The probe `qa_396_story_vs_story.gd` is not in `run_suite.sh`
and adds no suite entry.

## 7. What is not covered

- One playing story clip per probe case (`story-open-four`, 2889 ms, and
  `opening-lantern-words`, 5340 ms); the probe does not sweep every clip in the
  game. It runs headless on the Dummy audio driver, so shown ms include frame
  and voice-stop latency and are not an audio-device measurement.
- No child or human playtest, no voice listened to, no controller/touch/ROG Ally
  hardware. The fast QA route drops `opening-two` and `opening-three` as
  superseded pending lines; whether a fast child also loses a progress line
  this way (or hears the First Spark line ~2.7 s later, after `story-open-three`)
  is not observed with a child. The 388 pending rule is unchanged by design.
- The park rule is armed only when `_opening_speech_protected()` is true
  (`_opening_arc()` and `play_started_ms > 0`, set by `_enter`). A harness that
  calls `_begin_play()` directly keeps the old cut behaviour, as 392 notes.
  Outside the opening arc a story line can still cut a story line (probe case
  `outside_story_cuts`).
- Story classification is unchanged from 392: a new story line must use a story
  marker (`story-*`, `opening-*` except the five hint ids, or a zone lantern
  light/leave id) or it is treated as non-story and dropped behind a story line;
  a new non-story line must avoid those markers or it is treated as story.
- A WAIT conversation line and `opening-spark-hint` behind an `opening-*` story
  clip still stay queued past that clip's end (382 finish guard unchanged; not
  remeasured here; earlier 393 measurement). The 396 probe has no WAIT case;
  `qa_voice_channel` in the suite covers WAIT.
- A zone-lantern owner line that arrives while a story plays with a free pending
  slot still parks via `_defer_opening_line` (unchanged, not logged); with the
  slot full it drops `owner_slot_full_story` (unchanged).
- The stock 383 audit probe keeps its 2.0 s wait and reports 1 failure; only the
  gitignored 396 copy with the 8.0 s wait passes. `qa_396` is not in
  `run_suite.sh`; the suite does not count it. 380/382/383/386/388/392 probes
  are not in the suite.
- `line_queue` is still uncapped; only the parked-story slot is single.

## 8. Left alone (as the brief asked)

Version stays `godot-alpha.11.71`; no stamp, export, seal, rebuild. Not touched:
`meadow.gd` comment 646 vs 672 ms, stale `found_secret.gd` bind comment,
`clear_hint()` on wind props, hint carry across zone travel, crouch prompt veil
gate. No art, story text, caption, voice or line-over-12-words change. The
388/392 log prefix `SPEECH388` and why strings (`non_story_cuts_story`,
`owner_slot_full_story`, `story_waits`) are unchanged.

## 9. Commits

- `43ee0075e8dcabaf0d77a946dd4ab8877e0f23ac` `396: park a later story line behind
  a playing story line in the opening arc` (`godot/world/meadow.gd` 8+/1−,
  `godot/tools/qa/qa_396_story_vs_story.gd` 504+, `.uid` 1+,
  `godot/tools/qa/qa_382_speech_order.gd` 4+/1−,
  `godot/tests/island_hours_smoke.gd` 6+).
- `181e03f94a44ac04602d27d72622c1628401f01c` `396: record the parked story line
  rule and its measurements` (docs only: `docs/qa/396-story-vs-story.md` 284+,
  `HANDOFF.md` 2+, `MISSION_STATE.md` 3+/1−); HEAD = origin, tree clean.

## 10. Audit (397)

`docs/qa/397-audit.md` is the independent audit of this record and commits
`43ee007` / `181e03f`: verdict PASS WITH CORRECTIONS. The corrections are
docs-only in this record and in `HANDOFF.md`/`MISSION_STATE.md` (§3, §4, §5 and
§10 here: run provenance before the code commit, retention notes, parked-gap
wording, record commit hash); no code, probe, test or artefact was changed.
