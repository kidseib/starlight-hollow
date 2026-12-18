# 395 — independent audit of build 11.71 and its cut record

Date: 17–18 December 2026
Branch: `godot-development`
Start HEAD = origin: `30a2eb45e790458b63c390d871834735e485decc` (tree clean),
version `godot-alpha.11.71`.
Audited: `docs/qa/394-cut-11.71.md`, the commits `85df4f4..30a2eb4` (stamp
`d3837b7`, record `30a2eb4`), the seal `godot/build/windows-11.71-final/`,
the ally zip `godot/build/StarlightHollow-ally-11.71.zip`, the 394 gate, build,
boot and pack logs.
Own logs, tools, extracts, rebuild and boots (gitignored):
`godot/build/qa/395-audit/` — `logs/` (hash, compare, pack, cache, boot and
rebuild outputs), `tools/` (`packdiff395.ts`, `cache395.ts`, `compare395.ts`,
`verify395.ps1`, `zipinfo395.ps1`, `boot395.ps1`), `extract-seal/`,
`extract-zip/`, `rebuild/`, `boot/{h,w,gl}/`. Own clean-tree gate logs:
`godot/build/qa/395/` (console `godot/build/qa/395-console.log`, copy in
`godot/build/qa/395-audit/logs/gate-console-main.log`). No runtime, art,
story, collider, pin, version, export, seal or zip was changed by this audit;
the only repository changes are docs.

## Verdicts

| Area | Verdict | Summary |
| --- | --- | --- |
| 1. Scope | **PASS** | Stamp `d3837b7` touches only `godot/VERSION` and `godot/project.godot` line 6 (`godot-alpha.11.70` → `godot-alpha.11.71`, 1+/1− each); record `30a2eb4` is docs only (`HANDOFF.md` 2+, `MISSION_STATE.md` 3+/1−, `docs/qa/394-cut-11.71.md` 364+). `85df4f4..d3837b7` = 11 files, 2,089+/47−; runtime change is `godot/world/meadow.gd` only (392: `acf6335` 86+/43−, `2560583` 13+/10−; net 90+/44−), plus probe `qa_392_opening_speech.gd` (508 lines + 1-line `.uid`, not in `run_suite.sh`); rest docs. Version `godot-alpha.11.71` in both files; `git diff d3837b7..30a2eb4 -- godot/` is empty. |
| 2. Seal and zip | **PASS** | Seal 20 files; EXE 211,763,672 B sha256 `2a3d62ba…`; `BUILD.txt` 75 B sha256 `95ae417f…`; `SHA256SUMS` 19 lines, 1,645 B, sha256 `786073a0…`; `sha256sum -c` 19/19 OK exit 0; `seal_check` exit 0 `SEAL LOGS OK`; all 20 record seal rows match the files. Zip 135,672,793 B sha256 `df4fdfa8…`, 20 entries, 0 backslashes, 0 directory entries, 0 size mismatches; fresh seal copy and fresh zip extract each 20 files, 0 hash or size mismatches, 0 extra, 0 missing, `sha256sum -c` 19/19 OK in both, EXE `cmp` identical. 11.70, 11.69 and 11.68 seals and zips re-hashed before and after: unchanged. |
| 3. Binary matches the tree | **PASS** | Own PCK parse: 2,200 entries in both 11.70 and 11.71 EXEs, 0 bad MD5s. Diff 11.70 → 11.71: 4 entries differ — `world/meadow.gdc` (106,721 → 107,164 B, sha256 `2b7b8e94…`, decompressed 326,868 → 328,176 B, `non_story_cuts_story` and `owner_slot_full_story` present in 11.71 only), `project.binary` (1 byte at offset 121: `11.70` → `11.71`), and `.godot/global_script_class_cache.cfg` + `.godot/uid_cache.bin` (same entries, player-class order rotated to `PaperSail, WindPuff, Explorer`; differs from 11.68, 11.69 and 11.70). No probes/tools/tests in the pack (0 entries). Own rebuild export from clean HEAD `30a2eb4` (its `godot/` tree equals the stamp `d3837b7`; diff docs only) produced a **byte-identical** EXE (`cmp` identical, same sha256). Own packed boots from the seal: headless exit 0 (37/0), window D3D12 exit 0 (38/0, 9 stills), GL fallback exit 0 (`START294 end`, both pictures written). |
| 4. Checks | **PASS** | Own clean-tree gate: `commit=30a2eb4`, `tree=clean`, summary 2026-12-18 00:09:45 UTC, **76 entries / 3,461 PASS / 0 FAIL / exit 0 / SUITE PASSED**; per-log PASS/FAIL counts identical to the `394` gate's 76 test logs (0 diffs); `version_stamp` 9/0 at `godot-alpha.11.71`; `game_feel` 43/0; `reachability` 128/0 (126/126, 215 s). |
| 5. Record | **PASS WITH CORRECTIONS** | All seal-table rows, zip/hash numbers, older-build hashes, commit times, scope stats, gate numbers, boot numbers, still sizes and pack-diff values match the files and own re-runs. Three wording precision corrections made docs-only in `docs/qa/394-cut-11.71.md` (§5) and the audit note added to §10. |

