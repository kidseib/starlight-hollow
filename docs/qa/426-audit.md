# 426 — Full independent audit of pieces 423, 424 and 425

Date: 18 December 2026
Branch: `godot-development`
Start HEAD = origin: `8c61d13ef7424c4f52fff78ab652e8d074a71777`, tree clean
Version: `godot-alpha.11.74`

Audit only. This piece changes docs only: this audit, `HANDOFF.md` and `MISSION_STATE.md`. No test, probe, runtime, content, workflow, guard, allowlist, preset, script, seal or zip changed. Own logs and tools are in gitignored `godot/build/qa/426/` and `godot/build/qa/426-work/`.

## 1. Verdict

| Piece | Verdict | Short reason |
| --- | --- | --- |
| 423 — restore the `grove-letter-s` rescue check | **PASS** | The commit is exactly the one moved check; the audit rerun gives 110 checks / 0 failures with the s PASS line; CI run `50400316560` matches the record. |
| 424 — boot check of the CI artifact | **PASS** | Every claim matches the 424 logs and the GitHub artifact data; exit codes were not written to any log, so exit 0 follows from the harness code, not from a captured code. |
| 425 — fold the speech-guard probes into the suite | **PASS** | All 19/16/27 checks are preserved with the same text, order and thresholds; `_complete()` is at the true end; standalone, guard and full-suite reruns match the record. |

No false or unsupported statement was found in `docs/qa/423-restore-letter-s-check.md`, `docs/qa/425-suite-speech-probes.md`, the 423/425 entries of `HANDOFF.md` or `MISSION_STATE.md`. No correction line was needed in the 423 or 425 record. Two notes are added only here: 424 has no committed record, and the local 423 run logs are no longer on disk.

## 2. History and hashes

Scope `c9d6fde..8c61d13` is 4 commits, 9 files (`git log --stat`, `git diff --name-status c9d6fde 8c61d13`):

| Commit | Piece | Files | Lines |
| --- | --- | --- | --- |
| `52f02841d9446b4e7c62f38e3b57ad5d42d1e788` | 423 code | `godot/tools/qa/qa_playthrough_a.gd` only | +2/−1 |
| `a553df2f1a9109bbdd193ee40e19ebbbecdfdb69` | 423 docs | `docs/qa/423-restore-letter-s-check.md` (new), `HANDOFF.md`, `MISSION_STATE.md` | 86+/1− |
| `57f30dedd6336ab5a5ed717fae993acc1f2945e2` | 425 code | `godot/tools/qa/qa_404_story_protection.gd`, `qa_406_story_gaps.gd`, `qa_408_parked_clip_guard.gd`, `godot/tools/qa/run_suite.sh` | +39/−87 |
| `8c61d13ef7424c4f52fff78ab652e8d074a71777` | 425 docs | `docs/qa/425-suite-speech-probes.md` (new), `HANDOFF.md`, `MISSION_STATE.md` | 132+/1− |

Piece 424 has no commit and no repo file (`docs/qa/424*` does not exist; 424 is named in no committed record). Parent links are correct: `52f0284` → `c9d6fde`, `a553df2` → `52f0284`, `57f30de` → `a553df2`, `8c61d13` → `57f30de`.

Hashes of the changed probe and suite files at HEAD match the records:

- `qa_playthrough_a.gd` `043b86d0cc5b17ba3b8df46c1c22a2424ed396e9f2caf232a614d72523602274` (start at `c9d6fde` with the working-tree CRLF line ends: `826468e913edd231899930a0cdcc197ba64c6d22da507e9aeb04d89891de7ce4`, as the record says; the LF-only blob hashes to `aacb247e…`, so the record used the working-file convention).
- `qa_404_story_protection.gd` `a3e99985…`, `qa_406_story_gaps.gd` `348d17f9…`, `qa_408_parked_clip_guard.gd` `b6958481…`, `run_suite.sh` `5543d18a…`.

