# 403 — independent audit of passes 400, 401 and 402

Date: 18 December 2026
Branch: `godot-development`
Start HEAD = origin: `f7db3cedd1482b63e0771aea576f909538b57ce8` (tree clean),
version `godot-alpha.11.72`.
Audited: passes 400 (`492ef92`, `e950bb1`, record `d0a5f25`), 401 (`68e1d39`,
record `0f5f2ae`) and 402 (`e7d4297`, record `f7db3ce`); scope
`b5563f5..f7db3ce`; records `docs/qa/400-tidy-pass.md`,
`docs/qa/401-qa-guard.md`, `docs/qa/402-story-outside-arc.md`.
Own logs and tools (gitignored): `godot/build/qa/403-work/` — `old/` and `new/`
(qa_402 probe), `regress/` (six probes), `smokes/`, `guard-test.log`,
`validate-400-after.log`, `tools/` (`old402.sh`, `run_regress403.ps1`,
`run_smokes403.ps1`). Own clean-tree gate logs: `godot/build/qa/403/`
(console `godot/build/qa/403-console.log`). No runtime, probe, test, version,
export, seal or zip was changed by this audit; the only repository changes are
docs.

## Verdicts

| Area | Verdict | Summary |
| --- | --- | --- |
| 400 tidy pass | **PASS** | Comment and docs only in `492ef92` (`meadow.gd` 1 comment word `646`→`672`, `found_secret.gd` 16+/15− all `##` comments, `docs/qa/315-guard-holes.md`, two Blender builder comment/docstring lines) and harness guards only in `e950bb1` (`qa_first_five.gd` 9+/2−: skip cached meshes not in the tree, read `surface_get_format` only on an `ArrayMesh`; no check, threshold or route changed). No runtime behaviour change. Record numbers match the logs on disk (suite 76/3,461/0, three `qa_first_five` runs, 318,330 B / 710-error stderr before, 0 B after, `run_flow386.ps1` 25/1 with 1499 ms puff hint). Seal and zip unchanged. |
| 401 QA guard | **PASS WITH CORRECTION** | Guard test reproduced exactly: old `qa_base.gd` exit 0 / 1 check / 0 failures (crash read as pass), new base exit 1 / 2 checks / 1 failure (`FAIL: the probe printed no engine SCRIPT ERROR (1 seen; first: …:20 Cannot call method 'get_path' on a null value.)`), unguarded `qa_360` exit 1 / 4 checks / 2 failures; `QA401_GUARD RESULT=PASS`, exit 0. `first_five.ps1` manifest matches 47 checks: real 400 report passes the manifest/handoff gate and stops at the real beat gate `worst beat 25.45 ms`; all six wrapper validation logs match the record's messages. The record names two wrong paths (docs-only correction made): guard-test logs are in `godot/build/qa/401/guard-test/`, not `401-work/guard-test/`; the real 400 report is `godot/build/qa/400/first-five-after/first_five.json`, not `400/first-five/first_five.json`. |
| 402 story outside arc | **PASS** | Runtime change is `godot/world/meadow.gd` only, 8+/4−, one hunk in `_record`. Story classification, WAIT lines, the arc-only `non_story_cuts_story` drop, the single pending slot with newer-replaces-older (`SPEECH388 park` / `drop … why=story_waits`), `_finish_recording`, the zone-intro park, owner-slot rule, spark hint and the 380/382/386/388/392 protections are unchanged. Own probe runs: old clean `0f5f2ae` worktree **21 checks / 8 failures / exit 1 / 24 s**; HEAD `f7db3ce` **21 / 0 / exit 0 / 32 s**. `qa_396` case E changed honestly (story line → non-story market line, same assertions, 23 checks, arc cases A–D untouched). Six regressions and six smokes all exit 0 with the record's counts. Own clean-tree suite: **tree=clean, 76 entries / 3,461 PASS / 0 FAIL / exit 0 / SUITE PASSED**. |
| 399-era seal and zip | **PASS** | Seal 20 files, EXE 211,763,784 B sha256 `73374f8b…`, `BUILD.txt` 75 B sha256 `1ad2e1ed…`, `SHA256SUMS` 19 lines 1,645 B sha256 `1d4467c6…`, `sha256sum -c` 19/19 OK exit 0, `seal_check.ps1 -Seal` exit 0 `SEAL LOGS OK`; ally zip 135,672,870 B sha256 `12bd72e8…`; all unchanged before and after the suite; `godot/VERSION` `30889b7a…` (`godot-alpha.11.72`). Pack: EXE sha256 equals the 11.72 EXE parsed in the 399 audit (2,200 entries, 0 probe/tool/test entries), and direct scans of the EXE for `qa_400`, `qa_401`, `qa_402`, `qa_base.gd`, `qa_360_fixture`, `tools/qa`, `qa_396_story` return 0 hits; `run_suite.sh` has 0 matches for `qa_400`/`qa_401`/`qa_402`. |

