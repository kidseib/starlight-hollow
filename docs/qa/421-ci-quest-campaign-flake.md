# 421 — `quest_campaign_smoke.gd`: the Words page pickup flake, the nil `'book'` path, and a fast failure exit

Date: 18 December 2026
Branch: `godot-development`
Start HEAD = origin: `11b36b35ab77142419645acadf49eecf0b52fd98` (`11b36b3`)
Version: `godot-alpha.11.74`
Files changed: `godot/tests/quest_campaign_smoke.gd` only (test-only, commit `8b397716b3fa33adce08f2ba00108a754a77a638`, +77/−12 lines, sha256 `c26725e6e8addd756774e868481bc2b49d721c25af71cec44112d9b741a288a3`)
Not changed: any game/runtime script, `quests.json`/`content.json`, `.github/workflows/godot-playtest.yml`, the guard, Assert-Gate, export presets, the allowlist, `VERSION`, `project.godot`, seals or zips. No new build.

Result on GitHub: **run `50394007721` on `8b39771`, attempt 1 (no rerun), completed `success` at 2026-12-18 21:46:12 UTC.** Every `windows-preview` step passed (including the Import step, the pack guard, the cinematic step and upload-artifact); the release job was skipped by design. The 20-minute hang is gone.

## 1. Start state and the real CI failure text

- HEAD = origin = `11b36b3`, tree clean, `godot/VERSION` = `godot-alpha.11.74`. Latest run on HEAD: `50382898366` (head `ebb5ed1`, completed `success` on attempt 2; attempt 1 was cancelled by the job timeout in `Import, smoke test and export`).
- Exact lines from run `50382898366` attempt 1, step `Import, smoke test and export` (`"$engine" --headless --fixed-fps 60 --path godot --script res://tests/quest_campaign_smoke.gd`, Linux, Godot 4.7.2 `ed1daf0bf`), saved in gitignored `godot/build/qa/420-work/run50382898366-import-step.log` (full log `gh-run-50382898366-full.log`):

```
2026-12-18T20:38:41.0943714Z PASS: An out-of-order page returns safely
2026-12-18T20:38:41.0998657Z PASS: Quest prompt appears near words-page-sun
2026-12-18T20:38:41.1163839Z ERROR: FAIL: A real zap picks up words-page-sun
2026-12-18T20:38:41.1164373Z    at: push_error (core/variant/variant_utility.cpp:1023)
2026-12-18T20:38:41.1165017Z    GDScript backtrace (most recent call first):
2026-12-18T20:38:41.1165474Z        [0] _check (res://tests/quest_campaign_smoke.gd:522)
2026-12-18T20:38:41.1165940Z        [1] _pieces (res://tests/quest_campaign_smoke.gd:257)
2026-12-18T20:38:41.1166380Z        [2] _pickup (res://tests/quest_campaign_smoke.gd:284)
2026-12-18T20:38:41.1166806Z        [3] _zap (res://tests/quest_campaign_smoke.gd:466)
2026-12-18T20:38:41.1167232Z        [4] _frames (res://tests/quest_campaign_smoke.gd:492)
2026-12-18T20:38:41.1399346Z ERROR: FAIL: A real zap places words-page-sun
2026-12-18T20:38:41.1853487Z ERROR: FAIL: A real zap places words-page-dog
2026-12-18T20:38:41.2287358Z ERROR: FAIL: A real zap places words-page-hat
2026-12-18T20:38:41.2290948Z ERROR: FAIL: Both finishes are available
2026-12-18T20:38:41.2499541Z ERROR: FAIL: The audience choice changes the scene
2026-12-18T20:38:41.2711034Z ERROR: FAIL: Replaying the chosen ending grants no duplicate reward
2026-12-18T20:38:41.2714037Z ERROR: FAIL: Actual controls complete words
2026-12-18T20:38:41.2717753Z ERROR: FAIL: Completion saves words
2026-12-18T20:38:41.2721236Z ERROR: FAIL: HUD objective becomes complete in words
2026-12-18T20:38:41.2895747Z ERROR: FAIL: Completing the adventure reveals the Starberry in words
2026-12-18T20:38:41.2898649Z ERROR: FAIL: A finished adventure rebuilds its missing Starberry node in words
2026-12-18T20:38:45.1029198Z ERROR: FAIL: Saved Grove Seed progress counts toward the full ending
2026-12-18T20:38:46.8715892Z ERROR: FAIL: Reload keeps all five quests and the final restoration
2026-12-18T20:38:46.8718685Z ERROR: FAIL: Reload preserves the completed Wishing Lights
2026-12-18T20:38:46.8720702Z ERROR: FAIL: Arch to hollow is awake
2026-12-18T20:38:46.8722994Z PASS: Reload recovers a Grove star omitted by older builds
2026-12-18T20:38:46.8860537Z SCRIPT ERROR: Invalid access to property or key 'book' on a base object of type 'Nil'.
2026-12-18T20:38:46.8861160Z           at: _run (res://tests/quest_campaign_smoke.gd:112)
2026-12-18T20:38:46.8861585Z           GDScript backtrace (most recent call first):
2026-12-18T20:38:46.8861955Z               [0] _run (res://tests/quest_campaign_smoke.gd:112)
2026-12-18T20:38:46.8862264Z               [1] _frames (res://tests/quest_campaign_smoke.gd:492)
2026-12-18T20:38:47.3416413Z ROUTE_RUN reset
2026-12-18T20:54:41.4301203Z ##[error]The operation was canceled.
```

