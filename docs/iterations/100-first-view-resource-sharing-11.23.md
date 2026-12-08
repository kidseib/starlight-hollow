# 11.23 — the first-view resource set is smaller; the veil did not move

Date: 8 December 2026
Version: `godot-alpha.11.22` (no content change, no version bump)
Branch: `godot-development`
Stamp: `builds/2026-12-08_1205_11.23-dev/`

## Verdict, stated plainly

The Meadow now owns **722 fewer mesh resources** and the look is unchanged, but
the veil **did not get shorter**: 12,594 / 12,731 ms against 11.22b's 12,595 /
12,744 ms. Press-to-control is 34,732 / 34,863 ms against 34,765 / 34,927 ms.
That is inside the run-to-run spread, so the honest reading is **no measured
change**, not a win. The gate is now lowered to a number a child would accept
and therefore **fails both runs on purpose**.

| | 11.22b | 11.23 (two cold runs) |
| --- | --- | --- |
| Unique mesh resources | 1,589 | **867** |
| Veil after the cinematic | 12,595 / 12,744 ms | **12,594 / 12,731 ms** |
| Press → control | 34,765 / 34,927 ms | **34,732 / 34,863 ms** |
| First five worst frame | 137.98 / 140.02 ms | **137.50 / 142.54 ms** |
| Over-budget frames | 2 `golden_bud` | **2 `golden_bud`** |
| First-five checks | 47/47 | **46/46 content checks pass; the 47th, handoff, fails** |
| Lit payoff | 17.50 / 16.46 ms | **17.47 ms**, 23/23 |
| Handoff gate (2,500 / 22,000 ms) | — | **RED in both runs** |

## The inventory

A headless count of the instantiated Meadow (`godot/tools/qa/inventory_audit.gd`,
committed so this claim can be re-run) before any change:

```
mesh_instances=1722 unique_meshes=1589 materials=575 unique_colors=264 labels=15 label_chars=40 emitters=15 sprites=20
mesh_classes={ ArrayMesh: 481, SphereMesh: 530, TorusMesh: 110, CylinderMesh: 285, PrismMesh: 11, BoxMesh: 167, QuadMesh: 2, PlaneMesh: 3 }
```

The proportion problem is visible in one line: 1,722 instances owning 1,589
distinct resources, with **530 sphere meshes and 285 cylinders** minted one at a
time by `Scenery.orb` / `Scenery.column`. 264 distinct colours carry 575
materials.

## What changed

`godot/world/scenery.gd` now shares primitives by parameter (`_primitive_cache`
keyed on box size, orb radius, column radius/height/sides, ring radius/thickness).
No caller mutates a primitive's parameters after creation (checked across
`world/`), so the look is identical; only the resource count changes. After:

```
unique_meshes=867  SphereMesh 98, CylinderMesh 161, BoxMesh 65, TorusMesh 46
```

**Materials were deliberately not shared.** 575 `StandardMaterial3D` instances
exist for 264 colours, but several systems mutate a material after receiving it
(`grove_story.gd:354`, `island_paths.gd:48`, `page_puff_story.gd:299`,
`stage_dressing.gd:67`, `island_hour.gd:142`, `meadow.gd:1549`). Caching those by
colour would leak one prop's tuning into every prop that shares its colour, and
verifying that across five islands does not fit this pass. Counted, not touched.

## Look held

The spawn still from the same camera on the same route, before and after, is
visually identical — same geometry, silhouettes, colours and lighting; the only
difference is particle phase (one floating mote's position). Comparison pair:
`godot/build/qa/spawn-before.png` and `spawn-after.png`, downscaled from the
probe's own 1280×720 stills.

## Why the veil did not move

11.22b already ruled out scheduling: 206 fewer awaited frames bought ~1 s, a
shared-world offscreen viewport measured 22.4 s, and a warm shader cache reached
9.55 s. This pass rules out **mesh-resource count**: removing 722 first-draw
uploads did nothing measurable. The remaining cost is per-frame draw work and
driver pipeline creation for the scene as drawn — 1,722 draw calls per warm frame
— not the number of distinct mesh resources. The next lever is therefore
**draw calls**: MultiMesh or merged static meshes for repeated props, which
changes rendering architecture, not just resource sharing, and needs its own
measured pass.

## `golden_bud`

Unchanged: **137.50 / 142.54 ms**, two frames over budget in each run, at 16.25
and 16.29 s, both the first 59.7° look-up. The resource sharing did not touch
it, which is consistent with 11.22's finding that it is not mesh content —
hiding the entire Star Tree model left ~138 ms.

## The gate is red, by design

`WARMUP_BUDGET_MS = 2500` and `CONTROL_BUDGET_MS = 22000` now state what a child
would accept rather than what the build does. Both cold runs fail the handoff
check (12.6 s of veil, 34.8 s to control) and report `performance_pass: false`.
The ceilings are not to be raised to make a run pass; they come down when the
first-view set actually gets cheap.

## Not proven

- No human, child, controller or touch review.
- The mesh sharing's memory saving is not measured (only resource counts).
- Draw-call merging is identified, not attempted.
- **No hidden-vs-shown pair was produced.** The brief asked for `hide X, measure`
  pairs on the same run; this pass only has A/B totals, and the run-to-run spread
  (±0.8 s) is wider than any effect a single group could show. That is exactly
  why the result is "no measured change" rather than "a small win".
- The pass is named 11.23 in these documents while `godot/VERSION` and the EXE
  still say `godot-alpha.11.22`: this pass changes no content and the version is
  not bumped. The mismatch is deliberate and stated, not drift.
- The payoff figure (17.47 ms) was measured on the build immediately before the
  stamped one; the only source difference is the two gate constants, which the
  payoff probe does not read, and the stamp says so.

## Record fixes carried in this pass

The stamp of 11.22b and the suite log from its own run are complete; the earlier
`SUITE PASSED` quotes stay fixed; the 11.22b artifact-drift note remains true.
