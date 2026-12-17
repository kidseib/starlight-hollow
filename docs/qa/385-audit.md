# 385 — independent audit of build 11.69 and its cut record

Date: 17 December 2026
Branch: `godot-development`
Start HEAD = origin: `ed8d88e7aae96a5dc81f94118621754953398e46` (tree clean),
version `godot-alpha.11.69`.
Audited: `docs/qa/384-cut-11.69.md`, the commits `6dd780c..ed8d88e` (bump
`945a186`, record `ed8d88e`), the seal `godot/build/windows-11.69-final/`,
the ally zip `godot/build/StarlightHollow-ally-11.69.zip`, the 384 gate,
probe, boot and vsync logs.
Own logs, tools and runs (gitignored): `godot/build/qa/385-audit/` —
`suite/`, `suite-console.log`, `boot/{h,w,gl}/`, `probe380-flow/`,
`probe382-speech/`, `probe383-speech/`, `vsync/`, `extract-seal/`,
`extract-zip/`, `rebuild/`, `pack/` (extracted pack entries),
`tools/` (`zipcheck385.ps1`, `packdiff385.ts`, `extract385.ts`,
`uidcache385.ts`, `compare385.ts`, `boot385.ps1`, `run_probe385.ps1`,
`run_vsync385.ps1`), `logs/` (hash, compare, pack and count outputs). No
runtime, art, story, collider, pin, version, export, seal or zip was changed
by this audit; the only repository changes are docs.

## Verdicts