**11.71 is sound and matches its tree and record; 11.70 and older builds stay
as before. No code or build-artifact fix is needed; the corrections are docs
only.**

## 1. Scope (commands and findings)

- Start: `git status --porcelain` empty; `HEAD` = `origin/godot-development` =
  `30a2eb45e790458b63c390d871834735e485decc`; `git log --oneline -4`:
  `30a2eb4 394: record 11.71 cut and seal`, `d3837b7 394: stamp
  godot-alpha.11.71`, `b724562 393: add the independent audit of 392 and
  correct its record`, `4185ee5 392: record the widened opening speech
  protection and its measurements`.
- Stamp `d3837b7` (2026-12-17 23:19:58 UTC; `2026-12-17T15:19:58-08:00`):
  `git show --numstat d3837b7` = `1 1 godot/VERSION`, `1 1 godot/project.godot`;
  the diff is only the two version strings (`godot-alpha.11.70` →
  `godot-alpha.11.71`). Record `30a2eb4` (23:47:32 UTC): `HANDOFF.md` 2+,
  `MISSION_STATE.md` 3+/1−, `docs/qa/394-cut-11.71.md` 364+.
- `git diff --stat 85df4f4..d3837b7` = 11 files, 2,089+/47−. Under `godot/`:
  `VERSION` 1+/1−, `project.godot` 1+/1−, `world/meadow.gd` 90+/44−
  (`acf6335` 86+/43−, `2560583` 13+/10−), `tools/qa/qa_392_opening_speech.gd`
  508+ and `.uid` 1+. Everything else is docs (`docs/qa/390-cut-11.70.md`,
  `391-audit.md`, `392-widen-opening-speech.md`, `393-audit.md`, `HANDOFF.md`,
  `MISSION_STATE.md`).
- `git diff --stat 25d8a55..d3837b7` = 11 files, 1,761+/58− (from the 11.70
  record commit; same set plus the 391 corrections to the 390 record).
- Probes: `grep -n '39[0-9]\|38[0-9]\|qa_392' godot/tools/qa/run_suite.sh` =
  0 matches; probe absent from the export pack (0 entries matching
  `qa_(38x|39x)`, `tools/`, `tests/`). No zone cache changed; only the two
  generated caches listed in §3.3 differ.
- `godot/VERSION` = `godot-alpha.11.71`; `godot/project.godot` line 6 =
  `config/version="godot-alpha.11.71"`.
- `git diff --stat d3837b7..30a2eb4 -- godot/` and `git diff --stat
  30a2eb4..HEAD -- godot/` are both empty, so the `godot/` tree of the record
  commit and of the audit start equals the stamp.
- Commit times (UTC) in the record match git: `25d8a55` 20:26:48, `f8b95b7`
  21:02:41, `acf6335` 21:28:24, `2560583` 22:00:10, `4185ee5` 22:31:24,
  `b724562` 23:18:14, `d3837b7` 23:19:58; record `30a2eb4` 23:47:32.

## 2. Seal and zip (own checks)

Seal `godot/build/windows-11.71-final/`: 20 files in 2 directories
(`licenses/` 7 files, `logs/` 5 files).

