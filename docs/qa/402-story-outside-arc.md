# 402 — Park a later story line behind a playing story line anywhere in play

Date: 18 December 2026  
Branch: `godot-development`  
Start HEAD = origin: `0f5f2ae` (401 record), tree clean, version
`godot-alpha.11.72`.  
Code commit: `e7d4297989705c5099529a6268c1777e15b842ef` (4 files, 541+/16−),
then this record commit on top.

No game behaviour change beyond the one speech rule, no version bump, no
export, no seal or zip change. `godot/VERSION` is still `godot-alpha.11.72`.

## 1. What changed

| File | Change |
| --- | --- |
| `godot/world/meadow.gd` (8+/4−) | `_record` only. The story-vs-story park guard is lifted out of `_opening_speech_protected()`. A line parsed as a story line (`_is_story_clip(parsed.clip)`) that arrives while a story clip is playing (`voice.playing and _is_story_clip(_voice_stream_id())`) now parks with `_park_story_line(line, "story_waits")` **anywhere in play**. The non-story drop rule (`non_story_cuts_story`) stays inside the armed opening arc. The WAIT conversation check above the guard is unchanged. No new log prefix, why string, or slot: the 388 `SPEECH388 park` / `SPEECH388 drop ... why=story_waits` lines are the same. |
| `godot/tools/qa/qa_402_story_outside_arc.gd` (517 lines) + `.uid` | New headless probe (not in `run_suite.sh`). Runs the same rule outside the opening arc (`star-lantern-lit` set): direct story line parks, newer parking replaces older, forced story line parks, non-story line still cuts, Leafwhisk recorded open case. |
| `godot/tools/qa/qa_396_story_vs_story.gd` (15+/12−) | Case E now uses the non-story market line (`market-price-b886636c`) so it checks the out-of-arc **non-story** cut that stays unchanged (it previously used a story line and expected a cut, which the 402 rule changes on purpose). Header comment updated. Check count stays 23; arc cases A–D untouched. |

Unchanged by design: story classification (`_is_story_clip`: zone lantern
light/leave lines, `story-*`, `opening-*` except the five hint ids), the single
pending slot (newer replaces older), `_finish_recording` draining
`queued_recording` first, WAIT lines in `line_queue`, `opening-spark-hint`
hold, the 388 zone-intro park branch, the 392 owner-slot rule
(`owner_slot_full_story`), 380/382/386/388/392 protections, `_queue_or_record`,
`_on_island_narrated`, `_speak`, and all timing numbers.

## 2. What the lift does and does not touch outside the arc

- A story line meeting a playing story line outside the arc: plays whole; the
  new line parks in the one pending slot; at the story end `_finish_recording`
  drains it, so it starts 0 ms after and plays whole. Forced story lines park
  the same way (as in the arc since 396).
- A non-story line meeting a playing story line outside the arc: unchanged, it
  still cuts the story line (`_record` falls through to `_speak`) and is not
  parked.
- **Recorded open case, now measured:** a story line that calls `_record` while
  the non-story Leafwhisk hint clip (`call-site-648cb2db`, 4111 ms) plays still
  cuts it (303/4111 ms shown, story line starts 2 ms after trigger, pending
  empty, depth 0). Same on old and new code; the Leafwhisk clip is non-story, so
  the story-vs-story rule does not apply.
- **Found during the probe run, not changed:** outside the opening arc Honey's
  idle quips are not muted (the `_opening_arc()` mute is arc-only). A Honey quip
  is a non-story line, so by the unchanged out-of-arc non-story rule it cuts a
  playing story line; because `_speak` clears `queued_recording` for a non-forced
  line, it also clears a parked story line. Seen in the first probe run at
  19,839 ms: quip `honey-the-grass-is-soft-here-i-ve-been-fca25aa49b6c` cut
  `story-open-four` at 309/2889 ms and dropped the parked
  `opening-lantern-words` (case C, 3 failures). The probe now calls the game's
  own `_protect_handoff(600.0)` after `_enter()` to hold idle quips for its
  short run, so the quip did not touch the final measurements. This is the
  unchanged out-of-arc non-story policy, not a regression from 402; left alone
  as the brief asked.
- WAIT conversation lines still queue above the guard, outside and inside the
  arc (qa_392 `outside_queue`: `hour-hint` queued, story whole 2907/2889 ms,
  `hour-hint` starts after it).

## 3. Probe `godot/tools/qa/qa_402_story_outside_arc.gd`

Headless `SceneTree` probe on a fresh save (`user://qa-402-<ticks>`), Dummy
audio. It enters with `game._enter()`, sets `progress.story["star-lantern-lit"]`,
checks `not _opening_arc()`, holds Honey quips with `_protect_handoff(600.0)`,
then plays real clips and triggers lines at 300 ms into the playing line,
measuring HUD caption, `_voice_stream_id()`, `voice.playing`, queue depth
(`line_queue.size()` plus the pending slot), start/end/shown ms and clip length.
Not in `run_suite.sh`.