| Area | Verdict | Summary |
| --- | --- | --- |
| 1. Scope | **PASS** | `6dd780c..ed8d88e` is 16 files, 3,369+/15−. Only runtime file is `godot/world/meadow.gd`, through `9b55dc1` (380, 20+/8−) and `dec760d` (382, 92+/6−); net diff 110+/12−. Also `godot/VERSION` + `godot/project.godot` (bump only, 1+/1− each), probes `qa_380_flow.gd` (+`.uid`) and `qa_382_speech_order.gd` (+`.uid`), neither in `run_suite.sh`; everything else docs. Version `godot-alpha.11.69` in both files; bump commit `945a186` touches only the two version lines. Start HEAD = origin `ed8d88e`, tree clean. |
| 2. Seal and zip | **PASS WITH CORRECTION** | EXE 211,761,400 B sha256 `977b0e110e15604fa90b448dc199dc2854949b85d20df6bbaeb5089be2a94741`; `BUILD.txt` 75 B sha256 `3f66937d…`; `SHA256SUMS` 19 lines 1,645 B sha256 `0acecb97…`; `sha256sum -c` 19/19 OK exit 0; `seal_check` exit 0 SEAL LOGS OK; 20 files, 2 dirs. Zip 135,671,173 B sha256 `8d266b08…`, 20 entries, 0 backslashes, 0 directory entries; fresh extract 20 files, every file equals the seal (0 mismatch, 0 extra, sizes equal), EXE `cmp` identical. 13 of 14 older-seal hashes in the record match; **the 11.68 zip hash in the record (and in 378 and 379) is wrong (62 chars, missing "ae")**; corrected docs-only (§5). Older seal/zip files themselves untouched. |
| 3. Binary matches the tree | **PASS** | Pack parse: 2,200 entries in both 11.68 and 11.69 EXEs, all entry MD5s valid (0 bad). Diff 11.68→11.69: only 4 entries differ — `world/meadow.gdc` (103,207→104,896 B), `project.binary` (1 byte: `godot-alpha.11.68`→`godot-alpha.11.69`), and two generated caches that only swap the `WindPuff`/`PaperSail` order. No probes in the pack. Own rebuild export from clean HEAD `ed8d88e` with the same Godot 4.7.2 EXE produced a **byte-identical** EXE (`cmp` identical, same sha256). Own packed boots from the seal: headless exit 0 (37/0), window exit 0 (38/0), GL fallback exit 0 (teardown error on stderr, pictures written). Opening speech fixes 380 + 382 are in the shipped binary. |
| 4. Checks | **PASS** | Own clean-tree suite on HEAD `ed8d88e`: 2026-12-17 15:49:09 UTC, tree=clean, 76 entries, 3,461 PASS, 0 FAIL, exit 0, SUITE PASSED; per-log PASS/FAIL counts identical to `384-gate`; `version_stamp` 9/0 at 11.69; `game_feel` 43/0; `reachability` 128/0 (126/126, 214 s). Own probes at HEAD: `qa_380_flow.gd` 12/0 (52 s, exit 0), `qa_382_speech_order.gd` 20/0 (58 s), 383 speech probe 23/0 (82 s). Own vsync diag: exit 0, 3/0, 50 s, uncapped 120 Hz, 8 states all `over22=0` (default 113.95 fps / 8.776 ms; cut's 118.97 / 8.405 is consistent with its log). |
| 5. Record | **PASS WITH CORRECTION** | All seal-table rows, gate/suite numbers, probe logs, boot logs, still sizes, vsync figures, commit times and diffstats match. Four wording/number errors corrected docs-only: (a) the `meadow.gd` line-count arithmetic; (b) the 383 probe log tail order; (c) the 11.68 zip hash (also in 378/379); (d) "GL process still exited 0" for both boot passes. All corrections are docs only; no build artefact changed. |

**11.69 is fit to hand to the son's playtest; no code fix is needed.**

## 1. Scope (commands and findings)

- Start: `git status --porcelain` empty; `HEAD` = `origin/godot-development` =
  `ed8d88e7aae96a5dc81f94118621754953398e46`; `git log --oneline -3`:
  `ed8d88e 384: record 11.69 cut and seal`, `945a186 384: stamp
  godot-alpha.11.69`, `e81cf7a 383: record the independent audit of 382 and
  its corrections`.
- `git diff --numstat 6dd780c..945a186` (the cut tree): 15 files, 2,977+/15−.
  `git diff --stat 6dd780c..ed8d88e`: 16 files, 3,369+/15− (the extra file is
  `docs/qa/384-cut-11.69.md`, 388 lines). `git diff --numstat
  e81cf7a..945a186`: `1 1 godot/VERSION`, `1 1 godot/project.godot` only.
  `git diff --stat 945a186..ed8d88e`: `HANDOFF.md` 2+, `MISSION_STATE.md`
  4+/1−, `docs/qa/384-cut-11.69.md` 388+ — docs only.
- Files under `godot/` changed since `6dd780c`: `godot/VERSION`,
  `godot/project.godot`, `godot/tools/qa/qa_380_flow.gd` (+`.uid`),
  `godot/tools/qa/qa_382_speech_order.gd` (+`.uid`), `godot/world/meadow.gd`.
  No other runtime, data, asset, export preset, credit, licence, suite list
  or CI file changed.
- `godot/world/meadow.gd`: `9b55dc1` (380) 20+/8−, `dec760d` (382) 92+/6−;
  net `6dd780c..945a186` diff **110+/12−** (the two commits touch two lines
  in common, so adding the per-commit counts gives 112+/14−, not the net
  figure). The record wrote "20+/8− and 92+/6− = 110+/12−"; corrected (§5).
- Probes: `qa_380_flow.gd` 432 lines + 1-line `.uid`, `qa_382_speech_order.gd`
  305 lines + 1-line `.uid`; neither appears in `godot/tools/qa/run_suite.sh`
  (grep 0 matches) and the export pack has 0 entries for `tools/`, `tests/`,
  `qa_380`, `qa_382`, `qa_383` (2,200 entries checked).
- `godot/VERSION` = `godot-alpha.11.69`; `godot/project.godot` line 6 =
  `config/version="godot-alpha.11.69"`. `git show --numstat 945a186` =
  `1 1 godot/VERSION`, `1 1 godot/project.godot`; the diff is only the two
  version strings. Nothing else is in the stamp commit.
- Docs changed since `6dd780c`: `docs/qa/378-cut-11.68.md`, `379-audit.md`,
  `380-first-five-flow.md`, `381-audit.md`, `382-opening-speech-order.md`,
  `383-audit.md`, `384-cut-11.69.md`, `HANDOFF.md`, `MISSION_STATE.md`.
- Commit times (UTC) in the record match each commit: `9b55dc1`
  11:32:24, `a547193` 11:57:13, `f698f22` 12:15:17, `6ca7f83` 12:37:19,
  `dec760d` 13:37:38, `d56e018` 14:01:26, `c993bf4` 14:23:31, `e81cf7a`
  14:46:17, `945a186` 14:48:30, `ed8d88e` 15:24:34.

## 2. Seal and zip (own checks)

Seal `godot/build/windows-11.69-final/`: 20 files in 2 directories
(`licenses/` 7 files, `logs/` 5 files).

| item | measured | record | result |
| --- | --- | --- | --- |
| `StarlightHollow.exe` | 211,761,400 B, sha256 `977b0e110e15604fa90b448dc199dc2854949b85d20df6bbaeb5089be2a94741` | same | match |
| `BUILD.txt` | 75 B, sha256 `3f66937da66b9a78b7623b8e90cdb6fef9d37a3ebfa65f961ee8f055157ac59a`, text `godot-alpha.11.69 / StarlightHollow.exe / 211761400 bytes / 2026-12-17 15:10 UTC` | same | match |
| `SHA256SUMS` | 19 lines, 1,645 B, sha256 `0acecb9730e4e60664ac63349dfb5b5b83cf736289ebd32aa71e50a5a6fc5857` | same | match |
| `sha256sum -c SHA256SUMS` | 19/19 OK, exit 0 (log `logs/seal-sha256sum-c.txt`) | 19/19 OK | match |
| `seal_check.ps1 -Seal` | exit 0; `SEAL LOGS OK`; headless 11,388 B (`ERROR=0 SCRIPT ERROR=0`), window 13,787 B, GL 3,589 B, build 1,903 B (`GATE OK=1 Built=1`), summary `exit=0` | same | match |
| seal folder after all own runs | 20 files, `sha256sum -c` exit 0 | — | unchanged |
| zip `StarlightHollow-ally-11.69.zip` | 135,671,173 B, sha256 `8d266b08b4b6a560ef3e682f5ea27a00fe0eb74b5ca76415c2915c5c8e96cd15`, 20 entries, 0 backslashes, 0 directory entries | same | match |
| zip entry sizes vs seal | 0 mismatches | — | match |
| fresh seal copy (`extract-seal/`) | 20 files, every hash equals the seal, EXE `cmp` identical | 20 files, 19/19 OK, identical | match |
| fresh zip extract (`extract-zip/`) | 20 files, every hash equals the seal (0 mismatches, 0 extra), EXE `cmp` identical | 20 files, 19/19 OK, identical | match |

Record-table machine check (`tools/compare385.ts`, log
`logs/compare-record-seal.txt`): the record's 20-row seal table has 0 size or
hash mismatches against the 19 files in `SHA256SUMS` plus the `SHA256SUMS` row
itself. Older-seal table (`logs/older-hashes.txt`, compared programmatically
in `logs/older-diff.txt`): 11.62–11.67 `SHA256SUMS` and zip hashes all match
the files; the 11.68 `SHA256SUMS` hash matches; the **11.68 zip hash did
not** as recorded — 62 hex digits missing "ae" — see §5. With that one typo
corrected, all 7 rows match the files. The 11.68 EXE (211,759,720 B, sha256
`32cbd1ac…`) and the other older files were not modified; the 11.68 zip still
carries its 02:27 local (10:27 UTC) timestamp and 135,669,009-byte size.

All own zip extraction and hash logs are in `godot/build/qa/385-audit/logs/`
(`zipcheck.txt`, `seal-sha256sum-c.txt`, `seal-check.txt`,
`compare-record-seal.txt`).

## 3. Binary matches the tree, and what the shipped pack holds

### 3.1 Own packed boots from the seal

Own runs (`tools/boot385.ps1`) used the sealed
`godot/build/windows-11.69-final/StarlightHollow.exe` with `--qa-out` and a
throwaway `--data-root` under `godot/build/qa/385-audit/boot/<mode>/`; the
seal was not written to. Run 15:49:42–15:51:21 UTC.

| boot | exit | checks | version | renderer / adapter | window | stdout ERROR / SCRIPT ERROR / WARNING | stderr | log |
| --- | ---: | --- | --- | --- | --- | --- | --- | --- |
| headless | **0** | 37 / 0 (`ok=true`) | `godot-alpha.11.69` | `forward_plus`, adapter blank | `(0, 0)` | 0 / 0 / 0 | 0 B | 11,400 B |
| window | **0** | 38 / 0 (`ok=true`) | `godot-alpha.11.69` | `D3D12 12_0 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics` | `(1920, 1050)` | 0 / 0 / 0 | 0 B | 13,856 B |
| GL fallback | **0** | no PASS/FAIL lines (294 harness) | `godot-alpha.11.69` | `OpenGL API 3.3.0 Core Profile Context 26.20.15.14.261022 - Compatibility - Using Device: ATI Technologies Inc. - AMD Radeon Graphics` | 1920×1050 | 0 / 0 / 0 | **250 B** | 3,589 B |

Timings: headless `falls_build_ms=921`; window `falls_build_ms=1233`, wrote 9
stills (1920×1050); GL fallback `ready_ms=5132`, `first_frame_ms=27657`,
`enter_ms=27705`, `control_ms=34201`, `veil_ms=2679`, `frames=718`,
`mean_dt_ms=47.99`, `worst_dt_ms=22407.05`, `START294 end`; helper files
`start-picture.png` 1,458,909 B (1920×1050), `control.png` 1,158,859 B,
`gl-dt.csv` 9,304 B. `first_frame_ms` is not printed by the headless or
window harness, and `falls_build_ms` is not printed by the GL harness.

### 3.2 GL fallback teardown leak

In my own GL run the process exited **0**, printed `START294 end`, and wrote
both pictures, while stderr held 250 bytes:

```
WARNING: 10 ObjectDB instances were leaked at exit (run with `--verbose` for details).
ERROR: 2 resources still in use at exit (run with --verbose for details).
```

That is the same intermittent teardown error the cut saw in both of its boot
passes (249 B each: `WARNING: 4 ObjectDB instances were leaked at exit` +
`ERROR: 2 resources still in use at exit`). Three recorded runs (cut pass 1,
cut pass 2, own run) all show it on GL fallback only; headless and window
stderr were 0 B in every recorded run. Where an exit code was recorded the
process exited 0 (cut pass 2, own run); the cut's first pass exit code was
never captured. It happens at shutdown, after both GL pictures are written,
and no in-game error appeared in stdout. It is harmless for play as stated,
but it is not fixed; the leaked-object count varies (4 or 10) while the
`ERROR: 2 resources still in use at exit` line is constant.

### 3.3 What differs between the 11.68 and 11.69 packs

Parsed the embedded PCK in both sealed EXEs (`tools/packdiff385.ts`,
`tools/extract385.ts`; logs `logs/pack-parse.txt`, `logs/pack-diff.txt`,
`logs/pack-extract.txt`). Both packs start at offset 109,175,808 (`GDPC`,
format 4, engine 4.7.2, file base 112), hold **2,200 entries**, and every
entry's data matches its stored MD5 in both EXEs (0 bad).

Only 4 of 2,200 entries differ between 11.68 and 11.69; 0 entries added, 0
removed:

| entry | 11.68 | 11.69 | judgement |
| --- | --- | --- | --- |
| `world/meadow.gdc` | 103,207 B, md5 `5ff5646b613dc891ff9debc8d10024b5` | 104,896 B, md5 `4715b525fec7fb6ae5aec52ff54ae08b`, sha256 `6070b17e39175dc38cb72d279deb4aa6258cdbeecc7e18d7a7d94021f2e601f5` | the one game-script change (decompressed 315,832→321,260 B) |
| `project.binary` | 12,259 B, md5 `795dd9a5…` | 12,259 B, md5 `10adff91…` | exactly 1 byte differs: version string `godot-alpha.11.68`→`godot-alpha.11.69` |
| `.godot/global_script_class_cache.cfg` | 13,576 B, md5 `3f8a46a3…` | 13,576 B, md5 `ca89c9ba…` | only `WindPuff` and `PaperSail` entries swapped order |
| `.godot/uid_cache.bin` | 69,583 B, md5 `c1638e2f…` | 69,583 B, md5 `64f7487e…` | 85 bytes differ near the end: the same `wind_puff.gd`/`paper_sail.gd` order swap, same UIDs |

`qa_380_flow.gd`, `qa_382_speech_order.gd`, `qa_383_*` and all of `tools/`
and `tests/` are absent from the pack (0 entries); `world/qa_170_build.gdc`
and `world/qa_294_start.gdc` are present (the boot harnesses).

### 3.4 Rebuild from HEAD

I exported the current clean tree (`HEAD` `ed8d88e`; `945a186..HEAD` is docs
only) with the same toolchain
(`.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --path godot
--import`, then `--export-release "Windows Desktop"` into
`godot/build/qa/385-audit/rebuild/`). Both exited 0, the tree stayed clean,
and the result is **byte-identical to the sealed EXE**:

```
977b0e110e15604fa90b448dc199dc2854949b85d20df6bbaeb5089be2a94741 *godot/build/qa/385-audit/rebuild/StarlightHollow.exe
977b0e110e15604fa90b448dc199dc2854949b85d20df6bbaeb5089be2a94741 *godot/build/windows-11.69-final/StarlightHollow.exe
REBUILD EXE IDENTICAL TO SEAL
```

The rebuild's stderr held the same warning classes the cut record names: the
Android `build-tools` notice (1), duplicate-UID warnings for gitignored
`build/qa` copies (19), and the engine's invalid-version-number warning for
`godot-alpha.11.69` (2). That supports the record's description of the cut's
stderr, though the cut's own stderr file was not kept.

**Proof chain:** the sealed EXE is exactly reproducible from `ed8d88e` (code
identical to the gate commit `945a186`); `ed8d88e` contains 380 (`9b55dc1`)
and 382 (`dec760d`) in `godot/world/meadow.gd`; in the pack the only game
script that differs from 11.68 is `world/meadow.gdc`; the version byte in
`project.binary` is `godot-alpha.11.69`. Therefore the opening speech fixes
from 380 and 382 are in the shipped EXE.

**Limit:** the speech probes live under `tools/qa/`, which is excluded from
the export pack, so they cannot be run inside the packed EXE; they ran on the
editor project at HEAD (§4).

## 4. Checks on the current clean tree

### 4.1 Own suite on HEAD `ed8d88e`

Command: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/385-audit/suite`, started
15:27:42 UTC, clean tree, no other edits made until the summary was written
(my audit draft was kept outside the tree in `godot/build/qa/385-audit/`).
Output `godot/build/qa/385-audit/suite/`,
`godot/build/qa/385-audit/suite-console.log`.

```
suite run 2026-12-17 15:49:09 UTC
commit=ed8d88e7aae96a5dc81f94118621754953398e46
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Runner process exit 0. Own recount: 76 logs, 3,461 `^PASS`, 0 `^FAIL`, one
expected `ERROR: FAIL` at `guard_fixture.log:55`; console 76 `ok` and 0
runner `FAIL`. Per-log PASS/FAIL counts are **identical to every log in
`384-gate`** (`diff` empty, `logs/suite-counts.txt` vs `gate-counts.txt`).
Key logs on this run: `version_stamp.log` 9 PASS / 0 FAIL,
`godot-alpha.11.69` on all three roads, `Version stamp smoke: 0 failure(s)`;
`game_feel.log` 43 PASS / 0 FAIL, `Game feel smoke: 0 failure(s)`;
`reachability.log` `REACH327_SUMMARY taken=126/126 failures=0`,
`QA qa_327_reach: 128 check(s), 0 failure(s), 214 s`.

### 4.2 Own speech probes at HEAD `ed8d88e`

Run one at a time after the suite, windowed, Dummy audio,
`STARLIGHT_QA_GRABBER=0`, editor project (`tools/run_probe385.ps1`; logs
`probe380-flow/`, `probe382-speech/`, `probe383-speech/`):

| probe | resolution | checks | failures | time | exit | stderr | fallback line |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `qa_380_flow.gd` | 1920×1050 | 12 | 0 | 52 s | 0 | 0 B | 0 |
| `qa_382_speech_order.gd` | 1280×720 | 20 | 0 | 58 s | 0 | 0 B | 1 |
| 383 audit speech probe | 1280×720 | 23 | 0 | 82 s | 0 | 0 B | 1 |

Own flow beats: `title` tick 5929 ms, `play` tick 6963 ms
(`title_to_play_ms=1034`), `first_story_line` at 0.23 s, `control` at 4.61 s
(`time_to_control_ms=4553`), `opening_ready` at 28.02 s (sunbeams=3),
`first_new_zone` at 45.32 s (`zone=grove`), done `sortie_s=47.3
since_init_s=51.6 zone=grove sunbeams=3 saved_lantern=true`; 14 stills, no
`Play button signal fallback`. These confirm the record's figures (flow 12/0
52 s; 382 probe 20/0 58 s; 383 probe 23/0 82 s).

