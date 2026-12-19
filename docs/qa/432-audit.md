# 432 — full independent audit of build 11.75 and the 431 cut record

**Verdict: PASS WITH CORRECTIONS.** Every claim about the build artifacts
(stamp, gate, guarded export, seal, zip, pack diff, packed boots, untouched
11.74 and older builds) was re-measured from disk with my own tools and
matches. No artifact number is false. The 431 record has **three docs-only
errors** (§9): the suite entry count in its opening line, two per-file
`+/−` numbers copied from `git diff --stat` change totals, and two wording
points (the `tools/qa` packing sentence and the `probe_name_entries=0` label).
They were corrected in `docs/qa/431-cut-11.75.md` with a dated note in its
§10. An independent rebuild from the clean working tree at HEAD (whose
`godot/` tree equals the stamp `88ac8ed`) produced a **byte-identical** EXE
(`cc7d9a60…`, 211,765,320 bytes, 0 raw differing bytes, 2,200 entries, 0
differing entries), closing the rebuild gap 431 left open. My own packed
boots all exited 0; the intermittent teardown leak showed on the headless
boot this pass (stderr 133 B warning, no `ERROR` line).

Audit-only output is in the gitignored `godot/build/qa/432/` (`tools/` was
deleted after use; the kept logs are listed in §11). No runtime, test, probe,
preset, script, guard, allowlist, version, seal or zip file was changed.

## 1. Scope and history `6af014e..HEAD`

Start/end HEAD = `origin/godot-development` =
`2a374363ce675171a5a14eb33b75d78b67c6699d`, branch `godot-development`,
tree clean (`git status --porcelain` empty), remote ref
`git ls-remote origin refs/heads/godot-development` = `2a37436…`.

`git diff --name-status 6af014e..HEAD` lists exactly 5 paths:

| path | change |
| --- | --- |
| `godot/VERSION` | `godot-alpha.11.74` → `godot-alpha.11.75` (1+/1−) |
| `godot/project.godot` | line 6 `config/version="godot-alpha.11.74"` → `"godot-alpha.11.75"` (1+/1−) |
| `docs/qa/431-cut-11.75.md` | new record (424 lines) |
| `HANDOFF.md` | +2 |
| `MISSION_STATE.md` | +3/−1 |

The two commits:

| commit | time (PST, UTC−8) | change |
| --- | --- | --- |
| `88ac8ed2eb7877a13a4ab657b48ae034ea882c9a` | 18 Dec 18:02:18 (2026-12-19 02:02:18 UTC) | `431: stamp godot-alpha.11.75` — `git show --numstat` = `1 1 godot/VERSION`, `1 1 godot/project.godot` only; diff is the two version strings only |
| `2a374363ce675171a5a14eb33b75d78b67c6699d` | 18 Dec 18:41:08 (02:41:08 UTC) | `431: record 11.75 cut and seal` — docs only: `HANDOFF.md` +2, `MISSION_STATE.md` +3/−1, `docs/qa/431-cut-11.75.md` +424 |

`git log --oneline 6af014e..88ac8ed` = 1 commit (the stamp was pushed alone).
`git diff 88ac8ed..HEAD -- godot/` is empty (the record commit did not touch
the project tree). `git diff 6af014e..HEAD -- godot/tools/qa/windows
godot/export_presets.cfg .github/workflows godot/.gitignore .gitignore` is
empty; `git diff 85e0091..HEAD --name-only -- godot/tools/qa/windows
godot/export_presets.cfg` (11.74 stamp to HEAD) lists only
`godot/tools/qa/run_suite.sh` (the 429 `hint_prompt` entry), so **workflow,
`build.ps1`, `check_pack.ps1`, `pack_allowlist.txt`, `seal_check.ps1`,
`qa.ps1` and `export_presets.cfg` are unchanged since the 11.74 cut**.

Own hashes on HEAD: `build.ps1`
`29d4c0e7323e962b02c76412fff4c3e87d30e046ff9f01a1542ac4b0fd59b68f` (287
lines), `check_pack.ps1`
`b387b5eea4e7193db06e809d571ba3c7d27c9bcc0a67a072b422a70a96a76f2c` (153),
`pack_allowlist.txt`
`7595d5f0a6000f1e3daf929d25ca089ab0811707aba10567efe49902e01418cc`
(2,200 lines), `seal_check.ps1`
`34c460de8a97d504b260d199a300fc872cbd0504cc4d68599247e11a0ebbaaa8` (75),
`qa.ps1` `e4dfdc0cb0e16cb9ebd8f4fb706f8af357b8ead8cae61aeca6dd323c9cc84cbe`,
`export_presets.cfg`
`b2e67ac3591ff02d0a6e7b7feb54974cdb14d0bb037be83f2b8ae57a53eda63c` (31),
workflow `21799015cf982abf6112f33335a598600a05cdb14aeffc547956894350d242d4`
(466 lines). All equal to the 11.74/428 audit values.

