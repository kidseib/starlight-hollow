# 397 — independent audit of piece 396 (story-vs-story park in the opening arc)

Date: 18 December 2026
Branch: `godot-development`
Start HEAD = origin: `181e03f94a44ac04602d27d72622c1628401f01c` (tree clean),
version `godot-alpha.11.71`.
Audited: `docs/qa/396-story-vs-story.md`, commits `43ee007`
(`396: park a later story line behind a playing story line in the opening arc`)
and `181e03f` (`396: record the parked story line rule and its measurements`),
the probe `godot/tools/qa/qa_396_story_vs_story.gd`, the two test-wait changes
(`godot/tools/qa/qa_382_speech_order.gd`, `godot/tests/island_hours_smoke.gd`),
the 396 logs and the 396 entries in `HANDOFF.md` and `MISSION_STATE.md`.

Own logs, tools, probe runs, smokes, regressions and suite (gitignored):
`godot/build/qa/397-audit/` — `probe-new/`, `probe-old/`, `probe380/`,
`probe382/`, `probe382oldwait/`, `probe383stock/`, `probe386/`, `probe388/`,
`probe392/`, `tools/` (`run_probe397.ps1`, `run_audit397.ps1`,
`qa_382_wait2.gd` + `.uid`), `logs/` (`audit-runs.log`, `smokes.log`,
`regress.log`, `old-import.log`, `suite-console.log`, `check-*.log`). The
old-code probe ran in a temporary detached worktree at `8bd2d37` in the system
temp folder (`C:\Users\error\AppData\Local\Temp\starlight397old`, removed after
the run; probe file copied in, identical by `diff`, `--import` exit 0 in 87 s).
Own suite gate logs: `godot/build/qa/397/`. No runtime, probe, test, version,
art, story, caption, voice, export or seal file was changed by this audit; the
only repository changes are docs.

## Verdicts

| Area | Verdict | Summary |
| --- | --- | --- |
| 1. Scope | **PASS** | `8bd2d37..181e03f` is 8 files, 812+/3−. `43ee007` is 5 files, 523+/2−: `godot/world/meadow.gd` only runtime change (8+/1−), new probe `godot/tools/qa/qa_396_story_vs_story.gd` (504 lines) + `.uid` (`uid://cpswrv7jye0la`), `godot/tools/qa/qa_382_speech_order.gd` (4+/1−), `godot/tests/island_hours_smoke.gd` (6+). `181e03f` is docs only (`HANDOFF.md` 2+, `MISSION_STATE.md` 3+/1−, `docs/qa/396-story-vs-story.md` 284+). Version stays `godot-alpha.11.71`; no stamp, export, seal or rebuild; 11.71 seal/zip hashes unchanged; probe not in `run_suite.sh` and not in the pack. |
| 2. Code read | **PASS WITH NOTES** | In `_record`, after the WAIT check, the guard `_opening_speech_protected() and voice.playing and _is_story_clip(_voice_stream_id())` sends a new story line to `_park_story_line(line, "story_waits")` in the one `queued_recording` slot (newer replaces older, existing `SPEECH388 drop ... why=story_waits` log) and still drops a non-story line with `non_story_cuts_story`. `_finish_recording` drains `queued_recording` first (before `line_queue` and before the 382 opening-clip guard). Forced story lines also park. The rule is armed only inside `_opening_arc()` with `play_started_ms > 0` (set by `_enter`); outside the arc a story line still cuts a story line (measured). 388/392/382 rules unchanged (measured). Notes: a story line via `_record` that meets the non-story Leafwhisk clip still cuts it (unchanged from 392; the probe does not test it); a newer story beat still replaces an older parked line (seen in the natural fast route: `opening-two`, `opening-three` dropped as superseded). |
| 2a. Forced lines / First Spark delay | **PASS WITH NOTE** | Acceptable for the measured cases. The natural First Spark line (`opening-spark-found`) now parks behind `story-open-three` and plays whole (`story-open-three` 4194/4172 ms, `opening-spark-found` starts after it, shown 5591/5516 ms; own 388 log rows). Measured timing cases did not move beyond host pace: 380 `opening_ready` 28.28 s (396: 28.35, 393: 28.38), `first_new_zone` 45.56 s (396: 45.63, 393: 45.59); 386 beats 40.21 / 47.65 / 47.75 / 57.59 s (396: 40.29 / 47.77 / 47.87 / 57.72); 388 `story-grove-arrive` 6242/6169 ms, wick-take delay 0.71 s whole 7172/5767 ms, queue max 1; 392 zone-intro park gap 0 ms, pending slot gap 0 ms, owner full-slot drop. Not observed with a child. |
| 3. Test-wait changes | **PASS WITH NOTE** | Both are honest adaptations to the intended park, not weakened checks. `qa_382`: only the caption wait timeout 2.0 → 8.0 s (`_wait_caption` returns true on the matching caption prefix), labels and assertions unchanged; a 2.0 s copy on the 396 code reproduces the old failure (20 checks / 1 failure / exit 1 / 57 s, `(c) the First Spark line starts from a real zap`, `c_spark_shown_ms=5602`), the tracked 8.0 s version gives 20/0 / 58 s. `island_hours_smoke`: a wait loop up to 8 s for the exact `mossy_clip` and exact caption before the same two checks and labels; a missing or wrong line still fails. Own run 288/0. `qa_383_speech_order.gd` is **not tracked** (`git ls-files` has no `qa_383`; only gitignored audit copies exist): stock copy 23 checks / 1 failure / exit 1 / 82 s (failure `(c) the First Spark line starts from spark_target.zap()`), 396 copy with the 8.0 s wait 23/0 / 83 s. Recommendation below. |
| 4. Own runs | **PASS** | Own probe: old `8bd2d37` worktree 23 checks / 10 failures / exit 1 / 45 s; new committed HEAD `181e03f` (= `43ee007` `godot/` tree) 23/0 / exit 0 / 58 s. Smokes all exit 0: opening 48/0, narration_lifecycle 15/0, honey PASS, island_hours 288/0, adventure 140/0, narration 6/0, opening_quiet 6/0. Probes: 380 12/0 (52 s), 382 20/0 (58 s), stock 383 23/1 exit 1 (82 s), 386 25/0 (108 s), 388 20/0 (55 s), 392 21/0 (48 s). Own clean-tree full suite on `181e03f`: `tree=clean`, 76 entries / 3,461 PASS / 0 FAIL / exit 0 / `SUITE PASSED`; per-log counts identical to 396's suite (0 diffs); `qa_voice_channel` 8/0 (17 s). |
| 5. Record | **PASS WITH CORRECTIONS** | All measured tables, counts, exit codes, commit ids and suite numbers in the 396 record match the retained logs and own re-runs. Corrections (docs only, §4): run provenance for probe, regressions and smokes (all before the code commit `43ee007`), record commit hash and audit note, parked-gap wording, and retention notes for the two first failed runs (not kept). |