16 FAIL lines; the line numbers are the pre-fix file. After the single `ROUTE_RUN reset` at 20:38:47 the log is silent until the job timeout cancels it at 20:54:41 (the job has `timeout-minutes: 20`).

Note: this step runs `--headless` on Linux; it does not use xvfb (xvfb is used only by the later `Cinematic skip and completion` step). The same failure was reproduced locally on Windows with the same flags (below).

## 2. Cause (probe aim race, not runtime)

What the probe does on Words (`quests.json`, quest `words-story-pages`, ordered story):

- Items in order: `words-page-sun` at `[-9, 0, 24]`, `words-page-dog` at `[9, 0, 23]`, `words-page-hat` at `[-4, 0, 21]`; target `QuestTarget` at `[0, 0, 18]`.
- Every item gets a `ZapTarget` box (`1.5 × 2.0 × 1.5`, at `(0, 0.9, 0)`, layer 2) as a direct child; item nodes also bob in y (`±0.08 m`, 2.1 rad/s) and rotate around y (`0.45 rad/s`) in `island_quest.gd` `tick()` lines 115–117. `FunPickup*` collectibles (`fun_pass.gd`) are also `ZapTarget`s (`1.0` box, or `1.25` for big pickups where `i % 6 == 0`, which includes `FunPickup0`); their nodes bob in y (`±0.11 m`, line 176) and rotate around y (`1.2 rad/s` for index 0, line 177). [422 audit: corrected box size and added the rotations.]
- `_stance(node)` tries 8 spots 4.2 m from the node and returns at the first spot whose aim ray hits **any** `ZapTarget` (`if hit is ZapTarget: return`). `_pickup` then presses E once: `_zap(point)` = `_aim`, `KEY_E` down for 3 frames, up, wait 17 frames. The explorer's E is edge-triggered: `_input` sets `pending_zap = true`; `_physics_process` recomputes the aim ray, picks `current_target`, then zaps it (and clears `pending_zap`).
- In the Words zone, a read-only audit probe measured `FunPickup0` at `(-8.6189, y, 24.1876)`, base y `0.9755`. The angle-0 stance is `(-9, 0.20, 28.20)` and aims at the sun page node `(-9, 0.10, 24)`; the aim ray runs at `x = -9` and `y ≈ 1.11` through both boxes. The orb box (`1.25` cube) rotates with its node at `1.2 rad/s`; its front face along that ray is at `z ≈ 24.69–24.81`. The sun page box (`1.5 × 2.0 × 1.5`) rotates at `0.45 rad/s`; its front face along the same ray is at `z ≈ 24.75–25.06` (flat face to corner). The y-bobs do not move either box off the ray: both vertical spans contain `y ≈ 1.11` at every bob phase. What changes is which **rotating** front face is nearer: the page wins when its corner faces the stance, the orb wins when the page's flat face faces the stance and the orb's turned face is in front. Measured hit points confirm this: passing runs hit the page's own `ZapTarget` at `z = 25.05` and `24.91`; failing runs hit `FunPickup0` at `z = 24.82–24.89`. [422 audit: this replaces the earlier 'bob ±0.11 crosses the ray in its 2.33 s cycle' explanation, which was wrong.]
- When the rotation phases at the moment of the press put the orb's front face ahead of the page's, `_stance` returns angle 0 because the first `ZapTarget` on the ray is `FunPickup0`, and the single E press zaps `FunPickup0` (it is collected; the orb disappears). From the next frame the ray cleanly hits `words-page-sun`, but `pending_zap` was already consumed and E is not held-repeat, so the page is never picked up. `carrying` is empty, so the first check fails; the cascade follows (`places` fails, dog and hat are picked up but rejected in order, the Words quest never completes, stars/save/reload checks fail, the arch to Hollow is locked, `game.island` stays Meadow on reload, `game.island.wishing_lights` is `null`, and line 112 `game.island.wishing_lights.book.visible` raises SCRIPT ERROR). The error aborts the `_run` coroutine before `quit()` is reached; the SceneTree stays alive with nothing to end it, so the job hangs to its 20-minute timeout.
- Why it is intermittent: whether the orb or the page is in front when the press lands depends on the two Y-rotation phases at arrival; those are set by the wall-clock pace of the preceding lines/voice and CPU load (the arrival guide wait is a fixed physics frame count, but the speech queue is real-time). The old probe's single press and "any ZapTarget" stance check turn that phase race into a flake. [422 audit: rotation phases, not the y-bob period.]

