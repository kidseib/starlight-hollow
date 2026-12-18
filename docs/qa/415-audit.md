# 415 — full independent audit of build 11.74 and its cut record

**Verdict: PASS.** Every number, hash, file, pack entry and behaviour claimed
in `docs/qa/414-cut-11.74.md` was re-measured from disk and matches. No
numeric claim is false and no wording correction was needed. An independent
rebuild from the clean stamp tree `85e0091` (import then `--export-release
"Windows Desktop"`) produced a **byte-identical** EXE (`d93a00a3…`, raw diff
0), closing the "no independent rebuild yet" gap the 414 record listed. A
temp scratch copy from `git archive 85e0091` is **not** byte-identical, and
§6 shows exactly why: `git archive` writes CRLF text files and a fresh
import rebuilds `.godot` scene/class caches; the difference is not the
version byte or timestamps. Own packed boots all exited 0; the intermittent
teardown leak showed on the headless boot this pass (stderr 133 B warning,
no `ERROR` line). Docs-only: an audit note was appended to 414 §10; no seal,
zip, preset, script, allowlist, runtime or test file was changed.

Audit-only output is in the gitignored `godot/build/qa/415-audit/`
(`tools/pack415.ts`, `tools/diff415.ts`, `tools/boot415.ps1`, `fresh-seal/`,
`fresh-zip/`, `rebuild-real/`, `rebuild-scratch/`, `rebuild-scratch-lf/`,
`boot/{h,w,gl}/`, `pack.txt`, `diff-rebuild-*.txt`, `seal-check-*.txt`).

## 1. Scope and history `fddeda9..HEAD`

Start HEAD = `origin/godot-development` =
`a90b774fbd5e2b0eda6f8c05142f8ee9a7c017ca`, tree clean, version
`godot-alpha.11.74`. `git log fddeda9..HEAD` has exactly **2 commits**:

| commit | time (PST, UTC−8) | change |
| --- | --- | --- |
| `85e0091ca4d46ad4f941ff4a7081a43f52955dc7` | 18 Dec 11:02:16 (19:02:16 UTC) | `414: stamp godot-alpha.11.74` — `godot/VERSION` 1+/1− and `godot/project.godot` line 6 1+/1− only (`godot-alpha.11.73` → `godot-alpha.11.74`); nothing else |
| `a90b774fbd5e2b0eda6f8c05142f8ee9a7c017ca` | 18 Dec 11:30:24 (19:30:24 UTC) | `414: record 11.74 cut and seal` — docs only: `docs/qa/414-cut-11.74.md` 391+, `HANDOFF.md` 2+, `MISSION_STATE.md` 3+/1− |

`git diff fddeda9..HEAD --name-only` lists exactly 5 paths: `godot/VERSION`,
`godot/project.godot`, `HANDOFF.md`, `MISSION_STATE.md`,
`docs/qa/414-cut-11.74.md`. `git diff 85e0091..HEAD -- godot/` is empty; no
other game, runtime, test, probe, preset, guard or allowlist file changed
(`git diff --name-only fddeda9..HEAD -- godot/tools/qa/windows/build.ps1
godot/tools/qa/windows/check_pack.ps1 godot/tools/qa/windows/pack_allowlist.txt
godot/tools/qa/windows/qa.ps1 godot/tools/qa/run_suite.sh
godot/export_presets.cfg` is empty). 0 seal or zip paths are tracked;
`git status --porcelain` is empty.

Hashes on HEAD match the 412/413 values: `build.ps1`
`29d4c0e7323e962b02c76412fff4c3e87d30e046ff9f01a1542ac4b0fd59b68f`,
`check_pack.ps1`
`b387b5eea4e7193db06e809d571ba3c7d27c9bcc0a67a072b422a70a96a76f2c`,
`pack_allowlist.txt`
`7595d5f0a6000f1e3daf929d25ca089ab0811707aba10567efe49902e01418cc`,
`export_presets.cfg`
`b2e67ac3591ff02d0a6e7b7feb54974cdb14d0bb037be83f2b8ae57a53eda63c`.
`godot/VERSION` reads `godot-alpha.11.74`; `godot/project.godot` line 6 reads
`config/version="godot-alpha.11.74"`. Since the 11.73 stamp `94795d5`,
`git diff --shortstat 94795d5..85e0091` = **14 files, 3,892+/5−** (the 6
commits 410 record … 414 stamp), as the 414 record states. `godot/releases/`,
`godot/licenses/`, `docs/ASSET_CREDITS.md` and `godot/ASSET_CREDITS.md` are
unchanged since `fddeda9`.