**The 396 change is sound for the measured scope: in the armed opening arc a
later story line no longer cuts a playing story line, it parks whole in the one
pending slot and plays whole right after, newer pending replaces older, queue
depth stays 1, and nothing in 388/392/382/380/386/383 is weakened. No runtime
or test change is required by this audit; the corrections are documentation
only.**

## 1. Scope (commands and findings)

- Start: `git status --porcelain` empty; `HEAD` = `origin/godot-development` =
  `181e03f94a44ac04602d27d72622c1628401f01c`; `git log --oneline -5`:
  `181e03f 396: record ...`, `43ee007 396: park ...`, `8bd2d37 395: add the
  independent audit of the 11.71 cut and correct its record`, `30a2eb4 394:
  record 11.71 cut and seal`, `d3837b7 394: stamp godot-alpha.11.71`.
- Commit times (UTC): `43ee007` 00:40:09 UTC 18 Dec, `181e03f` 01:02:41 UTC
  18 Dec.
- `git diff --name-status 8bd2d37..181e03f`: `HANDOFF.md` M, `MISSION_STATE.md`
  M, `docs/qa/396-story-vs-story.md` A, `godot/tests/island_hours_smoke.gd` M,
  `godot/tools/qa/qa_382_speech_order.gd` M, `godot/tools/qa/qa_396_story_vs_story.gd`
  A, `godot/tools/qa/qa_396_story_vs_story.gd.uid` A,
  `godot/world/meadow.gd` M. Nothing else changed.
- `git show --numstat 43ee007`: `island_hours_smoke.gd` 6/0,
  `qa_382_speech_order.gd` 4/1, `qa_396_story_vs_story.gd` 504/0, `.uid` 1/0,
  `meadow.gd` 8/1. `git show --numstat 181e03f`: `HANDOFF.md` 2/0,
  `MISSION_STATE.md` 3/1, `docs/qa/396-story-vs-story.md` 284/0.