### 4.3 Host vsync state

`qa_361_vsync_diag.gd` via `tools/run_vsync385.ps1` at 1920×1080, Dummy
audio: exit 0, 3 checks / 0 failures, 50 s, log 10,095 B, stderr 0 B, 0
ERROR, 0 SCRIPT ERROR. `AUD361_BOOT game_vsync=1 game_max_fps=0 focus=true
refresh=120 mode=0 win=1920x1080 screen=1920x1080 name=Windows`. Eight states
× 180 frames, `over22=0` in all, host CPU 0–22%:

| state | fps | ms | host CPU before → after |
| --- | ---: | ---: | --- |
| default | 113.95 | 8.776 | 10% → 0% |
| off_windowed_1920 | 129.87 | 7.700 | 3% → 3% |
| off_windowed_1920_reassert | 132.23 | 7.562 | 0% → 4% |
| off_fullscreen_borderless | 125.26 | 7.984 | 18% → 16% |
| off_fullscreen_exclusive | 127.63 | 7.835 | 7% → 10% |
| off_windowed_1280x720 | 190.08 | 5.261 | 16% → 22% |
| on_windowed_1920 | 119.79 | 8.348 | 14% → 15% |
| off_windowed_1920_again | 130.14 | 7.684 | 12% → 10% |