| item | measured | record | result |
| --- | --- | --- | --- |
| `StarlightHollow.exe` | 211,763,672 B, sha256 `2a3d62bada600fdde0b5ec5185f1ff73830a62dde346027387a81cc97e4fd3a9` | same | match |
| `BUILD.txt` | 75 B, sha256 `95ae417f5b0720b935f5ac181924a31cc738a3123dba64d287767fe987eee3d1`, text `godot-alpha.11.71 / StarlightHollow.exe / 211763672 bytes / 2026-12-17 23:42 UTC` | same | match |
| `SHA256SUMS` | 19 lines, 1,645 B, sha256 `786073a0cdfea6cda9900b741d10a05f4b27dcc19bbb09c6876322616c07c135` | same | match |
| `sha256sum -c SHA256SUMS` | 19/19 OK, exit 0 (`logs/seal-sha256sum-c.txt`) | 19/19 OK | match |
| `seal_check.ps1 -Seal` | exit 0; `SEAL LOGS OK`; headless 11,387 B (`ERROR=0 SCRIPT ERROR=0`), window 13,790 B, GL 3,590 B, build 1,893 B (`GATE OK=1 Built=1`), summary `exit=0` | same | match |
| seal folder after all own runs | 20 files, `sha256sum -c` exit 0 | — | unchanged |
| zip `StarlightHollow-ally-11.71.zip` | 135,672,793 B, sha256 `df4fdfa8c89a3c125bc843854f6fc6cc7dfe17ac7a2f67c922d9edde8aa37f1d`, 20 entries, 0 backslashes, 0 dir entries, 0 size mismatches vs seal | same | match |
| fresh seal copy (`extract-seal/`) | 20 files, 0 mismatch, 0 extra, 0 missing, `sha256sum -c` 19/19 OK exit 0, EXE `cmp` identical | 20 files, 0 mismatch, 0 extra, identical | match |
| fresh zip extract (`extract-zip/`) | 20 files, 0 mismatch, 0 extra, 0 missing, `sha256sum -c` 19/19 OK exit 0, EXE `cmp` identical | 20 files, 0 mismatch, 0 extra, identical | match |

Record-table machine check (`tools/compare395.ts`, log
`logs/record-compare.txt`): the record's 20-row seal table has 0 size or hash
mismatches against the seal files, and every seal file is in the table (20/20).
The 12 older-build hash values in the record (11.70/11.69/11.68 EXE, `BUILD.txt`,
`SHA256SUMS`, zip) all match the files on disk (0 mismatches), and the files
were unchanged before and after the audit (`logs/baseline-hashes.txt` vs
`logs/older-after.txt`, `diff` empty). All 7 recorded commit ids are present
and match git. Credits and licence files in the 11.71 seal are byte-identical
to 11.70 (`ASSET_CREDITS.md` sha256 `5cd873a6…`, `RUNTIME_CREDITS.md`
`d2b66bc6…`, 7 licence texts `cmp` identical). Sealed `logs/build.log`,
`logs/headless.log`, `logs/window.log`, `logs/gl-fallback.log` and
`logs/suite-summary.txt` are `cmp` identical to the 394 transcript, boot logs
and gate summary.

All own hash, zip, extract and compare logs are in
`godot/build/qa/395-audit/logs/` (`seal-sha256sum-c.txt`, `seal-check.txt`,
`zipinfo.txt`, `verify-extract.txt`, `cmp.txt`, `extract-seal-sha256sum-c.txt`,
`extract-zip-sha256sum-c.txt`, `record-compare.txt`, `baseline-hashes.txt`,
`older-after.txt`).

## 3. Binary matches the tree, and what the shipped pack holds

### 3.1 Own rebuild from HEAD

I exported the current clean tree (`HEAD` `30a2eb4`; `git diff --stat
d3837b7..30a2eb4 -- godot/` is empty, so its `godot/` tree equals the stamp
`d3837b7`) with the same toolchain: `.toolchain/Godot_v4.7.2-stable_win64_console.exe
--headless --path godot --import` (00:10:15–00:10:38 UTC, exit 0, stderr
4,615 B, 0 `ERROR` lines), then `--export-release "Windows Desktop"` into the
absolute path `godot/build/qa/395-audit/rebuild/StarlightHollow.exe`
(00:10:38–00:11:03 UTC, exit 0, stderr 4,721 B, 21 `WARNING` lines: 2
`Invalid version number "godot-alpha.11.71"`, 11 duplicate-UID warnings under
`res://build/qa/362-…`, 8 for `res://tools/qa/qa_3…`; 0 `ERROR` lines). The
result is **byte-identical to the sealed EXE**:

```
2a3d62bada600fdde0b5ec5185f1ff73830a62dde346027387a81cc97e4fd3a9 *godot/build/qa/395-audit/rebuild/StarlightHollow.exe
2a3d62bada600fdde0b5ec5185f1ff73830a62dde346027387a81cc97e4fd3a9 *godot/build/windows-11.71-final/StarlightHollow.exe
REBUILD EXE IDENTICAL TO SEAL
```

