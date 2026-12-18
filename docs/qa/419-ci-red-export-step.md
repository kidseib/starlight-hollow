# 419 — Why the GitHub workflow was red, and the fix to `qa_complete_campaign`

Date: 18 December 2026
Branch: `godot-development`
Start HEAD = origin: `9b4b6bc60c4df0ac757b18efcbceb1e440054424`
Version: `godot-alpha.11.74`
Commits: `f5c0d41` (code: `qa_playthrough_a.gd` +30/−5, `qa_complete_campaign.gd` +15/−4; total +45/−9), `7e0bd72` and `b77c800` (docs). The brief listed only the two docs commits. [422 audit]
Files changed: `godot/tools/qa/qa_playthrough_a.gd`, `godot/tools/qa/qa_complete_campaign.gd` (test probes only)
Not changed: any game/runtime script, `VERSION`, `project.godot`, `.github/workflows/godot-playtest.yml`, `check_pack.ps1`, `pack_allowlist.txt`, export presets, `build.ps1`, seals or zips. No new build.

Workflow status at commit time: not re-run on GitHub; local reproduction of the exact CI command exits 0. After push, the workflow did run on GitHub (run `50380122708`, see §8): the export step and the guard step passed, the package step passed, and the workflow is still red at the next step, `Cinematic skip and completion` (`tests/cinematic_smoke.gd`), which was never reached before. That step is a separate, pre-existing stale test and is not changed by this piece.

## 1. Real CI failure text (obtained, not guessed)

Source: `gh` CLI, read-only, authenticated as `kidseib` (scopes gist, read:org, repo, workflow). Download of failed log for run `50375289208` (push on `c831d7b`, job `windows-preview`, step `Import, smoke test and export`, 2026-12-18 19:48:45–19:54:34 UTC, exit code 1). Full log saved in gitignored `godot/build/qa/418-audit/gh-run-50375289208-failed.log`; the QA section is in `godot/build/qa/419-work/ci-qa_complete_campaign-50375289208.log`; the step lines only are in `godot/build/qa/419-work/run50375289208.log`. Run `50366940944` on the 414 stamp failed with the same text.

Exact QA lines from the step (timestamps 2026-12-18 UTC):

```
19:54:29.5608153Z PASS: Q switches to the Leafwhisk
19:54:29.8961254Z ERROR: FAIL: Holding the Leafwhisk near the vines frees Mossy Puff
19:54:29.8965131Z NOTE: rescue_ready=false tangles=2
19:54:30.0657132Z PITCH_INJECTION current=0.000 want=-0.586 mouse=0
19:54:30.2202820Z ERROR: FAIL: Zapping Mossy Puff wakes the first sunbeam
19:54:30.2206066Z NOTE: sunbeams=0
19:54:30.4059863Z PASS: Jumping into the floating sunbeam catches it
19:54:30.4060531Z NOTE: sunbeams=1
19:54:30.5056046Z ERROR: FAIL: Three sunbeams complete the opening
19:54:30.5058303Z NOTE: sunbeams=2 opening_ready=false
19:54:30.5059916Z PASS: The opening leaves Meadow practice optional
19:54:31.3740072Z ERROR: FAIL: Walking into the grove arch travels to Letterleaf Grove
19:54:31.3744655Z ERROR: FAIL: the probe reached its own end (no script error aborted it)
19:54:31.3748532Z NOTE: island=meadow position=(-28.83952, -0.92606, -15.31135)
19:54:31.3749419Z QA_TURN_INJECTIONS=9 PITCH_INJECTIONS=2 LOOK_FALLBACKS=0 MOVE_FALLBACKS=0 TURN_CLOSURES=0
19:54:31.4590860Z QA qa_complete_campaign: 13 check(s), 5 failure(s), 4 s
19:54:31.5720022Z ##[error]Process completed with exit code 1.
```

The step uses `shell: /usr/bin/bash --noprofile --norc -e -o pipefail {0}`, so the step stopped at `qa_complete_campaign` (workflow line 140). The six smoke commands after it (workflow lines 141–146) and the Windows export (lines 148–149) did not run. The guard step (index 3) and later steps were skipped.

