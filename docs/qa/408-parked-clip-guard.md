# 408 — Generalise the parked-story guard to any playing clip

Date: 18 December 2026  
Branch: `godot-development`  
Start HEAD = origin: `e24d1a33b7927fcb6562ac3e1776bdc93c9a09fc` (`e24d1a3`, tree clean),
version `godot-alpha.11.72`.  
Code commit: `1b296deabace74e86649579660341f8f1f6f6c1a` (`1b296de`):
`godot/world/meadow.gd` 33+/17− (50 changed lines),
`godot/tools/qa/qa_408_parked_clip_guard.gd` 531+ + `.uid` 1+, then this record
commit on top.

No version bump, no export, no seal or zip change. `godot/VERSION` is still
`godot-alpha.11.72`.

## 1. The gap (407 audit, "Still open")

A story line parked behind a non-Leafwhisk clip inside the armed arc was still
lost if a later non-story line arrived. The 407 audit measured it (its §7 case
G): `opening-spark-hint` (3,504 ms) plays, the zone lantern story line
`moss-light-meadow` defers into the one pending slot, then a market line
through `_record` cuts the hint and clears the pending slot; the parked story
line never starts. The 406 rule only special-cased the Leafwhisk clip
(`call-site-648cb2db`).

## 2. What changed

| File | Change |
| --- | --- |
| `godot/world/meadow.gd` (33+/17−) | New `_parked_story_waits()` (any non-story clip playing and a story line parked behind it in the one pending slot) and `_parked_story_waits_reason()` (`leafwhisk_story_waits` for Leafwhisk, `parked_story_waits` for any other clip). `_leafwhisk_story_waits()` is now a thin wrapper over `_parked_story_waits()` plus the Leafwhisk clip test. The 406 guards in `_speak`, `_record` and `_queue_or_record` now use `_parked_story_waits()` instead of `_leafwhisk_story_waits()`. The story-park condition in `_record` and `_queue_or_record` now also parks a newer story line when `_parked_story_waits()` is true. |
| `godot/tools/qa/qa_408_parked_clip_guard.gd` (531 lines) + `.uid` | New headless probe (not in `run_suite.sh`): 27 checks. Case (a) arc non-Leafwhisk clip + parked story + market line, plus a story-vs-story replace case; case (b) the 406 Leafwhisk case in the arc and outside it; case (c) the same parked state outside the arc (the parked story line is seeded in the pending slot, see §3) and the 406 Leafwhisk case outside it. |

Exact helper code:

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

- `_speak`: a direct non-story caller is dropped with
  `_parked_story_waits_reason()` before the pending clear (`queued_recording = []`).
  A `force` call skips the guard as before; `_record` drops forced non-story
  lines before `_speak` in this state.
- `_record`: the story-park branch now parks when the playing clip is a story
  line, Leafwhisk, or any clip with a parked story line (`_parked_story_waits()`);
  a newer story line replaces the older parked one (`_park_story_line`, existing
  `SPEECH388 park` / `drop ... why=story_waits` logs). After that, a non-story
  line arriving while `_parked_story_waits()` is true is dropped with
  `_note_speech_drop(..., _parked_story_waits_reason())` and returns before
  `_speak`, so the playing clip is not cut and the parked story line is not
  cleared. WAIT lines still queue in `line_queue` above both branches.
- `_queue_or_record`: a non-story non-WAIT line arriving while
  `_parked_story_waits()` is true is dropped with the same reason instead of
  being queued (this drop guard has no arc gate). A story line arriving in that
  state parks (story-vs-story rule) inside `_opening_speech_protected()` (armed
  arc); outside the protected arc `_queue_or_record` still appends a story line
  to `line_queue` as before (409 audit case K: parked `opening-lantern-words`
  plays whole, then the queued `moss-light-meadow` plays whole gap 0).
- `_leafwhisk_story_waits()` is kept as a wrapper but has no callers in tracked
  code after 408; the three guards call `_parked_story_waits()` directly.
- `_finish_recording` is unchanged: it drains `queued_recording` first, so the
  parked story line starts right after the playing clip ends and plays whole.

## 3. Why the rule is shaped that way

