# 401 — QA guard fixes: script-error guard in `qa_base.gd` and `first_five.ps1` manifest

Date: 18 December 2026  
Branch: `godot-development`  
Start HEAD = origin: `d0a5f25` (400 record), tree clean, version
`godot-alpha.11.72`.  
Code commit: `68e1d39d40ceca9155afc9759fde36cd9e356f78` (5 files, 201+/20−),
then this record commit on top.

No game behaviour change, no version bump, no export, no seal or zip change.
`godot/VERSION` is still `godot-alpha.11.72`. `godot/world/` is untouched and
`godot/tools/qa/qa_first_five.gd` is left as piece 400 left it (`e950bb1`).
Only QA guard files changed: `godot/tools/qa/qa_base.gd`,
`godot/tools/qa/windows/first_five.ps1`, plus the new fixture
`godot/tools/qa/qa_401_fixture_helper_crash.gd` (+ `.uid`) and the new test
`godot/tools/qa/windows/qa_401_guard_test.ps1`.

## What changed

| File | Change |
| --- | --- |
| `godot/tools/qa/qa_base.gd` | Inner `class ScriptErrorLogger extends Logger` counts engine `Logger.ERROR_TYPE_SCRIPT` lines (a runtime script error in GDScript; own `_check(false)` lines use `push_error`, type ERROR, and do not count). Registered with `OS.add_logger()` at the start of `_initialize()`, removed at the end of `_run()`. After `await _shutdown()`, any count > 0 adds `_check(false, "the probe printed no engine SCRIPT ERROR (%d seen; first: ...)")`, so the run reports a FAIL and exits 1. The existing completion stamp (`_complete()` / `_scenario_completed()`) and `_allow_early_exit()` opt-out are unchanged. A crash inside an awaited helper resumes the caller and can still reach `_complete()`; it now fails through the logger. A crash after `_complete()` also fails. |
| `godot/tools/qa/qa_401_fixture_helper_crash.gd` (+ `.uid`) | New fast fixture (not a suite entry). Overrides `_boot` to skip the scene, runs one real check, crashes in awaited `_inner()` (`null.get_path()`), prints `QA401 continued after awaited helper crash`, then calls `_complete()`. Under the old guard that is exit 0 / 0 failures. |
| `godot/tools/qa/windows/qa_401_guard_test.ps1` | New test (not in suite). Runs the old `qa_base.gd` from `d0a5f25` with a fixture copy extending it, then the new tracked fixture, then `qa_360_fixture_unguarded.gd`. Writes work logs to gitignored `godot/build/qa/401-work/guard-test/`. Prints `QA401_GUARD RESULT=PASS`. |
| `godot/tools/qa/windows/first_five.ps1` | Manifest now 47 checks: 46 fixed names plus the dynamic `Handoff:` line. Two names updated to the 400 probe: `The packaged opening plays its two authored lines before control`, `The packaged opening fires every cue it authors`; added the missing names (e.g. `route reached the lesson...`). Handoff check is matched by pattern `^Handoff: veil -?\d+ ms \(ceiling 2500\), press to control -?\d+ ms \(ceiling 22000\)$` and must match exactly once (ceilings stay pinned). Retired `cold_open_lines` / `cold_open_cues` asserts removed; output and summary use `opening_lines`. Beat-gate error message reads `$report.beat_max_ms` (was `$report.beat_stage_max_ms`, which is now a map and crashed the cast). New `-ValidateReport <path>` switch validates an existing `first_five.json` without launching the EXE. |

## Guard test: old fails, new holds

