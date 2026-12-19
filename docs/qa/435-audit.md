# 440 — Independent audit of piece 435 (animation fixes)

Date: 19 December 2026.
Branch: `godot-development`.
**Verdict: PASS WITH CORRECTIONS.** All six defects were real in the old code and all six fixes are verified in the code and by re-run probes. No fix claim is false. The corrections are docs-only wording and numbers in `docs/qa/435-animations.md` (appended §10). No game code, probe, threshold, version, export file or guard was changed by this audit.

Start HEAD = origin `5ca03ac44d4ff293e025365658ee86740c21a042`, tree clean, version `godot-alpha.11.75` (not bumped). Audit commits only docs: this record, the §10 note in `docs/qa/435-animations.md`, `HANDOFF.md`, `MISSION_STATE.md`.

My logs are in gitignored `godot/build/qa/440/` (full suite) and `godot/build/qa/440-work/` (focused probes, standalone smoke, console logs). I deleted nothing from `godot/build/qa/435-work/`.

## 1. Scope

`git diff --stat b36337d 5ca03ac`: 11 paths, 623+/24−, 3 commits:

| Commit | Files |
| --- | --- |
| `47d8792` code | 8 files, +521/−23: `godot/player/explorer.gd` +85/−18; new `godot/tools/qa/qa_435_animations.gd` +415 + `.uid` +1; `qa_hold_grip.gd` +1; `qa_hold_stills.gd` +3/−3; `qa_hold_wrist.gd` +5/−1; `qa_wind_lift.gd` +10/−1; `run_suite.sh` +1 (`animations` at line 95, before `guard_fixture`). |
| `3a496fd` code | `godot/tools/qa/qa_hold_stills.gd` +1 (`_complete()` only). |
| `5ca03ac` docs | `docs/qa/435-animations.md` +96, `HANDOFF.md` +2, `MISSION_STATE.md` +2/−2. |

`git diff --name-only b36337d 5ca03ac` has only those 11 paths. No workflow, guard, allowlist, preset, `build.ps1`, `check_pack.ps1`, `qa.ps1`, `VERSION` or `project.godot` change; 0 tracked exe/zip/pck; `git diff --check b36337d 5ca03ac` exit 0. `godot/tools/qa/run_suite.sh` does not list `qa_hold_wrist`, `qa_hold_grip` or `qa_hold_stills` (branch-only, as the record says).

## 2. Claim check (proven / claimed / false)

The old code is read from the `b36337d..5ca03ac` diff. Measurements below are from the record's archived logs (`probe-before.log`, `probe-after.log`, `audit-before.log`, `dump-anim.log`, `clearance.log`) and from my own rerun on the current tree (`godot/build/qa/440-work/focused/qa_435_animations.log`).

| # | Claim (435) | Old code (`b36337d`) | New code (`5ca03ac`) | My rerun | Status |
| --- | --- | --- | --- | --- | --- |
| 1 | Third person played the frozen `*_hold` clips; now plain clips | `_clip_for_body()` returned `base + "_hold"`; `dump-anim.log`: all 9 hold clips right-arm constancy 0.00°; `probe-before.log`: `playing=run_hold`, arm 0.0°, jump/glide reach 0.323 m | `_clip_for_body()` returns `clip` (`explorer.gd:1557-1564`); no other code requests `*_hold` (only the loop-flag list in `_ready`, `build_player.py`, and the branch-only `qa_hold_wrist`) | `clip=run playing=run arm_swing=74.9°`; jump reach 0.535 m; glide reach 0.613 m; grip 0.0400 m both tools every clip | Proven |
| 2 | Held glide touchdown skipped the landing; now soft landing | `GLIDE_FALL := -1.35` (`explorer.gd:258`); old condition `fall_speed < -2.0`; before: clip `run`, `land_timer=0.00`, events 0, rumble 2→2 | `glide_touchdown := gliding and was_grounded and not was_floor` read before `gliding` is cleared; condition `(fall_speed < -2.0 or glide_touchdown)` (`explorer.gd:851-863`); soft set: dip −0.05, `land_timer 0.37`, squash 0.7, dust 0.6, one `landed.emit()` (`:865`), rumble when `jumped_since_land` | `glide_land clip=land land_timer=0.35 gliding=false events=1`; rumble check passes; plain jump land guard passes | Proven |
| 3 | Crouch/land squash flattened held tools; now rigid | tools under `hand.R` inherited body scale `(1.1, 0.62, 1.1)`; before skew 1.382 both tools | `held_seat` saved in `_seat_one()`; `_keep_tools_rigid()` at end of `_drive_body()` (`explorer.gd:1580`) sets each held prop's global transform from `hand.R` with `socket.basis.orthonormalized()`, so the parent's non-uniform scale cancels; crouch scale unchanged | `body_scale=(1.1, 0.62, 1.1)`; `blaster_scale=(0.620, 0.620, 0.620)`; skew 1.000 both tools; palm gap 0.0400 m | Proven |
| 4 | Third-person shots left the wrist; now the tool muzzle | old `_muzzle_point()` returned the `hand.R` bone origin; gaps 0.492/0.311 m | `_muzzle_point()` returns `held_blaster.global_transform * (0, 0.005, −0.71)` or `held_whisk.global_transform * (0, 0, −0.55)`; hand-bone fallback and first-person `muzzle.global_position` kept (`explorer.gd:1573-1587`) | blaster gap 0.000 m, whisk gap 0.000 m; first-person camera muzzle gap 0.0000 m | Proven |
| 5 | First-person view models did not answer the move; sail showed in first person | old block: blaster only sway/breath/step bob; whisk set once; `sail.visible = on`; before FP run whisk 0.0000 m, jump 0.0040/0.0000 m, glide 0.0008/0.0000 m, `sail=true` | `view_lag` and `view_sail` eased each frame; `tool_lift`/`tool_tilt` added to blaster and whisk; whisk gets sway/breath/step bob (`explorer.gd:957-974`); `sail.visible = on and third_person` (`:427`) | FP idle 0.0016/0.0016 m; run 0.0118/0.0094 m; jump 0.0477/0.0433 m; glide 0.0334/0.0294 m; `sail=false` | Proven |
| 6 | Grab clip cut 0.10 s early; now whole | old gate `grab_t >= span + 0.08` (0.18 s for a plain grab); grab clip 0.267 s (`dump-anim.log`); before probe last sample 0.167 s | `GRAB_MIN_HANG := 0.28`; gate `grab_t >= maxf(span + 0.08, GRAB_MIN_HANG)` (`explorer.gd:683`) | `grab hang=0.267 s clip=0.267 s state=2`; for the full source text: see §4 note 3 | Proven |

