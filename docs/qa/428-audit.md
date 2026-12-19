# 428 — Full independent audit of piece 427 (CI speech-guard probes)

Date: 19 December 2026
Branch: `godot-development`
Start HEAD = origin: `6a67eddb9a9c1f982938daff8221b381f3b32ef4`, tree clean
Version: `godot-alpha.11.74`

Audit only. This piece changes docs only: this audit, a dated audit note in `docs/qa/427-ci-speech-probes.md`, `HANDOFF.md` and `MISSION_STATE.md`. No workflow, probe, test, runtime, content, guard script, allowlist, preset, script, seal or zip changed. Own logs and scratch are in gitignored `godot/build/qa/428-work/`.

## 1. Verdict

**PASS WITH CORRECTIONS (docs-only wording).** The new CI step is correct, in the claimed place, and proven green by GitHub run `50413842174`, which matches the record. No code, workflow, probe or game change is needed. Two small wording errors in the 427 record are corrected in an appended note there: the log line range of the new step, and the text of failure lines. No false statement was found in `HANDOFF.md` or `MISSION_STATE.md`.

## 2. History and hashes

Scope `aef0fc9..6a67edd` is 2 commits, 4 files (`git show --stat 2166829 6a67edd`, `git diff --name-status aef0fc9..HEAD`):

| Commit | Piece | Files | Lines |
| --- | --- | --- | --- |
| `21668290151aec04e67c4055c1722c05f35035dd` | 427 code | `.github/workflows/godot-playtest.yml` only | +31/−0 |
| `6a67eddb9a9c1f982938daff8221b381f3b32ef4` | 427 docs | `docs/qa/427-ci-speech-probes.md` (new, 117 lines), `HANDOFF.md` (+2), `MISSION_STATE.md` (+4/−1) | +122/−1 |

- Workflow: 435 → 466 lines; sha256 old `4130de7a74feb0bacf1d0b98b1574854b3f777a092c0206c027149cd6d64bded`, new `21799015cf982abf6112f33335a598600a05cdb14aeffc547956894350d242d4`. Both match the record and `godot/build/qa/427/hashes-after.txt`.
- `git diff --numstat aef0fc9..HEAD -- .github/workflows/godot-playtest.yml` is `31 0`; the diff is one hunk adding one step at line 192. No other job, step, flag, trigger, permission or env line changed.
- `git diff aef0fc9..HEAD -- godot/` is empty: probes, `run_suite.sh`, game code, guard scripts, `check_pack.ps1`, allowlist, `build.ps1`, presets, `VERSION` and `project.godot` are untouched. Hashes at HEAD match the 426/427 records: `qa_404_story_protection.gd` `a3e99985…`, `qa_406_story_gaps.gd` `348d17f9…`, `qa_408_parked_clip_guard.gd` `b6958481…`, `run_suite.sh` `5543d18a…`, `VERSION` `b9ff73b9…` (`godot-alpha.11.74`), `project.godot` `ce9baa9a…`, `check_pack.ps1` `b387b5ee…`, allowlist `7595d5f0…`, `build.ps1` `29d4c0e7…`, presets `b2e67ac3…`.
- `git ls-files '*.exe' '*.zip' '*.pck'` is 0; `git diff --check aef0fc9..HEAD` exits 0.
- The docs commit `6a67edd` triggered no workflow run (`gh run list -L 20 --commit 6a67edd` returns `[]`); the paths filter does not include docs.

## 3. Workflow review

Parsed independently with Bun 1.4.2 `Bun.YAML.parse`: 4 jobs (`prepare`, `windows-preview`, `android-preview`, `adventure-alpha-release`), unchanged triggers (`push` on `godot-development` for `godot/**` and the workflow file, plus `workflow_dispatch` with `publish` and `android` inputs).

