# Piece 476 — Moss Keeper placement fix and Grove / Hollow keepers

Date: 20 December 2026. Branch `godot-development`, start HEAD = origin
`d9965c2cd8c85cdc2b9ea678ff6363592b2e7cac`. Record for the two placement
defects found in the 475 audit and for the owner's call that Moss also appears
at the Grove and Hollow story lanterns. All numbers below are measured on this
tree with the real `IslandPaths._ribbon` mesh and the real `moss-keeper.glb`
mesh; no number is estimated.

## 1. What was wrong (before, measured on `d9965c2`)

The Meadow block in `godot/world/adventure/island_runtime.gd`
(`_add_zone_lantern`) used `keeper.position = side * 1.15 + toward_child * 0.35`.
`side` is the straight arch-to-spawn line, but the worn trail bows toward that
same side, so the ribbon sat under her:

| Meadow, old spot (`side * 1.15 + toward * 0.35`) | Value |
| --- | --- |
| World origin (x, z) | (-23.7653, -8.5453) |
| Origin to ribbon | 0.026 m (475 audit), ribbon alpha 0.998 there |
| Footprint to ribbon (min over footprint vertices) | 0.000 m |
| Alpha of ribbon face at that closest point | 0.988 |
| Child capsule (r 0.33) walking the route centreline, clearance | -0.325 m (walks through her) |
| ZapTarget box (1.6 x 1.9 x 1.6, y 0.77..2.67), keeper verts inside | 12 unique verts, deepest 0.082 m |
| Nearest keeper vertex to lantern axis | 0.831 m |
| Ground at her spot vs lantern ground | ground_at_spot -1.2640, lantern y -1.2741: origin 0.010 m below ground |

The hitbox comment at lines 3833-3834 ("clear of the lantern's hitbox") was
therefore false. Grove and Hollow had no keeper at all.

## 2. New rule (`island_runtime.gd`)

`MOSS_KEEPER_SPOTS` gives one signed `lateral` distance per zone along the
lantern's `side` vector; every keeper also sits `KEEPER_TOWARD = 0.35` m toward
the arriving child. Facing: `face = (toward_child - side * (KEEPER_TURN * sgn))`
normalized, `sgn = sign(lateral)`, `KEEPER_TURN = 0.35`; `rotation.y =
atan2(face.x, face.z)`. Ground snap: `keeper.position.y = _ground_at(spot x, spot z)
- zone_lantern.position.y`, then `moss_home = keeper.position`.

The side is the far side of the lantern from the real ribbon in each zone:
Meadow and Grove take the negative side, Hollow the positive side. Radius 1.35
was chosen because 1.15 on the far side is too tight for Grove and Hollow
(footprint-to-ribbon 0.338 m and 0.345 m, i.e. capsule edge margin 0.008 m and
0.015 m), while 1.35 keeps every zone clear and uses one uniform offset. The
lantern is not moved; `at` is the existing lantern formula
(`arch + approach * 10`).

### Placement numbers after (headless proof `verify476.gd`, output `verify476.txt`)

| Measured | Meadow | Grove | Hollow |
| --- | --- | --- | --- |
| `lateral` (signed, m) | -1.35 | -1.35 | +1.35 |
| Offset from lantern (x, z) | (-1.3220, +0.4443) | (+1.3500, +0.3500) | (+1.3500, -0.3500) |
| World origin (x, z) | (-25.8593, -7.1796) | (1.3500, 36.3500) | (1.3500, -26.3500) |
| Distance from lantern | 1.395 m | 1.395 m | 1.395 m |
| Yaw | -166.18 deg | -19.29 deg | -160.71 deg |
| Facing dot toward arriving child | 0.944 | 0.944 | 0.944 |
| Footprint to ribbon (min) | 0.878 m | 0.539 m | 0.542 m |
| Alpha at closest ribbon point | 0.0000 | 0.0000 | 0.0000 |
| Origin to ribbon | 1.277 m | 0.931 m | 0.942 m |
| Nearest keeper vertex to lantern axis | 1.015 m | 1.015 m | 1.015 m |
| ZapTarget verts inside (before -> after) | 12 -> 0 | n/a -> 0 | n/a -> 0 |
| Deepest inside ZapTarget | 0.082 -> 0.000 m | 0 | 0 |
| Capsule (r 0.33) walking every route centreline: min centreline-to-footprint | 2.065 m | 1.878 m | 1.755 m |
| Capsule clearance on centreline (min - 0.33) | 1.735 m | 1.548 m | 1.425 m |
| Capsule vs whole ribbon edge (footprint-to-ribbon - 0.33) | 0.548 m | 0.209 m | 0.212 m |
| Nearest other content | portal:grove 9.74 m | spawn 4.55 m | hollow-bell-sequence 2.97 m |
| Ribbon faces / alpha tris checked | 2712 / 2712 | 1984 / 1984 | 1416 / 1416 |
| Routes sampled (0.05 m steps) | 8 | 10 | 6 |