Not changed by any commit in the range, hashes checked at HEAD: workflow `4130de7a74feb0bacf1d0b98b1574854b3f777a092c0206c027149cd6d64bded` (435 lines), `godot/VERSION` `b9ff73b91244c85e4ca4e2c497de6ad9aed77d2dafc9c59156db6f2ea8063a9d` (`godot-alpha.11.74`), `godot/project.godot` `ce9baa9a0cec7facfc2c6231cb2aa631c84ccd48199beef354734f08183844ab`, `check_pack.ps1` `b387b5ee…`, `pack_allowlist.txt` `7595d5f0…`, `build.ps1` `29d4c0e7…`, `export_presets.cfg` `b2e67ac3…`. No runtime or content file, no workflow, guard, Assert-Gate, allowlist, preset, version, seal or zip changed. 0 tracked `.exe`/`.zip`/`.pck` files.

## 3. Piece 423 — PASS

### 3.1 The diff is exactly the moved check

`git show 52f0284 -- godot/tools/qa/qa_playthrough_a.gd` is one hunk, +2/−1, in `_finish_chapter()`:

```diff
 					if quest.carrying == id:
 						break
 					await physics_frame
-			_check(quest.carrying == id and entry.done, "Rescued and carried " + id)
+		# 423: check every letter, including grove-letter-s, after the branch.
+		_check(quest.carrying == id and entry.done, "Rescued and carried " + id)
 		if quest.carrying != id:
 			return
```

- The check is now at `godot/tools/qa/qa_playthrough_a.gd:197` with 2 tabs, after the `if id == "grove-letter-s": ... else: ...` block and inside the `for id` loop, so it runs for s, u and n. It was at line 196 with 3 tabs inside `else:` before this commit, and at line 171 with 2 tabs before 419 (`git show 9b4b6bc:godot/tools/qa/qa_playthrough_a.gd` line 171, tabs confirmed).
- The expression is unchanged: `quest.carrying == id and entry.done`.
- The bounded 240-physics-frame spring wait is still inside `if spring:` (lines 182–195) and is followed by the common check.
- No other check, text or line changed in this commit; `git diff --check c9d6fde 52f0284` exits 0; the commit touches one file.
- `_check` is `qa_base.gd:552`; `qa_playthrough_a.gd` extends `res://tools/qa/qa_base.gd`; `qa_base._run()` exits with `quit(1 if errors else 0)`. The workflow command at `.github/workflows/godot-playtest.yml:140` runs `qa_complete_campaign.gd`.

### 3.2 Audit rerun

Command (exact CI flags):

```
.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --fixed-fps 60 --audio-driver Dummy --path godot --script res://tools/qa/qa_complete_campaign.gd
```

Result (log `godot/build/qa/426-work/423-campaign.log`): exit 0, 110 PASS / 0 FAIL, internal 79 s, wall 85 s, 0 engine `ERROR:` / `WARNING:` / `SCRIPT ERROR` lines. Lines: 136 `PASS: Rescued and carried grove-letter-s`, 144 `PASS: Rescued and carried grove-letter-u`, 153 `PASS: Rescued and carried grove-letter-n`, 776 `QA qa_complete_campaign: 110 check(s), 0 failure(s), 79 s`. The line numbers 136/144/153 match the record. The audit wall and internal times (85 s / 79 s) are slower than the record's 62 s / 59 s; that is a different run on a different load, not a contradiction.

Limit: the record's own local logs (`godot/build/qa/423-work/`) and its six negative scratch runs are no longer on disk (the record says the scratch folder was deleted and does not claim the run logs were kept). The local 62 s / 59 s single run, the four parallel runs and the six false-state runs cannot be re-checked from disk. The audit rerun confirms the positive s, u and n checks; the negative side is plain from the code: the same `_check` runs for s with the same expression, so a wrong `carrying` or false `entry.done` fails it.

### 3.3 GitHub run `50400316560`

Verified read-only with `gh` (run metadata, artifact API, job log `godot/build/qa/426-work/gh-50400316560.log`, 14,754 lines):

