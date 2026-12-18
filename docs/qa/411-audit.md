# 411 — full independent audit of build 11.73 and its cut record

**Verdict: PASS WITH CORRECTIONS.** The build, seal, zip, gate, pack and boots
match the 410 record in every number checked. No number in
`docs/qa/410-cut-11.73.md` is false. Four wording corrections were applied
docs-only (§8). A fresh independent rebuild from clean HEAD produced a
byte-identical EXE (`45586650…`), which closes the "no independent rebuild" gap
the record listed as not proven. The teardown leak is still open and
intermittent; the stray-tree trap can recur; no playtest or hardware run exists.

Audit only: no runtime, test, probe, smoke, version, export, seal or zip file
changed. Own logs, tools, fresh copies, extracts, boots and rebuild are in the
gitignored `godot/build/qa/411-audit/`.

## 1. Scope and history `7c9e25d..HEAD`

Start HEAD was `074e6a882d55b00261d702f38b81343bf3845560`, equal to
`origin/godot-development` (0 ahead / 0 behind), tree clean. `git log
7c9e25d..HEAD` lists exactly **2 commits**:

| commit | time (PST, UTC−8) | UTC | change |
| --- | --- | --- | --- |
| `94795d505cbbd25b8954d5dc02469fb2d59fe928` | 18 Dec 09:22:14 | 17:22:14 | `410: stamp godot-alpha.11.73` — `godot/VERSION` 1+/1− and `godot/project.godot` line 6 1+/1− only (`godot-alpha.11.72` → `godot-alpha.11.73`), nothing else |
| `074e6a882d55b00261d702f38b81343bf3845560` | 18 Dec 09:58:36 | 17:58:36 | `410: record 11.73 cut and seal` — `docs/qa/410-cut-11.73.md` 454+, `HANDOFF.md` 2+, `MISSION_STATE.md` 3+/1− only |

`git diff --shortstat befc24f..94795d5` (since the 11.72 stamp) = **40 files,
6,155+/71−**; the 24-row commit table in the 410 record matches `git log
befc24f..94795d5` commit for commit (24 of 24 hashes equal). `git diff
94795d5..HEAD -- godot/` is empty: the record commit changed no `godot/` file.

Version strings in tracked `godot/` files: `godot/VERSION` line 1 and
`godot/project.godot` line 6 both read `godot-alpha.11.73`; a grep for
`godot-alpha.11.7[0-9]` in tracked `godot/` (excluding the ignored `build/`)
finds only those two lines. No other version string.

Changes under `godot/` since the 11.72 stamp (`befc24f..94795d5`):

- Runtime: `godot/world/meadow.gd` 88+/6− (400 comment 1/1; 402, 404, 406, 408
  speech rules), `godot/world/adventure/found_secret.gd` 16+/15− (400 comments
  only — own read of the diff: every changed line is a `##` comment),
  `godot/world/qa_first_five.gd` 9+/2− (400 harness guards: `is_inside_tree()`
  check and `ArrayMesh` guard for `surface_get_format`).
- Tests (wait-only): `narration_smoke.gd` 8+, `quest_campaign_smoke.gd` 7+,
  `slice_smoke.gd` 8+.
- QA tools/probes: `qa_base.gd` 35+/1−, `first_five.ps1` 30+/19−, new
  `qa_401_guard_test.ps1` 106+, new `qa_401_fixture_helper_crash.gd` 29+ + `.uid`;
  `qa_392_opening_speech.gd` 4+/3−, `qa_396_story_vs_story.gd` 16+/13−; new
  probes `qa_402` 536+ + `.uid`, `qa_404` 515+ + `.uid`, `qa_406` 390+ + `.uid`,
  `qa_408` 531+ + `.uid` (none in `run_suite.sh` or `qa.ps1`).
- Blender tool docstrings: `build_market_lantern.py` 1/1,
  `build_meadow_sun_gate.py` 1/1.
- Docs: `docs/qa/315-guard-holes.md` 22+/7−, records/audits 398–409,
  `HANDOFF.md`, `MISSION_STATE.md`.