The host state matches the record (uncapped, refresh 120, focus true, all
`over22=0`); per-state fps differ slightly from the cut's session (default
118.97 / 8.405 there, 113.95 / 8.776 here), which is normal session variance.
No new performance A/B and no 45 fps floor claim is made for this cut; the
376/377 numbers stand as recorded.

## 5. Record verification and corrections

Every measured number in `docs/qa/384-cut-11.69.md` was checked against the
files, logs and own re-runs. Verified and matching:

- commit table and UTC times, scope stat lines (`15 files, 2,977+/15−`;
  `2 files, 2+/2−`), version values, 20-row seal table (19 files + sums row),
  `BUILD.txt`, build transcript hash/size/timestamps, `seal_check` block,
  zip size/hash/entry list, 11.62–11.67 older-seal hashes;
- gate summary and recount (76 logs, 3,461 PASS, 0 FAIL, `guard_fixture` line
  55, 76 console ok), `version_stamp` 9/0, `game_feel` 43/0, `reachability`
  128/0 (214 s), first log at 14:49:09 UTC and summary at 15:09:44 UTC;
- probe logs: 12/0 52 s, 20/0 58 s, 23/0 82 s, exit 0, stderr 0 B, flow beats
  and 14 stills, fallback counts (0/1/1);
- first boot pass numbers (headless `falls_build_ms=849`, window `1253`, GL
  `ready_ms=5191 first_frame_ms=32474 enter_ms=32793 control_ms=39963
  veil_ms=3345 frames=661 mean_dt_ms=59.33 worst_dt_ms=27157.45`, GL stderr
  249 B, h/w stderr 0 B); sealed second pass numbers (37/0, 38/0, 11,388 /
  13,787 / 3,589 B logs, `falls_build_ms=823` / `1204`, 9 window stills at
  1920×1050 with byte sizes 1,661,102–1,889,601, GL timings and 3 helper file
  sizes, stderr 249 B);
