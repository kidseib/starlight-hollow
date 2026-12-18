# 399 — independent audit of build 11.72 and its cut record

Date: 18 December 2026
Branch: `godot-development`
Start HEAD = origin: `6376b9bbddd3d643a03c34039cab5dbbeaaf1035` (tree clean),
version `godot-alpha.11.72`.
Audited: `docs/qa/398-cut-11.72.md`, the commits `8bd2d37b..6376b9bb` (stamp
`befc24f`, record `6376b9b`), the seal `godot/build/windows-11.72-final/`,
the ally zip `godot/build/StarlightHollow-ally-11.72.zip`, the 398 gate, build,
boot and pack logs.
Own logs, tools, extracts, rebuild, probe and boots (gitignored):
`godot/build/qa/399-audit/` — `logs/` (hash, compare, pack, cache, rebuild,
boot, probe and gate outputs), `tools/` (`packdiff399.ts`, `cache399.ts`,
`compare399.ts`, `verify399.ps1`, `zipinfo399.ps1`, `boot399.ps1`,
`perlog399.sh`), `extract-seal/`, `extract-zip/`, `rebuild/`, `probe396/`,
`boot/{h,w,gl}/`, and `run1-dirty/logs/` (the first own gate run, set aside —
see §4.1). Own clean-tree gate logs: `godot/build/qa/399/` (console
`godot/build/qa/399-console.log`). No runtime, probe, test, version, export,
seal or zip was changed by this audit; the only repository changes are docs.

## Verdicts

| Area | Verdict | Summary |
| --- | --- | --- |
| 1. Scope | **PASS** | `8bd2d37b..6376b9bb` is 12 files, 1,650+/5− (under `godot/` 7 files, 525+/4−). Runtime change is `godot/world/meadow.gd` only (`43ee007` 396, 8+/1−); new probe `qa_396_story_vs_story.gd` (504 lines) + `.uid` (1 line), 0 matches in `run_suite.sh`, 0 entries in the pack; test-wait changes only `qa_382_speech_order.gd` (4+/1−) and `godot/tests/island_hours_smoke.gd` (6+); stamp `befc24f` touches only `godot/VERSION` and `godot/project.godot` line 6 (`godot-alpha.11.71` → `godot-alpha.11.72`, 1+/1− each); record `6376b9b` docs only (`HANDOFF.md` 2+, `MISSION_STATE.md` 3+/1−, `docs/qa/398-cut-11.72.md` 366+). `git diff befc24f..HEAD -- godot/` empty. Version `godot-alpha.11.72` in both files. |
| 2. Seal and zip | **PASS** | Seal 20 files; EXE 211,763,784 B sha256 `73374f8b…`; `BUILD.txt` 75 B sha256 `1ad2e1ed…`; `SHA256SUMS` 19 lines, 1,645 B, sha256 `1d4467c6…`; `sha256sum -c` 19/19 OK exit 0; `seal_check` exit 0 `SEAL LOGS OK`; all 20 record seal rows match the files (0 mismatches), all 16 hash rows in the record match. Zip 135,672,870 B sha256 `12bd72e8…`, 20 entries, 0 backslashes, 0 directory entries, 0 size mismatches; fresh seal copy and fresh zip extract each 20 files, 0 hash or size mismatches, 0 extra, 0 missing, `sha256sum -c` 19/19 OK in both, EXE `cmp` identical. Sealed logs `cmp`-identical to the 398 logs. 11.68, 11.69, 11.70 and 11.71 seals and zips re-hashed: unchanged. |
| 3. Binary matches the tree | **PASS** | Own PCK parse: 2,200 entries in both 11.71 and 11.72 EXEs, 0 bad MD5s, 0 added/removed. Diff 11.71 → 11.72: 4 entries differ — `world/meadow.gdc` (107,164 → 107,278 B, sha256 `e208c38e…`, decompressed 328,176 → 328,280 B, 396 body strings in both, probe markers in neither), `project.binary` (1 byte at offset 121: `11.71` → `11.72`), and `.godot/global_script_class_cache.cfg` + `.godot/uid_cache.bin` (same entries, player order rotated back to `WindPuff, Explorer, PaperSail`, byte-identical to 11.70). No probes/tools/tests in the pack (0 entries; 22 game-side `qa_*` entries = 11 scripts). Own rebuild from clean HEAD `6376b9b`: import exit 0, export exit 0, **byte-identical** to the sealed EXE (`cmp` identical, same sha256 `73374f8b…`). Own packed boots from the seal: headless exit 0 (37/0), window D3D12 exit 0 (38/0, 9 stills), GL fallback exit 0 (`START294 end`, both pictures written); stderr 0 B on all three this pass. |
| 4. Checks | **PASS** | Own clean-tree gate on `6376b9b`: `tree=clean`, summary 03:05:01 UTC, **76 entries / 3,461 PASS / 0 FAIL / exit 0 / SUITE PASSED**; per-log PASS/FAIL counts identical to the `398` gate's 76 test logs (0 diffs); `version_stamp` 9/0 at `godot-alpha.11.72`; `game_feel` 43/0; `reachability` 128/0 (126/126, 215 s); `voice_channel` 8/0 (17 s). Own `qa_396_story_vs_story.gd` run on the committed tree: 23 checks / 0 failures / exit 0 / 58 s / stderr 0 B. |
| 5. Record | **PASS WITH CORRECTIONS** | All seal-table rows, zip/hash numbers, older-build hashes, commit times, scope stats, gate numbers, boot numbers, still sizes and pack-diff values match the files and own re-runs. One wording precision correction made docs-only in `docs/qa/398-cut-11.72.md` (§4 duplicate-UID warning wording) and the audit note added to §10. |

