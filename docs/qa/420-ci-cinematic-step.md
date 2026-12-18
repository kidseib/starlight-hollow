# 420 — `Cinematic skip and completion`: fix the stale `cinematic_smoke` and green the workflow past it

Date: 18 December 2026
Branch: `godot-development`
Start HEAD = origin: `b77c80097f326beba4cd1194f0c045844e66045f`
Version: `godot-alpha.11.74`
Files changed: `godot/tests/cinematic_smoke.gd` only (test-only, commit `ebb5ed1`, sha256 `f44a92512105110253e364c2394a70130ed829edcd175efca23464b501d8ac9b`, +25/−4 lines)
Not changed: `content.json`, any game/runtime script, `.github/workflows/godot-playtest.yml`, guard, Assert-Gate, export presets, allowlist, `VERSION`, `project.godot`, seals or zips. No new build.

Result on GitHub: the workflow is **green** on `ebb5ed1` (run `50382898366`, attempt 2, completed `success` at 2026-12-18 21:02:17 UTC). All `windows-preview` steps passed, including `Cinematic skip and completion`, and the artifact `Starlight-Hollow-Godot-Windows-x64` was uploaded. The release job was skipped by design (ordinary push, no `[release]`).

## 1. Start state and the real CI failure

- HEAD = origin = `b77c80097f326beba4cd1194f0c045844e66045f`, tree clean, `godot/VERSION` = `godot-alpha.11.74`. There is no workflow run on `b77c800` (`gh run list --commit b77c800` returned 0 runs; 419's docs-only commit does not trigger the workflow).
- Latest run before this piece: `50380122708` (push, head `7e0bd72`, created 2026-12-18 20:17:48 UTC, completed 20:25:56 UTC, `failure`). Its `windows-preview` steps: `Import, smoke test and export` success; guard success; package success; `Cinematic skip and completion` failure; upload skipped. Logs from 419 are in gitignored `godot/build/qa/419-work/`.

Exact lines from run `50380122708`, step `Cinematic skip and completion` (`xvfb-run -a -s '-screen 0 1280x720x24' Godot_v4.7.2-stable_linux.x86_64 --path godot --audio-driver Dummy --resolution 1280x720 --script res://tests/cinematic_smoke.gd`; Vulkan unavailable, fell back to OpenGL 4.6 on Mesa llvmpipe):

```
2026-12-18T20:25:45.3282226Z FAIL: The opening has one timeline owner for its three cinematic lines
2026-12-18T20:25:51.4859445Z FAIL: Player is active after a skip
2026-12-18T20:25:51.4894289Z FAIL: The cinematic delivers both cold-open lines
2026-12-18T20:25:51.4895453Z FAIL: Player is active after automatic completion
2026-12-18T20:25:51.4895823Z FAIL: Missing cinematic lines fall through to play
2026-12-18T20:25:52.1435664Z ##[error]Process completed with exit code 1.
```

Context lines from the same step: `START_WINDOW before=1280x720 ask=(1280, 720) got=1280x720 ok=true`; `PASS: Cinematic starts on the first enter`; `PASS: Player waits while the cinematic plays`; `VEIL282 on stage=handover`; `START294 on stage=handover`; `PASS: Cinematic skip reaches its finished state`; `PASS: The cinematic starts the cold-open beat`; `PASS: Cinematic completes on its own timer`; `PERF warm turn_pose yaw=-0.61 ms=6151.5`. Counts: 11 PASS / 5 FAIL, exit 1.

Reproduce locally with the old test (real display, same engine and flags as CI: `--path godot --audio-driver Dummy --resolution 1280x720 --script res://tests/cinematic_smoke.gd`; Windows D3D12 Forward+, AMD Radeon Graphics, window 1920x1044): exit 1, 17 s, **11 PASS / 5 FAIL**, the same five FAIL texts. Run log: gitignored `godot/build/qa/420-work/before/cinematic-before.log` (66 lines). The timing differed (`PERF warm turn_pose ... ms=250.7` locally versus 6151.5 in CI) but both failed, because the two control checks are based on fixed frame counts, not warm time.

## 2. What the opening really does now (by design, not a bug)

Current `godot/world/adventure/content.json` opening section (lines 785–803):

- `cinematic`: 2 lines — `story-open-one` ("You came. Good. We did not think anyone would come.") and `story-open-two` ("The lanterns are going out. One by one.").
- `cinematic_at`: `[0.4, 2]`.
- `cold_open`: `at: 3.8`, `duration: 0.6`, `line_at: []`, `lines: []`, `cues: []`.

`OpeningTimeline.setup()` builds `cinematic_lines` from `content.cinematic`/`cinematic_at`: 2 rows at `at` 0.4 and 2.0; `cold_open_start = 3.8`; `finish_at = cold_open.end_at() + 0.4 = 3.8 + 0.6 + 0.4 = 4.8`. `ColdOpen.start()` sets `fired = true`, and with no content sets `done = true` and emits `finished`; `ColdOpen.has_content()` is false. `IntroCinematic._process` starts the beat at `cold_open_start`, calls `finish()` when `cold_open_done`, and finishes on the clock after `finish_at`.

This shape came from commit `e78b430` (2026-12-11 08:58 PST, "Put the first pass of the story in the game"): it replaced the old 3-line cinematic (`opening-cinematic-one/two/three` at 0.35/4.8/9.2 s) and the old 2-line snore cold open (`opening-cold-open-ahem/sunbeams` with snore/leaf cues) with the two Moss story lines and a no-line cold-open timing marker. `docs/iterations/175-story.md` records: "two Moss lines over black, wind and one star" and "The old cold open put Honey in the opening and joked about a snoring tree; that contradicted the spine and is gone". `godot/tests/opening_smoke.gd` already asserts `game.cold_open.start_at > 0.0 and not game.cold_open.has_content()` ("The pre-control beat is a timing marker with no lines of its own") and 2 cinematic lines at 0.4/2.0 s; that test passed in the Linux CI run `50380122708` and again in `50382898366` attempt 2. (The later `cinematic_at` change from 0.6/4 to 0.4/2 and cold_open 6.2/0.8 to 3.8/0.6 is in `content.json` history; the current values above are what the engine reads.)

So the content is intentional. The test was stale and raced the handover warm-up; nothing in runtime or content needed a change.

## 3. Change (`godot/tests/cinematic_smoke.gd` only)

1. **Cinematic content**: expect 2 lines instead of 3; check times `0.4` and `2.0` (instead of `0.35` and `9.2`); add a check that the two lines are `story-open-one` and `story-open-two`. The old timing check was conditional on size == 3 and did not run in CI; the new one is conditional on size == 2 and does run.
2. **Cold-open shape**: replace `cine.cold_open.line_ids.size() == 2` ("The cinematic delivers both cold-open lines") with `not cine.cold_open.has_content()` ("The cold-open beat is a timing marker with no lines of its own"), the same rule `opening_smoke.gd` checks. The "starts the cold-open beat" check (`cold_open.fired`) is kept.
3. **Line delivery**: add a check that the cinematic actually speaks both authored lines in order (`cine.lines_spoken == ["story-open-one", "story-open-two"]`), by stepping `cine._process(0.1)` at elapsed 0.4 s and 2.0 s before the cold-open start (the beat is now a marker that finishes the cinematic as soon as it starts, so the old post-completion point was too late for this).
4. **Control waits**: add `_wait_active(max_ms: int = 30000)`, which waits on `physics_frame` until `game.explorer.active` is true with a 30 s wall-clock cap (the cap fails the check rather than hanging). Use it after the skip, after automatic completion, and after the missing-lines fall-through, instead of assuming two physics frames are enough while `_begin_play()` warms hidden views behind the veil.

Check count: 16 checks ran before (11 PASS / 5 FAIL; the conditional timing check was skipped because size was 3 not 2); 19 checks run after (19 PASS / 0 FAIL). No check was removed without a replacement of equal or stronger scope.

## 4. Local result after the change

`--check-only` parse: exit 0, no error lines.

Two runs with a real display, same flags as CI (`Godot_v4.7.2-stable_win64_console.exe --path godot --audio-driver Dummy --resolution 1280x720 --script res://tests/cinematic_smoke.gd`; Windows D3D12 Forward+, AMD Radeon Graphics):

| run | exit | time | PASS | FAIL | log |
|---|---|---|---|---|---|
| after, run 1 | 0 | 12 s | 19 | 0 | `godot/build/qa/420-work/after/cinematic-after.log` (86 lines) |
| after, run 2 | 0 | 13 s | 19 | 0 | `godot/build/qa/420-work/after2/cinematic-after2.log` |

No `ERROR`, `WARNING`, `SCRIPT ERROR` or `FAIL` line in either after log. `PERF control total=1187 veil=1163 started=9434` (run 1), `PERF control total=1229 veil=1210 started=10344` (run 2). All 19 PASS lines:

```
PASS: Opening cinematic exists with a display
PASS: The opening has one timeline owner for its two cinematic lines
PASS: Cinematic line times come from content, not a second hardcoded table
PASS: Cinematic lines are the two opening story lines
PASS: The cold-open beat is a timing marker with no lines of its own
PASS: The finish is derived from the cold-open end
PASS: The cold-open start has one owner
PASS: Cinematic starts on the first enter
PASS: Player waits while the cinematic plays
PASS: Cinematic skip reaches its finished state
PASS: Player is active after a skip
PASS: Cinematic can start again for the completion check
PASS: Cinematic captions stay visible while the explorer is inactive
PASS: The cinematic delivers both opening lines
PASS: The cinematic starts the cold-open beat
PASS: Cinematic completes on its own timer
PASS: Cinematic caption override ends with the beat
PASS: Player is active after automatic completion
PASS: Missing cinematic lines fall through to play
```

## 5. Workflow YAML and untouched files

Bun 1.4.2 `Bun.YAML.parse` (`godot/build/qa/416-work/check416.ts`, log `godot/build/qa/420-work/yaml-check.log`): `YAML parsed OK`, exit 0. `windows-preview` step indices unchanged: export 2, guard 3 (`shell: pwsh`, `-Exe godot/build/windows/StarlightHollow.exe`), package 4, cinematic 5, upload 6; `guard after export and before package/upload: true`. Workflow sha256 `4130de7a74feb0bacf1d0b98b1574854b3f777a092c0206c027149cd6d64bded`, 435 lines, unchanged. Guard `b387b5ee…`, allowlist `7595d5f0…`, `build.ps1` `29d4c0e7…`, presets `b2e67ac3…` unchanged. Sealed 11.74 EXE `d93a00a3…` and zip `fe7db10c…` unchanged. `godot/godot` absent. Working tree before this docs commit: clean; logs in gitignored `godot/build/qa/420-work/`.

## 6. GitHub result after push: run `50382898366` on `ebb5ed1`

Push `b77c800..ebb5ed1` created run `50382898366` (event `push`, head `ebb5ed1ea42332c691bd5623c3c65bdc765466fa`, created 2026-12-18 20:34:00 UTC; https://github.com/kidseib/starlight-hollow/actions/runs/50382898366).

### Attempt 1: cancelled (pre-existing `quest_campaign_smoke` flake, not this change)

At 20:38:41–46 UTC, inside `Import, smoke test and export`, `tests/quest_campaign_smoke.gd` failed on its known Words page pickup timing sensitivity (documented as an open pre-existing issue in `docs/qa/406-story-gaps.md`, `docs/qa/407-audit.md`, `docs/qa/408-parked-clip-guard.md`). The step had run 25+ commands; this test had passed in run `50380122708` and passed again on attempt 2. Exact lines (log `godot/build/qa/420-work/run50382898366-import-step.log`, full log `gh-run-50382898366-full.log`, 10,288 lines):

```
2026-12-18T20:38:41.1163839Z ERROR: FAIL: A real zap picks up words-page-sun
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
2026-12-18T20:38:46.8860537Z SCRIPT ERROR: Invalid access to property or key 'book' on a base object of type 'Nil'.
2026-12-18T20:38:46.8861160Z           at: _run (res://tests/quest_campaign_smoke.gd:112)
2026-12-18T20:38:47.3416413Z ROUTE_RUN reset
2026-12-18T20:54:41.4301203Z ##[error]The operation was canceled.
```

The test then stopped producing output and the job hit its `timeout-minutes: 20`; `windows-preview` was `cancelled` at 20:54:45 UTC. `Cinematic skip and completion` was not reached. 16 `ERROR: FAIL` lines in total.

### Attempt 2: success (all `windows-preview` steps)

Rerun with `gh run rerun 50382898366` (attempt 2, same head `ebb5ed1`; logs `godot/build/qa/420-work/gh-run-50382898366-a2-full.log`, 14,729 lines; cinematic step extract `a2-cinematic-step.log`):

| step | result | UTC | evidence |
|---|---|---|---|
| Import, smoke test and export | success | 20:56:42–21:01:32 | `PASS: A real zap picks up words-page-sun` at 21:00:18; `QA qa_complete_campaign: 109 check(s), 0 failure(s), 32 s` at 21:01:03; all 35 commands and Linux Windows export passed |
| Guard the exported pack against stray and QA files | success | 21:01:32–21:01:37 | `entries=2200 allowlist=2200 unexpected=0 missing=0 forbidden=0`, `PACK OK  entries=2200 allowlisted=2200 unexpected=0 missing=0 forbidden=0` at 21:01:37 |
| Package credits, licences and SHA256SUMS beside the EXE | success | 21:01:37–21:01:38 | `SHA256SUMS` checks OK |
| Cinematic skip and completion | success | 21:01:38–21:02:07 | Godot 4.7.2 `ed1daf0bf`, OpenGL 4.6 Mesa llvmpipe; **19 PASS / 0 FAIL**, no FAIL/ERROR line for the test; `PERF warm turn_pose yaw=-0.61 ms=3898.7` at 21:01:54Z; `PERF warmup total=15495` at 21:02:06Z; `PERF control total=15502 veil=15495 started=8139`, so `Player is active after a skip` passed after about 11.8 s of bounded waiting |
| Run actions/upload-artifact@v4 | success | 21:02:07–21:02:14 | 12 files uploaded; artifact `Starlight-Hollow-Godot-Windows-x64`, id `17266097894`, size `136685494` bytes, created 21:02:14Z, not expired |
| Post job / Complete job | success | 21:02:14 | job `Complete job` success |

Run `50382898366` attempt 2: `status=completed`, `conclusion=success`, updated 21:02:17 UTC. The exact PASS lines match the 19 local PASS lines in §4 (timestamps 21:01:50–21:02:06 UTC). `android-preview` and `adventure-alpha-release` were `skipped`: this was an ordinary push (no `[release]` in the commit message, no `workflow_dispatch` with `publish=true`), so skipping the release job is the expected behaviour, not a failure. The cinematic step logged the two Vulkan-unavailable errors and the OpenGL 3 fallback warning at startup (same as run `50380122708`), then 19 PASS.

## 7. What is not proven

- The workflow success is from **attempt 2** after attempt 1 was cancelled by the pre-existing `quest_campaign_smoke` flake. The workflow is green on `ebb5ed1`, but the Import step is still flaky on Linux: the next run could hit the same `quest_campaign_smoke` Words page pickup failure and 20-minute cancel before reaching the guard or cinematic steps.
- The release path (`adventure-alpha-release`: artifact download, zip, screenshots, `gh release create`, re-download verification) has not run since 419's fixes. It needs a release commit (`[release]`) or a manual `workflow_dispatch` with `publish=true`; no release was made here.
- The artifact was checked by GitHub metadata only; it was not downloaded or booted by this piece.
- Local runs used Windows D3D12 on the AMD integrated GPU at 1920x1044 (the `--resolution 1280x720` ask reported `got=1920x1044`), not xvfb/llvmpipe. The Linux xvfb pass is recorded from attempt 2 above.
- `_wait_active` has a 30 s wall-clock cap; attempt 2's warm-up took 15.5 s under llvmpipe. A slower runner that exceeds 30 s would fail the check (not hang), and the cap would need review.
- No runtime, content, workflow, preset, guard, allowlist, version, seal or zip change; no new build; no windowed manual play or child playtest.

## 8. Next item before the January freeze

Fix the flaky `quest_campaign_smoke.gd` Words page pickup and its nil `wishing_lights`/`book` script-error path (and make the test exit instead of hanging on that error), so `Import, smoke test and export` does not intermittently fail and cancel the job on Linux CI. Then run the release path on a green run.