Run command: `.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --path godot --audio-driver Dummy --qa-no-focus-pause --script res://tools/qa/qa_402_story_outside_arc.gd`.

Old run: clean detached worktree at `0f5f2ae` in the system temp folder
(`C:\Users\error\AppData\Local\Temp\starlight402old`, import exit 0, 95 s,
probe file copied in identical; worktree removed after the run). New run: the
working tree with the `meadow.gd` change (the tree that became `e7d4297`).
Both logs in `godot/build/qa/402-work/{old,new}/probe.log`; stderr 0 B both.

Whole rule: `shown_ms >= clip_len_ms − 180`. Parked gap accepted −20..700 ms.

| Case | Old `0f5f2ae` (exit 1, 24 s) | New `e7d4297` tree (exit 0, 32 s) |
| --- | --- | --- |
| `outside_direct_story_record`: `story-open-four` (2889 ms) plays, direct `_record(opening-lantern-words)` at 300 ms | story **cut at 302/2889 ms**; words started 0 ms after trigger; pending empty, depth 0 (2 failed: story whole, pending/depth) | story **whole 2942/2889 ms**; `SPEECH388 park clip=opening-lantern-words playing=story-open-four`; pending `opening-lantern-words`, depth 1, line_queue 0; words starts **0 ms** after story end, **whole 5388/5340 ms**; max depth 1, max line_queue 0 |
| `outside_pending_replaced`: direct `_record(opening-lantern-words)` then `_record(opening-lantern-wick-take)` while `story-open-four` plays | story **cut at 302/2889 ms**; words started, wick started 160 ms after the cut row; pending empty, depth 0; `older_started=true` (4 failed) | story **whole 2966/2889 ms**; `park clip=opening-lantern-words`, then `drop clip=opening-lantern-words playing=story-open-four why=story_waits` and `park clip=opening-lantern-wick-take`; pending `opening-lantern-wick-take`, depth 1, line_queue 0; `older_started=false`; wick starts **0 ms** after story end, **whole 5850/5767 ms**; max depth 1 |
| `outside_forced_story_record`: `_record(SpeechPolicy.forced(opening-lantern-words))` while `story-open-four` plays | story **cut at 303/2889 ms**; words started 0 ms after trigger; pending empty, depth 0 (2 failed) | story **whole 2966/2889 ms**; words parked, depth 1, line_queue 0; starts **0 ms** after story end, **whole 5388/5340 ms**; max depth 1 |
| `outside_non_story_still_cuts`: direct `_record(market-price-b886636c)` while `story-open-four` plays | story cut at 304/2889 ms, market started 3 ms after trigger, pending empty, depth 0 (passed) | story cut at 305/2889 ms, market started 4 ms after trigger, pending empty, depth 0 (passed, unchanged) |
| `leafwhisk_non_story_clip_cut`: `call-site-648cb2db` (4111 ms) plays, direct `_record(opening-lantern-words)` at 300 ms | Leafwhisk cut at 305/4111 ms, words started 2 ms after trigger, pending empty, depth 0 (passed) | Leafwhisk cut at 303/4111 ms, words started 2 ms after trigger, pending empty, depth 0 (passed, unchanged) |

Totals: old **21 checks / 8 failures / exit 1 / 24 s**; new **21 checks /
0 failures / exit 0 / 32 s**. The two setup checks (entered arc, arc over,
classification) and the two unchanged-policy cases pass on both.

## 4. Test change on purpose: `qa_396_story_vs_story.gd` case E

The 396 probe checked the old out-of-arc policy with a story line cutting a
story line (`outside_story_cuts`), which 402 changes on purpose. Case E now
uses the non-story market line (`game.catalog.hub.market.items[0].quote`,
`market-price-b886636c`) and checks that it still cuts and is not parked;
labels updated to say non-story. Count stays 23; arc cases A–D and their
assertions are unchanged. Run on the change: **23 checks / 0 failures /
exit 0 / 57 s** (`godot/build/qa/402-work/regress/probe396/probe.log`;
`MEASURE396 case=outside_non_story_cuts story_shown_ms=306/2889 late_gap_ms=5
pending= depth_at_trigger=0`). The 402 probe carries the story-line-outside-arc
proof.

## 5. Regressions on the changed tree (before the code commit; logs `godot/build/qa/402-work/regress/` and `.../smokes/`)

Regress script `run_regress.ps1` (windowed 1920×1050 with
`STARLIGHT_QA_GRABBER=0`, Dummy audio, `--qa-no-focus-pause`; `qa_392` and
`qa_396` headless):

