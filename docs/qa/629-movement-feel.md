# Piece 629 — tighter run and jump feel

Start HEAD `af24687` (`godot-development`, clean except the three untracked
`.uid` files from 19–20 Dec, left alone). No build, no export,
`godot/VERSION` untouched, Desktop untouched.
Record: this file. Evidence: `docs/qa/629/movement_probe.log` (one log, each
number before and after) and untracked run logs in `godot/build/qa/629/`.
Probe: `godot/tools/qa/qa_629_movement.gd` (real Meadow, real Explorer,
60 Hz physics, headless; prints `M629` lines).

**Nobody has played this build to feel it.** The son has not played it and I
could not feel it by hand (see section 6). Everything below is measured from
the real player code.

## 1. Before measurements (HEAD `af24687`)

Run from the probe against HEAD (`GROUND_ACCEL 58`, `GROUND_FRICTION 62`, old
jump-cut branch). Units: metres (m), seconds (s) or milliseconds (ms), metres
per second (m/s).

| Measure | Start (0 → top) | 50% | 90% | 99% |
|---|---|---|---|---|
| Top speed | 6.80 m/s | — | — | — |
| Time | — | 67 ms | 117 ms | 117 ms |
| Distance | — | 0.161 m | 0.451 m | 0.451 m |

| Measure | Value |
|---|---|
| Stop from 6.80 m/s to ≤5% of speed | 117 ms |
| Stop to zero | 117 ms |
| Slide distance | 0.318 m |
| Reverse to 90% | 117 ms |
| Steady run | 6.80 m/s |
| Drift in start | 0.0000 m |

Jump hold sweep (jump button held for N ms, then released; `-1` = held
through the whole jump so the glide opens):

| Hold ms | Peak m | Rise ms | Hang ms | Fall ms | Air ms |
|---|---|---|---|---|---|
| 17 | 2.980 | 800 | 317 | 667 | 1467 |
| 50 | 2.794 | 767 | 300 | 650 | 1417 |
| 100 | 2.541 | 733 | 317 | 617 | 1350 |
| 150 | 2.323 | 683 | 300 | 600 | 1283 |
| 200 | 2.139 | 650 | 317 | 583 | 1233 |
| 250 | 1.988 | 600 | 300 | 567 | 1167 |
| 300 | 1.871 | 567 | 317 | 550 | 1117 |
| 400 | 1.750 | 500 | 317 | 533 | 1033 |
| 500 | 1.747 | 483 | 283 | 533 | 1017 |
| 700 | 1.747 | 483 | 333 | 617 | 1100 |
| -1 (held, glide) | 1.747 | 483 | 333 | 1433 | 1917 |

Launch `velocity.y` = 7.40 m/s in every row. **The short taps floated higher
and longer than a full hold** (2.980 m / 1.467 s at 17 ms against 1.747 m /
1.017 s at 500 ms). That is the one real defect in the four feel problems.

Edge / coyote: running off a 2 m platform at 6.80 m/s, jump accepted up to
200 ms (11 frames) after the last grounded tick, rejected at 217 ms; edge
speed 6.80 m/s; gap at press 0.227–0.232 m. **Present before.**

Landing jump buffer: drop 1.2 m (26 frames, 433 ms); press accepted up to
150 ms before the landing tick, rejected from 167 ms on (the later "true"
rows in the log are the next press after landing, not a buffer). **Present
before.**

Camera vs body forward (`third_person` true, sensitivity 2.000):

| Case | Camera axis vs heading | Orbit lag | Child off-centre | Velocity vs heading (straight / turn / flick) | Flick settle |
|---|---|---|---|---|---|
| Third person | 2.43° constant | 0.00° | 9.56° constant | 0.00° / 0.00° / max 24.97° | 67 ms |
| First person | 0.00° straight, 2.00 rad/s turn | — | 0.00° | 0.00° / 0.00° / max 24.97° | 67 ms |

The third-person 2.43° camera axis offset and 9.56° child off-centre are
fixed geometry of the chase rig, constant while straight and while turning at
2 rad/s; travel direction matches heading exactly when turning. **Problem (d)
was not shown**, so camera code was left unchanged.

## 2. What changed and why

Only two code changes in `godot/player/explorer.gd`, both in the measured
defect areas:

1. **Jump cut (the real defect).** The old branch
   `velocity.y = move_toward(velocity.y, 0.0, GRAVITY * JUMP_CUT * delta)`
   *softened* gravity to 0.55× while jump was released, so a tap floated
   higher and longer than a hold. Changed to the sharper gravity
   `velocity.y -= GRAVITY * cut_apex / JUMP_CUT * delta`, where
   `cut_apex = APEX_GRAVITY if absf(velocity.y) < APEX_WINDOW else 1.0`
   (1 / 0.55 = 1.82× heavier while cut, apex gravity kept near the top, same
   as the normal rise). No new flag, no change to launch speed, top speed,
   gravity, glide or air steering. A full hold (500 ms and up) is unchanged.
2. **Start.** `GROUND_ACCEL` 58.0 → 78.0 (reach 90% in 0.083 s / 0.325 m
   instead of 0.117 s / 0.451 m). **Stop is unchanged**: `GROUND_FRICTION`
   stays 62.0. Trials with friction 72, 80, 88 and 95 (accel 78) moved the
   Falls ledge approach enough that `qa_third_person`'s camera-at-ledge check
   read 32 hits at 72, 80 and 95 (88 passed that one run only) — the same
   failure that reverted 331's 62/66 trial. Friction left alone, and the
   comment block in `explorer.gd` records why.

Coyote (200 ms) and jump buffer (150 ms) were already present and were not
touched. Camera was not touched because measurement did not show the problem.

## 3. After measurements

Same probe, 629 tree (`GROUND_ACCEL 78`, `GROUND_FRICTION 62`, new jump-cut):

| Measure | Before | After |
|---|---|---|
| Start time to 50% / distance | 67 ms / 0.161 m | 50 ms / 0.130 m |
| Start time to 90% / distance | 117 ms / 0.451 m | 83 ms / 0.325 m |
| Start time to 99% / distance | 117 ms / 0.451 m | 100 ms / 0.438 m |
| Stop to ≤5% / to zero / slide | 117 ms / 117 ms / 0.318 m | 117 ms / 117 ms / 0.318 m (unchanged) |
| Reverse to 90% | 117 ms | 83 ms |
| Steady run | 6.80 m/s | 6.80 m/s |
| Drift | 0.0000 m | 0.0000 m |

Jump hold sweep, before → after (peak m / air ms):

| Hold ms | Peak m | Air ms | Rise / hang / fall ms |
|---|---|---|---|
| 17 | 2.980 → **1.045** | 1467 → **683** | 267 / 233 / 417 |
| 50 | 2.794 → **1.147** | 1417 → **717** | 283 / 233 / 433 |
| 100 | 2.541 → **1.290** | 1350 → **767** | 317 / 233 / 450 |
| 150 | 2.323 → **1.402** | 1283 → **783** | 333 / 233 / 450 |
| 200 | 2.139 → **1.507** | 1233 → **833** | 350 / 233 / 483 |
| 250 | 1.988 → **1.583** | 1167 → **867** | 367 / 233 / 500 |
| 300 | 1.871 → **1.651** | 1117 → **900** | 400 / 233 / 500 |
| 400 | 1.750 → **1.728** | 1033 → **950** | 450 / 250 / 500 |
| 500 | 1.747 → 1.747 | 1017 → 1017 | 483 / 283 / 533 |
| 700 | 1.747 → 1.747 | 1100 → 1100 | 483 / 333 / 617 |
| -1 (held, glide) | 1.747 → 1.747 | 1917 → 1917 | 483 / 333 / 1433 |

Launcher `velocity.y` = 7.40 m/s in every row, before and after. The jump
now rises monotonically with hold time: a tap is a small hop (1.045 m,
0.683 s), a full hold is the same 1.747 m and 1.017 s as before, and the
floaty tap is gone.

Edge / coyote: unchanged — accepted up to 200 ms (11 frames), rejected at
217 ms, edge speed 6.80 m/s, gap 0.227–0.232 m.
Buffer: unchanged — accepted up to 150 ms before the landing tick, rejected
from 167 ms on.
Camera: unchanged (2.43° / 9.56° / 0.00°; flick max 24.97° before and 21.34°
after — the smaller flick number comes from the faster ground accel turning
the body back to heading sooner, not a camera change).

## 4. Probe record

`docs/qa/629/movement_probe.log` holds both complete runs (140 `M629` lines
total; header states BEFORE = HEAD `af24687`, AFTER = 629 tree). The probe was
debugged against the real game before those two runs: `_look(amount)` multiplies
by the live `sensitivity` (2.000), a teleport leaves `is_on_floor()` stale-true
for one tick (arms coyote), and the edge platform had to sit at
`spawn + (0, 50, 0)` because the game reset moves the child on arrival. All
debug prints were removed from the probe before the final runs.