- Runtime change: `godot/world/meadow.gd` only (`git diff --stat
  8bd2d37..181e03f -- godot/world/meadow.gd` = 9 changed lines, 8+/1−). No art,
  story text, caption, voice, ceiling, style pin, export preset or suite file
  changed; `godot/tools/qa/run_suite.sh` has 0 matches for `38[0-9]` or
  `39[0-9]` (no 380/382/383/386/388/392/396 probe in the suite).
- Probe: `qa_396_story_vs_story.gd` 504 lines, `.uid` one line
  (`uid://cpswrv7jye0la`). File name/lines are in the diff of `43ee007`; the
  record (284 lines) is in `181e03f`.
- Version: `godot/VERSION` = `godot-alpha.11.71`; `godot/project.godot` line 6
  = `config/version="godot-alpha.11.71"`; neither is in the diff of
  `8bd2d37..181e03f`.
- Build artefacts untouched: re-hashed this audit — 11.71 EXE 211,763,672 B
  sha256 `2a3d62bada600fdde0b5ec5185f1ff73830a62dde346027387a81cc97e4fd3a9`,
  `SHA256SUMS` sha256 `786073a0cdfea6cda9900b741d10a05f4b27dcc19bbb09c6876322616c07c135`,
  ally zip sha256 `df4fdfa8c89a3c125bc843854f6fc6cc7dfe17ac7a2f67c922d9edde8aa37f1d`
  — identical to the 395 audit; seal folder mtime 23:44 UTC 17 Dec, before
  `43ee007` (00:40 UTC 18 Dec). Pack string scan of the sealed EXE: 0 matches
  for `qa_396`, `qa_392_opening`, `qa_382_speech`, `qa_383_speech` and
  `qa_voice_channel`; the only `qa_*` script names in the pack are the 11
  game-side `world/qa_*.gd` scripts (`qa_170_build`, `qa_219_entry`,
  `qa_294_start`, `qa_benchmark`, `qa_clock`, `qa_draw_groups`,
  `qa_first_five`, `qa_full_campaign`, `qa_hollow_finale`, `qa_move_toys`,
  `qa_new_beats`); 0 `tools/qa/` entries. No export or seal was made for 396.

## 2. Code read (`godot/world/meadow.gd` at `181e03f`)

### 2.1 `_record` (line 1310; guard at 1335)

Order: `SpeechPolicy.parse` (null returns); WAIT conversation line while the
voice plays appends to `line_queue` and returns (392, unchanged); then:

```
if _opening_speech_protected() and voice.playing and _is_story_clip(_voice_stream_id()):
    if _is_story_clip(parsed.clip):
        _park_story_line(line, "story_waits")
        return
    _note_speech_drop(parsed.clip, "non_story_cuts_story")
    return
```

- The guard is gated by `_opening_speech_protected()` = `_opening_arc() and
  play_started_ms > 0`; `play_started_ms` is set only by `_enter()` (Play/Enter
  step), as in 392.
- A new story line is parked; a non-story line (CUT or FORCE `"must"`) is still
  dropped with the same 392 log line and why string.
- `_park_story_line(line, why)` (line 1497): if the one `queued_recording` slot
  is occupied, it prints `SPEECH388 drop clip=<old> playing=<current>
  why=<why>` and then stores the newer line; it always prints `SPEECH388 park
  clip=<new> playing=<current>`. No new prefix or why string was added.
- Forced story lines (`SpeechPolicy.forced` = line + `[MUST]`, returns an Array)
  take the same branch; the probe case C confirms a forced line parks and plays
  whole.
- `_finish_recording` (line 1357): checks `suppress_finish`, then drains
  `queued_recording` first (`_record(next)`) before `line_queue` and before the
  382 opening-clip return; a parked story line therefore starts right after the
  playing story line ends, even behind an `opening-*` clip (probe case D:
  `opening-lantern-words` → `story-grove-arrive`, gap 0 ms).
- Outside the armed arc the old policy is unchanged (probe case E: cut at
  303/2889 ms, gap 3 ms, pending empty, depth 0).

### 2.2 Unchanged 388/392/382 paths (code read)

- Story classification (`_is_story_clip`, `_is_opening_hint_clip`,
  `_is_zone_lantern_clip`, `_is_zone_leave_clip`) is unchanged from 392: zone
  lantern light/leave ids, `story-*`, and `opening-*` minus the five hint ids
  are story; every other id is non-story.