- vsync log size and all eight states' fps/ms/CPU/`frames=180`/`over22=0`, 378
  default 98.18 fps, statement of no new A/B.

Corrections made in this audit (docs only, no code or build artefact touched):

1. **`docs/qa/384-cut-11.69.md` §1, line-count arithmetic.** It read
   "20+/8− and 92+/6− = **110+/12−**" in the table row and "110+/12− together"
   in the note on the brief. Those commit counts sum to 112+/14−; the net
   `6dd780c..945a186` diff for `meadow.gd` is 110+/12− because two lines are
   touched by both commits. Both sentences now give the net diff 110+/12− and
   note that the per-commit counts sum to 112+/14−. The same wording was
   corrected in the 384 `HANDOFF.md` and `MISSION_STATE.md` entries.
2. **`docs/qa/384-cut-11.69.md` §3, probe log ending order.** It said the 383
   probe's log ends on the `SPEECH383 ... opening-three ...` teardown line
   after the summary. The log actually ends on the summary line `QA
   qa_383_speech_order: 23 check(s), 0 failure(s), 82 s`; the last two
   `SPEECH383` lines (opening-three end, honey start at 84,758 ms) are just
   before it. Sentence corrected.
3. **`docs/qa/384-cut-11.69.md` §5 older-seal table, 11.68 zip hash.** The
   recorded value had only 62 hex digits (`7384c45ebee5d4f2131f07c15f80496c80e9974e1c9cfb5f347c008f42eb3b`,
   missing "ae"). The actual 11.68 ally zip sha256 is
   `7384c45ebee5d4f2131f07c15fae80496c80e9974e1c9cfb5f347c008f42eb3b`
   (135,669,009 B). The same 62-digit value appears in
   `docs/qa/378-cut-11.68.md` line 174 and twice in `docs/qa/379-audit.md`
   (lines 28 and 105); all four occurrences were corrected. The 11.68 zip
   file itself is unchanged.