Commits `2ed3b6e..7c9e25d` (the 409 audit pass) are docs only (`docs/qa/409-audit.md`
405+, `docs/qa/408-parked-clip-guard.md` corrections, `HANDOFF.md`,
`MISSION_STATE.md`), and `git diff 7c9e25d..94795d5` is the stamp only. No
code or art change exists beyond the 400–408 commits already audited in
403/405/407/409.

## 2. Gate `build/qa/410`

`godot/build/qa/410/suite-summary.txt` (mtime 18 Dec 17:45:04 UTC):

```
suite run 2026-12-18 17:45:04 UTC
commit=94795d505cbbd25b8954d5dc02469fb2d59fe928
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Own recount: 76 `*.log` files in the folder, 3,461 `^PASS` lines, 0 `^FAIL`
lines; `410-console.log` has 76 `ok` lines and 0 `FAIL` lines, ends `SUITE
PASSED`; `410-work/gate-exit.txt` = `0`. The only failure text is the expected
loud-crash fixture in `guard_fixture.log` lines 55 and 62
(`ERROR: FAIL: ...`, fixture exit 1, runner `ok guard_fixture (expected loud
crash: exit=1 failures=2)`). `quest_campaign.log` completed 214 PASS / 0 FAIL
(`Quest campaign smoke: 0 failure(s)`); no hang.

Times: stamp commit 17:22:14 UTC < first log mtime 17:24:03 UTC (`slice.log`,
09:24:03 PST) ≤ last log 17:45:04 UTC (`quest_campaign.log`) = summary write
17:45:04 UTC < transcript 17:49:49–17:50:49 UTC < record commit 17:58:36 UTC.
The gate ran after the stamp and before the record commit.

Key logs, own read: `version_stamp` 9/0 (`PASS: VERSION and the running engine
agree (godot-alpha.11.73 vs godot-alpha.11.73)`, `PASS: project.godot's text and
the running engine agree`, `Version stamp smoke: 0 failure(s)`), `game_feel`
43/0, `reachability` 128/0 (`REACH327 summary: 126/126 taken, 0 failures`,
`214 s`), `voice_channel` 8/0 (`17 s`), `quest_campaign` 214/0, `slice` 20/0.

## 3. Seal, zip and older builds

### Seal `godot/build/windows-11.73-final/`

- 20 files on disk. Every row of the 19-file seal table in the 410 record
  matches my own recomputed size and sha256 (diff empty); `SHA256SUMS` itself
  is 19 lines, 1,645 bytes, sha256
  `5dfaee1474f6a033b2d9a494b29723cd1d69b9928cc475abe323bded15ba28c7`.
- `sha256sum -c SHA256SUMS`: exit 0, 19/19 OK in place; exit 0, 19/19 OK in my
  own fresh copy `411-audit/fresh-seal/` (20 files).
- `seal_check.ps1 -Seal` run by me: exit 0, `SEAL LOGS OK: headless, windowed,
  fallback, build console and the gate summary are all present` — in place and
  on `411-audit/fresh-seal/`.
- `BUILD.txt`: 75 bytes, sha256
  `8f5d1ea633a27debbb6b9b476f7004f35b133908a4abc1c3c2cc550eb694ce16`; content:
  `godot-alpha.11.73` / `StarlightHollow.exe` / `211765032 bytes` /
  `2026-12-18 17:50 UTC`.
- `StarlightHollow.exe`: **211,765,032 bytes**, sha256
  `455866503cc4804f1795a4404ac67893b6d607487d770ded5777f41cdd2590e2`.
- Sealed logs equal the 410 outputs (`cmp` identical): `logs/build.log` =
  `410-build-console.log` (sha256
  `e2de3b5b2b0555f0fe7ac36c8cd77f308825fba3255e3524fdaf3739c2f824fa`, start
  `20261218094949`, end `20261218095049`, `GATE OK` line present), `logs/headless.log`
  = `410/boot/h/headless.log` (11,704 B), `logs/window.log` =
  `410/boot/w/window.log` (13,981 B), `logs/gl-fallback.log` =
  `410/boot/gl/gl-fallback.log` (3,590 B), `logs/suite-summary.txt` =
  `410/suite-summary.txt` (169 B).

### Ally zip `godot/build/StarlightHollow-ally-11.73.zip`

- **135,673,803 bytes**, sha256
  `2c750eb0bc0ec8bebf3daa7f642f4742584a1c85a27c67b55fcc85cc36bcad9b`.
- `unzip -Z1`: 20 entries, 0 backslashes; the entry set equals the seal's file
  set (diff empty). All separators are forward slashes (`licenses/…`, `logs/…`).
- My own extraction to `411-audit/fresh-zip/`: 20 files, `sha256sum -c
  SHA256SUMS` exit 0 (19/19 OK); `cmp` of the extracted EXE against the seal
  EXE is identical.

### Older builds 11.68–11.72

My own hashes match the 410 record and `sha256sum -c` is 19/19 OK in each seal
(0 bad lines):

| build | zip sha256 | zip bytes | `SHA256SUMS` sha256 | EXE sha256 | EXE bytes |
| --- | --- | ---: | --- | --- | ---: |
| 11.72 | `12bd72e85825b48fdeada388bc0e33f2eeb9798ac9cf267d98ab3322eb1a7dba` | 135,672,870 | `1d4467c6…` | `73374f8b…` | 211,763,784 |
| 11.71 | `df4fdfa8c89a3c125bc843854f6fc6cc7dfe17ac7a2f67c922d9edde8aa37f1d` | 135,672,793 | `786073a0…` | `2a3d62ba…` | 211,763,672 |
| 11.70 | `c73e5de8b500898b8f90d7d952c90011340f7ecf27d1174825a1c5f243bfeb52` | 135,672,504 | `bf21e77b…` | `4a1d5696…` | 211,763,240 |
| 11.69 | `8d266b08b4b6a560ef3e682f5ea27a00fe0eb74b5ca76415c2915c5c8e96cd15` | 135,671,173 | `0acecb97…` | `977b0e11…` | 211,761,400 |
| 11.68 | `7384c45ebee5d4f2131f07c15fae80496c80e9974e1c9cfb5f347c008f42eb3b` | 135,669,009 | `fe2f6012…` | `32cbd1ac…` | 211,759,720 |

`git ls-files` has 0 seal or zip paths (they are ignored build output); `git
status --porcelain` is empty.

## 4. Pack 11.72 → 11.73 (own parser)

Own reader `godot/build/qa/411-audit/tools/pack411.ts`, `extra411.ts`,
`list411.ts`; output `pack.txt`, `extra.txt`, `list.txt`, `names-11.72.txt`,
`names-11.73.txt`. Both EXEs: PCK `GDPC` at 109,175,808, file base 109,175,920,
format 4 / engine 4.7.2, 2,200 entries parsed, 0 stored-MD5 mismatches, 12 tail
bytes. Directory start 211,524,992 (11.72) vs 211,526,240 (11.73); end
211,763,772 vs 211,765,020.

**0 added, 0 removed, all 2,200 entry names identical** (`diff` of name lists
empty); **6 entries changed**:

| entry | 11.72 | 11.73 | measured difference |
| --- | --- | --- | --- |
| `world/meadow.gdc` | 107,278 B md5 `17a54fd0…` sha256 `e208c38e…` | 108,348 B md5 `4887d81f…` sha256 `11f55bf4…` | +1,070 B; 106,756 packed bytes differ; decompressed 328,280 → 331,900 B (raw sha256 `2da615abf94b7374d73cf60bbb7b2d9bf4390580cebc6be930293543dfafbf7b`), 161,438 differing bytes span 0..328,277; new raw strings vs 11.72: exactly `leafwhisk_story_waits`, `parked_story_waits`; none removed |
| `world/adventure/found_secret.gdc` | 7,455 B md5 `61846686…` sha256 `9f9ad657…` | 7,488 B md5 `5ea6a862…` sha256 `21b70889…` | +33 B; 7,382 of the 7,454 compared bytes differ (span 19..7454); source diff is comments only (400) |
| `world/qa_first_five.gdc` | 45,460 B md5 `6d52a928…` sha256 `91708802…` | 45,604 B md5 `ebc9761b…` sha256 `acad22d2…` | +144 B; 45,228 bytes differ; source diff is the two 400 harness guards |
| `project.binary` | 12,259 B md5 `2dc5b5a4…` | 12,259 B md5 `d3ba932e…` | exactly 1 byte at offset 121: `a.11.72` → `a.11.73` |
| `.godot/global_script_class_cache.cfg` | 13,576 B md5 `3f8a46a3…` | 13,576 B md5 `b1ecbed5…` | 439 bytes differ span 13121..13567; **byte-identical to 11.71** (own check of 11.71 EXE: true) |
| `.godot/uid_cache.bin` | 69,583 B md5 `c1638e2f…` | 69,583 B md5 `fe3e1dff…` | 88 bytes differ span 69472..69579; **byte-identical to 11.71** (own check: true) |

Entry classes are the same in both packs: 0 `tools/` entries, 0 `tests/`
entries, 0 names with `qa_40x` (`qa_402/404/406/408/401`), 22 `qa_*` entries =
11 harness scripts as `.gd.remap` + `.gdc` (`qa_170_build`, `qa_219_entry`,
`qa_294_start`, `qa_benchmark`, `qa_clock`, `qa_draw_groups`, `qa_first_five`,
`qa_full_campaign`, `qa_hollow_finale`, `qa_move_toys`, `qa_new_beats`), 0
screenshot entries. The two entries whose names contain `probe` are the game
script `world/ground_probe.gd.remap` and `world/ground_probe.gdc`, in both
packs. The 18 `.ctex` entries under `.godot/imported/` are tracked game
textures (bark, cloud, dog, hat, honeybee, leaf, meadow ground/detail, page
0–2, player palette, star, icon, start picture, sun) in both packs; the same
packs also hold 18 image `.import` entries, 853 `.ogg.import` entries and 2
`.png` files (`assets/starlight-icon.png`, `assets/start_picture.png`). A naive
grep for `probe` or `386` hits only these game assets; no probe or screenshot
entry exists in either pack.

### Stray tree and first-export archive

- `godot/godot/` is absent; no other nested `godot` directory exists. The
  preserved copy `godot/build/qa/410-work/stray-godot-tree/` holds 66 files: 32
  probe PNGs + 32 PNG `.import` files under
  `build/qa/{406,408}-work/regress/probe386-rerun/`, plus 2 small logs
  (`build/qa/332-guard/refuse-transcript.log`,
  `build/qa/346-suite-run.txt`).
- Own parse of `410-work/first-export-with-stray/StarlightHollow.exe`:
  254,368,056 bytes, sha256
  `117d41c460d580af059a34816acd78104b420f449caf9de770edc571cba0d779`, 2,264
  entries, 0 bad MD5; vs 11.72: 64 added, 0 removed, 6 changed (the same 6),
  size delta +42,604,272 B; added = 32 `.ctex` + 32 `.png.import` (16 under
  `406-work`, 16 under `408-work`). Archived `BUILD.txt` reads
  `2026-12-18 17:47 UTC`; the archive holds no logs directory.

## 5. Do the packed bytes carry the 402/404/406/408 rules?

What I could prove:

1. **Independent rebuild is byte-identical.** From clean HEAD `074e6a8` (whose
   tracked `godot/` tree equals the stamp `94795d5`, `git diff` empty) I ran
   `.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --path godot
   --import` (exit 0) and `--headless --path godot --export-release "Windows
   Desktop" godot/build/qa/411-audit/rebuild/StarlightHollow.exe` (exit 0). The
   result is **211,765,032 bytes, sha256
   `455866503cc4804f1795a4404ac67893b6d607487d770ded5777f41cdd2590e2`**, `cmp`
   identical to the sealed EXE. This is a direct engine export, not the guarded
   `build.ps1` (Assert-Gate was verified separately in §2; it cannot run on
   record HEAD because the gate names the stamp commit).
