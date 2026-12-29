# 655 - read-only audit of build godot-alpha.11.117

- Repo `C:/Users/error/freebuff/projects/StarlightHollow`, branch `godot-development`, HEAD `c39030f` (same as `origin/godot-development`), tree clean apart from the pre-existing untracked `.uid` files.
- Build under audit: `StarlightHollow-11.117-2026-12-28`, the first build that carries the 652 Cove jetty fix. Source tree of the gate and the export: `9f819842a689343ccffe26f737c834649ad2c3a9`.
- High's records: `docs/qa/654-build-11.117.md` and `docs/qa/654/BUILD-NOTES.md`.
- Read-only: I changed no file except this one. I did not edit the game and did not export.

**Verdict: GO.** Hand 11.117 to the son to play. The 652 jetty fix is in the game code and in the packed EXE. The gate is green, nothing was loosened, the seal holds, and the Desktop is clean. The doc errors below are not blocking. One intermittent probe finding (the Words arrival caption) is older than this build and is not caused by it.

What I did myself: git diffs and counts, grep counts in the logs, `sha256sum -c SHA256SUMS` in both folders, `sha256sum` of the EXE and the ally zip, `diff -rq`, `seal_check.ps1 -Seal` on the stamp, `unzip -tq` and the zip listing, and `file` on the 15 stills. I did not re-run the gate, the probes or the jetty walk, and I did not open the stills.

## 1. Gate at 9f81984 (recounted from `docs/qa/654/run-654-green/`)

| item | 11.116 (`docs/qa/651/run-651-green/`) | 11.117 (`docs/qa/654/run-654-green/`) |
|---|---|---|
| commit in `suite-summary.txt` | `8e1fe4d884456d1dc36e4bc3d9a099808b09b2cf` | `9f819842a689343ccffe26f737c834649ad2c3a9` |
| tree | `clean` | `clean` |
| entries (`*.log` files) | 125 | 125 |
| names against `run_suite.sh` | 125 of 125 | 125 of 125 (no missing, no extra) |
| PASS lines (`^PASS`) | 5158 | 5158 |
| FAIL lines (`^FAIL`) | 0 | 0 |
| logs with a FAIL line | none | none |
| exit | 0 | 0 |
| verdict | `SUITE PASSED` | `SUITE PASSED` |

- `suite-summary.txt` is the same file as `docs/qa/654/logs/gate-summary.txt`, and the same as the copy in the clone `build/starlight-build-11.117/godot/build/qa/654-gate/`. The clone is still on disk: HEAD `9f81984`, `git status` empty, 125 logs there.
- The gate console (`gate-console.log`) has 125 `ok` lines and ends `SUITE PASSED`. One entry is the expected fixture: `ok guard_fixture (expected loud crash: exit=1 failures=2)`; its log is `qa_360_fixture_unguarded: 4 check(s), 2 failure(s)`.
- Tree clean: `gate-status-before.txt` and `gate-status-after.txt` are 0 bytes; `gate-clone.txt` reads `9f81984...` before and after. The run window is 2026-12-29 00:57:55 - 01:47:17 UTC (49 min 22 s).
- **No entry was skipped, renamed or made easier.** All 125 logs exist and match the `run_suite.sh` names. I compared the PASS count of each of the 125 logs with the 11.116 log of the same name: no difference in any of the 125. `run_suite.sh` and `windows/qa.ps1` did not change between `e0e6202` (11.116 bump) and `9f81984`.
- Eleven logs print their totals on their own line (0 `^PASS` lines): `character_beats`, `collision_audit`, `finale`, `hit_miss`, `honey_personality`, `hub_clarity`, `mystery_trail`, `w09_setpieces`, `warmup_targets`, `zone_flow`, `zone_lift`. Each reads 0 failures; `guard_fixture` is the fixture. The same 11 logs read 0 `^PASS` lines in 11.116.

## 2. Was anything loosened?

