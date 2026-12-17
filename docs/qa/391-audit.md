# 391 — independent audit of build 11.70 and its cut record

Date: 17 December 2026
Branch: `godot-development`
Start HEAD = origin: `25d8a55ec2989204c11f9a3fe408bb1a60d12b17` (tree clean),
version `godot-alpha.11.70`.
Audited: `docs/qa/390-cut-11.70.md`, the commits `ed8d88e..25d8a55` (stamp
`85df4f4`, record `25d8a55`), the seal `godot/build/windows-11.70-final/`,
the ally zip `godot/build/StarlightHollow-ally-11.70.zip`, the 390 gate, build,
boot and pack logs.
Own logs, tools, extracts, rebuild and boots (gitignored):
`godot/build/qa/391-audit/` — `gate/` (own gate logs), `logs/` (hash,
compare, pack, cfg, boot and rebuild outputs), `tools/` (`packdiff391.ts`,
`cfg391.ts`, `compare391.ts`, `verify391.ps1`, `zipinfo391.ps1`,
`boot391.ps1`), `extract-seal/`, `extract-zip/`, `rebuild/`, `boot/{h,w,gl}/`.
No runtime, art, story, collider, pin, version, export, seal or zip was changed
by this audit; the only repository changes are docs.

## Verdicts

| Area | Verdict | Summary |
| --- | --- | --- |
| 1. Scope | **PASS** | Stamp `85df4f4` touches only `godot/VERSION` and `godot/project.godot` line 6 (`godot-alpha.11.69` → `godot-alpha.11.70`, 2+/2−); record `25d8a55` is docs only (3 files, 340+/1−). `ed8d88e..85df4f4` = 17 files, 3,369+/31−; runtime change is `godot/world/meadow.gd` only (386 `d1b2d7a` 24+/9−, 388 `6926e7a` 101+/6−; net 125+/15−), plus probes `qa_386_flow.gd` (864+1) and `qa_388_grove_speech.gd` (431+1), not in `run_suite.sh`; rest docs. Version `godot-alpha.11.70` in both files. |
| 2. Seal and zip | **PASS** | Seal 20 files; EXE 211,763,240 B sha256 `4a1d5696…`; `BUILD.txt` 75 B sha256 `9461af08…`; `SHA256SUMS` 19 lines, 1,645 B, sha256 `bf21e77b…`; `sha256sum -c` 19/19 OK exit 0; `seal_check` exit 0 `SEAL LOGS OK`; all 20 record seal rows match the files. Zip 135,672,504 B sha256 `c73e5de8…`, 20 entries, 0 backslashes, 0 directory entries; fresh seal copy and fresh zip extract each 20 files, 0 hash or size mismatches, 0 extra, EXE `cmp` identical. 11.68 and 11.69 seals and zips re-hashed before and after: unchanged. |
| 3. Binary matches the tree | **PASS** | Own PCK parse: 2,200 entries in both 11.69 and 11.70 EXEs, 0 bad MD5s. Diff 11.69 → 11.70: 4 entries differ — `world/meadow.gdc` (104,896 → 106,721 B, sha256 `57a2d248…`, decompressed 321,260 → 326,868 B, `SPEECH388` present in 11.70 only), `project.binary` (2 bytes at offsets 120–121: `11.69` → `11.70`), and `.godot/global_script_class_cache.cfg` + `.godot/uid_cache.bin`, byte-identical to 11.68 (the WindPuff/PaperSail block order swapped back). No probes/tools/tests in the pack (0 entries). Own rebuild export from HEAD `25d8a55` (the `godot/` tree of `25d8a55` equals the stamp `85df4f4`; diff is docs only) produced a **byte-identical** EXE (`cmp` identical, same sha256). Own packed boots from the seal: headless exit 0 (37/0), window D3D12 exit 0 (38/0, 9 stills), GL fallback exit 0 (`START294 end`, both pictures written). |
| 4. Checks | **PASS** | Own clean-tree gate: `commit=25d8a55`, `tree=clean`, 2026-12-17 20:56:03 UTC, **76 entries / 3,461 PASS / 0 FAIL / exit 0 / SUITE PASSED**; per-log PASS/FAIL counts identical to `390` gate's 76 logs (0 diffs); `version_stamp` 9/0 at `godot-alpha.11.70`; `game_feel` 43/0; `reachability` 128/0 (126/126, 215 s). |
| 5. Record | **PASS WITH CORRECTIONS** | All seal-table rows, zip/hash numbers, older-build hashes, commit times, scope stats, gate numbers, boot numbers, still sizes and pack-diff values match the files and own re-runs. Two precision corrections made docs-only in `docs/qa/390-cut-11.70.md`: (a) the build stderr also held 2 `Locale 'note'` translation warnings; (b) the teardown leak is intermittent across boot modes, not GL-only — own audit run had 0 B on GL but 133 B on headless and window (`WARNING: 6 ObjectDB instances were leaked at exit`, no `ERROR` line, exit 0). |