- `windows-preview` has 8 steps; `Speech-guard probes` is index 6 (7th of 8), file lines 192–222, directly after `Cinematic skip and completion` (line 184) and before `actions/upload-artifact@v4` (line 223). The 7 existing steps keep their contents and order (the diff has no other hunk); `runs-on: ubuntu-latest`, `timeout-minutes: 20`, the release job (`needs: [prepare, windows-preview]`) and the Android job (`needs: prepare`) are not changed.
- Shell: `shell: bash`, `set -euo pipefail`, engine `Godot_v${GODOT_VERSION}-stable_linux.x86_64` (job env `GODOT_VERSION: '4.7.2'`; same binary that the Import and Cinematic steps use, put on `GITHUB_PATH` by the download step). Flags are `--headless --path godot --audio-driver Dummy --qa-no-focus-pause --script res://tools/qa/<probe>.gd`, the same command in each probe header (lines 24 / 18 / 25) and in the 426 standalone audit. The probes need no display, so no `xvfb-run`; the run confirms they work on the Linux runner.
- Each of the three probes runs in its own `::group::` with its own `start` time. The command is in an `if` condition, so a non-zero exit does not stop the script under `set -e`; the `else` branch captures `code=$?` (checked locally: `false` gives `1`, `(exit 42)` gives `42`), prints `SPEECH_GUARD <probe>: exit=<code> wall=<n>s`, counts `failed`, and the loop continues to the next probe. After the loop, `failed` > 0 prints `::error::N speech-guard probe(s) failed; nothing is uploaded.` and exits 1. So every probe is checked, not only the last.
- A missing or non-executable engine gives exit 127, and a killed probe gives its non-zero signal status; both go to the `else` branch and fail the step (checked in the local scratch below). With `set -u`, an unset `GODOT_VERSION` also exits 1; the job env always sets it, as for the existing steps.
- With the real Windows Godot 4.7.2 console build, a missing probe script (`res://tools/qa/qa_999_missing_probe.gd`) exits 1 with `ERROR: Failed loading resource` / `ERROR: Can't load script`, so a wrong probe name would fail the step and print no `QA` summary.
- Output: the probe's own `PASS: <text>` lines and `QA qa_<probe>: N check(s), M failure(s), T s` summary print inside the group (stdout/stderr are inherited). A failed check in `qa_base.gd` `_check` (line 552) prints `ERROR: FAIL: <text>` through `push_error`, not a plain `FAIL:` line; the green run has 0 such lines.
- The step is before `actions/upload-artifact@v4`, so a step failure blocks the upload; `adventure-alpha-release` needs `windows-preview`, so it would be skipped; `android-preview` needs only `prepare` and is not affected.
- `bash -n` on the script extracted from the parsed YAML (`godot/build/qa/428-work/step-from-yaml.sh`, 28 lines, 723 bytes) exits 0; it is identical to file lines 195–222 with the 10-space indent removed.

## 4. GitHub run `50413842174`

Checked read-only with `gh` (run JSON, artifact API, full job log `godot/build/qa/428-work/gh-50413842174.log`, 15,076 lines, sha256 `8fe348b6e188a92a14383cafef597216ce957c046d4c433cee8ade6d8b4b6fda`, byte-identical to the 427 copy `godot/build/qa/427/gh-50413842174.log`).

- Event `push`, head `21668290151aec04e67c4055c1722c05f35035dd`, branch `godot-development`, attempt 1, created 2026-12-18 23:53:33Z, completed 2026-12-19 00:01:37Z, conclusion `success`.
- Jobs: `Read Godot version` success 23:53:56–23:54:23Z; `windows-preview` success 23:54:30–00:01:37Z (7m 7s); `android-preview` skipped; `adventure-alpha-release` skipped.
- `windows-preview` steps (API): Import 23:54:57–23:59:14Z success; Guard 23:59:14–23:59:19Z success; Package 23:59:19Z success; Cinematic 23:59:19–23:59:45Z success; **Speech-guard probes 23:59:45–00:01:29Z success (104 s)**; upload-artifact 00:01:29–00:01:34Z success.
- Existing steps in the log: `QA qa_complete_campaign: 110 check(s), 0 failure(s), 25 s` at 23:58:47.217 (line 11294); `PACK OK  entries=2200 allowlisted=2200 unexpected=0 missing=0 forbidden=0` at 23:59:19.067 (line 14517); `PASS: Missing cinematic lines fall through to play` at 23:59:44.828 (line 14678). All match the record.

New step results (log lines 14681–15018, 338 lines; group markers at step-text lines 34, 132, 221):