Probe sources for the first-person muzzle points: `muzzle.position = Vector3(0, 0.005, -0.71)` (`explorer.gd:338`) and `whisk_particles.position = Vector3(0, 0, -0.55)` (`explorer.gd:318`). The code uses the same model-space points.

Checked and true: the landing sound comes from `meadow.gd:253-254` (`explorer.landed` → `sound.effect("land")`); `GRAB_MIN_HANG := 0.28` at `explorer.gd:247`; the record's unchanged files (workflow, `VERSION`, `project.godot`, `qa.ps1`, `check_pack.ps1`, `build.ps1`, allowlist, presets) are not in the diff; `run_suite.sh` adds `animations` at line 95.

## 3. New probe `qa_435_animations.gd`

- Guarded: extends `qa_base`, no override of `_initialize`/`_run`/`_check`; `_complete()` is the last statement of `_scenario()`, after `_grab_proof()` (§5 ends at line 69). The probe's last check is inside `_grab_proof()`; no code follows `_complete()`.
- 41 checks: `grep -c "^PASS"` on the after log = 41; my rerun prints `QA qa_435_animations: 41 check(s), 0 failure(s), 26 s`, exit 0.
- Before log (`probe-before.log`): `41 check(s), 18 failure(s), 25 s`, exit 1; 23 PASS + 18 FAIL = 41. Failing lines match the record's list (run arm 0.0°, jump reach 0.323 m min 0.50, glide reach 0.323 m, glide land clip `run` / timer 0.00 / events 0 / rumble 2→2, crouch skew 1.382 both tools, muzzle 0.492/0.311 m, FP idle/run/jump/glide, sail visible, grab hang 0.167 s min 0.25).
- The before run used jump-reach minimum 0.50; the committed minimum is 0.45. The after value (0.534 m in the 435 log, 0.535 m in my rerun) passes both, and the glide reach (0.612/0.613 m) still fails the old 0.323 m by a wide margin, so the minimum change hides nothing.
- **Not re-run on old code.** The audit rules forbid editing game code, so I did not restore `b36337d` `explorer.gd` to run the new probe. The before numbers are supported by the archived `probe-before.log` and `audit-before.log`, and every one of the 18 failures follows from the old code in the diff (§2).
- Probe limits (not false claims): the muzzle check compares `_muzzle_point()` with the same hard-coded offsets as the code (it proves the point is on the held tool, not the visible mesh edge; the offsets match the first-person muzzle node and intake particle point by code reading); `_glide_landing_proof` and `_jump_landing_guard` connect `landed` with `CONNECT_ONE_SHOT`, so `events == 1` proves at least one signal, not exactly one; exactly one emission is shown by the single `landed.emit()` at `explorer.gd:865`.

## 4. Older probes changed by 435 (no check loosened)

