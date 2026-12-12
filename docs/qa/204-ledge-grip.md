# 204 — `ledge_grip` is stable, and the walk-in is real

Entry `ledge_grip` (`godot/tools/qa/qa_ledge_beat.gd`, suite line
`ledge_grip|tools/qa/qa_ledge_beat.gd`). Fixed in the probes only; no game file
was touched. Suite run `godot/build/qa/204-suite` on commit `a8e117d`:
**SUITE PASSED, 68 entries, 3,094 pass-lines, 0 fail-lines, `tree=clean`,
`exit=0`** (the runner's own `suite-summary.txt` is in that folder).

## What the saved logs said

| Log | Walk in ends | Walk time | Phase-1 jump | Result |
|---|---|---|---|---|
| `build/qa/201-suite/ledge_grip.log` (red) | `(4.0, 2.0, 25.0)`, `left=0.06` | `ms=10476` | peak **4.96**, `paid=true` | 15 checks, 3 failures |
| `build/qa/200-suite/ledge_grip.log` (green) | `(4.0, 0.0, 26.0)`, `left=0.57` | `ms=8836` | peak **2.10** | 15 checks, 0 failures |
| `build/qa/201-suite2/ledge_grip.log` (green) | `(4.0, 0.0, 26.0)`, `left=0.57` | `ms=8837` | peak **2.10** | 15 checks, 0 failures |

The logs hold no per-frame positions, so the entry was re-run with the walk
traced (`STARLIGHT_QA_WALK_LOG=1`, a temporary print in `_walk_to`, since
removed). Those runs are in `build/qa/p204-trace/` (gitignored).

## Reproduction

Before any change, on `8a42ba9`:

- **Alone, six runs: 6 green**, `ms=8831…8834`, walk end `(4.0, 0.0, 26.0)`.
- **With four busy loops on this machine: 3 red of 3**, `ms=10483 / 10483 /
  10478`, walk end `(4.0, 2.0, 25.0)`, `left=0.06`, phase-1 peak 4.96,
  `paid=true`. Same numbers as the red suite log, so this is the same fault and
  it is load, not chance.

So the entry is stable on an idle machine and red on a busy one. The first suite
run after a build is a busy one: Godot is writing its `.uid` sidecars at the
same time.

## What actually happens (`build/qa/p204-trace/load7.log`)

1. The walk to the second waypoint leaves the worn way: `WALK t=20
   pos=(4.801, 0.382, 33.230)`, then `t=60 pos=(8.292, 0.380, 32.370)` — 4 m
   east of the line, with `stuck` climbing and a dodge taken.
2. That line runs over `pad-trail`, the leaf pad at `(9.2, 28.4)`:
   `WALK t=100 pos=(8.047, 1.877, 29.036) floor=false vel=(-5.5, 9.000, -1.09)`
   — `vel_y 9.0` is a pad launch, not the 7.4 of a jump — and the walk ends
   airborne at `y=4.28`.
3. The seat leg starts in the air from `y=4.07`, and the child reaches the
   shelf lip while still falling, so the grab (which is on during the walk-in)
   catches her: `WALK_END pos=(4.2, 1.870524, 25.35) floor=false grab=1`. That
   point is `LedgeShelf.hang_point()` — `(x, top - 1.32, z + 1.35)` — so the
   "2 m up" is the hang, not a lift by the world.
4. Phase 1 then reads `pos=(4.2, 1.879, 25.344) grab=2`: the pull-up finishes,
   she stands on the **3.19 m** top, and the "verb off" jump starts from **3.21**.
   `3.21 + 1.75 = 4.96`, which is the peak in the red log. From up there the
   ledge stone is inside its radius, so it pays.

The green runs of 200 and 201 did the same detour and the same pad launch; they
only landed on the ground instead of on the lip. **Neither colour was walking
in along the worn stones.**

## Why the walk leaves the line (`build/qa/p204-trace/loadturn.log`)

`_turn_to` injected mouse motion and then read `explorer.rotation.y` on the next
physics frame. The injected event reaches Explorer's `_input` zero to two frames
later, so the loop measured an angle its own event had not reached and injected
the same error again:

```
TURN i=0 diff=-1.619 before=0.000 after=-2.078 moved=-2.078
TURN i=1 diff=0.459  before=-2.078 after=-2.429 moved=-0.351
TURN i=2 diff=0.810  before=-2.429 after=1.754  moved=-2.100
```

The same first three lines are in the saved green suite logs
(`TURN_INJECTION current=0.000 want=-1.619`, then `-2.078`, then `-2.429`), so
the overshoot was there in green runs too; a busy machine only makes it worse.
With a large first error the 16 bounded steps never converged, `_turn_to`
returned on a wrong heading, and `_walk_to` walked the error out until its dodge
logic took over.

## The fix (probes only)

`godot/tools/qa/qa_base.gd`:

- `_await_settled(read, before, frames)`: wait, bounded, for the angle to move
  **and then hold** before it is measured again. Frame-bounded, never a clock.
- `_turn_to`: one step through the real injected mouse chain (the chain is still
  exercised), that settle wait, then the heading is closed exactly through
  `Explorer._look()` — the function the mouse handler itself calls — divided by
  the live comfort sensitivity. Counted and printed as `TURN_CLOSURES`.
- `_pitch_to`: the same settle wait for its injected step.

`godot/tools/qa/qa_ledge_beat.gd`:

- The walk-in now has to end **standing on the ground at the foot of the shelf**:
  `walk_grounded and walk_grab == 0 and |y - ground| < 0.6`. Flat distance
  alone is what let a hang read as an arrival. Checks 15 → 16.
- It prints `y`, `ground_y`, `floor` and `grab` in `LEDGE walked`, and the height
  the phase-1 jump starts from in `LEDGE disabled from=…`.

No bar was moved: the arrival test got stricter, no bound was widened, no frame
skipped, no entry removed or skipped. Game code is untouched — nothing after the
fix is a different game.

## Numbers after the fix

- **Alone, six runs: 6 green**, 16 checks, 0 failures, `ms=2045 / 2047 / 2044 /
  2054 / 2012 / 2047`, every one `end=(4.0, 0.0, 26.0) y=0.35 ground_y=0.32
  floor=true grab=0 left=0.43`.
- **With the same four busy loops that gave 3 red of 3: 3 green of 3**,
  `ms=2043 / 2047 / 2044`, identical end and same 16/0 each.
- Two more green runs on the final tree (`close0`, `final1`): 16/0,
  `LEDGE disabled from=0.35 peak=2.09 state=0 paid=false`.
- Walk trace after the fix: `x` stays 4.07-4.16 down the worn way, `z` 32.2 →
  26.1, `floor=true` the whole way, `dodges=0`, no pad launch. The walk-in is
  **2051 ms** where it used to be 8836 ms, because it is now a straight walk and
  not a detour, a pad ride and a climb.
- Turn cost in the suite entry: `QA_TURN_INJECTIONS=5` (was 445),
  `LOOK_FALLBACKS=0`, `TURN_CLOSURES=5`.

## Left alone

- Every game file, the three leaf pads at `(7.0, 24.0)`, `(7.0, 20.2)`,
  `(9.2, 28.4)`, the shelf's `can_grab`/`can_reach` windows, the jump, the pull-up
  and the stone's payout radius.
- 11.50's pack, `godot/build/windows-11.50-turn/` and every older folder and zip.
- `_walk_to`'s dodge and its dodge-jump, which other entries use. Only the turn
  it steers with changed.

## Not proven

- Nobody has played the Falls ledge since this change. The pull-up, the caption
  and the stone were checked headless only.
- Busy loops are a proxy for a busy machine, not a real one.
- The heading is now closed by `Explorer._look()` rather than by the injected
  event. The injected chain is still exercised once per turn and its gain is
  still measured at boot (`LOOK_GAIN per_px=0.004512 sensitivity=1.20`), but a
  turn no longer ends on whatever the event queue did.
- Every other suite entry walks with the new turn. The suite is green (3,094
  pass-lines against 3,093, the one extra line being the new check), but their
  individual times were not compared one by one to the 201 run.
