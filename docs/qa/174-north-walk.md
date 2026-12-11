# 174 — the north walk's drift, measured

The `north_walk` probe failed once inside a full suite on build 11.43 and passed
every time alone. This note gives the cause, the change and every number that
supports them. Nothing in the game moved: no pad, no movement value, no jump
value, no scene.

## The fault, from 11.43

`godot/build/qa/173-suite1` was green (64 entries, 64 ok, 2,945 PASS).
`godot/build/qa/173-suite2` failed `north_walk` (64 entries, 63 ok, 2,939 PASS,
6 checks lost). Its own log:

```
BOUNCE_PAD launch id=pad-shelf-south at=(7.0, 0.0, 24.0) n=1 speed=11.20
BOUNCE_PAD solve id=pad-shelf-south aim=(4.0, 3.0, 24.0) feet=(6.0, 0.0, 25.0) flight=1.045 push=1.94
NORTH_WALK line_end_z=22.43 trail_gap=2.80 round=true seat=true launches=1 min_gap=1.01 pos=(4.0, 2.0, 25.0)
NORTH_SEAT at=(4.0, 3.0, 24.0) off=1.40 floor=true
NORTH_REACH at=(4.0, 3.0, 24.0) yaw=3.115 want=-3.142 reach=false out=(0.0, 0.0)
NORTH_GRIP caught=false top=3.19 feet=0.38 frames_on_top=5 launches=1 grab=0
QA qa_north_walk: 16 check(s), 6 failure(s), 25 s
```

Her feet were at `(6.0, 0.0, 25.0)` when the south pad at `(7.0, 0.0, 24.0)`
fired, so she had walked about 2 m east of the route and about 1.5 m south of
the stone corner. The closest pad distance during that walk was **1.01 m**
against a **1.02 m** trigger.

## The cause

A leg held `forward` while the injected turn was still converging. `_turn_to`
is a re-aim loop: it can need many frames to bring the heading inside 0.10 rad,
and the old leg loop called it with the walk key already down. Every frame of
heading error was therefore a **step in the old direction**, and the number of
such frames is not fixed. So the path between two waypoints was a curve, not a
line, and how wide the curve was depended on the machine.

Measured, old code against new, same waypoints, same machine:

| Leg | Old: frames / dodges / end | New: frames / dodges / end |
|---|---|---|
| 1 of 5, `(4.2, 22.5)` | 35 / 0 / `(4.20, 22.43)` | 34 / 0 / `(4.20, 22.33)` |
| 2 of 5, `(2.15, 22.6)` | 25 / 0 / `(2.41, 22.48)` | 16 / 0 / `(2.42, 22.51)` |
| 3 of 5, `(2.15, 26.6)` | **152 / 2 / `(1.77, 26.57)`** | **38 / 0 / `(2.60, 26.57)`** |
| 4 of 5, `(4.2, 26.4)` | 39 / 0 / `(4.41, 26.57)` | 8 / 0 / `(3.83, 26.43)` |
| 5 of 5, `SEAT (4.2, 25.4)` | 88 / 1 / `(4.26, 25.55)` | 6 / 0 / `(3.93, 25.50)` |

The old figures are `godot/build/qa/172-nw/fix1.log` (the piece 172 walk, 16/0,
80 s). The new figures are `godot/build/qa/174-nw/quiet1.log`. Leg 3 is the one
180-degree turn in the route: on the old code it took four times the frames and
needed two sidesteps to get round stones it had walked into. On a loaded machine
that same curve is a different width, and one of its shapes put her feet in the
south pad's bed.

The second half of the cause is that the dodge had no idea where the pads were.
It stepped to a fixed side (right first) for 26 frames, about 1.2 m of travel,
and nothing stopped it from stepping toward a bed.

## The change

`godot/tools/qa/qa_north_walk.gd` only. No check was removed or loosened, no pad
or movement value moved, and `_walk_to` still holds its own dodge-jump for every
other probe.