The tree stayed clean (`git status --porcelain` empty). Logs:
`logs/rebuild-import.log`, `logs/rebuild-import.err`,
`logs/rebuild-export.log`, `logs/rebuild-export.err`,
`logs/rebuild-compare.txt`.

**Proof chain:** the sealed EXE is exactly reproducible from the clean record
commit; `git diff d3837b7..30a2eb4 -- godot/` is empty; `85df4f4..d3837b7`
contains 392 (`acf6335` + `2560583`) in `godot/world/meadow.gd`; in the pack
the only game script that differs from 11.70 is `world/meadow.gdc`; the
version byte in `project.binary` reads `godot-alpha.11.71`. Therefore the 392
opening speech protection (and the earlier fixes carried in 11.70) are in the
shipped EXE.

**Limit:** the probes live under `tools/qa/`, which is excluded from the export
pack, so they cannot be run inside the packed EXE.

### 3.2 Packed boots from the seal (own runs)

Own runs (`tools/boot395.ps1`) used the sealed
`godot/build/windows-11.71-final/StarlightHollow.exe` with `--qa-out` and a
throwaway `--data-root` under `godot/build/qa/395-audit/boot/<mode>/`; the seal
was not written to. Run 00:11:12–00:12:52 UTC on 18 December 2026, one pass,
all three exit 0.

| boot | exit | checks | version | renderer / adapter | window | stdout ERROR / SCRIPT ERROR / WARNING | stderr | log |
| --- | ---: | --- | --- | --- | --- | --- | --- | --- |
| headless | **0** | 37 / 0 (`ok=true`) | `godot-alpha.11.71` | `forward_plus`, adapter blank | `(0, 0)` | 0 / 0 / 0 | **133 B**: `WARNING: 6 ObjectDB instances were leaked at exit` + `at: cleanup` (no `ERROR` line) | 11,400 B |
| window | **0** | 38 / 0 (`ok=true`) | `godot-alpha.11.71` | `D3D12 12_0 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics` | `(1920, 1050)` | 0 / 0 / 0 | **0 B** | 13,856 B |
| GL fallback | **0** | no PASS/FAIL lines (294 harness) | `godot-alpha.11.71` | `OpenGL API 3.3.0 Core Profile Context 26.20.15.14.261022 - Compatibility - Using Device: ATI Technologies Inc. - AMD Radeon Graphics` | 1920×1050 | 0 / 0 / 0 | **249 B**: `WARNING: 4 ObjectDB instances were leaked at exit` + `at: cleanup`, and `ERROR: 2 resources still in use at exit` + `at: clear (core/io/resource.cpp:822)` | 3,589 B |

Timings: headless `falls_build_ms=883`; window `falls_build_ms=1240`, wrote 9
stills (1920×1050, 1,661,018–1,889,206 B; 170-01 1,753,913; 170-02 1,746,425;
170-03 1,763,768; 170-04 1,845,142; 170-05 1,869,372; 170-06 1,889,206;
170-07 1,776,978; 170-08 1,661,018; 170-09 1,789,647) to `boot/w/`; GL
fallback `START294 begin tag=gl lum=false window=1920x1050 ready_ms=5160`,
`first_frame_ms=27875`, `enter_ms=27923`, `control_ms=34405`, `veil_ms=2653`,
`frames=675`, `mean_dt_ms=51.34`, `worst_dt_ms=22595.91`, `lum_frames=0`,
`near_black=0`, `START294 end`; helper files `start-picture.png` 1,458,909 B,
`control.png` 1,159,794 B, `gl-dt.csv` 8,751 B. PNG headers of `170-01`,
`170-09`, `start-picture.png` and `control.png` read 1920×1050 (the other
stills report 1920x1050 in the window log). `first_frame_ms` is not printed by
the headless or window harness; `falls_build_ms` is not printed by the GL
harness.

### 3.3 Teardown leak (stated plainly)

In **my** own run the teardown leak appeared on two of the three boots at
shutdown, with every process exiting 0 and all logs, stills and helper files
complete:

- headless stderr 133 B:
  `WARNING: 6 ObjectDB instances were leaked at exit (run with --verbose for details).`
  + `at: cleanup (core/object/object.cpp:2536)` (no `ERROR` line);
