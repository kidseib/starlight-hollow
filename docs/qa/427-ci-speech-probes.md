# 427 — Run the speech-guard probes in GitHub Actions

Date: 18–19 December 2026
Branch: `godot-development`
Start HEAD = origin: `aef0fc9d04fbf35eff07b20920dbfe1373fc2b82`, tree clean
Version: `godot-alpha.11.74`
Code commit: `21668290151aec04e67c4055c1722c05f35035dd` (1 file, +31/−0)
Files changed: `.github/workflows/godot-playtest.yml` only
Not changed: any probe, test, runtime or game script, content, guard script, `check_pack.ps1`, Assert-Gate, export presets, allowlist, `VERSION`, `project.godot`, Android or release job, seals or zips. No new build.

## 1. Defect and goal

After piece 425 the three speech-guard probes (`qa_404_story_protection.gd` 19 checks, `qa_406_story_gaps.gd` 16 checks, `qa_408_parked_clip_guard.gd` 27 checks) run in local `qa.ps1` and Linux `run_suite.sh`, but the GitHub workflow `.github/workflows/godot-playtest.yml` had no reference to them. A push that breaks these speech rules would still pass the workflow.

Goal: one workflow step in the `windows-preview` job that runs the three probes on the `ubuntu-latest` runner, after the existing checks, with loud failure and reasonable wall time. No probe or game code may change.

## 2. What changed

One step was added to the `windows-preview` job: `Speech-guard probes`, step 7 of 8 (0-based index 6), workflow lines 192–222. It sits after `Cinematic skip and completion` and before `actions/upload-artifact@v4`. The 7 existing steps keep their contents and order; the job keeps `runs-on: ubuntu-latest` and `timeout-minutes: 20`. The release job and Android job are not changed.

The workflow grew from 435 to 466 lines. sha256: old `4130de7a74feb0bacf1d0b98b1574854b3f777a092c0206c027149cd6d64bded`, new `21799015cf982abf6112f33335a598600a05cdb14aeffc547956894350d242d4`.

The added step:

```yaml
      - name: Speech-guard probes
        shell: bash
        run: |
          set -euo pipefail
          engine="Godot_v${GODOT_VERSION}-stable_linux.x86_64"
          probes=(
            qa_404_story_protection
            qa_406_story_gaps
            qa_408_parked_clip_guard
          )
          failed=0
          for probe in "${probes[@]}"; do
            echo "::group::Speech guard: ${probe}"
            start=$(date +%s)
            if "$engine" --headless --path godot --audio-driver Dummy --qa-no-focus-pause \
              --script "res://tools/qa/${probe}.gd"; then
              code=0
            else
              code=$?
            fi
            wall=$(( $(date +%s) - start ))
            echo "SPEECH_GUARD ${probe}: exit=${code} wall=${wall}s"
            echo "::endgroup::"
            if [ "$code" -ne 0 ]; then
              failed=$((failed + 1))
            fi
          done
          if [ "$failed" -ne 0 ]; then
            echo "::error::${failed} speech-guard probe(s) failed; nothing is uploaded."
            exit 1
          fi
```

- Engine: the same `Godot_v4.7.2-stable_linux.x86_64` on `GITHUB_PATH` that the existing workflow steps use.
- Flags: `--headless --path godot --audio-driver Dummy --qa-no-focus-pause --script res://tools/qa/<probe>.gd`, the command documented in each probe header and used in the 426 standalone audit. No `xvfb-run` is needed because the probes run headless with Dummy audio. The step does not add `--fixed-fps 60`: the probes measure speech timing with `Time.get_ticks_msec()` and audio clip lengths, and the documented probe command has no fixed-fps flag.
- Failure handling: each probe's non-zero exit is captured as `code`, printed in `SPEECH_GUARD <probe>: exit=<code> wall=<n>s`, and counted in `failed`. All three probes run even if an earlier one fails. At the end a non-zero `failed` prints a GitHub error and exits 1. Because the step is before `actions/upload-artifact@v4`, a probe failure blocks the artifact upload; the `adventure-alpha-release` job has `needs: [prepare, windows-preview]`, so it would be skipped. The Android job only needs `prepare` and is untouched.
- Log lines: each probe's own `PASS:`/`FAIL:` lines and `QA qa_...: N check(s), M failure(s), T s` summary print inside a named log group, followed by the `SPEECH_GUARD` wall-time line.

## 3. Checks before push