- **General, not a clip list.** The state that causes the loss is "a story line
  is in the one pending slot while a non-story clip plays", not the name of the
  clip. Defining it from the pending slot covers `opening-spark-hint`, the
  Leafwhisk clip and any future non-story clip without listing names. A playing
  story line is excluded because the 404/396 rule already drops non-story lines
  against it and parks newer story lines behind it.
- **Leafwhisk reason kept.** The Leafwhisk clip keeps the 406 log reason
  `leafwhisk_story_waits` so existing logs and the 406 record stay valid; every
  other clip uses `parked_story_waits`. Both use the same `SPEECH388 drop`
  line shape.
- **Drop, not park/queue.** Same reasoning as 406: parking the new non-story
  line would replace the parked story line in the one slot, which is the loss
  this piece must stop; queuing would keep an unrelated line to play late after
  the parked story line. Dropping keeps the clip whole, the parked story line
  in the slot, and the parked story line next on the channel.
- **Story-vs-story rule kept.** A newer story line arriving while a non-story
  clip plays with a parked story line now replaces the older parked line in the
  one slot instead of cutting the clip and clearing the slot. This is the
  existing single-slot replace rule extended to the new state; without it the
  story-vs-story rule would fail in the state this piece creates.
- **No arc gate on the drop guards.** Like the 406 Leafwhisk guard, the
  `_parked_story_waits()` drop checks in `_speak`, `_record` and
  `_queue_or_record` have no `_opening_arc()` / `_opening_speech_protected()`
  gate; they apply wherever the state exists (armed arc, pre-Play arc,
  direct-`_begin_play()` harness, outside the arc). The story-park extension in
  `_record` also has no gate, but the same extension in `_queue_or_record` sits
  inside `if _opening_speech_protected():` (see §2). Outside the arc, the
  game's own arc-only producers are the only paths that park a story line
  behind a clip, and those park behind Leafwhisk (or behind a story line,
  covered by 404/396). So outside the arc the general rule is reachable
  naturally only through Leafwhisk; the probe's outside-arc `opening-spark-hint`
  case seeds `queued_recording` with the story line to exercise the rule in that
  state. This is stated plainly because that outside-arc state is not produced
  by normal gameplay today.
- **Narrower rule not chosen.** Keeping the guard to Leafwhisk plus
  `opening-spark-hint` would leave the same gap open for any other clip that
  ever plays while a story line is parked (for example a zone lantern line or
  a future hint), and would add clip names to a rule that does not need them.

Every prior behaviour is kept: no non-story line cuts a playing story line
anywhere in play (404); Leafwhisk plays whole and its parked story line plays
whole after it (404/406); direct `_speak` callers inside the armed arc do not
cut a playing story line (406); single pending slot; story-vs-story replace;
WAIT lines still queue in `line_queue`; the shape station voice is still
dropped during a playing story line; FORCE non-story lines are still dropped in
protected states; non-story lines meeting a non-story clip with no parked story
line still cut it as before.

## 4. Measurements old vs new

Probe `qa_408_parked_clip_guard.gd`, headless, Dummy audio,
`--qa-no-focus-pause`, fresh save, real clips.

Run command:
`.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --path godot --audio-driver Dummy --qa-no-focus-pause --script res://tools/qa/qa_408_parked_clip_guard.gd`

Old: clean detached worktree at `e24d1a3` in the system temp folder
(`C:\Users\error\AppData\Local\Temp\starlight408old`, probe copied in identical,
`--import` exit 0, worktree removed after). Logs:
`godot/build/qa/408-work/old/probe.log` (stderr 0 B),
`godot/build/qa/408-work/new/probe.log` (standalone new run, stderr 0 B),
`godot/build/qa/408-work/regress/probe408/probe.log` (committed `1b296de`,
stderr 0 B).

