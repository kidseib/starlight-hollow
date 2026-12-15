# 324 — independent audit of build 11.62

Audited tree: branch `godot-development`, HEAD
`e2c9a56e325a78faec8e45ec61012935c4d10d21` (`324: record the 11.62 cut and
the closed record items`), `git status --short` empty, `origin/godot-development`
also `e2c9a56e325a78faec8e45ec61012935c4d10d21`.

Commits under audit:

- `02e0f1ac4fdf0b8ab6113e7165cb8b65659c9851` — 324 record fixes (2 docs only)
- `29501d9b6537297f3e4324bbea3edb9c2a2ed6ab` — 324 version bump
- `e2c9a56e325a78faec8e45ec61012935c4d10d21` — cut record (3 docs/state files)

Everything below was measured from the disk and the logs. Nothing was fixed, re-exported,
re-run or bumped. The audit quotes numbers only after reading them myself.

## Verdicts

| # | item | verdict |
|---|---|---|
| 1 | bump commit touches only `VERSION` and `project.godot:6`, 11.62 everywhere it must | **PASS** |
| 2 | full gate on the bump commit, clean tree, 73 / 3,288 / 0 / exit 0 | **PASS** |
| 3 | export from the same commit through the guard, EXE hash and size match | **PASS** |
| 4 | zip 134,995,635 B, sha256 `70ac42e2…`, 19 entries, 0 backslashes | **PASS** |
| 5 | seal 19 files, 18-line `SHA256SUMS`, fresh extraction 18/18 OK | **PASS** |
| 6 | the three boot logs, 10,737 / 12,800 / 3,171 B, 0 ERROR, checks really pass, `seal_check` exit 0 | **PASS** |
| 7 | the two record-only fixes (321 note, 323 proof folder) | **PASS** |
| 8 | ruling on the discarded fallback launches | **no gap in the sealed run** (see §8) |

## 1. Version bump — PASS

`git show 29501d9b6537297f3e4324bbea3edb9c2a2ed6ab`:

```text
godot/VERSION       | 2 +-
godot/project.godot | 2 +-
2 files changed, 2 insertions(+), 2 deletions(-)
```

The two changed lines are `VERSION` line 1 and `project.godot` line 6:
`godot-alpha.11.61` → `godot-alpha.11.62`. No other file in the commit.

- `godot/VERSION` = `godot-alpha.11.62`.
- `godot/project.godot:6` = `config/version="godot-alpha.11.62"`.
- `godot/build/windows-11.62-final/BUILD.txt` = `godot-alpha.11.62` /
  `StarlightHollow.exe` / `211088672 bytes` / `2026-12-15 06:24 UTC`.
- `version_stamp.log` = **9 PASS / 0 FAIL**; all nine lines read
  `godot-alpha.11.62`, including the three agreement lines.
- The sealed EXE's own boot logs print `version=godot-alpha.11.62`
  (headless line 21, window line 23).
- No commit after `29501d9` touches `godot/VERSION` or `godot/project.godot`
  (`git log 29501d9..HEAD -- godot/VERSION godot/project.godot` is empty).
- No `godot-alpha.11.61` in `VERSION`, `project.godot`, the seal's `BUILD.txt`,
  the seal logs or the seal's `SHA256SUMS`. `godot/export_presets.cfg` holds no
  version string. The only `11.61` strings on disk are the older 11.61
  build/proof folders and are not part of this build.

## 2. Gate — PASS

`godot/build/qa/324-suite/suite-summary.txt`, read whole:

```text
suite run 2026-12-15 06:23:26 UTC
commit=29501d9b6537297f3e4324bbea3edb9c2a2ed6ab
tree=clean
entries=73
pass-lines=3288
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Recounted by me:

- Folder: 74 files = 73 `*.log` + `suite-summary.txt`. `entries=73` matches 73 logs.
- `^PASS` lines summed over the 73 logs = **3,288**.
- `^FAIL` lines = **0**; zero logs contain the string `FAIL` anywhere.
- `commit=` is the bump commit `29501d9…`; `tree=clean`.
- `art_style.log`: **44 PASS / 0 FAIL**, last line `Art style smoke: 0 failure(s)`.
- `version_stamp.log`: **9 PASS / 0 FAIL**, last line
  `Version stamp smoke: 0 failure(s)`.
- `cmp` of `324-suite/suite-summary.txt` against
  `windows-11.62-final/logs/suite-summary.txt`: identical (the seal copy is
  unedited).

## 3. Export through the guard — PASS

- `godot/tools/qa/windows/build.ps1` runs `Assert-Gate` before the export. It
  refuses unless: `exit=0`, `fail-lines=0`, `tree=clean`, `entries=` equals the
  number of `*.log` files in the gate folder, `version_stamp.log` reads
  0 failure(s), `git status --porcelain -- godot/` is empty at export time,
  `godot/VERSION` is unchanged from the gate commit, and the gate commit equals
  HEAD. Only then it prints `GATE OK  commit=…`.
- The gate summary in the seal names `29501d9…` with `entries=73` and
  `tree=clean`, which I recounted; the 73 logs are there.
- Export artefacts: `StarlightHollow.exe` **211,088,672 bytes**, sha256
  **`8a4d1a50e09dd9e6dc7488eada1d1523b91fbc99527b55ce4901f7c1e515963d`** —
  the reported hash and size, on the seal file and in the fresh extraction.
  Line 18 of the seal `SHA256SUMS` carries the same hash.
- `BUILD.txt` stamp `2026-12-15 06:24 UTC`, after the gate (06:23:26 UTC).
- Timeline from git and the file system: bump commit 06:06:37 UTC (22:06:37
  −0800), gate 06:23:26 UTC, export built 06:24:07 UTC, logs 06:24:48 and
  06:25:21 UTC, fallback 06:28:19 UTC, record commit 06:30:44 UTC (22:30:44
  −0800). No commit falls between the gate and the export. `git reflog` shows no
  reset, amend or rebase.
- The record commit `e2c9a56` touches only `HANDOFF.md`, `MISSION_STATE.md` and
  `docs/qa/324-cut-11.62.md`; the record commit `02e0f1a` touches only
  `docs/qa/321-crouch-and-credits.md` and `docs/qa/323-fixes.md`.

Caveat: the literal `GATE OK …` console line is quoted in the cut doc, but no
saved console transcript exists. See "Not proven".

## 4. Zip — PASS

`godot/build/StarlightHollow-ally-11.62.zip`:

- size **134,995,635 bytes**
- sha256 **`70ac42e2d6d093aed6adc749a615ac00ccfc5398b43c67ccab88717006d63a55`**
- `unzip -Z1`: **19** entries, **0** contain a backslash
- `unzip -l`: 19 files, 211,197,502 bytes uncompressed
- the 19 names are the 15 asserted names plus the 4 logs under `logs/`
  (`gl-fallback.log`, `headless.log`, `suite-summary.txt`, `window.log`);
  sorted, the zip set equals the seal set exactly.

## 5. Seal and fresh extraction — PASS

`godot/build/windows-11.62-final/` holds **19 files**:

- 15 asserted names: `StarlightHollow.exe`, `START-HERE.txt`,
  `DEVELOPER-CONSOLE.md`, `PORTABLE-SAVES.md`, `ASSET_CREDITS.md`,
  `RUNTIME_CREDITS.md`, `BUILD.txt`, `SHA256SUMS`, and the 7 texts under
  `licenses/` (`Apache-2.0.txt`, `CC0-1.0.txt`, `LICENSE-DejaVu.txt`,
  `MIT-Godot.txt`, `MIT-StarlightHollow.txt`, `OFL-Fredoka.txt`,
  `OFL-Nunito.txt`).
- 4 log files under `logs/`.

`SHA256SUMS`: **18 lines**, 18 distinct names. Compared against the disk listing:
the only file not named is `SHA256SUMS` itself; nothing named is missing. The
`SHA256SUMS` file hashes to `67578f394c8edb502c8d20cc5143a424324b4f312b565da6dee29de166b08f27`,
matching the cut table.

The 15 names match the CI assertion in `.github/workflows/godot-playtest.yml`
lines 400–421: `expected` = the 8 top-level names plus the 7 `licenses/…`
entries; `covered_files` = the 11 files the sums must cover (the 8 minus
`START-HERE.txt`, `DEVELOPER-CONSOLE.md`, `PORTABLE-SAVES.md`, plus the 7
licences). The seal's 15-name set equals `expected`.

My own fresh extraction (read-only copy of the zip to
`%TEMP%\audit324\fresh`, outside `godot/build/`):

- `unzip`: **19 files**
- `sha256sum -c SHA256SUMS`: **18/18 OK, exit 0**
- `StarlightHollow.exe`: 211,088,672 bytes, sha256
  `8a4d1a50e09dd9e6dc7488eada1d1523b91fbc99527b55ce4901f7c1e515963d`
  — identical to the seal file and to the recorded hash.
- `sha256sum -c SHA256SUMS` inside the seal itself: 18/18 OK, exit 0.

The 7 licence hashes in the seal are the same seven I audited in 323.

## 6. Logs and `seal_check` — PASS

Sizes measured: `headless.log` **10,737 B**, `window.log` **12,800 B**,
`gl-fallback.log` **3,171 B**, `suite-summary.txt` 169 B. All three logs have
**0** lines starting `ERROR` and **0** `SCRIPT ERROR`.

What the logs themselves say (read, not counted):

- `headless.log`: `BUILD170_EXPORT engine=4.7.2-stable (official)
  version=godot-alpha.11.62 renderer=forward_plus adapter= window=(0, 0)`.
  37 `PASS` lines, 0 `FAIL`; the last export line is
  `BUILD170_EXPORT ok=true checks=37 failures=0 stills=[]`; the still names are
  logged as `skipped reason=headless`. It records the boots, the reach of
  Tallybrook Falls and the Words glade, pad placement, pad flight landings
  (rise 3.819, landed 3.211, grabs 0), the wind column, return to the Meadow and
  the far-bank lantern.
- `window.log`: line 2 `D3D12 12_0 - Forward+ - Using Device #0: AMD - AMD
  Radeon Graphics`; line 21 `START_WINDOW skipped=runner sized it
  window=1920x1050 project=(1280, 720)`; line 23 `BUILD170_EXPORT engine=4.7.2-stable
  (official) version=godot-alpha.11.62 renderer=forward_plus adapter=AMD Radeon
  Graphics window=(1920, 1050)`; line 30 `BUILD170_STILL name=170-01-meadow-pads-sign
  size=1920x1050 bytes=1752882`; 38 `PASS`, 0 `FAIL`; all nine 1920×1050 stills
  were written; last export line `BUILD170_EXPORT ok=true checks=38 failures=0`.
  The checks inside are the same set as headless plus the measured dress/bed
  check and the nine stills.
- `gl-fallback.log`: line 2 `OpenGL API 3.3.0 Core Profile Context
  26.20.15.14.261022 - Compatibility - Using Device: ATI Technologies Inc. -
  AMD Radeon Graphics`; `START294 begin tag=gl lum=false window=1920x1050
  ready_ms=4495`; `START294 summary tag=gl first_frame_ms=25783 enter_ms=25829
  control_ms=32155 veil_ms=2509 frames=826 mean_dt_ms=40.24
  worst_dt_ms=21199.83 lum_frames=0 near_black=0 …`; ends `START294 end`. No
  `ERROR` or `SCRIPT ERROR`.

`seal_check.ps1 -Seal godot/build/windows-11.62-final/` run by me: **exit 0**.
It printed the three logs present with those byte sizes, `headless.log lines:
ERROR=0 SCRIPT ERROR=0`, `suite-summary.txt exit=0`, and
`SEAL LOGS OK: headless, windowed, fallback and the gate summary are all present`.

The exit codes "all 0" are not written into the logs. See "Not proven".

## 7. The two record-only fixes — PASS

`docs/qa/321-crouch-and-credits.md` §2 (lines 124–141): the live text now reads
"with 321's horizontal rule alone the 8 elevated pickups would have had the
same 1.45 m walk-in circle as the other 32, and **piece 323 excludes them**: it
keeps walk-in for the 32 hand-reachable pickups only and leaves the 8 elevated
on the aimed zap". Next to it the `[Corrected by 324: the live clause "with the
horizontal rule they now have the same 1.45 m walk-in circle as the other 32"
was false after 323 — the 8 elevated pickups have no walk-in circle now; the
old 321 sentence is kept in the 323 marker below.]` marker quotes the removed
clause, and the existing `[Corrected by 323: the old sentence read "…had a 3D
gap of at least 1.50 m before, so the walk-in never fired for them; with the
horizontal rule they now have the same 1.45 m walk-in circle as the other 32."]`
keeps the full old 321 sentence readable. The correction came in `02e0f1a`,
which touched only this note and `docs/qa/323-fixes.md`.

`godot/build/qa/323/export-proof/` now holds 12 files: `ASSET_CREDITS.md`,
`BUILD.txt`, `RUNTIME_CREDITS.md`, `SHA256SUMS`, `README.txt`, and the 7
licences under `licenses/`. `README.txt` (524 B) names the 10 surviving files
and states the EXE row cannot be checked because that throwaway EXE was deleted.
I ran `sha256sum -c SHA256SUMS` there myself: **10 OK**, then
`StarlightHollow.exe: FAILED open or read` (`No such file or directory`),
**exit 1** — only the deleted EXE row fails. The proofs are build output, not
tracked files (`git ls-files godot/build` is empty), and `docs/qa/323-fixes.md`
§7 describes the nested layout and README.

## 8. Ruling on the discarded fallback launches

The sealed run's shape **matches 11.61's**: the 11.61 record
(`docs/qa/313-build-11.61.md` line 128) ran the fallback as
`./StarlightHollow.exe --qa-start294 --qa-tag=gl --qa-out=<temp>/gl
--data-root=<temp>/gl --qa-no-focus-pause --resolution 1920x1080
--audio-driver Dummy --rendering-method gl_compatibility --rendering-driver
opengl3` — one temp folder for both outputs. The 11.62 cut doc lists the same
flag list and the same single `<temp>/gl` folder. The two logs have identical
structure (a diff after replacing numbers with `N` is empty), both show the
`OpenGL API 3.3.0 Core Profile Context 26.20.15.14.261022 - Compatibility` line,
`START294 begin`, `START294 summary`, `START294 end`, `START_WINDOW skipped=runner
sized it window=1920x1050 project=(1280, 720)`, and 0 `ERROR` / 0 `SCRIPT ERROR`.

The sealed fallback evidence is sound on its own. The two rejected attempts
(first: `--qa-out` folder did not exist; second: split `--qa-out` and
`--data-root`) leave no log on disk — the temp `324` folder is gone and only the
sealed logs remain — so their exact error lines cannot be checked. The cut doc
itself records them as discarded and states the rejected shapes are not proven
equivalent. **Ruling: not a gap in the sealed run and not a must-fix; record the
two attempts as unverifiable detail in the "not proven" list.**

## 9. Must fix before this build may be called done

**Nothing.** No product or record defect found in the 11.62 cut.

## 10. Not proven

- **The `GATE OK` line itself is not saved.** The guard code makes the export
  impossible without passing `Assert-Gate`, and the gate summary, timestamps,
  clean tree and the 11.62 stamp all agree; but no console transcript stores the
  printed line. I did not re-run the export (read-only audit).
- **The three launch exit codes "0" are not recorded in the logs.** The logs end
  cleanly (`BUILD170_EXPORT ok=true checks=37 failures=0`, `…checks=38
  failures=0`, `START294 end`), and no `ERROR` line exists; `seal_check` does not
  check exit codes. The zero codes rest on the cut's word.
- **The two discarded fallback attempts** leave no log; their quoted error
  lines cannot be checked.
- **The windowed run's nine stills are not on disk** (`%TEMP%\324\w\stills` was
  removed); only their paths and byte sizes are in `window.log`. This audit did
  not look at any 11.62 picture.
