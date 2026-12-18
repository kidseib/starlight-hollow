# 419 — Why the GitHub workflow was red, and the fix to `qa_complete_campaign`

Date: 18 December 2026
Branch: `godot-development`
Start HEAD = origin: `9b4b6bc60c4df0ac757b18efcbceb1e440054424`
Version: `godot-alpha.11.74`
Files changed: `godot/tools/qa/qa_playthrough_a.gd`, `godot/tools/qa/qa_complete_campaign.gd` (test probes only)
Not changed: any game/runtime script, `VERSION`, `project.godot`, `.github/workflows/godot-playtest.yml`, `check_pack.ps1`, `pack_allowlist.txt`, export presets, `build.ps1`, seals or zips. No new build.

Workflow status: **not re-run on GitHub.** Local reproduction of the exact CI command now exits 0. The next step is a manual `workflow_dispatch` with `publish=false`, `android=false` (push to `godot-development` also triggers the workflow because the change is under `godot/**`).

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

Note on the brief: the "passes 214/0 in the 414 gate" line belongs to `godot/tests/quest_campaign_smoke.gd` (`quest_campaign.log`: 214 PASS / 0 FAIL). `qa_complete_campaign.gd` is not in `godot/tools/qa/run_suite.sh`, not in `build.ps1`, and has no 414 log; its only caller is workflow line 140. It also extends `qa_playthrough_a.gd`, which no other script uses. That is why it drifted red with no local gate noticing.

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

Fix: replace `await _frames(65)` with a bounded wait of up to 240 physics frames that stops when `quest.carrying == id`; keep `_check(quest.carrying == id and entry.done, "Rescued and carried " + id)`. The spring trigger and check are unchanged.

### C. The probe never stamped its own completion

Piece 401's `qa_base.gd` adds a FAIL (`the probe reached its own end (no script error aborted it)`) when a probe finishes its scenario without calling `_complete()`. `qa_playthrough_a.gd` never calls it, and `qa_complete_campaign.gd` overrides `_finish_chapter()` and ends its own chain in `_hollow()`. That is the CI line `FAIL: the probe reached its own end`.

Fix: call `_complete()` at the end of `_hollow()` in `qa_complete_campaign.gd` (the only script that extends `qa_playthrough_a.gd`).

Intermediate local run with A, B and C fixed (`godot/build/qa/419-work/fixed-headless/debug2.log`): `QA qa_complete_campaign: 109 check(s), 4 failure(s), 51 s`, the only failures being the four `Listen guides the player to the next campaign arch` checks (one per chapter: falls, peaks, words, cove).

### D. The Listen check was stale against the 11.19 opening arc

`godot/world/meadow.gd` `_guide()` starts with `if _opening_arc(): return` (introduced in `8aa45d7` 2026-12-07, narrowed in `16f7f73` and `392`). `_opening_arc()` is `island.id in ["meadow", "grove", "words"] and not progress.story.get("star-lantern-lit", false) and progress.story.get("opening-lantern-ask", false)`. By design (`16f7f73`: "only the lit lantern ends it") the opening stays quiet until the Starlight Lantern in Words is lit. `qa_complete_campaign.gd` starts a fresh save, hears Honey's ask, and never picks up the wick or lights the lantern, so it stays inside the opening arc for all four chapters. Read-only debug prints (removed) showed after `_tap(KEY_R)`: `progress.next_island()` correct, no close lesson, `explorer.current_target` null, and `game.navigation` unchanged (falls/peaks `(0, 0, 4.0)`, words/cove `(inf, inf, inf)`). So Listen was deliberately quiet, not broken; the check expected the pre-11.19 guide.

Runtime is not changed. Fix in `qa_complete_campaign.gd`: capture the arch position and `game.navigation` before `await _tap(KEY_R)`. If `game._opening_arc()` is true, check `game.navigation == guide_before and game.navigation != arch_at` ("Listen keeps the opening arc quiet"); otherwise keep the old positive check `game.navigation.is_equal_approx(arch_at)` ("Listen guides the player to the next campaign arch"). Each chapter still has two checks (HUD goal name + Listen behaviour), 109 checks in total, no check deleted and no gate loosened.