Measured evidence with a lightweight instrumented copy (in-memory ring buffer, printed only on failure; `godot/build/qa/421-work/dbg2_smoke.gd`, 8 parallel headless runs with CI flags): **4/8 runs failed** (run2–run5), each 100 PASS / 1 FAIL with exit 1 and the same interception dump. This instrumented copy stops at the missed sun pickup (`quit(1)` at `dbg2_smoke.gd:342`); it does not reach the later cascade. The full cascade (16 FAIL, the `book` SCRIPT ERROR, no exit) was measured separately in the 6-process `par/` batch below. 4/8 passed 214/0. Sample dumps (run4, run5):

```
DBG421REC 1580 stance words-page-sun angle=0 hit=ZT:FunPickup0[@StaticBody3D@9784:<...>] at=(-9.00,1.10,24.82) epos=(-9.00,0.20,28.20)          (run4)
DBG421REC 1580 zap-pre ... cur=ZT:FunPickup0[...] ray=ZT:FunPickup0[...] ap=(-9.00,1.10,24.83)
DBG421REC 1580 zap-key ... pending=true pressed=true cur=ZT:FunPickup0[...]
DBG421REC 1581 zap-f1 ... pending=false pressed=true cur=ZT:FunPickup0[...]
DBG421REC 1583 zap-f3 ... cur=ZT:words-page-sun[...] ray=ZT:words-page-sun[...] ap=(-9.00,1.10,24.75)
DBG421REC 1600 pickup-post words-page-sun carry= placed=[] ...

DBG421REC 1584 stance words-page-sun angle=0 hit=ZT:FunPickup0[...] at=(-9.00,1.13,24.88) epos=(-9.00,0.20,28.20)          (run5)
DBG421REC 1587 zap-pre ... cur=ZT:FunPickup0[...] ray=ZT:FunPickup0[...] ap=(-9.00,1.13,24.90)
DBG421REC 1587 zap-key ... pending=true pressed=true cur=ZT:FunPickup0[...]
DBG421REC 1588 zap-f1 ... pending=false pressed=true cur=ZT:FunPickup0[...]
DBG421REC 1590 zap-f3 ... cur=ZT:words-page-sun[...] ap=(-9.00,1.12,24.75)
DBG421REC 1607 pickup-post words-page-sun carry= placed=[] ...
```