Since the 11.74 stamp `85e0091`: `git log --oneline 85e0091..88ac8ed` =
**25 commits**, all hashes equal to the 431 table;
`git diff --shortstat 85e0091..88ac8ed -- godot/` = **13 files, 362+/115−**.
Own `git diff --numstat`: `VERSION` 1/1, `project.godot` 1/1,
`tests/cinematic_smoke.gd` 25/4, `tests/quest_campaign_smoke.gd` 77/12,
`qa_404_story_protection.gd` 12/29, `qa_406_story_gaps.gd` 12/29,
`qa_408_parked_clip_guard.gd` 12/29, new `qa_429_hint_prompt.gd` 161/0 + `.uid`
1/0, `qa_complete_campaign.gd` **15/4**, `qa_playthrough_a.gd` **30/4**,
`run_suite.sh` 4/0, `world/meadow.gd` 11/2. Only `world/meadow.gd` is a game
runtime file. `git show 6af014e:godot/VERSION` = `godot-alpha.11.74`.

No `godot-alpha.11.75` tag exists locally or on the remote
(`git ls-remote --tags origin` has no `11.7x` Godot tag), so no publish
happened.

### GitHub runs

`gh run view 50429043995`: event `push`, head `88ac8ed…`, attempt 1,
conclusion `success`, created 2026-12-19T02:02:21Z, updated 02:11:08Z,
workflow `Godot Windows playtest`. Jobs: `Read Godot version` success
(02:02:33–02:03:02Z); `windows-preview` success 02:03:08–02:11:07Z with steps
1–9 all success (`Import, smoke test and export`, `Guard the exported pack
against stray and QA files`, `Package credits, licences and SHA256SUMS beside
the EXE`, `Cinematic skip and completion`, `Speech-guard probes`,
`actions/upload-artifact@v4`); `android-preview` skipped;
`adventure-alpha-release` skipped. `gh run list --commit 88ac8ed…` shows only
that one run; `--commit 2a37436…` shows none (docs-only commit, `godot/**`
untouched). Ordinary push only.

## 2. Gate `build/qa/431`

`godot/build/qa/431/suite-summary.txt` (169 bytes, sha256 `60c1a5da…`, mtime
02:28:12 UTC):

```
suite run 2026-12-19 02:28:12 UTC
commit=88ac8ed2eb7877a13a4ab657b48ae034ea882c9a
tree=clean
entries=80
pass-lines=3542
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Own recount: 80 `*.log` files, 3,542 `^PASS` lines, 0 `^FAIL` lines;
`work/suite-console.log` (8,183 bytes, 134 lines, sha256 `cfb6329b…`) has 80
`ok` lines, 0 `FAIL` lines, ends `SUITE PASSED`, `SUITE_EXIT=0`. The only
failure text is the expected loud-crash fixture in `guard_fixture.log`
(2 `ERROR: FAIL` lines). Per-test `^PASS`/`^FAIL`:

| log | result |
| --- | --- |
| `version_stamp.log` | 9 / 0; `Version stamp smoke: 0 failure(s)` |
| `hint_prompt.log` | 19 / 0; `QA qa_429_hint_prompt: 19 check(s), 0 failure(s), 4 s` |
| `game_feel.log` | 43 / 0; `Game feel smoke: 0 failure(s)` |
| `reachability.log` | 128 / 0; `QA qa_327_reach: 128 check(s), 0 failure(s), 215 s` |
| `voice_channel.log` | 8 / 0; `QA qa_voice_channel: 8 check(s), 0 failure(s), 17 s` |
| `quest_campaign.log` | 214 / 0; `Quest campaign smoke: 0 failure(s)` |
| `slice.log` | 20 / 0; `Slice smoke: 0 failure(s)` |

Times (UTC): first log `slice.log` 02:04:05, last log `quest_campaign.log`
02:28:11, `suite-summary.txt` 02:28:12, build transcript start
02:28:29, end 02:29:27; stamp commit 02:02:18. The gate ran on a clean tree
after the stamp and before the export. I did **not** rerun the full suite
(this audit; the gate was already green on `88ac8ed` and its logs are
consistent); my own runs are the two standalone probes (§8), the seal/zip
checks, the pack parse, the three packed boots and the rebuild.

## 3. Guarded export evidence

`godot/build/qa/431/work/build-console.log` (the sealed `logs/build.log`,
1,895 bytes, 32 lines, sha256
`7134e60abc6c62cbac2a8a8d4369863816254e79dfd44752d322ac10c47e96bf`) shows:

```
Host Application: ...powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/build.ps1 -Gate build/qa/431 -Out build/windows-11.75-final -Transcript build/qa/431-build-console.log
gate  ...\godot\build\qa\431\suite-summary.txt
      commit=88ac8ed2eb7877a13a4ab657b48ae034ea882c9a exit=0 fail-lines=0 tree=clean
      head=88ac8ed2eb7877a13a4ab657b48ae034ea882c9a