- window stderr **0 B** (clean this run);
- GL fallback stderr 249 B:
  `WARNING: 4 ObjectDB instances were leaked at exit (run with --verbose for details).`
  + `at: cleanup`, and `ERROR: 2 resources still in use at exit (run with
  --verbose for details).` + `at: clear (core/io/resource.cpp:822)`.

The 394 cut pass saw the warning on headless (6 instances, 133 B) and window
(6 instances, 133 B) and the warning plus the resource error on GL fallback
(4 instances, 249 B). Earlier passes saw it on GL in 11.67, 11.69 and 385, on
headless and window in the 391 audit, and absent on all three in the 390 cut
pass. It happens at shutdown only, no in-game error appears in stdout, and
every run with a recorded exit code exited 0. It is intermittent and not
fixed.

### 3.4 What differs between the 11.70 and 11.71 packs

Parsed the embedded PCK in both sealed EXEs (`tools/packdiff395.ts`,
`tools/cache395.ts`; logs `logs/pack-diff.txt`, `logs/cache-swap.txt`). Both
packs start at offset 109,175,808 (`GDPC`, format 4, engine 4.7.2, file base
112), hold **2,200 entries**, and every entry's data matches its stored MD5 in
both EXEs (0 bad).

Only 4 of 2,200 entries differ between 11.70 and 11.71; 0 entries added, 0
removed (11.70 dirStart 211,524,448, end 211,763,228, tail 12; 11.71 dirStart
211,524,880, end 211,763,660, tail 12):

| entry | 11.70 | 11.71 | judgement |
| --- | --- | --- | --- |
| `world/meadow.gdc` | 106,721 B, md5 `0cb8ffe5fafb0f3a4df5fa168f748192`, sha256 `57a2d248e6bbf4035c6f62e42853fe9c4b48d62a9b8844b26d985f1f81a9bbe1` | 107,164 B, md5 `9f1c48d9c33268b479aafeacbe5ee522`, sha256 `2b7b8e94dc5b559df5167d68c19807cd55966a843ec8de8566128d8083980b90` | the one game-script change (392; decompressed 326,868 → 328,176 B; the drop-reason strings `non_story_cuts_story` and `owner_slot_full_story` are in the 11.71 raw script and absent in 11.70; `SPEECH388` is in both) |
| `project.binary` | 12,259 B, md5 `fbb9c9d341e3e6746e698a53d5b0dd99`, sha256 `f2ab9b393d246dd05cc10d86c55285dc19a5adf3e68319af2cc71b871fd5748d` | 12,259 B, md5 `051a4870abf7db725f8d0a9a9ad7ffb0`, sha256 `aca4f8e3ffdaf18b5f7bcc962a9cc2eaac2cc97d3c5b34b6f42b228691d08592` | exactly 1 byte differs at offset 121: `godot-alpha.11.70` → `godot-alpha.11.71` |
| `.godot/global_script_class_cache.cfg` | 13,576 B, md5 `3f8a46a3c2218195e0e35927743c13c0`, sha256 `847edc09e1832b18d0ec439129be12a27cc94ac685923e862935bc51d1044f5e` | 13,576 B, md5 `b1ecbed5661df683cb9802bfe07084f5`, sha256 `8cbc621cc6804e962fe5f8df7cb10d6e467949cd7ab56307de32e0eb537aaeeb` | 8 lines / 439 bytes differ (span 13121..13567); 634 lines both, sorted-equal; player-class order `WindPuff, Explorer, PaperSail` → `PaperSail, WindPuff, Explorer` |
| `.godot/uid_cache.bin` | 69,583 B, md5 `c1638e2f1b4891d9a4028f97bb4aba6d`, sha256 `d290b19f7f38a9d8d878b8c334b7cf3c8516eb1cfba421663a4a5cc8c7ef5e08` | 69,583 B, md5 `fe3e1dffed3557688a02617b75394f5b`, sha256 `cd51ee74bdb0463466cfc5b366724e73beb1e579bf27d0e761bf24ee537240eb` | 88 differing bytes (span 69472..69579); same `wind_puff.gd`/`explorer.gd`/`paper_sail.gd` UID records in the same rotated order |

Own cache order read (`logs/cache-swap.txt`): 11.68 and 11.70 hold cfg
`WindPuff, Explorer, PaperSail` (uid `wind_puff, explorer, paper_sail`, md5
`3f8a46a3…` / `c1638e2f…`); 11.69 holds `PaperSail, Explorer, WindPuff` (uid
`paper_sail, explorer, wind_puff`, md5 `ca89c9ba…` / `64f7487e…`); 11.71 holds
`PaperSail, WindPuff, Explorer` (uid `paper_sail, wind_puff, explorer`, md5
`b1ecbed5…` / `fe3e1dff…`). The two generated caches only rotate the same three
player class entries; no zone cache or other game script differs.