- `push`, head `52f02841d9446b4e7c62f38e3b57ad5d42d1e788`, attempt 1, created 2026-12-18 22:19:04Z, completed 22:25:49Z, conclusion `success`.
- `Read Godot version` success 22:19:12–22:19:29Z; `windows-preview` success 22:19:35–22:25:48Z, all steps success: `Import, smoke test and export` 22:20:04–22:25:07Z; guard 22:25:07–08Z; package 22:25:08–09Z; cinematic 22:25:09–40Z; upload 22:25:40–46Z. `android-preview` and `adventure-alpha-release` skipped.
- Import step: `PASS: Rescued and carried grove-letter-s` at 22:24:08.5803875Z (line 10660), u at 22:24:08.9978517Z (line 10668), n at 22:24:09.6342197Z (line 10677); `QA qa_complete_campaign: 110 check(s), 0 failure(s), 32 s` at 22:24:36.3107193Z (line 11309).
- Guard: `entries=2200 allowlist=2200 unexpected=0 missing=0 forbidden=0` and `PACK OK  entries=2200 allowlisted=2200 unexpected=0 missing=0 forbidden=0` (lines 14534–14535).
- Package: all `SHA256SUMS` rows `OK`, `SHA256SUMS` 970 B, `StarlightHollow.exe` 211,760,904 B (log lines 14565–14581). Cinematic: 19 PASS / 0 FAIL, including `PASS: Player is active after a skip` and `PASS: Player is active after automatic completion`; the Vulkan-unavailable fallback to OpenGL 4.6 llvmpipe appears as the record says.
- Upload: `With the provided path, there will be 12 files uploaded` (line 14711). Artifact API: id `17273032248`, `Starlight-Hollow-Godot-Windows-x64`, 136,686,680 B, digest `sha256:c6c07375e675229506e8309828ad00c7290fc8cea1ab027514b1944cad8b5b3b`, created 2026-12-18T22:25:46Z, not expired.
- Counts: 1,325 `PASS:` lines (1,306 in Import, 19 in Cinematic); 0 `ERROR: FAIL`, 0 `SCRIPT ERROR`, 0 `##[error]`.

Every 423 record statement checked holds.

## 4. Piece 424 — PASS (log limits noted)

424 made no commit. Its only trail is gitignored `godot/build/qa/424-work/`: `artifact-record.txt`, `headless.out/err.log`, `window.out/err.log`, `window-long.out/err.log`, `boot-h.out/err.log`, `boot-w.out/err.log`, `pack-check.out/err.log`. All six `.err.log` files are 0 B. The extracted `artifact/` folder is no longer on disk (`ls godot/build/qa/424-work/artifact` fails).

### 4.1 What the logs prove

- **Artifact identity.** `artifact-record.txt` names artifact `Starlight-Hollow-Godot-Windows-x64` id `17273032248` run `50400316560`, zip 136,686,680 B, digest `sha256:c6c07375…`. The GitHub artifact API returns the same id, name, size 136,686,680 B and digest `c6c07375e675229506e8309828ad00c7290fc8cea1ab027514b1944cad8b5b3b`, not expired. CI run `50400316560` package step lists `StarlightHollow.exe` at 211,760,904 B (see §3.3).
- **Extracted set.** The record says "extracted 12 files 211871190 bytes". Its file list has 28 rows summing 227,972,816 B; the extra 16 rows are files the boot runs wrote (9 PNG stills in `data/logs/`, 6 `narration-*.log`, 2 saves in `data/saves/normal/`). The 12 artifact files sum to exactly 211,871,190 B, including `StarlightHollow.exe` 211,760,904 B, and the record shows every `SHA256SUMS` row `OK`.
- **Headless boot** (`boot-h.out.log`, 162 lines): Godot 4.7.2 `ed1daf0bf`, `BUILD170_EXPORT engine=4.7.2-stable (official) version=godot-alpha.11.74 renderer=forward_plus adapter= window=(0, 0) data=…/424-work/artifact/data`; 37 `PASS` lines, 0 `FAIL`, `BUILD170_EXPORT ok=true checks=37 failures=0 stills=[]`; no `ERROR:` / `WARNING:` line. `godot/world/qa_170_build.gd:438` calls `quit(0 if failures == 0 else 4)`, so `ok=true failures=0` implies exit 0.
- **Window boot** (`boot-w.out.log`, 188 lines): `D3D12 12_0 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics`, `window=(1920, 1050)`, same 11.74 version and artifact data path; 38 `PASS` lines, 0 `FAIL`, `ok=true checks=38 failures=0`, 9 still paths under `artifact/data/logs/`; no `ERROR:` / `WARNING:` line. Exit 0 follows from the same `quit(0 if failures == 0 else 4)`.
- **Pack guard** (`pack-check.out.log`): `pack  godot\build\qa\424-work\artifact\StarlightHollow.exe`, `entries=2200 allowlist=2200 unexpected=0 missing=0 forbidden=0`, `PACK OK  entries=2200 allowlisted=2200 unexpected=0 missing=0 forbidden=0`.
- **Plain boot traces** (`headless.out.log`, `window.out.log`, `window-long.out.log`): Godot 4.7.2, then for the window runs the D3D12 AMD line and `START_WINDOW skipped=runner sized it window=1920x1050 project=(1280, 720)`, then the scene build lines to `STATIC263 lesson=meadow-color …`. These logs show the scene builds and contain no `ERROR`/`WARNING`.

