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
uploaded or published. The workflow has **not** been run on GitHub; §4 lists
exactly what is unproven.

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
  `shell: bash`):** runs `--headless --path godot --editor --import`, 33
  headless smoke/probe scripts, then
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
  steps keep `shell: bash`.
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

- **The workflow has not been run on GitHub.** GitHub Actions cannot run from
  this machine; no CI run, no `workflow_dispatch` run, no push-triggered run
  was observed. The YAML parse and local guard runs are the only checks.
- **`shell: pwsh` on `ubuntu-latest` was not executed here.** It relies on the
  GitHub-hosted Ubuntu runner having PowerShell 7 (`pwsh`) on PATH, which
  GitHub documents but this piece did not observe. The script's PowerShell 7
  compatibility is from a code read and the Microsoft encoding docs, not a
  run under `pwsh`.
- **The Linux CI export has not been compared with `pack_allowlist.txt`.** The
  workflow exports with the Godot 4.7.2 **Linux** engine on `ubuntu-latest`;
  the 2,200-entry allowlist came from the clean Windows 11.73/11.74 pack. The
  preset exclusions apply to both, but whether the Linux-run export names are
  identical to the allowlist is unverified. If any name differs, the guard
  will refuse and fail the job (loud, intended behaviour) until the cause is
  checked.
- **The workflow was already unrun before this piece:** `docs/qa/414-cut-11.74.md`
  §8 records "GitHub CI workflow was not run". A first real run may also fail
  for reasons unrelated to this step.
- **No refusal was observed on GitHub.** That a refusal stops the artifact
  upload and the release follows from step order and the release job's
  `needs: [prepare, windows-preview]`, not from a run.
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