## 2. Workflow step and local comparison

`.github/workflows/godot-playtest.yml` (sha256 `4130de7a74feb0bacf1d0b98b1574854b3f777a092c0206c027149cd6d64bded`, 435 lines, unchanged by 419): job `windows-preview` on `ubuntu-latest`, `GODOT_VERSION=4.7.2`, step `Import, smoke test and export` (lines 113–149) runs 35 commands in order: editor import, 25 test smokes, then

```
"$engine" --headless --fixed-fps 60 --audio-driver Dummy --path godot --script res://tools/qa/qa_complete_campaign.gd
```

and then six more smokes and the Windows release export. There is no explicit step timeout. The probe uses only Godot APIs and `res://` paths (no OS paths, no display or font dependency, no file reads), so no Linux-only difference was found in it. The failure is a state/logic failure in the probe, not a CI-environment difference: the same Godot version (`4.7.2.stable.official.ed1daf0bf`) on Windows with the same flags failed with the same 5 lines.

Note on the brief: the "passes 214/0 in the 414 gate" line belongs to `godot/tests/quest_campaign_smoke.gd` (`quest_campaign.log`: 214 PASS / 0 FAIL). `qa_complete_campaign.gd` is not in `godot/tools/qa/run_suite.sh`, not in `build.ps1`, and has no 414 log (`docs/qa/414-cut-11.74.md` ran `qa.ps1 -Out build/qa/414` without `-Campaign`; no `414/campaign` folder exists). Its only caller is workflow line 140: **this is wrong** — `godot/tools/qa/windows/qa.ps1` also runs it under the optional `-Campaign` switch (lines 213–237). It also extends `qa_playthrough_a.gd`, which no other script uses. That is why it drifted red with no local gate noticing. [422 audit correction]

## 3. Local reproduction, before any change

Command (same flags as CI):

```
.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --fixed-fps 60 --audio-driver Dummy --path godot --script res://tools/qa/qa_complete_campaign.gd
```

Result (`godot/build/qa/419-work/local-headless/run.log`): exit 1, `QA qa_complete_campaign: 13 check(s), 5 failure(s), 5 s`, `QA_TURN_INJECTIONS=9 PITCH_INJECTIONS=2 LOOK_FALLBACKS=0 MOVE_FALLBACKS=0 TURN_CLOSURES=0`, with the same 5 `FAIL:` texts as the CI log. The failure is not CI-only.

## 4. Causes and fixes

All four causes are in the two QA probe scripts. No runtime/game change was made.

### A. Vine hold was one fixed stand and one 5 s hold

`qa_playthrough_a.gd` turned to `opening.tangles[0]` and held `KEY_E` for 300 frames once. A whisk hold fills only the nearest vine within 5.8 m of the camera (`docs/qa/256-route-failures.md`); after the first vine the other two stayed out of reach. CI and local both printed `rescue_ready=false tangles=2`, which cascaded into `Zapping Mossy Puff wakes the first sunbeam`, `Three sunbeams complete the opening` (sunbeams=2) and `Walking into the grove arch travels to Letterleaf Grove`.

Fix: hold `KEY_E` and loop up to 6 rounds: pick the nearest remaining tangle, `_walk_to` it (1.2 m radius, 8 s timeout) while holding, wait 90 frames; release `KEY_E` after the loop. The reach, hold mechanic and `_check(game.opening.rescue_ready, "Holding the Leafwhisk near the vines frees Mossy Puff")` are unchanged. After this fix those four lines pass and the route reaches Groves and the chapters.

### B. Spring rescue waited a fixed 65 frames after the jump

In `_finish_chapter()`, `grove-letter-n` did `await _jump()` then `await _frames(65)`. Debug instrumentation (removed before commit) showed at frame 65 the player was still at y=1.699, vy=-5.40, `floor=false`; the game carried the letter at frame 73 after `_jump()` returned. The letter was not yet carried when the check ran.