## 5. Smoke results

Run on the 629 tree; HEAD = same probe on `af24687` (`git stash` only
`explorer.gd`). Logs in `godot/build/qa/629/`.

| Probe | 629 | HEAD `af24687` | Status |
|---|---|---|---|
| `tools/qa/qa_feel.gd` (windowed D3D12) | 13 checks / 0 fail, exit 0 | 13 / 0, exit 0 | green |
| `tools/qa/qa_first_fifteen.gd` (windowed) | 21 checks / 7 fail, exit 1 | 21 / 7, exit 1, identical failures | **HEAD red** |
| `tools/qa/qa_opening_loop.gd` (windowed) | 7 checks / 2 fail, exit 1 | 7 / 2, exit 1, identical failures | **HEAD red** |
| `tools/qa/qa_327_reach.gd` | 128 / 0, exit 0 | — | green |
| Plain D3D12 windowed boot (`--quit-after 360`) | exit 0, D3D12 12_0 Forward+ AMD Radeon Graphics, `OPENING_LAMP build id=meadow made=true`, known `WARNING: 6 ObjectDB instances were leaked at exit` | — | green |
| `tests/movement_feel_smoke.gd` (extra) | 16 PASS / 0 fail, exit 0 (95% top speed frame 5, apex 1.75 m, air 1.03 s, coyote 6.40 m/s, glide 14.29 vs 7.70 m) | 16 / 0 | green |
| `tools/qa/qa_258_jump.gd` (extra) | exit 0, 62 frames, 1.033 s, apex 1.75 m, landed | — | green |
| `tools/qa/qa_third_person.gd` (extra) | 53 / 0 with 78/62, exit 0 | 53 / 0 | green |
| `tools/qa/qa_541_cam_occluders.gd` (extra) | 10 / 1, exit 1 — cove `@Node3D@9260/cove-more/...@MeshInstance3D@9518`, aabb (-22.00,4.19,-23.00) size 1.64 | 9 / 2 — same cove fail plus a falls WindColumn fail that passed on 629 | **HEAD red** (cove) |

`qa_feel` stimulus change: its three land jumps used a bare
`ex.pending_jump = true`, which is a one-frame tap. At HEAD that was the
floaty 2.54–3.08 m jump (HEAD log: jump apex 3.08 m, air 1.48 s). After the
jump-cut fix that tap became a small soft hop whose landing camera dip is
0.025 m, under the unchanged 0.03 m bar — a new red caused by the probe's
unrealistic stimulus, not a gameplay regression. `qa_feel.gd` now uses helper
`_normal_jump()` that holds the jump action 32 frames and releases after the
apex, the same as `movement_feel_smoke._measure_jump`. No check, bar or
tolerance was changed. With it, `qa_feel` is 13 / 0 (land dip 0.053 m,
start_ms 80 vs HEAD 124, stop_ms 114 vs HEAD 106, stop_dist 0.24 m both).

`qa_372` was not re-run (known HEAD red, one collider, untouched).
The full suite was not run for 629; only the listed smoke probes and the
extras above.

## 6. What was felt by hand

**Nothing was felt by hand.** I have no hands and no eyes on the running
play: the real game window was launched windowed D3D12
(`--path godot --rendering-driver d3d12 --resolution 1280x720`), pid 22084,
and stayed on the striped starry loading screen for ~50 s (log stopped at
`STATIC263 lesson=meadow-color`); window capture timed out, desktop
screenshots showed only the loading screen. Another Starlight Hollow window
(pid 6868) was already open on the desktop and was left alone; only pid 22084
was killed. **The son has not played it.** Whether the faster start, the
crisper tap jump and the unchanged stop feel right to a child is the open
question and needs a real play test.

## 7. Not proven

- No human feel test: nobody has played the new movement (see section 6).
- Stop is unchanged; if the child still finds stopping slidey, friction is
  the knob, but 72/80/95 all broke `qa_third_person`'s ledge camera check and
  88 passed only once — a real fix there needs its own piece.
- Tap/hold jump interference with glide and shelf pads was only checked by
  the existing `movement_feel_smoke` (glide ground 14.29 m vs 7.70 m normal)
  and not by hand.
- The full QA suite was not re-run for 629; only the listed probes.
- No release build was made (`godot/VERSION` untouched, per the brief).