4. **GL teardown exit wording (both boot passes).** `docs/qa/384-cut-11.69.md`
   §6 leak paragraph said "The GL process still exited 0" after saying the
   leak appeared in both passes; the cut's first pass never recorded an exit
   code. The paragraph now says "In the sealed second pass the GL process
   exited 0 ...; the first pass exit code was not recorded". The 384
   `HANDOFF.md` and `MISSION_STATE.md` entries were clarified the same way.

Unverifiable from the retained files (not wrong, recorded as limits): the
cut's own build-command stderr text (stderr was not captured by `-Transcript`;
my rebuild's stderr shows the same warning classes); the method detail
".NET `ZipFile.ExtractToDirectory`" for the cut's own extract (the result is
verified identical by my extract); the claim that the seal was re-checked at
the cut after all probe runs (no log of that check; seal file times predate
the probe runs and the seal passes `sha256sum -c` now). The 379 audit's own
pass over the 11.68 zip did not catch the 62-digit hash typo; it is fixed
here.

## 6. Proven, not proven, and fit

**Proven from git, files and own runs:**

- Scope: `6dd780c..ed8d88e` = 16 files, 3,369+/15−; runtime change is
  `godot/world/meadow.gd` only (`9b55dc1` + `dec760d`; net 110+/12−); version
  bump is two version lines in `945a186`; probes are not in the suite and not
  in the pack; all other changes are docs.
