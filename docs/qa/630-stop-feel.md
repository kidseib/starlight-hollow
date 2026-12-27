# Piece 630 — cleaner stop

Start HEAD `e1ae699` (`godot-development`, clean except the three untracked
`.uid` files left alone). No build, no export, `godot/VERSION` untouched,
Desktop untouched.
Record: this file. Evidence: `docs/qa/630/stop_probe.log` (before/after stop
rows from the real player code), `docs/qa/630/ledge_friction.log` (the Falls
ledge camera diagnostic at friction 62 and 72), and run logs in the untracked
`godot/build/qa/630/`.

**I cannot feel the stop by hand.** Everything below is measured from the
real player code; nobody has played this build.

## 1. What the Falls ledge camera check requires

`godot/tools/qa/qa_third_person.gd:198-216`. After travelling to the Falls,
the probe walks the child to the ledge stand (real walking, no teleport), turns
her to face the lip, holds forward 5 frames, presses jump, and then runs up to
150 physics ticks until `pull_up` ends. Every tick it calls `_camera_inside()`:
a **0.18 m sphere** at the chase camera's world position against collision
layer 1 (bodies only, not areas), with the child excluded. Each tick where the
sphere overlaps geometry adds 1 to `ledge_hits`, and the check is:

    ledge_hits == 0

So the check is a binary "the camera never enters solid geometry" rule, not a
distance bar and not a dip tolerance. **There is no 0.03 m bar in this check**
(no threshold in `qa_third_person.gd` is 0.03 m and it has no dip metric). The
only 0.03 m bar in the suite is `qa_feel.gd`'s land camera-dip bar (the chase
camera must dip at least 0.03 m on a landing). That check passes at friction
62 and at 110 (measured 0.053 m, see section 5); it is not what read 32 hits.

## 2. What the 32 hits at friction 72 actually are

Diagnostic: an instrumented copy of the exact `qa_third_person.gd` sequence
(same walk, same 0.18 m sphere, same 150-tick loop) with friction 62 and 72
run back to back. Log: `docs/qa/630/ledge_friction.log`.

| | Friction 62 (HEAD `e1ae699`) | Friction 72 (HEAD explorer, no camera fix) |
|---|---|---|
| Walk-in stand at press | (4.1325, 0.3467, 25.4553) m | (4.2963, 0.3414, 25.2555) m |
| Heading at press | -0.028 rad | 0.069 rad |
| Look pitch (left over from the bud look) | 1.251 rad | 1.251 rad |
| Chase boom before press | dist 2.655 m, `_cam_safe` 0.605 | dist 1.671 m, `_cam_safe` 0.398 |
| What happened at press | she jumped first (`jump_up` at tick 0), grabbed about 10 ticks later | she was already in the grab at tick 0 (walking forward 5 frames reached the shelf), `grab_state=1`, clip `idle` |
| Inside frames in the 150-tick loop | **0** | **32** |
| Which poses | — | tick 0 clip `idle` (1 frame, airborne/grab already on), ticks 1–19 clip `grab` (19 frames), ticks 20–31 clip `pull_up` (12 frames); ticks 32–45 `pull_up` are clear |
| Which land | — | not a landing: both feet are on the Falls ground / hanging at the ledge |
| Mesh the sphere overlaps | — | `LedgeBody<StaticBody3D>` (the Falls ledge rock), every one of the 32 frames |
| Camera position, first hit → last hit | — | (3.979, 1.030, 23.803) → (3.883, 3.337, 23.350) m (it rises 2.31 m with her) |
| Camera dip (`landing_dip`) on those frames | -0.037 m at tick 0 (jump press) on the 62 run | **0.000 m on every hit frame** |
| Check result | PASS (0 hits) | FAIL (32 hits) |

**How far the 0.03 m bar was missed:** it was not missed, because this check
has no 0.03 m bar. The miss is 32 of 150 frames with the camera sphere inside
the ledge rock (0.53 s of the grab/pull-up). The camera is not dipping: its
`landing_dip` is 0.000 m through all 32 frames and its height rises.