| Probe | Exit | PASS / FAIL | Summary line | Wall line | Warning |
| --- | --- | --- | --- | --- | --- |
| `qa_404_story_protection.gd` | 0 | 19 / 0 | `QA qa_404_story_protection: 19 check(s), 0 failure(s), 32 s` (line 14807, 00:00:19.017) | `SPEECH_GUARD qa_404_story_protection: exit=0 wall=34s` (line 14810, 00:00:19.110) | `WARNING: 8 ObjectDB instances were leaked at exit` (00:00:19.074) |
| `qa_406_story_gaps.gd` | 0 | 16 / 0 | `QA qa_406_story_gaps: 16 check(s), 0 failure(s), 24 s` (line 14896, 00:00:44.057) | `SPEECH_GUARD qa_406_story_gaps: exit=0 wall=25s` (line 14899, 00:00:44.142) | `WARNING: 6 ObjectDB instances were leaked at exit` (00:00:44.109) |
| `qa_408_parked_clip_guard.gd` | 0 | 27 / 0 | `QA qa_408_parked_clip_guard: 27 check(s), 0 failure(s), 44 s` (line 15014, 00:01:29.201) | `SPEECH_GUARD qa_408_parked_clip_guard: exit=0 wall=45s` (line 15017, 00:01:29.291) | `WARNING: 6 ObjectDB instances were leaked at exit` (00:01:29.256) |

- PASS lines per group: 19 (404), 16 (406), 27 (408) = 62; 0 `FAIL` lines; 0 `ERROR:` and 0 `SCRIPT ERROR` lines in the step; 3 `WARNING:` lines (the ObjectDB exit warnings above, 8 / 6 / 6).
- Wall times sum to 104 s (34 + 25 + 45), equal to the 104 s step duration; internal times sum to 100 s (32 + 24 + 44).
- Whole log: 0 `ERROR: FAIL`, 0 `SCRIPT ERROR`, 0 `##[error]`; 12 `ERROR:` lines, all in existing steps (9 `resources still in use` in Import, 1 storage read-only directory in Import, 2 Vulkan fallback lines in Cinematic). The 3 `::error::` text matches are printed source or script lines (prepare step lines 235/246, new step line 27), not error annotations.
- Upload ran after the step: 12 files, `Artifact Starlight-Hollow-Godot-Windows-x64.zip successfully finalized. Artifact ID 17278843210` at 00:01:34.715 (line 15058); final line 15059 is `has been successfully uploaded! Final size is 136686724 bytes. Artifact ID is 17278843210`; URL at line 15060. Artifact API: id `17278843210`, name `Starlight-Hollow-Godot-Windows-x64`, 136,686,724 B, digest `sha256:103ad33e6a032a2e9c768b1c239a1e6fad9c41d0e2f54e673ad46f6b56c94fb6`, created 2026-12-19T00:01:34Z, `expired=false`, head `2166829…`. All match the record.

## 5. Failure-path checks (local scratch, not CI)

The exact step script extracted from the parsed YAML (`step-from-yaml.sh`) was run in Git Bash on this computer with a fake engine named `Godot_v4.7.2-stable_linux.x86_64` on `PATH` and `GODOT_VERSION=4.7.2` (`godot/build/qa/428-work/scratch/`):

| Case | What happened | Step exit |
| --- | --- | --- |
| All three return 0 | Three `SPEECH_GUARD … exit=0` lines, three groups | 0 |
| 406 exits 1 | 404 and 408 still ran; 406 printed `SPEECH_GUARD qa_406_story_gaps: exit=1`; `::error::1 speech-guard probe(s) failed; nothing is uploaded.` | 1 |
| 408 exits 139 | `SPEECH_GUARD qa_408_parked_clip_guard: exit=139`; `::error::1 …` | 1 |
| Engine not on `PATH` | All three `exit=127`; `::error::3 …` | 1 |
| `GODOT_VERSION` unset | `GODOT_VERSION: unbound variable` before any probe | 1 |

Also with the real Windows Godot 4.7.2 engine (`--headless --path godot --audio-driver Dummy --qa-no-focus-pause --script res://tools/qa/qa_999_missing_probe.gd`): exit 1, `ERROR: Failed loading resource` and `ERROR: Can't load script` (`428-work/missing-probe.log`). This shows a wrong probe name fails rather than passing silently.

**Recommendation on a red CI run:** not needed to accept 427. The green run proves the commands, flags and binary on the real Linux runner; the step script is short, and the local scratch shows non-zero probe exits, signal deaths and a missing engine all fail the step and print the GitHub error. A red run would need a temporary commit with a broken probe or a pushed test, which adds risk and churn before the freeze. If proof of a red run on GitHub is still wanted, do it as a separate authorized piece after January, not now.

## 6. Record honesty