**11.70 is sound and matches its tree and record; 11.69 stays as before. No code
or build-artifact fix is needed; the corrections are docs only.**

## 1. Scope (commands and findings)

- Start: `git status --porcelain` empty; `HEAD` = `origin/godot-development` =
  `25d8a55ec2989204c11f9a3fe408bb1a60d12b17`; `git log --oneline -3`:
  `25d8a55 390: record 11.70 cut and seal`, `85df4f4 390: stamp
  godot-alpha.11.70`, `28ebaa9 389: add the independent audit of the 388 Grove
  speech fix and correct its record`.
- Stamp `85df4f4` (2026-12-17 20:00:44 UTC): `git show --numstat 85df4f4` =
  `1 1 godot/VERSION`, `1 1 godot/project.godot`; the diff is only the two
  version strings (`godot-alpha.11.69` → `godot-alpha.11.70`). Record
  `25d8a55` (20:26:48 UTC): `HANDOFF.md` 2+, `MISSION_STATE.md` 2+/2−,
  `docs/qa/390-cut-11.70.md` 335+.
- `git diff --stat ed8d88e..85df4f4` = 17 files, 3,369+/31−. Under `godot/`:
  `VERSION` 1+/1−, `project.godot` 1+/1−, `world/meadow.gd` 125+/15−
  (`d1b2d7a` 24+/9−, `6926e7a` 101+/6−), `qa_386_flow.gd` 864+ and `.uid` 1+,
  `qa_388_grove_speech.gd` 431+ and `.uid` 1+. Everything else is docs
  (`378-cut-11.68.md`, `379-audit.md`, `384-cut-11.69.md`, `385-audit.md`,
  `386-ten-minute-flow.md`, `387-audit.md`, `388-grove-arrival-speech.md`,
  `389-audit.md`, `HANDOFF.md`, `MISSION_STATE.md`).
- Probes: `grep -n "qa_38[0-9]" godot/tools/qa/run_suite.sh` = 0 matches;
  both probes are absent from the export pack (0 entries matching
  `qa_38[0-9]`, `tools/`, `tests/`). No zone cache changed; only the two
  generated caches listed in §3.3 differ (and they equal the 11.68 bytes).
- `godot/VERSION` = `godot-alpha.11.70`; `godot/project.godot` line 6 =
  `config/version="godot-alpha.11.70"`.
- Commit times (UTC) in the record match git: `1998f32` 16:03:43,
  `d1b2d7a` 16:40:20, `3e9720b` 17:07:53, `a3c44d5` 17:48:12, `6926e7a`
  18:44:15, `3b9b6c5` 19:07:01, `28ebaa9` 19:59:38, `85df4f4` 20:00:44.

## 2. Seal and zip (own checks)

Seal `godot/build/windows-11.70-final/`: 20 files in 2 directories
(`licenses/` 7 files, `logs/` 5 files).