## 2. Gate `build/qa/414`

`godot/build/qa/414/suite-summary.txt` (mtime 11:24:03 PST = 19:24:03 UTC):

```
suite run 2026-12-18 19:24:03 UTC
commit=85e0091ca4d46ad4f941ff4a7081a43f52955dc7
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Own recount: 76 `*.log` files, 3,461 `^PASS` lines, 0 `^FAIL` lines;
`414-console.log` has 76 `ok` lines, 0 `FAIL` lines, ends `SUITE PASSED`,
`SUITE_EXIT=0`. The only failure text is the expected loud-crash fixture in
`guard_fixture.log` lines 55 and 62 (`ERROR: FAIL: ...` for
`qa_360_fixture_unguarded`).

- **No check weakened or skipped:** the 76 log names are identical to the
  audited `build/qa/413` gate; per-test `^PASS` counts are identical for all
  76 tests between 413 and 414 (3,461 each); `qa.ps1` and `run_suite.sh` are
  unchanged since `fddeda9`. The gate folder holds the 76 logs,
  `suite-summary.txt`, `boot/`, `extract-seal/`, `extract-zip/` and the two
  extract sha logs; sealed `logs/suite-summary.txt` and all three sealed boot
  logs are `cmp`-identical to the gate/boot sources.
- **Key logs:** `version_stamp.log` 9 PASS / 0 FAIL at `godot-alpha.11.74`
  (`VERSION` and `project.godot` and the running engine all agree on
  `godot-alpha.11.74`, `Version stamp smoke: 0 failure(s)`); `game_feel` 43/0
  (`Game feel smoke: 0 failure(s)`); `reachability` 128/0 (`REACH327 summary:
  126/126 taken, 0 failures`; `214 s`); `voice_channel` 8/0 (`17 s`);
  `quest_campaign` 214/0 (`Quest campaign smoke: 0 failure(s)`); `slice` 20/0
  (`Slice smoke: 0 failure(s)`).
- **Times:** stamp commit 19:02:16 UTC < first log `slice.log` 19:03:02 UTC
  (11:03:02 PST); last log `quest_campaign.log` 19:24:02 UTC; summary written
  19:24:03 UTC < build transcript start 19:24:21 UTC < transcript end 19:25:13
  UTC < record commit 19:30:24 UTC. The gate ran on the stamp commit, with a
  clean tree, before the export and the record commit.

## 3. Guarded export evidence

`414-build-console.log` (the sealed `logs/build.log`, 1,895 bytes, sha256
`3000451b8c06f11ce83d4f0f23d6d503130fc6b03a18036e93599dccb2c6cfe5`) shows
the real guarded command and gate folder:

```
Host Application: ... build.ps1 -Gate build/qa/414 -Out build/windows-11.74-final -Transcript build/qa/414-build-console.log
gate  ...\godot\build\qa\414\suite-summary.txt
      commit=85e0091ca4d46ad4f941ff4a7081a43f52955dc7 exit=0 fail-lines=0 tree=clean
      head=85e0091ca4d46ad4f941ff4a7081a43f52955dc7
GATE OK  commit=85e0091ca4d46ad4f941ff4a7081a43f52955dc7 entries=76 pass-lines=3461 fail-lines=0 exit=0 tree=clean
Exporting ...\windows-11.74-final\StarlightHollow.export-16140.exe
Built ...\windows-11.74-final\StarlightHollow.exe (211,765,032 bytes) godot-alpha.11.74
```

`414-build-stdout.log` (292,065 bytes, sha256
`0339d2fe95681a631cadd3948cde3c5f63e127f527bcb82b6927dc33c8ab1e`) also
shows the guard run on the real repo:

```
pack  ...\windows-11.74-final\StarlightHollow.export-16140.exe
      entries=2200 allowlist=2200 unexpected=0 missing=0 forbidden=0
