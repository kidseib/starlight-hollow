# 162 — the leaf pad and the rising wind

Two new ways to move, both in Tallybrook Falls, both after the opening arc. No
movement constant changed: `WALK_SPEED`, `JUMP_SPEED`, `GLIDE_FALL`,
`GLIDE_CARRY` and the ledge heights are exactly as they were.

## What a child can do now

- **Land on a leaf pad and be thrown about 5 m up**, higher than any jump, with a
  squash-and-pop under her, a boing, a ring of leaf bits and a camera dip that
  rises back. Three pads stand in the Falls.
- **Glide into the wind column and climb** instead of sinking, up to a stone
  perch 6.38 m over the Falls floor that no jump, glide or pull-up reaches.

## The numbers, measured with the real body

| Thing | Value | Where |
|---|---|---|
| Pad launch speed | 12.6 m/s (a jump is 7.4) | `bounce_pad.gd` `LAUNCH_SPEED` |
| Pad rise, third person | **4.94 m** (0.35 → 5.29) | `qa_bounce_pad` |
| Pad rise, first person | **4.94 m** (0.26 → 5.20) | `qa_bounce_pad` |
| Time to the top | 0.82 s | `qa_bounce_pad` |
| Flight time | **1.65 s** | `qa_bounce_pad` |
| Landing | back on the pad's own ground, 0.35 vs 0.33 | `qa_bounce_pad` |
| Camera dip | **-0.176 m**, settles to 0.000 m | `qa_bounce_pad` |
| Shortcut onto the shelf | peak 5.31 m, lands **3.21 m** on a 3.19 m top, 40 frames | `qa_bounce_pad` |
| Wind lift speed | 1.8 m/s, accel 5.4 m/s² | `wind_column.gd` |
| Wind climb rate | **1.80 m/s** steady, after the 0.58 s ramp (the first second including the ramp reads 0.97-1.02) | `qa_wind_lift` |
| Wind cap | 6.99 m over the floor; she never went above it (0 frames) | `qa_wind_lift` |
| Ride height | 6.73 m from a 0.24 m base = **6.49 m up** | `qa_wind_lift` |
| Exit | release counted once, vertical speed **-0.83 m/s**, no burst | `qa_wind_lift` |
| Perch | top 6.62 m, **6.38 m over the floor**, no grab lip | `qa_wind_lift` |
| Ride ends on the perch | 6.60 / 6.61 vs 6.62 | `qa_wind_lift` |

The pad's launch is not cut by the jump button: `spring_air` holds the jump-cut
off until she lands, so a child who lets go of jump is not dropped early.

The wind is a new force on top of the glide, not a retune: while she holds the
glide inside the column the vertical speed moves toward the column's own 1.8 m/s
instead of `GLIDE_FALL`, and the air holds her over the column's axis so she
climbs in it. Outside `contains()` the lift is gone in the same frame and the
ordinary sink resumes.

## Probes

| Probe | Result |
|---|---|
| `qa_bounce_pad` | **31 checks, 0 failures** (third and first person, height, flight, landing, camera, rumble, one launch per flight, the shelf shortcut with the pull-up verb off) |
| `qa_wind_lift` | **25 checks, 0 failures** (third and first person, steady climb rate, cap, clean exit, perch landing, the wind sound) |

Both are in `tools/qa/run_suite.sh` as `bounce_pad` and `wind_lift`.

## Cost

`qa_162_cost`, at the Falls arrival stand, 120 frames a pass, two passes:

```
TOYS_COST on_ms=12.20 on_fps=82.0 off_ms=12.08 off_fps=82.8 cost_ms=0.12 floor_ms=22.22
```

**0.12 ms a frame** against a control run with the pads, column and perch hidden.
The 45 fps floor is 22.22 ms; the frame with the toys is 12.20 ms. The machine
was not slow at the time (82 fps on this stand).

## Stills

`docs/qa/162-move-toys/`

| File | What it shows |
|---|---|
| `162-01-pad-pop.png` | a leaf pad on the grass beside the stone shelf, from the side |
| `162-02-wind-column.png` | the column with its rings and rising leaves, and the perch beside it |
| `162-03-wind-ride-behind.png` | the child riding the wind from behind, 4.06 m up, in the column |

The ride still is a fixed camera at the chase camera's own offset (4 m behind,
1.8 m up), taken while `in_wind` was true and her vertical speed was 1.8 m/s. The
perch fills the right third of that frame.

## What is not proven

- **The full suite is red on this tree, and not because of the toys.** 62
  scripts, 59 pass, 3 fail: `ledge_grip` 3, `third_person` 6, `wind_lift` 2. The
  wind pair was a probe fault (a wall-clock window that still held the ramp) and
  is fixed. The other 9 are one cause: `pad-shelf-south` stands 0.95 m from the
  shelf's grab stand at (4.2, 25.4), inside the pad's 1.02 m trigger, so the walk
  in is launched onto the 3.19 m top and the pull-up is never reached. Moving
  the pad is a look change and was left for the owner.
- **No human, child, pad or touch play.** The pad button, keyboard and touch all
  reach the same actions (the pad needs no button; the wind needs the jump hold
  that the pad's A and the touch button already set), but nobody has played it.
- The pad still shows the pad, not the child on it.
- The perch is new stone in the Falls: it is the one high place the wind reaches,
  and it is visible from the arrival path, but it did not exist before this
  piece.