Convex footprint hull of the keeper has 8 points in every zone (footprint
vertices 935 unique xz, 1395 unique xyz from the mesh). Capsule test: for every
route of the zone (`spawn->landmark`, `landmark->stations`, `spawn->portals`,
`spawn->trails`), reconstructed with the same bow formula as `IslandPaths`, the
0.33 m capsule circle never reaches the convex footprint; clearance above is
the minimum over all routes. The whole ribbon check is the stronger edge case:
a capsule anywhere on a visible ribbon triangle stays outside the footprint by
0.209-0.548 m.

Ground snap (runtime probe, AMD Radeon Graphics): home local y is
+0.0201 (Meadow), -0.0162 (Grove), -0.0113 (Hollow) above the lantern origin,
which equals `ground_at_spot - lantern y` to 0.0001 m in each zone:

| Zone | lantern y | ground_at_spot | home local y | keeper global y at capture (with breath) |
| --- | --- | --- | --- | --- |
| Meadow | -1.2741 | -1.2540 | +0.0201 | -1.2636 |
| Grove | -0.1208 | -0.1370 | -0.0162 | -0.1490 |
| Hollow | -1.3676 | -1.3789 | -0.0113 | -1.3819 |

## 3. Code change and invariants

`godot/world/adventure/island_runtime.gd`: added `MOSS_KEEPER_SPOTS`,
`KEEPER_TOWARD`, `KEEPER_TURN`; replaced the `if id == "meadow":` block with a
zone-map lookup; corrected the comment to the measured truth (0 keeper verts
inside the ZapTarget box; footprint clear of the ribbon, nearest point
0.54-0.88 m at alpha 0.0). No other game file changed. `zone_lantern.gd`
(sway 0.035 rad at 1.15 rad/s, breath 0.012 m at 1.8 rad/s, both zero under
reduced motion when `reduced_motion` is on) is unchanged and drives all three
keepers through the same `moss_keeper` / `moss_home` fields.

Unchanged: every id, save key, position of existing things, voice clip, glyph
choice and quest hook. Each keeper is a visual child only. Runtime probe
(`qa_476_keeper_views.gd`) on this tree, per zone: root `MossKeeper`, children
`["MossKeeper"]`, 1 mesh, 1 surface, 2,470 triangles, 1 material, 1 textured
surface, `collision_objects=0`, `lights=0`.

Model files did not change: `moss-keeper.glb` 63,240 bytes SHA-256
`54c3440c60c93924b8c7a17b923994f9fd8ae137bfaf6a40013b491f4b23312d`, extracted
atlas `moss-keeper_MossKeeper.png` 1,450 bytes SHA-256
`0d6a3eeb647dd5727e5d6b3a2f100d31207930b482c1c969e6759a4c7dab492d`.
`ASSET_CREDITS.md` records that the same model/atlas is now present at three
lanterns and that the files did not change.

## 4. Evidence

New evidence probe: `godot/tools/qa/qa_476_keeper_views.gd` (not in the suite;
tool scenario only, reads and stills, no game change). It teleports to a
fixed stand for each zone, reads the keeper tree, captures a telephoto third
person still (`moss-tp`) and a first person child-distance still (`moss-fp`),
and in the after run also captures a neutral third person still at the same
camera with the keeper hidden (`moss-neutral-tp`).

Stills (1280x720 PNG, 6 before + 6 after, viewed downscaled):

- Before: `godot/build/qa/476-work/before/{meadow,grove,hollow}-moss-{tp,fp}.png`
  (Meadow keeper on the worn trail; Grove and Hollow no keeper).
- After: `godot/build/qa/476-work/after/{meadow,grove,hollow}-moss-{tp,fp}.png`
  (Meadow keeper on grass left of the trail; Grove keeper on grass right of
  the lantern post; Hollow keeper between the bell platform and the lantern
  post, clear of the trail, the blue crystal and the platform edge).