- **The CI workflow was not run** for this cut. The 15-name assertion was
  checked by reading the workflow and by my own fresh extraction.
- **No legal review** of credits or licence texts, and **no playtest**; a green
  gate and clean boot logs are not play or a fix.
- **No plain player launch** of the sealed EXE (no double-click run); the three
  boots used QA flags and throwaway data roots.

## 11. Files and what the audit did

- Checked, read-only: `godot/VERSION`, `godot/project.godot`, `godot/export_presets.cfg`,
  `.github/workflows/godot-playtest.yml`, `godot/tools/qa/windows/build.ps1`,
  `godot/tools/qa/windows/seal_check.ps1`, `godot/licenses/` (7 files),
  `godot/build/qa/324-suite/*` (74 files), `godot/build/windows-11.62-final/*`
  (19 files), `godot/build/StarlightHollow-ally-11.62.zip`,
  `godot/build/qa/323/export-proof/*`, `docs/qa/324-cut-11.62.md`,
  `docs/qa/321-crouch-and-credits.md`, `docs/qa/323-fixes.md`,
  `docs/qa/313-build-11.61.md`, `docs/qa/314-audit-11.61.md`.
- Fresh extraction and hash work in `%TEMP%\audit324` (removed after the audit).
- Wrote `docs/qa/324-build-audit.md` and committed only that file on
  `godot-development`; not pushed, because committing it leaves the tree clean
  and the user asked for a push only if it were needed for that. `origin/godot-development`
  stays at `e2c9a56e325a78faec8e45ec61012935c4d10d21`.