**Files changed between `828bbfe` and `9f81984`** (`git diff --stat 828bbfe 9f81984`), three files:
1. `docs/qa/652/652-cove-jetty.md` (56 lines changed, docs only): the five 653 audit fixes and the water-recovery line.
2. `godot/VERSION`: `godot-alpha.11.116` -> `godot-alpha.11.117`.
3. `godot/project.godot`: `config/version` -> `godot-alpha.11.117` (one line).

No test or probe file, threshold, ceiling, sample count or assertion moved in that range.

**Game and probe files that differ from 11.116** (`git diff --stat 8e1fe4d 9f81984` and `4939fb1 9f81984`, excluding `docs/`):
| file | change |
|---|---|
| `godot/world/adventure/island_runtime.gd` | +218 / -4: the jetty deck body and the rim cut only |
| `godot/tools/qa/qa_356_cove_check.gd` | +18 / -1: CoveJetty whitelist check (stricter) |
| `godot/tools/qa/qa_359_scene.gd` | +2: `_allow_early_exit()` and `_complete()` |
| `godot/VERSION`, `godot/project.godot` | version strings |

- **The only game file that differs from 11.116 is `island_runtime.gd`.** Confirmed. The 4 deleted lines are the old fixed rim triangle index loop and the old `_cove_model("CoveJetty", ...)` call. The additions are `rim_opening`, `_rim_clip()`, the span loop in `_build_rim_wall()`, `_add_cove_jetty_deck()`, `_open_cove_rim_over_jetty()` and `_cove_guard_free_x()`. No other island, air, palette or material line changed.
- `qa_356_cove_check` is stricter, not easier: `CoveJetty` must now carry exactly one `CoveJettyDeck` `StaticBody3D` on layer 1 with one `BoxShape3D`, plus the pre-existing camera occluder (layer 128, meta `camera_occluder`); any other body fails. Still 90 checks.
- `qa_359_scene` has the same 23 checks; it only adds the guard calls. Neither probe is a gate entry.
- **Payoff ceiling:** `qa_opening_loop.gd` is identical at `e0e6202`, `828bbfe` and `9f81984`, and the ceiling is 22.2 ms at lines 29, 99 and 106 of the file at `9f81984`.

## 3. Stamp, hash, seal (measured on disk, now)

| item | stamp `C:/Users/error/freebuff/build/StarlightHollow-11.117-2026-12-28` | Desktop `C:/Users/error/Desktop/StarlightHollow-11.117-2026-12-28` |
|---|---|---|
| files | 49 | 49 |
| bytes | 219,474,968 | 219,474,968 |
| `SHA256SUMS` entries | 48 (itself excluded) | 48 |
| `sha256sum -c SHA256SUMS` | exit 0, 48 OK, 0 bad lines | exit 0, 48 OK, 0 bad lines |
| `StarlightHollow.exe` | 208,635,392 B, SHA-256 `6376d91d894949f873a5876edd61273c24832fdbcca873d85daf5d95a62265f8` | same |

- `diff -rq` stamp vs Desktop: exit 0, no lines.
- The EXE hash equals the expected `6376d91d894949f873a5876edd61273c24832fdbcca873d85daf5d95a62265f8`. `BUILD.txt` reads `godot-alpha.11.117`, `208635392 bytes`, `2026-12-29 01:48 UTC`.
- My own `seal_check.ps1 -Seal` run on the stamp: **exit 0**, `SEAL LOGS OK: headless, windowed, fallback, build console and the gate summary are all present`. It read `headless.log` ERROR=0 SCRIPT ERROR=0, `build.log` GATE OK=1 Built=1, `suite-summary.txt` exit=0.
- `CREDITS.md`, `ASSET_CREDITS.md` and `RUNTIME_CREDITS.md` ship in both folders and in the zip. All 7 licence files ship in `licenses/`: `Apache-2.0.txt`, `CC0-1.0.txt`, `LICENSE-DejaVu.txt`, `MIT-Godot.txt`, `MIT-StarlightHollow.txt`, `OFL-Fredoka.txt`, `OFL-Nunito.txt`.
- `stills/` holds 15 PNG files, all 1200x690. `logs/` holds 16 logs plus `build-11.117-record.md`.