**11.72 is sound and matches its tree and record; 11.70 and older builds stay
as before. No code or build-artifact fix is needed; the correction is docs
only.**

## 1. Scope (commands and findings)

- Start: `git status --porcelain` empty; `HEAD` = `origin/godot-development` =
  `6376b9bbddd3d643a03c34039cab5dbbeaaf1035`; version `godot-alpha.11.72`.
- `git diff --stat 8bd2d37b..6376b9bb` = **12 files, 1,650+/5−** (`godot/` 7
  files, 525+/4−). Files: `HANDOFF.md` 6/0, `MISSION_STATE.md` 7/1,
  `docs/qa/396-story-vs-story.md` 302/0, `docs/qa/397-audit.md` 444/0,
  `docs/qa/398-cut-11.72.md` 366/0, `godot/VERSION` 1/1, `godot/project.godot`
  1/1, `godot/tests/island_hours_smoke.gd` 6/0,
  `godot/tools/qa/qa_382_speech_order.gd` 4/1,
  `godot/tools/qa/qa_396_story_vs_story.gd` 504/0 + `.uid` 1/0,
  `godot/world/meadow.gd` 8/1.
- Runtime change since the 11.71 audit: `godot/world/meadow.gd` only, 8+/1−
  (`43ee007`, 396: park a later story line behind a playing story line in the
  opening arc; audited in 397, PASS WITH CORRECTIONS). No other runtime,
  story, art, caption, voice, ceiling, pin or suite file changed.
- Probe: `qa_396_story_vs_story.gd` 504 lines + `.uid`; `grep` of
  `godot/tools/qa/run_suite.sh` for `qa_396`/`396` = 0 matches, for `qa_38[0-9]`
  or `qa_39[0-9]` = 0 matches; 0 probe-name entries in the 11.72 pack.
- Test-wait changes: only `qa_382_speech_order.gd` (4+/1−) and
  `godot/tests/island_hours_smoke.gd` (6+).
- Stamp `befc24f025180f3189653d337772b4cc5bd5e6b7` (2026-12-18 01:47:22 UTC):
  `git show --numstat befc24f` = `1 1 godot/VERSION`, `1 1 godot/project.godot`;
  diff is only `godot-alpha.11.71` → `godot-alpha.11.72` in both version
  strings. Record `6376b9b` (02:15:39 UTC): `HANDOFF.md` 2/0,
  `MISSION_STATE.md` 3/1, `docs/qa/398-cut-11.72.md` 366/0 — docs only.
- `godot/VERSION` = `godot-alpha.11.72`; `godot/project.godot` line 6 =
  `config/version="godot-alpha.11.72"`. `git diff --stat befc24f..HEAD -- godot/`
  and `git diff --stat 6376b9b..HEAD` are both empty.
- Commit times (UTC) in the record match git: `30a2eb4` 17 Dec 23:47:32,
  `8bd2d37` 18 Dec 00:15:13, `43ee007` 00:40:09, `181e03f` 01:02:41,
  `999b47b` 01:46:13, `befc24f` 01:47:22, `6376b9b` 02:15:39.
- `git diff --stat d3837b7..befc24f` = 13 files, 2,080+/5−; `git show
  --numstat 43ee007` = the five 396 files listed above; `befc24f` = the two
  version files only. Record scope claims match.