GATE OK  commit=88ac8ed2eb7877a13a4ab657b48ae034ea882c9a entries=80 pass-lines=3542 fail-lines=0 exit=0 tree=clean
Exporting ...\windows-11.75-final\StarlightHollow.export-25056.exe
Built ...\windows-11.75-final\StarlightHollow.exe (211,765,320 bytes) godot-alpha.11.75
Credits: ASSET_CREDITS.md (13,315 bytes), RUNTIME_CREDITS.md (58,616 bytes), licenses/ (7 file(s))
SHA256SUMS 11 line(s), all verified: ASSET_CREDITS.md, BUILD.txt, licenses/Apache-2.0.txt, licenses/CC0-1.0.txt, licenses/LICENSE-DejaVu.txt, licenses/MIT-Godot.txt, licenses/MIT-StarlightHollow.txt, licenses/OFL-Fredoka.txt, licenses/OFL-Nunito.txt, RUNTIME_CREDITS.md, StarlightHollow.exe
```

Transcript start 20261218182829, end 20261218182927 local (UTC−8) = 02:28:29
to 02:29:27 UTC. `work/build-stdout.log` 292,065 bytes, 2,225 lines, sha256
`61ec1cfd…`; lines 2220–2223:

```
pack  ...\windows-11.75-final\StarlightHollow.export-25056.exe
      entries=2200 allowlist=2200 unexpected=0 missing=0 forbidden=0