## 4. The four exit-1 probes in `scripts/probes.sh`

`probe-runs.txt` has 22 runs: 18 exit 0, 4 exit 1 (as the record says). Every line names `pack_sha256=6376d91d...`. `qa_356_cove_check` is 90 checks / 0 failures, exit 0, with `PASS: CoveJetty carries one deck collider and no other collision body`.

- **`island_hours_smoke` (headless): wrapper fault. The probe never ran.** Its stderr says `File not found` for `build/654-run/probes/probes/island_hours_smoke-headless/island_hours_smoke.gd` (the scratch path ended in `probes`, so `probes.sh` added `probes` again). The log has 3 lines. The same probe ran on the same EXE (same `pack_sha256`) in the packed headless list: `headless-island_hours_smoke.log` has **290 PASS lines, 0 FAIL lines**, `Island hours smoke: 0 failure(s)`, exit 0, 31 s. Verdict: wrapper fault, probe green.
- **`qa_opening_loop` (windowed 1200x690): 37 checks / 2 failures. One host-load fault, one intermittent pre-existing finding.**
  - FAIL 1: `No worksheet instruction is visible at Words arrival (caption='Find the three missing pages. Put the sun first, then the dog, then the hat.' prompt='')`.
  - FAIL 2: `The lit payoff has no frame over budget (max 42.4 ms)`; `PAYOFF_FRAME max=42.35 over_budget=20 samples=476`.
  - FAIL 2 is host load: the same EXE read 22.68 ms / 1 of 632 over in the clean packed run 1 and 36.44 ms / 19 of 477 over in packed run 2.
  - FAIL 1 is a timing finding, **not caused by 11.117**. The caption is a live line in `godot/world/adventure/quests.json` (`chapter93-story-guide`). The probe waits 1.0 s after Words loads and checks the HUD caption. In the clean packed run 1 the caption at that moment was the zone line (`The Words glade is full of songs...`) and the check passed. It failed in packed run 2 and in this probes.sh run, and it failed the same way in 11.116's packed run 2 (`docs/qa/651/logs/probes-1200x690-qa_opening_loop-run2-stderr.log`). All three failing runs are host-busy runs (34-42 ms payoff frames). Verdict: a real intermittent observation about the arrival caption under load, older than this build; the probe is not in the gate; report it, do not block on it.
- **`qa_331_perf` (7 checks / 1 failure): probe fault (an old probe with no `_complete()` call).** The FAIL is the completion guard: `the probe reached its own end (no script error aborted it)` at `qa_331_perf.gd:198` (stderr 513 B). The file has no `_complete()` call and **no `PAYOFF_FRAME` check**. Its 6 checks pass (7 = 6 PASS + the guard FAIL). The guard came with `73a913f` (360), so the probe would fail the same way on any build. The print lines show the host was busy: idle mean 25.46 ms, 46 of 48 frames over 22 ms; pickups mean 25.70 ms, 132 of 133 over; relight mean 20.02 ms, 18 of 116 over. The probe resized its own window to 1920x1080 for the measurement (`QA331_PERF quality=low window=1920x1080`).
- **`qa_331_stills` (24 checks / 1 failure): probe fault (an old probe with no `_complete()` call).** The FAIL is the same completion guard, at `qa_331_stills.gd:25` (stderr 765 B). The file has no `_complete()` call. 23 PASS lines, including 15 `still331 saved ...` lines (15 stills written). `STILL331_DONE` is printed. The shot block ran at 1280x720 after `START_WINDOW skipped=qa window=1280x720` (log line 152).

## 5. Packed proof (read from `docs/qa/654/logs/`)