| item | measured | record | result |
| --- | --- | --- | --- |
| `StarlightHollow.exe` | 211,763,240 B, sha256 `4a1d56964a0fd77830a3db1e3d22b787c18517a80f57f61a3c654fd16db55499` | same | match |
| `BUILD.txt` | 75 B, sha256 `9461af0845ce0e5e38506bde8e576e988e463497377e05c595702714a38e2017`, text `godot-alpha.11.70 / StarlightHollow.exe / 211763240 bytes / 2026-12-17 20:23 UTC` | same | match |
| `SHA256SUMS` | 19 lines, 1,645 B, sha256 `bf21e77b27f157042a4a50d57ed475e1446262e44fcc1d0a03d93ea60dbfc52a` | same | match |
| `sha256sum -c SHA256SUMS` | 19/19 OK, exit 0 (`logs/seal-sha256sum-c.txt`) | 19/19 OK | match |
| `seal_check.ps1 -Seal` | exit 0; `SEAL LOGS OK`; headless 11,389 B (`ERROR=0 SCRIPT ERROR=0`), window 13,790 B, GL 3,590 B, build 1,899 B (`GATE OK=1 Built=1`), summary `exit=0` | same | match |
| seal folder after all own runs | 20 files, `sha256sum -c` exit 0 | — | unchanged |
| zip `StarlightHollow-ally-11.70.zip` | 135,672,504 B, sha256 `c73e5de8b500898b8f90d7d952c90011340f7ecf27d1174825a1c5f243bfeb52`, 20 entries, 0 backslashes, 0 dir entries, 0 size mismatches vs seal | same | match |
| fresh seal copy (`extract-seal/`) | 20 files, 20/20 equal hash and size to seal (0 mismatch, 0 extra), EXE `cmp` identical | 20 files, 19/19 OK, identical | match |
| fresh zip extract (`extract-zip/`) | 20 files, 20/20 equal hash and size to seal (0 mismatch, 0 extra), EXE `cmp` identical | 20 files, 19/19 OK, identical | match |

Record-table machine check (`tools/compare391.ts`, log
`logs/record-compare.txt`): the record's 20-row seal table has 0 size or hash
mismatches against the seal files, and every seal file is in the table (20/20).
The eight older-build hash values in the record (11.68/11.69 EXE, `BUILD.txt`,
`SHA256SUMS`, zip) all match the files on disk (0 mismatches), and the files
were unchanged before and after the audit (`logs/baseline-hashes.txt` vs
`logs/older-after.txt`, `diff` empty). All 8 commit ids in the record table
are present and match git.

All own hash, zip, extract and compare logs are in
`godot/build/qa/391-audit/logs/` (`seal-sha256sum-c.txt`, `seal-check.txt`,
`verify-extract.txt`, `zipinfo.txt`, `record-compare.txt`, `older-after.txt`).

## 3. Binary matches the tree, and what the shipped pack holds

### 3.1 Own rebuild from HEAD

I exported the current clean tree (`HEAD` `25d8a55`; `git diff --stat
85df4f4..25d8a55` = `HANDOFF.md`, `MISSION_STATE.md`,
`docs/qa/390-cut-11.70.md` only, and `git diff --stat 85df4f4..25d8a55 -- godot/`
is empty, so its `godot/` tree equals the stamp `85df4f4`) with the same
toolchain: `.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --path
godot --import` (exit 0), then `--export-release "Windows Desktop"` into
`godot/build/qa/391-audit/rebuild/` (exit 0). A first export attempt with a
relative output path failed (`The given export path doesn't exist`, exit 1,
no file written); the retry with an absolute path succeeded. The result is
**byte-identical to the sealed EXE**:

```
4a1d56964a0fd77830a3db1e3d22b787c18517a80f57f61a3c654fd16db55499 *godot/build/qa/391-audit/rebuild/StarlightHollow.exe
4a1d56964a0fd77830a3db1e3d22b787c18517a80f57f61a3c654fd16db55499 *godot/build/windows-11.70-final/StarlightHollow.exe
REBUILD EXE IDENTICAL TO SEAL
```