Fix: replace `await _frames(65)` with a bounded wait of up to 240 physics frames that stops when `quest.carrying == id`. **Defect found by 422 audit:** the copied line `_check(quest.carrying == id and entry.done, "Rescued and carried " + id)` also moved from 2 tabs to 3 tabs (line 171 → line 196), inside the `else:` branch. It now runs only for `grove-letter-u` and `grove-letter-n`; the old line also ran for `grove-letter-s` (`fixed-headless/run.log:136` has `PASS: Rescued and carried grove-letter-s`; new logs have only u/n, see §9). The claim 'keep the check / check unchanged' is false. The spring trigger and wait are otherwise unchanged.

### C. The probe never stamped its own completion

Piece 401's `qa_base.gd` adds a FAIL (`the probe reached its own end (no script error aborted it)`) when a probe finishes its scenario without calling `_complete()`. `qa_playthrough_a.gd` never calls it, and `qa_complete_campaign.gd` overrides `_finish_chapter()` and ends its own chain in `_hollow()`. That is the CI line `FAIL: the probe reached its own end`.

Fix: call `_complete()` at the end of `_hollow()` in `qa_complete_campaign.gd` (the only script that extends `qa_playthrough_a.gd`).

Intermediate local run with A, B and C fixed (`godot/build/qa/419-work/fixed-headless/debug2.log`): `QA qa_complete_campaign: 109 check(s), 4 failure(s), 51 s`, the only failures being the four `Listen guides the player to the next campaign arch` checks (one per chapter: falls, peaks, words, cove).

### D. The Listen check was stale against the 11.19 opening arc

`godot/world/meadow.gd` `_guide()` starts with `if _opening_arc(): return` (introduced in `8aa45d7` 2026-12-07, narrowed in `16f7f73`; commit `acf6335`, piece 392, changed opening speech protection, not `_guide()` or `_opening_arc()`) [422 audit]. `_opening_arc()` is `island.id in ["meadow", "grove", "words"] and not progress.story.get("star-lantern-lit", false) and progress.story.get("opening-lantern-ask", false)`. By design (`16f7f73`: "only the lit lantern ends it") the opening stays quiet until the Starlight Lantern in Words is lit. `qa_complete_campaign.gd` starts a fresh save, hears Honey's ask, and never picks up the wick or lights the lantern, so it stays inside the opening arc for all four chapters. Read-only debug prints (removed) showed after `_tap(KEY_R)`: `progress.next_island()` correct, no close lesson, `explorer.current_target` null, and `game.navigation` unchanged (falls/peaks `(0, 0, 4.0)`, words/cove `(inf, inf, inf)`). So Listen was deliberately quiet, not broken; the check expected the pre-11.19 guide.

Runtime is not changed. Fix in `qa_complete_campaign.gd`: capture the arch position and `game.navigation` before `await _tap(KEY_R)`. If `game._opening_arc()` is true, check `game.navigation == guide_before and game.navigation != arch_at` ("Listen keeps the opening arc quiet"); otherwise keep the old positive check `game.navigation.is_equal_approx(arch_at)` ("Listen guides the player to the next campaign arch"). Each chapter still has two checks (HUD goal name + Listen behaviour), and this run logs 109 checks. **The claim 'no check deleted' is false**: the §4B edit also removed the `grove-letter-s` `Rescued and carried` check from execution (see §9). No Listen check or gate was loosened.

Coverage note: this probe never lights the Starlight Lantern, so it now exercises the opening-arc quiet rule and does not exercise the positive "Listen guides to the next campaign arch" line (the `else` branch remains for a route that leaves the arc). No other test in the repo mentions that exact check. Positive Listen guidance outside the opening arc is covered only by code inspection here; a follow-up probe on a normal-campaign save that never heard Honey's ask, or a route that lights the lantern, would restore positive coverage. `qa_opening_loop.gd` is the existing probe that covers the opening arc through the wick and lantern.

## 5. Local result after the fix