PACK OK  entries=2200 allowlisted=2200 unexpected=0 missing=0 forbidden=0
```

Both Assert-Gate and `check_pack.ps1` ran; the gate folder used was
`build/qa/414`; `Assert-Gate`, `check_pack.ps1`, `pack_allowlist.txt` and
both export presets are unchanged since `fddeda9` (hashes in §1).
`414-build-stderr.log` (10,742 bytes, 98 lines, sha256
`ad2a8aa31b52539bff2f9fd507d7f9bc7fcb5a14382ea9a87525075294436dd5`): 44
`WARNING: UID duplicate detected` lines (all 44 pair `res://build/qa/...`
paths, 0 other), 2 `WARNING: Invalid version number "godot-alpha.11.74"`
lines, 2 `Unable to open Android 'build-tools' directory.` notices, 0
`ERROR` lines. Transcript start 20261218112421, end 20261218112513, as
recorded.

## 4. Seal and zip

Own hashes and sizes (all match the 414 record):

| file | bytes | sha256 |
|---|---:|---|
| `StarlightHollow.exe` | 211,765,032 | `d93a00a3abb1ee9aaa80751fcbf52b782d92853711a8323b0a9c8c128794c05e` |
| `BUILD.txt` | 75 | `00ce61f5c0c8a4dc3c7f942877fba66d570364f81d1709f60ec1f94d8b1573d2` |
| `SHA256SUMS` | 1,645 | `68e0fb4a11d14aa4d1a997c119b50e28110b20d9aa6cccbfd0c658e76c7520a8` |
| `StarlightHollow-ally-11.74.zip` | 135,673,805 | `fe7db10cfe21dc74c2f3698b5cf7062af2f7d794c1c4d8d94dd859b14ae3a873` |

- `BUILD.txt` content: `godot-alpha.11.74` / `StarlightHollow.exe` /
  `211765032 bytes` / `2026-12-18 19:25 UTC`.
- Seal folder 20 files; all 19 rows of the 414 record's seal table match my
  own recomputed size and sha256 (the full list was printed and compared);
  `SHA256SUMS` is 19 lines, 1,645 bytes, sha256 `68e0fb4a…`;
  `sha256sum -c SHA256SUMS` in place **19/19 OK** exit 0.
- `seal_check.ps1 -Seal godot/build/windows-11.74-final`: **exit 0**,
  `SEAL LOGS OK: headless, windowed, fallback, build console and the gate
  summary are all present`; `headless.log lines: ERROR=0 SCRIPT ERROR=0`;
  `build.log lines: GATE OK=1 Built=1`.
- Fresh copy `415-audit/fresh-seal/`: 20 files, `sha256sum -c` exit 0
  (19/19 OK), `seal_check` exit 0, `cmp` EXE identical to the seal.
- Fresh zip extract `415-audit/fresh-zip/` (.NET `ZipFile.ExtractToDirectory`):
  20 files, 0 mismatches, 0 extra, file set equal to the fresh seal,
  `sha256sum -c` exit 0 (19/19 OK), `seal_check` exit 0, `cmp` EXE identical
  to the seal.
- Zip: 20 entries, **0 backslashes**, 0 directory entries; entries and sizes
  are the same 20 files as the seal (`ASSET_CREDITS.md` 13,315; `BUILD.txt`
  75; `DEVELOPER-CONSOLE.md` 2,995; 7 `licenses/` 1,065–11,358;
  `logs/build.log` 1,895; `logs/gl-fallback.log` 3,591; `logs/headless.log`
  11,704; `logs/suite-summary.txt` 169; `logs/window.log` 13,981;
  `PORTABLE-SAVES.md` 2,663; `RUNTIME_CREDITS.md` 58,616; `SHA256SUMS` 1,645;
  `StarlightHollow.exe` 211,765,032; `START-HERE.txt` 2,219).
