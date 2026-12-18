# 418 — full independent audit of piece 416 (CI pack guard)

**Verdict: PASS WITH CORRECTIONS.** The guard step itself is placed and wired
correctly in `.github/workflows/godot-playtest.yml`, points at the right EXE,
uses the right shell, and the pack guard script and allowlist work on the
sealed 11.74 EXE. Two claims in `docs/qa/416-ci-pack-guard.md` are wrong and
are corrected (a script count and the "workflow has not been run on GitHub"
status), plus one wording clarification. More importantly, the GitHub Actions
workflow **has** run: a push-triggered run on the 416 record commit
(`50375289208`, 19:48:45–19:54:34 UTC) failed in the existing "Import, smoke
test and export" step on `qa_complete_campaign`, so the new guard step was
**skipped** and has still never executed on GitHub. The same step failed in
the previous runs (60 of 60 recent runs failed), so the workflow was already
red before 416. A failed step is proven by a real run to skip the package,
cinematic, upload-artifact steps and the release job; a *guard refusal* itself
has not been observed. Docs only: no runtime, test, probe, preset, script,
allowlist, workflow, seal, zip or desktop/game state was changed.

Audit-only output is in the gitignored `godot/build/qa/418-audit/`
(`tools/yaml418.ts`, `tools/step418-positive.ps1`,
`tools/step418-negative.ps1`, `tools/step418-missing.ps1`,
`tools/step418-missing-stop.ps1`, `guard-*.log`, `step-*.log`,
`pathtest-result.txt`, `gh-run-50375289208-failed.log`,
`gh-run-50366940944-failed.log`).

## 1. Scope and history `f55d2cf..HEAD`

Start HEAD = `origin/godot-development` =
`c831d7b2bb4baf867074affef28b77821a5150d2`, tree clean, version
`godot-alpha.11.74`. `git log f55d2cf..HEAD` has exactly **2 commits**:

| commit | time (PST, UTC−8) | change |
| --- | --- | --- |
| `de43b2c35f9ffded0e004e2f26ba75fed4b8da30` | 18 Dec 11:48:40 (19:48:40 UTC) | `416: run check_pack.ps1 in the Godot playtest workflow` — `.github/workflows/godot-playtest.yml` 8+/0− only |
| `c831d7b2bb4baf867074affef28b77821a5150d2` | 18 Dec 11:48:40 (19:48:40 UTC) | `416: record the CI pack guard and what the unrun workflow leaves unproven` — docs only: `docs/qa/416-ci-pack-guard.md` 197+, `HANDOFF.md` 2+, `MISSION_STATE.md` 3+/1− |

`git diff --name-status f55d2cf..HEAD` lists exactly 4 paths:
`.github/workflows/godot-playtest.yml` (M, +8), `HANDOFF.md` (M, +2),
`MISSION_STATE.md` (M, +3/−1), `docs/qa/416-ci-pack-guard.md` (A, +197).
`git diff f55d2cf..HEAD -- godot/` is empty: no game, runtime, test, probe,
VERSION, `project.godot`, export preset, allowlist, `check_pack.ps1`,
`build.ps1` or Assert-Gate change. 0 tracked seal or zip paths.

Hashes on HEAD match 412/413/415: `check_pack.ps1`
`b387b5eea4e7193db06e809d571ba3c7d27c9bcc0a67a072b422a70a96a76f2c`,
`pack_allowlist.txt`
`7595d5f0a6000f1e3daf929d25ca089ab0811707aba10567efe49902e01418cc`,
`build.ps1`
`29d4c0e7323e962b02c76412fff4c3e87d30e046ff9f01a1542ac4b0fd59b68f`,
`export_presets.cfg`
`b2e67ac3591ff02d0a6e7b7feb54974cdb14d0bb037be83f2b8ae57a53eda63c`.
Workflow before: 427 lines, sha256
`ee295ef5d1390ef548fef1b28105830ca8300c7e0a55f4b1a9d540c5ad1a5934`;
after: 435 lines, sha256
`4130de7a74feb0bacf1d0b98b1574854b3f777a092c0206c027149cd6d64bded`
(matches the 416 record). `godot/VERSION` and `godot/project.godot` line 6
still read `godot-alpha.11.74`. Before 416, `check_pack` appeared 0 times in
the workflow.

## 2. Workflow read and diff

`git diff f55d2cf..HEAD -- .github/workflows/godot-playtest.yml` is exactly:

```diff
@@ -147,6 +147,14 @@ jobs:
           mkdir -p godot/build/windows
           "$engine" --headless --path godot --export-release 'Windows Desktop' build/windows/StarlightHollow.exe
           file godot/build/windows/StarlightHollow.exe | grep 'PE32+ executable'
+      - name: Guard the exported pack against stray and QA files
+        shell: pwsh
+        run: |
+          & ./godot/tools/qa/windows/check_pack.ps1 -Exe godot/build/windows/StarlightHollow.exe
+          if ($LASTEXITCODE -ne 0) {
+            Write-Error "check_pack.ps1 refused the exported pack (exit $LASTEXITCODE); nothing is uploaded."
+            exit 1
+          }
       - name: Package credits, licences and SHA256SUMS beside the EXE
         shell: bash
```

- **Placement / step order (own Bun 1.4.2 `Bun.YAML.parse`, exit 0,
  `tools/yaml418.ts`):** `windows-preview` has 7 steps (indices 0–6):
  0 checkout, 1 Download Godot and Windows export template, 2 Import, smoke
  test and export (`shell: bash`), **3 Guard the exported pack against stray
  and QA files (`shell: pwsh`)**, 4 Package credits, licences and SHA256SUMS
  beside the EXE, 5 Cinematic skip and completion, 6
  `actions/upload-artifact@v4`. The guard is the 4th of 7 steps, directly
  after export and before package, cinematic and upload. The 416
  HANDOFF/MISSION_STATE entries and `check416.ts`'s printed log call it
  "step 5" because the helper printed `${i + 2}`; that numbering is off by
  one. (The 416 record itself does not number the steps.)
- **Export script count:** the "Import, smoke test and export" step runs
  `--headless --path godot --editor --import`, then **32** headless
  smoke/probe scripts (31 under `res://tests/` plus
  `res://tools/qa/qa_complete_campaign.gd`), then `mkdir -p
  godot/build/windows`, the export command, and the `file ... | grep 'PE32+
  executable'` check. The 416 record said 33; corrected to 32.
- **EXE path is the real path the CI export writes.** The export command
  passes the relative path `build/windows/StarlightHollow.exe` to
  `--export-release` together with `--path godot`; the `file` check, guard
  step (`-Exe godot/build/windows/StarlightHollow.exe`), package step
  (`out="godot/build/windows"`) and artifact upload (`path:
  godot/build/windows/`) all use `godot/build/windows/StarlightHollow.exe`
  under the repository root. Own test with the same Godot 4.7.2 console
  binary on a tiny scratch project in `418-audit/pathtest/` (deleted after;
  summary `pathtest-result.txt`): run from a parent directory with
  `--path godot --export-release "Windows Desktop" build/windows/StarlightHollow.exe`,
  (a) with only the project-relative `godot/build/windows` directory
  present, export exited 0 and wrote the EXE to
  `godot/build/windows/StarlightHollow.exe` (109,129,104 B, sha256
  `4b4dc697…`), not to the parent's `build/windows`; (b) with only the
  parent's `build/windows` present, export failed with `Prepare Template:
  The given export path doesn't exist.` So Godot resolves the relative
  export path against the `--path` project directory, which makes the guard,
  package, `file` check and upload paths all consistent.
- **`shell: pwsh` is right for `ubuntu-latest`.** GitHub-hosted Ubuntu images
  ship PowerShell 7 as `pwsh` (`powershell.exe` exists only on Windows);
  GitHub's workflow syntax documents `pwsh` as `pwsh -command ". '{0}'"` on
  all platforms, and `runner-images` publishes Ubuntu images with PowerShell
  installed. It was not executed here (`pwsh` is not installed on this
  machine) nor in the GitHub run below (the step was skipped before `pwsh`
  started), so this is docs + static review, not an observed run.
- **A non-zero guard exit fails the step and the job.** GitHub's `pwsh`
  shell wrapper prepends `$ErrorActionPreference = 'stop'` and appends
  `if ((Test-Path -LiteralPath variable:\LASTEXITCODE)) { exit $LASTEXITCODE }`
  (actions/runner shell ADR 0277). `check_pack.ps1` ends with `exit 0` or
  `exit 2`; PowerShell documents that a script called with `&` that uses
  `exit` sets the caller's `$LASTEXITCODE` to that value. On a refusal
  `$LASTEXITCODE` is 2, the `if` runs `Write-Error` (terminating under
  `$ErrorActionPreference = 'stop'`) and/or `exit 1`; either way the step
  exits non-zero and the job fails. Own Windows PowerShell 5.1 runs of the
  exact step body from the repo root: sealed 11.74 EXE → `PACK OK`, exit 0;
  missing EXE → `REFUSED: no EXE at ...`, `Write-Error` line, exit 1.
  (PowerShell 7 itself was not available to run.)
