# 165 — the shelf pad lands her on the shelf

The pad used to throw her **over** the shelf: 4.84 m up, crossing the east face
1.4 m above the top, so only "let go, then one step forward" put her down there.
A child who just let go landed on the grass. This piece makes the throw land her.

## What changed

**A lower, flatter throw.** `LAUNCH_SPEED` is **11.2 m/s** (was 12.6), so the arc
peaks **3.92 m** over the pad's ground instead of 4.94 m. A jump peaks 2.88 m, so
the pad still throws her a clear metre above any jump, and its flight is 1.48 s.

**The pad aims.** A shelf pad now carries one point, the stone top's centre, and
solves its own horizontal half from wherever it caught her feet: the flight time
is fixed by its own upward speed and the height it aims at, so the horizontal
speed is the distance to that point divided by that time. A pad with no aim (the
one on the trail) has no push and still bounces straight up.

**The arc carries itself.** The old throw was a single impulse and the ordinary
air drag ate it: measured, she launched at 3.61 m/s across and landed at the foot
of the rock (miss 3.47 m). While `spring_air` is true and the pad has a push, the
explorer holds the pad's own horizontal speed until she lands. It starts at the
launch, ends on the landing, is cleared on the landing, and is zero for a pad
with no aim, so a jump, a glide and the wind never see it.

No movement constant, camera value, the shelf, another stone, or the wind
changed. `git diff 769dfeb` touches `bounce_pad.gd`, `explorer.gd`,
`island_runtime.gd` (the two aims) and the two probes.

## The numbers, measured with the real body

Both shelf pads are fired by running onto them, and then **no control is touched
until she is down**.

| Thing | South pad | North pad | South, jump held |
|---|---|---|---|
| Launch speed | 11.2 m/s | 11.2 m/s | 11.2 m/s |
| Push solved from her feet | 3.61 m/s (fired 1.02 m out) | 2.99 m/s | 3.61 m/s |
| Peak | **4.19 m** | 4.17 m | 4.20 m |
| Rise from the floor | 3.92 m | 3.92 m | 3.92 m |
| Flight | 1.48 s | 1.48 s | 1.48 s |
| Landing | **3.21 m** on a 3.19 m top | **3.21 m** on a 3.19 m top | **3.21 m** |
| Distance from the top's centre | **0.32 m** | **0.28 m** | **0.32 m** |
| Descent at touchdown | **5.22 m/s** | 5.22 m/s | 5.22 m/s |
| Frames standing on the top | 40 of 40 | 40 of 40 | 40 of 40 |
| Pull-up used | **no (grab_state 0)** | no (grab_state 0) | no |

**A launch with no input lands her on the top: yes**, on both shelf pads, 0.32 m
and 0.28 m from the centre. The third column is the child who has already learned
to glide and holds the jump button through the flight: the pad's flight now
outranks the glide while it carries her, so she still lands on the top. Without
that guard, measured reasoning from the audit, the glide would have taken her
2.5 m past it. The landing is a soft drop: 5.22 m/s down is well
under the 7.0 m/s that the game treats as a hard land, so she gets the small dip
and the small rumble, not the slam.

The trail pad is unchanged in behaviour: 3.92 m up, 1.48 s, back on its own
ground.

## The pull-up still runs

The south pad stands at (7.0, 24.0), 2.80 m from the trail walk line and 3.13 m
from the grab stand at (4.2, 25.4); the north pad at (4.2, 21.65) is 3.75 m from
that stand. Neither trigger circle (1.02 m) touches the walk in. `ledge_grip` is
**15 checks, 0 failures** and `third_person` **44 checks, 0 failures** in both
suite runs, so the pull-up is reached and still teaches.

## Probes

| Probe | Result |
|---|---|
| `qa_bounce_pad` | **46 checks, 0 failures** (was 31; two no-input shelf landings, one holding jump, the miss distance, the soft landing, and the two view measurements on the trail pad) |
| `qa_165_pad_landing` | **4 checks, 0 failures** (mid-flight at 4.20 m with the shelf in frame, touchdown at 3.21 m) |
| `ledge_grip` | 15 checks, 0 failures |
| `third_person` | 44 checks, 0 failures |
| `qa_touch_arc` | 16 checks, 0 failures |

One probe bug was fixed on the way: `_measure_pad` compared the pad's absolute
launch count instead of the count for this flight, so measuring the same pad
twice read 2 instead of 1.

The rise bar in `qa_bounce_pad` moved from 4.0 m to **3.4 m** because the throw is
deliberately lower: the check's purpose is "far above a jump", and 3.92 m still
clears a 2.88 m jump by 1.04 m. No other check was relaxed.

## Stills

`docs/qa/165-pad-landing/`, 1920x1080, from the game's own camera 5.6 m out and
5.4 m up, looking along the arc:

| File | What it shows |
|---|---|
| `165-01-pad-flight.png` | mid-flight at 4.20 m, the stone shelf below her in the same frame |
| `165-02-pad-touchdown.png` | the frame her feet meet the top at 3.21 m |

## What is not proven

- **Nobody has played it.** No hands, no child, no pad, no touch screen.
- **The flight is not steerable.** Holding the pad's arc means a child cannot
  change direction mid-flight, and that was not judged by a person.
- **One camera, one flight.** The stills are one run each, not a session.
- The feel of 5.22 m/s as a "soft drop" is measured against the game's own hard
  threshold, not against a child's reaction.