The tree stayed clean. The rebuild export log held 19 duplicate-UID warnings
for gitignored `build/qa` copies and 2 `Invalid version number
"godot-alpha.11.70"` warnings, 0 `ERROR` lines.

**Proof chain:** the sealed EXE is exactly reproducible from the current clean
tree; `git diff 85df4f4..25d8a55 -- godot/` is empty; `85df4f4` contains 386
(`d1b2d7a`) and 388 (`6926e7a`) in `godot/world/meadow.gd`; in the pack the
only game script that differs from 11.69 is `world/meadow.gdc`; the version
bytes in `project.binary` read `godot-alpha.11.70`. Therefore the 386 and 388
fixes (and the earlier 380/382 fixes carried in 11.69) are in the shipped EXE.

**Limit:** the probes live under `tools/qa/`, which is excluded from the export
pack, so they cannot be run inside the packed EXE.

### 3.2 Packed boots from the seal (own runs)

Own runs (`tools/boot391.ps1`) used the sealed
`godot/build/windows-11.70-final/StarlightHollow.exe` with `--qa-out` and a
throwaway `--data-root` under `godot/build/qa/391-audit/boot/<mode>/`; the seal
was not written to. Run 20:57:47–20:59:27 UTC, one pass, all three exit 0.

| boot | exit | checks | version | renderer / adapter | window | stdout ERROR / SCRIPT ERROR / WARNING | stderr | log |
| --- | ---: | --- | --- | --- | --- | --- | --- | --- |
| headless | **0** | 37 / 0 (`ok=true`) | `godot-alpha.11.70` | `forward_plus`, adapter blank | `(0, 0)` | 0 / 0 / 0 | **133 B**: `WARNING: 6 ObjectDB instances were leaked at exit` + `at: cleanup` (no `ERROR` line) | 11,400 B |
| window | **0** | 38 / 0 (`ok=true`) | `godot-alpha.11.70` | `D3D12 12_0 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics` | `(1920, 1050)` | 0 / 0 / 0 | **133 B**: same `WARNING: 6 ObjectDB instances were leaked at exit` (no `ERROR` line) | 13,855 B |
| GL fallback | **0** | no PASS/FAIL lines (294 harness) | `godot-alpha.11.70` | `OpenGL API 3.3.0 Core Profile Context 26.20.15.14.261022 - Compatibility - Using Device: ATI Technologies Inc. - AMD Radeon Graphics` | 1920×1050 | 0 / 0 / 0 | **0 B** | 3,590 B |

Timings: headless `falls_build_ms=850`; window `falls_build_ms=1222`, wrote 9
stills (1920×1050, 1,660,747–1,889,153 B) to `boot/w/`; GL fallback
`ready_ms=5145`, `first_frame_ms=27983`, `enter_ms=28032`, `control_ms=34532`,
`veil_ms=2689`, `frames=691`, `mean_dt_ms=50.33`, `worst_dt_ms=22716.03`,
`START294 end`; helper files `start-picture.png` 1,458,909 B, `control.png`
1,158,697 B, `gl-dt.csv` 8,956 B. `first_frame_ms` is not printed by the
headless or window harness; `falls_build_ms` is not printed by the GL harness.

### 3.3 Teardown leak (stated plainly)

The cut's 390 boot pass saw 0 B stderr on all three boots. In **my** own run
the GL fallback stderr was 0 B, while headless and window stderr each held
133 bytes:

```
WARNING: 6 ObjectDB instances were leaked at exit (run with `--verbose` for details).
   at: cleanup (core/object/object.cpp:2536)
```

There was no `ERROR: 2 resources still in use at exit` line in my run. All
three processes exited 0, and all logs, stills and helper files were complete.
So the teardown leak is intermittent and not limited to GL: earlier runs
(11.67, 11.69 both passes, 385 audit) saw it on GL fallback (249–250 B with
`WARNING: N ObjectDB instances were leaked at exit` + `ERROR: 2 resources still
in use at exit`); the cut's pass saw none; this audit's run saw the
`WARNING: 6 ObjectDB...` line on headless and window. It happens at shutdown
only, no in-game error appears in stdout, and every run with a recorded exit
code exited 0. It is not fixed.

