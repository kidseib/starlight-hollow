# 263 — the first look still freezes: what merging can and cannot take

Work toward 11.57. **No build was cut.** `godot/VERSION` and `godot/project.godot`
still read `godot-alpha.11.56`, `godot/build/windows-11.56-final/` was not opened,
and the 2,500 ms veil ceiling, the 22.2 ms frame bar and `beat_over_budget <= 1`
are byte-identical.

Start: `HEAD = origin = 72a383c`, branch `godot-development`, tree clean.

Machine: AMD Ryzen Z1, AMD Radeon Graphics (integrated), Godot 4.7.2, OpenGL 3.3
compatibility, Windows, 1920x1080 display. Every pair below ran as one batch, old
code first and new code second, with 263–266 processes on the machine and 2.0–2.4%
background CPU.

## The target, and whether it was met

| | Target | Result | Met |
| --- | --- | --- | --- |
| `physical_carry` | under 100 ms | **23.3 / 24.4 ms** in the two runs with the lesson merge (824.0 / 790.5 ms without it) | **yes, in 2 of 2 runs** |
| `second_pass_bud` | under 100 ms | **1,148.8 – 1,224.3 ms** | **no** |
| `second_pass_ring` | under 100 ms | **1,125.6 – 1,190.3 ms** | **no** |
| worst frame in the first 60 s | under 100 ms | **1,188.8 – 1,224.3 ms** | **no** |

**The target is not met.** One stall of the three fell by 35×; the other two did not
move by more than run-to-run spread.

## The four pairs, measured

`--qa-trace` frame traces in `build/qa/263/ab-old{1..4}` (old: `STARLIGHT_QA_NO_MERGE=1`)
and `ab-new{1..4}` (new). `frame_ms` is the wall clock between two end-probe
`_process` calls. p50/p95 and the 45 fps floor count are over the walk only
(`at >= 0`, first 60 s), not the boot frames at `at = -1`.

| Pair | Code in the new run | `physical_carry` | `second_pass_bud` | `second_pass_ring` | worst walk frame |
| --- | --- | --- | --- | --- | --- |
| 1 old | — | **859.7** | **1,212.6** | **1,177.2** | 1,212.6 |
| 1 new | meadow merge only | 831.5 | 1,224.3 | 1,190.3 | 1,224.3 |
| 2 old | — | **840.3** | **1,227.1** | **1,191.3** | 1,227.1 |
| 2 new | meadow merge only | 814.2 | 1,211.7 | 1,186.3 | 1,211.7 |
| 3 old | — | **790.5** | **1,208.5** | **1,185.3** | 1,208.5 |
| 3 new | meadow + lesson merge | **24.4** | 1,198.2 | 1,148.9 | 1,198.2 |
| 4 old | — | **824.0** | **1,416.0** | **1,188.6** | 1,416.0 |
| 4 new | per-group meadow + lesson merge | **23.3** | 1,188.8 | 1,125.6 | 1,188.8 |

Ordinary walk frame, and frames over 22.2 ms (the 45 fps floor) in the same window:

| Pair | p50 old → new | p95 old → new | frames > 22.2 ms old → new |
| --- | --- | --- | --- |
| 1 | 8.8 → 9.5 ms | 12.9 → 13.7 | 10 → 17 |
| 2 | 9.0 → 9.4 | 13.5 → 13.7 | 17 → 15 |
| 3 | 8.8 → 9.5 | 13.0 → 14.0 | 15 → 15 |
| 4 | 9.0 → 9.4 | 13.4 → 13.7 | 21 → 15 |

p50 reads 0.4–0.7 ms worse in every pair, and the new run was always the second run
of its batch, so the difference cannot be separated from batch order here. The
45 fps floor count is not worse: 10/17/15/21 old against 17/15/15/15 new.

Veil, all four pairs: **1,930 / 2,028 / 1,958 / 2,052 ms** old against
**2,286 / 2,121 / 2,107 / 2,211 ms** new. All eight runs are under the 2,500 ms
ceiling, and the ceiling was not moved.

Route checks and the beat gate, every run: **47 checks, 0 failures**;
`beat_gate_pass` **false** (exit 1) in all eight, as before this piece. The bar, the
limit of 1 and the bands were not touched.

## What was merged, and what was deliberately left alone

**The Meadow's static art** (`godot/world/meadow_world.gd`, `_batch_static_art()`):
every direct child of the world is merged through `StaticGeometryBatch.merge_group`,
which collapses the meshes inside each imported tree, rock, fence run or prop group
into one mesh per shared exact material. Pair 4's build merged **21 meshes in 3
groups into 8 draws**; the earlier world-wide version of the same pass (pairs 1–2)
merged **391 meshes into 47 draws**.

Left alone, by name, and why:

- `star_tree_alpha8` — its canopy changes as the game opens up.
- `VillageStall0..3` and every `VillageProp_*` — each stall's cloth is tinted on its
  own, and a probe names the goods by material.
- `PondBridge`, `MeadowWelcomeArch` — their own frames and colliders.
- The terrain and the water (their own shaders), the grass and the flowers (already
  one `MultiMesh` each), and every node with a script, a non-uniform scale or a
  transparent material — the batch refuses all of those itself.

