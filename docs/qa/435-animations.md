# 435 — Animation audit: the held arm, the tools, the glide landing and the view models

Date: 19 December 2026.
Branch: `godot-development`.
Start HEAD = origin: `b36337d` (`b36337d` = piece 434 docs commit), tree clean, version `godot-alpha.11.75`.
Code commit: `47d87925deecdc9cf3f23c0afd736235d52c19b4` (`47d8792`), pushed; a one-line follow-up code commit `3a496fd` adds the missing `_complete()` to the branch-only `qa_hold_stills.gd` after the suite ran; this record and the HANDOFF/MISSION_STATE update are a docs-only commit after them.

No version bump, no export, no seal or zip change, no desktop copy, no workflow dispatch, no `[release]`, no publish. The 11.74/11.75 files are untouched. No guard script, allowlist or preset edit. No threshold of an existing check was loosened.

## 1. Sources and scope

Read before editing: `HANDOFF.md`, `MISSION_STATE.md`, `docs/qa/150-*`/`155-*`/`159-*`/`160-*`/`86-*` (controller, hold-pose and tool-proportion design notes), `godot/player/explorer.gd`, `godot/player/paper_sail.gd`, `godot/player/explorer.tscn`, `godot/tools/build_player.py`, and the probes `qa_player_anim.gd`, `qa_hold_grip.gd`, `qa_hold_wrist.gd`, `qa_hold_stills.gd`, `qa_held_tool.gd`, `qa_third_person.gd`, `qa_237_glide.gd`, `qa_tool_proportions.gd`, `qa_base.gd`.

Assets checked: `godot/player/player.glb` (not rebuilt, not edited). Its 18 clips (9 plain + 9 `*_hold` twins), 22 bones, hold twins differ only in the right-arm tracks, right-arm variation 0.00° in all 9 hold clips, all loops close ≤ 0.056°, all one-shots start and end neutral. Clip lengths: idle 3.0 s, run 0.4 s, jump_up 0.5 s, fall 0.6 s, land 0.367 s, glide 0.8 s, grab 0.267 s, pull_up 0.433 s, interact 0.467 s. The glb has full key counts (idle 91 keys).

The only held tools in the game are the Starbolt (`held_blaster`) and the Leafwhisk (`held_whisk`), both seated in `hand.R`, plus the paper sail in the free left hand (`hand.L`) during a glide ("the other tools"). The return lantern is a standing prop, not held. `meadow.gd` "carried lantern" beat-gate is a hands-owned beat, not a hand prop.

Changed in code commit `47d8792` (8 files, +521/−23):

| File | Change |
| --- | --- |
| `godot/player/explorer.gd` (+85/−18) | See §3. |
| `godot/tools/qa/qa_435_animations.gd` (+415) + `.gd.uid` (+1) | New `qa_base`-guarded probe, `_complete()`, 41 checks. |
| `godot/tools/qa/qa_hold_stills.gd` (+4/−3) | Branch-only probe (not in the suite) encoded the old frozen-arm rule: expects `run`/`jump_up`/`glide` now instead of `run_hold`/`jump_hold`/`glide_hold`. Added the missing `_complete()` (in `3a496fd`; pre-existing failure of the completion guard). |
| `godot/tools/qa/qa_hold_wrist.gd` (+5/−1) | Branch-only probe (not in the suite): the live-run check asserted the wrist holds still ≤ 15°; it now asserts the wrist runs with the arm (≥ 15°, measured 60.0°). Added the missing `_complete()` (pre-existing failure of the completion guard). |
| `godot/tools/qa/qa_hold_grip.gd` (+1) | Branch-only probe (not in the suite): added the missing `_complete()` (pre-existing failure of the completion guard; its 22 grip checks already passed). |
| `godot/tools/qa/qa_wind_lift.gd` (+10/−1) | The wind-sound check read `sound.effects.stream == clips["wind"]` after the whole ride; that only held while the perch touchdown played no sound. A glide landing now plays its land sound after the wind, so the wind is read at the catch (`last_effect == "wind"` on the entry frame). Same strength: the wind sound must play when the column catches the glide. |
| `godot/tools/qa/run_suite.sh` (+1) | Adds `animations` at line 95, before `guard_fixture`. Suite is now 82 entries. |

Unchanged hashes: `.github/workflows/godot-playtest.yml`, `godot/VERSION`, `godot/project.godot`, `godot/tools/qa/windows/qa.ps1`, `godot/tools/qa/windows/check_pack.ps1`, `godot/tools/qa/windows/build.ps1`, the allowlist and the export presets.

## 2. What was wrong (measured before, evidence in `godot/build/qa/435-work/`)

The live audit (`audit-before.log`, headless) and the before run of the new probe (`probe-before.log`) found:

| # | Defect | Before (measured) |
| --- | --- | --- |
| 1 | **Third person played the frozen-right-arm `*_hold` clips.** `_clip_for_body()` returned `base + "_hold"`, and all 9 hold twins hold the right arm dead still (0.00° variation). The tool already sat 0.04 m from `hand.R` (0° off the forearm), so freezing the arm bought nothing and read as a broken run/jump/glide in the tool hand. | run arm swing **0.0°**; jump hand reach **0.323 m** from the chest; glide hand reach **0.323 m**; `current_playing` = `idle_hold/run_hold/jump_hold/fall_hold/glide_hold/land_hold/...`. Grip already **0.040 m** in every clip. |
| 2 | **A held glide landing skipped the landing.** The glide sinks at `GLIDE_FALL = -1.35 m/s`, under the `fall_speed < -2.0` landing threshold, so touching down with the sail open played no land clip, no dip, no squash, no dust and no landing sound. | landed holding jump: clip `run`, `land_timer` **0.00 s**, `landed` events **0**, rumble count unchanged. |
| 3 | **Crouch/land body squash flattened the held tools.** The tools were parented under `hand.R` on a body scaled `(1.1, 0.62, 1.1)` in a full crouch; the prop inherited the non-uniform squash. | crouch blaster world scale `(0.682, 0.494, 0.608)`, skew **1.382** (whisk 1.382) vs designed 0.62/0.52. |
| 4 | **Third-person shots left from the wrist, not the muzzle.** `_muzzle_point()` returned the `hand.R` bone origin. | blaster muzzle gap **0.492 m**, whisk **0.311 m**. |
| 5 | **First-person view models did not answer the move, and the sail showed in first person.** Only the Starbolt had sway/breath/step bob; neither tool reacted to a jump, fall or glide; the paper sail (visible only if `sail.visible = on`) was drawn in first-person glide although its hand is hidden. | FP idle blaster 0.0010 m / whisk 0.0000 m; FP run whisk **0.0000 m**; FP jump blaster **0.0040 m** / whisk **0.0000 m**; FP glide blaster **0.0008 m** / whisk **0.0000 m**, `sail=true`. |
| 6 | **The grab clip was cut 0.10 s early.** The hang moved on to `pull_up` at `span + 0.08` = 0.18 s for a plain grab, but the grab clip is 0.267 s. | hang **0.167 s** of a 0.267 s clip. |

Checked and found sound (no change): foot contact of the run/idle loops; the interact clip plays whole (0.467 s); landing from a plain jump plays `land` whole with one `landed` event; the crouch blend is 0.12 s and walk speed 0.70x as shipped (`qa_340_crouch` 94/0 after); third-person mesh clearance of the plain clips is better than the hold clips (plain run blaster 0.235 m from the body vs hold 0.136 m, `clearance.log`) so unlocking the arm does not push tools into the child; `player.glb` key counts and loop closures.

## 3. Fixes (all in `godot/player/explorer.gd`)

1. **`_clip_for_body()` returns `clip`.** Third person now plays the animated plain clips (idle, run, jump_up, fall, glide, land, grab, pull_up, interact); the right arm swings with the run, reaches up on the jump and spreads on the glide. The tool is seated in `hand.R`, so it stays in the palm (0.040 m in every clip) and the arm pose matches the tool. The `*_hold` twins stay in `player.glb`, unused; nothing in the glb was rebuilt.
2. **Glide touchdown is a landing.** `glide_touchdown := gliding and was_grounded and not was_floor` is read before `gliding` is cleared, and the landing block is now `if was_grounded and not was_floor and (fall_speed < -2.0 or glide_touchdown):`. A held glide touchdown gets the soft set (dip −0.05, land clip 0.37 s, squash 0.7, dust 0.6, one `landed` signal and one rumble after a jump; sound comes from the existing `landed` handler).
3. **Held tools stay rigid under body squash.** `_seat_one()` stores the seat transform per tool (`held_seat`); `_keep_tools_rigid()` at the end of `_drive_body()` rewrites each held prop from the `hand.R` bone pose with the body scale removed (`rigid = socket.basis.orthonormalized()`), so the tool keeps its own size and still rides the animated hand. The crouch body squash itself is unchanged (0.62 y, 1.10 x/z).
4. **Third-person muzzle at the tool.** `_muzzle_point()` now returns `held_blaster.global_transform * (0, 0.005, −0.71)` for the Starbolt and `held_whisk.global_transform * (0, 0, −0.55)` for the Leafwhisk (the same model-space muzzle points as the first-person muzzle nodes); the hand-bone fallback and the first-person `muzzle.global_position` path are kept.
5. **First-person view models answer the move.** New `view_lag` (eased `clampf(-velocity.y, -7.4, 7.4) * 0.011`, dip on the rise, lift on the fall) and `view_sail` (eased 0/1 for a glide, small rise + tilt); added to the Starbolt position/rotation and to the Leafwhisk, which now also gets the same look sway, breath and step bob as the Starbolt (`whisk_home`, `whisk_rest_yaw` named). The sail is `visible = on and third_person`.
6. **Grab hang lasts the grab clip.** New `GRAB_MIN_HANG := 0.28`; state 1 waits for `grab_t >= maxf(span + 0.08, GRAB_MIN_HANG)`. A plain grab now hangs 0.28 s (clip 0.267 s); the reach grab keeps its 0.32 s.