### 3.4 What differs between the 11.69 and 11.70 packs

Parsed the embedded PCK in both sealed EXEs (`tools/packdiff391.ts`,
`tools/cfg391.ts`; logs `logs/pack-diff.txt`, `logs/cfg-swap.txt`). Both packs
start at offset 109,175,808 (`GDPC`, format 4, engine 4.7.2, file base 112),
hold **2,200 entries**, and every entry's data matches its stored MD5 in both
EXEs (0 bad).

Only 4 of 2,200 entries differ between 11.69 and 11.70; 0 entries added, 0
removed:

| entry | 11.69 | 11.70 | judgement |
| --- | --- | --- | --- |
| `world/meadow.gdc` | 104,896 B, md5 `4715b525fec7fb6ae5aec52ff54ae08b`, sha256 `6070b17e39175dc38cb72d279deb4aa6258cdbeecc7e18d7a7d94021f2e601f5` | 106,721 B, md5 `0cb8ffe5fafb0f3a4df5fa168f748192`, sha256 `57a2d248e6bbf4035c6f62e42853fe9c4b48d62a9b8844b26d985f1f81a9bbe1` | the one game-script change (386 + 388; decompressed 321,260 → 326,868 B; `SPEECH388` is in the 11.70 raw script and absent in 11.69) |
| `project.binary` | 12,259 B, md5 `10adff91b6d3fd8f99395c1230a74eb1`, sha256 `b2ae27be41bb1c3ad2f57b4b8faf21e21e2d917b48e7b6c6253c2c2fb9e6aa20` | 12,259 B, md5 `fbb9c9d341e3e6746e698a53d5b0dd99`, sha256 `f2ab9b393d246dd05cc10d86c55285dc19a5adf3e68319af2cc71b871fd5748d` | exactly 2 bytes differ at offsets 120–121: `lpha.11.69` → `lpha.11.70` |
| `.godot/global_script_class_cache.cfg` | 13,576 B, md5 `ca89c9baeaf947ab60ca517eccb37f44` | 13,576 B, md5 `3f8a46a3c2218195e0e35927743c13c0` | **byte-identical to 11.68**; 634 lines, same lines sorted-equal, only the `PaperSail`/`WindPuff` block order swapped back (11.69 line 610 `PaperSail`, 11.70 line 610 `WindPuff`) |
| `.godot/uid_cache.bin` | 69,583 B, md5 `64f7487ebabe14ee18753e88fb82c31f` | 69,583 B, md5 `c1638e2f1b4891d9a4028f97bb4aba6d` | **byte-identical to 11.68**; 85 bytes differ in the last 111 bytes (the same pair order swap, same UIDs) |

386 and 388 changed only `godot/world/meadow.gd`, so no zone cache or other
game script differs; the two generated caches simply return to their 11.68
bytes. No `qa_386_flow.gd`, `qa_388_grove_speech.gd`, `tools/` or `tests/`
entries are in the pack (0 entries); `world/qa_170_build.gdc` and
`world/qa_294_start.gdc` are present (the boot harnesses).

## 4. Checks on the current clean tree

### 4.1 Own gate

Command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/391-audit/gate`, run on the main
repository at HEAD `25d8a55` with a clean tree (`git status --porcelain`
empty before and after; no tracked file edited while it ran). Started 20:34:18
UTC; first log `slice.log` written 20:35:04 UTC; summary written 20:56:03 UTC;
runner exit 0. Output `godot/build/qa/391-audit/gate/`, console
`godot/build/qa/391-audit/logs/gate-console-main.log`.

```
suite run 2026-12-17 20:56:03 UTC
commit=25d8a55ec2989204c11f9a3fe408bb1a60d12b17
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**Note on the commit:** the own gate ran on `25d8a55` (the record commit whose
`godot/` tree equals the stamp `85df4f4`; `git diff --stat 85df4f4..25d8a55 --
godot/` is empty and the diff is three docs files). I first tried a detached
worktree at `85df4f4` in the temp folder: after its import, `git status
--porcelain` reported 999 `.import` files as modified although `git diff
--numstat` was empty (line-ending-only stat difference), so that worktree
could not report `tree=clean` and the run was stopped before it produced logs
and the worktree was removed. The `390` cut's own gate did run on `85df4f4`
and its summary names `85df4f4`; this audit's gate confirms the same tree
under `25d8a55`.