**All three passes are sound and match their records; one docs-only path
correction was made in the 401 record. No runtime fix is needed.**

## 1. Scope `b5563f5..f7db3ce`

`git diff --stat b5563f5..f7db3ce` = **19 files, 1,229+/64−**; under `godot/`
11 files, 768+/54−. `git diff --numstat`:

| Commit | Files | What |
| --- | --- | --- |
| `492ef92` (400) | `docs/qa/315-guard-holes.md` 22+/7−, `godot/world/adventure/found_secret.gd` 16+/15−, `godot/world/meadow.gd` 1+/1−, `tools/blender/build_market_lantern.py` 1+/1−, `tools/blender/build_meadow_sun_gate.py` 1+/1− | Comments/docs only. `found_secret.gd` diff is entirely `##` comments; `meadow.gd` is one comment word; the Python files are one comment line and one docstring word. No code line changed. |
| `e950bb1` (400) | `godot/world/qa_first_five.gd` 9+/2− | Two harness guards only (`is_inside_tree()` check before reading a cached mesh; `surface_get_format` only on `ArrayMesh`). No check, threshold or route change. |
| `68e1d39` (401) | `qa_base.gd` 35+/1−, `qa_401_fixture_helper_crash.gd` 29+ + `.uid`, `windows/first_five.ps1` 30+/19−, `windows/qa_401_guard_test.ps1` 106+ | QA guard files only; no game code. |
| `e7d4297` (402) | `godot/world/meadow.gd` 8+/4−, `tools/qa/qa_396_story_vs_story.gd` 15+/12−, `tools/qa/qa_402_story_outside_arc.gd` 517+ + `.uid` | One runtime hunk in `_record`; `qa_396` header + case E; new non-suite probe. |
| `d0a5f25`, `0f5f2ae`, `f7db3ce` | `HANDOFF.md`, `MISSION_STATE.md`, `docs/qa/400-tidy-pass.md`, `401-qa-guard.md`, `402-story-outside-arc.md` | Records/docs only. |

Runtime change in the whole range is `godot/world/meadow.gd` only (two changes:
the 400 comment line, 1+/1−; the 402 `_record` hunk, 8+/4−). No file under
`godot/tests/`, `godot/assets/`, `godot/VERSION` or `godot/project.godot`
changed. No probe, tool or test file is in the 11.72 pack: the EXE sha256 is
the sealed one parsed in 399 (2,200 entries, 0 probe/tool/test entries), and
direct string scans of the EXE find 0 hits for `qa_400`, `qa_401`, `qa_402`,
`qa_base.gd`, `qa_360_fixture`, `tools/qa` and `qa_396_story`; `run_suite.sh`
contains none of the new probes.

## 2. 402 code read and probe (own runs)

`git show e7d4297 -- godot/world/meadow.gd` has one hunk in `_record` (lines
1332–1341). Current code:

```gdscript
var story_playing := voice.playing and _is_story_clip(_voice_stream_id())
if story_playing and _is_story_clip(parsed.clip):
    _park_story_line(line, "story_waits")
    return
if _opening_speech_protected() and story_playing:
    _note_speech_drop(parsed.clip, "non_story_cuts_story")
    return
```

Read against the rest of the file (unchanged by 402):

- WAIT lines still queue in `line_queue` first, above the guard.
- Story classification `_is_story_clip` is unchanged: zone lantern light/leave,
  `story-*`, `opening-*` except five hint ids (`opening-spark-hint`,
  `opening-lantern-wick-near`, `opening-lantern-grove`, `opening-lantern-near`,
  `opening-lantern-dark`); everything else is non-story.
- The non-story drop (`non_story_cuts_story`) is still inside
  `_opening_speech_protected()` (`_opening_arc() and play_started_ms > 0`).
