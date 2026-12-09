# 11.31 — the Meadow village stalls: authored, measured, not a market

> **Superseded by note 130.** The stalls in this note had no colliders and read
> as timber frames at 8 m. Note 130 moves the market off the walked lines, gives
> every stall a collider and rebuilds the awning; its numbers are the current
> ones.

## Step 0, first: the stamped EXE runs

`builds/2026-12-09_1025_11.30-lanterns-dev/StarlightHollow.exe` was launched on
this machine: the window titled "Starlight Hollow" opened, the boot log printed
its OpenGL device and the Meadow opening lines, and the title screen rendered.
Synthetic mouse clicks and Enter did not move it past the title, so no Meadow
screenshot was taken from the EXE; the process was stopped. The build starts.
That is all this proves.

## What note 114 asked for

Row 3 of `docs/iterations/114-landmark-targets.md` is `meadow-village-dressing`:
a stall cluster on the Sunbeam Meadow village ground, recorded there as a row at
`(-6.5, 0, 12.5)` to `(3.0, 0, 12.5)`, replacing placeholder boxes, awning
planes and crate cubes. The bar is not "some stalls": it is a place a child
wants to walk into.

## What was built

Blender first, like the bridge and the lanterns.
`tools/blender/build_village_stalls.py` writes nine GLBs from primitives.

| model | triangles | bytes | surfaces |
|---|---|---|---|
| `meadow-village-stall.glb` | 1,138 | 91,660 | 11 |
| `meadow-village-stall-special.glb` | 1,142 | 84,684 | 7 |
| crate / basket / pot / sack / bucket / cloth | 140 / 200 / 84 / 76 / 120 / 24 | 12,448 / 18,416 / 7,456 / 8,220 / 10,380 / 3,048 | 1-3 each |

One ordinary stall carries four posts with cut feet and worn hand bands, a
planked counter with a front skirt, two back shelves, a hung sign, a cloth
awning with six scalloped tabs, three rafters and a lining, two wicker baskets
of produce, a crate, moss at the feet and a cloth left on the counter. The
special stall is a six-post pavilion: hex counter, peaked cloth roof to 3.75 m,
gold ridge ribs and finial, three clay jars, a banner, and a hanging lamp.

`godot/world/village_stalls.gd` is the single owner: four stalls (position, yaw,
scale, cloth colour, special, lit) and eight prop placements. The world builder
and the probe read it. The world tints the model's `StallCloth`,
`StallClothAlt` and `StallClothUnder` surfaces from the owner's one colour.

**Placement, and the trail.** The recorded row at z 12.5 crosses path 0 at
x 1.35, so a stall on that line stands in the walk. The row is parallel to that
path on the village ground at x 5.35-5.75, z 10.6-17.9, fronts to the walking
line. The opening sparkle trail passes through the same pocket: pickups at
`(3.3, 12.0)`, `(2.4, 13.8)`, `(6.4, 9.0)`, `(9.2, 9.9)`. With collision boxes on
the stalls the clocked route fell from 31 interactions/minute to 6-11;
`tests/first_sixty_smoke.gd` caught it. The colliders are gone and the trail
runs 31/minute again. The stalls are set dressing a child can walk through.

## What the probe says (`build/qa/124.stalls`)

`qa_village_stalls.gd`, added to `run_suite.sh`:

- 4 stalls, 4 expected; 8 props, 8 expected; 1 special; 1 lit.
- 0 floating, 0 sunk deeper than 0.30 m.
- Walked the row by input: 548 positions, longest slow run 0 frames, reached
  z 7.0 from z 20.6.
- **Minimum walked clearance 3.28 m** (nearest `VillageStall0`), measured from
  every one of the 548 walked positions to each stall's real world AABB in plan
  view: the nearest edge of the mesh box, not a guessed radius. Footprints run
  2.5 x 2.8 m to 4.3 x 4.4 m. Body radius 0.55 m. No check widened.
- Frame time, 270 frames over three spots through the row: avg **16.72 ms**,
  worst **19.84 ms**, 0 frames over 22.2 ms. Five runs of the same probe read
  0, 109, 9, 0 and 0 frames over budget with the average flat at 16.6 ms: the
  average is stable, the spikes are not repeatable.

## What the stills say, honestly

Stills from the child's own camera on the walked line at 12 m, 8 m and 4 m,
aimed from `village_stalls.gd`'s own coordinates, the special straight on at
6.4 m, and a plain Blender render of the stall alone.

**It does not read as a market at 12 m, and it does not read as one at 8 m.**
At 12 m the row is timber frames with pale cloth panels. At 8 m the frames,
awnings and a counter read as stalls only if you already know what they are. At
4 m the counters, baskets and awning edges read as a stall, but the awning sheet
fills the top of the frame and its underside reads as a board. The special's
straight-on still does read: a peaked indigo roof on gold-tipped posts over a
counter, with its lamp. The Blender render shows why the row is weak: the awning
is one broad flat sheet with a thin lining, the posts run past it, and the
counter, shelves and sign stack instead of forming one counter line.

That is the bridge lesson again: the geometry is replaced, the read is not
demonstrated.

## Result

- Suite: **52 scripts, SUITE PASSED** on the final tree (`build/qa/127.suite`),
  `village_stalls` included at 12 checks, 0 failures. `first_sixty` failed its
  5-second gap bar at 5.3 s in two isolated runs on this tree, and at 5.3 s on
  the parent tree with this change stashed; it passed inside the suite runs.
  Recorded as a wobble that predates the stalls, not hidden.
- Probe green on count, placement, prop count, clearance and walk, twice on the
  final tree (`124.stalls`, `126.stalls`).
- The audit pass on the first commit found three real faults, all fixed here:
  the builder had a Python syntax error so the committed GLB had no `Alt` stripe
  surface; the stills aimed at the old row coordinates; the clearance used a
  guessed radius instead of the mesh footprint. The asset is rebuilt from the
  builder (91,660 bytes, 11 surfaces), the stills and the footprint now come
  from `village_stalls.gd` and the mesh AABB.
- The opening route is unchanged at 31 interactions/minute with the colliders
  removed, and broke to 6-11 with them on.
- **No stamp.** The look fails the bar.
- **Count stays 6/10.** No recorded target was replaced.

Next pass, in order: rebuild the awning as a roof (cloth sagging between
rafters, visible edge, front edge clear of the counter), give the row one
counter line, put the special where its pavilion shape reads from the path, and
re-measure frame time over five quiet runs before trusting any still again.