In passing runs the press takes the page. A separate read-only probe of the old code measured the stance ray hitting the page's own `ZapTarget` (`is_page=true`, `is_orb=false`, `fun0_taken=false`, hit at `z = 25.05` / `24.91`), then the press carrying `words-page-sun`. The runtime did the right thing (zapped the first `ZapTarget` on the ray); no runtime or content change is indicated or made.

## 3. Change (`godot/tests/quest_campaign_smoke.gd` only, +77/−12)

1. **`_stance(node)`** now accepts a stance only when the ray hits a `ZapTarget` whose parent is that `node` (`hit is ZapTarget and hit.get_parent() == node`), so it keeps looking for a clear line to the intended page/target rather than a nearer orb.
2. **`_pickup` / `_place` → `_zap(point, owner, done)`**: for an owned target the probe waits (bounded: 150 physics frames) for a frame whose aim ray really lands on that node's own `ZapTarget`, then presses E (3 frames down, 17 frames up as before). If the real effect has not landed (`carrying == item.id` for a pickup, `carrying.is_empty()` for a placement), it retries the press, up to 3 attempts. All other `_zap(point)` call sites keep the old single-press path. The checks and their texts are unchanged; if the page cannot be picked up by real aim and E, the check still fails.
3. **Reload Hollow nil path**: before the celebration book checks, wait bounded (15 s wall) for `game.island.id == "hollow"` and `is_instance_valid(game.island.wishing_lights)`; the check is nil-safe (`is_instance_valid(return_finale) and return_finale.book.visible and ...`, same text); `_world_action(return_finale.page_post)` is skipped when the node is absent, and the following replayable-book check then fails normally instead of raising a SCRIPT ERROR. This also covers a real display, where the arch travel is still behind the travel veil after 18 physics frames.
4. **Fail-fast on SCRIPT ERROR**: an inner `ScriptErrorLogger extends Logger` registered with `OS.add_logger` counts engine `SCRIPT ERROR`s (same pattern as `godot/tools/qa/qa_base.gd`); a `_watch()` coroutine prints `Quest campaign smoke: aborted on engine SCRIPT ERROR (<file>:<line> <code>)` and calls `quit(1)` on the next frame. `_check` failures (`push_error`) are not counted, so the normal FAIL list and `Quest campaign smoke: N failure(s)` summary still run and exit 1 on error count.
5. **`_wait_active(max_ms = 30000)`** after each `_boot()` waits on `physics_frame` for `explorer.active`. Headless returns at once; with a real display it waits out the hidden-view warm-up before `_begin_play()` activates the explorer (this removes the real-display-only `Solved the meadow shape sign with controls` failure and the knock-on `Arrival speaks the adventure objective in words` miss in this probe; no deadline in the existing 8 s guide wait was changed).

No check was removed or relaxed: `--check-only` parse exits 0; a passing run prints the same 214 PASS lines and `Quest campaign smoke: 0 failure(s)`.

## 4. Local reproduction and result (Windows, Godot 4.7.2 `ed1daf0bf`)

All logs are in gitignored `godot/build/qa/421-work/`.

### Headless with the exact CI flags (`--headless --fixed-fps 60 --path godot --script res://tests/quest_campaign_smoke.gd`)

| Run | Result |
|---|---|
| Before, single | exit 0, 34 s, 214 PASS / 0 FAIL (baseline) |
| Before, 6 processes in parallel | 3/6 failed with the identical Words cascade, the `book` SCRIPT ERROR and no exit (killed by `timeout 300`); 3/6 exit 0, 214/0 |
| Before, instrumented ring-buffer copy, 8 in parallel | 4/8 failed with the `FunPickup0` interception (each 100 PASS / 1 FAIL, early `quit(1)`); 4/8 exit 0, 214/0 |
| After final code, single, run2 | exit 0, 31 s, 214 PASS / 0 FAIL |
| After final code, 8 in parallel (`final_par/run1..8.log`) | **8/8 exit 0, 214 PASS / 0 FAIL** each |
| After first fix, 8 in parallel (`after_par/`) | 8/8 exit 0, 214 PASS / 0 FAIL |