2. **The source that built it is the audited source.** 403/405/407/409 audited
   the 402/404/406/408 edits in `godot/world/meadow.gd`; no commit after the
   stamp changes any `godot/` file; the stamp changes only version strings. So
   the packed `meadow.gdc`, `found_secret.gdc` and `qa_first_five.gdc` are the
   compiled forms of those exact audited files.
3. **Packed string evidence.** Decompressed `world/meadow.gdc` in the 11.73
   EXE has exactly two new raw strings vs 11.72: `leafwhisk_story_waits`
   (406/408 reason) and `parked_story_waits` (408 reason); `SPEECH388`,
   `story_waits`, `non_story_cuts_story`, `owner_slot_full_story` are in both;
   `SPEECH392`, `SPEECH396`, `SPEECH408`, `MEASURE396`, `qa_402`, `qa_404`,
   `qa_406`, `qa_408`, `qa_401`, `probe386`, `386-01` are in neither;
   identifiers `_parked_story_waits` and `_leafwhisk_story_waits` are stripped
   from both compiled scripts.

What I could not prove inside the packed EXE:

- No speech probe (`qa_402`, `qa_404`, `qa_406`, `qa_408`) or test script is in
  the pack (0 entries, by design), so **no behavioural speech probe ran inside
  the packed EXE**. The packed boots exercise `qa_170_build` (37/38 checks) and
  `qa_294_start` only.