| item | evidence | result |
|---|---|---|
| headless boot | `headless.log` `BUILD170_EXPORT ok=true checks=37 failures=0`, `version=godot-alpha.11.117`, `packed-console.txt` exit=0, 27 s, stderr 0 B | 37 / 0 |
| windowed D3D12 1200x690 boot | `window.log` `BUILD170_EXPORT ok=true checks=38 failures=0`, `window=(1200, 690)`, adapter AMD Radeon Graphics, 9 stills | 38 / 0 |
| GL fallback title boot | `packed-console.txt` `gl-fallback exit=0 sec=74 stderr_bytes=0`; `START294 summary tag=gl first_frame_ms=59421 enter_ms=60003 control_ms=67241 veil_ms=3440 frames=573 mean_dt_ms=105.18 worst_dt_ms=48181.27 lum_frames=0 near_black=0` | exit 0 |
| ending stills | `ending-1200x690.log` `QA qa_644_ending_stills: 12 check(s), 0 failure(s), 57 s`, exit 0 | 12 / 0 |
| 15 stills | `file` on `stills/*`: 15 PNG, every one 1200 x 690 | 15 of 15 |
| `hit_miss` | `headless-qa_492_hit_miss_guard.log`: `Hit/miss sound guard: 36 check(s), 0 failure(s)`; stderr 250 B (18 ObjectDB leaked, 2 resources in use at exit) | 36 / 0 |
| `island_hours` | `headless-island_hours_smoke.log`: 290 PASS, 0 FAIL, `Island hours smoke: 0 failure(s)`; stderr 1495 B (`LandmarkArt` lines); exit 0 | 290 / 0 |
| `qa_third_person` | windowed `probes-1200x690-qa_third_person-run1.log`: 56 PASS, 0 failures, exit 0, 48 s; headless `headless-qa_third_person.log`: 54 PASS, 0 failures, exit 0, 33 s, stderr 0 B | 56 / 0 and 54 / 0 |

### Payoff frame at 1200x690 (ceiling 22.2 ms)

| run | checks / failures | PAYOFF_FRAME |
|---|---|---|
| 11.117 packed run 1 (clean) | 37 / 1 | `max=22.68 over_budget=1 over=[22.7] samples=632` |
| 11.117 packed run 2 (disturbed) | 37 / 2 | `max=36.44 over_budget=19 samples=477` |
| 11.117 probes.sh run (disturbed) | 37 / 2 | `max=42.35 over_budget=20 samples=476` |
| 11.116 packed run 1 (clean) | 37 / 1 | `max=22.64 over_budget=1 over=[22.6] samples=631` |
| 11.116 packed run 2 (disturbed) | 37 / 2 | `max=34.74 over_budget=19 samples=479` |
| 11.116 packed run 3 (clean) | 37 / 1 | `max=23.43 over_budget=2 over=[23.4, 22.8] samples=631` |
| 11.115 control, same host and hour | 37 / 1 | `max=23.78 over_budget=1 over=[23.8] samples=631` |

- **The 1200x690 number is host noise, not a regression.** Reasons: (1) 11.117 run 1 is 0.04 ms above 11.116 run 1 and 0.75 ms and 1.10 ms *below* 11.116 run 3 and the same-hour 11.115 control, so it sits inside the spread of the same builds on this host; (2) the sample count is not fixed (the probe stops when the payoff window closes: 631, 632, 477, 476, 479 in these runs), so 632 against 631 is timing, not a changed sample count; (3) in the same probes.sh session `qa_331_perf` read 25.46 ms mean with 46 of 48 idle frames over 22 ms, and the opening-loop runs read 36.44 and 42.35 ms, so the host was slow; (4) the code delta adds Cove jetty nodes only and touches no Meadow or Words frame code.
- What I cannot prove either way: there was no same-hour 11.116 control run beside 11.117, and only one clean 11.117 run exists. A 0.04 ms difference cannot be told apart from noise without more runs.
- Note: 11.117 run 2 and the probes.sh run each had a second failure (the Words arrival caption, section 4), not only the payoff check.

## 6. The jetty in the packed EXE