| | Old `e24d1a3` | New `1b296de` (standalone / regress run) |
| --- | --- | --- |
| Totals | **27 checks / 10 failures / exit 1 / 34 s** | **27 / 0 / exit 0 / 48 s** (regress run; standalone ~48 s) |
| Stderr | 0 B | 0 B |
| Arc `opening-spark-hint` + parked `moss-light-meadow` + market line | Hint **cut at 806/3504 ms**; parked cleared (depth 0); market line started and played; parked story **never started** | Hint whole **3458/3504** (regress 3479/3504); parked kept `moss-light-meadow` depth 1, `line_queue` 0; market dropped (`why=parked_story_waits`); parked story starts 0 ms after the hint, whole **3435/3431** (regress 3441/3431) |
| Arc newer story line `opening-lantern-words` replaces parked `moss-light-meadow` | Hint **cut at 1208/3504 ms**; parked **cleared** (depth 0); newer story line played whole 5363/5340 | Hint whole **3525/3504**; pending after replace `opening-lantern-words` depth 1; older `moss-light-meadow` never starts; market dropped; replacement story whole **5389/5340** (regress 5388/5340) |
| Arc Leafwhisk + parked `opening-lantern-words` + market line (406 case) | Passes: Leafwhisk 4176/4111 whole; parked kept; market dropped (`why=leafwhisk_story_waits`); parked story whole 5387/5340 | Passes: Leafwhisk **4173/4111** whole; parked kept; market dropped (`why=leafwhisk_story_waits`); parked story whole **5390/5340** |
| Outside arc `opening-spark-hint` + seeded parked `moss-light-meadow` + market line | Hint **cut at 806/3504 ms**; parked cleared; market line started; parked story never started | Hint whole **3465/3504** (regress 3463/3504); parked kept depth 1; market dropped (`why=parked_story_waits`); parked story starts 0 ms after (regress 7 ms), whole **3435/3431** (regress 3430/3431) |
| Outside arc Leafwhisk + parked story + market line (406 case) | Passes: Leafwhisk 4120/4111; parked kept; market dropped; parked story whole 5390/5340 | Passes: Leafwhisk **4165/4111** (regress 4167/4111); parked kept; market dropped; parked story whole **5389/5340** (regress 5382/5340) |
| Queue | max depth 1, `line_queue` 0 | max depth 1, `line_queue` 0 all cases |

Old failures (10): arc hint case 3 (hint cut and channel taken, parked cleared
with market started, parked story never started); arc replace case 4 (hint cut
at 1208/3504 ms by the newer story line, pending slot cleared, the market line
was then dropped against the playing story line with
`why=non_story_cuts_story`, and the replacement started after the cut not after
the clip end); outside hint case 3 (same as arc). The setup checks, both Leafwhisk
cases and the arc-end check pass on both. Whole rule:
`shown_ms >= clip_len_ms − 180`; parked gap accepted −20..700 ms.

Drop/park log lines on `1b296de` (flat, from the standalone log):

```text
SPEECH388 drop clip=market-price-b886636c playing=opening-spark-hint why=parked_story_waits
SPEECH388 drop clip=moss-light-meadow playing=opening-spark-hint why=story_waits
SPEECH388 park clip=opening-lantern-words playing=opening-spark-hint
SPEECH388 drop clip=market-price-b886636c playing=opening-spark-hint why=parked_story_waits
SPEECH388 park clip=opening-lantern-words playing=call-site-648cb2db
SPEECH388 drop clip=market-price-b886636c playing=call-site-648cb2db why=leafwhisk_story_waits
SPEECH388 drop clip=market-price-b886636c playing=opening-spark-hint why=parked_story_waits
SPEECH388 park clip=opening-lantern-words playing=call-site-648cb2db
SPEECH388 drop clip=market-price-b886636c playing=call-site-648cb2db why=leafwhisk_story_waits
```

On old `e24d1a3` the arc hint and replace cases print no drop line for the
market line in the hint state (it cut the hint), and the second arc hint case
drops the market line only because the playing clip was already the story line
`opening-lantern-words` (`why=non_story_cuts_story`).

## 5. Regressions on `1b296de`

Scripts `godot/build/qa/408-work/run_regress408.ps1` and `run_rest408.ps1`
(windowed 1920×1050 with `STARLIGHT_QA_GRABBER=0`, Dummy audio,
`--qa-no-focus-pause`; `qa_408`, `qa_406`, `qa_404`, `qa_402`, `qa_396`,
`qa_392` headless). Logs in `godot/build/qa/408-work/regress/`.