**Mechanism.** The chase camera is a child of the explorer. `_begin_grab`
snaps `rotation.y` to the shelf face, and the grab tick and every tick with
`grab_state > 0` returned from `_physics_process` before `_update_chase_camera`
was called. So from the grab onward the camera rode the rotated body at its
stale boom length. At 62 the boom happened to be 2.655 m when she jumped into
the grab, which put the sphere outside the rock. At 72 the walk-in had a
two-step turn (`_turn_injection` current -1.618 → -0.247 → -0.134), the boom
had been pulled in to 0.398 when she walked into the grab, and the stale
1.671 m boom rotated behind the wall into `LedgeBody`.

## 3. Decision: camera fix, not a check change

The check is right — the camera really is inside the ledge rock for 32 frames
at friction 72. Nothing in `qa_third_person.gd` was changed. The camera is
fixed in `godot/player/explorer.gd`, in three small places:

1. `_begin_grab`: after `rotation.y` snaps to `shelf.face`, sets
   `_chase_started = false` so the next chase tick re-seats the boom on the
   cast-safe point instead of rotating the old offset through the rock.
2. `_physics_process`, `grab_state > 0` branch: when `third_person`, calls
   `_update_chase_camera(delta)` before returning, so the camera keeps casting
   and following while she hangs and climbs.
3. The jump-led grab branch (which returns early right after `_begin_grab`):
   when `third_person`, calls `_update_chase_camera(delta)` before returning.

Result with the fix at friction 72: **32 hits → 0 hits** (camera snaps to the
cast-safe 0.027 fraction, 0.122 m from the head, outside the rock). Open-field
chase constants are unchanged: `CAM_DISTANCE` 4.0, `CAM_HEIGHT` 1.8,
`CAM_SIDE` 0.85; `qa_third_person` reads 4.47 m from the head, 0.85 m to the
side, 4.00 m behind, 3.25 m above the feet.

Stop friction is the second change: `GROUND_FRICTION` 62.0 → 110.0. At that
friction `qa_third_person` is 53/0 **with and without** the camera fix
(`qa_third_person_110.log`, `qa_third_person_110_nocam.log`), so the camera fix
is not needed to pass at 110; it is kept because it fixes the real camera-in-rock
that 72 exposed and makes the stop friction independent of the check.

## 4. Stop table, from the real player code

Probe: `godot/tools/qa/qa_629_movement.gd` (extended with the 25/50/75/100 %
stop sweep). Before = HEAD `e1ae699` (`GROUND_ACCEL 78`, `GROUND_FRICTION 62`);
after = 630 tree (`GROUND_ACCEL 78`, `GROUND_FRICTION 110`, camera fix).
`docs/qa/630/stop_probe.log`. Time in ms, distance in metres, speed in m/s.

| Release at | Speed at release | Before time to ≤5% / to zero | Before slide | After time to ≤5% / to zero | After slide |
|---|---|---|---|---|---|
| 25 % of top | 2.60 | 50 / 50 ms | 0.035 m | 33 / 33 ms | 0.013 m |
| 50 % of top | 3.90 | 67 / 67 ms | 0.092 m | 33 / 50 ms | 0.038 m |
| 75 % of top | 5.20 | 83 / 100 ms | 0.175 m | 50 / 50 ms | 0.082 m |
| 100 % of top | 6.80 | 117 / 117 ms | 0.318 m | 67 / 67 ms | 0.157 m |

The 100 % row also appears as the probe's own `M629 STOP` line:
`to5pct_ms=117 to_zero_ms=117 slide_m=0.318` at HEAD →
`to5pct_ms=67 to_zero_ms=67 slide_m=0.157` at 630.

The target was about 55–65 ms and about 0.15 m. The honest result is **67 ms
and 0.157 m**: at 60 Hz a stop is an integer number of physics frames, and
with `move_toward` the speed falls 110/60 = 1.83 m/s per frame, so 6.80 m/s
reaches zero on the 4th frame — 66.7 ms, the smallest frame count that is not
50 ms (3 frames). Friction 102–135 all stop in 4 frames; 110 lands the slide on
0.157 m. Going below 50 ms needs friction ≥ 136 (3 frames), which would slide
about 0.11 m and is twitchier; going to 5 frames is 83 ms. 110 is the closest
to both targets.

Unchanged at 630 (same probe):

- Top speed 6.80 m/s; START 50 % 50 ms / 0.130 m, 90 % 83 ms / 0.325 m, 99 %
  100 ms / 0.438 m, drift 0.0000 m; reverse to 90 % 83 ms.