- **It ran on the packed EXE.** `jetty-exe.log` line 1: `PROBE_BIN mode=main-pack ... pack=/c/Users/error/freebuff/build/StarlightHollow-11.117-2026-12-28/StarlightHollow.exe pack_sha256=6376d91d...`. `packed-654.sh` starts the engine with `--main-pack <that EXE>`, a fresh copy and data root, windowed D3D12 1200x690. The probe script itself is the repo copy (`docs/qa/652/scripts/qa_652_jetty_walk.gd` plus the repo `qa_base.gd`), as for every probe in `probes.sh`; the game code comes from the pack. `START_WINDOW skipped=qa window=1200x690`, `WALK_VIEW viewport=1152x662 root=1200x690`. Result: **18 checks / 0 failures, exit 0, 44 s, stderr 0 B**.
- Deck read from the EXE's mesh: `WALK_DECK world_top=0.310 world_x=[2.82, 5.18] world_z=[-55.94, -44.06] length=11.88 width=2.36`. Under `CoveJetty`: 2 bodies (`CameraOccluder` layer 128, `CoveJettyDeck` layer 1); `island_collision_objects=283 island_shapes=334`. Box: 11.880 x 0.300 x 2.360, world top 0.310, layer 1, mask 0. `WALK_RIM opening x=[2.77, 6.46] z=[-55.94, -44.06]`.
- **She stood on the deck at all three stances** (floor `CoveJetty/CoveJettyDeck@0.310`, `stood_on_jetty=true`, feet 0.001 m above the top):

| stance | pos | feet y | above deck | floor |
|---|---|---|---|---|
| shore approach | (3.95, 0.628, -41.87) | 0.608 | +0.298 | `Walkable@0.605` (shore, not deck) |
| land end | (3.99, 0.331, -44.82) | 0.311 | +0.001 | `CoveJettyDeck@0.310` |
| mid | (4.00, 0.331, -49.95) | 0.311 | +0.001 | `CoveJettyDeck@0.310` |
| far end | (4.01, 0.331, -55.08) | 0.311 | +0.001 | `CoveJettyDeck@0.310` |
| jump at far end | takeoff 0.311, apex 1.457, landed 0.310 | landed -0.000 | | `CoveJettyDeck@0.310` |
| step off the +x side | (7.57, -2.380, -49.20) | -2.400 | -2.710 | in water, 0.900 m below the sea |
| back on the deck | (4.00, 0.331, -44.95) | 0.311 | +0.001 | `CoveJettyDeck@0.310` |

- **Not proven about that walk:** only this route was walked. Other step-off points (far end, land end, -x side, the rim strip), the whole rim, and the out-of-bounds reset in the EXE were not walked (the reset was proved in 653 on a clean clone at `5b6c657`; the same game code is in this build). The walk is scripted input, not a child, not a pad and not a camera held by a person. The Falls ribbon was not walked in this build (the Words rim was: see doc error 5). I did not view the stills.

## 7. Desktop state and ally zip

- Desktop holds **one** playable build folder: `StarlightHollow-11.117-2026-12-28` (the other `StarlightHollow-ally-11.*.zip` files are archives, not folders).
- `C:/Users/error/freebuff/build/old-builds/` holds `StarlightHollow-11.116-2026-12-28` and `StarlightHollow-11.116-2026-12-28-build-stamp`; `diff -rq` between them is empty; `BUILD.txt` in 11.116 reads `godot-alpha.11.116`, `208629072 bytes`.
- Desktop ally zip `StarlightHollow-ally-11.117.zip`: **141,060,824 B**, SHA-256 **`fef14d66d4487cd46ce62a74d13f1ff4cbf7baa9a1cbd222c91f15e568a5d67b`**, **52 entries** (49 files + the 3 folder entries `licenses/`, `logs/`, `stills/`). `unzip -tq`: no errors. Its 49 files total 219,474,968 B, the same as the Desktop folder. It holds `CREDITS.md`, the 7 licences, `logs/build-11.117-record.md`, the 15 stills and the EXE. All three numbers match the brief.

## 8. Doc errors in High's records