Environment (`V476_ENV`): adapter AMD Radeon Graphics, D3D12 API 12_0, window
1280x720, renderer forward_plus, warm=12 frames, import cache directory current
(`import_dir=true`), same run settings before and after.

Fixed-stand reads after (draws / primitives / objects, from
`after/qa_476_keeper_views.log`):

| Zone | TP camera | neutral (keeper hidden) | shown | delta |
| --- | --- | --- | --- | --- |
| Meadow | (-28.0003, 3.5852, -12.3241) | 810 / 1,104,582 / 1,106 | 811 / 1,108,000 / 1,107 | +1 draw, +3,418 prims, +1 object |
| Grove | (0.2327, 4.1015, 42.1153) | 737 / 863,100 / 991 | 738 / 866,086 / 992 | +1 draw, +2,986 prims, +1 object |
| Hollow | (-1.3554, 2.9722, -31.5066) | 338 / 337,000 / 413 | 338 / 339,974 / 414 | 0 draws, +2,974 prims, +1 object |

The model is 2,470 triangles; the primitives counter includes scene variance in
the same run (as measured in 474). First person after reads: Meadow 603 /
1,032,016 / 833; Grove 660 / 834,744 / 873; Hollow 377 / 344,084 / 464.
Before read (old tree, old probe revision, TP camera derived from the old
keeper stand, not the same camera point): Meadow TP 855 / 1,124,774 / 1,159,
FP 791 / 1,090,776 / 1,084; Grove TP 610 / 832,459 / 812, FP 626 / 829,967 /
832; Hollow TP 347 / 339,448 / 423, FP 377 / 341,626 / 464. The before run
printed `meshes=0` for keeper stats because of a probe traversal bug fixed
before the after run (the mesh presence is visible in the before stills); the
before probe's neutral TP camera did not settle, so only the after run gives
the neutral-hidden vs shown pair at one camera.

Reduced motion (headless harness from 475, real `ZoneLantern.tick()`, all
three keepers use the same fields and code path; output
`godot/build/qa/476-work/reduced_motion_476.txt`):

- normal: `rot_z_abs_max=0.03500` (expect 0.035), `y_span=[-0.01200, 0.01200]`
  (expect home +/- 0.012).
- after toggling reduced motion on: `rot_z=0.00000000`, `y=0.00000000`,
  `home_y=0.00000000`.
- 601 reduced ticks: `rot_z_abs_max=0.00000000`, `y_drift_max=0.00000000`.
- after toggling off: moved again (`rot_z=0.00649`, `y=0.00870`).

Focused runs on this tree:

- `qa.ps1 -Out build/qa/476-work/story -Scenario tools/qa/qa_175_story.gd`:
  21 checks, 1 failure, 12 s, exit 1. The one failure is the pre-existing probe
  end check `FAIL: the probe reached its own end`; 20 PASS lines, the same
  result as on the start tree and in 474/475. Log:
  `godot/build/qa/476-work/story/qa_175_story.log`.
- `qa.ps1 -Out build/qa/476-work/after -Scenario tools/qa/qa_476_keeper_views.gd`:
  SCENARIOS PASSED, exit 0.

## 5. Full suite

`qa.ps1 -Out build/qa/476` on the clean committed tree at `882ab12` (log
`godot/build/qa/476-suite.log`, summary `godot/build/qa/476/suite-summary.txt`):

- suite run 2026-12-20 10:30:01 UTC
- `commit=882ab12219ab381437bd7a81044efac684c4dad2`
- `tree=clean`
- `entries=91` (91 `ok` lines, 0 `FAIL` lines)
- `pass-lines=4455`
- `fail-lines=0`
- `exit=0`
- `verdict=SUITE PASSED`
- only expected crash: `guard_fixture (expected loud crash: exit=1 failures=2)`;
  `flicker (0 failures)`, `mossy_puff (0 failures)`, `zone_puffs (0 failures)`,
  `quest (0 failures)`, `quest_campaign (0 failures)`.

Requested entries inside that run:

- `qa_458_flicker` (`flicker.log`): 63 checks, 0 failures, 48 s, exit 0.
- `island_hours_smoke` (`island_hours.log`): 290 PASS, 0 FAIL lines.
- `quest_smoke` (`quest.log`): 78 PASS, 0 FAIL lines.
- `opening_smoke` (`opening.log`): 48 PASS, 0 FAIL lines.

Counts match the 91-entry / 4,455-pass-line baseline exactly. The tree was
clean during the run; this section is added in one final docs-only commit.