Own recount: 76 logs, 3,461 `^PASS`, 0 `^FAIL`, one expected `ERROR: FAIL` at
`guard_fixture.log:55` (loud-crash fixture); console 76 `ok` and 0 runner
`FAIL`. Per-log PASS/FAIL counts are **identical to every log in the `390`
gate** (0 diffs). Key logs on this run: `version_stamp.log` 9 PASS / 0 FAIL
(`godot-alpha.11.70` on all three roads); `game_feel.log` 43 PASS / 0 FAIL;
`reachability.log` 128 PASS / 0 FAIL, `REACH327_SUMMARY taken=126/126
failures=0`, `QA qa_327_reach: 128 check(s), 0 failure(s), 215 s`.

## 5. Record verification and corrections

Every measured number in `docs/qa/390-cut-11.70.md` was checked against the
files, logs and own re-runs. Verified and matching:

- commit table and UTC times, scope stat lines (`17 files, 3,369+/31−`,
  `meadow.gd` 24+/9− and 101+/6−, net 125+/15−), stamp diff (`1 1` each,
  two version strings), record commit docs-only, version values;
- 20-row seal table (19 files + sums row), `BUILD.txt`, build transcript
  size/hash/timestamps, `seal_check` block, zip size/hash/entries/backslashes,
  fresh extracts, older 11.68/11.69 hash values;
- 390 gate summary and recount (76 logs, 3,461 PASS, 0 FAIL, `guard_fixture`
  line 55, 76 console ok), `version_stamp` 9/0, `game_feel` 43/0,
  `reachability` 128/0 (126/126, 215 s), `suite-start.txt` 20:00:57 UTC, first
  log 20:01:25 UTC, summary 20:22:29 UTC;
- 390 build stdout/stderr: 9,336 B stderr, GATE OK line, 211,763,240 B EXE
  (+1,840 B), credits sizes, 11-line first `SHA256SUMS`;
- 390 boot logs: headless 37/0, `falls_build_ms=996`, 11,389 B; window 38/0,
  D3D12 line, `falls_build_ms=1371`, 13,790 B, 9 stills 1,660,168–1,893,316 B;
  GL `ready_ms=5339 first_frame_ms=33124 enter_ms=33440 control_ms=40681
  veil_ms=3412 frames=584 mean_dt_ms=67.81 worst_dt_ms=27654.43`, 3,590 B,
  helpers 1,458,909 / 1,159,321 / 7,580 B; all stderr 0 B; 0 ERROR / 0 SCRIPT
  ERROR / 0 WARNING in stdout;
- 390 pack diff: 2,200 entries, 0 bad MD5, 4 differing entries with the stated
  sizes and hashes, `SPEECH388` presence, cache values equal to 11.68, no
  probes/tools/tests in the pack.

Corrections made in this audit (docs only, no code or build artefact touched):

1. **Build stderr warning list** (§4): the record listed 2 Android
   `build-tools` notices, 38 duplicate-UID warnings and 2 Invalid-version
   warnings. The stderr file also held **2** `WARNING: Locale 'note' does not
   contain any translation. This locale will be ignored.` lines. The sentence
   now lists them too (still 0 `ERROR` lines).
2. **Teardown leak scope** (§6 heading and paragraph, §8 bullet): the record
   described the leak as a GL fallback leak that was absent in the cut's pass.
   That was true for the cut's pass, but the leak is intermittent across boot
   modes: in this audit's own run GL stderr was 0 B while headless and window
   each held 133 B (`WARNING: 6 ObjectDB instances were leaked at exit` +
   `at: cleanup`, no `ERROR` line), all exit 0. The heading is now "Teardown
   leak (stated plainly)" and the text records both observations; §8 says the
   same.
