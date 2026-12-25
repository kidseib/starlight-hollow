# 591 — Start control, mouse capture and the land camera settle

Start HEAD `d24d108` (`git fetch` showed `origin/godot-development` at the
same commit, no remote movement). The three red checks from the sealed 11.100
probe run were settled on the real Windows harness (`qa.ps1 -Scenario ...`,
windowed, injected input), sequentially.

**Verdicts**

| check | verdict | measured |
|---|---|---|
| `Explorer becomes active after the opening cinematic` | **probe timing**, game fine | At 10 frames after Enter: `active=false`, `mouse_mode=0` (VISIBLE), `cinematic_playing=false`, `entered=false`. Control arrives **24 frames / 439 ms** after Enter (`active=true`, `mouse_mode=2` CAPTURED, `entered=true`). Cap named: **1800 physics frames (30 s at 60 Hz)**. |
| `Mouse is captured for looking` | **probe timing**, game fine | At control `mouse_mode=2` (CAPTURED). A real captured-pointer motion of 140 px after the pointer jump turns the view: child yaw delta **0.4082 rad**, shown camera view yaw delta **0.3658 rad**. |
| `qa_feel`: `the camera settles a land in -1 ms` | **real game defect** | Before: `dip_end=-0.085`, `cam_end_err=-0.086` at the end of 150 frames, never settles. After the fix: **181 ms over 10 frames** (physics frame 16.7 ms, average 18.1 ms/frame), `dip_end=-0.003`, `cam_end_err=-0.014`. |

## 1. Start control and mouse capture — probe timing

The cold open still owns the screen after Play. Enter ends the cinematic
(`IntroCinematic._unhandled_input` "start"), then the game runs its covered
warm-up (`_begin_play` -> `_warm_hidden_views`, about 0.4-0.7 s here) before
`explorer.set_active(true)` captures the pointer. The old `qa_playthrough_a`
read the state after only 10 frames, so it sampled the gap between Enter and
control.

New probe `godot/tools/qa/qa_591_start_control.gd` (registered in
`run_suite.sh` as `start_control|window`; suite 112 -> 113 entries) does the
person-equivalent test: clicks the real Play button, confirms the cinematic
plays, taps Enter once, records the old 10-frame snapshot, then polls for the
state the game really reaches (cinematic ended and explorer active) with the
named cap `CONTROL_CAP_FRAMES = 1800` physics frames (30 s at 60 Hz). At
control it checks `explorer.active`, `Input.mouse_mode == MOUSE_MODE_CAPTURED`,
that the shown camera is the explorer's camera, and sends two real
`InputEventMouseMotion` events through the captured-pointer path
(`qa_look_input` off): the first is the pointer jump dropped by piece 520's
capture grace, the second turns the view. Run against the unchanged game
before any fix:

```
P591 play title_card=false cinematic_playing=true active=false mouse_mode=0
P591 snapshot10 frames=10 active=false mouse_mode=0 cinematic_playing=false entered=false
P591 control frames_after_enter=24 waited_ms=439 cap_frames=1800 active=true mouse_mode=2 cinematic_playing=false entered=true third_person=true camera_is_explorer=true
P591 look px=140 child_yaw_delta=0.4082 view_yaw_delta=0.3658 mouse_mode=2 qa_look_input=false grace=false
QA qa_591_start_control: 7 check(s), 0 failure(s), 7 s
```

So a player pressing Enter gets control and mouse look about 0.4-0.7 s later,
and the pointer really turns the view. No game-code change was needed for
these two checks. Log: `docs/qa/591/probes/qa_591_start_control-before.log`
(after-fix run: `...-after.log`, same numbers).

`qa_playthrough_a` was changed to poll for the same handoff (cap
`CONTROL_WAIT_FRAMES = 1800`, named), print the frames and ms from Enter to
control, and add a yaw-delta check after the capture check. Its runs measured
34/515 ms, 37/633 ms (complete campaign), 40/695 ms and 39/665 ms after Enter;
every run ended at `active=true`, `mouse_mode=2`, `yaw_delta=0.4082`.
`qa_complete_campaign` inherits the probe scenario and gets the same fix.

## 2. Landing camera settle — real game defect in `explorer.gd`

`qa_feel` measures the camera returning to its standing height after a land.
Before the fix, on the unchanged game, it printed:

```
FEEL land settle_ms=-1 settle_frames=0 frame_ms=16.7 avg_frame_ms=-1.0 cam_dip=0.086 cam_end_err=-0.086 dip_end=-0.085 ...
```

`landing_dip` was still `-0.085` at the end of the 150-frame window and the
camera was still 0.086 m below its pre-jump height. Cause: in
`godot/player/explorer.gd` the decay line

```
landing_dip = move_toward(landing_dip, 0.0, delta * 0.45)
```

was indented **one level too deep**, inside the wall-touch branch
`if wall_cooldown <= 0.0 and get_slide_collision_count() > 0 and velocity.length() > 1.0:`.
So the dip only decayed while sliding fast into a collision, and an idle land
left the chase camera and the first-person eye 5-8.5 cm low until the player
moved fast into a collision. That is a real player-facing defect: after any
jump or landing the whole view stayed dipped while standing still. The comment
above the line always said the dip settles over about a fifth of a second.