**The lesson stations** (`godot/world/adventure/island_runtime.gd`,
`_batch_static_art()`): the Cove already batched its own lesson art; this runs the
same pass for **every zone**, and also merges inside each carried stone and socket
(the parts a lesson moves as a whole). The Meadow's `meadow-color` reads
**25 meshes → 6 draws** (and 22 → 5 on the second build). `beacon`,
`practice_ring`, `markers` and `step_pads` stay separate, because the lesson animates
each of them.

`STARLIGHT_QA_NO_MERGE=1` turns both passes off in the same build, which is what
made the pairs above possible.

`qa_263_census.gd` counts the booted Meadow twice in one process, merge on and off.
One clean reading came from the world-wide version (pairs 1–2): **visible
`MeshInstance3D` 1,341 → 1,068, hidden authored meshes 670 → 949, distinct material
resources 533 → 501**. The final tree's own reading is **not usable**: its two counts
were taken at different camera positions (806 against 1,190 meshes inside the
frustum), because a still camera was freed between them. The counts that do hold are
the per-frame draw counts from the trace.

The world-wide merge (pairs 1–2) is the version that cut draw calls: the
`second_pass_bud` frame went from **1,593 to 1,223 draws** and from **391 to 381 fresh
meshes** — and the frame still took **1,212.6 → 1,224.3 ms**. Draw calls are not what
this stall is made of.

## What actually owns the second: the lesson station, not the meadow

The trace now prints where the fresh geometry lives (`TRACE_NEW_BY`, added in
`qa_first_five._report_fresh_geometry`), because the first ten paths only name what
came first in tree order. On `second_pass_bud`, in all four pairs:

```
TRACE_NEW_BY /root/SunbeamMeadow/@Node3D@2160=356, /root/SunbeamMeadow/@Node3D@78=19, ...
TRACE_NEW_MESHES count=379  TRACE_NEW_MATERIALS count=250
```

**356 of the 379 fresh mesh nodes, and about 250 of the material resources, live in
one lesson station** (`@Node3D@2160/meadow-color`). The meadow world contributes 9
to 19. On `second_pass_ring` the same station contributes 152, and the meadow 84 to
195.

That is why the meadow merge changed nothing on those two frames, and why the lesson
merge took `physical_carry` from about 820 ms to 23 ms on the first look at that
station: the freeze is that station's first draw.

The station's remaining weight is in **single-mesh children**: its carried stones and
sockets report `items_sources=0` — every piece is already one mesh, and most carry a
script or are moved as a whole, so merging has nothing left to collapse. The rest is
the lesson's own art that the pass refuses (per-item materials, animated markers).

**What stands in the way, with numbers:** on that frame 356 mesh nodes and ~250
material resources are drawn for the first time, each a first-use driver and shader
cost, and the merge cannot reach them because they are already one mesh per node. A
frame that costs 1.2 s for ~250 new materials is ~4.8 ms per new material — the shape
225 found when a custom shader cost +1.9 s of compile on this renderer.

## What was not built, and why

**Lever 2, spreading the batch over frames.** Not built. It cannot help the two
frames that matter: the weight there is inside one lesson station's subtrees, not in
scenery the reveal order could pace, and hiding a carried stone or a socket until a
frame budget is free would pop the answer the child is standing in front of. A
distance-ordered reveal of the meadow's own trees was considered and dropped: with the
world merge in place the meadow contributes 9–19 fresh meshes on those frames, so the
trickle would have had almost nothing to pace.

## Stills

`build/qa/263-census3/` and `263-census4/`, three views (star tree, market, lesson)
from one free `Camera3D` at a fixed stand, captured with the merge on and off in the
same process. The lesson view is pixel-comparable: the framing is identical, and two
small glow motes near the path read one shade differently between the two states
(the authored frame shows three, the merged frame two of the same three). No tree,
stall, arch or lantern moved or disappeared. **This is an engine capture at
1280x720, looked at by me, not a playtest.**

## The suite

`qa.ps1 -Out build/qa/263-suite` on this tree, one run, no other QA run on the
machine at the same time:

```
commit=020fdae37f910beb7f38b766163e4f0c81c3d54d
tree=clean
entries=71
pass-lines=3252
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Counted again over the 71 logs rather than read from the summary: **71 logs, 3,252
`^PASS` lines, 0 `^FAIL` lines**. The merge hid 273 more authored meshes and the
suite does not see any of them change behaviour: the six secrets are still found,
the zap targets, the lessons and the stalls all still work, and `close_clean` has
no `ERROR` line.

## Not proved

- **Whether a child still sees the two remaining freezes.** They were measured
  through the route harness on one machine; nobody has played this build.
- **Why 250 new materials cost 1.2 s here.** One integrated GPU, one driver, no GPU
  capture and no pipeline counter.
- **Whether the 23 ms `physical_carry` holds across more than two runs.** Two new
  runs read 24.4 and 23.3 ms against four old runs at 790.5–859.7 ms, but the old
  runs' own fresh-mesh count varies with camera heading (102 to 263), so a third and
  fourth pair are owed.
- **The p50 difference.** 0.4–0.7 ms worse in every new run, and every new run was
  second in its batch.
- **1152x648 was not run this piece.**
- **A person did not play it.** Every input is injected.