| Run | Result | Time | Notes |
| --- | --- | ---: | --- |
| `qa_408_parked_clip_guard.gd` | 27 / 0, exit 0 | 48 s | new probe, §4; stderr 0 B |
| `qa_406_story_gaps.gd` | 16 / 0, exit 0 | 27 s | unchanged; stderr 0 B |
| `qa_404_story_protection.gd` | 19 / 0, exit 0 | 36 s | unchanged; stderr 0 B |
| `qa_402_story_outside_arc.gd` | 21 / 0, exit 0 | 43 s | unchanged; stderr 0 B |
| `qa_396_story_vs_story.gd` | 23 / 0, exit 0 | 61 s | unchanged; stderr 133 B |
| `qa_392_opening_speech.gd` | 21 / 0, exit 0 | 51 s | unchanged; stderr 0 B |
| `qa_388_grove_speech.gd` | 20 / 0, exit 0 | 57 s | arrival 34.92 s, `story-grove-arrive` 6184/6169, take delay 0.72, wick 7085/5767, queue max 1; stderr 0 B |
| `qa_386_flow.gd` (first run) | 25 checks / **1 failure**, exit 1 | 111 s | `puff_hint_drawn_ms=1499` vs the 1500 ms threshold (known marginal); `dead_max_s=6.19`, `captions=8`; stderr 360 B |
| `qa_386_flow.gd` (rerun) | 25 / 0, exit 0 | 110 s | `puff_hint_drawn_ms=1530`, `dead_max_s=6.18`; stderr 0 B |
| `qa_382_speech_order.gd` | 20 / 0, exit 0 | 61 s | `a_lantern_shown_ms=3453`; stderr 0 B |
| `qa_380_flow.gd` | 12 / 0, exit 0 | 55 s | unchanged; stderr 0 B |

The `qa_386` first-run failure is the same known marginal puff-hint badge
timing seen in 400 (1499 ms, `build/qa/386/flow-400/flow.log`), 405's audit
first run (1496 ms) and 406's first run (1499 ms); 404's own run passed at
1546 ms (record 1544 ms), 407's passed at 1610 ms, and 408 does not touch that
code path. Both logs are in
`408-work/regress/probe386/` and `probe386-rerun/`.

## 6. Smokes on `1b296de`

Logs `godot/build/qa/408-work/smokes/`, headless Dummy audio,
`adventure_smoke` adds `--fixed-fps 60`. All exit 0:

| Smoke | Result | Time |
| --- | --- | ---: |
| `slice_smoke` | 20 PASS / 0 FAIL, exit 0 | 19 s |
| `opening_smoke` | 48 / 0, exit 0 | 6 s |
| `narration_lifecycle_smoke` | 15 / 0, exit 0 | 14 s |
| `honey_personality_smoke` | `QA honey_personality: PASS`, exit 0 | 6 s |
| `island_hours_smoke` | 288 / 0, exit 0 | 23 s |
| `adventure_smoke` | 140 / 0, exit 0 | 51 s |
| `narration_smoke` | 6 / 0, exit 0 | 20 s |
| `opening_quiet_smoke` | 6 / 0, exit 0 | 7 s |

## 7. Clean-tree suite

`powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/408`

**Final result: PASSED, exit 0, clean tree.** `godot/build/qa/408/suite-summary.txt`:

```text
suite run 2026-12-18 16:33:10 UTC
commit=319c0e0dd781fa5bfb0b0b59a099e49181db2fdd
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Console `408-work/suite-console-clean.log`: 76 entries `ok`, 0 `FAIL`,
`slice (0 failures)` (20 PASS), `quest_campaign (0 failures)` (no hang),
`guard_fixture` expected loud crash (exit 1, 2 failures in its own run),
`reachability (0 failures)`, `version_stamp (0 failures)`,
`game_feel (0 failures)`, `voice_channel (0 failures)`, `SUITE PASSED`.
`git status --porcelain` was empty before and after.

History: an earlier run on `1b296de` gave the same counts (`entries=76`,
`pass-lines=3461`, `fail-lines=0`, `exit=0`, `SUITE PASSED`); its console is
preserved at `408-work/suite-console.log` (mtime 16:10:41 UTC, before commit
`319c0e0` at 16:11:27 UTC; byte-identical to the clean rerun console, which
carries no tree status). That earlier run reported `tree=dirty` because the new
untracked record file existed during it; the earlier
`godot/build/qa/408/suite-summary.txt` was overwritten by the clean rerun, so
the dirty state itself is not on disk now (409 audit §8). The record was
committed (`319c0e0`) and the suite was rerun on the clean committed tree; the
result above is that clean rerun.

## 8. 11.72 seal and zip

Unchanged before and after (`408-work/seal-before-all.txt` vs
`seal-after-all.txt`, diff empty; `sha256sum -c SHA256SUMS` inside
`godot/build/windows-11.72-final`: 19/19 OK):

| File | sha256 | Result |
| --- | --- | --- |
| `godot/build/StarlightHollow-ally-11.72.zip` | `12bd72e85825b48fdeada388bc0e33f2eeb9798ac9cf267d98ab3322eb1a7dba` | unchanged (matches brief) |
| `godot/build/windows-11.72-final/StarlightHollow.exe` | `73374f8b6bb0919bf39a18daffd38bd01cf8d51219e52e58afbb7012eeff3ab3` | unchanged |
| `godot/build/windows-11.72-final/SHA256SUMS` | `1d4467c6b3e1f2573ccf5473327e3a7a6d57e6413b1e2523ec9893bbbf24a902` | unchanged |
| `godot/build/windows-11.72-final/BUILD.txt` | `1ad2e1ed7532fd866e6d729d4d0bd868e3c8f2b76365c2a4e95990185caddc91` | unchanged |

The seal folder has 20 files; `godot/VERSION` and `godot/project.godot` were
not changed (`godot-alpha.11.72`). The seal and zip were only read.

## 9. Not covered / still open

- Headless, Dummy audio only; shown ms are wall-clock, not an audio-device
  measurement. No child or human playtest, no voice listening, no
  controller/touch/ROG Ally hardware run, no export or rebuild; the shipped
  11.72 pack does not contain 408 or `qa_408`.
- Outside the arc, the game's own arc-only producers are the only paths that
  park a story line behind a non-story clip, and those park behind Leafwhisk
  (or behind a story line). The outside-arc `opening-spark-hint` case in the
  probe seeds the pending slot; normal gameplay does not produce that state
  outside the arc today.
- A story line arriving while a non-Leafwhisk non-story clip plays with **no**
  story line parked behind it still cuts that clip (unchanged from 406/404).
- A non-story line meeting a non-story clip with no parked story line still
  cuts it (unchanged).
- WAIT lines still queue in `line_queue` while a clip plays with a parked story
  line (they do not cut the clip nor clear the parked story line); the probe
  does not interleave a WAIT line in the new `opening-spark-hint` state. The
  409 audit measured that a WAIT line queued in that armed-arc state stays in
  `line_queue` after the parked zone lantern owner line ends (existing 382
  finish guard: opening arc, opening not ready, opening voice clip just ended);
  this is the same guard 393 recorded for a WAIT line behind
  `opening-lantern-words`.
- FORCE non-story lines are dropped in the parked state (same trade-off as
  406); the probe does not add a FORCE case for the non-Leafwhisk state.
- The probe covers the replace case through `_record` only; the 409 audit's own
  checks cover `_queue_or_record` (replace in the armed arc, queue outside it),
  direct `_speak`, WAIT, FORCE and the carve-out. Its Classification PASS label
  prints `call-site-648cb2db` in both groups (print typo); the check asserts
  `not _is_story_clip("call-site-648cb2db")`.
- The 406 trade-offs stay: the shape station's prompt/praise/retry/hint voice
  is dropped, not delayed, while a story line plays in the armed arc.
- Pre-existing `quest_campaign_smoke` Words page pickup timing sensitivity
  (recorded in 406 and 407, not patched) and the marginal `qa_386` puff-hint
  check (1499–1610 ms against a 1500 ms threshold) are unchanged open items.
- The pre-Play armed arc and direct-`_begin_play()` harness carve-out keeps the
  old gap-1 policy for a playing story line (station line cuts a story line);
  the new parked-story guard has no arc gate and applies there too (same as
  406).
- Intermittent exit teardown leak 133–1,168 B stderr in probes/smokes, exit 0;
  not fixed.

## 10. Commits

- `1b296de` `408: drop a non-story line while any clip plays with a parked
  story line` (`godot/world/meadow.gd`, `godot/tools/qa/qa_408_parked_clip_guard.gd`
  + `.uid`).
- `319c0e0` `408: record the parked-clip guard, probe measurements and checks`
  (docs only: this record, `HANDOFF.md`, `MISSION_STATE.md`); this commit
  records the clean-tree suite rerun (docs only), HEAD = origin, tree clean.
