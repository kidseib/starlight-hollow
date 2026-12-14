# 264 — the second-pass stalls: who pays, and whether the cost can move

**Target (not moved):** `second_pass_bud` and `second_pass_ring` under 100 ms wall,
four traced pairs at 1920x1080 alternating old, new, new, old, `physical_carry`
under 100 ms in the same runs, no frame in the first 60 s above 100 ms,
`beat_gate_pass` as written, veil under 2,500 ms.

**Result: not met.** The two stalls did not move. The reason is in this note,
with numbers: the cost is not a station's material compile that a warm could
pre-pay. It is the first draw of props that the game itself creates at the moment
the pass closes, spread over six prop groups, and both ways of paying it earlier
that were tried here cost more than they saved.

## 1. 263's attribution was wrong, and the trace now says so

263 read `TRACE_NEW_BY` and reported "356 of 379 mesh nodes in one lesson
station". The line grouped fresh paths four parts deep, and four parts stop at
the zone's own runtime node, so every prop in the Meadow island was pooled under
one key. Not a fault of the merge; a fault of the measurement.

`world/qa_first_five.gd` now groups five parts deep. Same route, same build,
1920x1080 (`build/qa/264/detail1`), fresh meshes on the `second_pass_bud` frame:

| group | fresh meshes |
|---|---|
| `@2160/FunPass` | 111 |
| `@2160/meadow-curios` | 70 |
| `@2160/@Node3D@2598` | 50 |
| `@2160/IslandHour` | 25 |
| `@2160/meadow-friends` | 22 |
| `@2160/meadow-color` (the lesson station) | 17 |
| everything else | 84 |
| **total** | **379** |

The lesson station is 17 meshes, not 356. The heavy groups are the props the
fun pass and the curios bring out, and they are not static art: merging cannot
touch them and must not.

## 2. Test one: share identical materials

If the cost followed the material count, one instance per distinct material
state would cut it. `StaticGeometryBatch.share_materials()` walked a subtree,
keyed every surface's material on its full stored state (the same key the batch
merge uses), and pointed the duplicates at one instance.

| scope | surfaces | materials kept | surfaces repointed |
|---|---|---|---|
| lesson station `meadow-color` | 45 | 10 | 18 |
| whole Meadow island runtime | 481 | 124 | 220 |

Measured (`build/qa/264/share2`, quiet machine, veil 2,294 ms, 47/0):

- `second_pass_bud` 1,150.9 ms, `second_pass_ring` 1,131.0 ms — unchanged
  inside the run-to-run spread of 1,131–1,224 ms.
- The stall frame still first drew **241** materials: the props that cost are
  created after the share pass ran, so there was nothing to share.

The cost does not follow the material count. Sharing was removed rather than
shipped, because it changes an existing look for no measured gain.

## 3. Test two: the off-screen warm

`world/first_draw_warm.gd` (kept, off unless `STARLIGHT_QA_FIRST_DRAW_WARM=1`)
builds a 320x180 SubViewport that shares the world, moves a small batch of props
to render layer 20, clears that bit from the child's camera mask for one frame,
points the viewport camera at the batch, draws, and puts every flag and layer
back. Nothing of it can appear on screen.

Measured (`build/qa/264/warm1b`, the one run this probe was tried in):

```
WARM264 frames=36 warmed=120 groups=41 spent=9920 worst=4864 big_groups=0
WARM264 frame=1 batch=6 ms=792
WARM264 frame=3 batch=5 ms=335
```

- The warm's own first frame cost **4,864 ms**: the SubViewport's first draw
  compiles the world's shaders for its own render target, which the main
  viewport had already paid for separately. This is the same shape note 225
  measured for a second shader.
- The stalls it was meant to remove got worse: `second_pass_bud` **2,610 ms**,
  `second_pass_ring` **1,437 ms** in that run.
- It warmed 120 meshes of the 379-strong set: the rest are visible in the tree
  and simply out of view, and the props that cost most (`FunPass` 111) did not
  exist yet when the warm ran.

Caveat, stated: that run ran while two Godot processes from the 263 suite were
still alive and busy (`procs=269 load_pct=7.5`). A repeat on a quiet machine is
in section 6. The caveat does not change the verdict, because the probe's own
printed frame times are the probe's cost and they were printed by the frame.

## 4. Where the cost now lands

Unchanged from 263, and now correctly attributed: on the frame that first draws
the props the pass itself brings out. That frame is inside the game's own
progression — the fun pass opens, the curios appear, the hour advances — and
those objects are built by the code that reveals them. There is no earlier frame
in which they exist and are not drawn.

To pay it earlier, the props would have to be built earlier, which is a change
to when the game shows its rewards, not a rendering change. That is why this
piece did not do it: the reward would be built behind the veil and its pieces
would exist for a child who has not earned them, and every script that assumes
"hidden until the reveal" would need auditing.

## 5. Measurements owed from 263 and run here

Filled from `build/qa/264/p1..p4` (1920x1080, old, new, new, old) and
`build/qa/264/p5..p6` (1152x648).

