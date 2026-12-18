# 425 — Fold the three speech-guard probes into the QA suite

Date: 18 December 2026
Branch: `godot-development`
Start HEAD = origin: `a553df2f1a9109bbdd193ee40e19ebbbecdfdb69`
Version: `godot-alpha.11.74`
Code commit: `57f30dedd6336ab5a5ed717fae993acc1f2945e2` (4 files, +39/−87)
Files changed: `godot/tools/qa/qa_404_story_protection.gd`, `godot/tools/qa/qa_406_story_gaps.gd`, `godot/tools/qa/qa_408_parked_clip_guard.gd`, `godot/tools/qa/run_suite.sh`
Not changed: any runtime or game script, content, `.github/workflows/godot-playtest.yml`, guard script, `check_pack.ps1`, Assert-Gate, export presets, allowlist, `VERSION`, `project.godot`, seals or zips. No new build.

## 1. Defect and goal

The three probes (`qa_404_story_protection.gd` 19 checks, `qa_406_story_gaps.gd` 16 checks, `qa_408_parked_clip_guard.gd` 27 checks) were one-off probes. They extended `SceneTree` directly, had their own `_initialize`, `_run`, `_check` and `quit()`, and did not use the `qa_base` completion stamp or script-error logger. They were not in `run_suite.sh`, so `qa.ps1` and the Linux suite did not run them.

The goal was to keep every check and scenario while making each a guarded suite entry. No probe needed an early exit, so `_allow_early_exit()` was not used.

## 2. What changed

Each probe now:

- Extends `"res://tools/qa/qa_base.gd"` instead of `SceneTree`.
- Removes its own `_initialize`, `_run`, `_check`, `_frames`, and duplicate `GAME`/`game`/`errors`/`checks` declarations. It uses `qa_base._check` (which counts checks and errors and calls `push_error("FAIL: ...")` on failure), `qa_base._run()` and the script-error logger.
- Keeps its custom boot in `_boot(_with_play_click := true)`: same `GAME.instantiate()`, same save seed (`user://qa-404-%d`, `user://qa-406-%d`, `user://qa-408-%d` with `Time.get_ticks_usec()`), 6 frames, the same `Speech404Watch`/`Speech406Watch`/`Speech408Watch` node, `game._enter()`, 4 frames, and `game._protect_handoff(600.0)`. `base` is set to `game.save_base` so `qa_base` removes the probe's saves at the end.
- Keeps all original scenario and check code in `_scenario()`, unchanged in order and text. The old `_check(` count including the removed local definition was 24/14/21; the new call count is 23/13/20, exactly one fewer per file (the local function definition). Check pass counts are still 19, 16 and 27.
- Calls `_complete()` at the true end of `_scenario()`, after the final `_reset()`, and no longer prints its own summary or calls `quit()`. `qa_base` prints the summary and exits 1 on errors, a missing completion stamp or an engine `SCRIPT ERROR`.

`godot/tools/qa/run_suite.sh` adds three entries before `guard_fixture`:

```
  "story_protection||tools/qa/qa_404_story_protection.gd"
  "story_gaps||tools/qa/qa_406_story_gaps.gd"
  "parked_clip_guard||tools/qa/qa_408_parked_clip_guard.gd"
```

The script now has 79 parsed entry lines.

Hashes after the change: `qa_404_story_protection.gd` `a3e999854c6d07084a3d609e07c6c56163239229df56dbedfd3a94f908e37367`, `qa_406_story_gaps.gd` `348d17f982ac0fe1a41225ebeb280cebd82174b8ee38086411aa1a2e86afe1c7`, `qa_408_parked_clip_guard.gd` `b6958481df3473c37fd6d367e5e99ebf6abfb5942a0511b08b3be114cf3d739e`, `run_suite.sh` `5543d18a70a2349427d01367f9622501718f6275694a1fe8372259df59f8d336`. Unchanged hashes: workflow `4130de7a74feb0bacf1d0b98b1574854b3f777a092c0206c027149cd6d64bded`, `check_pack.ps1` `b387b5ee…`, allowlist `7595d5f0…`, `build.ps1` `29d4c0e7…`, `VERSION` `b9ff73b9…`, `project.godot` `ce9baa9a…`, presets `b2e67ac3…`.

## 3. Guard checks

- `guard_fixture` (`qa_360_fixture_unguarded.gd`) standalone: exit 1, 4 checks / 2 failures, lines `ERROR: FAIL: the probe reached its own end (no script error aborted it)` and the script-error FAIL. In the suite it is reported `ok   guard_fixture (expected loud crash: exit=1 failures=2)`.
- Scratch copy of `qa_404_story_protection.gd` under gitignored `godot/build/qa/425-work/guard/` with its `_complete()` line replaced by `pass`: exit 1, 19 PASS, `QA no_complete_404: 20 check(s), 1 failure(s), 33 s`, line `ERROR: FAIL: the probe reached its own end (no script error aborted it)`. The scratch copy was removed.

## 4. Standalone runs (before the suite)

Command shape for each probe:

```
.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --path godot --audio-driver Dummy --qa-no-focus-pause --script res://tools/qa/<probe>.gd
```