Markers in the decompressed `meadow.gdc`: 11.70 has `SPEECH392` 0,
`MEASURE392` 0, `SPEECH388` 1, `non_story_cuts_story` 0,
`owner_slot_full_story` 0, `owner_slot_full` 0, `story-open-four` 1,
`opening-spark-hint` 1. 11.71 has `SPEECH392` 0, `MEASURE392` 0, `SPEECH388` 1,
`non_story_cuts_story` 1, `owner_slot_full_story` 1, `owner_slot_full` 1,
`story-open-four` 1, `opening-spark-hint` 1. `SPEECH392`/`MEASURE392` are
printed only by the probe `qa_392_opening_speech.gd`; the game's own drop/park
trace keeps the `SPEECH388` prefix. Compiled method names
(`_opening_speech_protected`, `_is_story_clip`, `_is_cue_clip`) do not appear
as strings in either raw script.

No `qa_392_opening_speech.gd`, `tools/` or `tests/` entries are in either pack
(0 entries matching `qa_(38x|39x)`, `^tools/`, `^tests/`); `world/qa_170_build.gdc`
and `world/qa_294_start.gdc` are present (the boot harnesses). Both packs hold
the same 22 game-side `qa_*` entries: 11 harness/benchmark scripts stored as
`.gd.remap` + `.gdc` (`qa_170_build`, `qa_219_entry`, `qa_294_start`,
`qa_benchmark`, `qa_clock`, `qa_draw_groups`, `qa_first_five`,
`qa_full_campaign`, `qa_hollow_finale`, `qa_move_toys`, `qa_new_beats`).

## 4. Checks on the current clean tree

### 4.1 Own gate

Command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/395`, run on the main repository
at HEAD `30a2eb4` with a clean tree (`git status --porcelain` empty before and
after; no tracked file edited while it ran). Started 23:48 UTC on 17 December
(first log `slice.log` written 23:48:38 UTC); summary written 00:09:45 UTC on
18 December; runner exit 0 (`QA_EXIT=0`). Output `godot/build/qa/395/`,
console `godot/build/qa/395-console.log`.

```
suite run 2026-12-18 00:09:45 UTC
commit=30a2eb45e790458b63c390d871834735e485decc
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**Note on the commit:** the own gate ran on `30a2eb4` (the 394 record commit),
whose `godot/` tree equals the stamp `d3837b7` (`git diff --stat
d3837b7..30a2eb4 -- godot/` is empty; the diff is the three docs files). The
394 cut's own gate ran on `d3837b7` and its summary names `d3837b7`; this
audit's gate confirms the same tree under `30a2eb4`.

Own recount: 76 test logs, 3,461 `^PASS`, 0 `^FAIL`, one expected `ERROR: FAIL`
at `guard_fixture.log:55` (loud-crash fixture); console 76 `ok` and 0 runner
`FAIL`. Per-log PASS/FAIL counts are **identical to every one of the 76 test
logs in the `394` gate** (0 diffs; `logs/per-log-compare.txt`; the 394 folder
also holds helper logs `assemble.log`, `verify.log`, `zip.log`, which are not
suite test logs). Key logs on this run: `version_stamp.log` 9 PASS / 0 FAIL
(`godot-alpha.11.71` on all three roads); `game_feel.log` 43 PASS / 0 FAIL;
`reachability.log` 128 PASS / 0 FAIL, `REACH327_SUMMARY taken=126/126
failures=0`, `QA qa_327_reach: 128 check(s), 0 failure(s), 215 s`.

## 5. Record verification and corrections

Every measured number in `docs/qa/394-cut-11.71.md` was checked against the
files, logs and own re-runs. Verified and matching:

- commit table and UTC times, scope stat lines (`11 files, 2,089+/47−`,
  `meadow.gd` 86+/43− and 13+/10−, net 90+/44−), probe 508+1, stamp diff
  (`1 1` each, two version strings), record commit docs-only, version values,
  `godot/` tree of the record commit equal to the stamp;