- `_park_story_line` keeps the single pending slot: one existing pending line
  is logged as `SPEECH388 drop clip=… playing=… why=story_waits`, then the
  newer line replaces it; `SPEECH388 park clip=… playing=…` is the same line as
  before; no new log prefix, why string or slot.
- `_finish_recording` still drains `queued_recording` first, before
  `line_queue` and the 382 staleness guard.
- `_on_island_narrated` is unchanged: arc Honey mute, arc zone-lantern defer,
  `owner_slot_full_story` drop when the slot is full behind a story line, arc
  zone-intro park (`story_waits`), then `_record`.
- `_on_spark_hint` still holds `opening-spark-hint` in `line_queue` behind a
  story line; `_queue_or_record` is unchanged and still arc-gated for its drop
  and park branches.
- `_speak` still clears `queued_recording` for a non-forced line (unchanged;
  the open case below follows from it).

Probe `godot/tools/qa/qa_402_story_outside_arc.gd` (extends `SceneTree`, not in
`run_suite.sh`, 517 lines) run by me on a clean detached `0f5f2ae` worktree in
`%TEMP%/starlight403old` (import exit 0; probe file copied in identical;
worktree removed) and on the committed `f7db3ce` tree, headless, Dummy audio:

| | Old `0f5f2ae` | New `f7db3ce` | Record old / new |
| --- | --- | --- | --- |
| Totals | **21 checks / 8 failures / exit 1 / 24 s** | **21 / 0 / exit 0 / 32 s** | 21/8/exit 1/24 s / 21/0/exit 0/32 s |
| stderr | 249 B | 249 B | 0 B both (their logs on disk are 0 B) |
| `outside_direct_story_record` | cut 303/2889 ms, words start gap 0, pending empty, depth 0 | story whole 2891/2889 ms, words gap 0, whole 5386/5340 ms, pending depth 1, max depth 1 | cut 302 / whole 2942, words 5388 |
| `outside_pending_replaced` | cut 305/2889 ms, older started=true | story whole 2968, older never starts, wick gap 0, whole 5856/5767 ms, depth 1 | whole 2966, wick 5850 |
| `outside_forced_story_record` | cut 303/2889 ms, not parked | story whole 2960, parked, plays whole 5385/5340 ms, gap 0 | whole 2966, 5388 |
| `outside_non_story_still_cuts` | cut 306/2889 ms, gap 4, not parked (pass) | cut 307/2889 ms, gap 5, not parked (pass) | 304 / 305 gap 4 |
| `leafwhisk_non_story_clip_cut` | cut 304/4111 ms, story start gap 3, not parked (pass) | cut 303/4111 ms, gap 2, not parked (pass) | 305 / 303 gap 2 |

The setup checks (armed arc through `_enter()`, arc over with `star-lantern-lit`,
classification sample) pass on both. My cut/whole ms differ from the record by
1–8 ms, normal run variance; the 249 B stderr is the intermittent exit teardown
leak (`WARNING: 4 ObjectDB instances were leaked at exit`, `ERROR: 2 resources
still in use at exit`), also seen in the smokes below; the 402 record's own
`probe.err.log` files on disk are 0 B, so its "stderr 0 B both" is true for its
run.

## 3. `qa_396_story_vs_story.gd` case E

Diff `b5563f5..e7d4297` on the probe: header comment plus case E only. Case E
now records the non-story market line (`game.catalog.hub.market.items[0].quote`,
`market-price-b886636c`) while `story-open-four` plays, and keeps the same two
assertions: the new line starts within 0..300 ms and the story is cut (not
whole); pending is empty and queue depth 0. Cases A–D and their assertions are
untouched; check count stays 23. This is honest, not weakened: the old
expectation (a story line cutting a story line outside the arc) is the rule
402 changes on purpose, and `qa_402` now proves the new rule; case E pins the
unchanged out-of-arc non-story cut. My run: **23 checks / 0 failures / exit 0**,
`MEASURE396 case=outside_non_story_cuts story_shown_ms=306/2889 late_gap_ms=5
pending= depth_at_trigger=0` (same 306/5 as the record).

## 4. Regressions and smokes named in the 402 record (own runs, HEAD `f7db3ce`)

