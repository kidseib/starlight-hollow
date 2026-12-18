# 416 — run the pack guard in the Godot playtest workflow

Piece 416, medium job. Branch `godot-development`; start HEAD = origin
`f55d2cff406f59249521f04d12c208fb82fdce74`, tree clean; version stays
**`godot-alpha.11.74`**. No build cut, no VERSION or `project.godot` change, no
game, art, runtime, test, preset, allowlist, `check_pack.ps1`, `build.ps1`,
Assert-Gate, seal or zip change.

Result: `.github/workflows/godot-playtest.yml` now runs
`godot/tools/qa/windows/check_pack.ps1` on the exported
`godot/build/windows/StarlightHollow.exe` right after the export step and
before the package step, the upload-artifact step and the release job. A bad
pack fails the `windows-preview` job with a non-zero exit, so nothing is
uploaded or published. At the time this record was written the workflow had not
been run on GitHub. A push-triggered run started 5 s later on this record
commit (`c831d7b`) and failed in the existing export/smoke step before the
new guard step, so the guard itself has still not executed on GitHub; §4 and
the 418 audit give the measured run facts.

## 1. What the workflow did before this change

Read from `.github/workflows/godot-playtest.yml` at `f55d2cf` (427 lines):

- **Triggers:** `push` to `godot-development` when a changed path is
  `godot/**` or `.github/workflows/godot-playtest.yml`; manual
  `workflow_dispatch` with inputs `publish` (boolean, default `false`) and
  `android` (boolean, default `false`).
- **Runner and engine:** all four jobs run on `ubuntu-latest`; workflow env
  `GODOT_VERSION: '4.7.2'`; the Windows job downloads the Godot 4.7.2 Linux
  engine (`Godot_v4.7.2-stable_linux.x86_64`) and fetches the Windows release
  export template by byte range from the official `.tpz`.
- **Jobs:** `prepare` (validates `godot/VERSION` against
  `^godot-alpha\.[0-9]+(\.[0-9]+)?$`, decides whether to publish, refuses an
  existing tag), `windows-preview`, `android-preview` (only on manual dispatch
  with `android=true`), and `adventure-alpha-release` (`needs: [prepare,
  windows-preview]`, `if: needs.prepare.outputs.publish == 'true'`,
  `permissions: contents: write`).
- **Export command (`windows-preview`, step "Import, smoke test and export",
  `shell: bash`):** runs `--headless --path godot --editor --import`, 32
  headless smoke/probe scripts (31 under `res://tests/` and one tool script
  `res://tools/qa/qa_complete_campaign.gd`), then
  `mkdir -p godot/build/windows` and
  `"$engine" --headless --path godot --export-release 'Windows Desktop' build/windows/StarlightHollow.exe`,
  followed by `file godot/build/windows/StarlightHollow.exe | grep 'PE32+ executable'`.
  No `build.ps1` and no `check_pack.ps1` call.
- **Where the EXE lives:** `godot/build/windows/StarlightHollow.exe` on the
  runner, relative to the repository root (the `file` check and the package
  step `out="godot/build/windows"` both use that path).
- **After export:** step "Package credits, licences and SHA256SUMS beside the
  EXE" writes `BUILD.txt`, copies `ASSET_CREDITS.md`, `RUNTIME_CREDITS.md`,
  `licenses/*`, builds `SHA256SUMS` and runs `sha256sum -c`; then step
  "Cinematic skip and completion" runs the `cinematic_smoke.gd` check under
  `xvfb`; then `actions/upload-artifact@v4` uploads the folder
  `godot/build/windows/` as artifact `Starlight-Hollow-Godot-Windows-x64`
  (retention 30 days).
- **Publish path:** `adventure-alpha-release` downloads that artifact, packages
  `Starlight-Hollow-<tag>-Windows-x64.zip`, captures screenshots, runs
  `gh release create --prerelease`, and re-downloads/verifies the release.
- **Android job:** exports `godot/build/android/StarlightHollow.apk` with
  `--export-debug Android` and uploads it as artifact
  `Starlight-Hollow-Godot-Android-arm64`. Untouched by this change.