The three separate processes were started together (49 s wall).

| Probe | Exit | Checks | Result | Notes |
| --- | --- | --- | --- | --- |
| `qa_404_story_protection.gd` | 0 | 19 PASS / 0 FAIL | `QA qa_404_story_protection: 19 check(s), 0 failure(s), 34 s` | no ERROR or WARNING lines |
| `qa_406_story_gaps.gd` | 0 | 16 PASS / 0 FAIL | `QA qa_406_story_gaps: 16 check(s), 0 failure(s), 25 s` | one WARNING: `6 ObjectDB instances were leaked at exit` |
| `qa_408_parked_clip_guard.gd` | 0 | 27 PASS / 0 FAIL | `QA qa_408_parked_clip_guard: 27 check(s), 0 failure(s), 45 s` | one WARNING: `6 ObjectDB instances were leaked at exit` |

The ObjectDB warning is a warning only; exit code is 0 and the suite does not fail on it.

## 5. Full suite on clean `57f30de`

Command:

```
powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/425
```

Output folder `godot/build/qa/425` (fresh). Summary lines:

```
suite run 2026-12-18 23:04:42 UTC
commit=57f30dedd6336ab5a5ed717fae993acc1f2945e2
tree=clean
entries=79
pass-lines=3523
fail-lines=0
exit=0
verdict=SUITE PASSED
```

`3,461 + 19 + 16 + 27 = 3,523` PASS lines. The per-log `^PASS` sum is 3,523; no `^FAIL` lines were found in the logs. The first test log is `slice.log` at 22:40:20 UTC; the summary is 23:04:42 UTC.

Console lines for the new entries and guard:

```
ok   story_protection (0 failures)
ok   story_gaps (0 failures)
ok   parked_clip_guard (0 failures)
ok   guard_fixture (expected loud crash: exit=1 failures=2)
SUITE PASSED
```

Per-entry suite logs:

| Entry | PASS / FAIL | Summary | Warnings |
| --- | --- | --- | --- |
| `story_protection` | 19 / 0 | `QA qa_404_story_protection: 19 check(s), 0 failure(s), 34 s` | `WARNING: 8 ObjectDB instances were leaked at exit` |
| `story_gaps` | 16 / 0 | `QA qa_406_story_gaps: 16 check(s), 0 failure(s), 25 s` | `WARNING: 6 ObjectDB instances were leaked at exit` |
| `parked_clip_guard` | 27 / 0 | `QA qa_408_parked_clip_guard: 27 check(s), 0 failure(s), 45 s` | none |

The ObjectDB leak warning is intermittent in the standalone and suite logs (it appeared in standalone 406/408 and suite 404/406, not standalone 404 or suite 408). It did not fail any entry; the suite exit is 0 and `fail-lines=0`. It was not changed or investigated here.

## 6. GitHub push run

The code push triggered run `50407293820` (push, head `57f30dedd6336ab5a5ed717fae993acc1f2945e2`, attempt 1, created 2026-12-18 23:05:39 UTC, completed 23:12:47 UTC, conclusion `success`):

- `Read Godot version` success; `windows-preview` success 23:06:11–23:12:47 UTC.
- `Import, smoke test and export` 23:06:41–23:12:00 UTC: `QA qa_complete_campaign: 110 check(s), 0 failure(s), 36 s`.
- `Guard the exported pack against stray and QA files` 23:12:00–23:12:08 UTC: `entries=2200 allowlist=2200 unexpected=0 missing=0 forbidden=0`, `PACK OK  entries=2200 allowlisted=2200 unexpected=0 missing=0 forbidden=0`.
- Package success; cinematic success; upload success with artifact `Starlight-Hollow-Godot-Windows-x64`, id `17276610243`, 136,686,623 B.
- `android-preview` and `adventure-alpha-release` skipped by the ordinary push. The log has 0 `ERROR: FAIL`, 0 `SCRIPT ERROR`, 0 `##[error]` lines.
- The three new probe names appear in the log only in the commit-message metadata; the workflow did not run them (see §7).

## 7. What is not proven

- The GitHub workflow `.github/workflows/godot-playtest.yml` does not call `run_suite.sh` and has no reference to these three probes in its run commands (grep returned no match). These new entries run in local `qa.ps1` and Linux `run_suite.sh`, not in the GitHub workflow; the brief did not allow a workflow change. The push run above was green but did not execute them.
- No Linux local run of `run_suite.sh` was done; the Windows `qa.ps1` suite is the measured suite.
- The ObjectDB leak warning is intermittent and not diagnosed; it is not treated as a failure by the suite.
- The probes still use Dummy audio, headless mode and timing-based real-clip checks; no human, child, controller or hardware validation was done.
- No build, export, seal or zip was made or rechecked. The suite ran on the clean code commit; the docs commit is separate.
- Standalone logs and scratch were removed; suite logs and `suite-summary.txt` remain in gitignored `godot/build/qa/425/`.

## 8. Next item before the January freeze

Dispatch the release path from the green tree and boot-check the downloaded Windows artifact. If the speech probes should also guard GitHub pushes, a separate authorized workflow change is needed to run the suite or these three entries in CI. Human/child playtest remains open.
