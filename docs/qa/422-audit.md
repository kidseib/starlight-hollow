# 422 — independent audit of 419, 420 and 421 (CI test fixes)

Date: 18 December 2026
Branch: `godot-development`
Start HEAD = origin: `543c9e114fef826c87422beeb644fb9efcac720c` (`543c9e1`)
Version: `godot-alpha.11.74`
Nature: independent audit only. No test, probe, runtime, content, workflow, guard, allowlist, preset, script, seal or zip changed. Docs only: this file, corrections in `docs/qa/419-ci-red-export-step.md` and `docs/qa/421-ci-quest-campaign-flake.md`, `HANDOFF.md`, `MISSION_STATE.md`. Own logs and scratch are in gitignored `godot/build/qa/422-audit/`.

**Verdict: FAIL for the 419–421 set. 420 PASS. 421 PASS with docs-only record corrections (code proven). 419 FAIL: one real check is no longer executable and the record says the opposite.**

- **Proven:** 420's stale-test cause and fix; 421's nil `'book'` path and probe aim-race interception, the fix, all 214 checks kept, and the flake gone in the measured samples; 419's four causes and the vine/spring/`_complete`/Listen fixes (with the one lost-check defect below); workflow hashes and step order unchanged; green GitHub run `50394007721`; seals/zips unchanged; fail-fast logger exits 1 on a SCRIPT ERROR.
- **Claimed only / not proven:** release path since 419; artifact downloaded/booted; Linux-runner flake rate; `pwsh` guard on Windows PowerShell; Android APK guard; positive Listen outside the opening arc; real display only on Windows D3D12. See §8.
- **False (record claims, corrected in the records):** 419 "check kept / check unchanged / no check deleted"; 419 "only caller is workflow line 140"; 419 "392 narrowed `_guide()`"; 421 "2/8 failed ... 6/8 pass" (actual 4/8 and 4/8) and "same cascade" for the `dbg2` batch; 421 "bobbing `FunPickup0` at about (-9, 24.88) crosses the ray in its 2.33 s cycle" (actual: two rotating boxes, orb at `(-8.6189, y, 24.1876)`). 420 had no record error found.

## 1. History, files, hashes and workflow

`git log --reverse 9b4b6bc..HEAD` has 7 commits:

| Commit | Piece | Content |
|---|---|---|
| `f5c0d41` | 419 code | `qa_complete_campaign.gd` +15/−4, `qa_playthrough_a.gd` +30/−5 (total +45/−9). The brief listed 419 as `7e0bd72`, `b77c800` and omitted this code commit. |
| `7e0bd72` | 419 docs | `HANDOFF.md`, `MISSION_STATE.md`, new `docs/qa/419-ci-red-export-step.md` |
| `b77c800` | 419 docs | `HANDOFF.md`, `MISSION_STATE.md`, `docs/qa/419-ci-red-export-step.md` (push run and next failure) |
| `ebb5ed1` | 420 code | `godot/tests/cinematic_smoke.gd` only, +25/−4 |
| `11b36b3` | 420 docs | `HANDOFF.md`, `MISSION_STATE.md`, new `docs/qa/420-ci-cinematic-step.md` |
| `8b39771` | 421 code | `godot/tests/quest_campaign_smoke.gd` only, +77/−12 |
| `543c9e1` | 421 docs | `HANDOFF.md`, `MISSION_STATE.md`, new `docs/qa/421-ci-quest-campaign-flake.md` |

`git diff --name-status 9b4b6bc..HEAD` lists exactly 9 paths: `HANDOFF.md`, `MISSION_STATE.md`, the three new records, and 4 GDScript test/probe files above. Nothing in runtime, content, workflow, guard, allowlist, presets, `VERSION`, `project.godot`, seals or zips. No tracked `.exe`, `.zip` or `.pck` changed or added.

Hashes on HEAD match the start state and the 418/419 records:

- `.github/workflows/godot-playtest.yml` `4130de7a74feb0bacf1d0b98b1574854b3f777a092c0206c027149cd6d64bded` (435 lines); YAML parsed independently with Bun and matches the `9b4b6bc` version.
- `windows-preview` steps are unchanged in order: checkout; Download Godot and Windows export template; Import, smoke test and export; Guard the exported pack (`shell: pwsh`); Package credits, licences and SHA256SUMS; Cinematic skip and completion; upload-artifact. Guard is after export and before package/upload. `adventure-alpha-release` still `needs: [prepare, windows-preview]`.
- Guard `godot/tools/qa/windows/check_pack.ps1` `b387b5eea4e7193db06e809d571ba3c7d27c9bcc0a67a072b422a70a96a76f2c`; allowlist `7595d5f0a6000f1e3daf929d25ca089ab0811707aba10567efe49902e01418cc`; `build.ps1` `29d4c0e7323e962b02c76412fff4c3e87d30e046ff9f01a1542ac4b0fd59b68f`; `VERSION` `b9ff73b91244c85e4ca4e2c497de6ad9aed77d2dafc9c59156db6f2ea8063a9d` (content `godot-alpha.11.74`); `project.godot` `ce9baa9a0cec7facfc2c6231cb2aa631c84ccd48199beef354734f08183844ab`; presets `b2e67ac3…` unchanged.

## 2. Diff review and check integrity

### 419 — FAIL (one check lost; other fixes sound)

- **Vine walk** (`qa_playthrough_a.gd`): loop up to 6 rounds, nearest remaining tangle, `_walk_to` (1.2 m, 8 s) with E held, 90 frames, E released after. Matches `opening_quest.gd` `_rescue_tick` (nearest tangle within 5.8 m of camera, progress 1.35/s while whisk held, clears at 1.0; `docs/qa/256-route-failures.md`). The original check text and mechanic are kept. Sound.
- **Spring wait**: replaces fixed 65-frame wait with a bounded 240-physics-frame loop until `quest.carrying == id`. Matches the old failure (letter carried at frame 73) and `grove_story.gd` spring trigger. Sound in itself.
- **Lost check (real defect):** the same edit moved `_check(quest.carrying == id and entry.done, "Rescued and carried " + id)` from line 171 (2 tabs, ran for all three letters) to line 196 (3 tabs, inside `else:`). It now runs only for `grove-letter-u` and `grove-letter-n`; `grove-letter-s` runs the `if id == "grove-letter-s":` branch and skips the check. Evidence: old `419-work/fixed-headless/run.log:136` has `PASS: Rescued and carried grove-letter-s`; after the fix `run-final.log` has only u (line 143) and n (line 152), and the new audit run `runs/419_complete.log` and CI run `50394007721` also show only u/n. `grep` finds 0 occurrences for s in the 109-check run. The s rescue still runs and a full miss still derails later checks, but `entry.done` false with `carrying` true would now pass unnoticed. This directly contradicts record §4B "keep `_check(...)`" and §4D "no check deleted". Not fixed in 422 (audit only); see §9.
- **`_complete()`**: added at the end of `_hollow()` in `qa_complete_campaign.gd`, the only script extending `qa_playthrough_a.gd`. Matches piece 401's `qa_base.gd` rule. Sound.
- **Listen checks**: inside `_opening_arc()` the probe checks `game.navigation == guide_before and game.navigation != arch_at` ("Listen keeps the opening arc quiet"); outside the arc it keeps the old `is_equal_approx(arch_at)` positive check. The probe never lights the lantern, so all 4 chapters take the quiet branch. Source confirms `_opening_arc()` is `island.id in ["meadow","grove","words"] and not star-lantern-lit and opening-lantern-ask` and `_guide()` starts with `if _opening_arc(): return`. The quiet branch is correct for this route; the positive branch is now exercised nowhere in the repo (as the record already discloses under coverage). Not a loosened check, but a coverage gap.

### 420 — PASS

`godot/tests/cinematic_smoke.gd` (+25/−4) read in full:

- Expects the current authored opening: 2 cinematic lines `story-open-one`/`story-open-two` at 0.4 s / 2.0 s (`content.json` 785–803, `OpeningTimeline` gives 0.4/2.0 and finish 4.8), and replaces the old 2 cold-open lines check with `not game.cold_open.has_content()` (empty `lines`, `line_at`, `cues`; same rule as `opening_smoke.gd`).
- Adds a real order check `lines_spoken == ["story-open-one", "story-open-two"]` by stepping `_process(0.1)` at 0.4 and 2.0 s. Note the first line is spoken by `play()` immediately; stepping at 2.0 s triggers the second. The check still verifies both ids and order.
- `_wait_active(max_ms = 30000)` waits on `physics_frame` for `explorer.active` after skip, automatic completion and missing-lines fall-through; the following active check is kept and still fails if control never arrives. Bounded wait, not a bypass.
- Old test ran 16 checks (11 PASS / 5 FAIL in CI; its conditional timing check was skipped because size 2 ≠ 3); new test runs 19 checks. No check dropped without replacement and no loosened assertion. Local before/after logs and CI confirm the 5 old FAILs gone.

### 421 — PASS (code and checks), with record corrections

`godot/tests/quest_campaign_smoke.gd` read in full (+77/−12):

- `_stance(node)` accepts a stance only when the ray hits a `ZapTarget` with `get_parent() == node`; it still tries the 8 angles.
- `_zap(point, owner, done)` waits up to 150 physics frames for the ray on the owner's own `ZapTarget`, then presses E (3 frames down, 17 up). It retries up to 3 attempts only when the real effect (`carrying == id` or `carrying.is_empty()`) has not landed; other `_zap` callers keep the old single press. If a target is genuinely blocked, the bound expires, E is pressed anyway and the check still fails.
- Reload Hollow: bounded 15 s wait for `game.island.id == "hollow"` and `is_instance_valid(game.island.wishing_lights)`; the celebration-book check is nil-safe with the same text; `_world_action` on `return_finale.page_post` is skipped only when the node is absent, and the replayable check then fails normally instead of raising SCRIPT ERROR. This fixes old line 112 `game.island.wishing_lights.book.visible` on `Nil`.
- `ScriptErrorLogger extends Logger` counts `Logger.ERROR_TYPE_SCRIPT`; `_watch()` prints `aborted on engine SCRIPT ERROR (...)` and calls `quit(1)` on the next frame. Normal `_check` `push_error` is not counted, so the normal FAIL list/summary still runs (confirmed by the audit's `error_type_probe.gd`: `script_count=0`, exit 0).
- `_wait_active(30000)` after each `_boot()` for real-display warm-up; no existing guide deadline changed.
- All 214 checks kept with the same texts: 78 `_check(` call lines old vs new differ only in the nil-safe reload line, which keeps `Repeat visits restore the celebration book and music`; local single/parallel and CI runs all print 214 PASS / 0 FAIL. No check hidden or weakened.

## 3. Causes against source and measurements

- **419 opening arc / Listen:** proven in source (`docs/qa/419-ci-red-export-step.md` §4D and `meadow.gd` `_opening_arc()`/`_guide()`); fresh save hears Honey's ask and never lights the lantern, so the guide stays quiet. `_opening_arc` was narrowed in `16f7f73` after `8aa45d7`; piece 392 (`acf6335`) changed opening speech protection (`_opening_speech_protected`/`_queue_or_record`), not `_guide()` or `_opening_arc()` (record wording corrected). The vine/spring/wrong-wait causes are confirmed by source and before/after logs.
- **420 stale cinematic test:** proven. `content.json` has two cinematic lines at 0.4/2.0 and an empty `cold_open`; history `e78b430` and `a7ec583` and `docs/iterations/175-story.md` match; `opening_smoke.gd` already asserted the same rules; CI failure lines match the old fixed expectations and fixed `await _frames(2)` waits.
- **421 nil `'book'` path:** proven. Pre-fix line 112 dereferenced `game.island.wishing_lights.book` after the Words failure left `game.island` as Meadow and `wishing_lights` null; engine SCRIPT ERROR at that line aborted `_run` before `quit()`, and the SceneTree hung (CI attempt 1, 20-minute timeout). The old code at `11b36b3` has the same line 112.
- **421 Words interception:** the interception itself is proven; the record's geometric explanation was wrong. Audit measurements:
  - `FunPickup0` node is `(-8.618912, 1.036018, 24.18763)` with base `(-8.618912, 0.975459, 24.18763)` (`godot/build/qa/422-audit/pickup_probe.log`), a big pickup with a `1.25` cube `ZapTarget` (`fun_pass.gd`: `i % 6 == 0`), rotating at `1.2 rad/s` (`:177`) and bobbing in y ±0.11 at 2.7 rad/s (`:176`).
  - The sun page node is at `(-9.00, 0.10, 24.00)` (`dbg2` pickup-pre line), with a `1.5 × 2.0 × 1.5` `ZapTarget` at `(0, 0.9, 0)`; item nodes bob in y ±0.08 (2.1 rad/s) and rotate at `0.45 rad/s` (`island_quest.gd` `tick()` lines 115–117).
  - At the angle-0 stance `(-9, 0.20, 28.20)` the aim ray runs at `x = -9`, `y ≈ 1.11` through both boxes. Both vertical spans contain the ray at every bob phase, so the y-bobs do not make a box leave the line. The winner is whichever **rotated** front face is nearer: the page front along the ray is `z ≈ 24.75–25.06` (flat face to corner), the orb front is `z ≈ 24.69–24.81`.
  - Failing runs hit the orb (`dbg2` run4 `(-9.00, 1.10, 24.82)`, run5 `(-9.00, 1.13, 24.88)`, run2 `24.87`), `pending_zap` zaps `FunPickup0`, and the next frame the ray cleanly hits `words-page-sun` at `z = 24.75`; the page is missed. Read-only probes of old code (`old_probe2a.log`, `old_probe2b.log`) in passing runs measured the stance ray hitting the page's own `ZapTarget` (`is_page=true`, `is_orb=false`, `fun0_taken=false`, hit `z = 25.0505` and `24.9135`), then the press carrying `words-page-sun`.
  - The flake driver is therefore the phase race between the two Y-rotations (set by real-time arrival pace), not the 2.33 s y-bob cycle. The `Fix` still addresses the real defect (own-target stance and bounded aim/press retries).
  - The `dbg2` batch actually failed **4/8** (run2–run5), each 100 PASS / 1 FAIL, exit 1, stopping early through `quit(1)` in the instrumented copy at the missed sun pickup; it did not show the cascade. The full cascade (16 FAIL, `book` SCRIPT ERROR, hang) is the plain `par/` batch (3/6 failed). Both record statements are corrected in the 421 record.

## 4. Local reruns with exact CI flags

All logs in `godot/build/qa/422-audit/runs/` and `run_local.out`; Godot 4.7.2 `ed1daf0bf`, Windows.

| Command | Result |
|---|---|
| `qa_complete_campaign`: `--headless --fixed-fps 60 --audio-driver Dummy --path godot --script res://tools/qa/qa_complete_campaign.gd` | exit 0, 109 PASS / 0 FAIL, 62 s internal, 66 s wall; 0 `ERROR:`/`WARNING:`/`SCRIPT ERROR`; 4 × `PASS: Listen keeps the opening arc quiet`; `Rescued and carried` only `grove-letter-u` and `grove-letter-n`, **no s check** |
| `cinematic_smoke`: `--path godot --audio-driver Dummy --resolution 1280x720 --script res://tests/cinematic_smoke.gd` (real display, D3D12 AMD, 1920×1044) | exit 0, 19 PASS / 0 FAIL, 18 s wall; includes `The opening has one timeline owner for its two cinematic lines`, `Player is active after a skip`, `Player is active after automatic completion`, `Missing cinematic lines fall through to play` |
| `quest_campaign_smoke`: `--headless --fixed-fps 60 --path godot --script res://tests/quest_campaign_smoke.gd` | exit 0, 214 PASS / 0 FAIL, 41 s wall |
| `quest_campaign_smoke`, 6 processes in parallel | 6/6 exit 0, 214 PASS / 0 FAIL each, 91–92 s wall each |
| Fail-fast scratch probe (`failfast_probe.gd`, same Logger + `_watch` pattern, injected Nil write) | exit **1**; engine `SCRIPT ERROR` at `failfast_probe.gd:48`, then `Quest campaign smoke: aborted on engine SCRIPT ERROR (...)` |
| Scratch normal FAIL (`error_type_probe.gd`, `push_error("FAIL: scratch check failure")`) | exit 0; `AUD422_ERROR_TYPE script_count=0`, normal failure not mistaken for SCRIPT ERROR |

`qa_complete_campaign` and `quest_campaign_smoke` were also rechecked from logs of the real CI runs (below). The local sample is small; see §8.

## 5. GitHub runs checked read-only with `gh`

- **Run `50394007721`** (`kidseib/starlight-hollow`, event `push`, head `8b397716b3fa33adce08f2ba00108a754a77a638`, attempt 1, created 2026-12-18 21:40:14 UTC, completed 21:46:12 UTC, conclusion `success`). Jobs: `prepare` success; `windows-preview` success — Import/export 21:41:14–21:45:32, Guard 21:45:32–21:45:37, Package 21:45:37, Cinematic 21:45:37–21:46:04, upload-artifact 21:46:04–21:46:09; `android-preview` and `adventure-alpha-release` skipped by design.
  - Full log (`422-audit/gh-50394007721.log`, 14,744 lines): `PASS: A real zap picks up words-page-sun` 21:44:28; `Quest campaign smoke: 0 failure(s)` 21:44:38; `QA qa_complete_campaign: 109 check(s), 0 failure(s), 25 s` 21:45:05; `PACK OK entries=2200 allowlisted=2200 unexpected=0 missing=0 forbidden=0` 21:45:36; 4 × `PASS: Listen keeps the opening arc quiet`; cinematic 19 PASS / 0 FAIL; no engine `SCRIPT ERROR` / `ERROR: FAIL` (the text "SCRIPT ERROR" appears once only in the commit-message metadata row, not engine output).
  - Artifact `Starlight-Hollow-Godot-Windows-x64`, id `17270310831`, 136,686,678 B, created 21:46:09 UTC, not expired.
- **Run `50380122708`** (419 push, head `7e0bd72`, conclusion failure): Import/export passed (`QA qa_complete_campaign: 109 check(s), 0 failure(s), 42 s`, 20:24:37 UTC), guard `PACK OK entries=2200`, package passed (EXE 211,760,888 B), cinematic failed with the 5 stale-test FAILs; upload skipped; release skipped.
- **Run `50382898366`** (420 push, head `ebb5ed1`): attempt 1 cancelled at the 20-minute Import timeout with the `quest_campaign_smoke` Words cascade (16 FAIL, SCRIPT ERROR at `quest_campaign_smoke.gd:112`, no exit); attempt 2 success, Import 109/0 32 s, cinematic 19/0, artifact id `17266097894` 136,685,494 B, 12 files uploaded.
- `gh run list` confirms the sequence and the older failed runs. No release job has run since 419.

## 6. Seals, zips, stray copy, tree

- All 7 seal directories `godot/build/seals/windows-11.68-final` … `windows-11.74-final`: `sha256sum -c SHA256SUMS` exit 0 each.
- 11.74 EXE `d93a00a3abb1ee9aaa80751fcbf52b782d92853711a8323b0a9c8c128794c05e`; 11.74 zip `fe7db10cfe21dc74c2f3698b5cf7062af2f7d794c1c4d8d94dd859b14ae3a873`; 11.73 EXE `45586650…`; 11.73 zip `2c750eb0…`; 11.72 zip `12bd72e8…`; unchanged.
- Stray copy `godot/build/qa/410-work/stray-godot-tree` has 66 files; `godot/godot` is absent; 0 tracked `.exe`/`.zip`/`.pck`; seals and zips not in the diff.
- Before the docs commit: HEAD = origin = `543c9e1`, `git status --short` empty (422 scratch logs are under ignored `godot/build/qa/422-audit/`).

## 7. Record honesty and corrections applied

- **`docs/qa/420-ci-cinematic-step.md`: no correction found.** All measured counts, timings, hashes, run facts and "not proven" items checked out (one minor wording note: `lines_spoken` already has the first line from `play()`; the check is still real).
- **`docs/qa/419-ci-red-export-step.md` corrected (docs only, marked `[422 audit]`):**
  1. Added the omitted code commit `f5c0d41`.
  2. Corrected "its only caller is workflow line 140": `qa.ps1 -Campaign` also runs it; the 414 gate did not use `-Campaign` and has no campaign log.
  3. Recorded the lost `Rescued and carried grove-letter-s` check (§4B and §4D claims "keep/unchanged/no check deleted" were false); added §9 with the open code defect and next step.
  4. Corrected the `392` attribution: `acf6335` changed opening speech protection, not `_guide()`/`_opening_arc()`.
- **`docs/qa/421-ci-quest-campaign-flake.md` corrected (docs only, marked `[422 audit]`):**
  1. `dbg2` 8-parallel result: 4/8 failed (run2–run5), 100 PASS / 1 FAIL, early `quit(1)`, 4/8 passed 214/0; the cascade/SCRIPT ERROR/hang belongs to the plain `par/` 3/6 batch.
  2. Cause geometry: FunPickup0 position/base, `1.25` box, and the rotation-phase competition (page 0.45 rad/s, orb 1.2 rad/s) replace the wrong "±0.11 y-bob / 2.33 s cycle / about (-9, 24.88)" explanation; added the passing-run `is_page=true` measurement.
  3. Updated §7 to separate the proven interception from the source-plus-measurement rotation detail.
- **`HANDOFF.md` / `MISSION_STATE.md`:** old 419/420/421 entries are left as written (history); the new 422 entry points to the corrections and this audit.

## 8. Limits and what is not proven

- **Release path not run since 419:** run `50394007721` was an ordinary push, so `android-preview` and `adventure-alpha-release` were skipped; the last run that reached release/package upload is before 419 (the 419 run failed at cinematic before upload; the 420 rerun and 421 run uploaded artifacts only).
- **Artifact not downloaded or booted here:** neither in this audit nor in the 419–421 pieces. Size/name/digest are API facts only; no EXE was executed from the downloaded artifact.
- **Flake sample size:** before samples are 6 plain (3/6 fail) and 8 instrumented (4/8 fail); after samples are 8 + 8 in the piece plus 1 single + 6 parallel in this audit (all pass). This shows the failure is reproducible and the fix holds in these batches, not a statistical flake rate.
- **`pwsh` on `ubuntu-latest`:** the guard step runs `shell: pwsh` on the Linux runner, not Windows PowerShell; its `PACK OK entries=2200` result is real for that environment only.
- **Android APK unguarded:** `android-preview` exports and uploads without `check_pack.ps1`; the guard covers the Windows pack only (unchanged, and noted in earlier records).
- **Positive Listen guidance outside the opening arc:** not exercised by `qa_complete_campaign` (all 4 chapters take the quiet branch); still a coverage gap disclosed in 419.
- **Desktop/visual limits:** real-display checks ran on Windows D3D12 only, not Linux xvfb/llvmpipe; no windowed human or child playtest was done; no new build/seal was made in 422.
- **CI debug:** the interception is proven on Windows with the same flags and from CI failure text; there was no debugger on the Linux runner itself.

## 9. Next item before the January freeze

1. **Restore the lost check (closes the only code defect):** dedent `godot/tools/qa/qa_playthrough_a.gd:196` back to 2 tabs so `_check(quest.carrying == id and entry.done, "Rescued and carried " + id)` runs for `grove-letter-s` too; run the exact CI `qa_complete_campaign` command and expect **110 checks / 0 FAIL**; update the 419 record and check count; push and confirm CI green on the new head.
2. **Then dispatch the release path** (`workflow_dispatch` with `publish=true` or a `[release]` push) from the green tree, and download and boot-check the artifact.
3. Human/child playtest of 11.74 stays open.