- `_on_island_narrated`: Honey/empty clip returns in the arc (382); a zone
  lantern clip while playing parks via `_defer_opening_line` when the slot is
  free (unchanged, not logged) and drops with `owner_slot_full_story` when the
  slot is full and a story line plays (392, unchanged); a zone intro parks with
  `_park_story_line(line, "story_waits")` behind a story line under
  `_opening_arc()` (388, unchanged); other narrated lines go to `_record` and
  are now parked or dropped by §2.1.
- `_on_spark_hint` still appends `opening-spark-hint` to `line_queue` while an
  armed story line plays (392, unchanged).
- `_on_rescue_hint` still defers the Leafwhisk line behind a protected opening
  clip via `_defer_opening_line`; otherwise `_record`.
- `_queue_or_record` is unchanged from 392: story clip + story (or protected
  opening clip) playing → `_park_story_line`; story clip + other playing line →
  `_record`; non-story + story playing and not WAIT → drop
  `non_story_cuts_story`; else `line_queue.append`.
- `_opening_found` still uses `_defer_opening_line(reward)` when a protected
  opening clip plays; otherwise `_record(reward)`, which now parks the forced
  reward behind a story line.
- The 382 finish guard in `_finish_recording` is unchanged.

### 2.3 Notes (not defects in the measured scope)

- **Asymmetry on a non-story protected clip.** If a story line reaches `_record`
  while the Leafwhisk hint (`catalog.lines.whisk[0]`, `call-site-648cb2db`; a
  protected opening clip under 382 but non-story under 392) plays, `_record`'s
  new guard does not fire (playing clip is not a story clip), so the story line
  cuts it. That is the unchanged pre-396 behaviour; `_queue_or_record` does park
  a story line behind `_is_protected_opening_clip(playing)`. The 396 probe has
  no such case; not measured here. 396 asked only for story-vs-story.
- **Single pending slot.** A newer story line that arrives before the parked
  story line plays replaces it and the older pending line never plays (388
  rule). Probe case B measures this; the natural fast QA route shows
  `opening-two` and `opening-three` dropped as superseded pending lines
  (`SPEECH388 drop clip=opening-two-8bf026f4 playing=opening-one-21bd69ea
  why=story_waits` and the same for `opening-three-addf58c5`).
- **Forced First Spark line.** In the natural route `opening-spark-found` parks
  behind `story-open-three` instead of cutting it at about 1.4 s (pre-396 393
  audit value 1405/4172 ms). It starts about 2.7 s later than before, plays
  whole, and the flow timings did not move beyond host pace (§Verdicts 2a).
- **Non-story lines keep the 392 rule**: a cut-style non-story line meeting a
  story line is dropped (`non_story_cuts_story`), WAIT lines stay in
  `line_queue`, `opening-spark-hint` is held in `line_queue`; those behind an
  `opening-*` story clip still wait past the clip's end (382 guard, unchanged,
  not remeasured here).

## 3. Own runs

All runs on this machine, editor project (`godot/`), Dummy audio; flow probes
1920×1050 with injected keyboard/mouse, `STARLIGHT_QA_GRABBER=0`. One heavy job
at a time; committed HEAD `181e03f` has the same `godot/` tree as `43ee007`
(the diff is docs only).

### 3.1 Probe `qa_396_story_vs_story.gd` (same file, unchanged)

- **Old code `8bd2d37`** (temporary detached worktree in the system temp
  folder, probe file copied in identical, `--import` exit 0 in 87 s): run
  01:07:07 UTC, **23 checks / 10 failures / exit 1 / 45 s**, stderr 0 B.
  Measured cuts: `direct_story_record` story cut at **303/2889 ms**, words
  started 0 ms after trigger, pending empty, depth 0; `pending_replaced` story
  cut at **302/2889 ms**, wick started 160 ms after the cut, older started
  true, pending empty, depth 0; `forced_story_record` story cut at
  **302/2889 ms**, words 0 ms after trigger; `opening_story_playing`
  `opening-lantern-words` cut at **306/5340 ms**, `story-grove-arrive` started
  0 ms after trigger; `outside_story_cuts` story cut at 302/2889 ms, words
  1 ms after trigger, pending empty (passed). Worktree removed after the run.
- **New code, committed HEAD `181e03f`**: run 01:08:13 UTC, **23 checks / 0
  failures / exit 0 / 58 s**, stderr 0 B. Own `MEASURE396` rows:

| Case | Own new measurement |
| --- | --- |
| `direct_story_record` | story whole **2967/2889 ms**; park logged `SPEECH388 park clip=opening-lantern-words playing=story-open-four`; pending `opening-lantern-words`, depth 1, line_queue 0; words start **0 ms** after story end, whole **5382/5340 ms**; max depth 1 |
| `pending_replaced` | story whole **2967/2889 ms**; first park `opening-lantern-words`, then `SPEECH388 drop clip=opening-lantern-words playing=story-open-four why=story_waits` and park `opening-lantern-wick-take`; pending `opening-lantern-wick-take`, depth 1, line_queue 0; older never starts; wick starts **7 ms** after story end, whole **5851/5767 ms**; max depth 1 |
| `forced_story_record` | story whole **2965/2889 ms**; words parked (pending, depth 1, line_queue 0); starts **0 ms** after story end, whole **5388/5340 ms** |
| `opening_story_playing` | `opening-lantern-words` whole **5383/5340 ms**; park `story-grove-arrive` playing=opening-lantern-words; starts **0 ms** after end, whole **6227/6169 ms** |
| `outside_story_cuts` | story cut at **303/2889 ms**; words start 3 ms after trigger; pending empty, depth 0 (passed, unchanged policy) |

Own old/new results match the 396 record within host pace (record: old
23/10/exit 1/44 s, cuts 302–306 of 2889 ms; new 23/0/exit 0/57 s, story whole
2884–2964 of 2889 ms, gaps 0 ms).

### 3.2 Test-wait changes (own verification)

- **Tracked `qa_382_speech_order.gd`** on committed HEAD: 20/0 / exit 0 / 58 s,
  `c_spark_shown_ms=5597`, `hint_cuts_spark=false`, `hint_shown_ms=-1`,
  `b_opening_three_shown_ms=4833`, `a_lantern_shown_ms=3458`,
  `d_quip started=false`. The only diff against `8bd2d37` is the wait 2.0 →
  8.0 s (plus a 3-line comment); `_wait_caption(prefix, timeout_s)` returns true
  only when `hud.caption.text` begins with the expected prefix, and the labels
  and assertions are unchanged.
- **Own old-wait copy** `godot/build/qa/397-audit/tools/qa_382_wait2.gd` (copy
  of the tracked probe with only the 8.0 s wait put back to 2.0 s, gitignored):
  20 checks / 1 failure / exit 1 / 57 s, stderr 507 B,
  `ERROR: FAIL: (c) the First Spark line starts from a real zap`,
  `c_spark_shown_ms=5602`, `hint_cuts_spark=false`. This reproduces the 396
  record's first-run failure on the 396 code.
- **Tracked `island_hours_smoke.gd`**: the added loop (6 lines, before the
  existing check) waits up to 8000 ms for `game.voice.stream == mossy_clip` and
  `game.hud.caption.text == mossy_line[1]`, then runs the same two checks with
  the same labels. Own run: 288 PASS / 0 FAIL, exit 0. A missing or wrong line
  still times out and fails the check, so the wait does not weaken it; the
  second check now runs after the loop plus 4 frames instead of on the same
  frame, with the same exact stream/caption assertion.
- **Stock `qa_383_speech_order.gd`** (gitignored
  `godot/build/qa/383-audit/tools/`, 2.0 s wait, not changed): 23 checks / 1
  failure / exit 1 / 82 s, stderr 396 B,
  `ERROR: FAIL: (c) the First Spark line starts from spark_target.zap()`;
  `c_spark_shown_ms=5581`, `hint_cuts_spark=false`. The record's 396 copy
  (`godot/build/qa/396/tools/qa_383_speech_order.gd`, only line 165 wait 2.0 →
  8.0 s; verified by `diff`): 23/0 / exit 0 / 83 s. The record says the stock
  probe is a QA probe not in the suite; confirmed: `qa_383` is not tracked by
  git and not in `run_suite.sh`.
- **Recommendation.** Keep the stock 383 copy as the frozen 383 audit artefact
  (it proves the 383 state and should not be rewritten), but do not use it as a
  regression for the 396 tree: it will always report 1 failure by design of the
  new park rule. The maintained tracked probe for the same scenario is
  `godot/tools/qa/qa_382_speech_order.gd`, whose wait is already updated. If a
  maintained 383-equivalent check is wanted, promote the 8.0 s probe to a
  tracked file (for example `godot/tools/qa/qa_383_speech_order.gd`) — not done
  in this audit, because the brief says fix nothing in runtime or tests.