- 20-row seal table (19 files + sums row), `BUILD.txt`, build transcript
  size/hash/timestamps, `seal_check` block, zip size/hash/entries/backslashes,
  fresh extracts, older 11.70/11.69/11.68 hash values, credits and licences
  byte-identical to 11.70, sealed logs equal to the 394 logs;
- 394 gate summary and recount (76 test logs, 3,461 PASS, 0 FAIL,
  `guard_fixture` line 55, 76 console ok), `version_stamp` 9/0, `game_feel`
  43/0, `reachability` 128/0 (126/126, 215 s), started 23:20:13 UTC, first log
  23:20:40 UTC, summary 23:41:32 UTC;
- 394 build stdout/stderr: 9,336 B stderr, 86 lines, 2 Android build-tools, 2
  Locale 'note', 38 duplicate-UID, 2 Invalid-version warnings, 0 ERROR lines;
  GATE OK line; 211,763,672 B EXE (+432 B), credits sizes, 11-line first
  `SHA256SUMS`;
- 394 boot logs: headless 37/0, `falls_build_ms=874`, 11,387 B, stderr 133 B;
  window 38/0, D3D12 line, `falls_build_ms=1253`, 13,790 B, stderr 133 B, 9
  stills 1920×1050 with the 9 stated sizes; GL `ready_ms=5342
  first_frame_ms=32984 enter_ms=33297 control_ms=40534 veil_ms=3413 frames=612
  mean_dt_ms=64.68 worst_dt_ms=27513.76`, 3,590 B, stderr 249 B, helpers
  1,458,909 / 1,159,250 / 7,936 B; 0 ERROR / 0 SCRIPT ERROR / 0 WARNING in
  stdout; headless has no `first_frame_ms`, window and headless write no
  stills, GL has no `falls_build_ms`;
- 394 pack diff: 2,200 entries, 0 bad MD5, 4 differing entries with the stated
  sizes and hashes, `SPEECH388` in both, `non_story_cuts_story` /
  `owner_slot_full_story` in 11.71 only, `SPEECH392` in neither, cache values
  and rotated order as stated, no probes/tools/tests in the pack, 22 game-side
  `qa_*` entries in both.

Corrections made in this audit (docs only, no code or build artefact touched):

1. **Probe marker wording** (§7): "The two `SPEECH392` markers are not in the
   pack" was wrong wording (there is one `SPEECH392` string). It now reads
   "The probe markers `SPEECH392` and `MEASURE392` are not in the pack", and
   the own run confirms both are absent in 11.70 and 11.71, while
   `non_story_cuts_story` and `owner_slot_full_story` are present only in
   11.71.
2. **Pack `qa_*` entry wording** (§7): "the other pack `qa_*` entries are the
   same 22 game-side harness files" was imprecise. The pack holds 22 `qa_*`
   entries = 11 game-side harness/benchmark scripts, each stored as `.gd.remap`
   + `.gdc`, including `world/qa_170_build.gdc` and `world/qa_294_start.gdc`,
   the same in both 11.70 and 11.71. The sentence now names the 11 scripts.
3. **Gate recount wording** (§3): "Own recount of the folder: 76 test `.log`
   files and `suite-summary.txt`" could be read as all files in the folder.
   The folder also holds helper logs (`assemble.log`, `zip.log`, `verify.log`),
   boot logs, extracts and check logs listed in §9. The sentence now says
   "76 test `.log` files" for the gate set.
4. **Audit note** (§10): points to this audit and records the own rebuild
   result (byte-identical sealed EXE) and the docs-only corrections.

Unverifiable from the retained files (limits, not errors): the cut's own
statement that the seal was re-checked after zipping (no separate log from the
cut; the seal passes `sha256sum -c` 19/19 now); that the cut's boot pass and
build ran as one uninterrupted attempt (logs and timestamps are consistent with
one attempt).

## 6. Proven, not proven, and fit

**Proven from git, files and own runs:**

- Scope: `85df4f4..d3837b7` = 11 files, 2,089+/47−; runtime change is
  `godot/world/meadow.gd` only (392, net 90+/44−); version bump is two version
  lines in `d3837b7`; record `30a2eb4` docs only; probe not in the suite and
  not in the pack; no zone cache changed; the `godot/` tree of `30a2eb4`
  equals `d3837b7`.
- Seal and zip: hashes, sizes, `sha256sum -c` 19/19, `seal_check` exit 0,
  fresh extracts equal every file (0 mismatch, 0 extra, 0 missing, EXE `cmp`
  identical), zip has 20 entries and 0 backslashes; 11.70, 11.69 and 11.68
  files unchanged.