1. **Turn before walking.** A leg compares its heading with the bearing to its
   waypoint. Off by more than 0.20 rad, it releases `forward`, turns, and starts
   walking only when the heading is inside 0.20 rad. Each leg is now a straight
   line between its waypoints.
2. **A pad-aware dodge.** A sidestep picks the side with more room from the
   nearest pad centre, and stops the moment a pad is inside 1.45 m. A dodge is a
   player action, not a licence to walk into a bed.
3. **The turn after the walk gets a bounded retry of twelve calls instead of
   three.** With the legs stopping at their waypoints the last leg can end while
   its turn is still converging, so the first call may start 2.7 rad out. The
   turn still ends the moment the heading is inside 0.12 rad; no assertion
   changed.
4. **Leg logging.** Every leg prints `LEG start` and `LEG end` with its frames,
   turn frames, worst heading error, dodges, and the closest distance each pad
   reached. The numbers in this note come from those lines.

## The walk now, leg by leg

From `godot/build/qa/174-nw/quiet1.log`, identical in all four runs below:

```
LEG end n=1 at=(4.20, 0.27, 22.33) yaw=3.142 reached=true frames=34 turn_frames=1 worst_off=3.14 dodges=0 gaps=pad-shelf-south=3.26,pad-shelf-north=2.80,pad-trail=7.86
LEG end n=2 at=(2.42, 0.29, 22.51) yaw=1.672 reached=true frames=16 turn_frames=2 worst_off=1.44 dodges=0 gaps=pad-shelf-south=3.26,pad-shelf-north=2.80,pad-trail=7.86
LEG end n=3 at=(2.60, 0.37, 26.57) yaw=1.712 reached=true frames=38 turn_frames=5 worst_off=3.11 dodges=0 gaps=pad-shelf-south=3.26,pad-shelf-north=2.80,pad-trail=6.50
LEG end n=4 at=(3.83, 0.36, 26.43) yaw=-1.479 reached=true frames=8 turn_frames=1 worst_off=3.11 dodges=0 gaps=pad-shelf-south=3.26,pad-shelf-north=2.80,pad-trail=5.72
LEG end n=5 at=(3.93, 0.35, 25.50) yaw=-0.152 reached=true frames=6 turn_frames=4 worst_off=1.34 dodges=0 gaps=pad-shelf-south=3.26,pad-shelf-north=2.80,pad-trail=5.65
NORTH_WALK line_end_z=22.33 trail_gap=2.80 round=true seat=true launches=0 min_gap=2.80 pos=(4.0, 0.0, 25.0)
LEG end n=6 at=(3.99, 0.35, 25.56) yaw=-1.845 reached=true frames=2 turn_frames=2 worst_off=1.79 dodges=0 gaps=pad-shelf-south=3.26,pad-shelf-north=2.80,pad-trail=5.65
NORTH_SEAT at=(4.0, 0.0, 26.0) off=0.26 floor=true
NORTH_GRIP caught=true top=3.19 feet=3.21 frames_on_top=98 launches=0 grab=0
QA qa_north_walk: 16 check(s), 0 failure(s), 15 s
```

`worst_off` is the heading error at the frame the leg entered the waypoint loop,
before the turn. It is not walked: `turn_frames` counts the frames spent turning
with `forward` released, and no leg needed a dodge after the change.

The corridor the walk keeps is **2.80 m** at its closest to the north pad
(1.78 m outside the 1.02 m trigger) and 3.26 m to the south pad, well above the
1.35 m floor this piece set for itself.

## Runs

Quiet, alone, three in a row, and one under eight busy loops: see
`docs/iterations/174-north-walk.md` for the table and the two full suites.

## What this does not prove

- The 11.43 red was **not reproduced**. The cause is read from the failing log
  and the code, and the change removes the mechanism, but no run in this pass
  showed the old drift again, so the causal link is an argument from evidence,
  not a caught red.
- No hands, no child, no gamepad and no touch play.
- No frame timing and no export: this is a probe change only.