Coverage note: this probe never lights the Starlight Lantern, so it now exercises the opening-arc quiet rule and does not exercise the positive "Listen guides to the next campaign arch" line (the `else` branch remains for a route that leaves the arc). No other test in the repo mentions that exact check. Positive Listen guidance outside the opening arc is covered only by code inspection here; a follow-up probe on a normal-campaign save that never heard Honey's ask, or a route that lights the lantern, would restore positive coverage. `qa_opening_loop.gd` is the existing probe that covers the opening arc through the wick and lantern.

## 5. Local result after the fix

Command (exact CI flags, 54 s wall, log `godot/build/qa/419-work/fixed-headless/run-final.log`, 775 lines, 57,025 bytes):

```
QA_TURN_INJECTIONS=331 PITCH_INJECTIONS=12 LOOK_FALLBACKS=0 MOVE_FALLBACKS=0 TURN_CLOSURES=0
QA_TURN_INJECTIONS=403 PITCH_INJECTIONS=27 LOOK_FALLBACKS=0 MOVE_FALLBACKS=0 TURN_CLOSURES=1
PASS: Listen keeps the opening arc quiet   (x4, falls / peaks / words / cove)
QA qa_complete_campaign: 109 check(s), 0 failure(s), 51 s
```

Exit code 0. None of `ERROR`, `WARNING`, `SCRIPT ERROR`, `FAIL`, `DEBUG419` appears in the log. `--check-only` parse on both scripts exits 0 with no error lines. The diff is +45/−9 lines in two files; the temporary `DEBUG419` prints and `reached` variable were removed before this run and commit.

## 6. Workflow, YAML and untouched files

Bun 1.4.2 `Bun.YAML.parse` via `godot/build/qa/416-work/check416.ts` (log `godot/build/qa/419-work/yaml-check.log`): `YAML parsed OK`, exit 0. `windows-preview`: export step index 2, guard step index 3 (`shell: pwsh`, `-Exe godot/build/windows/StarlightHollow.exe`), package index 4, cinematic skip index 5, upload-artifact index 6; `guard after export and before package/upload: true`. Workflow sha256 `4130de7a…` unchanged (435 lines). Guard `b387b5ee…`, allowlist `7595d5f0…`, `build.ps1` `29d4c0e7…`, presets `b2e67ac3…` unchanged. Sealed 11.74 EXE `d93a00a3abb1ee9aaa80751fcbf52b782d92853711a8323b0a9c8c128794c05e` and zip `fe7db10cfe21dc74c2f3698b5cf7062af2f7d794c1c4d8d94dd859b14ae3a873` unchanged. `godot/godot` absent. Working tree before commit: only the two GDScript files modified; all logs are in gitignored `godot/build/qa/419-work/`.

## 7. What is not proven

- The workflow has not been re-run on GitHub. No GitHub Actions run was triggered by this piece.
- The guard step (`check_pack.ps1`), package, cinematic skip, upload and release job have still never run on GitHub.
- The six smoke commands after `qa_complete_campaign` in the same step and the Linux CI Windows export have not been reached on GitHub since the last green run (`47688934742`, 2026-12-06 19:02:33Z). They are expected to pass but are unverified by this piece. A Linux-only failure later in the step would still keep the workflow red.
- The vine loop, bounded spring wait and opening-arc branch were run on Windows headless with `--fixed-fps 60 --audio-driver Dummy` only. Linux headless timing could still differ for the walking loops (the fixed frame waits were replaced by state-based loops, which reduces this risk).
- Positive "Listen guides to next arch" behaviour outside the opening arc is not exercised by this probe any more (see §4D).
- No windowed/native run and no child playtest; no new build or seal.