Command (exact CI flags, 54 s wall, log `godot/build/qa/419-work/fixed-headless/run-final.log`, 775 lines, 57,025 bytes):

```
QA_TURN_INJECTIONS=331 PITCH_INJECTIONS=12 LOOK_FALLBACKS=0 MOVE_FALLBACKS=0 TURN_CLOSURES=0
QA_TURN_INJECTIONS=403 PITCH_INJECTIONS=27 LOOK_FALLBACKS=0 MOVE_FALLBACKS=0 TURN_CLOSURES=1
PASS: Listen keeps the opening arc quiet   (x4, falls / peaks / words / cove)
QA qa_complete_campaign: 109 check(s), 0 failure(s), 51 s
```

Exit code 0. None of `ERROR`, `WARNING`, `SCRIPT ERROR`, `FAIL`, `DEBUG419` appears in the log. `--check-only` parse on both scripts exits 0 with no error lines. The diff is +45/−9 lines in two files; the temporary `DEBUG419` prints and `reached` variable were removed before this run and commit. `[422 audit]` The `Rescued and carried` lines in this log are only `grove-letter-u` (line 143) and `grove-letter-n` (line 152); `PASS: Rescued and carried grove-letter-s` is absent.

## 6. Workflow, YAML and untouched files

Bun 1.4.2 `Bun.YAML.parse` via `godot/build/qa/416-work/check416.ts` (log `godot/build/qa/419-work/yaml-check.log`): `YAML parsed OK`, exit 0. `windows-preview`: export step index 2, guard step index 3 (`shell: pwsh`, `-Exe godot/build/windows/StarlightHollow.exe`), package index 4, cinematic skip index 5, upload-artifact index 6; `guard after export and before package/upload: true`. Workflow sha256 `4130de7a…` unchanged (435 lines). Guard `b387b5ee…`, allowlist `7595d5f0…`, `build.ps1` `29d4c0e7…`, presets `b2e67ac3…` unchanged. Sealed 11.74 EXE `d93a00a3abb1ee9aaa80751fcbf52b782d92853711a8323b0a9c8c128794c05e` and zip `fe7db10cfe21dc74c2f3698b5cf7062af2f7d794c1c4d8d94dd859b14ae3a873` unchanged. `godot/godot` absent. Working tree before commit: only the two GDScript files modified; all logs are in gitignored `godot/build/qa/419-work/`.

## 7. What is not proven (at the time of the local run)

- The workflow had not been re-run on GitHub at local-run time; §8 records the run that the push then triggered.
- The upload step, the artifact and the release job have not run on GitHub yet (the artifact upload is skipped when a later step fails).
- The vine loop, bounded spring wait and opening-arc branch were run on Windows headless with `--fixed-fps 60 --audio-driver Dummy` only; §8 shows the Linux run passed.
- Positive "Listen guides to next arch" behaviour outside the opening arc is not exercised by this probe any more (see §4D).
- No windowed/native run and no child playtest; no new build or seal.

## 8. After push: GitHub run `50380122708` (measured)