- GDScript bytecode was not disassembled; the proof that the packed logic is
  the audited 402/404/406/408 code is the byte-identical rebuild from the
  audited source plus the string evidence, not a run of the speech rules in
  the packed binary.
- No child or human playtest exists for this build.

## 6. Own packed boots of the 11.73 EXE

Script `411-audit/tools/boot411.ps1`; sealed EXE with `--qa-out` and throwaway
`--data-root` under `411-audit/boot/{h,w,gl}`, so the seal was not written.
One pass, all three exit 0.

| boot | exit | result | log | stdout ERROR / SCRIPT ERROR / WARNING | stderr |
|---|---:|---|---|---|---|
| headless `--headless --qa-build-170 --qa-no-focus-pause --audio-driver Dummy` | 0 | `version=godot-alpha.11.73 renderer=forward_plus`, `ok=true checks=37 failures=0`, `falls_build_ms=829`, no stills | 11,717 B | 0 / 0 / 0 | **133 B**: `WARNING: 6 ObjectDB instances were leaked at exit` + `at: cleanup (core/object/object.cpp:2536)`; no `ERROR` line |
| window `--qa-build-170 --resolution 1920x1080 --qa-no-focus-pause --audio-driver Dummy` | 0 | `version=godot-alpha.11.73 renderer=forward_plus adapter=AMD Radeon Graphics window=(1920, 1050)`, `ok=true checks=38 failures=0`, `falls_build_ms=1171`, 9 stills | 14,047 B | 0 / 0 / 0 | **0 B** |
| GL fallback `--qa-start294 --qa-tag=gl --resolution 1920x1080 --qa-no-focus-pause --audio-driver Dummy --rendering-method gl_compatibility --rendering-driver opengl3` | 0 | `OpenGL API 3.3.0 Core Profile Context 26.20.15.14.261022 - Compatibility - Using Device: ATI Technologies Inc. - AMD Radeon Graphics`; `START294 begin tag=gl lum=false window=1920x1050 ready_ms=4642`; `first_frame_ms=25748 enter_ms=25794 control_ms=32238 veil_ms=2611 frames=790 mean_dt_ms=41.81 worst_dt_ms=20991.93 lum_frames=0 near_black=0`; `START294 end` | 3,590 B | 0 / 0 / 0 | **0 B** |

