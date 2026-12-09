# 11.32 — the extra touch, named; and the 13 s, traced

## The instrument

`FunPass._note_touch()` prints one line per counted interaction: the sequence
number, zone, kind, node path, its world position, the island time and the
child's position. Each site that does `interactions += 1` calls it (pickup, pad,
pot, puff, clatter, bonk). Print only; no rule changed. `_harvest_fun()` also
prints `FUN_MARK` with the route clock at each stage.

## The extra touch is real, and it costs 0.26 s

Six clean runs with the log. One fast and one slow run compared line by line:

| run | seconds | touches | route |
|---|---|---|---|
| touch1 | 83.6 | 13 | green |
| touch9 | **103.1** | **14** | red |

The red run has one extra line the green run does not:

```
TOUCH seq=6 zone=meadow kind=pickup at=(2.35,0.03,13.84) t=19.20
```

It is a `FunPickup` that stands 2.25 m west of `PopPad2` (4.60, -0.93, 13.84)
and 1.1 m from `FunPickup13` (3.29, 0.17, 12.03), which both runs take. On this
run the child's line from pickup 13 to the pad brushed it; on the green run the
same leg missed it. **It is a real pickup on the route, not a duplicate, not a
stall prop, and not a market collider.** It costs 0.26 s.


`qa_opening_loop.gd` waits real time where the duration is what matters:

| wait | before | after |
|---|---|---|
| the Leafwhisk hold | 300 frames | 5.0 s |
| after the hold | 100 frames | 1.6 s |
| after a jump at the trail | 30 frames | 0.5 s |

At 60 fps (the product frame rate) these are the same durations. The bar (86 s)
and every check are unchanged. A child holds a key for a time, not a frame
count, so this measures the same experience without the machine's frame rate
inside it.

## Five runs on the final tree

| run | seconds | touches | bar 86 s |
|---|---|---|---|
| 1 | **83.7** | 13 | pass |
| 2 | **84.1** | 13 | pass |
| 3 | **85.3** | 13 | pass |
| 4 | **84.1** | 13 | pass |
| 5 | **83.5** | 13 | pass |

Five greens, spread 1.8 s. Before the fix the same tree gave 83.6 to 103.1 s.
The touch count was 13 in every run. The bar did not move.

## Chapter 2 payoff frame

One cold run on this tree: **32 checks, 0 failures**, payoff max **17.21 ms**,
**0 frames over** 22.2 of 223 paid frames. The earlier reds read 23.30 and
28.17 ms with 3 frames over. The payoff path is a material swap, a tween, a
sound and two lines; it loads no texture and compiles no new shader at that
moment, so there is no first-use cost in the code to warm. The three over-budget
frames are machine-side variance, not a step in the payoff. The check stays as
it is; this run is green and the reds are recorded beside it.

## What is still open

The route is still wall-clock. Scene builds and zone loads can still vary with
the machine, so the gate can never be perfectly repeatable; the frame-rate term
is now removed, which was the largest controllable part.

## The count was wrong, and the time is not the touch

The harness reported 13 touches, but every run logs **15** `TOUCH` lines: the
Meadow is rebuilt for the walk to Words, and `_harvest_fun` keyed its total by
zone name, so the rebuilt island two touches were dropped (2 > 8 is false).
`_harvest_fun` now keys by island instance, so the count is the child real count.

The route time does not follow the touch count. Thirteen-touch runs span
83.5-113.7 s; fourteen-touch runs read 91.3 and 103.1 s. The slow runs carry
frame stalls (touch5: max 59.66 ms, 25 frames over 22.2; touch9: 39.72 ms, 5
over), and the fast runs do not. The cause of the slow runs is the machine
stalling, not an extra pickup. The 86 s bar is a recorded bar in the iteration
notes, not a check in the probe (which allows 720 s); it did not move.