| Probe | Change | Judgment |
| --- | --- | --- |
| `qa_hold_stills.gd` (+3/−3 in `47d8792`, +1 `_complete()` in `3a496fd`) | expected clips `run_hold`/`jump_hold`/`glide_hold` → `run`/`jump_up`/`glide`; added `_complete()` at the end | Follows the new rule; same strictness (`current_clip` and `current_playing` both checked); `_complete()` at the true end. Rerun windowed 7/0, exit 0 |
| `qa_hold_wrist.gd` (+5/−1) | live-run check `live <= LIMIT` ("wrist holds still") → `live >= LIMIT` ("wrist runs with the arm"); added `_complete()` | The old check tested the rule that 435 replaced; inverted check is still 15° and still passes with the same limit. The nine `*_hold` clips are still measured (0.0°) and remain in the glb. Rerun 15/0, live run 60.7° (435 log 59.9°) |
| `qa_hold_grip.gd` (+1) | added `_complete()` only | No check changed. Rerun 22/0 |
| `qa_wind_lift.gd` (+10/−1) | wind-sound check read `effects.stream == clips["wind"]` after the whole ride; now `sound.last_effect == "wind"` on the entry frame in `_ride()` | Same strength: `effect("wind")` (`adventure_sound.gd:356-363`, called from `meadow.gd:241` on `explorer.wind_caught`) sets both `last_effect = "wind"` and the wind stream and plays it; `clips.has("wind")` is still checked. The ride now lands on the perch, so the land sound replaces the stream after the wind; reading at the catch is the right frame. Rerun 25/0, `PASS: the wind sound played when the column caught the glide` |

All four `_complete()` calls sit at the end of `_scenario()`.

## 5. What this audit re-ran (19 December 2026, logs in `godot/build/qa/440-work/`)

Exact Godot 4.7.2 console binary; headless probes with `--headless --path godot --audio-driver Dummy --script res://tools/qa/<probe>.gd`; windowed probes with `STARLIGHT_QA_GRABBER=0 --path godot --audio-driver Dummy --resolution 1280x720 --script ... -- <out>`.

| Run | Result |
| --- | --- |
| `qa_435_animations` | exit 0, 41/0, 26 s; values match the record (run arm 74.9°, jump reach 0.535 m, glide reach 0.613 m, grip 0.0400 m, glide land `land`/0.35 s/1 event, skew 1.000, blaster gap 0.0400 m, muzzle 0.000/0.000 m, FP idle 0.0016/0.0016, run 0.0118/0.0094, jump 0.0477/0.0433, glide 0.0334/0.0294, `sail=false`, grab 0.267 s) |
| `qa_third_person` | exit 0, 53/0, 24 s |
| `qa_ledge_beat` | exit 0, 16/0, 14 s |
| `qa_237_glide` | exit 0, 53/0, 21 s |
| `qa_wind_lift` | exit 0, 25/0, 13 s |
| `qa_hold_grip` | exit 0, 22/0, 6 s |
| `qa_hold_wrist` | exit 0, 15/0, 13 s (live run 60.7°) |
| `qa_hold_stills` (windowed) | exit 0, 7/0, 15 s; 10 stills written to `godot/build/qa/440-work/hold-stills/` |
| `qa_340_crouch` (windowed) | exit 0, 94/0, 37 s |
| `tests/slice_smoke.gd` (headless, standalone) | exit 0, `Slice smoke: 0 failure(s)` |
| Full clean-tree suite `qa.ps1 -Out build/qa/440` | **SUITE PASSED**: `suite run 2026-12-19 05:44:41 UTC`, `commit=5ca03ac44d4ff293e025365658ee86740c21a042`, `tree=clean`, `entries=82`, `pass-lines=3595`, `fail-lines=0`, `exit=0`; 82 logs; only `guard_fixture.log` has FAIL (expected loud crash, exit 1, 2 failures); console 82 ok; first log `slice.log` 21:19:52 PST, last `quest_campaign.log` 21:44:41 PST (24.8 min) |

The full suite ran on `5ca03ac`, whose `godot/player/explorer.gd`, probe and `run_suite.sh` are identical to `47d8792` + `3a496fd` (the only commit after `47d8792` touching `godot/` is the one-line `qa_hold_stills.gd` `_complete()`, which is not in the suite). Counts match the 435 suite: 82 entries / 3,595 PASS / 0 FAIL.

## 6. Claimed focused results from 435's own logs (read, not re-run)