PACK OK  entries=2200 allowlisted=2200 unexpected=0 missing=0 forbidden=0
Built ...\windows-11.75-final\StarlightHollow.exe (211,765,320 bytes) godot-alpha.11.75
```

`work/build-stderr.log` 11,128 bytes, 102 lines, sha256 `97b54b4b…`: 44
`WARNING: UID duplicate detected`, 2 `WARNING: Invalid version number
"godot-alpha.11.75"`, 2 `Unable to open Android 'build-tools' directory.`
notices, 0 lines starting `ERROR` (same counts as 11.74).

My own `check_pack.ps1` runs (`432/pack-check-seal.txt`,
`432/pack-check-fresh-zip.txt`): on the sealed EXE **exit 0**,
`entries=2200 allowlist=2200 unexpected=0 missing=0 forbidden=0`,
`PACK OK  entries=2200 allowlisted=2200 unexpected=0 missing=0 forbidden=0`;
same on the EXE from my fresh zip extract, exit 0.

`BUILD.txt` content: `godot-alpha.11.75` / `StarlightHollow.exe` /
`211765320 bytes` / `2026-12-19 02:29 UTC`; 75 bytes, sha256
`a1a04ca72f431a8b8e96bf8bcfdbc9e201d9177959e1b47318d9e3c557021ca4`.

## 4. Seal and zip

Own hashes and sizes:

| file | bytes | sha256 |
|---|---:|---|
| `StarlightHollow.exe` | 211,765,320 | `cc7d9a6082a026347dde03517bb447a5dc46f63b3a45350f686951b3217daa3c` |
| `BUILD.txt` | 75 | `a1a04ca7…` |
| `SHA256SUMS` | 1,645 | `10433265384bc9ab788c93760dcf890143284b42c2f6b92568f1b09b3482046f` |
| `StarlightHollow-ally-11.75.zip` | 135,674,208 | `7853cd63ec63e4c76c745daa4d5eb4baa82cf15c3744b3e2f04e27d3531eeb1d` |

- Seal folder: **20 files**; the 20 rows of the 431 §5 table were checked row
  by row against disk (`432/seal-files-before.txt`): 0 mismatches.
- `SHA256SUMS` 19 lines, 1,645 bytes; `sha256sum -c SHA256SUMS` in place
  **19/19 OK** exit 0 (`432/sha-inplace.txt`).
- `seal_check.ps1 -Seal godot/build/windows-11.75-final`: **exit 0**,
  `headless.log lines: ERROR=0 SCRIPT ERROR=0`, `build.log lines: GATE
  OK=1 Built=1`, `logs/suite-summary.txt exit=0`, `SEAL LOGS OK`
  (`432/seal-check-seal.txt`).
- Fresh zip extract with .NET `ZipFile.ExtractToDirectory` to
  `432/fresh-zip` (deleted after): 20 files, entries 20, backslashes 0,
  directory entries 0; `sha256sum -c` **19/19 OK** exit 0; `seal_check` exit
  0; `cmp` EXE identical to the seal; all 2,200 pack entries in the extracted
  EXE equal the seal (`fresh_zip_entries_differing_from_seal=0`). The zip
  entry name list is identical to 11.74 (`names-74.txt` vs `names-75.txt`
  diff empty, 20 each); sizes differ only for `logs/headless.log`
  (11,704 → 11,706) and `StarlightHollow.exe` (211,765,032 → 211,765,320),
  as expected.
- Seal vs 11.74 seal per file: 12 of 20 hashes identical (credits, 7
  licences, START-HERE, DEVELOPER-CONSOLE, PORTABLE-SAVES, RUNTIME_CREDITS
  ... measured: `same_count=12`), 8 differ (`BUILD.txt`, `SHA256SUMS`, EXE,
  5 logs).
- `431` gate logs, sealed logs and sources: sealed `logs/build.log` `cmp`-equal
  to `431/work/build-console.log`; `logs/suite-summary.txt` equal to
  `431/suite-summary.txt`; the 3 sealed boot logs equal to `431/boot/*` logs.
- `godot/godot` is absent; `410-work/stray-godot-tree` still has 66 files.

### 11.75 and 11.74 untouched after the audit

`432/worker-before.txt` (zip, sealed EXE, sealed `SHA256SUMS` recorded at
audit start): `sha256sum -c` 3/3 OK after all my work. 11.74:
`sha256sum -c 431/work/baseline-11.74.txt` 9/9 OK (zip `fe7db10c…`
135,673,805 B, seal `SHA256SUMS` `68e0fb4a…`, EXE `d93a00a3…`, `BUILD.txt`,
5 logs); 11.74 seal `sha256sum -c` 19/19 OK. Recomputing 11.40–11.74 ally
zips and 11.70–11.74 seal `SHA256SUMS` (`432/older-now.txt`, 40 lines) and
diffing against `431/work/baseline-older.txt` and `older-after.txt`: both
diffs empty. 11.74 zip and 11.73 zip `2c750eb0…` match the 415 audit
values. The desktop was not touched.

## 5. Own pack listing 11.74 vs 11.75

Own parser `432/tools/pack432.ts` (deleted after use; output `432/pack.txt`)
run on the sealed 11.74 EXE, the sealed 11.75 EXE and my fresh zip extract.

| field | 11.74 | 11.75 |
|---|---:|---:|
| EXE bytes | 211,765,032 | 211,765,320 |
| sha256 | `d93a00a3…` | `cc7d9a60…` |
| `GDPC` at | 109,175,808 | 109,175,808 |
| len−12−pckSize | 109,175,808 | 109,175,808 |
| format / engine / flags | 4 / 4.7.2 / 2 | 4 / 4.7.2 / 2 |
| file base | 109,175,920 | 109,175,920 |
| directory start | 211,526,240 | 211,526,528 |
| directory end (len−12) | 211,765,020 | 211,765,308 |
| footer size | 102,589,212 | 102,589,500 |
| entries | 2,200 | 2,200 |
| stored-MD5 mismatches / out of bounds | 0 / 0 | 0 / 0 |
| directory tail after last record | 0 | 0 |

**0 entries added, 0 removed**, same entry order (`same_order=true`);
**4 of 2,200 entries differ in content** (byte-for-byte compare of all
2,200 payloads: `entries_with_different_bytes=4`), plus 169 other entries
shifted offset after `world/meadow.gdc` grew (same bytes):

| entry | 11.74 | 11.75 | measured difference |
| --- | --- | --- | --- |
| `project.binary` | 12,259 B, off 102,338,048, md5 `8b4ddf81…`, sha256 `085174e9…` | 12,259 B, off 102,338,336, md5 `bf99043f…`, sha256 `6fa90b72…` | 1 byte at offset 121; the single version string at offset 105 reads `godot-alpha.11.74` → `godot-alpha.11.75` (context hex bytes `312e3734` → `312e3735`) |
| `world/meadow.gdc` | 108,348 B, off 99,677,984, md5 `4887d81f…`, sha256 `11f55bf4…` | 108,634 B, same off, md5 `b38f4bdf…`, sha256 `bc1f014e…` | +286 B; 107,815 differing bytes span 8..108347 (and 286 extra bytes) |
| `.godot/global_script_class_cache.cfg` | 13,576 B, md5 `b1ecbed5…`, sha256 `8cbc621c…` | 13,576 B, md5 `3f8a46a3…`, sha256 `847edc09…` | 439 differing bytes span 13121..13567; class order `PaperSail, WindPuff, Explorer` → `WindPuff, Explorer, PaperSail`; 8 differing lines, sorted lines equal; UID cache order `paper_sail, wind_puff, explorer` → `wind_puff, explorer, paper_sail` |
| `.godot/uid_cache.bin` | 69,583 B, md5 `fe3e1dff…`, sha256 `cd51ee74…` | 69,583 B, md5 `c1638e2f…`, sha256 `d290b19f…` | 88 differing bytes span 69472..69579 |

Unchanged byte-for-byte: `world/adventure/found_secret.gdc` (7,488 B, md5
`5ea6a862…`, sha256 `21b70889…`, new offset 100,340,384),
`world/qa_first_five.gdc` (45,604 B, md5 `ebc9761b…`, sha256 `acad22d2…`),
and 2,196 others. Entry classes both sides: 999 `.godot`, 996 `assets`, 7
`licenses`, 7 `player`, 1 `project.binary`, 8 `ui`, 182 `world`. 0 entries
under `tests/`, `tools/` or `qa_####` (0 matches for `qa_300`–`qa_499`
names); 0 stray entries (`godot/`, `build/`, `qa/`, `screenshots`,
`probe386`); **0** entries named `qa_402/404/406/408/401/429`; the same 22
`world/qa_*` entries as 11.74 = 11 harness/benchmark scripts as `.gd.remap` +
`.gdc`. The only two entries with `probe` in the name are the game script
`world/ground_probe.gd.remap` and `.gdc`, identical in both packs.

No claim is made here or in 431 that the EXE can be rebuilt from a fresh
clone with CRLF text or a fresh `.godot` cache; §6 covers the clean-tree
rebuild only.

## 6. Independent rebuild from the stamp tree

`git diff 88ac8ed..HEAD -- godot/` is empty, so the working tree's `godot/`
equals the stamp commit `88ac8ed`. From the clean tree at HEAD (`git status`
empty) I ran, with `.toolchain/Godot_v4.7.2-stable_win64_console.exe`:

1. `--headless --path godot --import` → exit 0 (log `432/rebuild-import.log`).
2. `--headless --path godot --export-release "Windows Desktop"
   build/qa/432/rebuild/StarlightHollow.exe` → exit 0, 02:49:12–02:49:43 UTC
   (log `432/rebuild-export.log`, 0 `ERROR` lines, 22 UID warnings, 2
   invalid-version warnings). Output in the gitignored audit folder;
   `git status` stayed clean.

Note on the export path: my first attempt passed
`godot/build/qa/432/rebuild/StarlightHollow.exe` from the repo root; Godot
resolved it against the `--path godot` project folder and failed with
`ERROR: Prepare Template: The given export path doesn't exist.` (exit 1, log
kept as `432/rebuild-export-fail-path.log`, no output written). The
project-relative path `build/qa/432/rebuild/StarlightHollow.exe` worked.

Result: **211,765,320 bytes, sha256
`cc7d9a6082a026347dde03517bb447a5dc46f63b3a45350f686951b3217daa3c`** —
**byte-identical to the sealed 11.75 EXE**. Own `diff432.ts` (output
`432/diff-rebuild.txt`): `raw differing ranges=0`, `entries differing=0`,
`only_in_ref=0 only_in_test=0`, 2,200 entries both, same
`g=109,175,808`, `dirStart=211,526,528`, `dirEnd=211,765,308`. The rebuild
output folder was deleted after the comparison. This closes the rebuild gap
431 §10 left open. (The clean-tree rebuild caveat from the 415 audit still
applies to fresh `git archive` copies with CRLF text and fresh `.godot`
caches; that was not retested here.)

## 7. Own packed boots of the sealed EXE

Script `432/tools/boot432.ps1` (same flags as 415); sealed
`godot/build/windows-11.75-final/StarlightHollow.exe` with `--qa-out` and a
throwaway `--data-root` under `432/boot/<mode>/`, so the seal was not written
to. One pass, all three exit 0. Stills and data folders were deleted after
sizes were recorded (log `432/boot-measured.txt`).

| boot | exit | checks | version | renderer / adapter | window | ERROR / SCRIPT ERROR / WARNING in stdout | stderr | log |
|---|---:|---|---|---|---|---|---|---|
| headless (`--headless --qa-build-170 --qa-no-focus-pause --audio-driver Dummy`) | 0 | 37 / 0 failures | `godot-alpha.11.75` | `forward_plus`, adapter blank | `(0, 0)` | 0 / 0 / 0 | **133 B** | 11,704 B |
| window (`--qa-build-170 --resolution 1920x1080 --qa-no-focus-pause --audio-driver Dummy`) | 0 | 38 / 0 failures | `godot-alpha.11.75` | D3D12 12_0 Forward+, `AMD Radeon Graphics` (window 1920×1050) | `(1920, 1050)` | 0 / 0 / 0 | 0 B | 13,981 B |
| GL fallback (`--qa-start294 --qa-tag=gl --resolution 1920x1080 --qa-no-focus-pause --audio-driver Dummy --rendering-method gl_compatibility --rendering-driver opengl3`) | 0 | boot-and-picture harness (no PASS/FAIL lines) | not printed in this log; engine header `Godot Engine v4.7.2.stable.official.ed1daf0bf` | `OpenGL API 3.3.0 Core Profile Context 26.20.15.14.261022 - Compatibility - Using Device: ATI Technologies Inc. - AMD Radeon Graphics` | 1920×1050 | 0 / 0 / 0 | 0 B | 3,589 B |

Measured fields:

- Headless: `BUILD170_EXPORT engine=4.7.2-stable (official)
  version=godot-alpha.11.75 renderer=forward_plus ...`; `ok=true checks=37
  failures=0`; `falls_build_ms=822`; no stills. Stderr: `WARNING: 6 ObjectDB
  instances were leaked at exit (run with --verbose for details).` +
  `at: cleanup (core/object/object.cpp:2536)` — no `ERROR` line.
- Window: `START294 on stage=handover`; `D3D12 12_0 - Forward+ - Using Device
  #0: AMD - AMD Radeon Graphics`; `BUILD170_EXPORT ok=true checks=38
  failures=0`; `falls_build_ms=1212`; 9 stills in `boot/w/` (recorded then
  deleted): 170-01 1,753,539; 170-02 1,748,135; 170-03 1,764,584; 170-04
  1,845,525; 170-05 1,869,272; 170-06 1,889,170; 170-07 1,776,342; 170-08
  1,660,535; 170-09 1,789,216 (sizes differ from 431's pass, as expected for
  fresh captures).
- GL fallback: `START294 begin tag=gl lum=false window=1920x1050 ready_ms=5585`;
  `first_frame_ms=30961`; `enter_ms=31013`; `control_ms=37806`; `veil_ms=2986`;
  `frames=595`; `mean_dt_ms=62.70`; `worst_dt_ms=25240.83`; `lum_frames=0`;
  `near_black=0`; `START294 end`. Helper outputs before deletion:
  `start-picture.png` 1,458,909 B, `control.png` 1,159,689 B, `gl-dt.csv`
  7,726 B.

**Teardown leak:** this pass saw it on the **headless boot only** (stderr
133 B warning, no `ERROR` line); window and GL stderr 0 B. The 431 pass's
saved logs show 0 B on all three boots (`431/boot/*/stderr.log`), which
matches the 431 record's "no leak line this pass". The leak is intermittent
at shutdown and not fixed (414 pass: window 133 B; 415 pass: headless 133 B;
410 pass: GL 250 B with an `ERROR` line). No performance claim: timings vary
per run (headless 822 ms here vs 979 ms in 431; GL first frame 31.0 s here
vs 34.3 s in 431).

### 431's saved boot logs re-read

`431/boot/h/exit.txt`, `w/exit.txt`, `gl/exit.txt` = `exit=0`; stderr 0 B
each; headless `version=godot-alpha.11.75`, `checks=37 failures=0`,
`falls_build_ms=979`, log 11,706 B; window D3D12 12_0 Forward+,
`version=godot-alpha.11.75`, `checks=38 failures=0`, `falls_build_ms=1278`,
9 `BUILD170_STILL` lines matching the 431 record sizes, log 13,981 B; GL
`START294 begin ... ready_ms=5484`, summary `first_frame_ms=34263
enter_ms=34607 control_ms=42325 veil_ms=3900 frames=435 mean_dt_ms=90.75
worst_dt_ms=28641.80 lum_frames=0 near_black=0`, `START294 end`, log 3,591 B.
All match the 431 record. Not independently checkable: 431's GL helper file
sizes (`start-picture.png`, `control.png`, `gl-dt.csv`) were deleted and are
not in a log.

### Standalone probes (own runs at HEAD `2a37436`, `godot-alpha.11.75`)

Headless, Dummy audio, `--qa-no-focus-pause`, project tree (not the packed
EXE), logs `432/standalone-*.log`:

- `res://tools/qa/qa_429_hint_prompt.gd -- <out>`: **exit 0**, 19 PASS / 0
  FAIL, `QA qa_429_hint_prompt: 19 check(s), 0 failure(s), 4 s`, stderr 0 B.
