# 165 — the shelf pad lands her on the shelf

The pad threw her over the shelf. 4.84 m up, crossing the east face 1.4 m above
the top: a child who just let go landed on the grass past the rock, and only
"let go then one step forward" reached the top. That reads as a mistake, not a
shortcut.

## The cause, measured

Two things were wrong, and the second only showed up after the first was fixed.

1. The throw was too high and too vertical. `LAUNCH_SPEED` 12.6 m/s peaks 4.94 m.
   It is now **11.2 m/s**, which peaks **3.92 m** — a metre above any jump, and
   flat enough to come down on the 3.19 m top.
2. A launch is one impulse and the ordinary air drag ate the horizontal half.
   With a solved 3.61 m/s push she still landed at the foot of the rock
   (**miss 3.47 m**). The arc now carries its own speed for the whole flight,
   only while `spring_air` and only for a pad with an aim.

## The shape

A shelf pad holds one point, the stone top's centre. It solves its horizontal
speed from **wherever it caught her feet**: the flight time is fixed by its own
upward speed and the height it aims at, so the speed is the distance divided by
that time. A child caught 1.02 m off the centre is pushed a little harder and
still lands on the centre. The trail pad has no aim, no push and no carry.

The pad's flight also outranks the glide while it lasts: a child who has learned
to hold the jump button would otherwise glide out of the arc and past the shelf.
That is one guard on the glide branch, the same shape as the existing jump-cut
guard, and it is the pad's throw, not a movement retune.

## Measured

Three flights, no steering after the launch, both shelf pads:

| | South | North | South, jump held |
|---|---|---|---|
| Peak | 4.19 m | 4.17 m | 4.20 m |
| Landed on | 3.21 m of 3.19 m | 3.21 m | 3.21 m |
| From the top's centre | **0.32 m** | **0.28 m** | **0.32 m** |
| Descent | 5.22 m/s (soft) | 5.22 m/s | 5.22 m/s |
| Frames on top | 40/40 | 40/40 | 40/40 |
| Pull-up | no | no | no |

`qa_bounce_pad` **46 checks, 0 failures** (was 31). `qa_165_pad_landing` 4/0 with
two stills. The trail pad still measures 3.92 m of rise and lands on its own
ground, so the plain bounce is unchanged in kind.

## The pull-up still runs

The pads sit off the trail walk and clear of the grab stand at (4.2, 25.4).
`ledge_grip` 15/0 and `third_person` 44/0 in both suite runs.

## Not verified

No hands, no child, no pad, no touch screen. The flight is not steerable and that
was not judged by a person. The stills are one run each.

## Working note

A second session was editing the same working tree during this piece, so the
work was done in the git worktree `.worktrees/165-pad` on branch
`165-pad-landing`, and the main tree was left alone.