### 4.2 What the logs do not prove

- **Exit codes.** No 424 file records an exit code or status for any run. For `boot-h`/`boot-w`, exit 0 follows from the harness code above; for the three plain boot traces there is no pass/fail or exit record at all.
- **Raw artifact bytes.** The artifact folder is deleted. The zip size and digest and the EXE size rest on `artifact-record.txt` (a written record, not a raw log), cross-checked against the GitHub artifact API and the CI package log; the `sha256sum -c` row outputs exist only as text in that record.
- **Command transcript.** There is no saved command line showing how the EXE was started for `boot-h`/`boot-w`. The `data=…/424-work/artifact/data` path and the still paths inside `artifact/data/logs/` place the runs on the extracted artifact; `pack-check.out.log` names the artifact EXE.
- **Repo record.** 424 has no entry in `HANDOFF.md`, `MISSION_STATE.md` or `docs/qa/`. The result lives only in gitignored logs. This audit records it, and the 426 HANDOFF/MISSION_STATE entries note it. This is a documentation gap, not a false claim: the 423 record's "the downloaded artifact was not boot-checked" and the 425 record's silence about 424 are true of those pieces.

No 424 claim was found false. The artifact was not downloaded again in 426 (the brief does not allow it; nothing in the claims needed the bytes).

## 5. Piece 425 — PASS

### 5.1 The probe diffs

Compared `57f30de^` against HEAD for each probe (`godot/build/qa/426-work/*.pre.gd` and `*.post.gd`):