- `res://tests/version_stamp_smoke.gd`: **exit 0**, 9 PASS / 0 FAIL,
  `Version stamp smoke: 0 failure(s)`, VERSION, `project.godot` and engine all
  `godot-alpha.11.75`, stderr 0 B.

The 431 record's own standalone logs (`431/work/standalone-*.log`) show the
same 19/0 and 9/0; 431 did not save the process exit codes or the 7 s wall
time in a log, so those two details rest on the log summaries and my reruns.

## 8. Looks at the 431 record's claims

Every artifact number in `docs/qa/431-cut-11.75.md` recomputed from disk and
matches:

- history: start `6af014e` = origin, `godot-alpha.11.74`; stamp `88ac8ed`
  only the two version lines; record `2a37436` docs only; 25 commits /
  13 files / 362+/115− since `85e0091`; guard/preset/allowlist/scripts
  unchanged; workflow `21799015…` 466 lines; HEAD = origin, tree clean; no
  tag `godot-alpha.11.75`;
- CI run `50429043995`: push, `88ac8ed`, attempt 1, success, `windows-preview`
  all steps success, Android and release skipped;
- gate: summary fields, commit, tree=clean, 80 logs / 3,542 PASS / 0 FAIL /
  exit 0, console 80 ok / 0 FAIL / `SUITE_EXIT=0`, times 02:04:05–02:28:12
  UTC, key logs (version_stamp 9/0, hint_prompt 19/0, game_feel 43/0,
  reachability 128/0, voice_channel 8/0, quest_campaign 214/0, slice 20/0),
  expected `guard_fixture` crash;