| Run | Result | Time | Notes |
| --- | --- | ---: | --- |
| `qa_396_story_vs_story.gd` | 23 / 0, exit 0 | 57 s | case E non-story market cut 306/2889 ms, gap 5 ms |
| `qa_392_opening_speech.gd` | 21 / 0, exit 0 | 46 s | `zone_intro_parked` gap 0 ms; `pending_slot` gap 8 ms; outside market cuts 304/2889 ms gap 4 ms; outside `hour-hint` queues and starts after story whole 2907/2889 ms; 8 registered cues dropped |
| `qa_388_grove_speech.gd` | 20 / 0, exit 0 | 54 s | arrival 34.85 s, `story-grove-arrive` start 37.00 s shown 6195/6169 ms, `wick_take` 42.46 s, `opening-lantern-wick-take` start 43.20 s delay 0.74 s shown 7087/5767 ms, `queue_max=1` |
| `qa_386_flow.gd` | 25 / 0, exit 0 | 107 s | `dead_max_s=6.21`, `dead_stretches=2`, `captions=8`, `puff_hint_drawn_ms=1504`, `glide_hint_drawn_ms=0` |
| `qa_382_speech_order.gd` | 20 / 0, exit 0 | 57 s | `c_spark_shown_ms=5607`, `hint_cuts_spark=false`, `b_opening_three_shown_ms=4846`, `a_lantern_shown_ms=3453`, `d_quip started=false` |
| `qa_380_flow.gd` | 12 / 0, exit 0 | 52 s | route checks pass |

Smokes (`run_smokes.ps1`, headless Dummy audio; `adventure_smoke` adds
`--fixed-fps 60`):

| Run | Result | Exit |
| --- | --- | ---: |
| `opening_smoke` | 48 PASS / 0 FAIL | 0 |
| `narration_lifecycle_smoke` | 15 / 0 | 0 |
| `island_hours_smoke` | 288 / 0 | 0 |
| `adventure_smoke` | 140 / 0 | 0 |
| `narration_smoke` | 6 / 0 | 0 |
| `opening_quiet_smoke` | 6 / 0 | 0 |

## 6. Full suite on the clean committed tree

`build/qa/402` did not exist before the run; all own logs are in gitignored
`godot/build/qa/402-work/`. Command:
`powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/402`
on clean committed `e7d4297989705c5099529a6268c1777e15b842ef`. Summary written
2026-12-18 09:49:58 UTC (`suite-summary.txt`):

```
suite run 2026-12-18 09:49:58 UTC
commit=e7d4297989705c5099529a6268c1777e15b842ef
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Console: 76 `ok` lines, 0 runner `FAIL` lines (`suite_exit=0`); per-log `^PASS`
sum 3,461, `^FAIL` 0. `guard_fixture` is the one expected loud crash
(`ok guard_fixture (expected loud crash: exit=1 failures=2)`). Key logs:
`version_stamp` 9/0 at `godot-alpha.11.72`, `game_feel` 43/0,
`reachability` 128/0 (126/126 taken, 215 s), `voice_channel` 8/0 (17 s),
`island_hours` 288/0.

## 7. 11.72 seal and zip

Re-hashed before any work and after the suite: **unchanged**. Zip
`godot/build/StarlightHollow-ally-11.72.zip` sha256
`12bd72e85825b48fdeada388bc0e33f2eeb9798ac9cf267d98ab3322eb1a7dba` before and
after; EXE `73374f8b…`, `SHA256SUMS` `1d4467c6…`, `BUILD.txt` `1ad2e1ed…`,
`godot/VERSION` `30889b7a…` identical; `sha256sum -c SHA256SUMS` 19/19 OK. The
seal, EXE and zip were only read.

## 8. Left open / not covered

- Non-story lines outside the arc still cut a playing story line, and a
  non-forced cut clears the parked story line (`_speak` clears
  `queued_recording`). Honey's idle quips are one such line outside the
  opening arc (measured before the probe held quips); unchanged on purpose.
- The Leafwhisk open case stays a cut: the Leafwhisk hint clip is non-story
  (protected in the arc under 382, not a story line under 392). Measured, not
  changed.
- Probe cases use four clips (`story-open-four`, `opening-lantern-words`,
  `opening-lantern-wick-take`, `call-site-648cb2db`) and the market line; not
  every clip in the game. Headless Dummy audio, so shown ms are not an
  audio-device measurement.
- No child or human playtest, no controller/touch/ROG Ally hardware.
- The 268 `qa_base` probes were not each run; the regressions above and the
  suite were run. `qa_402` is not in `run_suite.sh`.
- No version bump, export, rebuild, art, story text, caption or voice change.