- 11.68–11.73 seals and zips unchanged: zip sha256 11.72
  `12bd72e85825…`, 11.73 `2c750eb0bc0e…`, 11.71 `df4fdfa8c89a…`, 11.70
  `c73e5de8b500…`, 11.69 `8d266b08b4b6…`, 11.68 `7384c45ebee5…`; seal
  `SHA256SUMS` sha256 11.73 `5dfaee1474f6…` (19/19 OK exit 0), 11.72
  `1d4467c6b3e1…`, 11.71 `786073a0cdfe…`, 11.70 `bf21e77b27f1…`, 11.69
  `0acecb9730e4…`, 11.68 `fe2f601295f5…` — all equal to the 410/411 values.
- `410-work/stray-godot-tree` still has 66 files; `godot/godot` is absent.

## 5. Own pack listing of 11.73 vs 11.74

Own parser `415-audit/tools/pack415.ts` (output `415-audit/pack.txt`), run on
the sealed EXE and on the fresh seal copy and fresh zip extract. Both sealed
EXEs: 211,765,032 bytes; `GDPC` header at 109,175,808, file base 109,175,920,
directory start 211,526,240, directory end 211,765,020, 12-byte footer;
**2,200 entries** each, 0 stored-MD5 mismatches, 0 entries out of bounds,
directory order identical. All 2,200 entries in the fresh seal and fresh zip
copies are byte-equal to the intact seal EXE (0 differing).

**0 entries added, 0 removed; 1 of 2,200 entries differs:**

| entry | 11.73 | 11.74 | measured difference |
| --- | --- | --- | --- |
| `project.binary` | 12,259 B at offset 102,338,048, md5 `d3ba932e83b13672562c3a6f36bc1352`, sha256 `0af97117e48c684ccc1884f02794d3babc3c7ff1e90c793e452961d2ee662441` | 12,259 B at the same offset, md5 `8b4ddf81473aade8304862a92be94d23`, sha256 `085174e93d5f8e7c222e6d4724bd899ca1e81482c2b1e8a76a5405d2755ecaa4` | **1 byte differs, at entry offset 121**; context `31 31 2e 37 33` → `31 31 2e 37 34` (ASCII `11.73` → `11.74`), surrounded by `.t-alpha.11.7x\0\0\0\x1a…appli`. |

- Byte-for-byte comparison of all 2,200 entry payloads: **1 entry differs**
  (`project.binary`); all 2,199 others are byte-identical, including
  `world/meadow.gdc` (108,348 B, md5 `4887d81f…`, sha256 `11f55bf4…`),
  `world/adventure/found_secret.gdc` (7,488 B, md5 `5ea6a862…`),
  `world/qa_first_five.gdc` (45,604 B, md5 `ebc9761b…`),
  `.godot/global_script_class_cache.cfg` (13,576 B, md5 `b1ecbed5…`, sha256
  `8cbc621c…`) and `.godot/uid_cache.bin` (69,583 B, md5 `fe3e1dff…`, sha256
  `cd51ee74…`). **No cache rotation this cut**: the caches are byte-identical
  to 11.73 (player order `PaperSail, WindPuff, Explorer`, same as 11.73 and
  11.71).
- Raw EXE diff 11.73 vs 11.74 = **17 bytes**: the 1 data byte at 211,514,089
  plus the 16 stored-MD5 bytes of `project.binary` in the directory
  (211,751,484..211,751,499). No other byte of the 211,765,032-byte EXE
  differs.
- Entry classes both sides: 999 `.godot`, 996 `assets`, 7 `licenses`,
  7 `player`, 1 `project.binary`, 8 `ui`, 182 `world`. **0** test, probe or
  tool entries; **0** screenshots or stray-tree entries (`godot/`, `build/`,
  `qa/`, `probe386`); **0** entries named `qa_402/404/406/408/401`; the only
  two `probe` names are the game script `world/ground_probe.gd.remap` and
  `.gdc`; the same **22 `world/qa_*`** entries = 11 harness/benchmark scripts
  as `.gd.remap` + `.gdc` (`qa_170_build`, `qa_219_entry`, `qa_294_start`,
  `qa_benchmark`, `qa_clock`, `qa_draw_groups`, `qa_first_five`,
  `qa_full_campaign`, `qa_hollow_finale`, `qa_move_toys`, `qa_new_beats`).