## 2. Seal and zip (own checks)

Seal `godot/build/windows-11.72-final/`: 20 files in 2 directories
(`licenses/` 7 files, `logs/` 5 files).

| item | measured | record | result |
| --- | --- | --- | --- |
| `StarlightHollow.exe` | 211,763,784 B, sha256 `73374f8b6bb0919bf39a18daffd38bd01cf8d51219e52e58afbb7012eeff3ab3` | same | match |
| `BUILD.txt` | 75 B, sha256 `1ad2e1ed7532fd866e6d729d4d0bd868e3c8f2b76365c2a4e95990185caddc91`, text `godot-alpha.11.72 / StarlightHollow.exe / 211763784 bytes / 2026-12-18 02:11 UTC` | same | match |
| `SHA256SUMS` | 19 lines, 1,645 B, sha256 `1d4467c6b3e1f2573ccf5473327e3a7a6d57e6413b1e2523ec9893bbbf24a902` | same | match |
| `sha256sum -c SHA256SUMS` | 19/19 OK, exit 0 (`logs/seal-sha256sum-c.txt`) | 19/19 OK | match |
| `seal_check.ps1 -Seal` | exit 0; `SEAL LOGS OK`; headless 11,388 B (`ERROR=0 SCRIPT ERROR=0`), window 13,789 B, GL 3,590 B, build 1,893 B (`GATE OK=1 Built=1`), summary `exit=0` | same | match |
| zip `StarlightHollow-ally-11.72.zip` | 135,672,870 B, sha256 `12bd72e85825b48fdeada388bc0e33f2eeb9798ac9cf267d98ab3322eb1a7dba`, 20 entries, 0 backslashes, 0 dir entries, 0 size mismatches vs seal | same | match |
| fresh seal copy (`extract-seal/`) | 20 files, 0 mismatch, 0 extra, 0 missing, `sha256sum -c` 19/19 OK exit 0, EXE `cmp` identical | 20 files, 0 mismatch, 0 extra, identical | match |
| fresh zip extract (`extract-zip/`) | 20 files, 0 mismatch, 0 extra, 0 missing, `sha256sum -c` 19/19 OK exit 0, EXE `cmp` identical | 20 files, 0 mismatch, 0 extra, identical | match |

Record-table machine check (`tools/compare399.ts`, log
`logs/record-compare.txt`): the record's 20-row seal table has 0 size or hash
mismatches against the seal files, and every seal file is in the table (20/20);
16 hash rows, 0 mismatches; zip size/hash and EXE size match the record. The
older-build hashes in the record (11.71/11.70/11.69/11.68 `SHA256SUMS`, EXE,
`BUILD.txt`, zip) match the files on disk and are unchanged before and after
the audit (`logs/baseline-hashes.txt` vs `logs/older-after.txt`, `diff` empty).
Sealed `logs/build.log`, `logs/headless.log`, `logs/window.log`,
`logs/gl-fallback.log` and `logs/suite-summary.txt` are `cmp` identical to
`godot/build/qa/398-build-console.log`, the 398 boot logs and the 398 gate
summary (`logs/cmp-398-sources.txt`; an earlier compare against the wrong
filenames is kept in `logs/cmp.txt`, where the four `logs/*.log` lines were
name mismatches, corrected in `cmp-398-sources.txt`).

All own hash, zip, extract and compare logs are in
`godot/build/qa/399-audit/logs/` (`seal-hashes.txt`, `seal-sha256sum-c.txt`,
`seal-check.txt`, `seal-after-sha256sum-c.txt`, `zipinfo.txt`, `verify-extract.txt`, `cmp.txt`,
`cmp-398-sources.txt`, `extract-seal-sha256sum-c.txt`,
`extract-zip-sha256sum-c.txt`, `record-compare.txt`, `baseline-hashes.txt`,
`older-after.txt`).

## 3. Binary matches the tree, and what the shipped pack holds

### 3.1 Own rebuild from HEAD

I exported the current clean tree (`HEAD` `6376b9b` = the record commit, whose
`godot/` tree equals the stamp `befc24f`, `git diff --stat befc24f..6376b9b --
godot/` empty) with the same toolchain:
`.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --path godot
--import` (02:17:08–02:17:34 UTC, exit 0, stderr 4,504 B, 0 `ERROR` lines),
then `--export-release "Windows Desktop"` into the absolute path
`godot/build/qa/399-audit/rebuild/StarlightHollow.exe` (02:17:34–02:18:02 UTC,
exit 0, stderr 4,930 B, 45 lines, 22 `WARNING` lines: 2 `Invalid version number
"godot-alpha.11.72"`, 20 duplicate-UID warnings; 0 `ERROR` lines). The result
is **byte-identical to the sealed EXE**:

```
73374f8b6bb0919bf39a18daffd38bd01cf8d51219e52e58afbb7012eeff3ab3 *godot/build/qa/399-audit/rebuild/StarlightHollow.exe
73374f8b6bb0919bf39a18daffd38bd01cf8d51219e52e58afbb7012eeff3ab3 *godot/build/windows-11.72-final/StarlightHollow.exe
REBUILD EXE IDENTICAL TO SEAL
```

The tree stayed clean (`git status --porcelain` empty). Logs:
`logs/rebuild-import.log`, `logs/rebuild-import.err`,
`logs/rebuild-export.log`, `logs/rebuild-export.err`,
`logs/rebuild-compare.txt`.

**Proof chain:** the sealed EXE is exactly reproducible from the clean record
commit `6376b9b`; its `godot/` tree equals the stamp `befc24f`; the only
runtime change since the 11.71 audit is `godot/world/meadow.gd` (396, 8+/1−);
in the pack the only game script that differs from 11.71 is `world/meadow.gdc`;
the version byte in `project.binary` reads `godot-alpha.11.72`. Therefore the
396 story-vs-story park (and the earlier fixes carried in 11.71) are in the
shipped EXE.

**Limit:** the probe lives under `tools/qa/`, which is excluded from the export
pack, so it cannot be run inside the packed EXE.

### 3.2 Packed boots from the seal (own runs)

Own runs (`tools/boot399.ps1`) used the sealed
`godot/build/windows-11.72-final/StarlightHollow.exe` with `--qa-out` and a
throwaway `--data-root` under `godot/build/qa/399-audit/boot/<mode>/`; the seal
was not written to. Run 02:18:12–02:19:53 UTC on 18 December 2026, one pass,
all three exit 0.

| boot | exit | checks | version | renderer / adapter | window | stdout ERROR / SCRIPT ERROR / WARNING | stderr | log |
| --- | ---: | --- | --- | --- | --- | --- | --- | --- |
| headless | **0** | 37 / 0 (`ok=true`) | `godot-alpha.11.72` | `forward_plus`, adapter blank | `(0, 0)` | 0 / 0 / 0 | **0 B** (no leak line this run) | 11,403 B |
| window | **0** | 38 / 0 (`ok=true`) | `godot-alpha.11.72` | `D3D12 12_0 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics` | `(1920, 1050)` | 0 / 0 / 0 | **0 B** (no leak line this run) | 13,856 B |
| GL fallback | **0** | no PASS/FAIL lines (294 harness) | `godot-alpha.11.72` | `OpenGL API 3.3.0 Core Profile Context 26.20.15.14.261022 - Compatibility - Using Device: ATI Technologies Inc. - AMD Radeon Graphics` | 1920×1050 | 0 / 0 / 0 | **0 B** (no leak line this run) | 3,589 B |

Timings: headless `falls_build_ms=862`; window `falls_build_ms=1232`, wrote 9
stills (1,660,739–1,889,413 B; 170-01 1,752,817; 170-02 1,748,556; 170-03
1,764,730; 170-04 1,844,919; 170-05 1,869,028; 170-06 1,889,413; 170-07
1,776,649; 170-08 1,660,739; 170-09 1,789,646) to `boot/w/`; GL fallback
`START294 begin tag=gl lum=false window=1920x1050 ready_ms=5152`,
`first_frame_ms=28173`, `enter_ms=28221`, `control_ms=34721`, `veil_ms=2675`,
`frames=672`, `mean_dt_ms=52.02`, `worst_dt_ms=22898.31`, `lum_frames=0`,
`near_black=0`, `START294 end`; helper files `start-picture.png` 1,458,909 B,
`control.png` 1,159,869 B, `gl-dt.csv` 8,711 B.

### 3.3 Teardown leak (stated plainly)

In **my** own pass the teardown leak did **not** appear: stderr was **0 B** on
all three boots (headless, window, GL fallback), with every process exiting 0
and every log, still and helper file complete. The 398 cut pass saw it on the
window boot only (133 B, `WARNING: 6 ObjectDB instances were leaked at exit`),
and the 395 audit saw it on headless (133 B) and GL fallback (249 B, also
`ERROR: 2 resources still in use at exit`). It is intermittent, appears at
shutdown only, and is not fixed.