Fix: dedent the statement one level, beside `pad_bob_v` and the other
per-frame updates (comment added in place). No other game code changed.

After the fix, the same probe on the same harness:

```
FEEL land settle_ms=181 settle_frames=10 frame_ms=16.7 avg_frame_ms=18.1 cam_dip=0.054 cam_end_err=-0.014 dip_end=-0.003 clip=land scale_min=0.890 dip_min=-0.070 dust=true
PASS: the camera settles a land in 181 ms (10 frames)
```

The probe now names the settle sample count and frame time (`settle_frames`,
`frame_ms`, `avg_frame_ms`) and records `cam_end_err` and `dip_end` so a
settle is measured and a failure shows what the camera did. The check
threshold is unchanged (`land_ms > 0 and land_ms < 500`). The dip settles in
about **0.18 s** (dip decay 0.45 m/s from -0.085 m plus camera easing), in line
with the design comment.

## 3. Other probe-only changes needed for green runs

- `qa_playthrough_a` and `qa_feel` call `_complete()` on their last line
  (both predate piece 401's completion stamp; that was the third failing check
  in `qa_playthrough_a` and the second in `qa_feel`).
- `qa_playthrough_a._aim_and_use` (shared by `qa_complete_campaign`): uses
  `_aim_shot_at(point)` + 3 frames instead of the old head-ray
  `_turn_to`+`_pitch_to`. Once the opening startup no longer bailed out,
  `qa_complete_campaign` ran the whole campaign and failed
  `Picked up cove-shell-two` (84 checks / 1 failure, exit 1): the old head-ray
  aim missed the small Cove piece under piece 491's chase-camera ray. With
  `_aim_shot_at` the full campaign reaches the credits: 112 checks / 0
  failures. Logs: `qa_complete_campaign-first-after.log` (84/1) and
  `qa_complete_campaign-after.log` (112/0).
- `qa_feel` synthetic zap check: the walked-to spot can sit in a hollow where
  the chase ray meets terrain before the 3 m target (diagnostic log:
  `aim_collider=@StaticBody3D@176`, `aim_point=(-21.95, 2.01, 20.04)`,
  `blocked=true`). That is terrain, not the game. The synthetic target is now
  placed from the open spawn stand the probe started on (recorded before the
  movement tests); the check itself is unchanged and the 591 diagnostic print
  stays in the log.

## 4. Before / after counts

Counts are `checks / failures`; exit code is the probe process exit code.
"Before" for the three sealed probes is the 11.100 sealed-EXE run in
`docs/590-build-11.100.md` (§10). The local "before" runs used the edited
probe diagnostics on the unchanged game.

| probe | before | after | exit after |
|---|---|---|---|
| `qa_playthrough_a` | 25 / 3 (sealed 11.100) | **25 / 0** | 0 |
| `qa_complete_campaign` | 26 / 4 (sealed 11.100) | 84 / 1 (first after: cove-shell-two head-ray aim) → **112 / 0** | 0 |
| `qa_feel` | 14 / 2 (sealed 11.100: settle + completion guard) | 13 / 2 local before (`-1 ms`, plus the synthetic-target terrain miss) → **13 / 0** | 0 |
| `qa_591_start_control` (new) | 7 / 0 on unchanged game | **7 / 0** | 0 |

`qa_playthrough_a` check count stays 25: the old completion guard no longer
fails, and the new yaw-delta check adds one (24 real + 1). `qa_feel` checks
are 13 real checks (the completion guard only prints when it fails; the sealed
14/2 was 13 real + 1 guard fail).

## 5. Full clean-tree suite

Run on the clean tree at commit `7385655` from `godot/`:
`powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa.ps1
-Out build/qa/591-suite`. Summary in `docs/qa/591/suite/suite-summary.txt`:

```
suite run 2026-12-25 12:56:01 UTC
commit=7385655ddee1453946dd1c22c8b1f9c806fe835e
tree=clean
entries=113
pass-lines=4909
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**entries=113 / pass-lines=4909 / fail-lines=0 / exit=0 / tree=clean — SUITE
PASSED.** 113 `ok` lines, 0 `FAIL` lines. Against 589 (112 / 4,902): +1 entry
(`start_control`), +7 pass lines (the new probe's 7 checks). The new entry ran
in the suite and passed (`start_control` 7/0). Console copy:
`docs/qa/591/suite/591-suite-console.log`.

## 6. What is still not proven

- No build, no version stamp, no Desktop change. The Desktop 11.100 build is
  untouched and still has the landing-dip defect; the fix is in source only
  until the next build.
- The probes use injected input in a windowed harness, not a person at a
  keyboard. No gamepad, touch, sound or Ally hardware test was made.
- `qa_playthrough_a`, `qa_complete_campaign` and `qa_feel` are not suite
  entries; they were run individually (about 92 s, 334 s and 26 s). Only
  `qa_591_start_control` was registered and run in the suite.
- The landing-dip fix was verified by the `qa_feel` settle measurement
  (181-182 ms over 10 frames) and its dip checks, not by a hand walk.
- The jetties collision rule was not changed in this piece.