So the pack is 11.73 plus the version byte, exactly as the 414 record says.
Because all game scripts are byte-identical to sealed 11.73 (audited in 411),
the 402/404/406/408 speech code carried by 11.73 is unchanged in 11.74.

## 6. Independent rebuild from stamp `85e0091`

**Rebuild from the clean stamp tree (byte-identical).** The current working
tree at HEAD `a90b774` has `godot/` identical to the stamp `85e0091` (`git
diff --stat 85e0091 -- godot/` empty; the record commit changed docs only).
From that clean tree I ran
`.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --path godot
--import` (exit 0) and `--headless --path godot --export-release "Windows
Desktop" godot/build/qa/415-audit/rebuild-real/StarlightHollow.exe` (exit 0).
Result: **211,765,032 bytes, sha256
`d93a00a3abb1ee9aaa80751fcbf52b782d92853711a8323b0a9c8c128794c05e`** —
byte-identical to the sealed 11.74 EXE (own `diff415.ts`: 0 raw differing
ranges, 2,200 entries, 0 differing entries). The sealed EXE is therefore
reproducible from the stamp's tracked tree, and the rebuild gap listed in 414
§8 is closed. The build ran in the real repo with its output in the
gitignored audit folder; `git status --porcelain` stayed empty.

**Temp scratch copy from `git archive 85e0091 godot` (differs, cause
measured).** Extracted to `…/Temp/sh415-rebuild` (outside the repo, deleted
after), fresh import exit 0, export exit 0: 211,771,544 bytes, sha256
`4a17c1b7769ce67cfa78bf9a9fb330da43087d7b7bbefd81393f689cdec4e39a`, 2,200
entries with the same names and order. **136 entries differ** from the
sealed EXE: 123 under `.godot` (`.godot/exported/*.scn`, `.godot/imported/*`
scenes, `.godot/global_script_class_cache.cfg`), 7 `licenses/*.txt`, 1
`assets/adventure_voice/preload.txt`, and 5 world entries (`content.json`,
`honey_lines.json`, `cove_sea.gdshader`, `island_hour.gdc`,
`meadow_ground.gdshader`). Every non-`.godot` difference is line endings:
the archive copy has CRLF text files (reference CRLF count 0 vs 20–8,905 in
the scratch copy; e.g. `content.json` 233,976 B → 242,881 B, +8,905 CRLF),
so text assets, a recompiled `.gdc` and sizes shift. `project.binary` is
**not** among the differences (its version byte is still `11.74`), and no
build timestamp is stored in the pack; the difference is not the version
byte or a timestamp.

**Isolating line endings from fresh import.** A second temp scratch copy
of the tracked working-tree files preserved the working LF endings (`git
ls-files -z godot | tar`, outside the repo, deleted after), fresh import
exit 0, export exit 0: 211,761,576 bytes, sha256
`3b183193ae52fe58be61c7b4ce950e41ae9fd4b8f8f738672a6b363ce57ec051`; 2,200
entries, same names; **123 entries differ, all under `.godot`** (exported
and imported scene caches, class-cache order) and none of the licences,
JSON, shaders or scripts. So fresh-import `.godot` cache/scene bytes account
for the `.godot` part, and archive line endings account for the rest.

Cause stated plainly: the sealed EXE is reproducible from the same clean
working tree and `.godot` state (byte-identical), but a freshly extracted
copy is not byte-identical because its text line endings differ (git
`core.autocrlf=true` / `git archive`) and a fresh import rebuilds Godot's
`.godot` scene/class caches. This is a reproducibility caveat, not a version
or game-content difference; the sealed 11.74 EXE is the audited artifact.

## 7. Own packed boots of the sealed EXE

Script `415-audit/tools/boot415.ps1`; sealed
`godot/build/windows-11.74-final/StarlightHollow.exe` with `--qa-out` and a
throwaway `--data-root` under `415-audit/boot/<mode>/`, so the seal was not
written to. One pass, all three exit 0.