- Each probe now starts `extends "res://tools/qa/qa_base.gd"`.
- Removed in each: `const GAME`, `var game`, `var errors`, `var checks`, `func _initialize()`, `func _frames()`, the local `func _check()`, the old summary `print` and `quit(...)`. The diff hunks for all three files contain only these scaffolding lines plus the new `base = game.save_base`, the `func _boot(_with_play_click := true)` rename of the old `_run` boot part, the split into `_scenario()`, and the final `_complete()`.
- No scenario line, text, threshold or seed changed: the complete pre/post diff (hunks at lines 1, 16/20/23/32/34/56/64, 179, 297, 300, 313, 389 for 406; 1, 23/27/30/41/43/65/73, 188, 471, 474, 487, 530 for 408; and the matching set for 404) touches only those lines. `GAP_MAX_MS`, `TOL_MS`, `TRIGGER_AT_MS`, `STORY`, `WORDS_LINE`, `WHISK_CLIP` are unchanged.
- `_check(` call lines are byte-identical before and after in every file: 23/13/20 call lines (old count including the local `func _check` line 24/14/21, as the record says). Pass counts stay 19, 16 and 27.
- Boot is the same sequence as before: `start_ms`, `GAME.instantiate()`, `save_base = "user://qa-40X-%d" % Time.get_ticks_usec()`, `root.add_child(game)`, `_frames(6)`, the `Speech40XWatch` node, `game._enter()`, `_frames(4)`, `game._protect_handoff(600.0)`. New `base = game.save_base` only lets `qa_base` delete the probe's save files at the end (verified: the user data folder holds 62 old `qa-404/406/408-*.json` files from earlier pieces, and neither the audit standalone runs nor the 79-entry suite added any).
- `_complete()` is the last line of each `_scenario()`: 404 line 498 (after the last `await _reset()`), 406 line 373 (after the last `_leafwhisk_case()`, which ends with `await _reset()` at line 273), 408 line 514 (after the last `_leafwhisk_case()`, `_reset()` at line 447). There is exactly one `_complete()` per file, no `_allow_early_exit()`, and no `return` inside `_scenario()` in any of the three files.
- Timing/state: `_boot` and `_scenario` run in the same order as before. The base `_initialize()` adds the `ScriptErrorLogger` and one `DirAccess.make_dir_recursive_absolute(out_dir)` before the deferred `_run`; `started_msec` now starts there, so the printed seconds include a few milliseconds more. After the scenario, `qa_base._run()` now runs `_shutdown()` (stop voice/sound, free the game) and `_cleanup_saves()`; the old probes printed and quit at once. That is after all checks. On a failed `_check`, `qa_base` calls `push_error("FAIL: …")` (stderr, counted as one failure) instead of printing `FAIL:` to stdout; the runners still fail the entry on a non-zero exit code and a failure count above zero (`qa.ps1` lines 155–184, `run_suite.sh`). The logs show the new entries and `guard_fixture` still fail loud.
- `run_suite.sh` lines 90–92 add `story_protection`, `story_gaps`, `parked_clip_guard` just before `guard_fixture`; parsed entry count is 79.
- The workflow has no reference to the three probe names, `qa_404`, `qa_406`, `qa_408` or `run_suite.sh` (grep: 0 matches). Confirmed: the three probes do **not** run in GitHub CI. They run in local `qa.ps1` and in Linux `run_suite.sh`.

### 5.2 Audit runs

Standalone (each one process, `--headless --path godot --audio-driver Dummy --qa-no-focus-pause --script res://tools/qa/<probe>.gd`; logs in `godot/build/qa/426-work/standalone/`):

| Run | Exit | Checks | Time | Warnings |
| --- | --- | --- | --- | --- |
| `qa_404_story_protection.gd` | 0 | 19 PASS / 0 FAIL, `QA qa_404_story_protection: 19 check(s), 0 failure(s), 34 s` | 34 s internal, 38 s wall | none |
| `qa_406_story_gaps.gd` | 0 | 16 PASS / 0 FAIL, `QA qa_406_story_gaps: 16 check(s), 0 failure(s), 26 s` | 26 s internal, 29 s wall | none this run |
| `qa_408_parked_clip_guard.gd` | 0 | 27 PASS / 0 FAIL, `QA qa_408_parked_clip_guard: 27 check(s), 0 failure(s), 45 s` | 45 s internal, 48 s wall | `WARNING: 6 ObjectDB instances were leaked at exit` |
| `qa_360_fixture_unguarded.gd` | 1 | 4 checks / 2 failures | 3 s | `WARNING: 8 ObjectDB instances were leaked at exit` |
| scratch 404 with `_complete()` replaced by `pass` | 1 | 20 checks / 1 failure, 19 PASS | 34 s | none |

Guard lines: `SCRIPT ERROR: Cannot call method 'get_path' on a null value.`, `ERROR: FAIL: the probe reached its own end (no script error aborted it)`, `ERROR: FAIL: the probe printed no engine SCRIPT ERROR (1 seen; first: res://tools/qa/qa_360_fixture_unguarded.gd:15 …)`. The scratch copy failed with `ERROR: FAIL: the probe reached its own end (no script error aborted it)`. These match the record; the ObjectDB warning is intermittent as the record says, and it is a warning only (exit 0 for the three probes).

Full suite on the clean committed tree:

```
powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/426
```