Regress script in `godot/build/qa/403-work/tools/run_regress403.ps1` (same
commands as the 402 script: 1920×1050 windowed with
`STARLIGHT_QA_GRABBER=0`, Dummy audio, `--qa-no-focus-pause`; `qa_392` and
`qa_396` headless):

| Run | Own result | Time | Record |
| --- | --- | ---: | --- |
| `qa_396_story_vs_story.gd` | 23 / 0, exit 0, stderr 0 B | 58 s | 23/0, 57 s |
| `qa_392_opening_speech.gd` | 21 / 0, exit 0, stderr 0 B | 48 s | 21/0, 46 s |
| `qa_388_grove_speech.gd` | 20 / 0, exit 0, stderr 0 B | 57 s | 20/0, 54 s |
| `qa_386_flow.gd` | 25 / 0, exit 0, stderr 0 B | 110 s | 25/0, 107 s |
| `qa_382_speech_order.gd` | 20 / 0, exit 0, stderr 0 B | 61 s | 20/0, 57 s |
| `qa_380_flow.gd` | 12 / 0, exit 0, stderr 0 B | 55 s | 12/0, 52 s |

Measured details match the record within run variance: `qa_388` arrival 34.81 s,
`story-grove-arrive` start 36.95 s shown 6189/6169 ms, `wick_take` 42.41 s,
`opening-lantern-wick-take` delay 0.73 s shown 7079/5767 ms, `queue_max=1`
(record 34.85 / 37.00 / 6195 / 42.46 / 0.74 / 7087). `qa_386` `dead_max_s=6.18`,
`captions=8`, `glide_hint_drawn_ms=0`, `puff_hint_drawn_ms=1579` (record 6.21,
1504). `qa_392` outside market cuts 304/2889 ms gap 4 ms, `outside_queue`
`hour-hint` queues and starts 9 ms after the story ends, 2907/2889 ms whole
(record 2907/2889). `qa_382` `a_lantern_shown_ms=3471`.

Smokes (`run_smokes403.ps1`, headless Dummy audio; `adventure_smoke` adds
`--fixed-fps 60`), all exit 0:

| Smoke | Own result | Record |
| --- | --- | --- |
| `opening_smoke` | 48 PASS / 0 FAIL | 48/0 |
| `narration_lifecycle_smoke` | 15 / 0 | 15/0 |
| `island_hours_smoke` | 288 / 0 | 288/0 |
| `adventure_smoke` | 140 / 0 | 140/0 |
| `narration_smoke` | 6 / 0 | 6/0 |
| `opening_quiet_smoke` | 6 / 0 | 6/0 |

Smoke stderr in my run: 250 B on `opening_smoke`, `adventure_smoke` and
`opening_quiet_smoke`, 0 B on the others, 1,168 B on `island_hours_smoke`
(existing LandmarkArt warnings); the 250 B is the same intermittent teardown
leak, exit 0. The 402 record does not claim smoke stderr bytes.

## 5. 401 guard test and wrapper manifest (own runs)

`powershell.exe -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa_401_guard_test.ps1` → exit 0,
`QA401_GUARD RESULT=PASS old_hole_reproduced=true new_failure_reported=true
unguarded_still_loud=true` (log `403-work/guard-test.log`; work logs written by
the script to `godot/build/qa/401/guard-test/`):

| Case | Own run | Record |
| --- | --- | --- |
| Old base (`d0a5f25`) + fixture copy | exit **0**, 1 check, 0 failures; stderr has the awaited-helper `SCRIPT ERROR` at line 20 and stdout `QA401 continued after awaited helper crash` | same |
| New base (`68e1d39`) + `qa_401_fixture_helper_crash.gd` | exit **1**, 2 checks, 1 failure; stderr `ERROR: FAIL: the probe printed no engine SCRIPT ERROR (1 seen; first: res://tools/qa/qa_401_fixture_helper_crash.gd:20 Cannot call method 'get_path' on a null value.)` | same |
| `qa_360_fixture_unguarded.gd` | exit **1**, 4 checks, 2 failures (both FAIL lines: own-end and script-error) | same |

The guard works as described: `ScriptErrorLogger extends Logger` is added in
`_initialize()`, counts `Logger.ERROR_TYPE_SCRIPT`, is checked after
`await _shutdown()` in `_run()`, adds a `_check(false, …)` and exits 1 through
the normal failure path; `_complete()`/`_allow_early_exit()` are unchanged.