| boot | exit | checks | version | renderer / adapter | window | ERROR / SCRIPT ERROR / WARNING in stdout | stderr | log |
|---|---:|---|---|---|---|---|---|---|
| headless (`--headless --qa-build-170 --qa-no-focus-pause --audio-driver Dummy`) | 0 | 37 / 0 failures | `godot-alpha.11.74` | `forward_plus`, adapter blank | `(0, 0)` | 0 / 0 / 0 | **133 B** | 11,716 B |
| window (`--qa-build-170 --resolution 1920x1080 --qa-no-focus-pause --audio-driver Dummy`) | 0 | 38 / 0 failures | `godot-alpha.11.74` | D3D12 12_0 Forward+, `AMD Radeon Graphics` (window 1920×1050) | `(1920, 1050)` | 0 / 0 / 0 | 0 B | 14,047 B |
| GL fallback (`--qa-start294 --qa-tag=gl --resolution 1920x1080 --qa-no-focus-pause --audio-driver Dummy --rendering-method gl_compatibility --rendering-driver opengl3`) | 0 | boot-and-picture harness (no PASS/FAIL lines) | `godot-alpha.11.74` | `OpenGL API 3.3.0 Core Profile Context 26.20.15.14.261022 - Compatibility - Using Device: ATI Technologies Inc. - AMD Radeon Graphics` | 1920×1050 | 0 / 0 / 0 | 0 B | 3,589 B |

Measured fields:

- Headless: `BUILD170_EXPORT engine=4.7.2-stable (official)
  version=godot-alpha.11.74 renderer=forward_plus ...`; `ok=true checks=37
  failures=0`; `falls_build_ms=811`; no stills.
- Window: `START294 on stage=handover`; `BUILD170_EXPORT ok=true checks=38
  failures=0`; `falls_build_ms=1220`; 9 stills in `boot/w/`:
  `170-01-meadow-pads-sign.png` 1,753,998;
  `170-02-meadow-sun-wheel-air.png` 1,748,060;
  `170-03-falls-wide.png` 1,764,032; `170-04-words-dusk.png` 1,845,191;
  `170-05-words-night.png` 1,869,290; `170-06-meadow-arrival.png` 1,889,466;
  `170-07-market-path.png` 1,775,722; `170-08-market-close.png` 1,661,261;
  `170-09-bridge-lantern-lit.png` 1,789,585.
- GL fallback: `START294 begin tag=gl lum=false window=1920x1050` (from log),
  summary `first_frame_ms=27226 enter_ms=27275 control_ms=33759
  veil_ms=2659 frames=726 mean_dt_ms=47.26 worst_dt_ms=22247.64 lum_frames=0
  near_black=0 first_lum_ms=-1 first_lit_ms=-1 first_lit_mean=-1.00`,
  `START294 end`. Helpers in `boot/gl/`: `start-picture.png` 1,458,909 B,
  `control.png` 1,159,839 B, `gl-dt.csv` 9,403 B.

**Teardown leak (as it shows):** this audit pass saw it on the **headless
boot only**: stderr **133 B**,
`WARNING: 6 ObjectDB instances were leaked at exit (run with --verbose for details).`
+ `at: cleanup (core/object/object.cpp:2536)` — no `ERROR` line; window and
GL stderr were 0 B. The 414 cut pass saw it on the **window** boot only
(133 B, same warning), with headless and GL 0 B; 410 saw it on GL with a
250 B stderr including `ERROR: 2 resources still in use at exit`, and 411 on
headless. It is intermittent, appears only at shutdown, and is not fixed.
No performance claim: timings vary run to run (this pass headless 811 ms,
window 1,220 ms; GL first frame 27.2 s, worst 22.2 s), which is the known
warm-up shape, not a frame-rate result. The 9 stills were checked for count
and size, not reviewed visually by this audit.

## 8. Honesty of `docs/qa/414-cut-11.74.md`

Every number in the 414 record was recomputed from disk and matches:

- history: start HEAD `fddeda9` = origin, clean; stamp `85e0091` 19:02:16
  UTC, only `godot/VERSION` + `godot/project.godot` line 6, 1/1 each; record
  `a90b774` docs only (3 files, 396+/1−); 6 commits / 14 files / 3,892+/5−
  since `94795d5`; version strings 11.74; no tracked seal/zip;