## 4. Design trade-offs noted, not changed

- The non-uniform crouch body squash (0.62 y, 1.10 x/z) is the intentional squash-and-stretch look and is checked by `qa_340_crouch`; only the tools are now kept out of it.
- The first-person Leafwhisk view model is scale 1.0 while the held Leafwhisk is 0.52 (deliberate proportions for the bottom-right view, iteration 86); unchanged.
- There is no first-person arm mesh; the first-person tools are camera-space view models. The held third-person tools live in `hand.R`. This is the existing design.
- The `jump_up` clip's first 0.1 s is a small crouch phase and plays just after takeoff in the game (existing clip, not rebuilt).
- The paper sail in third person follows `hand.L` with a 2–5 cm lag from the bone attachment (existing).
- A 10% foot slide in full crouch comes from the 1.10 wide body scale (existing, `qa_340_crouch` passes).
- The old `qa_hold_grip.gd` clip list still contains a bogus clip name `"jump"` (no such clip; early-returns with `qa_hold_pose` left true) — pre-existing, its measured plain-clip gaps are still 0.040 m; left as is (branch-only probe).

## 5. New probe `qa_435_animations.gd` (41 checks, guarded, `_complete()`)

Run: `godot --headless --audio-driver Dummy --path godot --script res://tools/qa/qa_435_animations.gd`.

- **Before** (`probe-before.log`, start code `b36337d` + new probe): exit 1, **41 checks / 18 failures / 25 s**. Failing values: run arm 0.0°, jump reach 0.323 m, glide reach 0.323 m, glide-land clip `run` / timer 0.00 / events 0 / no rumble, crouch skew 1.382 both tools, muzzle gaps 0.492/0.311 m, FP whisk run 0.0000 m, FP jump 0.0040/0.0000 m, FP glide 0.0008/0.0000 m, sail visible in FP, grab hang 0.167 s. (The before run used jump-reach minimum 0.50; the committed minimum is 0.45, and the after value 0.534 passes both.)
- **After** (`probe-after.log`, code `47d8792`): exit 0, **41 / 0 / 26 s**. Values: run arm **74.9°** (min 25), jump reach **0.534 m** (min 0.45), glide reach **0.612 m** (min 0.45), grip worst **0.040 m** every clip both tools (max 0.08), glide-land clip `land` / timer **0.35 s** (min 0.30) / one `landed` / rumble 2→3, plain-jump land unchanged, crouch body squash 0.62 kept and tool skew **1.000** (max 1.03) both tools with 0.040 m palm gap, muzzle gaps **0.000 m** both tools (max 0.03), FP idle **0.0016 m** both tools (max 0.008), FP run blaster **0.0119 m** / whisk **0.0095 m** (min 0.002), FP jump **0.0478 / 0.0433 m**, FP glide **0.0333 / 0.0294 m** (min 0.020) with `sail=false`, FP camera muzzle 0.000 m, grab hang **0.267 s** of 0.267 s (min 0.25), pull-up finishes on top (3.79 vs 3.19).

## 6. Related probes and smokes after the fix (`godot/build/qa/435-work/focused/`)

Headless: `movement_smoke` exit 0, `movement_feel_smoke` exit 0, `game_feel_smoke` exit 0, `qa_258_jump` exit 0 (`JUMP258 done`), `qa_third_person` 53/0, `qa_ledge_beat` 16/0, `qa_237_glide` 53/0, `qa_wind_lift` 25/0, `qa_hold_grip` 22/0, `qa_hold_wrist` 15/0 (live run 60.0°). Windowed (`STARLIGHT_QA_GRABBER=0`): `qa_340_crouch` 94/0, 36 s; `qa_hold_stills` 7/0, 14 s (`hold-stills-after.log`, stills in `hold-stills-after/`).

## 7. Stills (saved under `godot/build/qa/435-work/`, gitignored)

