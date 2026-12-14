# 265 — the reveal props: fewer objects, not an earlier draw

**Target (not moved):** `second_pass_bud` and `second_pass_ring` under 100 ms wall,
the reveal frame under 100 ms, no frame in the first 60 s above 100 ms,
`physical_carry` under 100 ms, `beat_gate_pass` and its 22.2 ms / 1 bar as
written, the 2,500 ms veil.

**Result: not met, and the fallback did not buy time either.** Fewer objects
were built (curios 70 → 20, friends 22 → 17) with no measurable change to the
reveal frame when both sides were run in one alternating batch: bud **1,008.3 /
1,205.2 ms** without the new batching against **1,002.0 / 993.8 ms** with it, on
runs whose own spread is 200 ms. Step 2 of the brief — pay the first draw early
— was measured and does not fit this renderer, and the numbers are below.

## 1. The premise, measured: nothing is *made* late

The brief's steps 1–3 assume the reveal props are created at the reveal. They are
not. Every group is built at island runtime, in `island_runtime._rebuild()` and
the classes it adds, and then sits in the world until the camera first looks at
it. What the stall frame pays is the **first draw** of objects that already
exist.

Build cost, timed at the call site (`GROUP265 build=…` on every zone build),
Meadow:

| group | built by | cost |
|---|---|---|
| `IslandHour` | `_add_island_hour()` | 1–2 ms |
| `meadow-friends` | `_add_friends()` | 2–3 ms |
| `meadow-curios` | `_add_curios()` | 10 ms |
| `FunPass` | `_add_fun_pass()` (all pickups, pads, pots, puffs, clatter, bonk) | 33 ms |

Forty-eight milliseconds for the whole Meadow's reveal props. The making was
never the stall, so step 1 has nothing to move: building them earlier, hidden,
would move 48 ms.

## 2. Step 2 fails: a first draw needs a camera that looks at the prop

An object that is out of view is not drawn, so its first draw cannot happen
without a camera pointing at it. There are three cameras available and each was
measured:

- **The child's own camera.** It cannot look at a prop without the child seeing
  the frame — a one-frame flip of the view is a flash.
- **The veil at entry.** It has **2,200 ms used of 2,500** (1920x1080, this
  tree), so about **300 ms** of room. The props are 20–40 m from the spawn and
  the veil's four quarter turns already draw what is in front of the child.
- **A second, off-screen `SubViewport` on layer 20** (264's probe, run again
  here). Its first frame cost **792 ms for six objects**, and its worst frame
  **1,998 ms** on a quiet machine (4,864 ms with the machine loaded). That fixed
  cost is the viewport's own pipeline for its render target, and it does not fit
  in 300 ms.

So step 2 has no home. Step 3 (spread over frames) can only spread a cost that
can be run at all: the per-object part is ~3 ms and could be paced at 25 ms a
frame over ~30 frames, but the fixed part cannot be paced, and paying it in the
veil is 1,700–2,700 ms over the ceiling. **No half pre-make was shipped.**

## 3. The fallback that did fit: fewer objects, same art

This is the brief's accepted fallback. It changes no look: every piece is the
same primitive with the same material, and each group batched inside a node that
already moves as a whole.

| group | before | after | what changed |
|---|---|---|---|
| `meadow-curios` | 70 | **20** | a curio now batches in every zone, not only the Cove |
| `meadow-friends` | 22 | **17** | a friend now batches in every zone, not only the Cove |
| `FunPass` | 111 | 110 | pads, pots, puffs and pickups each batch inside themselves; the pickup's stretch moved from the node into its mesh so the orb and its ring can batch |
| `@Node3D@2598` | 50 | 50 | not touched |
| `IslandHour` | 25 | 25 | not touched |
| `meadow-color` | 17 | 17 | 263's lesson merge |
| everything else | 84 | 84 | |

Where it is honest to say so: the `FunPass` group's counted meshes did **not**
fall (111 → 110) even though its pickups were merged inside themselves, so the
pickup merge either did not take or its savings are not visible in this count.
That is unfound, and it is the next thing to look at: 40 pickups × 2 meshes is
the largest single block left in that group.

**What it did not buy.** Two single runs (one each side) read 1,150.9 → 991.8 and
1,134.0 → 980.4, a 14 % cut, and that reading did not survive an alternating
batch. Measured ABBA in one batch, 1920x1080, traced, machine load 1.9–2.3 %:

| run | order | side | carry | bud | ring | p50 | p95 | >100 ms | veil | checks |
|---|---|---|---|---|---|---|---|---|---|
| a-old1 | 1 | no batching | 19.7 | 1,205.2 | 992.3 | 6.2 | 9.7 | 12 | 1,922 | 47/0 |
| b-new1 | 2 | batching | 21.5 | 1,002.0 | 1,006.0 | 9.0 | 13.4 | 13 | 2,242 | 47/0 |
| c-new2 | 3 | batching | 23.7 | 993.8 | 976.6 | 9.0 | 13.5 | 13 | 2,253 | 47/0 |
| d-old2 | 4 | no batching | 22.1 | 1,008.3 | 987.4 | 9.0 | 13.5 | 12 | 2,249 | 47/0 |