`godot/build/qa/435-work/focused/` and root logs: `movement_smoke` 0 failures, `movement_feel_smoke` 0 failures, `game_feel_smoke` 0 failures, `qa_258_jump` `JUMP258 done`, `qa_hold_wrist` 15/0 live run 59.9°, `qa_third_person` 53/0, `qa_ledge_beat` 16/0, `qa_237_glide` 53/0, `qa_wind_lift` 25/0, `qa_hold_grip` 22/0, `qa_hold_stills` 7/0 14 s, `qa_340_crouch` 94/0 36 s, `animations.log` in `build/qa/435` 41 PASS / 0 FAIL 25 s; `suite-summary.txt` matches §8 of the 435 record; 82 logs; logs' times 20:43:56–21:07:18 PST (23.4 min). All consistent.

## 7. Stills

Exist in gitignored `godot/build/qa/435-work/`: `stills-before/` 25 PNG, `stills2-before/` 37, `review-before/` 27, `review-after/` 27, `stills3-after/` 23, `hold-stills-after/` 10, plus 900 px copies in `preview-*` folders. The full-size PNGs are 787–923 KB and could not be attached, so I viewed the `preview-*` copies.

Viewed (435's after stills): `stills3-after/3p-run-blaster`, `3p-glide-blaster`, `3p-crouch-blaster`, `1p-glide-whisk`; `review-after/side-glide-land`, `side-crouch`, `side-run-whisk`, `1p-jump-03`. What they show:

- `side-run-whisk`: close side third person in Meadow; the child's right arm is forward with the Leafwhisk held out horizontally, not frozen at the side.
- `side-crouch`: the child crouched (shorter body) with the Starbolt upright in the right hand and its own proportions (no squash).
- `side-glide-land`: side third person at touchdown, dust puffs at the feet, the tool held out to the side, sail not shown after the landing.
- `side-glide-whisk`/`3p-glide-blaster` (chase camera): the child is small in frame; the sail is visible in third person; the tool is in the right hand.
- `1p-jump-03` and `1p-glide-whisk`: first person shows the Starbolt / Leafwhisk raised in view and no paper sail.
- `3p-crouch-blaster` and `3p-run-blaster` (chase camera): the child is small (about 55 px tall at 900 px wide), tool readable in the right hand.

**Observation (not a defect):** the chase camera sits 4.0 m behind, 1.8 m up and 0.85 m to the side (4.47 m from the head), so the child reads small in ordinary third-person play. The close side/back stills are the usable evidence for arm and tool pose. The record already flags this; it is not part of 435.

I did not view the before stills or the full-resolution originals.

## 8. Corrections appended to `docs/qa/435-animations.md` (§10) and observations

Corrections (wording/numbers only; no fix or conclusion changes):

1. §1 table lists `qa_hold_stills.gd` (+4/−3) under the `47d8792` table: `47d8792` is +3/−3; the missing `_complete()` (+1) is in `3a496fd`; total +4/−3.
2. The live-run wrist value in the archived log is **59.9°**, not 60.0° (my rerun 60.7°); rounding only.
3. The grab "hang 0.167 s → 0.267 s" values are the probe's last sample while the hang state was still 1. The hang timers are 0.18 s before (`span + 0.08`) and 0.28 s after (`GRAB_MIN_HANG`), so the clip (0.267 s) now plays whole with 0.013 s to spare. §3 item 6 already gives the 0.28 s timer.
4. §3 item 4 says the offsets are "the same model-space muzzle points as the first-person muzzle nodes": the Starbolt has a `Muzzle` node at (0, 0.005, −0.71); the Leafwhisk's first-person point is the intake particle position (0, 0, −0.55), not a node.
5. "one `landed` signal" is proved by the probe as "at least one" (CONNECT_ONE_SHOT) and by code reading (one `landed.emit()` at `explorer.gd:865`).

Observations / open follow-ups (not defects of the 435 claims, not changed by this audit):

- **Reduced motion:** the new first-person `view_lag` / `view_sail` lift (up to 0.081 m) and tilt (up to 0.14 rad) on the view models are not gated by `reduced_motion`, while `breathe`, `step_bob`, `recoil` and `land_squash` are. Worth a small follow-up to soften or stop the tool dive/lift when reduced motion is on.
- The comment above `_clip_for_body()` still describes the old hold-twin swap; the body comment explains the 435 change. Doc-only.
- `qa_hold_wrist` still loops the nine unused `*_hold` clips and asserts their 0.0° hold; harmless because the clips remain in `player.glb`.

## 9. Not proven / not done

- The new probe was not run against the old code (`b36337d` `explorer.gd`); §3 gives the supporting evidence instead.
- No human playtest, no motion-feel or visual review in real play, no audio listening (headless Dummy audio only), no controller, touch or ROG Ally, no export / seal / zip / desktop build, no GitHub workflow run by this audit.
- Did not re-verify `player.glb` loop closure (≤ 0.056°) or key counts (idle 91 keys) directly; only the 18 clips, 22 bones, clip lengths and 0.00° right-arm constancy in `dump-anim.log`.
- Did not view the before stills; after stills were viewed at 900 px.