- **Before**: `stills-before/` (25), `stills2-before/` (37), `review-before/` (27). **After**: `review-after/` (27, side and back close third person + real first person, run/jump/fall/land/glide/crouch with the Starbolt and the Leafwhisk), `stills3-after/` (23, real chase-camera third person + real first person, idle/run/jump/jump-rise/fall/land/crouch/glide with both tools). Preview copies (900 px wide): `preview-*` folders.
- Looked at after: `review-after/side-run`, `side-glide`, `side-glide-land`, `side-run-whisk`, `side-crouch`, `1p-jump-03`, `1p-glide`, `1p-run-whisk`; `stills3-after/3p-run-blaster`, `3p-jump-rise`, `3p-glide-blaster`, `3p-crouch-blaster`, `1p-run-whisk`, `1p-glide-whisk`, `1p-crouch-blaster`. Seen: side/back third person shows the right arm extended forward holding the Starbolt in the run and spread out to the side in the glide, dust puffs at the feet on the glide landing, the Leafwhisk held forward in the run, the Starbolt rigid and upright in the crouch; first person shows the Starbolt and Leafwhisk raised on the jump and glide, and no sail in first-person glide. `review-after/1p-run-whisk` ran under tree foliage and shows no tool (weak still; `stills3-after/1p-run-whisk` is clean). The chase-camera third-person stills show the child small (~4.45 m camera): the close side/back stills are the usable third-person evidence.

## 8. Clean-tree suite (`qa.ps1 -Out build/qa/435`)

Clean-tree suite run on the committed code `47d8792` with a fresh `godot/build/qa/435` (scratch logs, stills and tools in `godot/build/qa/435-work/`, gitignored). `qa.ps1 -Out build/qa/435`, console `godot/build/qa/435-work/suite-console.log`:

- `suite-summary.txt`: `suite run 2026-12-19 05:07:18 UTC`, `commit=47d87925deecdc9cf3f23c0afd736235d52c19b4`, `tree=clean`, `entries=82`, `pass-lines=3595`, `fail-lines=0`, `exit=0`, `verdict=SUITE PASSED`.
- Baseline 81 entries / 3,554 PASS / 0 FAIL → **82 entries / 3,595 PASS / 0 FAIL** (+41 = the new probe's 41 PASS lines).
- 82 logs, no FAIL line in any log except `guard_fixture.log` (the expected loud crash: `qa_360_fixture_unguarded: 4 checks, 2 failures`, as in 434). `animations.log` 41/0, 25 s. `third_person.log` 53/0, `glide.log` (`qa_237_glide`) 53/0, `wind_lift.log` 25/0, `ledge_beat.log` 16/0.
- First log `slice.log` 20:43:56 PST, last `quest_campaign.log` 21:07:17 PST, summary 21:07:18 PST (about 23.4 min); exit 0.
- The suite ran on `47d8792`; `3a496fd` is a one-line branch-only probe fix not in the suite, so the suite result is unchanged by it.
- A follow-up code commit `3a496fd` is the only change after the suite; the tree is clean at this docs commit.

## 9. Not proven, and needed from kidseib2

- Not proven: a human playtest or visual review of the motion in real play; how the run/jump/glide and first-person tool motion feel in the hand (only frame measurements and stills); audio listening (headless Dummy audio only); controller, touch and ROG Ally; export/seal/zip and desktop build (not made, not in scope).
- Needed from kidseib2: say whether the third-person tools should keep their own rigid size in the crouch (now they do) or follow the body squash; whether the first-person Leafwhisk size (1.0 vs held 0.52) and no first-person arm mesh are still the wanted look; and whether the arm should stay free like the plain clips (now) or some tool-specific arm poses are wanted in a future art pass. Build 11.75 remains the latest sealed build and does not contain this piece.

## 10. Audit note (piece 440, 19 December 2026)

Read-only audit: `docs/qa/435-audit.md`; verdict PASS WITH CORRECTIONS. All six fixes and their measured values are confirmed. These wording/numbers are corrected (docs only, no fix or conclusion changes):

1. §1 table: `qa_hold_stills.gd` (+4/−3) is the total of both commits. `47d8792` is +3/−3; the `_complete()` (+1) is in `3a496fd`.
2. The archived focused log prints the live-run wrist **59.9°**, not 60.0° (the 440 audit rerun reads 60.7°). Rounding only.
3. §2/§5 grab values (0.167 s before, 0.267 s after) are the probe's last sample while the hang state is still 1. The hang timers are 0.18 s before (`span + 0.08`) and 0.28 s after (`GRAB_MIN_HANG := 0.28`), so the 0.267 s clip now plays whole with 0.013 s to spare; §3 item 6 already gives the 0.28 s timer.
4. §3 item 4: the Starbolt's first-person point is the `Muzzle` node at (0, 0.005, −0.71); the Leafwhisk's first-person point is the intake particle position (0, 0, −0.55), not a node.
5. "one `landed` signal": the probe connects with `CONNECT_ONE_SHOT`, so it proves at least one; exactly one follows from the single `landed.emit()` at `explorer.gd:865`.

Audit observation, not a defect of this piece: the new first-person `view_lag`/`view_sail` lift and tilt are not gated by `reduced_motion` (breathe, step bob, recoil and land squash are); worth a follow-up.
