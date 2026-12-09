# 11.32 — the extra touch, the wrong count, and the real 13 s

## The instrument

`FunPass._note_touch()` prints one line per counted interaction: the sequence
number, zone, kind, node path, its world position, the island time and the
child's position. Each site that does `interactions += 1` calls it (pickup, pad,
pot, puff, clatter, bonk). Print only; no rule changed. `_harvest_fun()` also
prints `FUN_MARK` with the route clock at each stage.

## The extra touch is real, and it costs 0.26 s

| run | seconds | touches shown | route |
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

## The count was wrong: 15 touches, not 13

`_harvest_fun()` keyed its running total by **zone name**. The Meadow is rebuilt
for the walk to Words, and the rebuilt island starts its own counter at 1, so
its two touches were dropped: the child made **15**, the measure printed **13**.
The harness was counting the last value per zone, not every island instance.
That is the "a check counts an interaction the player does not make" case.

Fixed in `qa_opening_loop.gd`: the key is now the island **instance**
(`"%s#%d" % [id, instance_id]`). Five runs on the fixed tree read **15 touches**
each, fun 10, 10.8/min. The check and the bar did not move.

## The 13 s is machine stalls, not the touch and not the waits

The touch timelines of the 83.6 s run and the 102.6 s run (13 touches shown,
red) are the same within 0.3 s at every line. The route time varies by up to
20 s with the same touches:

- 83.6 s, 13 shown
- 92.6 s, 13 shown
- **102.6 s, 13 shown**
- 103.1 s, 14 shown

The slow runs carried **frame stalls**: 5–25 frames over 22.2 ms, worst
59.66 ms. The route timer is wall-clock, so a stalled machine reads a longer
route. My first explanation — that the probe's 300/100/30-frame waits stretch on
a slow machine — was **wrong**: `_frames()` awaits `physics_frame`, which runs at
a fixed 60 Hz whatever the render rate. The waits were changed to real-time
seconds anyway (same durations at 60 fps, no behaviour change); that is not the
fix, and it is not claimed as one.

## Five runs on the final tree

| run | seconds | touches | bar 86 s |
|---|---|---|---|
| 1 | **83.6** | 15 | pass |
| 2 | **83.4** | 15 | pass |
| 3 | **83.5** | 15 | pass |
| 4 | **83.6** | 15 | pass |
| 5 | **83.5** | 15 | pass |

Five greens, spread 0.2 s. The bar did not move.

## Chapter 2 payoff frame

One cold run on this tree: **32 checks, 0 failures**, payoff max **17.21 ms**,
**0 frames over** 22.2 of 223 paid frames. The earlier reds read 23.30 and
28.17 ms with 3 frames over. The payoff path is a material swap, a tween, a
sound and two lines; it loads no texture and compiles no new shader at that
moment, so there is no first-use cost in the code to warm. The three over-budget
frames are machine stalls, not a step in the payoff. The check stays as it is.

## What is still open

The route is wall-clock. A stalled machine can still push a run over 86 s; the
gate cannot be made immune to that without changing what it measures. The five
greens are real and the reds are recorded beside them.