- Bun YAML parse of the workflow succeeded: 8 steps in `windows-preview`; `Speech-guard probes` is index 6, after `Cinematic skip and completion` (index 5) and before `actions/upload-artifact@v4` (index 7).
- The extracted step script passed `bash -n`.
- `git diff --check` passed. `git diff --name-status aef0fc9 2166829` is `M .github/workflows/godot-playtest.yml` only; `git diff --numstat` is `31 0`.
- Protected hashes after the edit: `VERSION` `b9ff73b91244c85e4ca4e2c497de6ad9aed77d2dafc9c59156db6f2ea8063a9d` (`godot-alpha.11.74`), `project.godot` `ce9baa9a0cec7facfc2c6231cb2aa631c84ccd48199beef354734f08183844ab`, `check_pack.ps1` `b387b5eea4e7193db06e809d571ba3c7d27c9bcc0a67a072b422a70a96a76f2c`, allowlist `7595d5f0a6000f1e3daf929d25ca089ab0811707aba10567efe49902e01418cc`, `build.ps1` `29d4c0e7323e962b02c76412fff4c3e87d30e046ff9f01a1542ac4b0fd59b68f`, `export_presets.cfg` `b2e67ac3591ff02d0a6e7b7feb54974cdb14d0bb037be83f2b8ae57a53eda63c`.
- No local 79-entry suite was rerun in 427; the tree under `godot/` is unchanged from `aef0fc9`.

## 4. GitHub push run `50413842174`

Verified read-only with `gh` (run metadata, artifact API, full job log `godot/build/qa/427/gh-50413842174.log`, 15,076 lines):

- `push`, head `21668290151aec04e67c4055c1722c05f35035dd`, attempt 1, created 2026-12-18 23:53:33 UTC, completed 2026-12-19 00:01:37 UTC, conclusion `success`.
- `Read Godot version` success 23:53:56–23:54:23 UTC. `windows-preview` success 23:54:30–00:01:37 UTC (7m 7s). `android-preview` and `adventure-alpha-release` skipped.

Existing steps in the same run, all success:

| Step | Times (UTC) | Measured line |
| --- | --- | --- |
| Import, smoke test and export | 23:54:57–23:59:14 | `QA qa_complete_campaign: 110 check(s), 0 failure(s), 25 s` at 23:58:47.217 (line 11294) |
| Guard the exported pack against stray and QA files | 23:59:14–23:59:19 | `PACK OK  entries=2200 allowlisted=2200 unexpected=0 missing=0 forbidden=0` at 23:59:19.067 (line 14517) |
| Package credits, licences and SHA256SUMS beside the EXE | 23:59:19 | step success |
| Cinematic skip and completion | 23:59:19–23:59:45 | `PASS: Missing cinematic lines fall through to play` at 23:59:44.828 (line 14678) |
| **Speech-guard probes** | **23:59:45–00:01:29** | **step success, 104 s** |
| Run actions/upload-artifact@v4 | 00:01:29–00:01:34 | artifact final line 15059 |

New step results (log section lines 14681–15059):

| Probe | Exit | PASS / FAIL | Probe summary line | Runner wall | Warning line |
| --- | --- | --- | --- | --- | --- |
| `qa_404_story_protection.gd` | 0 | 19 / 0 | `QA qa_404_story_protection: 19 check(s), 0 failure(s), 32 s` (line 14807, 00:00:19.017) | 34 s: `SPEECH_GUARD qa_404_story_protection: exit=0 wall=34s` (line 14810, 00:00:19.110) | `WARNING: 8 ObjectDB instances were leaked at exit` (00:00:19.074) |
| `qa_406_story_gaps.gd` | 0 | 16 / 0 | `QA qa_406_story_gaps: 16 check(s), 0 failure(s), 24 s` (line 14896, 00:00:44.057) | 25 s: `SPEECH_GUARD qa_406_story_gaps: exit=0 wall=25s` (line 14899, 00:00:44.142) | `WARNING: 6 ObjectDB instances were leaked at exit` (00:00:44.109) |
| `qa_408_parked_clip_guard.gd` | 0 | 27 / 0 | `QA qa_408_parked_clip_guard: 27 check(s), 0 failure(s), 44 s` (line 15014, 00:01:29.201) | 45 s: `SPEECH_GUARD qa_408_parked_clip_guard: exit=0 wall=45s` (line 15017, 00:01:29.291) | `WARNING: 6 ObjectDB instances were leaked at exit` (00:01:29.256) |