1. **`qa_331_perf` is described as failing on the payoff budget. It does not.** `docs/qa/654-build-11.117.md` section 2 says "the same `PAYOFF_FRAME` budget check (stderr 513 B), host load". The real FAIL is the completion guard `the probe reached its own end (no script error aborted it)` at `qa_331_perf.gd:198`. The probe has no payoff check and no `_complete()` call. Its 6 checks pass. The perf numbers it printed were under load, but they are not checks. Same class as `qa_331_stills`, not host load.
2. **The `qa_opening_loop` failure list leaves out the Words arrival caption FAIL.** Section 2 lists only the frame-budget check for the probes.sh run (37 / 2), and the section 4 note says "The one FAIL of run 1 and the two of run 2 are the probe's own `PAYOFF_FRAME` over-budget check". For run 2 (packed) and for the probes.sh run, one failure is the payoff check and the other is `No worksheet instruction is visible at Words arrival (caption='Find the three missing pages...')`. The same omission is in the 11.116 record for its run 2. The BUILD-NOTES do not mention the probe runs at all.
3. **`qa_331_stills` check and still counts are wrong.** Section 2: "Its 24 real checks pass; the 4 stills were written." The log reads `24 check(s), 1 failure(s)`: 23 PASS lines and 1 guard FAIL. The log has 15 `still331 saved` lines (15 stills), not 4.
4. **The `(windowed 1200x690)` labels for `qa_331_perf` and `qa_331_stills` are only the launch size.** Both probes reset their own window: `qa_331_perf` measured at `window=1920x1080` (`QA331_PERF quality=low window=1920x1080 viewport=1152x648`), and `qa_331_stills` shot at 1280x720 (`START_WINDOW skipped=qa window=1280x720`).
5. **"Words was walked at `5b6c657`, 22/0, not re-run in this build" is wrong.** The gate entry `rim_wall` (`qa_rim_wall.gd`, the Words rim walked outward at 16 headings) ran in the 11.117 gate at `9f81984`: `rim_wall.log` has 22 PASS, 0 FAIL, `RIM_WALL island=words vertices=3673 lip=96 points=96 walls=1`, and the log is identical line for line to 11.116's. Both the record (What is not proven) and the BUILD-NOTES (Not proven) say this. The Falls ribbon still was not walked; that part stands.
6. **Nit: the final folder bytes are missing.** The record gives the first seal (48 files, 219,458,126 B) but not the final 49-file size (219,474,968 B, measured). The count (49 files, 48 entries) is right.
7. **Nit: the final zip numbers are not in the record.** Section 7 says they are "given in the hand-off report for this turn" and quotes only the zip built before the last text edit (52 entries, 141,060,685 B, `a1ca2b2e...`). The final zip on disk is 52 entries, 141,060,824 B, `fef14d66...` (verified); the record cannot quote its own hash because it sits inside the zip, but the repo copy could state the final numbers.
8. **Nit: "listed in 652c" for `qa_331_stills`.** 652c listed the class (169 non-gate probes with no `_complete()`), not this probe by name.

## What I could not check

- I did not re-run the gate, the export, the probes or the jetty walk. All run numbers are read from the committed logs, joined with the on-disk tree, hashes and seal.
- I did not view the stills or the game on screen; the two 652 stills and the 15 build stills are files only to me here.
- No human play, no pad or touch hardware, no ROG Ally or handheld frame rate.
- The payoff question cannot be closed with one clean run: no same-hour 11.116 control was run beside 11.117.
- Whether a child sees the worksheet caption at Words arrival in normal play (the intermittent FAIL in section 4) is not proven; it showed in 2 of 3 opening-loop runs of 11.117 and in 11.116 run 2, all on a busy host.
- The out-of-bounds reset and other step-off points were not walked in the EXE; the Falls ribbon was not walked.

## End verdict

**GO** for handing 11.117 to the son to play. The Cove jetty deck is walkable in the packed EXE (stood on the deck at land end, mid and far end, +0.001 m), the gate is 125 / 5158 / 0 at `9f81984` on a clean tree, only `island_runtime.gd` (plus the two probes and the version strings) differs from 11.116 as game/probe code, the seal and hashes hold (EXE `6376d91d...`, 48 of 48 OK in both folders), and the Desktop holds one build plus a checked ally zip. The eight doc notes above are not blocking. High may want to fix notes 1-5 in the record and add the Words caption FAIL as an open item.