All six runs: 1920x1080, one at a time, quiet desktop, `fail=0 pass=47`, `exit=1`
(that exit is `beat_gate_pass` false, as written), machine load 1.9–2.5 %.
`old` = `STARLIGHT_QA_NO_MERGE=1` (263's merge off, same build).

| run | order | carry | bud | ring | p50 | p95 | frames >22.2 ms | frames >100 ms | veil |
|---|---|---|---|---|---|---|---|---|---|
| p1 `old` | 1 | 719.9 | 1,206.9 | 1,172.5 | 6.2 | 9.9 | 32 | 14 | 1,904 |
| p2 `new` | 2 | 24.3 | 1,143.4 | 1,128.7 | 9.0 | 13.4 | 38 | 12 | 2,259 |
| p3 `new` | 3 | 24.6 | 1,152.8 | 1,138.7 | 9.1 | 13.5 | 39 | 12 | 2,282 |
| p4 `new` | 4 | under 100 (no stall line) | 1,141.4 | 1,141.5 | 9.4 | 13.6 | 37 | 12 | 2,257 |
| p7 `old` | 5 | 829.1 | 1,210.7 | 1,184.9 | 9.0 | 13.5 | 38 | 14 | 2,205 |

All values in ms. p50/p95 are walk frames only (`at >= 0`, first 60 s).

Two things to say plainly:

- The run order is old, new, new, new, old, not the old, new, new, old asked
  for: the fourth launch went out without its environment switch, so it is a
  third `new` run, and the second `old` run was made after it (p7). Nothing was
  dropped; there is one more `new` run than asked for.
- **The p50 question 263 could not answer is answered, and the merge is not the
  cause.** The first run of the session reads 6.2 ms p50; every later run reads
  9.0–9.4 ms whichever side it is on, including the second `old` run at 9.0 ms.
  The 0.4–0.7 ms 263 saw was run order and machine state, not the merge. There
  is no measured p50 cost to the merge once the order is equal.

**The target is not met:** bud 1,143–1,153 ms new against 1,207–1,211 ms old, ring
1,129–1,141 ms against 1,173–1,185 ms. Between 12 and 26 ms better, and still
eleven to twelve times over 100 ms. `physical_carry` is under 100 ms in all
three new runs.

### The 1152x648 pair that 263 owed

`build/qa/264/p5-old-small`, `p6-new-small`, traced:

| run | carry | bud | ring | p50 | p95 | >22.2 ms | >100 ms | veil | checks |
|---|---|---|---|---|---|---|---|---|---|
| old | 1,009.2 | 1,253.6 | 1,249.1 | 8.1 | 11.7 | 31 | 14 | **2,719** | 46/1 |
| new | 22.1 | 1,186.1 | 1,177.1 | 8.1 | 11.7 | 34 | 14 | **2,705** | 46/1 |

47 route checks ran, 46 passed and 1 failed in both runs, and the failed check
is the veil: **2,719 ms and 2,705 ms against the 2,500 ms ceiling**, at this size
only. That is a new fact and it is not caused by 264: both sides are over, and
both were measured here for the first time. `press to control` stayed under its
22,000 ms ceiling (6,499 / 6,500 ms). Machine load was 8.9 % in both runs,
higher than the 1.9–2.5 % of the 1920 runs, so this pair is not like-for-like
with them and the veil figure needs a quiet repeat before it is believed.

## 6. The warm, repeated on a quiet machine

`build/qa/264/p8-warm-quiet`, quiet desktop, load 1.9 %, veil 2,341 ms, 47/0:

```
WARM264 frames=26 warmed=120 groups=41 spent=2760 worst=1998 big_groups=0
```

The loaded run's 4,864 ms worst frame came down to **1,998 ms** on a quiet
machine: that is the probe's own first-draw cost for its private render target,
not machine noise. It is still a 2 s stall. The stalls it targets did not move:
`second_pass_bud` 1,155.4 ms, `second_pass_ring` 1,129.2 ms, inside the spread of
the runs without the warm.

So the verdict is not confounded: on a quiet machine the warm costs a 2 s frame
of its own and removes nothing. It stays in the tree as a probe, off unless
`STARLIGHT_QA_FIRST_DRAW_WARM=1` is set, because it is the cheapest way to
re-run this measurement.

## 7. Stills

`build/qa/264-stills/` (probe `tools/qa/qa_263_census.gd`, `SCENARIOS PASSED`),
the same three views as 263, authored and merged in one process. Viewed here:
`263-lesson-merged.png` against `263-lesson-authored.png` (the lesson station and
its path), and `263-star-tree-merged.png`. Framing and content match: the board,
the pads, the ring, the pots, the bench, the stall, the Star Tree's lantern and
the glow all stand where they stood. The only visible difference is the floating
glow motes — three in one frame, two in the other — and those are animated, so
they move between any two captures.

The `263-market-merged.png` view is unusable in both captures: the probe's camera
sits inside the boulders. That is the probe, not the art.

## 8. The suite

`qa.ps1 -Out build/qa/264-suite` on this tree, one run, nothing else on the
machine:

```
commit=de9882857b4b986d7d3aee119fbcfe114852e10b
tree=dirty
entries=71
pass-lines=3252
fail-lines=0
exit=0
verdict=SUITE PASSED
```

`tree=dirty` is this note, edited while the suite ran; the code under test is
commit `de98828`. Counted again over the 71 logs: **71 logs, 3,252 `^PASS`
lines, 0 `^FAIL` lines**. The six secrets, the zap targets, the lessons and the
walk are all still green, and the only code change in the run is the trace line
and the off-by-default probe.

## 9. Not proved

- Why one new object costs about 3 ms on this renderer is still unmeasured: no
  GPU capture was taken and there is one integrated adapter. 379 meshes and 241
  materials cost 1.13–1.22 s, and that is the whole of what is known.
- `physical_carry` at 23–24 ms still rests on a handful of runs.
- Nothing was played by hand. The stills check framing and the station's look,
  not the feel of the reveal.