Window stills (9, 1,661,184–1,889,535 B): 170-01 1,753,418; 170-02 1,747,486;
170-03 1,763,632; 170-04 1,844,410; 170-05 1,868,716; 170-06 1,889,535; 170-07
1,776,211; 170-08 1,661,184; 170-09 1,789,686 B. GL helper files:
`start-picture.png` 1,458,909 B, `control.png` 1,155,227 B, `gl-dt.csv` 10,214
B.

### Teardown leak (as it is)

The intermittent exit teardown leak appeared in this audit pass on the
**headless boot only** (stderr 133 B, `WARNING: 6 ObjectDB instances were leaked
at exit`, no `ERROR` line); window and GL fallback stderr were **0 B** this
pass. The 410 boot pass saw it on GL fallback only, with a harder stderr:
250 B including `ERROR: 2 resources still in use at exit`. All processes
exited 0 with complete logs and stills. The leak is intermittent, appears only
at shutdown and is not fixed.

## 7. Honesty of `docs/qa/410-cut-11.73.md`

Every number in the record was recomputed from disk and matches:

- history: start HEAD `7c9e25d`, stamp `94795d5` only two version files (1/1
  each), record `074e6a8` docs only; scope 40 files / 6,155+/71−; 24 commits
  and 24 table hashes; `VERSION`/`project.godot` read `godot-alpha.11.73`;