- JUMP sweep identical to 629: 17 ms hold 1.045 m / 683 ms air, 100 ms 1.290 m
  / 767 ms, 200 ms 1.507 m / 833 ms, 400 ms 1.728 m / 950 ms, 500 ms 1.747 m /
  1017 ms, glide-held 1.747 m / 1917 ms; launch 7.40 m/s (all in
  `docs/qa/630/stop_probe.log`).
- Coyote 200 ms, buffer 150 ms and the straight/turn camera angles: untouched,
  not affected by friction (same input path; probe's edge/buffer/camera
  sections run after the stop sweep; see `godot/build/qa/630/probe_110.log`).
- Open-field chase camera: constants unchanged; measured 4.47 m from the head,
  0.85 m side, 4.00 m behind, 3.25 m above feet.

## 5. Smoke results

Run on the 630 tree; HEAD = `e1ae699` / `af24687` logs from the 629 run or
re-run where noted. Logs in `godot/build/qa/630/` and `godot/build/qa/629/`.

| Probe | 630 tree | HEAD `e1ae699` | Status |
|---|---|---|---|
| `tools/qa/qa_feel.gd` (windowed D3D12) | 13 checks / 0 fail, exit 0; `stop_ms=69`, `stop_dist=0.12 m` (was 0.24 m), land dip 0.053 m | 13 / 0, exit 0 (629 run: `stop_ms=114`, `stop_dist=0.24 m`) | green |
| `tools/qa/qa_third_person.gd` | 53 / 0, exit 0, ledge 0 hits (with camera fix at 110; also 53/0 at 110 without it) | 53 / 0 at 62 (`qa_third_person_78_62.log`) | green |
| `tools/qa/qa_327_reach.gd` | 128 / 0, exit 0 | — | green |
| `tools/qa/qa_541_cam_occluders.gd` | 9 pass / 2 fail, exit 1: falls `WindColumn` 1 pose, cove `cove-more` 2 poses | 9 / 2 at `af24687` with the same two (`qa_541_HEAD.log`); 629 tree 10/1 (falls passed that run, cove failed) | **HEAD red** (cove steady, falls intermittent) |
| Plain D3D12 windowed boot (`--quit-after 360`) | exit 0; `D3D12 12_0 - Forward+ - Using Device #0: AMD - AMD Radeon Graphics`; `OPENING_LAMP build id=meadow made=true`; 0 ERROR/WARNING lines in this run (the 629 boot logged the known 6 ObjectDB leak warning) | — | green |
| `tools/qa/qa_629_movement.gd` (stop + full probe) | exit 0, see section 4 | exit 0 (`probe_before.log`) | green |

`qa_372` was not re-run (known HEAD red, one collider, untouched). The full
suite was not run for 630.

**The `qa_541` cove red: ours or the other chat's?** It is on our
`godot-development` HEAD, not caused by the other chat's gate occluders. It is
present at `af24687` (before 629 and 630, same failing mesh, same 2 poses), and
neither 629 nor 630 touches cove scenery or occluders. The other chat's branch
`627-camera-clear` (commits `4ea962a`, `76bec42`, `1217936`, `38a9753`: bridge
gate, market spire and Cove arch occluders, play colliders and a probe) is a
separate local branch **not merged** into `godot-development`; its changes are
`explorer.gd`, `island_runtime.gd`, `meadow_world.gd` and its own probes, and
it does not touch `cove-more`. So the current cove red belongs to our HEAD and
is independent of 630; the other chat's occluder work cannot be its cause
because it is not in our tree. The intermittent falls `WindColumn` red is the
same kind of pre-existing HEAD red (also seen at `af24687`). Neither red is
fixed here.

## 6. Not proven

- No hand play: I cannot feel the stop, and nobody (including the son) has
  played this build. The 67 ms / 0.157 m stop is measured from the real player
  code only.
- Not on the ROG Ally.
- Only the listed probes were run; the full suite was not.
- The camera fix was only measured headless in the grab/pull-up simulation;
  I did not watch a real grabbed pull-up on screen.
- `qa_541` cove and intermittent falls reds are pre-existing HEAD reds, left
  open; the 627 branch was not merged or tested here.
- `qa_372` not re-run.