### 3.4 What differs between the 11.71 and 11.72 packs

Parsed the embedded PCK in both sealed EXEs (`tools/packdiff399.ts`,
`tools/cache399.ts`; logs `logs/pack-diff.txt`, `logs/cache-swap.txt`). Both
packs start at offset 109,175,808 (`GDPC`, format 4, engine 4.7.2, file base
112), hold **2,200 entries**, and every entry's data matches its stored MD5 in
both EXEs (0 bad).

Only 4 of 2,200 entries differ between 11.71 and 11.72; 0 entries added, 0
removed (11.71 dirStart 211,524,880, end 211,763,660, tail 12; 11.72 dirStart
211,524,992, end 211,763,772, tail 12):

| entry | 11.71 | 11.72 | judgement |
| --- | --- | --- | --- |
| `world/meadow.gdc` | 107,164 B, md5 `9f1c48d9c33268b479aafeacbe5ee522`, sha256 `2b7b8e94dc5b559df5167d68c19807cd55966a843ec8de8566128d8083980b90` | 107,278 B, md5 `17a54fd066209f46c7ab698ef1af4f2c`, sha256 `e208c38e19f6d693e48ac1d28ca0c98c1b338f753349fe5562fc13721450abb2` | the one game-script change (396; +114 B packed, decompressed 328,176 → 328,280 B, 82,291 differing bytes span 8..328,172). Decompressed string probes: `SPEECH388`, `story_waits`, `non_story_cuts_story`, `owner_slot_full_story` in both; `SPEECH392`, `SPEECH396`, `MEASURE396` in neither. 396 adds no new string literal, so the diff is the compiled script bytes; the git diff of the only runtime file changed since the 11.71 stamp (`meadow.gd` 8+/1−) and the own 397 probe are the behaviour evidence. |
| `project.binary` | 12,259 B, md5 `051a4870abf7db725f8d0a9a9ad7ffb0`, sha256 `aca4f8e3ffdaf18b5f7bcc962a9cc2eaac2cc97d3c5b34b6f42b228691d08592` | 12,259 B, md5 `2dc5b5a4e95f18edf85575386f59db7a`, sha256 `1042d921ba51c2c954f00c6e4e4a787e0e9f0b1364ca87c99283a665dc2f7823` | exactly 1 byte differs at offset 121: `godot-alpha.11.71` → `godot-alpha.11.72` |
| `.godot/global_script_class_cache.cfg` | 13,576 B, md5 `b1ecbed5661df683cb9802bfe07084f5`, sha256 `8cbc621cc6804e962fe5f8df7cb10d6e467949cd7ab56307de32e0eb537aaeeb` | 13,576 B, md5 `3f8a46a3c2218195e0e35927743c13c0`, sha256 `847edc09e1832b18d0ec439129be12a27cc94ac685923e862935bc51d1044f5e` | 8 lines / 439 bytes differ (span 13121..13567); 634 lines both, sorted-equal; player order `PaperSail, WindPuff, Explorer` → `WindPuff, Explorer, PaperSail`; **byte-identical to 11.70** (`SAME-AS-11.70`) |
| `.godot/uid_cache.bin` | 69,583 B, md5 `fe3e1dffed3557688a02617b75394f5b`, sha256 `cd51ee74bdb0463466cfc5b366724e73beb1e579bf27d0e761bf24ee537240eb` | 69,583 B, md5 `c1638e2f1b4891d9a4028f97bb4aba6d`, sha256 `d290b19f7f38a9d8d878b8c334b7cf3c8516eb1cfba421663a4a5cc8c7ef5e08` | 88 differing bytes (span 69472..69579); same `wind_puff.gd`/`explorer.gd`/`paper_sail.gd` UID records in the same rotated order; **byte-identical to 11.70** (`SAME-AS-11.70`) |

Own cache order read (`logs/cache-swap.txt`): 11.69 `PaperSail, Explorer,
WindPuff` (cfg md5 `ca89c9ba…`, uid `64f7487e…`); 11.70 `WindPuff, Explorer,
PaperSail` (`3f8a46a3…`, `c1638e2f…`); 11.71 `PaperSail, WindPuff, Explorer`
(`b1ecbed5…`, `fe3e1dff…`); 11.72 `WindPuff, Explorer, PaperSail`
(`3f8a46a3…`, `c1638e2f…`).