- Start HEAD = origin `8c61d13ef7424c4f52fff78ab652e8d074a71777`, tree clean, version `godot-alpha.11.74`, wall 1500 s.
- `godot/build/qa/426/suite-summary.txt`: `suite run 2026-12-18 23:48:03 UTC`, `commit=8c61d13ef7424c4f52fff78ab652e8d074a71777`, `tree=clean`, `entries=79`, `pass-lines=3523`, `fail-lines=0`, `exit=0`, `verdict=SUITE PASSED`; runner exit 0. 79 logs, `^PASS` sum 3,523, 0 `^FAIL` lines in any log. First log `slice.log` written at 15:23:54 PST (23:23:54 UTC).
- Console: `ok   story_protection (0 failures)`, `ok   story_gaps (0 failures)`, `ok   parked_clip_guard (0 failures)`, `ok   guard_fixture (expected loud crash: exit=1 failures=2)`, `SUITE PASSED`.
- Suite logs for the new entries: 19/16/27 PASS, 0 FAIL, `QA qa_404_story_protection: 19 check(s), 0 failure(s), 34 s`, `QA qa_406_story_gaps: 16 check(s), 0 failure(s), 25 s`, `QA qa_408_parked_clip_guard: 27 check(s), 0 failure(s), 45 s`; ObjectDB warnings 8 / 6 / 0. Same numbers as `build/qa/425`.

The 425 suite log was also re-read: `godot/build/qa/425` has 79 logs + `suite-summary.txt` (23:04:42 UTC, `commit=57f30de…`, `tree=clean`, 79 entries, 3,523 pass-lines, 0 fail-lines, exit 0), `^PASS` sum 3,523, 0 `^FAIL`, new logs 19/16/27 with 34/25/45 s and warnings 8/6/0, `slice.log` written 22:40:20 UTC. Console text of 425 was not kept on disk; the 426 console shows the same lines.

### 5.3 GitHub run `50407293820`

Verified read-only with `gh` (metadata, artifact API, log `godot/build/qa/426-work/gh-50407293820.log`, 14,729 lines):

- `push`, head `57f30dedd6336ab5a5ed717fae993acc1f2945e2`, attempt 1, created 23:05:39Z, completed 23:12:47Z, conclusion `success`; `Read Godot version` success; `windows-preview` success 23:06:11–23:12:47Z; `android-preview` and `adventure-alpha-release` skipped.
- Steps: `Import, smoke test and export` 23:06:41–23:12:00Z with `QA qa_complete_campaign: 110 check(s), 0 failure(s), 36 s` (line 11279); guard 23:12:00–23:12:08Z with `entries=2200 allowlist=2200 unexpected=0 missing=0 forbidden=0` and `PACK OK  entries=2200 allowlisted=2200 unexpected=0 missing=0 forbidden=0` (lines 14509–14510); package 23:12:08Z; cinematic 23:12:08–23:12:37Z; upload 23:12:37–23:12:44Z. Artifact API: id `17276610243`, 136,686,623 B, digest `sha256:59aeb0dec9b1893596773f209171a723d81937f32973082723e5b0a1ff21f7ec`.
- 0 `ERROR: FAIL`, 0 `SCRIPT ERROR`, 0 `##[error]` lines. The probe names appear only in the commit-message rows of the `Read Godot version` job (lines 265–268); they do not appear in any run step, as the record says.
- `gh run list` shows the last run is `50407293820` on `57f30de`: the docs commits `a553df2` and `8c61d13` touched no `godot/**` path and triggered no run.

Every 425 record statement checked holds.

## 6. Records check summary