| 427 claim | Result |
| --- | --- |
| One step added to `windows-preview`, after Cinematic, before upload; 7 existing steps and order kept; release/Android jobs and triggers unchanged | Matches the diff and YAML parse |
| Workflow 435 → 466 lines, old/new sha256 | Matches |
| Step lines 192–222; index 6 of 8 steps; bash `set -euo pipefail`; engine and flags; all three run if one fails; non-zero count prints `::error::` and exits 1; blocks upload; release job skipped | Matches the file, the run and the local scratch |
| `VERSION`, `project.godot`, `check_pack.ps1`, allowlist, `build.ps1`, presets; no probe/test/runtime change | Hashes match; `godot/` diff empty |
| No local 79-entry suite rerun in 427 | No suite logs in `godot/build/qa/427/`; `godot/` unchanged from `aef0fc9`, where 426 ran the suite on the same tree (`8c61d13`). Not contradicted; absence of a run cannot be proven |
| Run `50413842174`: push, head `2166829`, attempt 1, success, times, jobs skipped | Matches API |
| Existing-step times and measured lines (Import 110/0 25 s, PACK OK 2200, cinematic PASS, upload artifact) | Match the log at the stated lines |
| New step 104 s; 404 19/0 32 s / 34 s; 406 16/0 24 s / 25 s; 408 27/0 44 s / 45 s; ObjectDB 8/6/6; 62 PASS lines; 0 FAIL | Matches the log |
| New step 0 `ERROR:`/`SCRIPT ERROR`; whole log 0 `ERROR: FAIL`/`SCRIPT ERROR`/`##[error]`; 12 `ERROR:` lines in existing steps | Matches |
| Artifact `17278843210`, 136,686,724 B, digest `103ad33e…`, created 00:01:34Z, not expired | Matches API and log |
| Limits: failure path not seen on CI; only three probes, not the 79-entry suite; artifact not downloaded/booted; release path not run; one `ubuntu-latest` run; ObjectDB warnings intermittent | Accurate; the workflow has no other probe or suite reference |
| `TOL_MS 180`, `GAP_MAX_MS 700`; probes use `Time.get_ticks_msec()` | Matches (`qa_404:30/32`, `qa_406:24/27`, `qa_408:31/34`; `get_ticks_msec` in the probes) |
| **§2** "each probe's own `PASS:`/`FAIL:` lines" | **Wording correction:** pass lines are `PASS: <text>`; failed checks print `ERROR: FAIL: <text>` (qa_base.gd `_check`, `push_error`), and the probe summary `QA qa_...: N check(s), M failure(s), T s` reports the failures. The green run has none |
| **§4** "New step results (log section lines 14681–15059)" | **Range correction:** the new step's log lines are 14681–15018; lines 15019–15060 are the upload step (line 15059 is the artifact's "successfully uploaded" line, as the record's own table says) |

Two dated corrections are appended to `docs/qa/427-ci-speech-probes.md` as §7. `HANDOFF.md` and `MISSION_STATE.md` 427 entries match the record and the evidence; no false or unsupported statement was found. The same "PASS/FAIL" wording note applies to their short phrase "prints each `PASS`/`FAIL`"; the old entries are left as history, and the new 428 entries point to this audit.

## 7. Limits

- The failure path was not observed on GitHub. It rests on the step shell, the local scratch runs and the 425/426 local exit-1 probes.
- The workflow runs only `qa_404_story_protection`, `qa_406_story_gaps` and `qa_408_parked_clip_guard`, not `run_suite.sh` or the other 79-entry suite tests.
- Artifact `17278843210` was not downloaded or boot-checked; release path not run; no `[release]` push; no workflow dispatched; desktop 11.74 copy not touched; no playtest.
- One `ubuntu-latest` execution measured. Timing headroom on a slower or loaded runner is not tested.
- The 79-entry suite was not rerun in 428: `godot/` is unchanged from `aef0fc9`, and 426 ran the suite on the identical tree (`8c61d13`) with 79 entries / 3,523 PASS / 0 FAIL / exit 0.
- The ObjectDB leak warnings (8 / 6 / 6 in CI) are intermittent and not diagnosed; they do not fail the step.
- No Linux local run; the local scratch used Git Bash and a fake engine. No human, child, controller or hardware playtest.

## 8. Next item before the January freeze

Release publish and store work still wait until January (kidseib2's rule). Before the freeze:

1. Write `godot/releases/godot-alpha.11.74.md`. The release job's `Build release notes` step requires `godot/releases/${RELEASE_TAG}.md`; `godot/releases/` ends at `godot-alpha.11.3.md` and has no 11.74 file. Do not publish or dispatch.
2. Optionally download and boot-check artifact `17278843210` from this green run (not done in 427 or 428); it is still on GitHub and not expired.
3. Human/child playtest of the sealed 11.74 build remains open.
4. After January, if a red CI run for the probe failure path is wanted, do it as its own authorized piece; it is not needed to accept 427.