Command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa_401_guard_test.ps1` → exit 0, `QA401_GUARD RESULT=PASS`. Logs in `godot/build/qa/401-work/guard-test/`.

| Case | Base | Exit | Result | stderr |
| --- | --- | --- | --- | --- |
| Old behaviour | `qa_base.gd` from `d0a5f25` + fixture copy | **0** | `QA qa_401_fixture_helper_crash_old: 1 check(s), 0 failure(s), 0 s`; log shows `SCRIPT ERROR` at the helper crash and `QA401 continued after awaited helper crash` — a crash read as a pass | empty |
| New behaviour | `68e1d39` base + `qa_401_fixture_helper_crash.gd` | **1** | `QA qa_401_fixture_helper_crash: 2 check(s), 1 failure(s), 0 s` | `ERROR: FAIL: the probe printed no engine SCRIPT ERROR (1 seen; first: res://tools/qa/qa_401_fixture_helper_crash.gd:20 Cannot call method 'get_path' on a null value.)` |
| Existing unguarded fixture | `68e1d39` base + `qa_360_fixture_unguarded.gd` | **1** | `QA qa_360_fixture_unguarded: 4 check(s), 2 failure(s), 2 s` | both `FAIL: the probe reached its own end (no script error aborted it)` and the new script-error FAIL |

## `first_five.ps1` validation runs

All runs used `-ValidateReport` on JSON files in `godot/build/qa/401-work/` (logs `wrapper-*.log`). No live EXE launch through the wrapper was run (see "Not covered").

| Case | Exit | Message / output |
| --- | --- | --- |
| Synthetic green copy of the 400 report | 0 | `route complete=True checks=47 failures=0`, `opening lines=story-open-one,story-open-two`, `PASS Handoff: veil 823 ms (ceiling 2500), press to control 4601 ms (ceiling 22000)`, `validate-only: report not copied, summary not written` |
| Green copy with a raised handoff ceiling | 1 | `did not run the exact required check manifest (missing 0, extra 1, handoff 0)` |
| Report with 46 checks | 1 | `ran 46 checks, expected 47; the report is incomplete.` |
| Report with 48 results | 1 | `did not write one result for every check.` |
| Report with a retired check name | 1 | `did not run the exact required check manifest (missing 1, extra 1, handoff 1)` |
| Real 400 report (`godot/build/qa/400/first-five/first_five.json`) | 1 | `A measured story-beat stage crossed 22.2 ms (worst beat 25.45 ms).` — the old cast error on `beat_stage_max_ms` is gone |

## Focused checks on `68e1d39` (before commit, no code changed after; logs `godot/build/qa/401-work/checks/`)

| Check | Result | Exit | stderr |
| --- | --- | --- | --- |
| `opening_smoke` | 48 checks / 0 failures | 0 | 0 B |
| `narration_lifecycle_smoke` | 15 / 0 | 0 | 133 B (existing ObjectDB warning) |
| `island_hours_smoke` | 288 / 0 | 0 | 1,168 B (existing LandmarkArt warnings) |
| `qa_396_story_vs_story.gd` | 23 / 0 | 0 | 250 B (existing exit teardown leak line) |
| `qa_380_flow.gd` | 12 / 0, 62 s | 0 | 0 B |
| `qa_first_five.gd` | 47 PASS / 0 FAIL, `route_complete=true`, exit 1 for performance only: `fps_mean=68.87` vs 75, `performance_pass=false`, `beat_gate_pass=false`, `beat_max_ms=25.99` vs 22.2; warmup 820 ms, time to control 4,599 ms; `opening_lines=story-open-one,story-open-two`; handoff check PASS | 1 | 133 B (ObjectDB warning) |

## Full suite on clean `68e1d39`

Gate folder `godot/build/qa/401` was recreated empty before the passing run; all own logs and work files stay in gitignored `godot/build/qa/401-work/`.

| Run | Result |
| --- | --- |
| Run 1 (clean `68e1d39`) | **Failed one entry**: `reachability` exit 1, 128 checks / 2 failures — one find hold trial `find-peaks-cairn` missed its HUD line (`hud=''`), `REACH327_SUMMARY taken=125/126 failures=1`, 478 s vs 214 s in 400. No SCRIPT ERROR; not guard-related. Host-load timing miss under a crowded host. Summary kept at `godot/build/qa/401-work/suite-summary-failed-run1.txt`; its logs were removed in cleanup. The check was not loosened. |
| Run 2 (clean `68e1d39`) | Interrupted by the session stop after 10 logs; no summary written; discarded. |
| Run 3 (fresh, clean `68e1d39`) | **76 entries / 3,461 PASS / 0 FAIL / exit 0 / tree=clean / SUITE PASSED**, summary 2026-12-18 09:07:04 UTC, `commit=68e1d39d40ceca9155afc9759fde36cd9e356f78`; console 76 `ok` lines, 0 `FAIL`; per-log `^PASS` sum 3,461, `^FAIL` 0; `suite_exit=0` |

Key logs in run 3: `version_stamp` 9/0 at `godot-alpha.11.72`, `game_feel` 43/0, `reachability` 128/0 (126/126 taken, 214 s), `voice_channel` 8/0 (17 s), `guard_fixture` expected loud crash exit 1 / 2 failures (log `guard_fixture.log` has the expected `ERROR: FAIL` lines only).

## 11.72 seal and zip

Re-hashed before any work and after the suite: **unchanged**.

| File | sha256 |
| --- | --- |
| `godot/build/StarlightHollow-ally-11.72.zip` | `12bd72e85825b48fdeada388bc0e33f2eeb9798ac9cf267d98ab3322eb1a7dba` |
| `godot/build/windows-11.72-final/StarlightHollow.exe` | `73374f8b6bb0919bf39a18daffd38bd01cf8d51219e52e58afbb7012eeff3ab3` |
| `godot/build/windows-11.72-final/SHA256SUMS` | `1d4467c6b3e1f2573ccf5473327e3a7a6d57e6413b1e2523ec9893bbbf24a902` |
| `godot/build/windows-11.72-final/BUILD.txt` | `1ad2e1ed7532fd866e6d729d4d0bd868e3c8f2b76365c2a4e95990185caddc91` |
| `godot/VERSION` | `30889b7ae383e450f6157b1849b878cf84ffe5796b770f5f7670076a4697a194` |

`sha256sum -c SHA256SUMS` inside `godot/build/windows-11.72-final`: 19/19 OK. The seal, EXE and zip were only read, never written.

## Anything else plainly wrong in the same guard files

1. `first_five.ps1` beat-gate message cast `$report.beat_stage_max_ms` to `double`, but 400 changed the report to a map (`beat_max_ms` scalar plus `beat_stage_max_ms` map), so any beat-gate failure threw a cast error instead of the real message. Fixed to `beat_max_ms`.
2. `first_five.ps1` still checked the retired report fields `cold_open_lines` / `cold_open_cues`; the 400 probe reports `opening_lines`. Removed the two loops and switched output and summary to `opening_lines`.
3. `first_five.ps1` expected 46 names but the probe emits 47 checks because the `Handoff:` line carries measured times. Fixed by pinning the ceilings with a pattern and requiring exactly one match.
4. `qa_238_secrets.gd` / `qa_197_settings.gd` still call the early-exit opt-out after awaited work. Left unchanged; with the script-error logger a crash inside that awaited work now fails the run anyway.
5. `docs/qa/315-guard-holes.md` is left as history (marked so in 400); not edited.

## Not covered

- `ScriptErrorLogger` lives in `qa_base.gd`. Harnesses that do not extend it (`qa_first_five.gd`, the smokes, the other standalone fixtures) get no script-error guard from this change. `qa_first_five.gd` was left as 400 left it, per the brief.
- The 268 `qa_base` probes were not each run individually; the 76-entry suite and the focused checks above were run.
- The wrapper's live launch path (start EXE, read report) was not run: the host performance gate fails on `qa_first_five` (fps mean and beat gate), and the brief was to fix the manifest only. The report-validation path was tested against synthetic reports and the real 400 report.
- No child playtest, no Dummy audio, no export, no rebuild.