The probe markers `SPEECH396` and `MEASURE396` are not in the pack (0 entries;
`probes_tools_tests=0`, `probe_name_entries=0`); `qa_396_story_vs_story.gd`,
`qa_392_opening_speech.gd` and all of `tools/` and `tests/` are absent. Both
packs hold the same 22 game-side `qa_*` entries = 11 harness/benchmark scripts
stored as `.gd.remap` + `.gdc` (`qa_170_build`, `qa_219_entry`, `qa_294_start`,
`qa_benchmark`, `qa_clock`, `qa_draw_groups`, `qa_first_five`,
`qa_full_campaign`, `qa_hollow_finale`, `qa_move_toys`, `qa_new_beats`).

## 4. Checks on the clean tree

### 4.1 Own gate

**First run (set aside):** started 02:21 UTC on 18 December, summary 02:42:49
UTC, 76 entries / 3,461 PASS / 0 FAIL / exit 0 / `SUITE PASSED`, console 76
`ok` / 0 `FAIL`, per-log counts identical to the 398 gate (0 diffs) — but its
summary reads `tree=dirty` because this audit edited
`docs/qa/398-cut-11.72.md` (the §5 correction) while the suite was running.
That run is kept in `godot/build/qa/399-audit/run1-dirty/logs/` (console
`logs/gate-console-run1-dirty.log`, compare
`logs/per-log-compare-run1-dirty.txt`) and was discarded for the clean-tree
requirement; it is not the gate of record for this audit.

**Gate of record:** `powershell.exe -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/399`, run on the main repository at
HEAD `6376b9b` with a clean tree (`git status --porcelain` empty before and
after; no tracked file edited while it ran). Started 02:43:13 UTC; first log
`slice.log` written 02:43 UTC; summary written 03:05:01 UTC; runner
exit 0 (`QA_EXIT=0`). Output `godot/build/qa/399/`, console
`godot/build/qa/399-console.log`.

```
suite run 2026-12-18 03:05:01 UTC
commit=6376b9bbddd3d643a03c34039cab5dbbeaaf1035
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Own recount: 76 test logs, 3,461 `^PASS`, 0 `^FAIL`; console 76 `ok` and 0
runner `FAIL`. Per-log PASS/FAIL counts are **identical to every one of the 76
test logs in the `398` gate** (0 diffs, 0 extra; `logs/per-log-compare.txt`;
the 398 folder also holds helper logs `assemble.log`, `zip.log`, `verify.log`,
which are not suite test logs). Key logs on this run: `version_stamp.log`
`9 PASS / 0 FAIL` (`Version stamp smoke: 0 failure(s)`); `game_feel.log` `43 PASS / 0 FAIL` (`Game feel smoke: 0 failure(s)`); `reachability.log` `128 PASS / 0 FAIL`, `REACH327 summary: 126/126 taken, 0 failures`, `QA qa_327_reach: 128 check(s), 0 failure(s), 215 s`;
`voice_channel.log` `QA qa_voice_channel: 8 check(s), 0 failure(s), 17 s`.

### 4.2 The 396 probe on the committed tree

`qa_396_story_vs_story.gd` was run once on the committed tree at clean HEAD
`6376b9b` (headless, Dummy audio, `res://tools/qa/qa_396_story_vs_story.gd`),
02:20:01–02:20:59 UTC, **exit 0, 23 PASS / 0 FAIL, `QA qa_396: 23 check(s), 0
failure(s)`, 58 s, stderr 0 B** (`godot/build/qa/399-audit/probe396/`). Key
MEASURE396 rows: `direct_story_record` story 2960/2889 ms whole, parked
`opening-lantern-words` starts with gap 0 ms, whole 5394/5340 ms, max depth 1,
line_queue 0; `pending_replaced` story 2946/2889 ms whole, newer
`opening-lantern-wick-take` gap 0 ms whole 5856/5767 ms, older never starts;
`forced_story_record` story 2952/2889 ms whole, parked gap 0 ms whole
5388/5340 ms; `opening_story_playing` `opening-lantern-words` 5367/5340 ms
whole, parked `story-grove-arrive` gap 9 ms whole 6220/6169 ms;
`outside_story_cuts` story cut at 303/2889 ms, gap 2 ms, pending empty, depth 0.
(The probe is not in the suite and not in the pack.)

## 5. Record verification and corrections

Every measured number in `docs/qa/398-cut-11.72.md` was checked against the
files, logs and own re-runs. Verified and matching:

- commit table and UTC times, scope stat lines (`13 files, 2,080+/5−`, 396
  files, stamp diff `1 1` each, record docs-only), version values, `godot/`
  tree of the record commit equal to the stamp;
- 20-row seal table (19 files + sums row), `BUILD.txt`, build transcript
  size/hash/timestamps (1,893 B, `b14ca268…`, 20261217181038–20261217181120),
  `seal_check` block, zip size/hash/entries/backslashes, fresh extracts, older
  11.71/11.70/11.69/11.68 hash values, sealed logs equal to the 398 logs;
- 398 gate summary and recount (76 test logs, 3,461 PASS, 0 FAIL,
  `guard_fixture.log:55`, 76 console ok), `version_stamp` 9/0 at
  `godot-alpha.11.72`, `game_feel` 43/0, `reachability` 128/0 (126/126,
  214 s), `voice_channel` 8/0 (17 s);
- 398 build stderr: 9,754 B, 90 lines, 2 Android build-tools, 2 Locale 'note',
  40 duplicate-UID, 2 Invalid-version warnings, 44 `WARNING` lines, 0 `ERROR`;
  GATE OK line; 211,763,784 B EXE (+112 B); credits sizes; transcript
  1,893 B; build stdout 291,800 B;
- 398 boot logs: headless 37/0, `falls_build_ms=817`, 11,388 B, stderr 0 B;
  window 38/0, D3D12 line, `falls_build_ms=1248`, 13,789 B, stderr 133 B, 9
  stills with the 9 stated sizes; GL `ready_ms=5145 first_frame_ms=32383
  enter_ms=32714 control_ms=39955 veil_ms=3407 frames=613 mean_dt_ms=63.94
  worst_dt_ms=27121.33`, 3,590 B, stderr 0 B, helpers 1,458,909 / 1,159,872 /
  7,950 B; 0 ERROR / 0 SCRIPT ERROR / 0 WARNING in stdout;
- 398 pack diff: 2,200 entries, 0 bad MD5, 4 differing entries with the stated
  sizes and hashes, string markers as stated, cache values and rotated order
  as stated (11.72 caches `SAME-AS-11.70`), no probes/tools/tests in the pack,
  22 game-side `qa_*` entries in both.

Corrections made in this audit (docs only, no code or build artefact touched):

1. **Duplicate-UID warning wording** (§4): "40 duplicate-UID warnings for
   gitignored `build/qa` copies" was incomplete. All 40 warnings involve
   gitignored `build/qa` copies, but 18 of them pair a **tracked** `tools/qa`
   source or fixture with a `build/qa` copy (22 are between two `build/qa`
   copies). The sentence now says so.
2. **Audit note** (§10): points to this audit and records the own rebuild
   result (byte-identical sealed EXE), the own gate and the docs-only
   correction.

Unverifiable from the retained files (limits, not errors): the cut's own
statement that the seal was re-checked after zipping (no separate log from the
cut; the seal passes `sha256sum -c` 19/19 now); that the cut's gate, build and
boot ran as one uninterrupted attempt (logs and timestamps are consistent with
one attempt).

## 6. Proven, not proven, and fit

**Proven from git, files and own runs:**

- Scope: `8bd2d37b..6376b9bb` = 12 files, 1,650+/5−; runtime change is
  `godot/world/meadow.gd` only (396, 8+/1−); probe `qa_396_story_vs_story.gd`
  not in the suite and not in the pack; test-wait changes only `qa_382` and
  `island_hours_smoke`; stamp `befc24f` two version lines only; record
  `6376b9b` docs only; the `godot/` tree of `6376b9b` equals `befc24f`.
- Seal and zip: hashes, sizes, `sha256sum -c` 19/19, `seal_check` exit 0,
  fresh extracts equal every file (0 mismatch, 0 extra, 0 missing, EXE `cmp`
  identical), zip has 20 entries and 0 backslashes; 11.71, 11.70, 11.69 and
  11.68 files unchanged.
- Binary provenance: own rebuild from clean HEAD `6376b9b` is byte-identical
  to the sealed EXE; pack diff 11.71 → 11.72 has 4 differing entries
  (`meadow.gdc` +114 B packed, 1 version byte in `project.binary`, two caches
  rotated back to the 11.70 order); all 2,200 pack entries pass MD5; own
  packed boots all exit 0 and report `godot-alpha.11.72`.