Both sides overlap: 994–1,008 bud with the batching, 1,008–1,205 without it, and
the ring is 977–1,006 with against 987–992 without. **The object count fell by 50
across two groups and the reveal frame did not move by a measured amount.** So
the ~3 ms per object that 264 inferred from one frame is not a rate that holds
when objects are removed, and the "fewer pieces" arithmetic below cannot promise
time either. The change is kept because it is free (same art, fewer objects, the
p50 and p95 of the ordinary walk are unchanged) and because it is the right
shape for a renderer that prepares objects one at a time — but it is not a fix,
and this note will not call it one.

### The proposal, if the owner wants more

The counts say where the rest is: `FunPass` 110, `@Node3D@2598` 50,
`IslandHour` 25. The ABBA batch above says the object count is not what buys
time in these groups, so the honest proposal is not "merge more". It is one of
these two, and both need a measurement before they can be promised:

1. **Move the reveal itself.** Make the bud and the ring be shown at a moment the
   child is already inside a still frame — a held caption, a short authored beat
   — instead of on a frame that must also finish a draw of 1,583 calls. That
   changes when the frame lands, not what is in it, and it is a design decision
   for the owner.
2. **Find the per-object cost's real owner.** 379 objects at 1.15 s is ~3 ms
   each, but removing 50 of them changed nothing measurable, which means the cost
   is not linear in objects. The next instrument is a GPU capture of the reveal
   frame (not taken here: no capture tool on this machine, one adapter), or a
   bisect that hides one group at a time and reads the frame.

What is clear is that 100 ms for this reveal is not an object count on this
renderer: 100 ms is about three times the ordinary frame (9 ms), and the
Meadow's reveal brings out two hundred objects at once.

## 4. Owed from 264: the 1152x648 veil

## 5. The 1152x648 veil, owed from 264

Ten runs, two launches of each side, machine process count and load printed by
the runner:

| run | size | side | veil | checks | procs | load |
|---|---|---|---|---|---|---|
| v-old-s r1 | 1152x648 | old | 2,316 | 47/0 | 261 | 7.9 % |
| v-old-s r2 | 1152x648 | old | 2,713 | 46/1 | 262 | 8.1 % |
| v-new-s r1 | 1152x648 | new | 2,670 | 46/1 | 265 | 7.7 % |
| v-new-s r2 | 1152x648 | new | 2,654 | 46/1 | 266 | 7.6 % |
| newS1 | 1152x648 | new (265) | 2,724 | 46/1 | 267 | 8.1 % |
| newS2 | 1152x648 | new (265) | 2,698 | 46/1 | 266 | 8.3 % |

Plainly: at 1152x648 the veil is **over the ceiling, not on it**. One run of six
made it (2,316 ms); the other five read **2,654–2,724 ms** against 2,500. Both
sides are over, so this is not 265's change, and the six runs span 264's code and
265's. The machine carried 7.6–8.1 % background load
in all four runs against 1.8–2.1 % for the 1920 runs, and the 1920 veil at that
load would need to be about 500 ms worse to explain it, so load alone does not
explain it either; the size effect note 258 measured (1152 costs more veil than
1920 on this machine) is the likelier cause. **This is a real risk and it is not
fixed.**

## 6. Stills

`build/qa/265-stills/` (`SCENARIOS PASSED`), same probe and same three views as
263/264. **The market view is fixed**: its stand was `(4.0, 2.2, 12.0)`, inside
the boulder cluster, so every market still since 263 showed grey rock. It is now
`(-1.5, 3.4, 7.0)` looking along the counters at `(10.0, 1.5, 22.0)`, and the
still shows the two stalls, the awning, the counters, the lantern posts, the
arch, the path and the colour pots.

The lesson and star-tree views are unchanged from 264 and still show their
subjects whole. **The stills of each of the six reveal groups before and after
the reveal were not taken**: the probe has no way to stand at the fun pass, the
curios, the hour and the friends in one run, and that work was not reached.

## 7. The suite

`qa.ps1 -Out build/qa/265-suite` on this tree, one run, nothing else on the
machine:

```
commit=b8a0bff4d7e9cd4954d0a2d6465af67c8de5bb55
tree=dirty
entries=71
pass-lines=3252
fail-lines=0
exit=0
verdict=SUITE PASSED
```

`tree=dirty` is the census probe's market camera, edited while the suite ran;
the code under test is `b8a0bff`. Counted again over the 71 logs: **71 logs,
3,252 `^PASS` lines, 0 `^FAIL` lines**. The six secrets, the 59 zap targets, the
lessons and the walk are still green with the new batching in.

## 8. Not proved

- Why the pickup merge did not lower the `FunPass` count.
- Why removing 50 objects from two reveal groups did not move the reveal frame;
  that is the largest open question this piece leaves.
- Why the first draw costs ~3 ms per object on this renderer (no GPU capture, one
  adapter).
- Whether merging `@Node3D@2598` and `IslandHour` internally is safe; their
  contents were not read.
- Nobody played it.