| Claim | Found |
| --- | --- |
| 423 diff is only `qa_playthrough_a.gd`, +2/−1, check at 2 tabs line 197, expression and spring wait untouched | Matches |
| 423 local 110/0 with three `Rescued and carried` lines 136/144/153 | Audit rerun matches; the record's own logs are gone; the 62 s / 59 s times differ from the audit's 85 s / 79 s (load) |
| 423 local four parallel and six negative scratch runs | Not on disk; not re-checked; not contradicted |
| 423 hashes unchanged (workflow, `VERSION`, `project.godot`) | Matches at HEAD |
| 423 CI run `50400316560` details | All match the run log and API |
| 423 "artifact not downloaded/boot-checked; release path not run since 419" | True for 423; 424 then boot-checked the push artifact; release path still not run |
| 424 artifact id/size/digest, 12 files, EXE 211,760,904 B, SHA256SUMS OK | Matches the record, the 424 file list and the GitHub API / CI package log |
| 424 headless 37/0 and D3D12 38/0, version `godot-alpha.11.74` | Matches `boot-h.out.log` and `boot-w.out.log`; exit 0 follows from `qa_170_build.gd:438` |
| 424 `check_pack` entries/allowlist 2200, 0 unexpected/missing/forbidden | Matches `pack-check.out.log` |
| 424 exit codes and raw artifact output | Not recorded; artifact folder deleted |
| 425 probes extend `qa_base`, `_boot`/`_scenario`, `_complete()` at true end, no early exit | Matches code and diffs |
| 425 all 19/16/27 checks kept, same text/thresholds/seeds, call counts 23/13/20 | Matches diff and `_check` lines |
| 425 `run_suite.sh` 3 entries before `guard_fixture`, 79 entries | Matches |
| 425 standalone 34/25/45 s, warnings 8/6/0 in suite | Audit rerun: 34/26/45 s; warnings 8/6/0 in suite, 0/0/6 standalone (intermittent as stated) |
| 425 guard scratch 404 without `_complete()` exit 1, 20 checks/1 failure | Audit scratch matches |
| 425 suite `build/qa/425` summary 23:04:42 UTC, 79 entries, 3,523/0/exit 0, tree clean | Matches the log and the record; audit suite `build/qa/426` gives the same 79 / 3,523 / 0 / exit 0 on `8c61d13` |
| 425 CI run `50407293820` details, 110/0, PACK OK 2200, artifact `17276610243` | Matches the log and API |
| 425 workflow does not run the three probes | Matches (0 references) |
| HANDOFF.md and MISSION_STATE.md 423/425 entries | Match the records and the evidence above |
| **Corrections to 423/425 records** | **None needed** |

## 7. Limits

- Release path: not run since 419. Release publish and store work wait until January under the standing rule; this audit did not dispatch any workflow, push `[release]` or publish anything.
- Artifact `17273032248`: not downloaded again; still on GitHub and not expired; the local extracted copy was deleted after 424.
- 424 exit codes were not captured in any log; the boot-check exit 0 is derived from `qa_170_build.gd:438`.
- 424 has no committed record; its evidence is gitignored logs only.
- 423 local run logs and negative scratch (`godot/build/qa/423-work/`) are gone; the audit reran the exact CI command once and did not rerun the four-parallel or six-negative sets.
- 425 own standalone logs and guard scratch were removed as the record says; the audit reproduced them (one standalone run each, one guard fixture, one scratch copy, one 79-entry suite).
- The ObjectDB leak warnings in the three probes and `guard_fixture` are intermittent and not diagnosed; they do not fail any run. They appeared in the suite logs as 8 (404), 6 (406) and 0 (408), the same as in 425; the added `qa_base._shutdown()` may be related, but this was not measured.
- The GitHub workflow does not run the three speech-guard probes or `run_suite.sh`; they run only in local `qa.ps1` and Linux `run_suite.sh`.
- No Linux local suite was run; the Windows `qa.ps1` suite is the measured one. Headless runs use Dummy audio. No human, child, controller or hardware playtest was done.
- Samples are small: one audit rerun of the 423 campaign command, one standalone run per probe, one suite.

## 8. Next item before the January freeze

Release publish and store work stay until January. The three pieces are green and no defect was found, so the highest-value remaining items are:

1. Add release notes for the next published tag: `godot/releases/` has no `godot-alpha.11.74.md` (last file is `godot-alpha.11.3.md`), and the workflow takes release notes from `godot/releases/<tag>.md`. Prepare it before the release is dispatched in January; do not publish now.
2. If the three speech-guard probes should guard GitHub pushes, make a separate authorized workflow change to run them (or `run_suite.sh`) in CI; today they guard only local and Linux suite runs.
3. Human/child playtest of the sealed 11.74 build remains open (it was not done in 423–425 or in this audit).