- gate: folder, summary fields, 76 logs / 3,461 PASS / 0 FAIL, exit 0, console
  76 ok / 0 FAIL, key log numbers, log times between stamp and record;
- export: `GATE OK` line, transcript bytes/hash/start/end, build stderr 94 lines
  (44 UID warnings all pairing two `res://build/qa` paths, 2 invalid-version
  warnings, 2 Android notices, 0 `ERROR` lines), stdout 291,800 B, `BUILD.txt`
  and EXE bytes/hashes, credits/licence hashes unchanged from 11.72;
- seal: 20 files, all 19 file rows, `SHA256SUMS` 19 lines/1,645 B/hash, sealed
  logs equal the 410 logs, `seal_check`, fresh copies/extracts 19/19 OK;
- zip: size, sha256, 20 entries, 0 backslashes, entry set = seal set;
- older builds: all 5 zips, `SHA256SUMS`, EXE and `BUILD.txt` hashes; 11.72 zip
  `12bd72e8…`; no tracked seal/zip files;
- pack: 2,200 entries both, 0 added/removed, the same 6 changed entries with
  the same byte sizes/deltas, cache values, 2 new strings, 0 probe/test/tool
  entries, 22 `qa_*` entries = 11 harness scripts;
- stray tree: 66 files preserved, 2,264-entry first export, 64 added (32
  `.ctex` + 32 `.png.import`), +42.6 MB, archived EXE sha `117d41c4…`, filter
  and ignore rules unchanged;
- boots: all 410 boot log numbers and still sizes match its logs.

Claimed but not independently checkable from disk (no contradiction found):

- "One run, no failed or discarded attempt" for the gate and the single boot
  pass: the folders hold one set of logs with no earlier attempt in them.
- The first export's 09:46:24–09:47:10 PST window: its transcript was
  overwritten by the clean re-export and is not kept. The archived `BUILD.txt`
  (`17:47 UTC`) and archived EXE hash do match the record. The record now says
  this in §4.
- The explanation of how the nested `godot/godot/` tree was created (probes
  writing a repo-relative path): paths and timestamps fit, but no recorded
  command proves it. The record now calls it the likely cause.
- The 398/395 leak history line is carried from earlier records; not rechecked
  here.

Corrections applied to the 410 record, docs only (§8 below):

1. §4 first export: state that the first transcript was overwritten and is not
   kept; the 09:46–09:47 PST times come from the cutting run and cannot be
   re-checked from disk.
2. §4 stray-tree cause: mark as likely cause, not a recorded fact.
3. §7 `found_secret.gdc` row: add the measured byte diff (7,382 of 7,454 bytes,
   span 19..7454) and mark the "comments shift line data" explanation as likely,
   not disassembled.
4. §7: clarify that the only two `probe` names are `world/ground_probe.gd`
   (`.remap` + `.gdc`) in both packs and that the 18 `.ctex` entries are game
   textures; §8 and §10 updated for the audit's own rebuild and audit result.
5. §10: replace "No independent audit of 11.73 yet" with this audit's note.

## 8. Proven, claimed, false, open

**Proven by this audit (own commands, hashes, parses, boots, rebuild):**

- History, scope, version bump and clean record commit as stated in §1.
- Gate summary and logs match 76 entries / 3,461 PASS / 0 FAIL / exit 0 /
  tree=clean, commit = stamp, after the stamp commit.