- gate: summary fields, 76 logs / 3,461 PASS / 0 FAIL / exit 0 /
  tree=clean / commit=`85e0091`, console 76 ok / 0 FAIL, `SUITE_EXIT=0`;
  log times 19:03:02–19:24:02 UTC, summary 19:24:03 UTC, after the stamp;
  version_stamp 9/0 at 11.74; game_feel 43/0; reachability 128/0 (214 s);
  voice_channel 8/0 (17 s); quest_campaign 214/0; slice 20/0; expected
  `guard_fixture` crash;
- export: transcript bytes/hash/start/end, gate path `build/qa/414`,
  `GATE OK` line, `pack`/`entries`/`PACK OK` guard lines, stdout 292,065 B /
  sha, stderr 10,742 B / 98 lines / sha and its counts, `BUILD.txt` 75 B /
  sha / content, EXE 211,765,032 B / sha, credits and licence hashes;
- seal: 20 files, all 19 rows, `SHA256SUMS` 1,645 B / 19 lines / sha,
  19/19 OK in place and fresh copies, `seal_check` exit 0 in place and both
  extracts, fresh seal copy and zip extract 20 files / 0 mismatches / 0
  extra / EXE identical, sealed logs `cmp`-identical to gate/boot sources;
- zip: 135,673,805 B / sha, 20 entries, 0 backslashes, 0 directory entries,
  0 size mismatches, same 20 files as the seal;
- older builds: 11.68–11.73 zips and seal `SHA256SUMS` hashes, 11.72 zip
  `12bd72e8…`, 11.73 zip `2c750eb0…`, 11.73 seal 19/19 OK;
- stray tree: 66 files in `410-work/stray-godot-tree`, `godot/godot` absent;
- pack: 2,200 both sides, 0 added/removed, the single changed entry
  `project.binary` (same size, 1 byte at offset 121, exact md5/sha before
  and after), caches and scripts byte-identical (no rotation), classes,
  22 `qa_*` entries, 0 test/probe/tool/screenshot entries, 0
  `qa_402/404/406/408/401` names;
- boots (414's own logs): headless 37/0 / falls 857 ms / log 11,704 B /
  stderr 0 B; window 38/0 / falls 1,218 ms / log 13,981 B / 9 stills with
  the listed sizes / stderr 133 B warning; GL to `START294 end` / log
  3,591 B / stderr 0 B / summary `first_frame_ms=33277`, `enter_ms=33586`,
  `control_ms=40756`, `veil_ms=3359`, `frames=600`, `mean_dt_ms=66.36`,
  `worst_dt_ms=28015.96`, `lum_frames=0`, `near_black=0`; helper sizes.

Not independently checkable from disk: that the gate and export each ran in
one attempt with no discarded run (the folders hold one complete set of
logs, consistent with the timestamps); that nothing under `godot/` changed
mid-gate (the runner wrote `tree=clean` and the export's `Assert-Gate` and
git status after are clean); 414's own boot stills were not visually
reviewed. The 414 record's "not proven" list (no playtest, Dummy audio,
QA-flag boots only, no independent rebuild at cut time, no new perf claim,
stills not reviewed, Android/CI not run, carried trade-offs) is accurate.

**False or overstated in the 414 record:** none found. No correction was
needed. Docs-only change applied: an audit note appended to 414 §10 (points
to this audit; records the byte-identical rebuild and the scratch-copy
caveat). That is a status update, not a correction of a number.

## 9. Proven, claimed, false, open

**Proven by this audit (own commands, hashes, parses, rebuilds, boots):**

- History: stamp `85e0091` touches only the two version lines; record
  `a90b774` docs only; no game/runtime/test/preset/guard/allowlist change;
  HEAD = origin; tree clean; 0 tracked seals/zips.
- Gate `build/qa/414`: commit = stamp, tree=clean, 76 entries / 3,461 PASS /
  0 FAIL / exit 0; log names and per-test PASS counts identical to the 413
  gate; QA scripts unchanged; version_stamp 9/0 at 11.74; times after the
  stamp and before the export/record.