Push of `9b4b6bc..7e0bd72` triggered workflow run `50380122708` (event `push`, head `7e0bd72a63c3d1351836be70cc852cdb4c636387`, 2026-12-18 20:17:48–20:25:56 UTC, conclusion `failure`; https://github.com/kidseib/starlight-hollow/actions/runs/50380122708). Logs saved in gitignored `godot/build/qa/419-work/gh-run-50380122708-full.log` (14,679 lines) and `gh-run-50380122708-failed.log` (85 lines).

`windows-preview` step results:

| step | result | evidence |
|---|---|---|
| Import, smoke test and export | success | `QA qa_complete_campaign: 109 check(s), 0 failure(s), 42 s` at 20:24:37Z; 4 × `PASS: Listen keeps the opening arc quiet`; all 35 commands and the Linux export passed |
| Guard the exported pack against stray and QA files | success | `entries=2200 allowlist=2200 unexpected=0 missing=0 forbidden=0`, `PACK OK  entries=2200 allowlisted=2200 unexpected=0 missing=0 forbidden=0` at 20:25:22Z |
| Package credits, licences and SHA256SUMS beside the EXE | success | `godot/build/windows/StarlightHollow.exe` 211,760,888 B, `SHA256SUMS` checks OK |
| Cinematic skip and completion | **failure** | 5 FAILs in `tests/cinematic_smoke.gd`, exit code 1 at 20:25:52Z |
| Run actions/upload-artifact@v4 | skipped | because the cinematic step failed |

`android-preview` and `adventure-alpha-release` were skipped.

So the 419 goal on GitHub is met: the `qa_complete_campaign` failures are gone on Linux CI, the export step passed, and the guard step ran for the first time and passed. The workflow is not green yet because the next step now fails.

### Next failure seen (not fixed by 419): `Cinematic skip and completion`

Exact FAIL lines from the run (step `Cinematic skip and completion`, `xvfb-run -a -s '-screen 0 1280x720x24' Godot ... --path godot --audio-driver Dummy --resolution 1280x720 --script res://tests/cinematic_smoke.gd`; software renderer `Mesa - llvmpipe`, OpenGL 4.6 after Vulkan was unavailable):

```
20:25:45.3282226Z FAIL: The opening has one timeline owner for its three cinematic lines
20:25:51.4859445Z FAIL: Player is active after a skip
20:25:51.4894289Z FAIL: The cinematic delivers both cold-open lines
20:25:51.4895453Z FAIL: Player is active after automatic completion
20:25:51.4895823Z FAIL: Missing cinematic lines fall through to play
20:25:52.1435664Z ##[error]Process completed with exit code 1.
```

Read-only findings (no change made): `godot/world/adventure/content.json` lines 785–803 now has 2 `cinematic` lines with `cinematic_at` `[0.4, 2]` and an empty `cold_open` (`lines: []`, `line_at: []`, `cues: []`). `opening_smoke.gd` (headless, in the same passing CI step) already asserts 2 lines at 0.4 and 2.0 (`PASS: The opening timeline reads cinematic times from content`). `tests/cinematic_smoke.gd` still asserts 3 cinematic lines at 0.35 and 9.2 (line 21–23), 2 cold-open lines (line 50), and checks `game.explorer.active` after fixed `await _frames(2)` waits (lines 34–35, 51–52, 60–61). Under xvfb/llvmpipe the warm-up behind `_begin_play()` took about 6.1 s (`PERF warm turn_pose ms=6151.5`), longer than 2 frames, so the active checks ran before control was handed over. This is a stale test versus the current opening content plus a fixed-frame wait racing the warm-up; no runtime change is indicated. Not run locally (needs a display/xvfb); not fixed here because it is outside the 419 brief. It is the next item.

## 9. 422 audit corrections and open defect (18 December 2026)

Independent audit `docs/qa/422-audit.md` found and corrected these record errors (docs only; no code changed):

1. **Missing code commit:** `f5c0d41` (the brief listed only the two docs commits `7e0bd72`, `b77c800`).
2. **Caller:** `qa.ps1` `-Campaign` also runs `qa_complete_campaign.gd`; workflow line 140 is not the only caller. The 414 gate still left no campaign log.
3. **Lost check (open code defect):** `qa_playthrough_a.gd:196` `_check(quest.carrying == id and entry.done, "Rescued and carried " + id)` is inside `else:` and no longer runs for `grove-letter-s`; old line 171 ran for all three letters (`fixed-headless/run.log:136`). The 109-check run and the CI log show only u/n. A failure of `entry.done` for s alone would not be caught by this check; a full miss still fails the later route. Not fixed here because 422 is audit-only. Next code step: dedent line 196 back to 2 tabs, run the exact CI command (expect 110 checks / 0 FAIL) and update the check count.
4. **`_opening_arc()` wording:** 392 (`acf6335`) changed opening speech protection, not `_guide()`/`_opening_arc()`; only `16f7f73` narrowed the arc after `8aa45d7`.