`first_five.ps1` manifest: `$expectedChecks = 47`, static `$requiredChecks` has
46 names (asserted equal to 47 minus the dynamic line), the Handoff line is
matched by the pinned-ceiling pattern and must match exactly once. I ran
`-Exe <sealed EXE> -ValidateReport godot/build/qa/400/first-five-after/first_five.json`
(log `403-work/validate-400-after.log`): exit 1 with `A measured story-beat
stage crossed 22.2 ms (worst beat 25.45 ms).` — it passed the version, route,
47-check count, 47 unique results, Handoff pattern and missing/extra manifest
gates before the real beat gate, so the manifest matches the 47 names the probe
emits. The 401 record's own six `wrapper-*.log` files confirm every case in its
table (green synthetic exit 0; raised ceiling `missing 0, extra 1, handoff 0`;
46 checks `ran 46 checks, expected 47`; 48 results `did not write one result for
every check.`; retired name `missing 1, extra 1, handoff 1`; real 400 report
`worst beat 25.45 ms`). Note `-Exe` stays a mandatory parameter even with
`-ValidateReport`; the 401 record's path to the real report was wrong (see §7).

## 6. 400 tidy pass and its numbers

- `492ef92`: read the diff. `found_secret.gd` changes only `##` doc comments;
  `meadow.gd` changes one comment word (`646`→`672`, matching the 386/387
  logs); `docs/qa/315-guard-holes.md` is docs; the two Blender files change one
  comment (`0.12`→`0.14 m`) and one docstring word (`arched`→`straight`). No
  builder or asset was rebuilt; `godot/assets/models/` is untouched in the
  range.
- `e950bb1`: read the diff. Only two harness guards in `qa_first_five.gd`
  (skip a cached mesh that is not inside the tree; guard `surface_get_format`
  to `ArrayMesh`); no check, threshold or route line changed.
- Record numbers checked against files on disk:
  - `godot/build/qa/400/suite-summary.txt`: `commit=e950bb1…`, `tree=clean`,
    76 entries, 3,461 pass-lines, 0 fail-lines, exit 0, `SUITE PASSED`
    (03:44:04 UTC); 76 logs, 3,461 `^PASS`, 0 `^FAIL`.
  - `qa_first_five` reports: before 47 checks / 0 failures, route complete,
    fps 66.97, beat over 12, warmup 688 ms, control 4488 ms; sealed 47/0, fps
    67.65, over 6, warmup 657 ms, control 4455 ms; after 47/0, fps 58.82, beat
    `beat_frames_over_budget` 35, beat max 25.45 ms, warmup 823 ms, control
    4601 ms; fallbacks 0, teleports 0, soft locks 0, `play_pressed=true` in
    all three. Before stderr 318,330 B with 710 `is_inside_tree` lines; after
    no stderr file (0 B). All match the record.
  - `run_flow386.ps1 -Project godot`: `launch.txt` `commit=e950bb1… tree=clean`,
    25 checks / 1 failure, `puff_hint_drawn_ms=1499` (record 1499 ms), exit 1.
  - 400 check logs in `godot/build/qa/400/checks/`: opening 48/0 (stderr 250 B),
    narration_lifecycle 15/0 (0 B), island_hours 288/0 (1,168 B), qa_396 23/0
    (0 B), qa_380_flow 12/0 (0 B). All match the record.

## 7. Corrections made (docs only)

`docs/qa/401-qa-guard.md`:

1. Table row for `qa_401_guard_test.ps1`: work logs path
   `godot/build/qa/401-work/guard-test/` → `godot/build/qa/401/guard-test/`
   (the script's `$work` is `godot/build/qa/401/guard-test`, as its own log
   statement in the same section shows).
2. Guard-test section: `Logs in godot/build/qa/401-work/guard-test/` →
   `Logs in godot/build/qa/401/guard-test/`.
3. Wrapper table: real 400 report path
   `godot/build/qa/400/first-five/first_five.json` →
   `godot/build/qa/400/first-five-after/first_five.json` (the folder
   `400/first-five/` does not exist; the 400 runs are `first-five-before`,
   `first-five-sealed`, `first-five-after`).

Nothing else in the 400, 401 or 402 records, `HANDOFF.md` or
`MISSION_STATE.md` was found wrong. The 402 record's numbers are corroborated
by its own logs and by my re-runs within normal millisecond variance.