- Guarded export: transcript and stdout show `GATE OK` on gate
  `build/qa/414` and `check_pack.ps1` `entries=2200 allowlist=2200
  unexpected=0 missing=0 forbidden=0` / `PACK OK`; Assert-Gate, guard,
  allowlist and presets unchanged.
- Seal 20 files, all 19 rows, `SHA256SUMS` 1,645 B sha `68e0fb4a…`, 19/19 OK
  in place; `seal_check` exit 0 in place, on a fresh seal copy and on a
  fresh zip extract; fresh extracts 20 files / 0 mismatches / 0 extra / EXE
  identical; zip 135,673,805 B sha `fe7db10c…`, 20 entries, 0 backslashes;
  11.68–11.73 seals/zips unchanged; stray copy 66 files; `godot/godot`
  absent.
- Pack: 2,200 entries both; 0 added/removed; exactly 1 changed entry
  `project.binary`, 1 byte at offset 121 (`11.73`→`11.74`); 17 raw EXE bytes
  differ (1 data + 16 stored MD5); all other 2,199 entries byte-identical,
  including caches (no rotation) and game scripts; 0 test/probe/tool/
  screenshot/stray entries; 0 `qa_402/404/406/408/401` names; same 22
  `qa_*` entries. Pack is 11.73 plus the version byte.
- Rebuild from the clean stamp tree: EXE byte-identical to the seal (sha
  `d93a00a3…`); temp scratch copies analysed (CRLF text files from
  `git archive` + fresh `.godot` import caches, not version/timestamps).
- Own packed boots of the sealed EXE: all exit 0; headless 37/0 at
  `godot-alpha.11.74` (stderr 133 B warning, no ERROR line); window D3D12
  Forward+ 1920×1050 38/0 with 9 stills (stderr 0 B); GL fallback to
  `START294 end` (stderr 0 B). Intermittent teardown leak recorded as it
  showed; no perf claim.

**Claimed by 414 and confirmed:** every numeric/artifact claim in the record
(listed in §8), and its "not proven" list was accurate at cut time; the
rebuild gap is now closed by this audit.

**False:** none found.

**Still open (none fixed here):**

- Intermittent exit teardown leak (this pass: headless only, stderr 133 B
  `WARNING: 6 ObjectDB instances were leaked at exit`, no `ERROR` line; 414
  pass: window only, 133 B warning; 410 pass: GL only, 250 B with an `ERROR`
  line). Not fixed.
- Byte-identical rebuilds need the same clean working tree (LF text files)
  and `.godot` state; a fresh clone/archive copy with CRLF text files and a
  fresh import produces a different EXE (same pack names and version, but
  `.godot` scene/class caches and text line endings differ). Worth knowing
  for future cuts and audits; not a game defect.
- `pack_allowlist.txt` maintenance and the hard-coded 4.7.2 header in
  `check_pack.ps1` (413 note); the GitHub workflow exports directly without
  running the guard (preset exclusions still apply there).
- Guard checks entry names only (no content/MD5 check); Android export not
  tested; no child/human playtest, controller, touch or ROG Ally hardware
  run; all boots used Dummy audio and QA flags; no plain double-click
  launch; no new performance A/B; window stills not visually reviewed.
- Carried 402–408 trade-offs (409 §9) unchanged; no legal review; GitHub CI
  workflow not run.

## 10. Files changed by this audit

- `docs/qa/415-audit.md` (new) — this audit.
- `docs/qa/414-cut-11.74.md` — docs-only audit note appended to §10.
- `HANDOFF.md`, `MISSION_STATE.md` — 415 audit checkpoint entries.
- Ignored output only: `godot/build/qa/415-audit/` (own tools
  `pack415.ts`, `diff415.ts`, `boot415.ps1`; `fresh-seal/`, `fresh-zip/`,
  `rebuild-real/`, `rebuild-scratch/`, `rebuild-scratch-lf/`, `boot/h`,
  `boot/w`, `boot/gl`, `pack.txt`, `diff-rebuild-*.txt`,
  `seal-check-*.txt`, import/export logs). Both temp scratch folders in
  `…/Temp/` were deleted. No runtime, test, probe, preset, guard, allowlist,
  seal or zip file was changed.