## 2. Change

Only `.github/workflows/godot-playtest.yml` (+8 lines, 435 lines, sha256
`4130de7a74feb0bacf1d0b98b1574854b3f777a092c0206c027149cd6d64bded`) changed.

New step inserted in `windows-preview` directly after "Import, smoke test and
export" and before "Package credits, licences and SHA256SUMS beside the EXE":

```yaml
      - name: Guard the exported pack against stray and QA files
        shell: pwsh
        run: |
          & ./godot/tools/qa/windows/check_pack.ps1 -Exe godot/build/windows/StarlightHollow.exe
          if ($LASTEXITCODE -ne 0) {
            Write-Error "check_pack.ps1 refused the exported pack (exit $LASTEXITCODE); nothing is uploaded."
            exit 1
          }
```

- `shell: pwsh` because the job runs on `ubuntu-latest`: that runner has
  PowerShell 7 as `pwsh`, not Windows PowerShell (`powershell.exe`). The other
  `run` steps keep `shell: bash` (the checkout and artifact steps are
  actions, not shell steps).
- Parameters match `check_pack.ps1`: `-Exe <path>` (mandatory); `-AllowList`
  defaults to `pack_allowlist.txt` beside the script (`$PSScriptRoot`). The
  script prints `PACK OK  entries=...` and exits 0 on a match; on a mismatch it
  prints one or more `REFUSED: ...` lines and exits 2.
- Exit codes: on refusal the script's `exit 2` sets `$LASTEXITCODE = 2`; the
  step prints the `Write-Error` line and exits 1, which fails the step. On a
  clean pack the script exits 0 and the step ends 0.
- Why this blocks publishing: the guard step is before the package step, the
  `upload-artifact` step and the `adventure-alpha-release` job. A failed
  `windows-preview` skips its remaining steps and the release job
  (`needs: [prepare, windows-preview]`), so no artifact or release is made.
- Unchanged: `check_pack.ps1` (sha256
  `b387b5eea4e7193db06e809d571ba3c7d27c9bcc0a67a072b422a70a96a76f2c`),
  `pack_allowlist.txt` (sha256
  `7595d5f0a6000f1e3daf929d25ca089ab0811707aba10567efe49902e01418cc`),
  `build.ps1` (sha256
  `29d4c0e7323e962b02c76412fff4c3e87d30e046ff9f01a1542ac4b0fd59b68f`),
  `export_presets.cfg` (sha256
  `b2e67ac3591ff02d0a6e7b7feb54974cdb14d0bb037be83f2b8ae57a53eda63c`),
  Assert-Gate, game/runtime/test/art files, `godot/VERSION` and
  `godot/project.godot` (`godot-alpha.11.74`). The Android job and preset were
  not changed.

## 3. Checks run

- **YAML parse:** Bun 1.4.2 `Bun.YAML.parse` on
  `.github/workflows/godot-playtest.yml` exited 0 and printed the structure:
  name `Godot Windows playtest`; `on` keys `workflow_dispatch, push`;
  `workflow_dispatch` inputs `publish, android`; push branch
  `godot-development`, paths `godot/**`,
  `.github/workflows/godot-playtest.yml`; jobs `prepare, windows-preview,
  android-preview, adventure-alpha-release`. Step order in `windows-preview`:
  checkout, download Godot/template, **Import, smoke test and export**, **Guard
  the exported pack against stray and QA files (`shell: pwsh`)**, Package
  credits/licences/SHA256SUMS, Cinematic skip and completion,
  `actions/upload-artifact@v4`. Order check script: guard after export and
  before package/upload = true; guard `-Exe` path =
  `godot/build/windows/StarlightHollow.exe`; release job `needs` =
  `["prepare","windows-preview"]`. Script and log:
  `godot/build/qa/416-work/check416.ts`, `yaml-check.log`.