- **A missing guard script does not silently pass.** Own Windows PowerShell
  5.1 runs: missing script with default error preference printed the
  command-not-found error, then the step's `Write-Error` line
  (`$LASTEXITCODE` was null, `$null -ne 0` is true) and exited 1; with
  `$ErrorActionPreference = "stop"` (what GitHub's wrapper prepends) the
  command-not-found error terminated the step with exit 1. No silent pass.
- **A failed guard skips package, cinematic, upload and release.** The
  release job `adventure-alpha-release` has `needs: [prepare,
  windows-preview]` and `if: needs.prepare.outputs.publish == 'true'`. That
  `if` contains no status function, so GitHub applies its implicit
  `success()` check; steps with no `if` (package, cinematic,
  `upload-artifact`) also get `success()`. GitHub docs: if a needed job
  fails or is skipped, all jobs that need it are skipped unless a
  conditional makes them continue (`always()` etc.). This is now confirmed
  by a real run of this workflow: run `50375289208` failed at step 4 and
  the guard, package, cinematic and upload steps were skipped, and
  `adventure-alpha-release` concluded `skipped` (§4 below).

## 3. `check_pack.ps1` read for PowerShell 7 / Linux

- `-Exe` is the declared mandatory `[string]$Exe` parameter; `-AllowList` is
  optional and defaults to `Join-Path $PSScriptRoot "pack_allowlist.txt"`.
  The file exists beside the script with exact matching lowercase names
  (`check_pack.ps1`, `pack_allowlist.txt`), 2,200 lines, 2,200 unique,
  LF-only, trailing newline, and 0 lines matching the script's own forbidden
  path rule (`(^|/)godot/|(^|/)build/|(^|/)qa/|(^|/)screenshots?/|probe386|qa_4(0[0-9]|1[0-9])`).
- APIs and calls used: `Test-Path -LiteralPath`, `Resolve-Path -LiteralPath`,
  `[System.IO.File]::OpenRead`, `FileStream.Seek/Read`, `BitConverter`,
  `[System.Text.Encoding]::GetEncoding(28591)`, `Get-Content`, generic
  `HashSet[string]`/`List[string]`, `-match`, `Sort-Object`, `Select-Object`,
  `Write-Output`, `Join-Path`, `exit`. No registry, WMI, Win32 API, COM,
  Windows module, drive letter or backslash path literal. ISO-8859-1 (code
  page 28591) is one of the encodings .NET Core/.NET 5+ supports natively
  on all platforms, so `GetEncoding(28591)` works on Linux without
  `CodePagesEncodingProvider`. Relative forward-slash paths such as
  `godot/build/windows/StarlightHollow.exe` are normal on PowerShell 7 on
  Linux; `$PSScriptRoot` and `Join-Path` resolve the allowlist beside the
  script. The allowlist is read with `Get-Content` and `.Trim()`, so LF line
  endings are fine. The names are compared case-sensitively via
  `HashSet[string]` on both platforms.
- Own guard runs (Windows PowerShell 5.1): sealed 11.74 EXE → `entries=2200
  allowlist=2200 unexpected=0 missing=0 forbidden=0`, `PACK OK  entries=2200
  allowlisted=2200 unexpected=0 missing=0 forbidden=0`, exit 0; fresh zip
  extract EXE (`415-audit/fresh-zip/StarlightHollow.exe`) → same output,
  exit 0; missing EXE → `REFUSED: no EXE at ...`, exit 2; 300-byte
  all-zero fake EXE → `REFUSED: no embedded PCK footer (u64 size + GDPC)
  ...`, exit 2 (this refusal happens inside the `try` block, so the file is
  closed and the exit code is still 2).
- No line that should fail only on Linux/pwsh was found by reading. Limits:
  neither `pwsh` nor a Linux export was executed here; the PowerShell 7
  behaviour above comes from code reading plus Microsoft/actions-runner
  documentation, not a run under `pwsh`. The Linux-engine export entry
  names against the Windows allowlist remain unverified (§6).

## 4. GitHub Actions runs found (read-only `gh run list/view`)

The 416 record says the workflow has not been run on GitHub. That is no
longer true; GitHub has runs, all red.

- **Run `50375289208`** (the push of the 416 record commit
  `c831d7b2bb4baf867074affef28b77821a5150d2`, workflow "Godot Windows
  playtest", event `push`, branch `godot-development`, created
  2026-12-18T19:48:45Z, updated 19:54:34Z, 5m49s, conclusion **failure**,
  https://github.com/kidseib/starlight-hollow/actions/runs/50375289208):
  `prepare` succeeded; `windows-preview` failed at step 4 "Import, smoke
  test and export" (`QA qa_complete_campaign: 13 check(s), 5 failure(s),
  4 s`, `Process completed with exit code 1`); the new guard step, package
  step, cinematic step and `actions/upload-artifact@v4` were all **skipped**;
  `android-preview` was skipped; `adventure-alpha-release` was skipped
  (`conclusion: skipped`). Failed checks in that log: "Holding the Leafwhisk
  near the vines frees Mossy Puff", "Zapping Mossy Puff wakes the first
  sunbeam", "Three sunbeams complete the opening", "Walking into the grove
  arch travels to Letterleaf Grove", "the probe reached its own end (no
  script error aborted it)".
- **Run `50366940944`** (push of the 414 stamp `85e0091`, 19:02:20Z, 5m43s,
  conclusion failure): `prepare` succeeded; `windows-preview` failed at the
  same step 4 with `QA qa_complete_campaign: 13 check(s), 5 failure(s), 4 s`;
  steps 5–7 and the release job were skipped.
- **History:** the 60 most recent runs of `godot-playtest.yml` (2026-12-15
  13:29 UTC through 2026-12-18 19:48 UTC) all concluded `failure`; 0
  successes in that set. The latest 20 (all `push`, from the 11.69 cut to
  416) are all failures. So the workflow was already red before 416, and
  the 414 record's "GitHub CI workflow was not run" is stale too.
- **What this proves / does not prove:** it proves failure propagation for
  real (a failed step 4 skipped the guard step, package, cinematic, upload
  and release job). It does **not** prove the new guard step runs: the
  guard was skipped in every run found, and the export command was never
  reached either. `pwsh` was never invoked; Linux export entries were never
  produced; no guard refusal or guard pass on GitHub has been observed.
- Logs saved in `418-audit/gh-run-50375289208-failed.log` (1,437,359 B,
  10,119 lines) and `418-audit/gh-run-50366940944-failed.log` (1,436,432 B).

## 5. Seals, zips, stray copy and tree

Own hashes and checks on HEAD (no build artifact changed by 416):

- EXE sha256 prefixes: 11.68 `32cbd1ac`, 11.69 `977b0e11`, 11.70 `4a1d5696`,
  11.71 `2a3d62ba`, 11.72 `73374f8b`, 11.73 `45586650`, **11.74
  `d93a00a3abb1ee9aaa80751fcbf52b782d92853711a8323b0a9c8c128794c05e`**.
- Zip sha256 prefixes: 11.68 `7384c45e`, 11.69 `8d266b08`, 11.70 `c73e5de8`,
  11.71 `df4fdfa8`, 11.72 `12bd72e8`, 11.73
  `2c750eb0bc0ec8bebf3daa7f642f4742584a1c85a27c67b55fcc85cc36bcad9b`,
  **11.74 `fe7db10cfe21dc74c2f3698b5cf7062af2f7d794c1c4d8d94dd859b14ae3a873`**.
- Seal `SHA256SUMS` prefixes: 11.68 `fe2f6012`, 11.69 `0acecb97`, 11.70
  `bf21e77b`, 11.71 `786073a0`, 11.72 `1d4467c6`, 11.73 `5dfaee14`, 11.74
  `68e0fb4a`; `sha256sum -c SHA256SUMS` passed in all seven seal folders.
- `410-work/stray-godot-tree` still has 66 files; `godot/godot` is absent;
  0 tracked seal/zip paths; `git status --porcelain` is empty at start and
  after this audit.
- 416 record's seal/zip hashes all match.

## 6. Limits and fit to rely on

- **The workflow is currently red before the guard.** 60 of 60 recent runs
  failed; the latest two inspected fail at "Import, smoke test and export" on
  `qa_complete_campaign` (5 failures). The guard step has never executed on
  GitHub; the export command has never been reached there. A manual
  `workflow_dispatch` with `publish=false`, `android=false` would hit the
  same export-step failure first, so it cannot prove the guard until that
  failure is fixed.
- **Linux export entry names vs the Windows allowlist: unverified.** The CI
  export uses the Linux Godot 4.7.2 engine with the Windows preset; the
  allowlist is the 2,200-entry clean Windows 11.73/11.74 listing. If names
  differ, the guard fails the job loudly (intended fail-closed behaviour),
  not silently. Compare with `pack_allowlist.txt` once an export finally
  completes in CI.
- **Android APK is unguarded.** `android-preview` exports and uploads
  `StarlightHollow.apk` without a pack check; `check_pack.ps1` only reads a
  Windows EXE's embedded PCK. Unchanged by 416.
- **Would a guard failure on GitHub truly stop the release?** By the job
  graph and GitHub's rules, yes: the release job needs `windows-preview`
  without a status function in its `if`, and the artifact upload step has
  no `if`, so a failed guard step skips both. A real run already showed a
  step-4 failure skipping the guard step, package, cinematic, upload and the
  release job. What is unproven is the guard step running at all, not the
  propagation.
- **Fit to rely on / next step:** the guard wiring is sound and fail-closed,
  and locally the guard behaves correctly, but do **not** rely on it as a
  proven CI gate yet. First fix the red "Import, smoke test and export" step
  so the workflow reaches the guard; then run the workflow (push or dispatch
  with `publish=false`, `android=false`) and confirm the guard prints
  `PACK OK` with 2,200 entries on the Linux CI export. After that it can be
  relied on for CI releases; until then, the desktop build (11.74, already
  placed by piece 417) remains the playable artifact, and publishing through
  this workflow cannot succeed because `windows-preview` fails first.
- Carried limits unchanged: guard checks entry names only (no content/MD5),
  allowlist and hard-coded engine 4.7.2 header need maintenance, a
  hand-edited allowlist can whitelist a non-forbidden root-level file; no
  Android export test; no workflow publish run; no human/hardware playtest
  (and this audit did not touch the desktop or any running game).

## 7. Honesty of `docs/qa/416-ci-pack-guard.md`

Every other number and claim in the record was re-measured and matches:
start HEAD `f55d2cf`, two commits (`de43b2c` workflow +8 lines; `c831d7b`
docs only), workflow 427 → 435 lines and sha `4130de7a…`, guard snippet
byte-for-byte, triggers/jobs/env/runners as described, release job `needs:
[prepare, windows-preview]` and `if: needs.prepare.outputs.publish ==
'true'`, export/package/cinematic/upload order, artifact name/path/retention,
Android job untouched, `-Exe`/`-AllowList` parameters, guard local outputs
and exit codes, Bun 1.4.2 YAML parse, `pwsh` not installed here, script API
read and ISO-8859-1 support, seals/zips hashes and 11.68–11.74 values,
stray copy 66 files, `godot/godot` absent, 0 tracked seal/zip, 1 file / 8
insertions diff, 416-work file list.

**Corrections applied (docs only):**

1. §1: "33 headless smoke/probe scripts" → **32** (31 under `res://tests/`
   plus `res://tools/qa/qa_complete_campaign.gd`).
2. §2: "The other steps keep `shell: bash`" → "The other `run` steps keep
   `shell: bash` (the checkout and artifact steps are actions, not shell
   steps)".
3. Header and §4: "The workflow has not been run on GitHub", "no
   push-triggered run was observed", "The workflow was already unrun before
   this piece", and "No refusal was observed on GitHub ... not from a run"
   are now corrected with the measured GitHub runs: push run `50375289208`
   on `c831d7b` (2026-12-18 19:48:45–19:54:34 UTC) failed at "Import, smoke
   test and export" on `qa_complete_campaign` (13 checks, 5 failures);
   guard/package/cinematic/upload steps and the release job were skipped;
   60 of 60 recent runs (back to 2026-12-15 13:29 UTC) failed; the 414
   record's "GitHub CI workflow was not run" is stale.
4. Not in the 416 record but in 416's `HANDOFF.md`/`MISSION_STATE.md`
   entries and `check416.ts`/`yaml-check.log`: the guard is called "step 5";
   it is the **4th of 7 steps** of `windows-preview` (index 3) — the helper
   printed `${i + 2}`. Old checkpoint entries are left as written (history);
   this correction is recorded here and in the 418 checkpoint.

**False or overstated:** those items above (corrected). No false claim about
the guard placement, export path, shell choice, script behaviour or the
unchanged artifacts was found.

## 8. Proven / claimed only / false / open

**Proven:**

- History: only workflow (+8 lines, expected diff) and 3 docs changed;
  `godot/` untouched; `VERSION` 11.74; guard/allowlist/presets/build.ps1
  hashes unchanged; tree clean; 0 tracked seals/zips.
- Workflow structure: guard step is the 4th of 7 steps in
  `windows-preview`, after export and before package, cinematic and
  upload; `shell: pwsh`; `-Exe godot/build/windows/StarlightHollow.exe`;
  release job `needs: [prepare, windows-preview]` with a no-status-function
  `if`; Android job has no guard.
- Export path: Godot 4.7.2 resolves the relative `--export-release` path
  against the `--path godot` project directory; a test export wrote to the
  project-relative `build/windows/` (i.e. `godot/build/windows/` from the
  repo root), so the export, `file` check, guard, package and upload paths
  agree.
- Failure handling: `check_pack.ps1` exits 0/2; the step body returns exit
  0 on the sealed EXE and exit 1 with `Write-Error` on a missing EXE; a
  missing guard script exits 1 (with or without `$ErrorActionPreference =
  'stop'`); fake 300-byte file exits 2; GitHub `pwsh` wrapper sets
  `$ErrorActionPreference = 'stop'` and propagates `$LASTEXITCODE`;
  GitHub's `needs`/implicit-`success()` rules skip downstream steps and the
  release job; a real run (`50375289208`) observed step 4 failure skipping
  steps 5–8 and the release job.
- Guard on sealed 11.74 EXE and fresh zip extract: entries 2,200, allowlist
  2,200, 0 unexpected/missing/forbidden, `PACK OK`, exit 0; allowlist is
  2,200 unique LF lines with 0 forbidden hits.
- `check_pack.ps1` code read finds no Linux/pwsh-only blocker; .NET Core
  supports ISO-8859-1 (28591) natively; file names/case match; allowlist
  found via `$PSScriptRoot`.
- Seals/zips 11.68–11.74 unchanged and valid; stray copy 66 files;
  `godot/godot` absent.

**Claimed only / still unproven:**

- The guard step has never executed on GitHub: `pwsh` availability on
  `ubuntu-latest` is docs-backed, not observed; no guard pass or guard
  refusal has been observed there; Linux CI export entry names were never
  compared with the 2,200-entry Windows allowlist; the export command was
  never reached in GitHub runs.
- 416's "no build, no export, no full suite or gate, no smoke test" was its
  own statement; only its small scratch/log files exist in `416-work/`, and
  nothing in the committed tree contradicts it.
- Workflow never run for 11.74 publishing; Android APK unguarded; no
  human/hardware playtest.

**False (found and corrected in the 416 record):** "33 headless
smoke/probe scripts"; "other steps keep `shell: bash`"; "workflow has not
been run on GitHub / no push-triggered run was observed / already unrun
before this piece"; "that a refusal stops upload and release ... not from a
run" (now observed for a pre-guard failure). The 416 HANDOFF/MISSION_STATE
"step 5" numbering is also wrong (4th of 7 steps).

**Open (none fixed here):** workflow red at "Import, smoke test and
export" (`qa_complete_campaign` 13 checks / 5 failures on GitHub Actions in
60 of 60 recent runs); guard unexecuted on GitHub; Linux export names vs
allowlist; Android APK guard; guard names-only/allowlist maintenance;
publish path not run; desktop/child playtest not measured here.

## 9. Files changed by this audit

- `docs/qa/418-audit.md` (new) — this audit.
- `docs/qa/416-ci-pack-guard.md` — docs-only corrections (§1 count, §2
  shell wording, header/§4 GitHub-run status and 414 citation, §6 audit
  note).
- `HANDOFF.md`, `MISSION_STATE.md` — 418 audit checkpoint entries.
- Ignored output only: `godot/build/qa/418-audit/` (own `tools/yaml418.ts`
  and step-body test scripts, guard/step logs, `pathtest-result.txt` and
  the tiny leftover scratch project files, GitHub run logs). Temporary
  export test dirs and EXE were deleted. No runtime, test, probe, workflow,
  preset, allowlist, script, seal, zip, desktop or running game was touched.