- export: transcript bytes/hash/start/end, `GATE OK`, staged export name
  `StarlightHollow.export-25056.exe`, `entries=2200` / `PACK OK`, stdout
  292,065 B / sha, stderr 11,128 B / 102 lines / sha and counts, `BUILD.txt`
  75 B / sha / content, EXE 211,765,320 B / sha;
- seal: 20 files, all 20 table rows, `SHA256SUMS` 19 lines / 1,645 B /
  `10433265…`, 19/19 OK in place, `seal_check` exit 0; my own fresh zip
  extract reproduces 20 files / 19/19 OK / `seal_check` exit 0 / EXE `cmp`
  identical; sealed logs equal their sources; credits and licences
  byte-identical to 11.74;
- zip: 135,674,208 B / `7853cd63…`, 20 entries, 0 backslashes, 0 dir
  entries, same 20 names as 11.74, sizes differ only for `headless.log` and
  the EXE;
- older builds: 11.74 baseline 9/9 OK, 11.74 seal 19/19 OK, 40-line older
  baseline identical (11.40–11.74 zips, 11.70–11.74 seal sums), 11.72/11.73
  zip hashes match 415; stray copy 66 files; `godot/godot` absent;
- pack: 2,200 both, 0 added/removed, 4 changed entries with the exact sizes,
  md5/sha values, differing-byte counts and spans, version string at offset
  105 / differing byte 121, cache orders and classes, 22 `qa_*` entries,
  0 test/probe/tool/stray entries, 0 names `qa_402/404/406/408/401/429`;
