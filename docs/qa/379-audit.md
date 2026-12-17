# 379 — Independent audit of the 11.68 cut and seal

Date: 17 December 2026
Branch: `godot-development`
Start HEAD = origin: `a208b8a50afe7b02dec9388c5128ac7bb4536486` (clean),
version `godot-alpha.11.68`.
Audited: `docs/qa/378-cut-11.68.md`, the commits in `3fef20a..a208b8a`
(`6dd780c` version bump, `bf74b6a` record, `a208b8a` checkpoint), the seal
`godot/build/windows-11.68-final/`, the ally zip
`godot/build/StarlightHollow-ally-11.68.zip`, the 378 gate and boot logs, the
378 stills and the 378 vsync log.

Own logs and tools (gitignored build tree):
`godot/build/qa/379-audit/` — `logs/` (`seal-verify.txt`,
`logs-check.txt`, `compare379.txt`, `suite-recount.txt`, `stills379.txt`),
`view/` (full-size 1920×1050 JPEG re-encodes and crops of the 378 stills),
`extract-seal/`, `extract-zip/`, `boot/{h,w,gl}/` (own packed runs),
`suite/` and `suite-console.log` (own clean-tree suite),
`tools/{stills379.ps1,compare379.ps1}`. No art, runtime, collider, pin,
version, export, seal or zip was changed by this audit.

## Verdicts