- The 62 checks are all present as 19 + 16 + 27 PASS lines, with 0 FAIL lines; the `QA` summary lines also report 0 failures for each probe.
- Probe wall times sum to 104 s (34 + 25 + 45), matching the GitHub step duration of 104 s (23:59:45–00:01:29 UTC). Probe internal times sum to 100 s (32 + 24 + 44).
- The new step has 0 `ERROR:` and 0 `SCRIPT ERROR` lines. It has 3 `WARNING:` lines: the ObjectDB exit warnings above, 8 / 6 / 6 instances; all three probes still exited 0. Across the whole log there are 0 `ERROR: FAIL`, 0 `SCRIPT ERROR` and 0 `##[error]` lines. (The log has 12 `ERROR:` lines in existing steps: resource-in-use messages in Import, the storage read-only path test, and the known Vulkan fallback in Cinematic; they are not in the new step.)
- Upload ran after the probes and produced artifact `Starlight-Hollow-Godot-Windows-x64`: id `17278843210`, size 136,686,724 B, digest `sha256:103ad33e6a032a2e9c768b1c239a1e6fad9c41d0e2f54e673ad46f6b56c94fb6`, created 2026-12-19 00:01:34 UTC, not expired.
- Logs and check files are in gitignored `godot/build/qa/427/`: `gh-50413842174.log`, `gh-run.json`, `gh-artifacts.json`, `gh-watch.log`, `watch.rc`, `yaml-check.log`, `hashes-after.txt`.

## 5. What is not proven

- The failure path has not been observed on GitHub. This run exercised only exit 0 for all three probes. The step's non-zero check and final `exit 1` are present in the bash code and passed `bash -n`, and the probes were shown to exit 1 on failure locally in 425/426, but no CI run with a failing probe was done.
- No red CI run with a real or injected speech regression was observed. That a breaking push would fail the job follows from the probe exit-code behavior and the step code, not from a red run in this piece.
- The workflow runs only these three probes individually; it does not call `run_suite.sh` or run the other 79-entry suite tests. Those remain covered locally and by `run_suite.sh`, not by this step.
- The new artifact `17278843210` was not downloaded or boot-checked in this piece; the release path was not run or dispatched and no `[release]` push was made. `android-preview` and `adventure-alpha-release` were skipped on this ordinary push.
- Only one `ubuntu-latest` execution (attempt 1) was measured. Timing headroom on a slower or more loaded runner was not tested; the probes use wall-clock limits (`TOL_MS` 180, `GAP_MAX_MS` 700). The ObjectDB warnings 8 / 6 / 6 are intermittent, undiagnosed and did not fail the step.
- No local 79-entry suite was rerun in 427; the workflow file is the only changed file and `godot/` is unchanged.

## 6. Next item before the January freeze

1. Prepare `godot/releases/godot-alpha.11.74.md` before January: the workflow's release step requires `godot/releases/${RELEASE_TAG}.md`, and the last release note in `godot/releases/` is older than `godot-alpha.11.74` (as recorded in 426). Do not publish or dispatch the release now.
2. If wanted before January, download and boot-check artifact `17278843210` from this green run; release publish and the `adventure-alpha-release` path still wait until January.
3. Human/child playtest of the sealed 11.74 build remains open.

## 7. 428 audit note (19 December 2026)

Independent audit `docs/qa/428-audit.md` re-read the workflow, the GitHub run `50413842174` log and API data, and reran the step script locally with a fake engine and a missing probe script; the verdict is PASS WITH CORRECTIONS (docs-only wording, no code or workflow change). Two wording errors in this record are corrected here:

1. **§2, log lines of a failed check:** pass lines are `PASS: <text>`; a failed check prints `ERROR: FAIL: <text>` (qa_base.gd `_check` line 552, `push_error`), and the `QA qa_<probe>: N check(s), M failure(s), T s` summary reports the failures. There is no plain `FAIL:` line. The green run has none of these, so its log is unchanged.
2. **§4, log line range:** the `Speech-guard probes` step's log lines are 14681–15018 (338 lines). Lines 15019–15060 belong to the upload step; line 15059 is the artifact's `has been successfully uploaded!` line, as the table in §4 already says. All other line references in §4 (11294, 14517, 14678, 14807, 14810, 14896, 14899, 15014, 15017) match the log.