The failing runs did not fail at the same point on every run; that is the nature of the rotation-phase race. The 6- and 8-way parallel runs simply load the CPU and change the wall-clock pace of the speech queue relative to the fixed physics frames; the failure text and backtrace match CI attempt 1.

### Real display (no `--headless`; `--fixed-fps 60 --path godot`, Windows D3D12 Forward+, AMD Radeon Graphics)

| Run | Result |
|---|---|
| Before (copy of `HEAD:godot/tests/quest_campaign_smoke.gd` run as `res://build/qa/421-work/before_display_smoke.gd`) | exit 124 at the 200 s `timeout`, 180 PASS, FAILs `Solved the meadow shape sign with controls` and `Arrival speaks the adventure objective in words`, then `SCRIPT ERROR: Invalid access to property or key 'book' on a base object of type 'Nil'.` at old line 112 and the process kept running (Words page pickups/placements passed in this run by rotation phase) |
| After first fix only (aim fix + nil guard + logger) | exit 1, 94 s, 210 PASS / 4 FAIL (`Solved the meadow shape sign with controls`, `Arrival speaks the adventure objective in words`, `Repeat visits restore the celebration book and music`, `The celebration book stays replayable after reload`), no hang — the nil dereference had been turned into clean FAILs |
| After final code (adds `_wait_active` and the bounded Hollow-reload wait) | **exit 0, 89 s, 214 PASS / 0 FAIL**, no SCRIPT ERROR |

### Fail-fast guard scratch check

`godot/build/qa/421-work/logger_test.gd` is a small SceneTree copy of the same logger + `_watch` pattern whose deferred coroutine dereferences a null after one frame. Headless run: exit **1 in 1 s**; engine printed `SCRIPT ERROR: Invalid access to property or key 'book' on a base object of type 'Nil'.` at `logger_test.gd:42`, then `logger_test: aborted on engine SCRIPT ERROR (res://build/qa/421-work/logger_test.gd:42 Invalid access ...) after 10 ms`. Without the watcher the SceneTree would have stayed alive like the CI run.

## 5. Workflow YAML and untouched files

- YAML parse and step-order check (`bun run godot/build/qa/416-work/check416.ts`): exit 0; export command, guard (`pwsh`, `-Exe godot/build/windows/StarlightHollow.exe`), android export line and release `needs` all unchanged; log `godot/build/qa/421-work/yaml-check.log`.
- `.github/workflows/godot-playtest.yml` unchanged: sha256 `4130de7a74feb0bacf1d0b98b1574854b3f777a092c0206c027149cd6d64bded`, 435 lines; step 4 `Import, smoke test and export` still runs `"$engine" --headless --fixed-fps 60 --path godot --script res://tests/quest_campaign_smoke.gd`.
- Only tracked file changed by the code commit: `godot/tests/quest_campaign_smoke.gd` (docs then add `docs/qa/421-…`, `HANDOFF.md`, `MISSION_STATE.md`). `godot/VERSION` `b9ff73b9…`, `godot/project.godot` `ce9baa9a…`, guard, allowlist, `build.ps1`, presets, 11.74 seals/zips untouched; `godot/godot` absent. Scratch probes/logs live only in gitignored `godot/build/qa/421-work/`.

## 6. GitHub result after push: run `50394007721` on `8b39771`