- **Guard on the sealed 11.74 EXE (real command line):**
  `powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/check_pack.ps1 -Exe godot/build/windows-11.74-final/StarlightHollow.exe`
  printed
  `pack  godot/build/windows-11.74-final/StarlightHollow.exe` /
  `entries=2200 allowlist=2200 unexpected=0 missing=0 forbidden=0` /
  `PACK OK  entries=2200 allowlisted=2200 unexpected=0 missing=0 forbidden=0`
  and exited **0** (`guard-11.74.log`).
- **Step body test (Windows PowerShell 5.1):** the same `& ./godot/tools/qa/windows/check_pack.ps1 -Exe ...`
  plus `$LASTEXITCODE` block, run from the repository root with a relative
  script path and the sealed 11.74 EXE: `PACK OK`, exit **0**
  (`step-pos.ps1`, `step-pos.log`). With a missing EXE the guard printed
  `REFUSED: no EXE at ...` and exited 2; the block printed the `Write-Error`
  line `check_pack.ps1 refused the exported pack (exit 2); nothing is
  uploaded.` and exited **1** (`step-neg.ps1`, `step-neg.log`).
- **PowerShell 7 note:** `pwsh` is not installed on this Windows machine, so
  the exact `shell: pwsh` run was not executed here. A read of
  `check_pack.ps1` finds only APIs that exist on PowerShell 7 / .NET 5+:
  `[System.IO.File]::OpenRead`, `BitConverter`,
  `[System.Text.Encoding]::GetEncoding(28591)`, `Get-Content`, `HashSet`; it
  uses no Windows-only module, registry or path. ISO-8859-1 (code page 28591)
  is a native .NET Core / .NET 5+ encoding (Microsoft `Encoding` docs), so it
  does not need `CodePagesEncodingProvider` on Linux.
- **Seals, zips, stray copy (unchanged):**
  - EXE sha256: 11.68 `32cbd1ac…`, 11.69 `977b0e11…`, 11.70 `4a1d5696…`,
    11.71 `2a3d62ba…`, 11.72 `73374f8b…`, 11.73 `45586650…`, **11.74
    `d93a00a3abb1ee9aaa80751fcbf52b782d92853711a8323b0a9c8c128794c05e`**.
  - Ally zip sha256: 11.68 `7384c45e…`, 11.69 `8d266b08…`, 11.70 `c73e5de8…`,
    11.71 `df4fdfa8…`, 11.72 `12bd72e8…`, 11.73 `2c750eb0…`, **11.74
    `fe7db10cfe21dc74c2f3698b5cf7062af2f7d794c1c4d8d94dd859b14ae3a873`**.
    These match the values recorded in `docs/qa/415-audit.md`.
  - `410-work/stray-godot-tree` still 66 files; `godot/godot` absent;
    0 tracked seal/zip paths.
- **Not run:** no build, no export, no full suite or gate, no smoke test. The
  change touches only the CI workflow; no game, runtime, test, script,
  allowlist or preset file changed. `git diff` before commit = 1 file, 8
  insertions.

## 4. What is not proven

- **The guard step has not executed on GitHub.** A push-triggered run exists:
  run `50375289208` on the 416 record commit `c831d7b` (event `push`,
  `godot-development`, 2026-12-18 19:48:45–19:54:34 UTC, 5m49s, conclusion
  `failure`). It failed in the existing step "Import, smoke test and export"
  (`QA qa_complete_campaign: 13 check(s), 5 failure(s), 4 s`, process exit 1).
  The new guard step, the package step, the cinematic step and
  `actions/upload-artifact@v4` were all **skipped**, and the
  `adventure-alpha-release` job was skipped. The guard step was never reached;
  whether it passes on a Linux export is unverified. The YAML parse and local
  guard runs in §3 are the only checks of the guard itself.
- **`shell: pwsh` on `ubuntu-latest` was not executed.** It relies on the
  GitHub-hosted Ubuntu runner having PowerShell 7 (`pwsh`) on PATH, which
  GitHub documents (and the hosted Ubuntu images ship) but this piece did not
  observe, and the run above skipped the step before `pwsh` was invoked. The
  script's PowerShell 7 compatibility is from a code read and the Microsoft
  encoding docs, not a run under `pwsh`.