- boots: 431's own logs match its table and measured fields; my own boots
  confirm exit 0 / 37/0 / 38/0 / GL to `START294 end` at
  `godot-alpha.11.75`.

**Corrections applied to `docs/qa/431-cut-11.75.md` (docs only, dated note
in its §10):**

1. Opening line: "The suite still has 80 entries (77 + `hint_prompt`)" →
   "(79 + `hint_prompt`)". `run_suite.sh` had 79 entries before `827dd10`
   (425 record) and 80 at HEAD (`hint_prompt` added at line 93).
2. §1: `qa_complete_campaign.gd` "+19/−5" → "+15/−4"; `qa_playthrough_a.gd`
   "+34/−5" → "+30/−4". The record used the `git diff --stat` change totals
   (19 and 34) as insertions; `--numstat` is 15/4 and 30/4. The overall
   "13 files, 362+/115−" is correct.
3. §1: "No tool outside `tools/qa/` is packed." → "No tool or probe
   (including anything under `tools/qa/`) is packed." The pack has 0
   `tools/` entries; `tools/*` is excluded by the preset.
4. §7 wording: `probe_name_entries=0` refers to the listed
   `qa_402/404/406/408/401/429` names; the two entries with `probe` in the
   name are the game script `world/ground_probe.gd.remap` / `.gdc`, the same
   in both packs.

**False:** no artifact, hash, count or behaviour claim in the 431 record is
false. The corrections are the three numeric/wording slips above.

## 9. Proven, claimed, false, open

**Proven by this audit (own commands, hashes, parses, rebuild, boots):**

- Scope: stamp `88ac8ed` only the two version lines; record `2a37436` docs
  only; `6af014e..HEAD` only `VERSION`, `project.godot`, docs; guard scripts,
  presets, allowlist, `seal_check.ps1`, `qa.ps1`, workflow unchanged since
  11.74 (workflow since 427); HEAD = origin = `2a37436`; tree clean; no
  11.75 tag; CI run `50429043995` green with Android and release skipped.
- Seal: 20 files, 19/19 `sha256sum -c`, `seal_check` exit 0, all 20 table
  rows match, 12 files identical to 11.74 (credits and licences included).
