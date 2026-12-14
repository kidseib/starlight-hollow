# 267 — the reveal's second: not the view, not the world, not the time

**Target (not moved):** `second_pass_bud` and `second_pass_ring` under 100 ms wall,
no frame in the first 60 s above 100 ms, `physical_carry` under 100 ms,
`beat_gate_pass` and its 22.2 ms / 1 bar as written, the 2,500 ms veil.

**Answer: the cost is cheap from a probe camera.** Stand a body on the bud reveal
spot two seconds after control, turn it to the same view, and the frame that first
draws it costs **8 ms**. The child's own arrival at that spot costs
**987–1,015 ms** (266). So the second is not "this view has never been drawn".
It is something the **walk** brings with it, and no rendering change tested so
far touches it.

## 1. The probe table

Probe `tools/qa/qa_267_first_look.gd`, one run each, 1920x1080, same Meadow, the
body put on the route's own second-pass stand `(3.8, 7.8)` and aimed at the
golden bud `(0.0, 16.1, 4.0)`.

| phase | what is measured | run look2 | run look3 | run look4 |
|---|---|---|---|---|
| settled | a frame with the eye still facing the spawn heading | 8 | 7 | 7 |
| **first_look** | the first frame that draws the bud view, in the world the game booted | **8** | **9** | **8** |
| second_look | the next frame | 10 | 10 | 9 |
| third_look | the next frame | 11 | 11 | 10 |
| cached_look | the first frame after a 0.4 s pause, same view | **652** | **653** | **649** |
| **rebuilt_first_look** | after `game._travel("meadow")` rebuilds the world, 1.4 s later | **70** | **9** | **8** |
| rebuilt_second_look | the next frame | 72 | 10 | 9 |
| waited_first_look | after 15 s of standing in the rebuilt world, still facing away | — | 69 | 8 |

All values in ms. Nothing in that table is a second. Every phase is a first look
at the same view from the same place, in the same world, after the same rebuild,
and after the same elapsed game time as the walk. The child's version of the
same moment costs 987–1,015 ms.

Two readings fall out, and both matter:

- **The view is not the owner.** A first look at the reveal view is 8 ms. Ten
  other pieces have been cutting geometry out of that frame; geometry was never
  the problem.
- **The walk is the difference.** The probe differs from the route in one way
  that no measurement here separates yet: the probe's body did not walk. It did
  not take the fun pass's pickups, did not solve the lesson, did not light the
  practice ring, did not speak its lines, and did not write a save before the
  reload. The second belongs to that state, not to the draw.

The 0.4 s frame at ~650 ms, three runs of three, is its own puzzle: a stationary
camera, no new view, and a 650 ms frame. The 20 s watch in phase 4 printed **no
frame over 100 ms**, so it is not periodic; it happens on the frame right after
the pause, which in this game is the shape of a voice or caption hand-off.

## 2. Job 2 was not run, and here is why

The brief asked for a variant that makes the six groups visible from the start so
the camera picks them up one at a time. §1 removes its premise: the groups'
first draw is 8 ms when the camera comes to them without the walk. Spreading
their first draws over the approach would spread 8 ms of work, and the second
would stay where it is. The switch exists in the tree
(`STARLIGHT_QA_REVEAL_ALL_VISIBLE=1`, `island_runtime._qa_reveal_all()`, off in
play, prints how many hidden children it showed) so the run can be made in a
later piece, but it was not spent here: the finding above says it cannot move a
cost that is not in the draw. **Nothing new was shipped to the game.**

## 3. What this means for the target

`second_pass_bud` and `second_pass_ring` stay where 266 left them: **987–1,015 ms**
and **978–1,175 ms** across the runs. The target is not met, and this piece says
plainly why another geometry piece would not meet it: the frame's cost is not in
the geometry it draws, and the probe proves it by drawing the same geometry for
8 ms.

## 4. The suite

`qa.ps1 -Out build/qa/267-suite` on this tree, one run, nothing else on the
machine:

```
commit=12ac6e200a7a3fb29939702369cea55036deac66
tree=clean
entries=71
pass-lines=3252
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Counted again over the 71 logs: **71 logs, 3,252 `^PASS` lines, 0 `^FAIL`
lines**. 267 changed no game behaviour: a probe and a switch that is off in play.

## 5. Not proved

- Which part of the walk's state owns the second. Candidates that fit: the voice
  and caption hand-off (the 650 ms frame sits on that shape), the save write
  before the reload, the taken pickups and the solved lesson's own effects, or
  the HUD state at that moment.
- Whether the 650 ms pause frame is the same cost in miniature. It is the only
  other expensive frame measured from a camera that was not walking.
- The six group stills and the three standard stills were not taken; the probe
  runs took no captures.

## 6. The honest options for a player

If the second cannot be removed — and this piece moves the question from "what
are we drawing" to "what has the walk made", which is a different and slower
fight — then there are two honest ways to keep it from a child:

1. **Cover it.** Put a short authored beat on the reveal frame: the bud's own
   light swells and the caption lands while the frame is busy. The stall stays,
   the child sees intent instead of a freeze. Cost to the look: the reveal gains
   a beat that was not authored. Cost to the first minute: none, it is the same
   frame.
2. **Move the frame.** Start the child already looking at the view when the
   screen is covered — at the reload transition the screen is the loading cover,
   so the child never sees the stall. Cost to the look: none. Cost to the first
   minute: the reveal becomes part of the load, and the child loses the beat
   where the bud comes into view as they walk.