- Checks: own clean-tree gate at `6376b9b`: 76 entries, 3,461 PASS, 0 FAIL,
  exit 0, `tree=clean`, `SUITE PASSED`, per-log counts identical to the 398
  gate; `version_stamp` 9/0, `game_feel` 43/0, `reachability` 128/0,
  `voice_channel` 8/0; own 396 probe on the committed tree 23/0, exit 0.
- Teardown leak: absent in this audit's own boot pass (stderr 0 B on all
  three), present on window only in the 398 cut pass and on headless + GL in
  the 395 audit; intermittent at shutdown only, not fixed; all processes
  exited 0 with complete logs and stills.

**Not proven:**

- No child or human playtest; no controller, touch or ROG Ally hardware run.
- Audio not heard (all boots and probes use Dummy audio).
- Plain double-click launch of the EXE was not tested (boots use QA flags).
- The 396 story-vs-story probe ran on the editor project at committed HEAD
  `6376b9b` (its `godot/` tree equals the packed tree; the own rebuild is
  byte-identical to the seal), not inside the packed EXE (tools are excluded
  from the export pack). The packed EXE was only booted with the 170 and 294
  harnesses.
- No new performance A/B and no 45 fps floor claim for this cut; the 376/377
  numbers stand as recorded and were not re-measured.
- The teardown leak is not fixed; the audit's own boots were clean this time.
- GitHub CI was not run; no legal review.
- Known trade-offs carried from 396/397 are unchanged: the story-vs-story park
  runs only inside `_opening_arc()` with `play_started_ms > 0`; outside the arc
  a story line can still cut a story line; the single pending slot drops an
  older parked story line when a newer story beat arrives; the natural First
  Spark line waits about 2.7 s behind `story-open-three`; a story line via
  `_record` can still cut the non-story Leafwhisk clip; WAIT lines and
  `opening-spark-hint` behind an `opening-*` clip stay queued past the clip
  end; new non-story lines must avoid the `story-*`/`opening-*` markers.
- The clean gate of record ran after the first (dirty) run was set aside; the
  first run is retained under `godot/build/qa/399-audit/run1-dirty/` and its
  per-log counts are also identical to 398 (0 diffs).

**Fit:** the 11.72 build and its seal/zip are sound and ready to hand to the
son's playtest; 11.70 and older builds stay as before. The correction is
documentation only and does not change any build artifact.

## 7. Commits

- start HEAD = origin: `6376b9bbddd3d643a03c34039cab5dbbeaaf1035`
- audit commit (docs only: this file, `docs/qa/398-cut-11.72.md`,
  `HANDOFF.md`, `MISSION_STATE.md`) on top of `6376b9b`, pushed to
  `origin godot-development`.

## 8. Files

- `docs/qa/399-audit.md` — this record.
- `docs/qa/398-cut-11.72.md` — correction listed in §5 and audit note in §10.
- `HANDOFF.md`, `MISSION_STATE.md` — 399 checkpoint entries.
- `godot/build/qa/399/` — own clean-tree gate logs (`suite-summary.txt`, 76
  test logs) (ignored build output).
- `godot/build/qa/399-console.log` — own gate console (ignored build output).
- `godot/build/qa/399-audit/` — own tools (`packdiff399.ts`, `cache399.ts`,
  `compare399.ts`, `verify399.ps1`, `zipinfo399.ps1`, `boot399.ps1`,
  `perlog399.sh`), logs (`seal-hashes.txt`, `seal-sha256sum-c.txt`,
  `seal-check.txt`, `seal-after-sha256sum-c.txt`, `zipinfo.txt`, `verify-extract.txt`, `cmp.txt`,
  `cmp-398-sources.txt`, `extract-seal-sha256sum-c.txt`,
  `extract-zip-sha256sum-c.txt`, `record-compare.txt`, `pack-diff.txt`,
  `cache-swap.txt`, `per-log-compare.txt`,
  `per-log-compare-run1-dirty.txt`, `baseline-hashes.txt`, `older-after.txt`,
  `rebuild-import.log`, `rebuild-import.err`, `rebuild-export.log`,
  `rebuild-export.err`, `rebuild-compare.txt`, `boot.txt`,
  `gate-console-run1-dirty.log`), extracts (`extract-seal/`, `extract-zip/`),
  rebuild (`rebuild/StarlightHollow.exe`), own probe (`probe396/`), own packed
  boots (`boot/{h,w,gl}/`), set-aside first gate run
  (`run1-dirty/logs/`) (ignored build output).