- Zip: `7853cd63…` 135,674,208 B, 20 entries, 0 backslashes, 0 dir entries,
  same entry names as 11.74; fresh extract 20 files, 19/19 OK, `seal_check`
  exit 0, EXE identical, all 2,200 pack entries equal the seal.
- `check_pack.ps1` on the sealed EXE and fresh-extract EXE: exit 0,
  `entries=2200 allowlist=2200 unexpected=0 missing=0 forbidden=0`, `PACK OK`.
- Pack 11.74 → 11.75: 2,200 both, 0 added/removed, 4 content changes
  (`project.binary` 1 byte at 121, `world/meadow.gdc` +286 B, the two `.godot`
  caches rotated), 169 offset-only shifts, all other 2,196 entries
  byte-identical, 0 bad MD5, 0 stray/test/tool entries.
- Rebuild from the clean tree at HEAD (= stamp `godot/`): **byte-identical**
  EXE `cc7d9a60…`, 0 raw differing ranges, 0 differing entries.
- My packed boots of the sealed EXE: all exit 0; headless 37/0 at
  `godot-alpha.11.75` (stderr 133 B leak warning, no `ERROR` line); window
  D3D12 Forward+ 1920×1050 38/0 with 9 stills (stderr 0 B); GL fallback to
  `START294 end` (stderr 0 B).
- Standalone at HEAD: `qa_429_hint_prompt` exit 0 19/0; `version_stamp_smoke`
  exit 0 9/0 at `godot-alpha.11.75`.
- 11.75 zip/seal unchanged after the audit; 11.74 and older seals/zips
  unchanged; quota: `godot/godot` absent, stray copy 66 files.

**Claimed by 431 and confirmed:** every artifact claim listed in §8; its
"not proven" list is accurate (no playtest, Dummy audio, QA-flag boots, no
visual review, no per-frame perf, guard limits unchanged, no Android, no
release).

**Not independently checkable from disk:** that the gate and guarded export
each ran in one attempt with no discarded run (one complete consistent set
of logs and timestamps); 431's deleted GL helper files and its 7 s standalone
wall time; that 431's baseline files were written before the cut (their
contents match today's hashes).

**Still open (none fixed here):**

- Intermittent shutdown teardown leak (this pass: headless only, stderr
  133 B `WARNING: 6 ObjectDB instances were leaked at exit`, no `ERROR`
  line; 431 pass: none). Not fixed.
- `godot/releases/godot-alpha.11.75.md` is missing, and earlier release
  notes after `godot-alpha.11.3.md` are still absent (27 files in
  `godot/releases/`, newest `godot-alpha.11.3.md`). Needed before any release
  job.
- Guard limits unchanged: `check_pack.ps1` checks entry names only;
  allowlist and hard-coded 4.7.2 header need maintenance; Android unguarded.
- No playtest/controller/touch/ROG Ally, Dummy audio, QA-flag boots, no
  plain double-click launch, stills not visually reviewed, no per-frame
  performance numbers for 11.75, no Android export, no release publish.
- 11.75 has not been copied to the desktop (not touched by this audit).

## 10. Next

1. Copy `godot/build/windows-11.75-final/` (or the ally zip) to the desktop
   for the son, per the owner's plan; leave 11.74 as the fallback.
2. Before any release job: write `godot/releases/godot-alpha.11.75.md` and the
   earlier missing release notes (11.4+ through 11.3), then publish in
   January through the workflow.
3. Keep the next cut on the same guarded path; the clean-tree rebuild was
   byte-identical this time.

## 11. Files changed by this audit

- `docs/qa/432-audit.md` (new) — this audit.
- `docs/qa/431-cut-11.75.md` — docs-only corrections (§1, §7, opening line)
  and a dated audit note in §10.
- `HANDOFF.md`, `MISSION_STATE.md` — 432 audit checkpoint entries.
- Ignored output only: `godot/build/qa/432/` — `boot/h|w|gl/` logs + stderr +
  exit files, `boot-console.txt`, `boot-measured.txt`, `extract.txt`,
  `names-74.txt`, `names-75.txt`, `sizes-74.txt`, `sizes-75.txt`,
  `pack.txt`, `pack-check-seal.txt`, `pack-check-fresh-zip.txt`,
  `diff-rebuild.txt`, `seal-check-seal.txt`, `seal-check-fresh-zip.txt`,
  `seal-files-before.txt`, `seal74-hashes.txt`, `seal75-hashes.txt`,
  `sha-inplace.txt`, `sha-fresh-zip.txt`, `older-now.txt`, `worker-before.txt`,
  `rebuild-import.log`, `rebuild-export.log`, `rebuild-export-fail-path.log`,
  `standalone-*.log`. Deleted after use: `432/fresh-zip/`, `432/rebuild/`,
  `432/tools/`, boot stills/CSV/data. No runtime, test, probe, preset, guard,
  allowlist, version, seal or zip file was changed.