- Seal and zip: hashes, sizes, `sha256sum -c` 19/19, `seal_check` exit 0,
  fresh extracts match every file, zip has 20 entries and 0 backslashes.
- Binary provenance: own rebuild from HEAD `ed8d88e` is byte-identical to the
  sealed EXE; pack diff 11.68→11.69 has 4 differing entries (`meadow.gdc`,
  version byte in `project.binary`, two cache order swaps); all 2,200 pack
  entries pass MD5; own packed boots all exit 0 and report
  `godot-alpha.11.69`.
- Checks: own clean-tree suite on HEAD: 76 entries, 3,461 PASS, 0 FAIL,
  exit 0, tree=clean, SUITE PASSED, identical per-log counts to the cut gate;
  `version_stamp` 9/0, `game_feel` 43/0, `reachability` 128/0; own probes
  12/0, 20/0, 23/0; own vsync diag 3/0, uncapped 120 Hz, all states
  `over22=0`.
- GL fallback teardown leak is intermittent, appears at shutdown only, and
  every run with a recorded exit code exited 0 with both pictures written.

**Not proven:**

- No child or human playtest; no controller, touch or ROG Ally hardware run.
- Audio not heard (all boots and probes use Dummy audio).
- Plain double-click launch of the EXE was not tested (boots use QA flags).
- The speech probes ran on the editor project at HEAD, not inside the packed
  EXE (tools are excluded from the export pack).
- No new performance A/B; no 45 fps floor claim for this cut or a slow host.
- The GL teardown leak is not fixed (reproduced in this audit with exit 0).
- GitHub CI was not run; no legal review.
- Host frame rates vary between sessions; only this audit's measured values
  are reported here.

**Fit:** the 11.69 build and its seal/zip are sound and ready to hand to the
son's playtest. The corrections are documentation only and do not change any
build artifact.

## 7. Commits

- start HEAD = origin: `ed8d88e7aae96a5dc81f94118621754953398e46`
- audit commit (docs only: this file, `docs/qa/384-cut-11.69.md`,
  `docs/qa/378-cut-11.68.md`, `docs/qa/379-audit.md`, `HANDOFF.md`,
  `MISSION_STATE.md`) on top of `ed8d88e`, pushed to
  `origin godot-development`.

## 8. Files

- `docs/qa/385-audit.md` — this record.
- `HANDOFF.md`, `MISSION_STATE.md` — 385 checkpoint entries; 384 entries
  clarified.
- `docs/qa/384-cut-11.69.md`, `docs/qa/378-cut-11.68.md`,
  `docs/qa/379-audit.md` — docs corrections listed in §5.
- `godot/build/qa/385-audit/` — own logs, extracts, pack dumps, rebuild and
  helper scripts (ignored build output).