### 3.3 Smokes on committed HEAD `181e03f` (`logs/smokes.log`, 01:08–01:10 UTC)

| run | result | exit |
| --- | --- | ---: |
| `opening_smoke` | 48 PASS / 0 FAIL | 0 |
| `narration_lifecycle_smoke` | 15 / 0 | 0 |
| `honey_personality_smoke` | `QA honey_personality: PASS` | 0 |
| `island_hours_smoke` | 288 / 0 | 0 |
| `adventure_smoke` (`--fixed-fps 60`) | 140 / 0 | 0 |
| `narration_smoke` | 6 / 0 | 0 |
| `opening_quiet_smoke` | 6 / 0 | 0 |

### 3.4 Probes on committed HEAD `181e03f` (`logs/regress.log`, 01:10–01:17 UTC)

| run | result | time | own measured notes |
| --- | --- | ---: | --- |
| `qa_380_flow.gd` | 12 / 0, exit 0 | 52 s | `opening_ready` 28.28 s, `first_new_zone` 45.56 s (396: 28.35 / 45.63; 393: 28.38 / 45.59) |
| `qa_382_speech_order.gd` | 20 / 0, exit 0 | 58 s | `c_spark_shown_ms=5597`, `b_opening_three_shown_ms=4833`, `a_lantern_shown_ms=3458`, quip started=false |
| 383 stock (gitignored) | 23 / **1 failure**, exit 1 | 82 s | old 2.0 s wait; `c_spark_shown_ms=5581` |
| `qa_386_flow.gd` | 25 / 0, exit 0 | 108 s | `grove_arrive` 40.21 s, `ev=wick` 47.65 s, `wick_taken` 47.75 s, `grove_lantern_lit` 57.59 s, `dead_max_s=6.15`, `dead_stretches=2`, `captions=8`, `puff_hint_drawn_ms=1581` (396: 40.29 / 47.77 / 47.87 / 57.72, dead 6.18, puff 1570) |
| `qa_388_grove_speech.gd` | 20 / 0, exit 0 | 55 s | arrival 35.13 s, wick_take 42.84 s, `story-grove-arrive` start 37.31 s shown 6242/6169 ms, `opening-lantern-wick-take` start 43.55 s delay 0.71 s shown 7172/5767 ms, queue max 1; 5 Grove drops + 1 park at the Grove (8 drops and 7 parks in the whole log, the others are the fast-route `opening-two`/`opening-three` superseded drops and pre-Grove parks); rows: `story-open-three` 4194/4172 ms, `opening-spark-found` 5591/5516 ms, `opening-grove` 3628/3532 ms |
| `qa_392_opening_speech.gd` | 21 / 0, exit 0 | 48 s | eight named lines dropped; owner full slot story 2945/2889 ms `owner_slot_full_story`, parked intro gap 0 ms; six registered cues story 2891–2898/2889 ms; pending slot story 2890/2889 ms, older never, newer gap 0 ms; outside market cuts 304/2889 ms gap 4 ms; outside `hour-hint` queues, story whole 2910/2889 ms, gap 0 ms |

### 3.5 Own clean-tree full suite on HEAD `181e03f`

Command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/397`, run on the main repository
with a clean tree (`git status --porcelain` empty before and after; no tracked
file edited while it ran). First log `slice.log` written 01:18 UTC; summary
written 01:39:09 UTC; console `logs/suite-console.log` ends `SUITE PASSED`,
`SUITE_EXIT=0`.

```
suite run 2026-12-18 01:39:09 UTC
commit=181e03f94a44ac04602d27d72622c1628401f01c
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**Note on the commit:** the own suite ran on HEAD `181e03f` (the 396 record
commit), whose `godot/` tree equals `43ee007` (`git diff --stat
43ee007..181e03f -- godot/` is empty; the diff is three docs files). The 396's
own suite ran on `43ee007` and its summary names `43ee007`; this audit's suite
confirms the same tree under `181e03f`.

Own recount: 76 logs, 3,461 `^PASS`, 0 `^FAIL`, one expected `ERROR: FAIL` at
`guard_fixture.log:55` (loud-crash fixture); console 76 `ok` lines, 0 runner
`FAIL`. Per-log PASS/FAIL counts are **identical to every log in 396's suite**
(0 diffs). Key logs: `version_stamp.log` 9/0 at `godot-alpha.11.71`;
`game_feel.log` 43/0; `reachability.log` 128/0, `REACH327 summary: 126/126
taken, 0 failures`, 215 s; `voice_channel.log` `QA qa_voice_channel: 8
check(s), 0 failure(s), 17 s`; `island_hours.log` 288/0.