3. **Audit note** (§10): points to this audit.

Unverifiable from the retained files (limits, not errors): the cut's own
statement that the seal was re-checked after zipping (no separate log; the seal
passes `sha256sum -c` now); the cut's statement that the build transcript was
first written under `godot/godot/build/qa/…` and moved (the file is at
`godot/build/qa/390-build-console.log` now with the sealed hash, and no 390
file remains under `godot/godot/`; the move itself was not logged).

## 6. Proven, not proven, and fit

**Proven from git, files and own runs:**

- Scope: `ed8d88e..85df4f4` = 17 files, 3,369+/31−; runtime change is
  `godot/world/meadow.gd` only (386 + 388, net 125+/15−); version bump is two
  version lines in `85df4f4`; record `25d8a55` docs only; probes not in the
  suite and not in the pack; no zone cache changed.
- Seal and zip: hashes, sizes, `sha256sum -c` 19/19, `seal_check` exit 0,
  fresh extracts equal every file (0 mismatch, 0 extra), zip has 20 entries and
  0 backslashes; 11.68 and 11.69 files unchanged.
- Binary provenance: own rebuild from the current clean tree (`godot/` equal
  to the stamp) is byte-identical to the sealed EXE; pack diff 11.69 → 11.70
  has 4 differing entries (`meadow.gdc`, 2 version bytes in `project.binary`,
  two caches equal to 11.68); all 2,200 pack entries pass MD5; own packed
  boots all exit 0 and report `godot-alpha.11.70`.
- Checks: own clean-tree gate at `25d8a55`: 76 entries, 3,461 PASS, 0 FAIL,
  exit 0, `tree=clean`, `SUITE PASSED`, per-log counts identical to the 390
  gate; `version_stamp` 9/0, `game_feel` 43/0, `reachability` 128/0.
- Teardown leak: intermittent at shutdown only, not limited to GL; all
  processes with a recorded exit code exited 0 with complete logs and stills.

**Not proven:**

- No child or human playtest; no controller, touch or ROG Ally hardware run.
- Audio not heard (all boots and probes use Dummy audio).
- Plain double-click launch of the EXE was not tested (boots use QA flags).
- The 386/388 flow and speech probes ran on the editor project at earlier
  commits (`godot/` tree equal), not inside the packed EXE (tools are excluded
  from the export pack).
- No new performance A/B and no 45 fps floor claim for this cut.
- The teardown leak is not fixed; only the cut's single pass had all stderr 0 B,
  this audit saw the ObjectDB warning on headless and window.
- GitHub CI was not run; no legal review.
- The own gate ran on `25d8a55` (same `godot/` tree as the stamp), not in a
  clean worktree at `85df4f4` (the temp worktree reported line-ending-only
  modifications); the cut's own gate summary on `85df4f4` is retained and
  matches per-log.

**Fit:** the 11.70 build and its seal/zip are sound and ready to hand to the
son's playtest; 11.69 stays as before. The corrections are documentation only
and do not change any build artifact.

## 7. Commits

- start HEAD = origin: `25d8a55ec2989204c11f9a3fe408bb1a60d12b17`
- audit commit (docs only: this file, `docs/qa/390-cut-11.70.md`,
  `HANDOFF.md`, `MISSION_STATE.md`) on top of `25d8a55`, pushed to
  `origin godot-development`.

## 8. Files

- `docs/qa/391-audit.md` — this record.
- `docs/qa/390-cut-11.70.md` — corrections listed in §5.
- `HANDOFF.md`, `MISSION_STATE.md` — 391 checkpoint entries; 390 entries
  aligned with §5.
- `godot/build/qa/391-audit/` — own gate logs, tools, extracts, rebuild, pack
  dumps and boots (ignored build output).