- Event `push`, head `8b397716b3fa33adce08f2ba00108a754a77a638`, created 21:40:14 UTC, completed **success** 21:46:12 UTC, **attempt 1** (no rerun).
- `windows-preview` steps: `Import, smoke test and export` success 21:41:14–21:45:32; `Guard the exported pack against stray and QA files` success 21:45:32–21:45:37; `Package credits, licences and SHA256SUMS beside the EXE` success 21:45:37; `Cinematic skip and completion` success 21:45:37–21:46:04; `Run actions/upload-artifact@v4` success 21:46:04–21:46:09. `android-preview` and `adventure-alpha-release` skipped by design (ordinary push, no `[release]`).
- Key lines from the full log (`godot/build/qa/421-work/gh-run-50394007721-full.log`, 14,744 lines):
  - `2026-12-18T21:44:23.9447089Z PASS: Normal arch travel reaches words`
  - `2026-12-18T21:44:28.6998918Z PASS: A real zap picks up words-page-sun`
  - `2026-12-18T21:44:28.7194275Z PASS: A real zap places words-page-sun`
  - `2026-12-18T21:44:28.7368845Z PASS: A real zap picks up words-page-dog`, `…7559254Z PASS: A real zap places words-page-dog`, `…7728733Z PASS: A real zap picks up words-page-hat`, `…7941223Z PASS: A real zap places words-page-hat`
  - `2026-12-18T21:44:38.8871814Z Quest campaign smoke: 0 failure(s)`
  - `2026-12-18T21:45:05.3926238Z QA qa_complete_campaign: 109 check(s), 0 failure(s), 25 s`
  - `2026-12-18T21:45:36.9734805Z PACK OK  entries=2200 allowlisted=2200 unexpected=0 missing=0 forbidden=0`
  - Cinematic step: 19 `PASS:` lines, 0 `FAIL` lines, including `PASS: The opening has one timeline owner for its two cinematic lines`, `PASS: Player is active after a skip`, `PASS: Player is active after automatic completion`.
  - Artifact `Starlight-Hollow-Godot-Windows-x64`, id `17270310831`, 136,686,678 B, not expired.
- No `SCRIPT ERROR`, `ERROR: FAIL` or `##[error]` in the run log; no hang, no cancel, no next red step.

## 7. What is not proven

- The interception mechanism (probe `_stance` accepted any ZapTarget; one E press took the orb) is proven from the instrumented runs and the reproduction on Windows with the same flags, not from a Linux debugger on the CI runner itself; CI shows the same failure text, line numbers and hang. The exact competition between the rotating orb and page boxes is from source plus measured hit points/positions, not from a Linux debugger.
- Local stress runs are small samples (6 plain, 8 instrumented before; 8 + 8 after), not a statistical flake rate. The 8 parallel after runs are one batch each on this 12-core machine.
- The fail-fast exit on SCRIPT ERROR was proven with a small copy of the same logger/watch code, not by forcing the full campaign probe to hit a script error after the fix.
- The probe now waits up to 150 frames for a clear ray per attempt and up to 15 s for the Hollow reload on the failure path; a genuinely blocked or missing target still fails the same checks after those bounds.
- Real-display local runs are D3D12 on this Windows machine, not Linux xvfb; the workflow's Import step is headless anyway.
- Artifact not downloaded or booted in this piece; release job not dispatched and release path not run since 419.

## 8. Next item before the January freeze

Run the release path (a `[release]` push or a manual dispatch of `adventure-alpha-release`) to prove the package → release upload from a green `windows-preview` on this tree, and boot-check the downloaded 11.74 artifact; the Import-step hang that blocked that run is now fixed and proven on attempt 1. Then continue the mission roadmap.

## 9. 422 audit corrections (18 December 2026)

Independent audit `docs/qa/422-audit.md` checked the logs and source and corrected these record errors (docs only; no code changed):

1. **Failure count and outcome in §2 and §4:** the `dbg2` instrumented 8-parallel batch had **4/8 failures** (run2, run3, run4, run5), each 100 PASS / 1 FAIL and exit 1 with the same `FunPickup0` interception dump; 4/8 passed 214/0. The instrumented copy stops early (`quit(1)` at the missed sun pickup) and did not run the later cascade/SCRIPT ERROR/hang; that cascade is from the plain 6-parallel `par/` batch (3/6 failed, 16 FAIL, SCRIPT ERROR, no exit).
2. **Cause detail in §2:** `FunPickup0` is at `(-8.6189, y, 24.1876)` with base y `0.9755` and a `1.25` box, not at about `(-9, 24.88)` with a `1.0` box. The failure is a race between two rotating Y-facing boxes (the page box at `0.45 rad/s`, the orb box at `1.2 rad/s`), not the `±0.11 m` y-bob crossing the ray in a 2.33 s cycle; the y-bobs never move either box off the ray. Passing runs measured the ray on the page's own `ZapTarget`.
3. The code fix, 214 checks and GitHub run result stand as recorded; the interception (probe stance accepted any `ZapTarget` + one E press took the orb) is proven.