- **The Linux CI export has not been compared with `pack_allowlist.txt`.** The
  workflow exports with the Godot 4.7.2 **Linux** engine on `ubuntu-latest`;
  the 2,200-entry allowlist came from the clean Windows 11.73/11.74 pack. The
  preset exclusions apply to both, but whether the Linux-run export names are
  identical to the allowlist is unverified; the observed runs never reached
  the export command because the campaign probe failed before it. If any name
  differs, the guard will refuse and fail the job (loud, intended behaviour)
  until the cause is checked.
- **The workflow was already red before this piece.** GitHub has 60 runs of
  `godot-playtest.yml` from 2026-12-15 13:29 UTC to 2026-12-18 19:48 UTC, all
  with conclusion `failure`; the latest 20 push runs all failed. The two runs
  inspected (`50375289208` on `c831d7b` and `50366940944` on the 414 stamp
  `85e0091`) fail in the same step, "Import, smoke test and export", on
  `qa_complete_campaign` (`13 check(s), 5 failure(s)`). The export and smoke
  step must be green before the guard can be exercised on GitHub. (The 414
  record's "GitHub CI workflow was not run" is stale; see the 418 audit.)
- **No guard refusal was observed on GitHub, but a pre-guard failure was.** In
  run `50375289208` the step 4 failure skipped the guard, package and
  cinematic steps, skipped the artifact upload, and the
  `adventure-alpha-release` job was skipped (`conclusion: skipped`). That a
  guard refusal would do the same follows from the same step order and the
  release job's `needs: [prepare, windows-preview]` (GitHub applies
  `success()` to steps and jobs with no status function), now backed by one
  observed pre-guard failure.
- **Android APK is not guarded.** `check_pack.ps1` reads only a Windows EXE's
  embedded PCK; `android-preview` still exports and uploads an APK without a
  guard. This piece was scoped to the exported EXE and did not change Android.
- **Guard limits from 412/413 still hold:** entry names only (no content/MD5
  check), allowlist + hard-coded engine 4.7.2 header need maintenance, a
  hand-edited allowlist can whitelist a non-forbidden root-level file.

## 5. Files changed

- `.github/workflows/godot-playtest.yml` — added the guard step (+8 lines).
- `docs/qa/416-ci-pack-guard.md` — this record.
- `HANDOFF.md`, `MISSION_STATE.md` — 416 checkpoint entries.
- Ignored scratch/logs only: `godot/build/qa/416-work/` (`check416.ts`,
  `yaml-check.log`, `guard-11.74.log`, `step-pos.ps1`, `step-pos.log`,
  `step-neg.ps1`, `step-neg.log`, small PowerShell test files `t0.ps1`,
  `t2.ps1`, `c.ps1`, `c0.ps1`). No build output, no new EXE, no seal or zip
  touched.

## 6. Audit note

Audited by piece 418 (`docs/qa/418-audit.md`, verdict PASS WITH CORRECTIONS,
docs only, no runtime, test, probe, preset, script, allowlist, workflow, seal
or zip change). Re-measured: history, workflow diff and step order, export
path resolution, guard script and allowlist, local guard/step-body runs, and
all seals/zips. Corrections applied above: §1 script count 33 → 32; §2
"other steps" → "other run steps" (checkout/upload are actions); header and
§4 updated with the real GitHub run `50375289208` on `c831d7b` (failed at step
4 before the guard; guard/package/cinematic/upload skipped; release job
skipped) and the earlier red runs (60 of 60 failed back to 2026-12-15 13:29
UTC). Also noted: the 416 HANDOFF/MISSION_STATE entries and `check416.ts` log
number the guard "step 5" (helper printed `i + 2`); it is the 4th of 7 steps
of `windows-preview` (index 3). Still not proven: guard execution on GitHub
(`pwsh` + Linux export names), Android APK guard, workflow green.