- Seal 20 files, all hashes, `seal_check` exit 0 in place and on my fresh copy,
  19/19 OK in place, fresh copy and fresh zip extract; zip 135,673,803 B sha
  `2c750eb0…`, 20 entries, 0 backslashes, EXE identical to seal.
- Older 11.68–11.72 seals and zips unchanged; 11.72 zip `12bd72e8…`; 0 tracked
  seal/zip files; tree clean.
- Pack 2,200 entries both, 0 added/removed, 6 changed with the measured byte
  deltas, caches byte-identical to 11.71, 0 test/probe/tool/screenshot entries,
  0 `qa_402/404/406/408` names or strings, 22 old `qa_*` entries = 11 harness
  scripts; `godot/godot` gone and the 66-file stray copy kept; first-export
  archive as recorded.
- Own packed boots: headless 37/0, window D3D12 38/0 (9 stills), GL fallback
  full `START294` run with `START294 end`; all exit 0, stdout 0 ERROR / 0
  SCRIPT ERROR / 0 WARNING; stderr headless 133 B (ObjectDB WARNING), window
  and GL 0 B this pass.
- Independent rebuild from clean HEAD: EXE byte-identical to the seal, so the
  packed bytes are the compiled output of the audited tree; `meadow.gdc`
  carries the two new reason strings and no probe strings.

**Claimed by 410 and confirmed:** every numeric claim listed in §7.

**False or overstated in the 410 record:** no numeric error found. Wording
corrected docs-only: unverifiable first-export times and likely-cause phrasing
(§4), `found_secret.gdc` byte evidence and likely-cause phrasing (§7), `probe`
name/ctex clarity (§7), rebuild status (§8/§10).

**Still open (none caused by this audit; not fixed):**

- Intermittent exit teardown leak (seen in this pass on headless only, 133 B
  `WARNING: 6 ObjectDB instances were leaked at exit`, no `ERROR` line; in the
  410 pass on GL fallback only, 250 B including `ERROR: 2 resources still in
  use at exit`). Not fixed.
- Stray-tree hygiene: `godot/godot/` is gone, but the export `exclude_filter`
  (`build/*`) and ignore rules are unchanged, so a future probe writing
  `godot/build/qa/...` from the repo root can recreate the same trap.
- No speech probe or test runs inside the packed EXE (0 such entries by
  design); speech behaviour in the pack is proven only through the audited
  source, the byte-identical rebuild and string evidence.
- Teardown/performance: no new performance A/B and no 45 fps claim; GL fallback
  numbers are warm-up shaped (own run 25.7 s first frame, 21.0 s worst frame).
- No child/human playtest, no controller/touch/ROG Ally hardware run, no audio
  listening (Dummy driver), no double-click launch (QA flags only).
- Carried 402/404/406/408 trade-offs from `docs/qa/409-audit.md` §9 unchanged:
  outside the protected arc `_queue_or_record` queues a story line instead of
  replacing a parked one; a WAIT line queued in the armed-arc parked state is
  held in `line_queue` after the parked zone lantern line ends; shape station
  voice silent during a playing story in the armed arc; FORCE non-story find
  lines dropped in the parked state; a story line cuts a non-Leafwhisk
  non-story clip when no story line is parked; pre-Play / direct-`_begin_play()`
  carve-out keeps the old gap-1 policy; `_leafwhisk_story_waits()` unused;
  `quest_campaign_smoke` Words pickup timing sensitivity (passed this gate,
  214/0); marginal `qa_386` puff-hint check (threshold 1500 ms).
- GitHub CI workflow was not run; no legal review.

## 9. Files changed by this audit

- `docs/qa/411-audit.md` (new) — this audit.
- `docs/qa/410-cut-11.73.md` — docs-only corrections in §4, §7, §8 and §10.
- `HANDOFF.md`, `MISSION_STATE.md` — 411 audit checkpoint entries.
- Ignored audit output only: `godot/build/qa/411-audit/` (own tools
  `pack411.ts`, `extra411.ts`, `list411.ts`, `boot411.ps1`; `fresh-seal/`,
  `fresh-zip/`, `boot/`, `rebuild/`, logs and name lists). No runtime, test,
  probe, smoke, version, export, seal or zip file was changed.
