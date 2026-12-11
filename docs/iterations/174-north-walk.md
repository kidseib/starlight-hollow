# 174 — the north walk stops flaking

Test hygiene only: one QA probe changed. No game code, no movement value, no
jump value, no camera value and no scene. No folder or zip under `godot/build/`
was touched.

## What was wrong

`north_walk` failed once in a full suite on 11.43 and passed alone every time.
In `godot/build/qa/173-suite2` her feet were at `(6.0, 0.0, 25.0)` when the south
pad at `(7.0, 0.0, 24.0)` fired, having come within **1.01 m** of its
**1.02 m** trigger. The pad threw her up, so the grab-stand checks and the
pull-up that follow could not pass, and 6 checks were lost.

**The cause was a leg that walked while it turned.** The probe re-aims with
`_turn_to`, which can take many frames to bring the heading inside 0.10 rad, and
the old leg loop held `forward` down for all of them. Each of those frames was a
step in the old direction, so the path between waypoints was a curve whose width
depended on how many frames the turn needed — which is not fixed. The 180-degree
turn (leg 3 of 5) shows it in the old logs: **152 frames and 2 dodges** on the
old code against **38 frames and 0 dodges** now. The dodge also stepped to a
fixed side with no idea where the pads were.

## What changed

`godot/tools/qa/qa_north_walk.gd`:

- **Turn before walking.** `forward` is released until the heading is within
  0.20 rad of the waypoint, so each leg is a straight line.
- **A pad-aware dodge.** It steps to the side with more room from the nearest
  pad centre and stops the moment a pad is inside 1.45 m.
- **Twelve bounded turn retries instead of three** before the jump, because a
  leg can now stop while its turn is still converging. The turn still ends as
  soon as the heading is inside 0.12 rad.
- **Leg logging**: `LEG start` / `LEG end` with frames, turn frames, worst
  heading error, dodges and each pad's closest distance.

No assertion was removed or loosened, the dodge was not deleted, `north_walk`
still covers the free-ride case, and `_walk_to` is unchanged for other probes.

## Runs

`north_walk` alone, three quiet runs and one under eight busy loops. The four
`LEG end` sets are byte-identical (md5 `85d89fa5209e` for all four), and the leg
lines of the loaded run diff clean against the first quiet run.

| Run | Checks | Time | `NORTH_WALK` |
|---|---|---|---|
| quiet 1 | 16/0 | 16 s | `line_end_z=22.33 trail_gap=2.80 launches=0 min_gap=2.80 pos=(4.0, 0.0, 25.0)` |
| quiet 2 | 16/0 | 16 s | identical |
| quiet 3 | 16/0 | 16 s | identical |
| 8 busy loops | 16/0 | 21 s | identical |

Closest pad distance in every run: **2.80 m** to the north pad (1.78 m outside
its trigger), **3.26 m** to the south pad, 5.65 m to the trail pad.

## Suites

Two full suites, both green, with the machine also running the next suite while the
first pair ran:

| Suite | Entries | ok | fail | PASS lines | Exit | `north_walk` | `pad_bed` |
|---|---|---|---|---|---|---|---|
| `godot/build/qa/174-suite1` | 64 | 64 | 0 | 2,945 | 0 (`SUITE PASSED`) | 16/0, 15 s | 6/0, 112 s |
| `godot/build/qa/174-suite2` | 64 | 64 | 0 | 2,945 | 0 (`SUITE PASSED`) | 16/0, 15 s | 6/0, 113 s |
| `godot/build/qa/174-suite3` (4 busy loops) | 64 | 64 | 0 | 2,945 | 0 (`SUITE PASSED`) | 16/0, 18 s | 6/0, 140 s |

`north_walk` inside both suites printed the same walk as the alone runs:
`line_end_z=22.33 trail_gap=2.80 launches=0 min_gap=2.80 pos=(4.0, 0.0, 25.0)`.

The third suite ran under **four busy loops** (08:25–08:44) and finished green. Its
`north_walk` printed `line_end_z=22.33 trail_gap=2.80 launches=0 min_gap=2.80`
again, in 18 s, and `pad_bed` took 140 s instead of 112 s — the load shows in the
times, not in the walk.

## Not proven

- The 11.43 red was **not reproduced**. The cause is argued from the failing log
  and the code, and the curve is gone from the measurements, but no run in this
  pass caught the old drift again.
- No hands, no child, no gamepad, no touch play.
- No frame timing and no export: nothing in the game changed.