## 4. Record verification and corrections

All measured numbers in `docs/qa/396-story-vs-story.md` were checked against
the retained 396 logs and own re-runs. Verified and matching: 8-file scope, 5
files 523+/2− in `43ee007`, `meadow.gd` 8+/1−, 504-line probe and `.uid`, not
in the suite or pack, version untouched, seal/zip hashes unchanged; every row of
the old/new probe table (old cuts 302–306 of 2889 ms / 306 of 5340 ms, new
story whole 2964–2967 of 2889 ms and 5381/5340 ms, parked gaps 0 ms, pending
replaced, older never starts, depth 1, line_queue 0, outside cut 304/2889 ms
gap 3 ms); retained probe logs 13 PASS + 10 FAIL lines (old) and 23 PASS + 0
FAIL (new), `launch.txt` old exit 1 44 s / new exit 0 57 s; regress log
(380 12/0 52 s, 382 20/0 58 s, stock 383 23/1 exit 1 82 s, 386 25/0 108 s,
388 20/0 55 s, 392 21/0 48 s); smoke log 48/15/PASS/288/140/6/6; suite summary
`commit=43ee007`, `tree=clean`, 76 entries, 3,461 PASS, 0 FAIL, exit 0,
`SUITE PASSED`, first log 16:40 local = 00:40 UTC, summary 17:01 local =
01:01 UTC; natural-route park/drop lines in the 396 `qa_388` log; 392 values
(pending slot gap 8 ms, outside market 306/2889 ms gap 4 ms). Own re-runs on
the committed tree reproduce every result.

Corrections made in this audit (docs only; no code, probe, test or artefact
touched):

1. **Run provenance** (§3, §5): the probe runs (old 00:21:22 UTC, new 00:22:29
   UTC), the regressions (00:28:01–00:35:04 UTC) and the smokes
   (00:36:57–00:38:53 UTC) were all made **before** code commit `43ee007`
   (00:40:09 UTC), on the working tree that became `43ee007`; only the suite ran
   on the committed `43ee007` (start 00:40:14 UTC, about 5 s after the commit).
   The record now says this; this audit's re-runs on committed `8bd2d37`
   (worktree) and `181e03f` reproduce the probe and all regression results.
2. **Retention note** (§4): the logs of the first failed runs (382 20/1 57 s,
   `island_hours` 286/2) are overwritten by the final runs and not kept. The
   audit reproduced the 382 old-wait result on the 396 code with a 2.0 s copy
   (20/1, exit 1, 57 s); the `island_hours` 286/2 result was not re-run without
   the wait (its mechanism is the same park and is covered by the 382 old-wait
   copy and the stock 383 probe).
3. **Record commit hash and audit note** (intro, new §10): the record commit is
   `181e03f94a44ac04602d27d72622c1628401f01c`, docs only on top of `43ee007`;
   §10 points to this audit.
4. **Segment table heading** (§3): the table compares the old and new runs; the
   wording "new measured 0 ms" for the accepted gap now notes the own audit
   measured 0 ms in four cases and 7 ms in `pending_replaced`, within the
   accepted −20..700 ms range (no behaviour change; the record already states
   the accepted range).

Note (not a correction of the 396 record, which has no claim about it): the
`_record`/`_queue_or_record` asymmetry around the non-story Leafwhisk clip is
recorded in §2.3 above as a code-read note only.

Unverifiable from the retained files (limits, not errors): the overwritten
first-run logs for 382 and `island_hours`; that the probe file was never edited
between the old and new runs (the probe exists only in `43ee007`; the audit
copied the committed file unchanged into the old worktree).

## 5. Residual risks and notes (not fixed)

- A newer story line still replaces an older parked story line (single
  `queued_recording` slot, 388 rule). In the fast QA route `opening-two` and
  `opening-three` are dropped as superseded; whether a fast child also loses a
  progress line this way is not observed with a child.
- The natural First Spark line now waits behind `story-open-three` for about
  2.7 s; the flow timings are unchanged within host pace, but no child has been
  observed.
- A story line that reaches `_record` while the Leafwhisk hint (non-story but
  382-protected) plays still cuts it; unchanged from 392, not measured here.