- Binary provenance: own rebuild from clean HEAD `30a2eb4` is byte-identical
  to the sealed EXE; pack diff 11.70 → 11.71 has 4 differing entries
  (`meadow.gdc` with the 392 drop-reason strings, 1 version byte in
  `project.binary`, two rotated caches); all 2,200 pack entries pass MD5; own
  packed boots all exit 0 and report `godot-alpha.11.71`.
- Checks: own clean-tree gate at `30a2eb4`: 76 entries, 3,461 PASS, 0 FAIL,
  exit 0, `tree=clean`, `SUITE PASSED`, per-log counts identical to the 394
  gate; `version_stamp` 9/0, `game_feel` 43/0, `reachability` 128/0.
- Teardown leak: intermittent at shutdown only, seen on headless (6 ObjectDB,
  133 B) and GL fallback (4 ObjectDB + `ERROR: 2 resources still in use`,
  249 B) in this run, not on window (0 B); all processes exited 0 with complete
  logs and stills.

**Not proven:**

- No child or human playtest; no controller, touch or ROG Ally hardware run.
- Audio not heard (all boots and probes use Dummy audio).
- Plain double-click launch of the EXE was not tested (boots use QA flags).
- The 392 speech probe ran on the editor project at earlier commits (`godot/`
  tree equal), not inside the packed EXE (tools are excluded from the export
  pack). The packed EXE was only booted with the 170 and 294 harnesses; no new
  speech probe was run against the packed build.
- No new performance A/B and no 45 fps floor claim for this cut.
- The teardown leak is not fixed; this audit saw the ObjectDB warning on
  headless and the ObjectDB warning plus resource error on GL fallback, with
  the window boot clean this time.
- GitHub CI was not run; no legal review.
- The own gate ran on `30a2eb4` (same `godot/` tree as the stamp), not in a
  clean detached worktree at `d3837b7`; the 394 gate summary on `d3837b7` is
  retained and per-log identical.
- Known trade-offs carried from 392/393 are unchanged: the widened non-story
  drop rule applies only inside `_opening_arc()` with `play_started_ms > 0`;
  WAIT lines and `opening-spark-hint` behind an `opening-*` story clip stay
  queued past the clip end; new non-story lines must avoid `story-*`/`opening-*`
  markers; a deferred line can still be cleared by a later CUT line; forced or
  direct `_record` calls behave as before.

**Fit:** the 11.71 build and its seal/zip are sound and ready to hand to the
son's playtest; 11.70 and older builds stay as before. The corrections are
documentation only and do not change any build artifact.

## 7. Commits

- start HEAD = origin: `30a2eb45e790458b63c390d871834735e485decc`
- audit commit (docs only: this file, `docs/qa/394-cut-11.71.md`,
  `HANDOFF.md`, `MISSION_STATE.md`) on top of `30a2eb4`, pushed to
  `origin godot-development`.

## 8. Files

- `docs/qa/395-audit.md` — this record.
- `docs/qa/394-cut-11.71.md` — corrections listed in §5.
- `HANDOFF.md`, `MISSION_STATE.md` — 395 checkpoint entries; 394 entries
  aligned with §5.
- `godot/build/qa/395/` — own gate logs (`suite-summary.txt`, 76 test logs)
  (ignored build output).
- `godot/build/qa/395-console.log` — own gate console (ignored build output).
- `godot/build/qa/395-audit/` — own tools (`packdiff395.ts`, `cache395.ts`,
  `compare395.ts`, `verify395.ps1`, `zipinfo395.ps1`, `boot395.ps1`), logs
  (`seal-sha256sum-c.txt`, `seal-check.txt`, `zipinfo.txt`,
  `verify-extract.txt`, `cmp.txt`, `extract-seal-sha256sum-c.txt`,
  `extract-zip-sha256sum-c.txt`, `record-compare.txt`, `pack-diff.txt`,
  `cache-swap.txt`, `per-log-compare.txt`, `gate-console-main.log`,
  `baseline-hashes.txt`, `older-after.txt`, `rebuild-import.log`,
  `rebuild-import.err`, `rebuild-export.log`, `rebuild-export.err`,
  `rebuild-compare.txt`, `boot.txt`), extracts (`extract-seal/`,
  `extract-zip/`), rebuild (`rebuild/StarlightHollow.exe`), own packed boots
  (`boot/{h,w,gl}/`) (ignored build output).