| Area | Verdict |
| --- | --- |
| 1. Commits and scope | **PASS** — `3fef20a..a208b8a` has exactly three commits: `6dd780cd6c0190e566b3b58afdae978b9cea006d` (`378: stamp godot-alpha.11.68`, 2026-12-17 09:42:43 UTC) touches only `godot/VERSION` and `godot/project.godot`, 1+/1− each (both version strings `godot-alpha.11.67` → `godot-alpha.11.68`); `bf74b6a0f0ca1bc4b8f21163e093985ec568810e` (`378: record 11.68 cut and seal`, 10:31:15 UTC) adds `docs/qa/378-cut-11.68.md` only (+409); `a208b8a50afe7b02dec9388c5128ac7bb4536486` (`378: checkpoint the 11.68 cut and seal`, 10:31:15 UTC) edits `HANDOFF.md` (+2) and `MISSION_STATE.md` (+3/−1). Whole range: 5 files, +416/−3. No code, art, asset, pin, probe, suite list or CI change; `godot/` diff is the two version lines only. |
| 2. 378 gate logs and discarded first attempt | **PASS** — `godot/build/qa/378-gate2/` has 77 files = 76 `.log` + `suite-summary.txt` (suite run `2026-12-17 10:22:55 UTC`, `commit=6dd780cd6c0190e566b3b58afdae978b9cea006d`, `tree=clean`, entries 76, pass-lines 3,461, fail-lines 0, exit 0, SUITE PASSED); own recount 76 logs / 3,461 `^PASS` / 0 `^FAIL`; `version_stamp.log` 9 PASS / 0 FAIL at `godot-alpha.11.68` on all three roads (`Version stamp smoke: 0 failure(s)`); `game_feel.log` 43 PASS / 0 FAIL (`Game feel smoke: 0 failure(s)`, no `ERROR` line in this 378 log); `reachability.log` `REACH327_SUMMARY taken=126/126 failures=0`, `QA qa_327_reach: 128 check(s), 0 failure(s), 214 s`. Discarded `godot/build/qa/378-gate/` has 32 files = 31 `.log` + `character_beats.log.err`, no `suite-summary.txt` (last log `zone_lift.log`, 09:58 UTC) — \"after 31 logs\" is right. The 378 gate console output was not kept as a file, so its \"76 runner ok lines\" cannot be rechecked from the 378 folder (my own suite console shows the runner format and 76 ok). |
| 3. Export, seal, zip, extracts, older seals | **PASS WITH NOTE** — export transcript `godot/build/qa/378-gate2-build-console.log` is byte-identical to the seal's `logs/build.log` (1,909 B, sha256 `1e93080291db2b5bb2ce41321bbf95252fcdd560cb8347b272c96094685d4744`), start 10:24:10 UTC, end 10:25:00 UTC; it holds the `GATE OK commit=6dd780cd6c0190e566b3b58afdae978b9cea006d entries=76 pass-lines=3461 fail-lines=0 exit=0 tree=clean` line, the `Built ... (211,759,720 bytes) godot-alpha.11.68` line (head read as `head=6dd780c…`), the credits line and `SHA256SUMS 11 line(s), all verified`. Seal: 20 files (dirs `licenses/`, `logs/`), EXE **211,759,720 B**, sha256 `32cbd1ac4f63a365ac8d010a2e451604fc35f0aff579cc0147ba6989167bce52`, `SHA256SUMS` 19 lines, 1,645 B, sha256 `fe2f601295f53eaf9620978516a127e9bffbf2c98815b8b9ce25b2c44c1ad6f8`, `sha256sum -c` **19/19 OK** exit 0. The record's 20-row seal table matches `SHA256SUMS` and the real files row for row (own check: 0 mismatches, no seal file missing from the record, no record row missing from the seal). `seal_check.ps1 -Seal` exit 0, output matches the record, `SEAL LOGS OK`. Fresh seal copy `godot/build/qa/379-audit/extract-seal/`: 20 files, 19/19 OK, EXE `cmp` identical. Zip: **135,669,009 B**, sha256 `7384c45ebee5d4f2131f07c15fae80496c80e9974e1c9cfb5f347c008f42eb3b`, **20 entries, 0 backslashes, 0 directory entries**, sizes match the seal; script uses .NET `ZipFile`/`ZipArchive` entry by entry (`CreateEntryFromFile`, `Replace('\\','/')`). Fresh zip extract `extract-zip/`: 20 files, 19/19 OK, EXE `cmp` identical. Older seals re-hashed: 11.62 `67578f39…6b08f27` / `70ac42e2…d63a55`, 11.63 `3b7c0730…ce9b85` / `25669bc5…bd7dccd`, 11.64 `14d2c7cf…a37f9d` / `47e7d35f…63500fc`, 11.65 `0794cc65…302542` / `a1b64bcb…e991c5`, 11.66 `3c57d64a…8e21f9` / `0099414b…ed81b`, 11.67 `bebf8782…e51f7eb` / `9a2c6bb5…ea7a05` — all equal the 345 audit table and 344 record. 11.67 EXE 211,116,496 B and 11.67 `RUNTIME_CREDITS.md` 20,913 B confirmed against 11.68's 211,759,720 B / 58,616 B. **Correction (record wording):** the 378 record said the older hashes match \"the values recorded in the 11.67 cut record\"; the 344 cut record has 11.67 only — 11.62–11.66 are recorded in the earlier cut records (324, 332, 335, 338, 341) and the 345 audit table. Sentence fixed in `docs/qa/378-cut-11.68.md`. |
| 4. Packed boots, logs, exit codes | **PASS WITH NOTE** — the three sealed logs match every number quoted: headless 11,327 B, 37 PASS / 0 FAIL (`BUILD170_EXPORT ok=true checks=37 failures=0`), `falls_build_ms=823`, version `godot-alpha.11.68`, `forward_plus`, blank adapter, window `(0, 0)`, 0 ERROR / 0 SCRIPT ERROR, no `first_frame_ms`; window 13,421 B, `D3D12 12_0 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics`, 38 PASS / 0 FAIL, `falls_build_ms=1207`, window `(1920, 1050)`, 9 stills written, 0 ERROR / 0 SCRIPT ERROR; GL fallback 3,591 B, `OpenGL API 3.3.0 Core Profile Context 26.20.15.14.261022 - Compatibility - Using Device: ATI Technologies Inc. - AMD Radeon Graphics`, `ready_ms=4925`, `first_frame_ms=32050`, `enter_ms=32371`, `control_ms=40004`, `veil_ms=3817`, `frames=589`, `mean_dt_ms=66.34`, `worst_dt_ms=27005.19`, `START294 end`, 0 ERROR / 0 SCRIPT ERROR / 0 WARNING, no `falls_build_ms`; helper outputs `start-picture.png` (1,458,909 B), `control.png` (1,158,702 B), `gl-dt.csv` (7,643 B) exist in `%TEMP%\\378\\boot\\gl\\`. Exit codes were not stored in any 378 file, so I re-ran all three boots from the seal with the same flags and data-root under `godot/build/qa/379-audit/boot/`: **all three exited 0**. Own results: headless 37/0, `falls_build_ms=838`, stderr 1 WARNING (`6 ObjectDB instances were leaked at exit`), 0 ERROR / 0 SCRIPT ERROR; window 38/0, `falls_build_ms=1179`, D3D12 Forward+ AMD Radeon Graphics, window 1920×1050, 9 stills, stdout and stderr 0 ERROR / 0 WARNING; GL fallback `ready_ms=4972`, `first_frame_ms=27582`, `enter_ms=27630`, `control_ms=34118`, `veil_ms=2676`, `frames=711`, `mean_dt_ms=48.60`, `worst_dt_ms=22501.27`, `START294 end`, stdout 0 ERROR / 0 WARNING, **stderr 1 WARNING (`10 ObjectDB instances were leaked at exit`) + 1 ERROR (`2 resources still in use at exit`)**. So the record's single clean GL run is true, and its \"one clean run, not a guarantee\" wording is right: the intermittent GL teardown leak reproduced in this audit run while the process still exited 0. Headless also ends with an ObjectDB WARNING on stderr (no ERROR). Seal unchanged after my runs: 20 files, `sha256sum -c` 19/19 OK. |
| 5. Stills opened at full size | **PASS** — PNG metadata: the 9 `170` stills, 14 far-walk stills and 8 pickup stills are all 1920×1050 and their byte sizes match the record/window log. I opened full-size 1920×1050 views (JPEG re-encodes at q90 from the PNGs) of `170-01`, `170-09`, `far-walk-2800ms`, `3600`, `4400`, `5200`, `5600`, `6000`, `6400`, `6800`, `stop`, and `pickup-0`, `1`, `2`, `3`, `5`, `7`, plus zoomed crops of the gate opening, the far-bank avenue, the HUD chips and the captions. Every sentence in record §7 matches: `170-01` shows the Sunbeam Meadow sign, child facing two green leaf pads, potted path, blossom/hive, far arch, crystals, no tally chip; `170-09` shows the bridge deck with red chevron, far gate (posts, banner, crest orb/halo, flags, lanterns), pond and moon-lilies left, and a crop confirms small pale/gold waystar posts beyond the gate on both path shoulders. Far walk: `2800` chip `✦ 2` + Leafwhisk caption; `3600` `✦ 3` + \"3 in a row!\"; `4400` stepping off the bridge under the banner with waystars beyond; `5200` under the banner edge with one gate post right foreground and rows both sides; `5600` far-bank avenue — left row of five receding, right row beside/behind the child, portal stones and ZoneLantern ahead, chip `✦ 3`; `6000` further on, both rows, chip `✦ 3`; `6400` past the rows near the portal stones, chip `✦ 3`, caption \"Light it and the path opens. That is all.\"; `6800` (not named in the record) at the portal glow, chip `✦ 3`; `stop` chip `✦ 4`, same caption. Pickup: `0` chip `✦ 2` with a soft round halo, bright star flight at the top edge above-left of the chip (top right of screen), child on the path by the standing stones, bridge and far gate background right, caption \"Light it and the path opens. That is all.\"; `1` chip `✦ 3`, \"3 in a row!\" chip below, halo ring, bright elongated star flight with its own ring left of the chip; `2` chip `✦ 3` + \"3 in a row!\", big dark canopy filling the left side, bridge/gate right, no flight; `3` chip `✦ 3` + chip, child beside stacked orange flowers, dark leaves right, no flight; `5` chip `✦ 3`, child on grass, no flight; `7` chip `✦ 3`, caption \"Take what the light leaves. You will need it.\". Packed logs: pickup 3,532 B, 0 ERROR / 0 SCRIPT ERROR / 0 WARNING, stderr 0 B, three real TOUCH/FEEL331 pairs (FunPickup4 t=6.08, FunPickup0 t=6.40, FunPickup10 t=6.96, total 3); far-walk 2,888 B, 0/0/0, stderr 0 B, `POND_READ_374 lilies=14 seed=0x3741 water_top=-1.690`, `FAR_READ_376 waystars=10 seed=0x3761`, `PERF control total=1741 veil=766 started=5860`; both runs' temp EXE copies hash `32cbd1ac…` (identical to the sealed EXE). Both scripts contain `CopyFromScreen`; both runs were closed with WM_CLOSE and have no exit code recorded — not counted as clean process exits. |
| 6. Host state, vsync log, performance claims | **PASS** — `godot/build/qa/378/vsync/vsync.log` (10,127 B, created 09:41:15 UTC, last write 09:42:18 UTC, QA reports 61 s, 3 checks / 0 failures, 0 ERROR / 0 SCRIPT ERROR): `AUD361_BOOT game_vsync=1 game_max_fps=0 focus=true refresh=120 mode=0 win=1920x1080`; 180 frames per state; default **98.18 fps / 10.186 ms**, off windowed 1920 96.33 / 10.381, reassert 93.89 / 10.651, borderless 92.38 / 10.825, exclusive 96.61 / 10.350, 1280×720 141.69 / 7.057, vsync on 93.89 / 10.651, off again 93.07 / 10.744; `over22=0` in all 8 states; host CPU 15–49%; focus true, refresh 120 in every state — host uncapped, not the 60.5 Hz cap state and not 377's ~31/44 slow state. No new A/B was needed because no code changed since `3fef20a` (confirmed by the diff); the quoted 376 numbers (+0.953 ms approach CI [−0.603,+2.510] floor 2.114, through −0.010 CI [−1.046,+1.026], 45 floor held on 24 stand means min 45.1, 75 aim 0/6 approach, 2/6 through) and 377 numbers (+0.908 / +0.287 approach, −0.002 / −0.388 through, slow host ~31/44 fps, 45 floor not met there) match `docs/qa/377-audit.md` and the 376 record. The record makes no 45 fps floor claim for this cut or the slow host. I did not rerun the vsync diag (not needed; the 378 log is present and consistent). |
| 7. Own clean-tree suite | **PASS** — own suite ran on committed clean tree **`a208b8a`** (the record commit; the only difference from `6dd780c` is docs), command `powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/379-audit/suite`, started 10:32:45 UTC, summary `suite run 2026-12-17 10:54:02 UTC`, `commit=a208b8a50afe7b02dec9388c5128ac7bb4536486`, `tree=clean`, **entries=76, pass-lines=3,461, fail-lines=0, exit=0, SUITE PASSED**, process exit 0. Own recount: 76 logs, 3,461 `^PASS`, 0 `^FAIL`, console `ok` 76 / `FAIL` 0, 0 `.err` files; per-log PASS/FAIL counts are identical to every log in `378-gate2`. `version_stamp.log` 9 PASS / 0 FAIL at `godot-alpha.11.68` on all three roads; `game_feel.log` 43 PASS / 0 FAIL (`Game feel smoke: 0 failure(s)`; its log ends with the known teardown `WARNING: 12 ObjectDB instances were leaked at exit` + `ERROR: 2 resources still in use at exit`, not a FAIL); `reachability.log` 128/0 (126/126, 214 s). 17 suite logs contain `^ERROR` lines (13 × \"2 resources still in use at exit\", the guard fixture's expected loud fail line, the readonly-install probe's expected error, `p.d == 0`, `LandmarkArt: KINDS.book must declare rotor_rest`) — the suite judged all 76 ok and the per-log counts equal the 378 gate; none is a new failure. |
| 8. Docs consistency (378 record, HANDOFF, MISSION_STATE) | **PASS WITH CORRECTION** — every measured number in `docs/qa/378-cut-11.68.md`, the 378 `HANDOFF.md` entry and the 378 `MISSION_STATE.md` entry was checked against the files and own re-runs above; all match (version strings, gate figures, seal/zip hashes and sizes, boot timings, stills, vsync figures, 376/377 perf numbers, \"not proven\" list). One factual wording error in the 378 record: the older-seal sentence named \"the 11.67 cut record\" for all 11.62–11.67 values; corrected to the earlier cut records (324, 332, 335, 338, 341) plus the 345 audit table, with 11.67 from 344. No change was needed in HANDOFF or MISSION_STATE. |
| 9. Fit to hand to the son's playtest | **PASS WITH NOTE** — 11.68 is fit to hand to the son's playtest; no fix piece is needed. Notes: the GL fallback teardown leak (pre-existing, intermittent) reproduced in this audit run (exit 0, game and both GL shots produced), the headless run leaves an ObjectDB teardown WARNING on stderr, and no human/child/hardware/audio/CI/legal check exists yet. |

## 1. Commits and scope (commands and findings)

- `git status --short` empty at start; `git rev-parse HEAD` =
  `git rev-parse origin/godot-development` =
  `a208b8a50afe7b02dec9388c5128ac7bb4536486`.
- `git log --oneline -5`: `a208b8a 378: checkpoint the 11.68 cut and seal`,
  `bf74b6a 378: record 11.68 cut and seal`, `6dd780c 378: stamp
  godot-alpha.11.68`, `3fef20a Add the 377 audit record and checkpoint for
  the 376 Far gate look pass`, `c115214 Add the 377 audit probe and correct
  the 376 Far gate record`.
- `git diff --stat 3fef20a..a208b8a`: `HANDOFF.md | 2 +`, `MISSION_STATE.md
  | 4 +−`, `docs/qa/378-cut-11.68.md | 409 +`, `godot/VERSION | 2 +−`,
  `godot/project.godot | 2 +−` — 5 files, +416/−3.
- `git show --numstat`:
  - `6dd780c`: `1 1 godot/VERSION`, `1 1 godot/project.godot`.
  - `bf74b6a`: `409 0 docs/qa/378-cut-11.68.md`.
  - `a208b8a`: `2 0 HANDOFF.md`, `3 1 MISSION_STATE.md`.
- `git diff 3fef20a..a208b8a -- godot/` is only
  `-godot-alpha.11.67` → `+godot-alpha.11.68` in `godot/VERSION` and
  `config/version` in `godot/project.godot`. No code, art, asset, .import,
  pin, credit, probe, `run_suite.sh` or workflow file changed.

## 2. 378 gate logs

- `godot/build/qa/378-gate2/`: 77 files (76 `.log` + `suite-summary.txt`),
  summary quoted in verdict row 2; own `grep -c '^PASS'` over the logs =
  3,461, `^FAIL` = 0.
- `version_stamp.log`: 9 PASS / 0 FAIL, all three roads read
  `godot-alpha.11.68`; `Version stamp smoke: 0 failure(s)`.
- `game_feel.log`: 43 PASS / 0 FAIL; `Game feel smoke: 0 failure(s)`; this
  378 log has no `ERROR` line (my own suite run's `game_feel.log` has the
  known teardown lines; see §7).
- `reachability.log`: `REACH327_SUMMARY taken=126/126 failures=0`;
  `QA qa_327_reach: 128 check(s), 0 failure(s), 214 s`.
- `godot/build/qa/378-gate/` (discarded): 32 files, 31 `.log` plus
  `character_beats.log.err` (0 B), no summary; all 31 of those log names
exist in `378-gate2` with passing results (gate2 has 76 logs: those 31 plus
45 later entries).
- Audit log: `godot/build/qa/379-audit/logs/logs-check.txt`.

## 3. Export, seal, zip, extracts, older seals

- `godot/build/qa/378-gate2-build-console.log` (1,909 B, sha256
  `1e93080291db2b5bb2ce41321bbf95252fcdd560cb8347b272c96094685d4744`)
  equals `logs/build.log` in the seal and `godot/build/windows-11.68-final/logs/build.log`;
  transcript start `20261217022410` (10:24:10 UTC), end `20261217022500`
  (10:25:00 UTC); lines: gate block with `commit=6dd780c… exit=0
  fail-lines=0 tree=clean` and `head=6dd780c…`, `GATE OK commit=6dd780c…
  entries=76 pass-lines=3461 fail-lines=0 exit=0 tree=clean`, `Exporting
  …\StarlightHollow.export-7764.exe`, `Built …\StarlightHollow.exe
  (211,759,720 bytes) godot-alpha.11.68`, `Credits: ASSET_CREDITS.md
  (13,315 bytes), RUNTIME_CREDITS.md (58,616 bytes), licenses/ (7
  file(s))`, `SHA256SUMS 11 line(s), all verified: …`.
- Seal `godot/build/windows-11.68-final/`: 20 files, 2 directories
  (`licenses/`, `logs/`). `SHA256SUMS`: 19 lines, 1,645 B, sha256
  `fe2f601295f53eaf9620978516a127e9bffbf2c98815b8b9ce25b2c44c1ad6f8`;
  `sha256sum -c` exit 0, 19/19 OK. EXE 211,759,720 B, sha256
  `32cbd1ac4f63a365ac8d010a2e451604fc35f0aff579cc0147ba6989167bce52`.
  `BUILD.txt` 75 B sha256 `cae39c1e…` reads `godot-alpha.11.68 /
  StarlightHollow.exe / 211759720 bytes / 2026-12-17 10:24 UTC`.
- Record table cross-check (`compare379.ps1`): 20 rows, 0 mismatches;
  all 20 seal files in the record and all 20 record rows in the seal.
- `seal_check.ps1 -Seal godot/build/windows-11.68-final`: exit 0, output
  exactly as quoted in the 378 record, `SEAL LOGS OK`.
- Fresh extracts under `godot/build/qa/379-audit/`: `extract-seal/` (copy
  of the seal) and `extract-zip/` (`Expand-Archive` of the ally zip) each
  20 files, `sha256sum -c SHA256SUMS` 19/19 OK, EXE `cmp` identical to the
  seal's EXE.
- Ally zip `godot/build/StarlightHollow-ally-11.68.zip`: 135,669,009 B,
  sha256 `7384c45ebee5d4f2131f07c15fae80496c80e9974e1c9cfb5f347c008f42eb3b`;
  .NET `ZipFile.OpenRead` reports 20 entries, 0 backslashes, 0 directory
  entries; entry sizes equal the seal files. `zip378.ps1` creates entries
  one by one with `CreateEntryFromFile` and `Replace('\\','/')`.
- Older seals re-hashed in `seal-verify.txt`: 11.62–11.67 `SHA256SUMS` and
  ally zip hashes equal the 345 audit table / 344 record values (see
  verdict row 3). 11.67 EXE 211,116,496 B, 11.67 `RUNTIME_CREDITS.md`
  20,913 B.
- Audit logs: `logs/seal-verify.txt`, `logs/compare379.txt`.

## 4. Packed boots and own re-runs

Sealed logs (read in full):

| log | bytes | key lines | ERROR / SCRIPT / WARNING |
| --- | ---: | --- | --- |
| `logs/headless.log` | 11,327 | `version=godot-alpha.11.68 renderer=forward_plus adapter= window=(0, 0)`, `falls_build_ms=823`, `ok=true checks=37 failures=0`, 37 PASS | 0 / 0 / 0 |
| `logs/window.log` | 13,421 | `D3D12 12_0 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics`, `version=godot-alpha.11.68 … window=(1920, 1050)`, `falls_build_ms=1207`, `ok=true checks=38 failures=0`, 9 `BUILD170_STILL` lines | 0 / 0 / 0 |
| `logs/gl-fallback.log` | 3,591 | `OpenGL API 3.3.0 Core Profile Context 26.20.15.14.261022 - Compatibility - Using Device: ATI Technologies Inc. - AMD Radeon Graphics`, `START294 begin … ready_ms=4925`, `first_frame_ms=32050`, `enter_ms=32371`, `control_ms=40004`, `veil_ms=3817`, `frames=589 mean_dt_ms=66.34 worst_dt_ms=27005.19`, `START294 end` | 0 / 0 / 0 |

`first_frame_ms` appears only in `gl-fallback.log`; `falls_build_ms` appears
only in `headless.log` and `window.log`; helper outputs in
`C:/Users/error/AppData/Local/Temp/378/boot/gl/`: `start-picture.png`
1,458,909 B, `control.png` 1,158,702 B, `gl-dt.csv` 7,643 B.

The 378 files do not store process exit codes for the three boots. Own
re-runs of the sealed EXE (same flags, data root and QA output under
`godot/build/qa/379-audit/boot/`, run 10:54:46–10:56:24 UTC; logs kept in
`boot/{h,w,gl}/stdout.log` and `stderr.log`):

| boot | exit | check result | timing / renderer | stdout | stderr |
| --- | ---: | --- | --- | --- | --- |
| headless | 0 | 37 / 0, `ok=true checks=37 failures=0` | `falls_build_ms=838`, version `godot-alpha.11.68`, `forward_plus`, adapter blank, window `(0, 0)` | 11,398 B, 0 ERROR / 0 SCRIPT ERROR / 0 WARNING, 37 PASS | 133 B: 1 WARNING (`6 ObjectDB instances were leaked at exit`) |
| window | 0 | 38 / 0, 9 stills written | `falls_build_ms=1179`, D3D12 12_0 Forward+ AMD Radeon Graphics, window `(1920, 1050)` | 13,816 B, 0 ERROR / 0 SCRIPT ERROR / 0 WARNING, 38 PASS | 0 B |
| GL fallback | 0 | no PASS/FAIL lines | `ready_ms=4972`, `first_frame_ms=27582`, `enter_ms=27630`, `control_ms=34118`, `veil_ms=2676`, `frames=711 mean_dt_ms=48.60 worst_dt_ms=22501.27`, OpenGL 3.3.0 ATI/AMD Radeon Graphics, `START294 end` | 3,589 B, 0 ERROR / 0 SCRIPT ERROR / 0 WARNING | 250 B: 1 WARNING (`10 ObjectDB instances were leaked at exit`) and 1 ERROR (`2 resources still in use at exit`) |

Seal after own runs: 20 files, `sha256sum -c` 19/19 OK, no new files or
directories beside the EXE. The GL result confirms the 378 record's
statement that a clean GL teardown is one run and not a fixed guarantee:
the teardown error is intermittent, the process still exits 0, and both GL
shots are written. The headless run's stderr ObjectDB WARNING is recorded
here; the 378 record made no claim of 0 WARNING for headless.

## 5. Stills opened at full size

PNG metadata verified from the files (`compare379.ps1`): 9 `170` stills,
14 far-walk stills, 8 pickup stills, all 1920×1050 with byte sizes equal to
the record (for example `170-01` 1,753,826 B, `170-09` 1,789,366 B,
`far-walk-2800ms` 2,040,973 B, `far-walk-5600ms` 2,146,344 B,
`far-walk-stop` 1,995,110 B, `pickup-0` 2,135,234 B, `pickup-1`
2,071,021 B, `pickup-7` 2,055,348 B).

Viewing copies are in `godot/build/qa/379-audit/view/`:
`full-170-01.jpg`, `full-170-09.jpg`, `full-far-2800.jpg`, `3600`, `4400`,
`5200`, `5600`, `6000`, `6400`, `6800`, `stop` and `full-pickup-0`, `1`,
`2`, `3`, `5`, `7` (1920×1050, q90 JPEG re-encodes of the PNGs), plus
crops `crop-170-09-gate.jpg` (740,210 560×520 at 1.6×),
`crop-far-5600-avenue.jpg`, `crop-pickup-0-chip.jpg`,
`crop-pickup-1-chip.jpg`, `crop-far-2800-chip.jpg`,
`crop-pickup-0-caption.jpg`, `crop-pickup-7-caption.jpg`,
`crop-far-2800-caption.jpg`, `crop-far-stop-caption.jpg`.

What each frame shows (matches record §7):

- `170-01`: Sunbeam Meadow sign plate top-left; child facing two green leaf
  pads on the grass; potted path with a flowerpot; blossom/hive; far arch
  and crystals; no tally chip in this frame.
- `170-09`: child on the pond bridge deck facing the far gate, red chevron
  in front; gate posts, banner, crest orb/halo, flags, lanterns; pond and
  moon-lilies on the left. Gate crop: through the opening the far-bank path
  is visible with small pale/gold waystar posts on both shoulders beyond
  the gate.
- `far-walk-2800ms`: child on the bridge facing the gate; tally chip
  `✦ 2`; caption "The Leafwhisk! Hold zap near leaves and they will swirl
  right up."
- `far-walk-3600ms`: child on the bridge near the gate; gate posts,
  lanterns, banner, crest orb/halo, flags; moon-lilies left; chip `✦ 3`
  with the "3 in a row!" chip below.
- `far-walk-4400ms`: child stepping off the bridge under the banner; gate
  posts, lanterns, crest orb/halo, flags; waystars visible beyond the gate
  on both sides; chip `✦ 3`.
- `far-walk-5200ms`: child under the banner edge, one gate post in the
  right foreground, waystar rows on both sides ahead; chip `✦ 3`.
- `far-walk-5600ms`: far-bank waystar avenue — left row of five receding,
  right row of five beside/behind the child (some hidden by her), portal
  stones and the ZoneLantern tower ahead, a lantern post on the left path
  edge; chip `✦ 3`; Leafwhisk caption.
- `far-walk-6000ms`: further along the path, waystars both sides, portal
  stones and ZoneLantern ahead; chip `✦ 3`.
- `far-walk-6400ms`: past the rows near the portal stones (one waystar at
  lower-left behind the caption edge); chip `✦ 3`; caption "Light it and
  the path opens. That is all."
- `far-walk-6800ms` (not named in the record): at the portal stones, chip
  `✦ 3`, same caption.
- `far-walk-stop`: child on the glowing pad at the portal stones; chip
  `✦ 4`; caption "Light it and the path opens. That is all."
- `pickup-0`: chip `✦ 2` with a soft round halo ring; bright star flight at
  the top edge above-left of the chip (top right of the screen); child on
  the path by the standing stones, bridge and far gate background right;
  caption "Light it and the path opens. That is all."
- `pickup-1`: chip `✦ 3` with the "3 in a row!" chip below; halo ring;
  bright elongated star flight with its own ring halo left of the chip;
  child near the standing stones.
- `pickup-2`: chip `✦ 3` + "3 in a row!"; large dark tree canopy filling
  the left side; bridge and far gate background right; no flight.
- `pickup-3`: chip `✦ 3` + "3 in a row!"; child beside a stack of orange
  flowers, dark leaves right/foreground; no flight.
- `pickup-5`: chip `✦ 3`; child on grass near pale stones, tree right; no
  flight.
- `pickup-7`: chip `✦ 3`; child on grass; caption "Take what the light
  leaves. You will need it."

Packed pickup log (3,532 B): the three `TOUCH`/`FEEL331 TAKE` pairs quoted
in the record (FunPickup4 at t=6.08, FunPickup0 at t=6.40 big=true,
FunPickup10 at t=6.96; total 3). Far-walk log (2,888 B): `POND_READ_374
lilies=14 seed=0x3741 water_top=-1.690`, `FAR_READ_376 waystars=10
seed=0x3761`, `PERF control total=1741 veil=766 started=5860`. Both stdout
logs 0 ERROR / 0 SCRIPT ERROR / 0 WARNING, both stderr 0 B. Both temp EXE
copies hash `32cbd1ac…`, identical to the sealed EXE. Both runs were closed
with WM_CLOSE and no exit code was recorded; they are not counted as clean
process exits.

## 6. Host state and performance

`godot/build/qa/378/vsync/vsync.log` (10,127 B; created 09:41:15 UTC, last
write 09:42:18 UTC; QA 61 s, 3 checks / 0 failures, 0 ERROR / 0 SCRIPT
ERROR) was read in full. `AUD361_BOOT`: `game_vsync=1 game_max_fps=0
focus=true refresh=120 mode=0 win=1920x1080 screen=1920x1080`. All eight
states use 180 frames, `over22=0`, `focus=true`, `refresh=120`:

| state | fps | ms | host CPU before → after |
| --- | ---: | ---: | --- |
| default | 98.18 | 10.186 | 18% → 35% |
| off_windowed_1920 | 96.33 | 10.381 | 34% → 15% |
| off_windowed_1920_reassert | 93.89 | 10.651 | 38% → 25% |
| off_fullscreen_borderless | 92.38 | 10.825 | 23% → 23% |
| off_fullscreen_exclusive | 96.61 | 10.350 | 18% → 18% |
| off_windowed_1280x720 | 141.69 | 7.057 | 28% → 34% |
| on_windowed_1920 | 93.89 | 10.651 | 41% → 42% |
| off_windowed_1920_again | 93.07 | 10.744 | 49% → 34% |

Host CPU range 15–49%; host uncapped. No new A/B: the diff shows no code
change since `3fef20a`, so the 376 and 377 numbers stand as quoted in the
378 record and match `docs/qa/377-audit.md`.

## 7. Own clean-tree suite

Command:
`powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/379-audit/suite`
(clean tree at `a208b8a`, the 378 record commit; runtime identical to the
gate commit `6dd780c`). Logs: `godot/build/qa/379-audit/suite/` and
`godot/build/qa/379-audit/suite-console.log`.

```
suite run 2026-12-17 10:54:02 UTC
commit=a208b8a50afe7b02dec9388c5128ac7bb4536486
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Own recount (`logs/suite-recount.txt`): 76 logs, 3,461 `^PASS`, 0 `^FAIL`,
console `ok` 76 / `FAIL` 0, 0 `.err` files; a per-log
`name PASS FAIL` diff against `378-gate2` is empty (identical counts in
all 76 logs). `version_stamp.log`: 9 PASS / 0 FAIL at `godot-alpha.11.68`
on all three roads. `game_feel.log`: 43 PASS / 0 FAIL, `Game feel smoke:
0 failure(s)`, ending with `WARNING: 12 ObjectDB instances were leaked at
exit` and `ERROR: 2 resources still in use at exit` (teardown lines, not a
FAIL; qa.ps1 scored the entry ok). `reachability.log`: `REACH327_SUMMARY
taken=126/126 failures=0`, `QA qa_327_reach: 128 check(s), 0 failure(s),
214 s`. 17 logs contain `^ERROR` lines: 13 × the known `2 resources still
in use at exit` teardown line, the guard fixture's expected
`FAIL: the probe reached its own end`, the readonly-install probe's
expected directory error, `ERROR: Condition "p.d == 0" is true`, and
`ERROR: LandmarkArt: KINDS.book must declare rotor_rest`; none is a FAIL
line and the suite judged all 76 entries ok.

## 8. Corrections and doc consistency

- `docs/qa/378-cut-11.68.md`, "Older seals untouched": said all 11.62–11.67
  values match "the values recorded in the 11.67 cut record". The 344 cut
  record holds 11.67 only; 11.62–11.66 values are recorded in the earlier
  cut records (324, 332, 335, 338, 341) and the 345 audit table. Sentence
  corrected; the hashes themselves were already right and were re-measured.
- No other factual error was found in `docs/qa/378-cut-11.68.md`, the 378
  `HANDOFF.md` entry or the 378 `MISSION_STATE.md` entry.

## 9. What could not prove

- No child or human playtest, no controller, touch or ROG Ally hardware
  run, no audio listening (boots use `--audio-driver Dummy`).
- No plain double-click launch, no GitHub CI run, no legal review.
- The 378 cut's own process exit codes for its three packed boots were not
  stored; my own re-runs from the seal all exited 0, which is the evidence
  for that claim.
- The far-walk and pickup runs' exit codes are not recorded (WM_CLOSE);
  their stdout logs have 0 ERROR / 0 SCRIPT ERROR / 0 WARNING and stderr is
  0 bytes, but they are not counted as clean process exits.
- The GL fallback teardown error is intermittent and not fixed: the 378
  run was clean, the audit run reproduced `ERROR: 2 resources still in use
  at exit` + `WARNING: 10 ObjectDB instances were leaked at exit` on stderr
  with exit 0.
- No new performance A/B (no code change since `3fef20a`); no 45 fps floor
  claim for this cut or the slow host.
- No rebuild, re-export, re-seal, re-edit of art/runtime/colliders/pins or
  version change was made by this audit; seal and zip were only read and
  extracted to the gitignored audit folder.

## 10. Fit for the son's playtest

**PASS WITH NOTE — 11.68 is fit to hand to the son's playtest; no fix
piece is needed.** The build is the version-stamped seven-look-pass tree,
the gate passes on a clean tree (own run on `a208b8a`: 76 entries, 3,461
PASS, 0 FAIL, exit 0), the seal and ally zip verify (19/19 OK, 20 entries,
fresh extracts identical), all three packed boots re-run and exit 0 with
the documented behaviour, and the stills show the far-bank waystar avenue
and the pickup tally/flight as recorded. The only notes to carry forward
are the known intermittent GL teardown error (reproduced in this audit,
exit 0), the headless stderr ObjectDB warning, and the open
human/hardware/audio/CI evidence gaps.