- Outside the armed opening arc (Falls, Peaks, Cove, Hollow, post-lit play) a
  story line still cuts a story line; a direct `_begin_play` harness without
  `_enter` is also outside the rule. Measured in probe case E for the post-lit
  save; other zones not measured.
- WAIT lines and `opening-spark-hint` behind an `opening-*` story clip still
  stay queued past the clip end (382 guard unchanged); behind a story clip they
  play at the end (392/393 measurement).
- Story classification is unchanged from 392: a new non-story line with
  `story-*`, `opening-*` (not one of the five hints) or a zone lantern
  light/leave id is story class; a new story line without those markers is
  treated as non-story and dropped behind a story line.
- `line_queue` is still uncapped; only the parked-story slot is single.
- Teardown: none of the own probe runs printed a leak warning (probe stderr 0 B
  for old and new); the own full suite records its normal logs (the suite has
  its own expectations). Not re-checked against packed EXE: no export in 396.
- No new performance measurement (string compares and prints only); no export,
  seal, zip, CI or multi-host run.

## 6. Proven and not proven

**Proven from git, files and own runs:**

- Scope: `8bd2d37..181e03f` = 8 files, 812+/3−; runtime change is
  `godot/world/meadow.gd` only (8+/1−); `43ee007` 5 files 523+/2−; `181e03f`
  docs only; probe 504 lines + `.uid`, not in `run_suite.sh`, not in the pack;
  version `godot-alpha.11.71`; seal/zip hashes unchanged; 396 not in any build.
- Code read: the 396 guard in `_record` after the WAIT check under
  `_opening_speech_protected()`; park via `_park_story_line` with existing
  388 logs; `_finish_recording` drains the parked slot first; forced story
  lines park; 388/392/382 rules unchanged; out-of-arc unchanged.
- Own probe: old `8bd2d37` worktree 23/10/exit 1/45 s; new committed HEAD
  23/0/exit 0/58 s; every own row in §3.1.
- Own wait checks: 382 old-wait copy 20/1/exit 1/57 s, tracked 382 20/0/58 s;
  stock 383 23/1/exit 1/82 s; tracked `island_hours` 288/0.
- Regressions all exit 0 (except the expected stock 383 failure): 380 12/0,
  382 20/0, 386 25/0, 388 20/0, 392 21/0; smokes 48/15/PASS/288/140/6/6.
- Own clean-tree suite on `181e03f` (= `43ee007` `godot/` tree): `tree=clean`,
  76 entries / 3,461 PASS / 0 FAIL / exit 0 / `SUITE PASSED`; per-log counts
  identical to 396's suite; `voice_channel` 8/0 (17 s).
- 396 retained logs and probe table agree with the record after the §4
  corrections.

**Not proven:**

- No child or human playtest; audio not heard (Dummy audio); no controller,
  touch or ROG Ally hardware; no packed EXE boot (396 made no export).
- The probe covers one short story clip (`story-open-four`, 2889 ms) and one
  opening story clip (`opening-lantern-words`, 5340 ms); not every clip.
- The First Spark ~2.7 s delay and the superseded `opening-two`/`opening-three`
  drops are observed in the fast QA route only (editor project); a slow or
  wandering child's natural opening was not measured.
- The Leafwhisk non-story clip cut by a story line via `_record` is a code
  read, not measured.
- No new performance A/B, no export, seal, zip or CI run.

**Fit:** 396 is correct, small and safe to keep for the measured opening-arc
story-vs-story rule; the corrected record is accurate for the measured scope.
No code or test change is required by this audit.

## 7. Commits

- Start HEAD = origin: `181e03f94a44ac04602d27d72622c1628401f01c`
- audit commit (docs only: this file, `docs/qa/396-story-vs-story.md`,
  `HANDOFF.md`, `MISSION_STATE.md`) on top of `181e03f`, pushed to
  `origin godot-development`.

## 8. Files

- `docs/qa/397-audit.md` — this record.
- `docs/qa/396-story-vs-story.md` — corrections listed in §4.
- `HANDOFF.md`, `MISSION_STATE.md` — 397 checkpoint entries; 396 entries
  aligned with §4.
- `godot/build/qa/397/` — own clean-tree suite logs (ignored build output).
- `godot/build/qa/397-audit/` — own probe runs, smokes, regressions, old-wait
  copy, old worktree import log, tools and logs (ignored build output).