## 8. Own clean-tree suite

`powershell.exe -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/403` on committed clean `f7db3ce`
(started 10:06 UTC, summary written 2026-12-18 10:27:41 UTC):

```text
suite run 2026-12-18 10:27:41 UTC
commit=f7db3cedd1482b63e0771aea576f909538b57ce8
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Runner exit 0; console 76 `ok` lines, 0 `FAIL`; 76 `*.log` files with 3,461
`^PASS` and 0 `^FAIL`; per-log PASS/FAIL counts identical to the `402` gate's
76 test logs (0 diffs). Key logs: `version_stamp` 9/0
(`Version stamp smoke: 0 failure(s)`, `godot-alpha.11.72`),
`game_feel` 43/0, `reachability` 128/0 (`REACH327 summary: 126/126 taken, 0
failures`), `voice_channel` 8/0, `guard_fixture` expected loud crash
(`ok guard_fixture (expected loud crash: exit=1 failures=2)`). `git status
--porcelain` empty before and after; my extra logs stay in
`godot/build/qa/403-work/`.

## 9. 11.72 seal and zip (own checks, before and after the suite)

| File | Measured sha256 | Brief / record | Result |
| --- | --- | --- | --- |
| `godot/build/windows-11.72-final/StarlightHollow.exe` | `73374f8b6bb0919bf39a18daffd38bd01cf8d51219e52e58afbb7012eeff3ab3` | same | match |
| `SHA256SUMS` | `1d4467c6b3e1f2573ccf5473327e3a7a6d57e6413b1e2523ec9893bbbf24a902` | same | match |
| `BUILD.txt` | `1ad2e1ed7532fd866e6d729d4d0bd868e3c8f2b76365c2a4e95990185caddc91` | same | match |
| `godot/build/StarlightHollow-ally-11.72.zip` | `12bd72e85825b48fdeada388bc0e33f2eeb9798ac9cf267d98ab3322eb1a7dba` | same | match |
| `godot/VERSION` | `30889b7ae383e450f6157b1849b878cf84ffe5796b770f5f7670076a4697a194` | `godot-alpha.11.72` | unchanged |

Seal has 20 files; `sha256sum -c SHA256SUMS` 19/19 OK exit 0;
`seal_check.ps1 -Seal` exit 0 `SEAL LOGS OK`. The seal and zip were only read,
never written.

## 10. Not proven / left open

- **Open case, unchanged:** a story line that calls `_record` while the
  non-story Leafwhisk hint clip (`call-site-648cb2db`, 4111 ms) plays still cuts
  it (measured again: 303/4111 ms, story line starts 2 ms after trigger,
  pending empty, depth 0).
- **Open case, unchanged:** outside the opening arc non-story lines still cut a
  playing story line, and a non-forced cut clears a parked story line
  (`_speak` clears `queued_recording`). Honey's idle quips are one such
  non-story line outside the arc; `qa_402` holds them with
  `_protect_handoff(600.0)` for its short run. This is the unchanged out-of-arc
  non-story policy, not a 402 regression.
- The 402 probe uses four clip ids plus the market line and is headless Dummy
  audio; shown ms are not an audio-device measurement. It extends `SceneTree`
  directly, so it has no `qa_base` script-error guard.
- `qa_first_five` itself was not re-run live in this audit (400 ran it three
  times); I validated the existing 400 report through the wrapper only. The
  wrapper live-launch path was not run. `-Exe` remains mandatory with
  `-ValidateReport`.
- The intermittent exit teardown leak (4 ObjectDB + 2 resources, 249–250 B
  stderr) appeared in my two probe runs and three smokes; all exited 0. Not a
  claimed regression; still not fixed.
- No child or human playtest, no audio listening, no controller, touch or ROG
  Ally run, no hardware FPS measurement, no new export of the 11.72 build (the
  sealed EXE carries the pre-400 `qa_first_five.gdc` harness guards). No
  version bump, no pack, seal or zip change.
- The 268 `qa_base` probes were not each run individually; the clean-tree
  suite, the guard test, the six regressions and the six smokes were run.

## 11. Files changed by this audit

- `docs/qa/403-audit.md` (new).
- `docs/qa/401-qa-guard.md` (three path corrections only).
- `HANDOFF.md`, `MISSION_STATE.md` (403 checkpoint).
